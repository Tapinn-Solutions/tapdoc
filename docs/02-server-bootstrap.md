# Server bootstrap

## 1. Root bootstrap

On a fresh Ubuntu 24.04 VPS (as root):

```bash
# Upload or curl bootstrap-server.sh, then:
bash bootstrap-server.sh
```

This installs packages, creates `deploy` user, 4 GB swap, Docker, UFW (22/80/443), `/srv/{infra/proxy,repos,backups}`, and `proxy_public` network.

End message:

> Clone tapdoc to /srv/repos/tapdoc then run scripts/install-server.sh

## 2. Clone platform repo

```bash
su - deploy
mkdir -p /srv/repos
git clone git@github.com:YOUR_ORG/tapdoc.git /srv/repos/tapdoc
```

Ensure deploy can SSH to your git host (deploy key or agent).

## 3. install-server.sh

```bash
cd /srv/repos/tapdoc
cp stack/.env.example stack/.env
# Edit git URLs
nano stack/.env
bash scripts/install-server.sh
```

This will:

- Ensure tapdoc is cloned (or use the current checkout)
- Sync Traefik config to `/srv/infra/proxy` (create empty `acme.json`)
- Optionally clone app repos when `MY_APP_GIT_URL` + `MY_APP_REPO` are set
- Ensure `proxy_public` exists

## 4. Secrets + Traefik + deploy

```bash
nano stack/.env
# Per app: cp stack/env/<slug>.env.example stack/env/<slug>.env
bash scripts/add-app.sh my-app laravel   # first app, if not done yet
nano stack/env/my-app.env
cd /srv/infra/proxy && docker compose up -d
bash /srv/repos/tapdoc/scripts/setup-db-admin-auth.sh 'YourStrongPassword'
bash /srv/repos/tapdoc/scripts/deploy.sh
```

DNS A records must already point at the VPS before LE challenges succeed.