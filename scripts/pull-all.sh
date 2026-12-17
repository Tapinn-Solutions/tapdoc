#!/usr/bin/env bash
# git pull tapdoc + optional application repos from stack/.env (*_REPO keys).

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
source "${SCRIPT_DIR}/lib.sh"

load_stack_env

git_pull_repo "${TAPDOC_REPO}" "tapdoc"
pull_application_repos

echo "==> All repos up to date"