# -----------------------------------------------------------------------------
# Tiered IAM Security Groups
# -----------------------------------------------------------------------------

# Tier 1: Engineering Access Group
resource "azuread_group" "engineering" {
  display_name     = "IAM-Grp-Engineering-${var.environment}"
  security_enabled = true
  description      = "Standard developer group managed via Terraform GitOps"
}

# Tier 2: Admin Security Group (Role Assignable)
resource "azuread_group" "cloud_admins" {
  display_name             = "IAM-Grp-CloudAdmins-${var.environment}"
  security_enabled         = true
  #is_assignable_to_role   = true # Allows directory roles to be attached to this group
  description              = "Privileged cloud operators managed via GitOps"
}

# -----------------------------------------------------------------------------
# Managed Identities / Users
# -----------------------------------------------------------------------------

resource "random_password" "dev_user_pw" {
  length  = 18
  special = true
}

resource "azuread_user" "service_account_user" {
  user_principal_name   = "svc-automation@${data.azuread_domains.default.domains[0].domain_name}"
  display_name          = "Service Account Automation"
  mail_nickname         = "svc-automation"
  password              = random_password.dev_user_pw.result
  force_password_change = false
  account_enabled       = true
  job_title             = "Automated Service Account"
}

# Add Service Account User to Engineering Group
resource "azuread_group_member" "svc_user_to_eng" {
  group_object_id  = azuread_group.engineering.object_id
  member_object_id = azuread_user.service_account_user.object_id
}