# Deploy workflow

## Daily loop

1. Develop and push to each **application** repo (and/or **tapdoc** for infra).
2. SSH as `deploy` on the VPS.
3. Run:

```bash
bash /srv/repos/tapdoc/scripts/deploy.sh
```

That script:

1. `pull-all.sh` — ff-only pull of tapdoc + any `*_REPO` paths in `stack/.env`
2. `sync-proxy.sh` — refresh Traefik files (keeps `acme.json` / `basic-auth.yml`)
3. `docker compose build --parallel 1` (RAM-safe) unless skipped
4. `docker compose up -d` from `stack/`

## Flags

```bash
bash scripts/deploy.sh --build-only my-app-web
bash scripts/deploy.sh --no-build          # config / env / new non-built services only
bash scripts/deploy.sh --skip-pull --build-only my-app-web
# --skip-pull: do not git pull any repo (use after zip/rsync upload, or when git auth fails)
```

## Zip / no-git app deploy

1. Upload and extract the app into `/srv/repos/my-app` (must contain `Dockerfile` or `Dockerfile.prod`).
2. Ensure secrets are in `/srv/repos/tapdoc/stack/env/my-app.env` (not in the zip).
3. Rebuild without pulling git:

```bash
bash /srv/repos/tapdoc/scripts/deploy.sh --skip-pull --build-only my-app-web
```

`git_pull_repo` skips directories with no `.git` folder, and treats fetch/auth failures as warnings so one broken remote does not block the whole deploy.

## Platform repo vs application repos

Platform compose, Traefik, and scripts live in **tapdoc**. Changing DNS, adding an app fragment, or fixing deploy scripts means push **this** repo.

Push an application repo only when that app’s code or Dockerfiles change.

## Rollback

```bash
cd /srv/repos/<app>
git log -5 --oneline
git checkout <good-sha>
bash /srv/repos/tapdoc/scripts/deploy.sh --build-only <service>
```

Or revert the commit on your git host and re-run `deploy.sh`.