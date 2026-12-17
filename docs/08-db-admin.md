# Database admin UIs

tapDoc ships an optional [`apps/db-admin/`](../apps/db-admin/) compose fragment with **phpMyAdmin** (MySQL/MariaDB) and **Adminer** (PostgreSQL and others). Both use Traefik TLS plus `secure-headers@file` and **`db-admin-auth@file`**.

## Configure before deploy

1. Edit [`apps/db-admin/docker-compose.yml`](../apps/db-admin/docker-compose.yml):
   - Replace `pma.example.com` and `db.example.com` in Traefik `Host()` rules with your hostnames.
   - Set `PMA_HOST` / `ADMINER_DEFAULT_SERVER` to match DB service names on your app’s internal network.
   - Uncomment `networks` blocks and set `external: true` + `name: production-stack_<slug>_internal` to match your app fragment.
2. Add DNS **A** records for those hostnames → VPS public IP.
3. Avoid reserved subdomain names at some DNS hosts (e.g. prefer `pma` or `db` over `phpmyadmin`).

| URL (example) | Tool | Backend |
|---------------|------|---------|
| https://pma.example.com | phpMyAdmin | Your MariaDB/MySQL service |
| https://db.example.com | Adminer | Your PostgreSQL (or other) service |

## Basic auth setup

```bash
bash /srv/repos/tapdoc/scripts/setup-db-admin-auth.sh 'YourStrongPassword'
cd /srv/infra/proxy && docker compose restart traefik
```

Writes `/srv/infra/proxy/dynamic/basic-auth.yml` (gitignored). Default user: `dbadmin` (override with `DB_ADMIN_USER`).

**File provider:** htpasswd hashes must use **single `$`** characters. Do not double them (`$$` is only for Compose label strings). Prefer the setup script.

## Security notes

- Use a strong unique password; do not commit `basic-auth.yml`.
- Admin UIs are powerful — consider VPN or SSH tunnel long-term if exposure is a concern.
- phpMyAdmin/Adminer still require database credentials after basic auth passes.