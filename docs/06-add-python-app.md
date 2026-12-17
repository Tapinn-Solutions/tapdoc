# Add a Python FastAPI app

## Overview

Use `templates/python-fastapi/`. API listens on **8000** and must expose `GET /health`.

## Steps

1. Copy `Dockerfile` + `.dockerignore` into the API repo (`requirements.txt` or installable package).
2. `bash scripts/add-app.sh my-api python-fastapi`
3. Edit compose — Host, env_file, optional DB network + volume.
4. Include in `stack/docker-compose.yml`.
5. Env example under `stack/env/`; match passwords with any Postgres service you add.
6. DNS + deploy (`--build-only my-api-api` or your service name).

## Optional frontend

If the UI is Next.js, add a **second** fragment (or second service) with the Node template and a different Host. Share an internal network for server-to-server calls; browsers talk via public HTTPS hosts.

## Example layout

- `my-api-api` on `api.example.com:8000` (via Traefik)
- `my-app-web` on `app.example.com:3000`
- Shared `my_app_internal` for Postgres + Redis