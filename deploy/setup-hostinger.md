# Hostinger first-time setup

## Prerequisites
- Hostinger Business or Cloud plan (SSH access enabled)
- Domain `valentinoclementi.com` attached to the plan
- SSH key added to Hostinger account

## Steps

### 1. SSH into Hostinger
```bash
ssh -p <port> <user>@<host>
```
(Port, user, host from Hostinger → SSH Access page.)

### 2. Clone the repo
```bash
cd ~/domains/valentinoclementi.com
mkdir -p app
cd app
git clone git@github.com:<your-user>/valentinoclementi.git .
```

### 3. Point document root at `public/`
Remove default `public_html` if present, then symlink:
```bash
cd ~/domains/valentinoclementi.com
rm -rf public_html
ln -s app/public public_html
```

If Hostinger UI blocks symlink document root, configure document root via Hostinger → Domains → Advanced → Document root → set to `domains/valentinoclementi.com/app/public`.

### 4. Install dependencies
```bash
cd ~/domains/valentinoclementi.com/app
composer install --no-dev --optimize-autoloader
npm ci
npm run build
```

### 5. Configure environment
```bash
cp .env.production.example .env
nano .env
# Fill APP_KEY, DB path, SMTP creds, APP_URL=https://valentinoclementi.com
php artisan key:generate
```

### 6. SQLite database
```bash
touch database/database.sqlite
php artisan migrate --force
```

### 7. Storage permissions
```bash
chmod -R 775 storage bootstrap/cache
php artisan storage:link
```

### 8. Create admin user
```bash
php please make:user
```

### 9. Statamic cache
```bash
php artisan statamic:stache:warm
php artisan config:cache
php artisan route:cache
php artisan view:cache
```

### 10. Laravel scheduler cron
In Hostinger → Advanced → Cron Jobs, add:
```
* * * * * cd ~/domains/valentinoclementi.com/app && php artisan schedule:run >> /dev/null 2>&1
```

### 11. SSL
Hostinger → SSL → install free Let's Encrypt for `valentinoclementi.com` and `www.valentinoclementi.com`.

### 12. Force HTTPS
Add to `public/.htaccess` top, below `RewriteEngine On`:
```
RewriteCond %{HTTPS} off
RewriteRule ^(.*)$ https://%{HTTP_HOST}%{REQUEST_URI} [L,R=301]
```
