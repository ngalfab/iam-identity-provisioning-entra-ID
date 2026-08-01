# iam-identity-provisioning-entra-ID

This project set up an Automated Identity and Governance System using Microsoft Entra ID, Terraform, GitHub Action with OIDC Workload Identity Federation.

# Architecture and Workflow

GitHub Actions -------------------------------------------│
│ 1. Triggers on Push / Pull Request  
│ 2. Authenticates to Entra ID via OIDC (No Secrets) │
│ 3. Executes Terraform Plan / Apply │
└───────────────────────────┬─────────────────────────────┘
│
▼
┌─────────────────────────────────────────────────────────┐
│ Microsoft Entra ID │
│ • Security Groups (Tiered Access Control) │
│ • Service Principals & App Registrations │
│ • Dynamic & Assigned User Memberships │
└───────────────────────────────────----------------------
