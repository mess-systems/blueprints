#!/bin/sh
# Blueprint iam-crypto: EXAMPLE, not a running configuration.
# Fictional names under mess.systems.
# Bind the key of a LUKS2 volume to TPM 2.0 and add a recovery key.
# Official form:
#   https://www.freedesktop.org/software/systemd/man/latest/systemd-cryptenroll.html
#
# Requirements of the built-in TPM-backed full disk encryption on Ubuntu:
# UEFI Secure Boot, TPM 2.0 and IOMMU. External I2C and SPI TPM modules are
# not supported.
#
# The recovery key printed by systemd-cryptenroll is written to OpenBao for a
# server and escrowed in Fleet for a workstation. It is never left in the
# terminal history, in the repository or on the same disk.

set -eu

DEVICE="${1:-/dev/nvme0n1p3}"

# 1. Recovery key first. It is needed when the hardware, the firmware or the
#    boot settings change, and when the TPM is cleared.
systemd-cryptenroll "${DEVICE}" --recovery-key

# 2. TPM2 slot bound to PCR 7, the Secure Boot state. The default of
#    --tpm2-pcrs is an empty list, which binds to no PCR at all, so the list
#    is always given explicitly.
# 3. A PIN makes the TPM a second factor: a compromised TPM alone does not
#    release the volume key.
systemd-cryptenroll "${DEVICE}" \
  --tpm2-device=auto \
  --tpm2-pcrs=7:sha256 \
  --tpm2-with-pin=yes

# 4. Replacing an existing TPM2 binding: the new slot is enrolled first and
#    only then the old one is wiped.
# systemd-cryptenroll "${DEVICE}" \
#   --wipe-slot=tpm2 \
#   --tpm2-device=auto \
#   --unlock-tpm2-device=auto

# 5. Wiping every slot is refused by the tool, so a volume cannot be locked
#    out by accident.
# systemd-cryptenroll "${DEVICE}" --wipe-slot=all
