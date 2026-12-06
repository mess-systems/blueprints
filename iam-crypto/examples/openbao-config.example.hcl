# Blueprint iam-crypto: EXAMPLE, not a running configuration.
# Fictional names under mess.systems.
# OpenBao server configuration: listener with TLS, integrated storage,
# two audit devices. Parameter names follow the OpenBao 2.7 documentation:
#   https://openbao.org/docs/configuration/listener/tcp/
#   https://openbao.org/docs/configuration/storage/raft/
#   https://openbao.org/docs/configuration/audit/
#
# Key material and credentials never sit in this file:
#   certificate and key files are delivered by the deployment role
#   the unseal token of an auto-unseal mechanism is passed in the environment

ui = true

# Both addresses are required when more than one listener or more than one
# Raft node is configured.
api_addr     = "https://secrets.iam.shared.svc.mess.systems"
cluster_addr = "https://dc1-shared-iam-openbao-prd-01:8201"

listener "tcp" {
  address          = "0.0.0.0:8200"
  tls_disable      = false
  tls_cert_file    = "/etc/openbao/tls/openbao.crt"
  tls_key_file     = "/etc/openbao/tls/openbao.key"
  tls_min_version  = "tls12"
  # Upper bound for any Transit request: 32 MiB by default.
  max_request_size = 33554432
}

storage "raft" {
  path    = "/var/lib/openbao/raft"
  node_id = "dc1-shared-iam-openbao-prd-01"
  # 1 is the highest performance mode and is recommended for production.
  performance_multiplier = 1
}

# Simple stage: no seal stanza. OpenBao uses the Shamir seal, 5 shares and a
# threshold of 3, and every node is unsealed by hand after a restart.
#
# Medium stage: an auto-unseal stanza is added. Built-in mechanisms in 2.7 are
# static, transit and kmip; pkcs11, awskms, azurekeyvault, gcpckms, ocikms and
# alicloudkms are installed as external KMS plugins.
#
# seal "transit" {
#   address         = "https://<second OpenBao instance>:8200"
#   key_name        = "shared-iam-openbao-unseal"
#   mount_path      = "transit/"
#   tls_ca_cert     = "/etc/openbao/tls/ca.crt"
#   disable_renewal = "false"
# }
#
# The address of the seal must be a different OpenBao instance: a cluster
# cannot unseal itself. The token for the seal is passed as BAO_TOKEN in the
# environment of the service, not in this file.

# Two audit devices. OpenBao answers a request only if at least one of them
# records it, and stops answering when none of them can.
audit "file" "local" {
  description = "Local audit file, collected by the node agent."
  options {
    file_path = "/var/log/openbao/audit.log"
  }
}

audit "syslog" "wazuh" {
  description = "Second audit device: syslog to the SIEM collector."
  options {
    facility = "AUTH"
    tag      = "openbao"
  }
}
