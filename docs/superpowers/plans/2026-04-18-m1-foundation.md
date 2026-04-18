# M1 — Foundation Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Bootstrap Statamic 5 + Laravel 11 project, local dev via XAMPP, Hostinger deploy pipeline, domain + SSL, minimal home page visible end-to-end.

**Architecture:** Fresh Laravel 11 project with Statamic 5 installed. Document root → `public/`. Local dev served by XAMPP (Apache + PHP 8.2+) pointing at project `public/`. Git repo initialized with deploy workflow to Hostinger via SSH.

**Tech Stack:** PHP 8.2+, Composer 2, Laravel 11, Statamic 5, Node 20+, Vite 5, Git.

**Spec reference:** [docs/superpowers/specs/2026-04-18-valentinoclementi-website-design.md](../specs/2026-04-18-valentinoclementi-website-design.md) §1–§3, §13.

---

## Prerequisites (verify before Task 1)

- [ ] **Verify PHP version**

Run: `php -v`
Expected: `PHP 8.2.x` or newer. If lower, upgrade XAMPP PHP or install PHP 8.2+ separately.

- [ ] **Verify Composer**

Run: `composer --version`
Expected: `Composer version 2.x.x`. Install from https://getcomposer.org if missing.

- [ ] **Verify Node**

Run: `node --version`
Expected: `v20.x` or newer.

- [ ] **Verify Git**

Run: `git --version`
Expected: `git version 2.x`.

- [ ] **Verify Hostinger plan supports Laravel**

Log into Hostinger control panel → hosting plan page. Confirm: Business or Cloud plan, SSH access enabled, PHP 8.2 selectable. If Starter plan, upgrade before proceeding.

- [ ] **Verify domain ownership**

Log into Hostinger → Domains. Confirm `valentinoclementi.com` listed and managed on same account as hosting plan. Note DNS nameservers.

---

## Task 1: Initialize git repo

**Files:**
- Create: `/Applications/XAMPP/xamppfiles/htdocs/valentinoclementi/.gitignore`
- Create: `/Applications/XAMPP/xamppfiles/htdocs/valentinoclementi/README.md`

- [ ] **Step 1: Init git in project directory**

Run in `/Applications/XAMPP/xamppfiles/htdocs/valentinoclementi`:
```bash
git init
git branch -M main
```
Expected: `Initialized empty Git repository in .../valentinoclementi/.git/`.

- [ ] **Step 2: Write `.gitignore`**

Create `.gitignore` with:
```
/node_modules
/public/build
/public/hot
/public/storage
/storage/*.key
/storage/framework/cache/*
!/storage/framework/cache/.gitignore
/storage/framework/sessions/*
!/storage/framework/sessions/.gitignore
/storage/framework/views/*
!/storage/framework/views/.gitignore
/storage/logs/*
!/storage/logs/.gitignore
/vendor
.env
.env.backup
.env.production
.phpunit.result.cache
Homestead.json
Homestead.yaml
auth.json
npm-debug.log
yarn-error.log
/.fleet
/.idea
/.vscode/*
!/.vscode/settings.json.example
.DS_Store
.superpowers/
/storage/forms
```

- [ ] **Step 3: Write minimal `README.md`**

Create `README.md`:
```markdown
# valentinoclementi.com

Personal website — AI Software Engineer & Wine Expert.

## Stack
- Statamic 5 on Laravel 11 (PHP 8.2+)
- Vite + SCSS frontend
- Hostinger deployment

## Local dev
1. `composer install`
2. `npm ci`
3. `cp .env.example .env && php artisan key:generate`
4. `php artisan statamic:install`
5. `npm run dev`
6. Browse: http://valentinoclementi.test (or XAMPP vhost)

## Docs
- Design spec: `docs/superpowers/specs/2026-04-18-valentinoclementi-website-design.md`
- Implementation plans: `docs/superpowers/plans/`
```

- [ ] **Step 4: Initial commit**

Run:
```bash
git add .gitignore README.md docs/
git commit -m "chore: init repo with gitignore, readme, and design docs"
```
Expected: commit created.

---

## Task 2: Create Laravel 11 project skeleton

**Files:**
- Create: entire Laravel skeleton in project root

- [ ] **Step 1: Install Laravel via Composer**

The directory is not empty (has `docs/`, `.gitignore`, `README.md`, `.superpowers/`). We install Laravel into a temp dir then move files in.

Run:
```bash
cd /tmp
composer create-project laravel/laravel:^11.0 vc-laravel
```
Expected: Laravel skeleton created in `/tmp/vc-laravel`.

- [ ] **Step 2: Move Laravel files into project root**

Run:
```bash
cd /Applications/XAMPP/xamppfiles/htdocs/valentinoclementi
rsync -av --exclude='.gitignore' --exclude='README.md' --exclude='.git' /tmp/vc-laravel/ ./
rm -rf /tmp/vc-laravel
```
Expected: `app/`, `bootstrap/`, `config/`, `database/`, `public/`, `resources/`, `routes/`, `storage/`, `tests/`, `vendor/`, `artisan`, `composer.json`, `composer.lock`, `package.json`, `vite.config.js`, `.env.example` now in project root.

- [ ] **Step 3: Generate app key**

Run:
```bash
cp .env.example .env
php artisan key:generate
```
Expected: `.env` created; `APP_KEY` populated.

- [ ] **Step 4: Verify Laravel boots**

Run:
```bash
php artisan --version
```
Expected: `Laravel Framework 11.x.x`.

- [ ] **Step 5: Commit**

Run:
```bash
git add .
git commit -m "chore: add Laravel 11 skeleton"
```
Expected: commit created.

---

## Task 3: Install Statamic 5

**Files:**
- Modify: `composer.json` (add Statamic)
- Modify: `.env`

- [ ] **Step 1: Require Statamic**

Run:
```bash
composer require statamic/cms
```
Expected: Statamic 5.x installed in `vendor/statamic/cms`.

- [ ] **Step 2: Configure SQLite (for users/sessions)**

Create empty database file:
```bash
touch database/database.sqlite
```

Edit `.env`, set:
```
DB_CONNECTION=sqlite
DB_DATABASE=/Applications/XAMPP/xamppfiles/htdocs/valentinoclementi/database/database.sqlite
```
Comment out or remove the other `DB_*` lines (HOST, PORT, USERNAME, PASSWORD).

- [ ] **Step 3: Run Statamic install**

Run:
```bash
php artisan statamic:install
```
Expected: publishes config, blueprints, fieldsets; creates `content/` directory tree.

- [ ] **Step 4: Run migrations**

Run:
```bash
php artisan migrate
```
Expected: all default Laravel + Statamic migrations applied in SQLite.

- [ ] **Step 5: Create super-admin user**

Run:
```bash
php please make:user
```
Interactive prompts:
- Email: (enter user's real email)
- Name: `Valentino Clementi`
- Super: `yes`
- Password: (strong ≥ 12 char)

Expected: user YAML written to `users/`.

- [ ] **Step 6: Commit**

Run:
```bash
git add .
git commit -m "feat: install Statamic 5 with SQLite backend"
```

---

## Task 4: Configure XAMPP virtual host for local dev

**Files:**
- Modify: `/Applications/XAMPP/xamppfiles/etc/extra/httpd-vhosts.conf`
- Modify: `/etc/hosts`

- [ ] **Step 1: Add vhost entry**

Edit `/Applications/XAMPP/xamppfiles/etc/extra/httpd-vhosts.conf`. Append:
```apache
<VirtualHost *:80>
    ServerName valentinoclementi.test
    DocumentRoot "/Applications/XAMPP/xamppfiles/htdocs/valentinoclementi/public"
    <Directory "/Applications/XAMPP/xamppfiles/htdocs/valentinoclementi/public">
        Options Indexes FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>
</VirtualHost>
```

- [ ] **Step 2: Verify vhosts enabled in main httpd.conf**

Check `/Applications/XAMPP/xamppfiles/etc/httpd.conf` for line:
```
Include etc/extra/httpd-vhosts.conf
```
If commented (`#Include ...`), uncomment. If missing, append.

- [ ] **Step 3: Add host entry**

Edit `/etc/hosts` (requires sudo):
```bash
sudo sh -c 'echo "127.0.0.1 valentinoclementi.test" >> /etc/hosts'
```
Expected: entry appended.

- [ ] **Step 4: Update `.env` APP_URL**

Edit `.env`:
```
APP_URL=http://valentinoclementi.test
```

- [ ] **Step 5: Restart Apache in XAMPP**

Open XAMPP control → stop Apache → start Apache. Or via CLI:
```bash
sudo /Applications/XAMPP/xamppfiles/xampp restartapache
```
Expected: Apache restarts without error.

- [ ] **Step 6: Verify site loads**

Open browser: http://valentinoclementi.test
Expected: Statamic welcome / Laravel default page. If error, check Apache error log at `/Applications/XAMPP/xamppfiles/logs/error_log`.

- [ ] **Step 7: Verify CP loads**

Open browser: http://valentinoclementi.test/cp
Expected: Statamic login screen. Log in with user created in Task 3 Step 5.

- [ ] **Step 8: Commit `.env.example` updates (not `.env`)**

Edit `.env.example` to match structure:
```
APP_NAME="Valentino Clementi"
APP_ENV=local
APP_URL=http://valentinoclementi.test
DB_CONNECTION=sqlite
```

Run:
```bash
git add .env.example
git commit -m "chore: document local env structure"
```

---

## Task 5: Configure base project metadata

**Files:**
- Modify: `.env`
- Modify: `config/app.php`
- Modify: `config/statamic/system.php`

- [ ] **Step 1: Set APP_NAME and locale**

Edit `.env`:
```
APP_NAME="Valentino Clementi"
APP_LOCALE=it
APP_FALLBACK_LOCALE=it
APP_TIMEZONE=Europe/Rome
```

- [ ] **Step 2: Apply to config**

Open `config/app.php`. Confirm these lines read from env:
- `'name' => env('APP_NAME', 'Laravel')`
- `'locale' => env('APP_LOCALE', 'en')`
- `'fallback_locale' => env('APP_FALLBACK_LOCALE', 'en')`
- `'timezone' => env('APP_TIMEZONE', 'UTC')`

Laravel 11 defaults already use env vars. No edit needed unless any is hardcoded.

- [ ] **Step 3: Set Statamic license placeholder**

Edit `.env`:
```
STATAMIC_LICENSE_KEY=
```
(empty = Solo tier.)

- [ ] **Step 4: Configure Statamic site**

Edit `resources/sites.yaml` (created by Statamic install). Replace contents:
```yaml
default:
  name: 'Valentino Clementi'
  url: /
  locale: it_IT
  lang: it
```

- [ ] **Step 5: Clear caches**

Run:
```bash
php artisan cache:clear
php artisan config:clear
php artisan statamic:stache:clear
```
Expected: no errors.

- [ ] **Step 6: Commit**

Run:
```bash
git add .env.example resources/sites.yaml
git commit -m "chore: configure Italian locale and site metadata"
```

---

## Task 6: Create base layout shell

**Files:**
- Create: `resources/views/layout.antlers.html`
- Create: `resources/views/partials/head.antlers.html`
- Create: `resources/views/partials/header.antlers.html`
- Create: `resources/views/partials/footer.antlers.html`
- Create: `resources/views/default.antlers.html`

- [ ] **Step 1: Create `resources/views/partials/head.antlers.html`**

Content:
```html
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0, viewport-fit=cover">
<meta http-equiv="X-UA-Compatible" content="IE=edge">

<title>{{ seo:meta_title ?? title }} — {{ config:app:name }}</title>
<meta name="description" content="{{ seo:meta_description ?? 'AI Software Engineer & Wine Expert' }}">

<meta property="og:type" content="website">
<meta property="og:url" content="{{ permalink }}">
<meta property="og:title" content="{{ seo:meta_title ?? title }}">
<meta property="og:description" content="{{ seo:meta_description ?? 'AI Software Engineer & Wine Expert' }}">

<link rel="icon" type="image/svg+xml" href="/favicon.svg">
<link rel="apple-touch-icon" href="/apple-touch-icon.png">

<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
```

- [ ] **Step 2: Create `resources/views/partials/header.antlers.html`**

Content:
```html
<header class="site-header" data-site-header>
    <a href="/" class="site-header__brand">
        <span class="site-header__mark">VC</span>
    </a>
    <nav class="site-nav" aria-label="Principale">
        <ul>
            <li><a href="/">Home</a></li>
            <li><a href="/ai-engineering">AI Engineering</a></li>
            <li><a href="/consulenze">Consulenze</a></li>
            <li><a href="/wlist">Wlist</a></li>
            <li><a href="/about">About</a></li>
            <li><a href="https://winot.tech" target="_blank" rel="noopener">Blog ↗</a></li>
            <li><a href="/contatti" class="site-nav__cta">Contatti</a></li>
        </ul>
    </nav>
</header>
```

- [ ] **Step 3: Create `resources/views/partials/footer.antlers.html`**

Content:
```html
<footer class="site-footer">
    <div class="site-footer__inner">
        <div class="site-footer__brand">
            <span>Valentino Clementi</span>
            <span class="site-footer__tag">AI Engineer & Wine Expert</span>
        </div>
        <nav class="site-footer__nav" aria-label="Footer">
            <a href="/about">About</a>
            <a href="/ai-engineering">AI Engineering</a>
            <a href="/consulenze">Consulenze</a>
            <a href="/contatti">Contatti</a>
            <a href="https://winot.tech" target="_blank" rel="noopener">Blog</a>
        </nav>
        <div class="site-footer__meta">
            <span>© {{ now format="Y" }} Valentino Clementi</span>
            <a href="/privacy">Privacy</a>
            <a href="/cookie-policy">Cookie</a>
        </div>
    </div>
</footer>
```

- [ ] **Step 4: Create `resources/views/layout.antlers.html`**

Content:
```html
<!DOCTYPE html>
<html lang="{{ site:short_locale }}">
<head>
    {{ partial:head }}
    {{ vite src="resources/css/app.scss|resources/js/app.js" }}
</head>
<body class="theme-dark-editorial">
    <a class="skip-link" href="#main">Salta al contenuto</a>
    {{ partial:header }}
    <main id="main">
        {{ template_content }}
    </main>
    {{ partial:footer }}
</body>
</html>
```

- [ ] **Step 5: Create placeholder default view**

Content of `resources/views/default.antlers.html`:
```html
<section class="hero hero--minimal">
    <div class="container">
        <p class="eyebrow">{{ title }}</p>
        <h1 class="hero__heading">{{ title }}</h1>
    </div>
</section>
```

- [ ] **Step 6: Commit**

Run:
```bash
git add resources/views
git commit -m "feat: add base layout shell and placeholder view"
```

---

## Task 7: Configure Vite + SCSS pipeline

**Files:**
- Modify: `package.json`
- Modify: `vite.config.js`
- Create: `resources/css/app.scss`
- Modify: `resources/js/app.js`

- [ ] **Step 1: Install Sass**

Run:
```bash
npm install --save-dev sass
```
Expected: `sass` in `devDependencies`.

- [ ] **Step 2: Update `vite.config.js`**

Replace contents:
```javascript
import { defineConfig } from 'vite';
import laravel from 'laravel-vite-plugin';

export default defineConfig({
    plugins: [
        laravel({
            input: ['resources/css/app.scss', 'resources/js/app.js'],
            refresh: [
                'resources/views/**',
                'content/**',
            ],
        }),
    ],
    server: {
        host: '127.0.0.1',
        port: 5173,
        strictPort: true,
        hmr: {
            host: '127.0.0.1',
        },
    },
});
```

- [ ] **Step 3: Rename `resources/css/app.css` → `resources/css/app.scss`**

Run:
```bash
mv resources/css/app.css resources/css/app.scss
```

Replace contents of `resources/css/app.scss`:
```scss
// Entry point — real design tokens and components arrive in M3.

:root {
    --bg-base: #0a0a0a;
    --fg-primary: #f5f5f0;
    --accent-gold: #c9a961;
    --font-serif: 'Fraunces', Georgia, serif;
    --font-sans: 'Inter', system-ui, sans-serif;
}

* {
    box-sizing: border-box;
}

html,
body {
    margin: 0;
    padding: 0;
    background: var(--bg-base);
    color: var(--fg-primary);
    font-family: var(--font-sans);
    -webkit-font-smoothing: antialiased;
}

.skip-link {
    position: absolute;
    left: -9999px;

    &:focus {
        left: 1rem;
        top: 1rem;
        background: var(--accent-gold);
        color: var(--bg-base);
        padding: 0.5rem 1rem;
        z-index: 9999;
    }
}

.container {
    max-width: 1280px;
    margin: 0 auto;
    padding: 0 1.5rem;
}

.hero {
    padding: 6rem 0;
}

.hero__heading {
    font-family: var(--font-serif);
    font-size: clamp(2rem, 5vw, 4rem);
    font-weight: 400;
    margin: 0;
}
```

- [ ] **Step 4: Replace `resources/js/app.js`**

Content:
```javascript
// Entry point — animation layer arrives in M3.
console.info('[VC] site loaded');
```

- [ ] **Step 5: Install JS deps**

Run:
```bash
npm install
```
Expected: `node_modules/` populated.

- [ ] **Step 6: Build once to verify**

Run:
```bash
npm run build
```
Expected: `public/build/manifest.json` exists. No errors.

- [ ] **Step 7: Run dev server**

Run in separate terminal:
```bash
npm run dev
```
Expected: Vite dev server starts on http://127.0.0.1:5173. Leave running.

- [ ] **Step 8: Load site in browser**

Open http://valentinoclementi.test
Expected: minimal dark page with off-white text, "VC" logo top-left, nav links, footer.

- [ ] **Step 9: Commit**

Run:
```bash
git add .
git commit -m "feat: configure vite + scss pipeline with design tokens stub"
```

---

## Task 8: Wire Statamic routes and home entry

**Files:**
- Create: `content/collections/pages.yaml`
- Create: `content/collections/pages/home.md`
- Create: `resources/views/pages/index.antlers.html`

- [ ] **Step 1: Create `content/collections/pages.yaml`**

Content:
```yaml
title: Pages
route: '{slug}'
template: pages/index
structure:
  root: true
  max_depth: 1
```

- [ ] **Step 2: Create home entry `content/collections/pages/home.md`**

Content:
```markdown
---
id: home-page
title: 'Home'
slug: home
template: pages/index
published: true
---

Placeholder body — real content arrives in M2.
```

- [ ] **Step 3: Create template `resources/views/pages/index.antlers.html`**

Content:
```html
<section class="hero hero--minimal">
    <div class="container">
        <p class="eyebrow">{{ now format="d F Y" }}</p>
        <h1 class="hero__heading">{{ title }}</h1>
        <div class="hero__body">
            {{ content }}
        </div>
    </div>
</section>
```

- [ ] **Step 4: Configure homepage route**

In Statamic 5, the homepage entry needs the slug `home` plus a site config. Edit `content/collections/pages.yaml` to add:
```yaml
title: Pages
route: '{slug}'
template: pages/index
mount: home
```

Remove the `mount` line if Statamic complains and instead rely on root structure. Then set the site home in `resources/sites.yaml` — no change needed (already `/`).

Statamic routes the collection via `route: '{slug}'`. For `/` to resolve to the home entry, add to `routes/web.php` at the bottom (before `require __DIR__.'/auth.php';` if present):
```php
use Statamic\Facades\Entry;

Route::get('/', function () {
    $entry = Entry::query()
        ->where('collection', 'pages')
        ->where('slug', 'home')
        ->first();
    abort_unless($entry, 404);
    return (new \Statamic\View\View())
        ->template($entry->template())
        ->layout('layout')
        ->with($entry->toAugmentedArray())
        ->render();
});
```

- [ ] **Step 5: Warm Stache**

Run:
```bash
php artisan statamic:stache:warm
```
Expected: `Stache warmed` message.

- [ ] **Step 6: Load homepage**

Open http://valentinoclementi.test/
Expected: dark page with heading "Home" and date eyebrow. Nav and footer visible.

- [ ] **Step 7: Commit**

Run:
```bash
git add content resources routes
git commit -m "feat: wire pages collection and home entry"
```

---

## Task 9: Prepare Hostinger deploy pipeline

**Files:**
- Create: `deploy/deploy.sh`
- Create: `deploy/setup-hostinger.md`
- Create: `.env.production.example`

- [ ] **Step 1: Create deploy script**

Create `deploy/deploy.sh`:
```bash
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
```

Make it executable:
```bash
chmod +x deploy/deploy.sh
```

- [ ] **Step 2: Create setup guide `deploy/setup-hostinger.md`**

Content:
```markdown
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
```

- [ ] **Step 3: Create `.env.production.example`**

Content:
```
APP_NAME="Valentino Clementi"
APP_ENV=production
APP_KEY=
APP_DEBUG=false
APP_URL=https://valentinoclementi.com
APP_LOCALE=it
APP_FALLBACK_LOCALE=it
APP_TIMEZONE=Europe/Rome

LOG_CHANNEL=stack
LOG_LEVEL=warning

DB_CONNECTION=sqlite
DB_DATABASE=/home/<user>/domains/valentinoclementi.com/app/database/database.sqlite

SESSION_DRIVER=file
CACHE_STORE=file
QUEUE_CONNECTION=sync

MAIL_MAILER=smtp
MAIL_HOST=smtp.hostinger.com
MAIL_PORT=465
MAIL_USERNAME=
MAIL_PASSWORD=
MAIL_ENCRYPTION=ssl
MAIL_FROM_ADDRESS="noreply@valentinoclementi.com"
MAIL_FROM_NAME="${APP_NAME}"

STATAMIC_LICENSE_KEY=
```

- [ ] **Step 4: Commit**

Run:
```bash
git add deploy .env.production.example
git commit -m "chore: add hostinger deploy pipeline and production env template"
```

---

## Task 10: Push to remote and perform first deploy

**Files:**
- None (remote operations only).

- [ ] **Step 1: Create GitHub repo**

Via `gh` (if installed) or web UI, create private repo `valentinoclementi` under user's account.

Run:
```bash
git remote add origin git@github.com:<your-user>/valentinoclementi.git
git push -u origin main
```
Expected: repo populated on GitHub.

- [ ] **Step 2: SSH into Hostinger and follow `deploy/setup-hostinger.md`**

Step through the guide sections 1–12 on the Hostinger server. Each command is spelled out there — do them in order.

- [ ] **Step 3: Verify DNS**

Hostinger → DNS zone for `valentinoclementi.com`. Confirm `A` record for `@` points to Hostinger shared IP (shown on plan overview) and `www` is `CNAME` to `@`.

If domain registered elsewhere, update nameservers at registrar to Hostinger's (shown in setup doc). DNS propagation can take up to 24h.

- [ ] **Step 4: Verify SSL installed**

Browse https://valentinoclementi.com
Expected: site loads over HTTPS, valid cert, homepage with "Home" heading.

- [ ] **Step 5: Verify admin CP**

Browse https://valentinoclementi.com/cp
Expected: Statamic login. Log in with prod user created in setup step 8.

- [ ] **Step 6: Commit placeholder note**

Create `docs/superpowers/plans/m1-live.md`:
```markdown
# M1 Live

Date live: <YYYY-MM-DD>
URL: https://valentinoclementi.com
CP: https://valentinoclementi.com/cp
Hostinger plan: <Business|Cloud>
PHP version on prod: <php -v output>
Notes: <any deviations from plan>
```

Fill in values. Commit:
```bash
git add docs/superpowers/plans/m1-live.md
git commit -m "docs: record m1 go-live details"
git push
```

---

## Acceptance criteria

- [ ] Local site loads at http://valentinoclementi.test showing minimal home with dark bg, gold accent variables ready, nav, footer.
- [ ] Production site loads at https://valentinoclementi.com with valid SSL.
- [ ] Admin CP reachable on both local and production at `/cp`.
- [ ] `composer install` and `npm run build` succeed on production.
- [ ] Git repo `main` branch is source of truth, deployable via `deploy/deploy.sh`.
- [ ] No `TBD`/`TODO` left in config files.

---

## Risks and mitigations

- **Symlinked document root blocked by Hostinger**: fall back to setting document root via control panel UI (doc step 3 covers this).
- **Laravel scheduler cron not firing**: check Hostinger cron logs under Advanced → Cron Jobs → Log; absolute paths to `php` may be required (`/usr/bin/php` or similar).
- **SQLite file permissions**: if `migrate` fails with read-only, ensure the `.sqlite` file and `database/` dir are chmod 664/775 and owned by the web user.
- **Composer memory limits on Hostinger**: prepend `php -d memory_limit=-1` to `composer install` if install OOMs.
