#!/usr/bin/env bash
# One-time VPS setup: clone tapdoc (if needed), sync proxy.
# Run as deploy user after bootstrap-server.sh:
#   git clone git@github.com:YOUR_ORG/tapdoc.git /srv/repos/tapdoc
#   bash /srv/repos/tapdoc/scripts/install-server.sh

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
source "${SCRIPT_DIR}/lib.sh"

require_cmd git
require_cmd docker

mkdir -p "${REPOS_DIR}" "${PROXY_DIR}" "${STACK_DIR}/env"

# Seed stack/.env early so GIT URLs can be read
if [[ ! -f "${STACK_DIR}/.env" ]]; then
  cp "${STACK_DIR}/.env.example" "${STACK_DIR}/.env"
  chmod 600 "${STACK_DIR}/.env"
  echo "Created ${STACK_DIR}/.env — edit git URLs and secrets before continuing if needed."
fi

load_stack_env

clone_if_missing() {
  local url="$1"
  local path="$2"
  local name="$3"

  if [[ -d "${path}/.git" ]]; then
    echo "==> ${name} already cloned at ${path}"
    return
  fi

  if [[ "${url}" == *YOUR_ORG* ]] || [[ -z "${url}" ]]; then
    echo "ERROR: Set ${name} git URL in ${STACK_DIR}/.env (see .env.example)" >&2
    exit 1
  fi

  echo "==> Cloning ${name} -> ${path}"
  git clone "${url}" "${path}"
}

# Ensure tapdoc itself is present (may already be this checkout)
if [[ ! -d "${TAPDOC_REPO}/.git" ]]; then
  clone_if_missing "${TAPDOC_GIT_URL:-}" "${TAPDOC_REPO}" "TAPDOC_GIT_URL"
fi

bash "${SCRIPT_DIR}/sync-proxy.sh"

# Optional: clone application repos when MY_APP_GIT_URL + MY_APP_REPO are set in stack/.env
if [[ -f "${STACK_DIR}/.env" ]]; then
  while IFS= read -r line; do
    [[ "${line}" =~ ^# ]] && continue
    [[ "${line}" =~ ^([A-Za-z0-9_]+)_REPO=(.*)$ ]] || continue
    repo_key="${BASH_REMATCH[1]}"
    repo_path="${BASH_REMATCH[2]}"
    repo_path="${repo_path%\"}"
    repo_path="${repo_path#\"}"
    [[ "${repo_key}" == "TAPDOC" ]] && continue
    git_url_var="${repo_key}_GIT_URL"
    git_url="${!git_url_var:-}"
    if [[ -n "${git_url}" && "${git_url}" != *YOUR_ORG* ]]; then
      clone_if_missing "${git_url}" "${repo_path}" "${git_url_var}"
    fi
  done <"${STACK_DIR}/.env"
fi

docker network create proxy_public 2>/dev/null || true

echo ""
echo "==> install-server complete"
echo "    1. Edit ${STACK_DIR}/.env and stack/env/*.env (per app)"
echo "    2. Add apps with: bash ${TAPDOC_DIR}/scripts/add-app.sh <slug> <template>"
echo "    3. Start Traefik: cd ${PROXY_DIR} && docker compose up -d"
echo "    4. bash ${TAPDOC_DIR}/scripts/setup-db-admin-auth.sh 'YourStrongPassword'"
echo "    5. bash ${TAPDOC_DIR}/scripts/deploy.sh"