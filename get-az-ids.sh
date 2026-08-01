#!/usr/bin/env bash

# Set your app name (must match what was created in setup_oidc.sh)
APP_NAME="${APP_NAME:-iam-identity-provisioning-entra-ID}"

echo "--> Checking Azure CLI session..."
if ! az account show >/dev/null 2>&1; then
    echo "Error: You are not logged in to Azure CLI. Please run 'az login' first."
    exit 1
fi

echo "--> Fetching Azure IDs for Application: $APP_NAME..."

# Fetch Client ID (App ID)
AZURE_CLIENT_ID=$(az ad app list --display-name "$APP_NAME" --query "[0].appId" -o tsv)

# Fetch Tenant ID
AZURE_TENANT_ID=$(az account show --query "tenantId" -o tsv)

if [ -z "$AZURE_CLIENT_ID" ]; then
    echo "Error: Could not find App Registration with display name '$APP_NAME'."
    exit 1
fi

echo ""
echo "========================================================="
echo " Copy these into GitHub Repository Secrets:"
echo " (Settings -> Secrets and variables -> Actions)"
echo "========================================================="
echo "AZURE_CLIENT_ID : $AZURE_CLIENT_ID"
echo "AZURE_TENANT_ID : $AZURE_TENANT_ID"
echo "========================================================="