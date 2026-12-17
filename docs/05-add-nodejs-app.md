# Add a Node.js / Next.js app

## Overview

Use `templates/node-nextjs/`. Prefer Next.js `output: 'standalone'` so the runner image stays small.

## Steps

1. Copy `Dockerfile` + `.dockerignore` into the app repo; enable standalone output.
2. `bash scripts/add-app.sh my-app node-nextjs`
3. Edit `apps/my-app/docker-compose.yml` — Host, build args (`NEXT_PUBLIC_*`), port **3000**.
4. Add include in `stack/docker-compose.yml`.
5. Add `stack/env/my-app.env.example` (`NEXTAUTH_*`, API URLs, etc.).
6. DNS A record → VPS; never publish host port 3000.
7. Deploy: `bash /srv/repos/tapdoc/scripts/deploy.sh --build-only my-app-web`

## Workers

For a separate worker process, add a second service reusing the same image with a different `command:` (e.g. `node worker.js`), on an internal network only if it has no public Host.

## Memory

Cap `mem_limit` (~256–384m). On 4 GB RAM, build one image at a time (`deploy.sh` uses `--parallel 1` by default).