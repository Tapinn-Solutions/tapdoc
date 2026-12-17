# Architecture

## High level

```
Internet
   │
   ▼
┌──────────────────────────────┐
│  Traefik (:80/:443)          │  /srv/infra/proxy
│  LE certs (acme.json)        │  network: proxy_public
└────────────┬─────────────────┘
             │ Host() rules
     ┌───────┴───────────┬──────────────┐
     ▼                   ▼              ▼
  my-app-web        my-api-api      db-admin (optional)
  my-app.example    api.example     pma / db.example
     │                   │
     └── my_app_internal ┘
         mysql / redis / postgres
```

## Repo split

| Repo | Role |
|------|------|
| `tapdoc` | Traefik config, compose fragments, scripts, templates, docs |
| `<app-name>` | Application source and Dockerfiles (`Dockerfile.prod` or `Dockerfile`) |

Build contexts point at `/srv/repos/<app-name>` via `stack/.env` (`MY_APP_REPO=...`).

## Modular compose

`stack/docker-compose.yml` lists `include:` paths only:

```yaml
include:
  - path: ../apps/db-admin/docker-compose.yml
  - path: ../apps/<slug>/docker-compose.yml
```

All fragments share project name `production-stack`. Networks with the same name merge. Database volumes live in the fragment that owns the DB service.

## Networks

| Network | Purpose |
|---------|---------|
| `proxy_public` | External; Traefik + any public Host |
| `<slug>_internal` | Optional; DB/cache between services in one app stack |

Apps never publish host ports for HTTP — Traefik routes by `Host()` labels.