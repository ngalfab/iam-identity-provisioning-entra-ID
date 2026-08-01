#!/usr/bin/env bash

APP_NAME="iam-identity-provisioning-entra-ID"

CLIENT_ID=$(az ad app list --display-name "$APP_NAME" --query "[0].appId" -o tsv)
TENANT_ID=$(az account show --query "tenantId" -o tsv)

echo "========================================================="
echo " Verify these exact values in GitHub Repo Secrets:"
echo " (Settings -> Secrets and variables -> Actions)"
echo "========================================================="
echo "AZURE_CLIENT_ID : $CLIENT_ID"
echo "AZURE_TENANT_ID : $TENANT_ID"
echo "========================================================="