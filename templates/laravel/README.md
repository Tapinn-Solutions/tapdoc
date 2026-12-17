# Laravel template (generic)

## Split of responsibility

| What | Where |
|------|--------|
| `Dockerfile.prod`, `docker/*`, `.dockerignore` | **Application git repo** (cloned under `/srv/repos/`) |
| `docker-compose.yml` fragment | **This repo** → `apps/<slug>/` |
| Secrets | `stack/env/<slug>.env` on the VPS only |

## Quick start

1. Copy `Dockerfile.prod`, `docker/`, and `.dockerignore` into the Laravel app repo; commit and push.
2. From tapdoc: `bash scripts/add-app.sh my-app laravel`
3. Edit `apps/my-app/docker-compose.yml` (Host rule, DB network if needed).
4. Add include line in `stack/docker-compose.yml`.
5. Set `APP_REPO=/srv/repos/my-app` (or your path) in `stack/.env`.
6. Point DNS A record at the VPS; deploy.

See `docs/04-add-laravel-app.md` and `templates/PROJECT_CHECKLIST.md`.
