# Blueprint infra/backup: EXAMPLE, not a running configuration.
# Policy for the separate node that pulls backups from NAS to Cloudflare R2.

path "shared/data/infra/backup/prd/shared-data-postgres" {
  capabilities = ["read"]
}

path "shared/data/infra/backup/prd/storage" {
  capabilities = ["read"]
}

path "shared/data/infra/backup/prd/provider-cloudflare" {
  capabilities = ["read"]
}
