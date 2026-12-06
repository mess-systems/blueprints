# Blueprint iam-crypto: EXAMPLE, not a running configuration.
# Fictional names under mess.systems.
# Policy of the pipeline that signs container images with the transit key of
# its application. The key never leaves OpenBao: cosign sends the digest to
# the transit engine and gets the signature back.
# Official form (section "Hashicorp Vault and OpenBao"):
#   https://docs.sigstore.dev/cosign/key_management/overview/
#
# The policy name is the ID of the signing identity, for example
# svc-eng-sdlc-example-app. One key per application, named by the application.

# Read the public part of the key.
path "transit/keys/eng-sdlc-example-app" {
  capabilities = ["read"]
}

# HMAC and signing operations of the key.
path "transit/hmac/eng-sdlc-example-app/*" {
  capabilities = ["update"]
}

path "transit/sign/eng-sdlc-example-app/*" {
  capabilities = ["update"]
}

path "transit/verify/eng-sdlc-example-app" {
  capabilities = ["create"]
}

# No export, no backup, no restore, no rotation, no access to other keys.
