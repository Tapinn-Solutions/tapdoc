# Agent instructions for tapDoc

When user asks to "set up project X according to global Docker configs":

1. Read templates/PROJECT_CHECKLIST.md and matching templates/<stack>/
2. Add Dockerfile.prod (or Dockerfile) INTO the application repo
3. Add apps/<slug>/docker-compose.yml fragment HERE
4. Register include in stack/docker-compose.yml
5. Add stack/env/<slug>.env.example
6. Document DNS A records
7. Never put secrets in git
8. Domains route via Traefik labels only — no host port publish
9. Use lowercase clone paths under /srv/repos/

## Extra rules

- This repo path on the VPS is always `/srv/repos/tapdoc`.
- Deploy entrypoint: `bash /srv/repos/tapdoc/scripts/deploy.sh`
- Traefik lives at `/srv/infra/proxy` (synced via `scripts/sync-proxy.sh`); preserve `acme.json` and `dynamic/basic-auth.yml`.
- Do not put platform compose/scripts inside application repos.
- Compose project name is `production-stack` (`stack/docker-compose.yml`). Shared networks merge across `include:` fragments by name.
- Templates: `laravel`, `node-nextjs`, `python-fastapi`. Prefer `scripts/add-app.sh <slug> <template>`.
- JSON/env secrets stay as `CHANGE_ME` in examples; real values only on the VPS.