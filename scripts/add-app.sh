#!/usr/bin/env bash
# Scaffold a new app compose fragment from a template.
#
# Usage: add-app.sh <slug> <template>
#   slug: my-app
#   template: laravel | node-nextjs | python-fastapi

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
source "${SCRIPT_DIR}/lib.sh"

SLUG="${1:-}"
TEMPLATE="${2:-}"

usage() {
  echo "Usage: add-app.sh <slug> <template>"
  echo "  slug: my-app"
  echo "  template: laravel | node-nextjs | python-fastapi"
  exit 1
}

[[ -n "${SLUG}" && -n "${TEMPLATE}" ]] || usage

case "${TEMPLATE}" in
  laravel|node-nextjs|python-fastapi) ;;
  *)
    echo "Unknown template: ${TEMPLATE}" >&2
    usage
    ;;
esac

if [[ ! "${SLUG}" =~ ^[a-z0-9]([a-z0-9-]*[a-z0-9])?$ ]]; then
  echo "ERROR: slug must be lowercase alphanumeric with optional hyphens" >&2
  exit 1
fi

SRC="${TAPDOC_DIR}/templates/${TEMPLATE}"
DEST="${TAPDOC_DIR}/apps/${SLUG}"

if [[ ! -d "${SRC}" ]]; then
  echo "ERROR: template not found: ${SRC}" >&2
  exit 1
fi

if [[ -e "${DEST}" ]]; then
  echo "ERROR: already exists: ${DEST}" >&2
  exit 1
fi

mkdir -p "${DEST}"

# Copy compose snippet as the app fragment; leave Dockerfiles in template for the app repo
if [[ -f "${SRC}/docker-compose.snippet.yml" ]]; then
  sed "s/APP_SLUG/${SLUG}/g; s/\${APP_REPO}/\${APP_REPO}/g" \
    "${SRC}/docker-compose.snippet.yml" >"${DEST}/docker-compose.yml"
  # Replace placeholder Host and service name tokens
  sed -i "s/CHANGE_DOMAIN/CHANGE_ME.${SLUG}.example/g" "${DEST}/docker-compose.yml" 2>/dev/null \
    || sed -i '' "s/CHANGE_DOMAIN/CHANGE_ME.${SLUG}.example/g" "${DEST}/docker-compose.yml"
  sed -i "s/APP_SLUG/${SLUG}/g" "${DEST}/docker-compose.yml" 2>/dev/null \
    || sed -i '' "s/APP_SLUG/${SLUG}/g" "${DEST}/docker-compose.yml"
fi

# Seed env example
ENV_EXAMPLE="${STACK_DIR}/env/${SLUG}.env.example"
if [[ ! -f "${ENV_EXAMPLE}" ]]; then
  cat >"${ENV_EXAMPLE}" <<EOF
# ${SLUG} — copy to ${SLUG}.env on the VPS (chmod 600)
# Fill secrets; never commit the real .env
EOF
  echo "Created ${ENV_EXAMPLE}"
fi

echo ""
echo "==> Created apps/${SLUG}/ from templates/${TEMPLATE}"
echo ""
echo "Next steps:"
echo "  1. Copy templates/${TEMPLATE}/Dockerfile* (+ docker/) INTO the application git repo"
echo "  2. Edit apps/${SLUG}/docker-compose.yml — set Host(), build context, env_file"
echo "  3. Add to stack/docker-compose.yml:"
echo "       - path: ../apps/${SLUG}/docker-compose.yml"
echo "  4. Add DNS A record → VPS IP; wait for propagation"
echo "  5. Add APP_REPO=/srv/repos/<lowercase-name> to stack/.env"
echo "  6. See templates/PROJECT_CHECKLIST.md and docs/04–06"
echo "  7. Deploy: bash ${TAPDOC_DIR}/scripts/deploy.sh"
