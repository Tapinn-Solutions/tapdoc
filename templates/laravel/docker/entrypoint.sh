#!/bin/sh
set -e
cd /var/www/html
php artisan config:cache 2>/dev/null || true
php artisan route:cache 2>/dev/null || true
php artisan view:cache 2>/dev/null || true
exec "$@"
