# Blueprint iam-crypto: EXAMPLE, not a running configuration.
# Fictional names under mess.systems.
# Transit keys without export, a consumer policy, a PKI issuing role for one
# zone and a Kubernetes login role. Argument names follow the hashicorp/vault
# provider docs; the provider talks to OpenBao through the Vault-compatible API.
#
# Credentials never sit in this file:
#   VAULT_ADDR   https://secrets.iam.shared.svc.mess.systems
#   VAULT_TOKEN  short-lived token of the -adm account or of the pipeline,
#                set just before the run

terraform {
  required_version = ">= 1.9.0"

  required_providers {
    vault = {
      source  = "hashicorp/vault"
      version = "~> 4.0"
    }
  }
}

provider "vault" {}

# --- Transit: encryption as a service -------------------------------------

resource "vault_mount" "transit" {
  path        = "transit"
  type        = "transit"
  description = "Encryption keys of applications, named by application."
}

# Data key of one application. No export, no plaintext backup: once these
# flags are set to true they cannot be disabled.
resource "vault_transit_secret_backend_key" "platform_data_cube" {
  backend = vault_mount.transit.path
  name    = "platform-data-cube"
  type    = "aes256-gcm96"

  exportable             = false
  allow_plaintext_backup = false
  deletion_allowed       = false

  # New versions are created by the owner of the key on a schedule; the
  # application keeps encrypting with the latest version.
  auto_rotate_period = 7776000 # 90 days
}

# Signing key of the same application for container images. cosign addresses
# it as openbao://platform-data-cube-sign.
resource "vault_transit_secret_backend_key" "platform_data_cube_sign" {
  backend = vault_mount.transit.path
  name    = "platform-data-cube-sign"
  type    = "ecdsa-p256"

  exportable             = false
  allow_plaintext_backup = false
  deletion_allowed       = false
}

# --- Policy of the application --------------------------------------------

# The policy name is the ID of the identity: no -policy suffix.
resource "vault_policy" "platform_data_cube" {
  name   = "platform-data-cube"
  policy = <<-HCL
    # Encryption and decryption with the application's own key only.
    path "transit/encrypt/platform-data-cube" {
      capabilities = ["update"]
    }
    path "transit/decrypt/platform-data-cube" {
      capabilities = ["update"]
    }
    # Data key for payloads larger than one request.
    path "transit/datakey/plaintext/platform-data-cube" {
      capabilities = ["update"]
    }
    # Re-encryption to the latest key version without plaintext.
    path "transit/rewrap/platform-data-cube" {
      capabilities = ["update"]
    }
    # Public part of the key and its versions.
    path "transit/keys/platform-data-cube" {
      capabilities = ["read"]
    }
    # No export, no backup, no restore, no rotation, no other keys.
  HCL
}

# --- Login role of the application in Kubernetes --------------------------

# The auth mount auth/kubernetes-<cluster> exists already. Read only.
locals {
  kubernetes_mount = "kubernetes-dc1"
}

resource "vault_kubernetes_auth_backend_role" "platform_data_cube" {
  backend                          = local.kubernetes_mount
  role_name                        = "platform-data-cube"
  bound_service_account_names      = ["cube"]
  bound_service_account_namespaces = ["platform-data"]
  token_policies                   = [vault_policy.platform_data_cube.name]
  token_ttl                        = 3600 # 1h
  token_max_ttl                    = 3600
  token_no_default_policy          = true
}

# --- PKI: one issuing role per zone ---------------------------------------

# The mount pki-int and the issuer exist already. Read only.
resource "vault_pki_secret_backend_role" "data_platform" {
  backend = "pki-int"
  name    = "data-platform"

  allowed_domains             = ["data.platform.svc.mess.systems"]
  allow_subdomains            = true
  allow_bare_domains          = false
  allow_wildcard_certificates = false
  allow_glob_domains          = false
  allow_any_name              = false
  allow_ip_sans               = false

  server_flag = true
  client_flag = false

  ttl     = 2592000 # 30 days
  max_ttl = 7776000 # 90 days, the ACME maximum
}
