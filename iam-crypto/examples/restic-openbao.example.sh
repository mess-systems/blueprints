#!/bin/sh
# Blueprint iam-crypto: EXAMPLE, not a running configuration.
# Fictional names under mess.systems.
# The Restic repository password is read from OpenBao at run time. It is never
# written to the backup storage, to the repository or to a file on the host.
# Restic derives the encryption and authentication keys from this password:
# https://restic.readthedocs.io/en/stable/100_references.html
#
# Credentials never sit in this file:
#   BAO_ADDR   https://secrets.iam.shared.svc.mess.systems
#   BAO_TOKEN  short-lived token of the backup job, set just before the run
#
# Losing the password means losing the backups, so the secret itself is backed
# up with the OpenBao snapshot, not with the Restic repository.

set -eu

REPO="${RESTIC_REPOSITORY:-s3:https://objects.data.shared.svc.mess.systems/shared-infra-backup-prd}"
# Path grammar of the secrets conventions: <mount>/<domain>/<capability>/<env>/<item>
SECRET_PATH="${RESTIC_PASSWORD_PATH:-shared/infra/backup/prd/shared-data-postgres}"
SOURCE="${1:-/var/lib/postgresql/data}"

export RESTIC_REPOSITORY="${REPO}"
RESTIC_PASSWORD="$(bao kv get -field=password "${SECRET_PATH}")"
export RESTIC_PASSWORD

restic backup "${SOURCE}"
