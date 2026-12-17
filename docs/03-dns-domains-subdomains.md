# DNS, domains, and subdomains

## Pattern (single hostname)

1. Create an **A record** at your DNS provider pointing the hostname to the VPS public IPv4.
2. Add Traefik labels on the service — **no** `ports: "80:80"` on app containers.
3. Wait for DNS propagation; Traefik Let’s Encrypt **HTTP-01** (`le`) issues the cert automatically.

## Traefik label template (exact host)

```yaml
labels:
  - traefik.enable=true
  - traefik.docker.network=proxy_public
  - traefik.http.routers.MYAPP.rule=Host(`app.example.com`)
  - traefik.http.routers.MYAPP.entrypoints=websecure
  - traefik.http.routers.MYAPP.tls.certresolver=le
  - traefik.http.routers.MYAPP.middlewares=secure-headers@file
  - traefik.http.services.MYAPP.loadbalancer.server.port=80
```

Router and service names must be unique across the stack.

## Optional: apex ↔ www redirect

Add a `redirectRegex` middleware in `infra/proxy/dynamic/middlewares.yml` (synced to `/srv/infra/proxy`), for example:

```yaml
    example-www-apex:
      redirectRegex:
        regex: "^https://www\\.example\\.com/(.*)"
        replacement: "https://example.com/${1}"
        permanent: true
```

Attach the middleware to the relevant router via `traefik.http.routers.MYAPP.middlewares=...`.

## Wildcard / multi-tenant (DNS-01)

Apps that create tenant subdomains at runtime (e.g. `tenant1.example.com`) need a wildcard certificate. HTTP-01 cannot issue `*.example.com`. Use the Cloudflare DNS challenge:

### Cloudflare DNS (one-time)

| Record | Type | Target | Proxy |
|--------|------|--------|-------|
| `example.com` | A | VPS public IPv4 | DNS only until certs issue |
| `www` | A or CNAME | VPS / apex | DNS only until certs issue |
| `*` | A | VPS public IPv4 | DNS only until certs issue |

After Let’s Encrypt succeeds, proxied (orange-cloud) mode is fine with Cloudflare SSL mode **Full (strict)**.

### Traefik DNS-01 (`le-dns`)

1. Create a Cloudflare API token: **Zone → DNS → Edit** for your zone only.
2. On the VPS: `/srv/infra/proxy/.env` → `CF_DNS_API_TOKEN=...` (chmod 600).
3. Sync + restart Traefik:
   ```bash
   bash /srv/repos/tapdoc/scripts/sync-proxy.sh
   cd /srv/infra/proxy && docker compose up -d
   ```
4. App labels use `tls.certresolver=le-dns` with:
   ```yaml
   - traefik.http.routers.APP.tls.domains[0].main=example.com
   - traefik.http.routers.APP.tls.domains[0].sans=*.example.com
   - traefik.http.routers.APP.rule=Host(`www.example.com`) || HostRegexp(`^.+\.example\.com$`)
   ```

Both `le` and `le-dns` share `/letsencrypt/acme.json`.

### Tenant provisioning (no per-tenant DNS)

With a wildcard A record and Traefik `HostRegexp`, new tenants can be reachable as soon as the application provisions them — no new DNS rows per tenant.

## DNS provider notes

Some providers reserve awkward subdomain names (notably **`phpmyadmin`**). Prefer short aliases like `pma`, `db`, or `pg`.

## Certs

- Resolvers: `le` (HTTP-01), `le-dns` (Cloudflare DNS-01) — see `infra/proxy/traefik.yml`
- Storage: `/srv/infra/proxy/acme.json` (mode 600)
- HTTP entrypoint redirects to HTTPS; HTTP-01 challenge still uses `:80`
- Email for LE: `admin@example.com` (configure in `traefik.yml`)

If a cert fails: check DNS, firewall 80/443, Traefik logs (`docker logs traefik`), Cloudflare token permissions, and that only one process binds 80/443.