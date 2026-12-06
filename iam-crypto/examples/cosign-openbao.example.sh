#!/bin/sh
# Blueprint iam-crypto: EXAMPLE, not a running configuration.
# Fictional names under mess.systems.
# Sign a container image with a key that stays in OpenBao transit.
# Official form (section "Hashicorp Vault and OpenBao"):
#   https://docs.sigstore.dev/cosign/key_management/overview/
#
# Credentials never sit in this file:
#   BAO_ADDR   https://secrets.iam.shared.svc.mess.systems
#   BAO_TOKEN  short-lived token of the pipeline, set just before the run
#
# The key reference is openbao://<key name>. The name is the application that
# signs, for example eng-sdlc-example-app. The transit mount is the default
# one; another path is set with TRANSIT_SECRET_ENGINE_PATH.

set -eu

KEY="${COSIGN_KEY:-openbao://eng-sdlc-example-app}"
IMAGE="${1:-oci.sdlc.eng.svc.mess.systems/eng-sdlc/example-app@sha256:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef}"

# The image is signed by digest, never by tag.
cosign sign --key "${KEY}" "${IMAGE}"

# The public key is exported once and published in the repository and in the
# README of the application:
#   cosign public-key --key "${KEY}" > cosign.pub
#
# The review side and the registry policy verify against that file:
#   cosign verify --key cosign.pub "${IMAGE}"
