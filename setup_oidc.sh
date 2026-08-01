#!/usr/bin/env bash

# Exit immediately if a command exits with a non-zero status
set -e

# -----------------------------------------------------------------------------
# Configuration Variables - Replace with your details!
# -----------------------------------------------------------------------------
GITHUB_ORG="ngalfab"
GITHUB_REPO="iam-identity-provisioning-entra-ID"
APP_NAME="iam-identity-provisioning-entra-ID"

echo "=== Starting OIDC Federation Setup for GitHub Actions ==="

# 1. Check Azure CLI authentication
echo "--> Checking Azure CLI session..."
if ! az account show > /dev/null 2>&1; then
    echo "Error: You are not logged in. Please run 'az login --allow-no-subscriptions' first."
    exit 1
fi

# 2. Create the Application Registration in Entra ID
echo "--> Creating Entra ID Application Registration ($APP_NAME)..."
APP_CLIENT_ID=$(az ad app create --display-name "$APP_NAME" --query "appId" -o tsv)
echo "    App (Client) ID: $APP_CLIENT_ID"

# 3. Create the corresponding Service Principal
echo "--> Creating Service Principal..."
SP_OBJECT_ID=$(az ad sp create --id "$APP_CLIENT_ID" --query "id" -o tsv)
echo "    Service Principal Object ID: $SP_OBJECT_ID"

# Wait 10 seconds for Entra ID to propagate the new Service Principal
echo "--> Waiting 10s for identity propagation across Entra ID..."
sleep 10

# 4. Fetch the 'User Administrator' Directory Role Template ID
echo "--> Resolving 'User Administrator' Directory Role ID via Graph API..."
ROLE_DEF_ID=$(az rest --method GET \
  --uri "https://graph.microsoft.com/v1.0/roleManagement/directory/roleDefinitions?\$filter=displayName eq 'User Administrator'" \
  --query "value[0].id" -o tsv)

echo "    Role Definition ID: $ROLE_DEF_ID"

# 5. Assign the Directory Role to the Service Principal
echo "--> Assigning 'User Administrator' Directory Role to Service Principal..."
az rest --method POST \
  --uri "https://graph.microsoft.com/v1.0/roleManagement/directory/roleAssignments" \
  --headers "Content-Type=application/json" \
  --body "{
    \"principalId\": \"$SP_OBJECT_ID\",
    \"roleDefinitionId\": \"$ROLE_DEF_ID\",
    \"directoryScopeId\": \"/\"
  }" > /dev/null

echo "    Role assigned successfully!"

# 6. Create Federated Identity Credential for GitHub Actions
echo "--> Creating Federated Identity Credential for repo '$GITHUB_ORG/$GITHUB_REPO'..."
az ad app federated-credential create \
  --id "$APP_CLIENT_ID" \
  --parameters "{
    \"name\": \"github-main-branch\",
    \"issuer\": \"https://token.actions.githubusercontent.com\",
    \"subject\": \"repo:${GITHUB_ORG}/${GITHUB_REPO}:ref:refs/heads/main\",
    \"description\": \"GitHub Actions main branch federation\",
    \"audiences\": [\"api://AzureADTokenExchange\"]
  }" > /dev/null

# 7. Print Output Information
TENANT_ID=$(az account show --query "tenantId" -o tsv)

echo ""
echo "================================================================="
echo " SUCCESS! OIDC Bootstrap Complete."
echo "================================================================="
echo "Add the following secrets to your GitHub Repository Settings:"
echo " (Settings -> Secrets and variables -> Actions)"
echo ""
echo " AZURE_CLIENT_ID : $APP_CLIENT_ID"
echo " AZURE_TENANT_ID : $TENANT_ID"
echo "================================================================="