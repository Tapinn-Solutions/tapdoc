#!/usr/bin/env bash
# Create Traefik basic-auth for phpMyAdmin + Postgres Adminer.
# Usage: bash /srv/repos/tapdoc/scripts/setup-db-admin-auth.sh 'YourStrongPassword'

set -euo pipefail

PROXY_DIR="${PROXY_DIR:-/srv/infra/proxy}"
USER="${DB_ADMIN_USER:-dbadmin}"
PASS="${1:-}"

if [[ -z "${PASS}" ]]; then
  echo "Usage: $0 'YourStrongPassword'" >&2
  exit 1
fi

if ! command -v htpasswd >/dev/null 2>&1; then
  echo "Installing apache2-utils for htpasswd..."
  sudo apt-get update && sudo apt-get install -y apache2-utils
fi

# File provider (dynamic/*.yml): use htpasswd output as-is — single $ only.
# Do NOT double $ here (that escaping is only for docker-compose labels).
AUTH_LINE=$(htpasswd -nbB "${USER}" "${PASS}")

mkdir -p "${PROXY_DIR}/dynamic"
cat >"${PROXY_DIR}/dynamic/basic-auth.yml" <<EOF
http:
  middlewares:
    db-admin-auth:
      basicAuth:
        users:
          - "${AUTH_LINE}"
EOF

chmod 600 "${PROXY_DIR}/dynamic/basic-auth.yml"
echo "Wrote ${PROXY_DIR}/dynamic/basic-auth.yml"
echo "User: ${USER}"
echo "Restart Traefik: cd ${PROXY_DIR} && docker compose restart traefik"
