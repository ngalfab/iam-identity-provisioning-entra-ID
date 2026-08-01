# -----------------------------------------------------------------------------
# Application Registration for Internal Microservice
# -----------------------------------------------------------------------------

resource "azuread_application" "backend_api" {
  display_name = "app-backend-api-${var.environment}"
  
  web {
    implicit_grant {
      access_token_issuance_enabled = false
      id_token_issuance_enabled     = true
    }
  }
}

resource "azuread_service_principal" "backend_api_sp" {
  client_id                    = azuread_application.backend_api.client_id
  app_role_assignment_required = false
}

# Add Service Principal to Engineering Group
resource "azuread_group_member" "sp_to_engineering" {
  group_object_id  = azuread_group.engineering.object_id
  member_object_id = azuread_service_principal.backend_api_sp.object_id
}