#!/usr/bin/env bash
# Full deploy: (optional) git pull → sync proxy → build → up.
#
# Usage (on VPS):
#   bash /srv/repos/tapdoc/scripts/deploy.sh
#   bash /srv/repos/tapdoc/scripts/deploy.sh --build-only my-app-web
#   bash /srv/repos/tapdoc/scripts/deploy.sh --no-build
#   bash /srv/repos/tapdoc/scripts/deploy.sh --skip-pull --build-only my-app-web

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
source "${SCRIPT_DIR}/lib.sh"

BUILD_ONLY=""
NO_BUILD=0
SKIP_PULL=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --build-only)
      BUILD_ONLY="${2:-}"
      shift 2
      ;;
    --no-build)
      NO_BUILD=1
      shift
      ;;
    --skip-pull)
      SKIP_PULL=1
      shift
      ;;
    *)
      echo "Unknown arg: $1" >&2
      exit 1
      ;;
  esac
done

require_cmd docker
require_cmd git

if [[ "${SKIP_PULL}" -eq 0 ]]; then
  bash "${SCRIPT_DIR}/pull-all.sh"
else
  echo "==> Skipping git pull (--skip-pull)"
fi
bash "${SCRIPT_DIR}/sync-proxy.sh"
load_stack_env

cd "${STACK_DIR}"

if [[ "${NO_BUILD}" -eq 0 ]]; then
  if [[ -n "${BUILD_ONLY}" ]]; then
    echo "==> docker compose build ${BUILD_ONLY}"
    docker compose build "${BUILD_ONLY}"
  else
    echo "==> docker compose build (parallel limit 1 — RAM-safe)"
    docker compose build --parallel 1
  fi
fi

echo "==> docker compose up -d"
docker compose up -d

echo "==> Status"
docker compose ps

echo ""
echo "Deploy finished. Logs: cd ${STACK_DIR} && docker compose logs -f --tail=50"