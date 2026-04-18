#!/usr/bin/env bash
set -euo pipefail

# Run this script from the git checkout on the Hostinger server.
# Assumes: document root is ~/domains/valentinoclementi.com/public_html -> symlink to ./public

echo "→ Pulling latest main..."
git pull origin main

echo "→ Installing PHP dependencies..."
composer install --no-dev --optimize-autoloader --no-interaction

echo "→ Installing JS dependencies..."
if command -v npm >/dev/null 2>&1; then
    npm ci --omit=dev
    npm run build
else
    echo "   (npm not on server — expect build artifacts in git or upload separately)"
fi

echo "→ Clearing + warming caches..."
php artisan config:cache
php artisan route:cache
php artisan view:cache
php artisan statamic:stache:warm

echo "→ Running migrations..."
php artisan migrate --force

echo "→ Ensuring storage link..."
php artisan storage:link || true

echo "✓ Deploy complete."
