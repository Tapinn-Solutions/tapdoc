#!/usr/bin/env bash
# Sync infra/proxy from tapdoc git → /srv/infra/proxy.
# Preserves production secrets: acme.json and dynamic/basic-auth.yml.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
source "${SCRIPT_DIR}/lib.sh"

require_cmd rsync
require_cmd mkdir

SRC="${TAPDOC_DIR}/infra/proxy"

echo "==> Sync Traefik: ${SRC} -> ${PROXY_DIR}"
mkdir -p "${PROXY_DIR}/dynamic"

# Preserve live secrets while updating compose + static config + middlewares
rsync -a \
  --exclude 'acme.json' \
  --exclude '.env' \
  --exclude 'dynamic/basic-auth.yml' \
  "${SRC}/" "${PROXY_DIR}/"

if [[ ! -f "${PROXY_DIR}/acme.json" ]]; then
  touch "${PROXY_DIR}/acme.json"
  chmod 600 "${PROXY_DIR}/acme.json"
fi

if [[ ! -f "${PROXY_DIR}/.env" && -f "${PROXY_DIR}/.env.example" ]]; then
  cp "${PROXY_DIR}/.env.example" "${PROXY_DIR}/.env"
  chmod 600 "${PROXY_DIR}/.env"
  echo "Created ${PROXY_DIR}/.env — set CF_DNS_API_TOKEN for wildcard DNS-01 certs."
fi

if [[ ! -f "${PROXY_DIR}/dynamic/basic-auth.yml" ]]; then
  echo "NOTE: Create ${PROXY_DIR}/dynamic/basic-auth.yml before using phpMyAdmin/Adminer:"
  echo "  bash ${TAPDOC_DIR}/scripts/setup-db-admin-auth.sh 'YourStrongPassword'"
fi

echo "==> Proxy sync complete"
echo "    Start/restart: cd ${PROXY_DIR} && docker compose up -d"
