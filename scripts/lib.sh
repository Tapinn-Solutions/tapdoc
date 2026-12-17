#!/usr/bin/env bash
# Shared helpers for VPS deploy scripts (tapdoc).

set -euo pipefail

SCRIPTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TAPDOC_DIR="$(cd "${SCRIPTS_DIR}/.." && pwd)"
STACK_DIR="${STACK_DIR:-${TAPDOC_DIR}/stack}"
PROXY_DIR="${PROXY_DIR:-/srv/infra/proxy}"
REPOS_DIR="${REPOS_DIR:-/srv/repos}"

load_stack_env() {
  if [[ -f "${STACK_DIR}/.env" ]]; then
    set -a
    # shellcheck disable=SC1091
    source "${STACK_DIR}/.env"
    set +a
  fi

  TAPDOC_REPO="${TAPDOC_REPO:-${TAPDOC_DIR}}"
  export TAPDOC_REPO
}

require_cmd() {
  command -v "$1" >/dev/null 2>&1 || {
    echo "Missing command: $1" >&2
    exit 1
  }
}

git_pull_repo() {
  local path="$1"
  local name="$2"

  if [[ ! -d "${path}" ]]; then
    echo "==> skip git pull ${name} (${path}) — directory missing"
    return 0
  fi

  # Zip / rsync deploys: directory exists but is not a git checkout
  if [[ ! -d "${path}/.git" ]]; then
    echo "==> skip git pull ${name} (${path}) — no .git (zip/manual deploy OK)"
    return 0
  fi

  echo "==> git pull ${name} (${path})"
  if ! git -C "${path}" fetch origin; then
    echo "WARN: git fetch failed for ${name} — continuing with existing tree" >&2
    return 0
  fi
  if ! git -C "${path}" pull --ff-only; then
    echo "WARN: git pull --ff-only failed for ${name} — continuing with existing tree" >&2
    return 0
  fi
}

# Pull any *_REPO paths defined in stack/.env (excluding TAPDOC_REPO).
pull_application_repos() {
  if [[ ! -f "${STACK_DIR}/.env" ]]; then
    return 0
  fi
  while IFS= read -r line; do
    [[ "${line}" =~ ^# ]] && continue
    [[ "${line}" =~ ^([A-Za-z0-9_]+)_REPO=(.*)$ ]] || continue
    local key="${BASH_REMATCH[1]}"
    local val="${BASH_REMATCH[2]}"
    val="${val%\"}"
    val="${val#\"}"
    [[ -z "${val}" ]] && continue
    git_pull_repo "${val}" "${key}"
  done <"${STACK_DIR}/.env"
}