# Add a Laravel app

## Overview

Dockerfiles live in the **Laravel application repo**. Compose + env examples live in **tapdoc**.

## Steps

### 1. Application repo

Copy from `templates/laravel/`:

- `Dockerfile.prod`
- `docker/` (`php.ini`, `www.conf`, `nginx.conf`, `supervisord-web.conf`, `entrypoint.sh`)
- `.dockerignore`

Commit and push. Ensure `public/`, Vite build, and Redis queue work as expected.

### 2. Scaffold fragment

```bash
cd /srv/repos/tapdoc   # or your local clone
bash scripts/add-app.sh my-app laravel
```

### 3. Edit compose

- Set `Host(\`myapp.example.com\`)`
- Point `context: ${MY_APP_REPO}` (add key to `stack/.env`)
- Add a `my_app_internal` network and MariaDB/MySQL/Redis services as needed
- Keep mem limits realistic for your VPS RAM

### 4. Register

In `stack/docker-compose.yml`:

```yaml
  - path: ../apps/my-app/docker-compose.yml
```

### 5. Env

- Fill `stack/env/my-app.env.example` → copy to `.env` on VPS
- `DB_HOST=mysql`, `REDIS_HOST=redis` when using services in the same fragment
- `DB_COLLATION=utf8mb4_unicode_ci`

### 6. DNS + deploy

A record → VPS IP, then:

```bash
bash /srv/repos/tapdoc/scripts/deploy.sh --build-only my-app-web
bash /srv/repos/tapdoc/scripts/deploy.sh --no-build
```

Health: nginx serves `/up` with 200.

## Multi-tenant wildcard

If the Laravel app creates tenant subdomains at runtime, follow [03-dns-domains-subdomains.md](./03-dns-domains-subdomains.md) (Cloudflare `*` + Traefik `le-dns`). Do not use HTTP-01 for `*.domain.com`.