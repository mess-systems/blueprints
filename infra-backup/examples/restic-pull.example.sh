#!/bin/sh
# Blueprint infra/backup: EXAMPLE, not a running configuration.
# Runs on the separate node, which mounts the NAS backup share read-only.
# Usage: restic-pull.example.sh <archive> <expected-sha256>
#
# The R2 S3 endpoint is provided by the job environment as R2_S3_ENDPOINT,
# without the scheme. Access keys also come from OpenBao at run time.

set -eu

ARCHIVE="${1:?archive is required}"
EXPECTED="${2:?expected SHA-256 is required}"
: "${R2_S3_ENDPOINT:?R2 endpoint is required}"

ACTUAL="$(sha256sum "$ARCHIVE" | cut -d ' ' -f 1)"
if [ "$ACTUAL" != "$EXPECTED" ]; then
  echo "checksum mismatch" >&2
  exit 1
fi

zstd -t "$ARCHIVE"

RESTIC_REPOSITORY="s3:https://${R2_S3_ENDPOINT}/shared-infra-backup-prd/shared-data-postgres"
AWS_ACCESS_KEY_ID="$(bao kv get -field=access_key_id shared/infra/backup/prd/provider-cloudflare)"
AWS_SECRET_ACCESS_KEY="$(bao kv get -field=secret_access_key shared/infra/backup/prd/provider-cloudflare)"
RESTIC_PASSWORD="$(bao kv get -field=password shared/infra/backup/prd/shared-data-postgres)"
export RESTIC_REPOSITORY AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY RESTIC_PASSWORD

restic backup \
  --tag application=shared-data-postgres \
  --tag env=prd \
  --tag kind=full \
  --tag retention=daily \
  "$ARCHIVE"
