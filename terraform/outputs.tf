output "engineering_group_id" {
  value = azuread_group.engineering.object_id
}

output "cloud_admins_group_id" {
  value = azuread_group.cloud_admins.object_id
}

output "service_principal_id" {
  value = azuread_service_principal.backend_api_sp.object_id
}