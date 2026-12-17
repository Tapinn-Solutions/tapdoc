# tapDoc

*General-purpose VPS Docker deployment platform by Tapinn Solutions Pvt Ltd.*

This repo is **not** part of any single application. It owns Traefik, the modular compose stack, deploy scripts, and templates. Application code lives in separate repos under `/srv/repos/`.

## Why a separate repo?

- Infra changes deploy without touching application git history
- New apps are added by dropping a compose fragment under `apps/` and an `include:` line
- AI agents (and humans) have one place for how to run things on the VPS

## VPS layout

```
/srv/repos/tapdoc/          ← this repo
/srv/repos/<app-name>/      ← application repos (lowercase paths)
/srv/infra/proxy/           ← Traefik runtime (synced from infra/proxy; acme.json stays here)
/srv/backups/
```

## Quick start (new VPS)

1. As root: `bash bootstrap-server.sh`
2. As `deploy`: clone this repo to `/srv/repos/tapdoc`
3. Edit `stack/.env` git URLs, then: `bash scripts/install-server.sh`
4. Fill `stack/.env` and `stack/env/<app>.env` secrets
5. Start Traefik: `cd /srv/infra/proxy && docker compose up -d`
6. `bash scripts/setup-db-admin-auth.sh 'StrongPassword'` (if using db-admin)
7. `bash scripts/deploy.sh`

Daily: push app/infra changes → on VPS run `bash /srv/repos/tapdoc/scripts/deploy.sh`

## Docs

| Doc | Topic |
|-----|--------|
| [AGENTS.md](./AGENTS.md) | Instructions for AI agents wiring new projects |
| [docs/01-architecture.md](./docs/01-architecture.md) | Traefik, networks, repo split |
| [docs/02-server-bootstrap.md](./docs/02-server-bootstrap.md) | Bootstrap + install |
| [docs/03-dns-domains-subdomains.md](./docs/03-dns-domains-subdomains.md) | DNS + Traefik Host labels |
| [docs/04-add-laravel-app.md](./docs/04-add-laravel-app.md) | Laravel |
| [docs/05-add-nodejs-app.md](./docs/05-add-nodejs-app.md) | Next.js / Node |
| [docs/06-add-python-app.md](./docs/06-add-python-app.md) | FastAPI |
| [docs/07-deploy-workflow.md](./docs/07-deploy-workflow.md) | Daily deploy |
| [docs/08-db-admin.md](./docs/08-db-admin.md) | phpMyAdmin + Adminer |

## Add a new app

```bash
bash scripts/add-app.sh my-app laravel   # or node-nextjs | python-fastapi
```

Then follow `templates/PROJECT_CHECKLIST.md`.

---

**Maintained by Tapinn Solutions Pvt Ltd** · Released under the [MIT License](./LICENSE).