terraform {
  required_version = ">= 1.5.0"
  required_providers {
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 2.47"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.5"
    }
  }


  # Replace with your actual Azure Blob Storage backend for Terraform state
   #backend "azurerm" {
    # resource_group_name  = "rg-terraform-state"
     #storage_account_name = "sttfstateiam"
     #container_name       = "tfstate"
    # key                  = "iam.entra.tfstate"
  # }
}

provider "azuread" {
  use_cli = false # Forces OIDC authentication when running in CI/CD
}

data "azuread_domains" "default" {
  only_initial = true
}