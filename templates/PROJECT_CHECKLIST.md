# Project checklist — add any app to tapdoc

Use this when wiring a new project into the tapDoc Docker platform.

## 1. Application repo (NOT tapdoc)

- [ ] Add `Dockerfile.prod` (Laravel) or `Dockerfile` (Node/Python) from `templates/<stack>/`
- [ ] Add supporting `docker/` files and `.dockerignore` as needed
- [ ] Commit and push; clone path on VPS will be `/srv/repos/<lowercase-name>`
- [ ] Health endpoint ready (`/up` Laravel, `/` or app route Node, `/health` FastAPI)

## 2. tapdoc repo

- [ ] `bash scripts/add-app.sh <slug> <laravel|node-nextjs|python-fastapi>`
- [ ] Edit `apps/<slug>/docker-compose.yml` — Host rule, ports, networks, mem limits
- [ ] Register include in `stack/docker-compose.yml`
- [ ] Add `stack/env/<slug>.env.example` (placeholders only)
- [ ] Document `MY_APP_REPO` / `MY_APP_GIT_URL` keys in `stack/.env.example` if permanent

## 3. DNS & Traefik

- [ ] A record → VPS public IP (avoid awkward reserved subdomain names)
- [ ] Traefik labels only — **no** `ports:` publish on app containers
- [ ] `secure-headers@file` middleware; basic-auth for admin UIs

## 4. Secrets (VPS only)

- [ ] Copy `*.env.example` → `*.env`, chmod 600
- [ ] Never commit `.env` or real passwords
- [ ] Match DB passwords between compose `.env` and app env files

## 5. Deploy

- [ ] `bash /srv/repos/tapdoc/scripts/pull-all.sh` (or full `deploy.sh`)
- [ ] Sequential build if RAM is tight: `deploy.sh --build-only <service>`
- [ ] Verify `docker compose ps` and HTTPS in browser

## Networks

- Join `proxy_public` (external) for any public Host
- Join `<slug>_internal` only for DB/cache between services in that app
- Declare the same network names in the fragment so Compose include merges them