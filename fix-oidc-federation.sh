#!/usr/bin/env bash

# Variable Definitions
APP_NAME="${APP_NAME:-iam-identity-provisioning-entra-ID}"
SUBJECT_NUMERIC="repo:ngalfab@270556585/iam-identity-provisioning-entra-ID@1318759970:ref:refs/heads/main"

echo "--> Checking Azure CLI session..."
if ! az account show >/dev/null 2>&1; then
    echo "Error: You are not logged in to Azure CLI. Please run 'az login' first."
    exit 1
fi

echo "--> Fetching Application Object ID for '$APP_NAME'..."
APP_OBJECT_ID=$(az ad app list --display-name "$APP_NAME" --query "[0].id" -o tsv)

if [ -z "$APP_OBJECT_ID" ]; then
    echo "Error: Could not find App Registration named '$APP_NAME'."
    exit 1
fi

echo "    App Object ID found: $APP_OBJECT_ID"

echo "--> Creating Federated Credential for exact GitHub numeric subject..."
az ad app federated-credential create \
  --id "$APP_OBJECT_ID" \
  --parameters "{
    \"name\": \"github-actions-numeric-subject\",
    \"issuer\": \"https://token.actions.githubusercontent.com\",
    \"subject\": \"$SUBJECT_NUMERIC\",
    \"description\": \"OIDC credential matching GitHub numeric subject ID\",
    \"audiences\": [\"api://AzureADTokenExchange\"]
  }"

if [ $? -eq 0 ]; then
    echo ""
    echo "========================================================="
    echo " SUCCESS! Numeric Federated Credential Created."
    echo " You can now re-run your GitHub Action."
    echo "========================================================="
else
    echo ""
    echo "--> Checking if numeric credential already exists..."
    az ad app federated-credential list --id "$APP_OBJECT_ID" --output table
fi