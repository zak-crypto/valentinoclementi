# M5 — Forms, GDPR, SEO, Analytics Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Wire working `contact` and `wlist_interest` forms with anti-spam, auto-reply, and SMTP delivery; deliver a GDPR-compliant cookie banner with Google Consent Mode v2; integrate GA4 firing only after consent; add JSON-LD, sitemap, robots, OG images; seed privacy + cookie policy pages.

**Architecture:** Statamic Forms for form definitions and submission storage. Laravel mailer with SMTP driver for delivery. Custom cookie banner component rendered from Antlers partial with vanilla JS in `modules/consent.js`; Consent Mode v2 initialized before GA4 script loads. JSON-LD emitted in layout head. Sitemap delegated to `statamic/seo-pro` is out-of-scope (requires Pro); we implement a lightweight sitemap endpoint.

**Tech Stack:** Statamic 5 Forms, Laravel 11 Mail, PHPMailer via Laravel's SMTP transport, Google gtag (Consent Mode v2), JSON-LD.

**Spec reference:** [specs §9, §10, §11, §12, §13](../specs/2026-04-18-valentinoclementi-website-design.md).
**Depends on:** M1–M4 complete.

---

## Task 1: Statamic Forms — `contact`

**Files:**
- Create: `resources/blueprints/forms/contact.yaml`
- Create: `content/forms/contact.yaml`

- [ ] **Step 1: Blueprint**

`resources/blueprints/forms/contact.yaml`:
```yaml
title: 'Contatti'
fields:
  -
    handle: name
    field:
      type: text
      display: 'Nome'
      validate: 'required|string|max:120'
  -
    handle: email
    field:
      type: text
      input_type: email
      display: 'Email'
      validate: 'required|email|max:180'
  -
    handle: company
    field:
      type: text
      display: 'Azienda (opzionale)'
      validate: 'nullable|string|max:160'
  -
    handle: topic
    field:
      type: select
      display: 'Tipo di progetto'
      options:
        ai: 'AI / Automazione'
        wine: 'Consulenza enogastronomica'
        collab: 'Collaborazione'
        other: 'Altro'
      validate: 'required'
  -
    handle: message
    field:
      type: textarea
      display: 'Messaggio'
      validate: 'required|string|min:10|max:4000'
  -
    handle: gdpr_consent
    field:
      type: toggle
      display: 'Consenso privacy'
      instructions: 'Dichiaro di aver letto e accettato privacy e cookie policy.'
      validate: 'accepted'
  -
    handle: website
    field:
      type: text
      display: 'Lascia vuoto (honeypot)'
      validate: 'nullable|prohibited'
```

- [ ] **Step 2: Form config**

`content/forms/contact.yaml`:
```yaml
title: Contatti
honeypot: website
store: true
email:
  -
    to: '{{ config:app:url_contact_inbox ?? globals:site:contact_email_internal }}'
    from: '{{ env:MAIL_FROM_ADDRESS }}'
    subject: 'Nuovo contatto: {{ name }} — {{ topic }}'
    reply_to: '{{ email }}'
    template: 'emails/contact-admin'
```

- [ ] **Step 3: Commit**

```bash
git add resources/blueprints/forms content/forms
git commit -m "feat(forms): contact form blueprint and config"
```

---

## Task 2: Statamic Forms — `wlist_interest`

**Files:**
- Create: `resources/blueprints/forms/wlist_interest.yaml`
- Create: `content/forms/wlist_interest.yaml`

- [ ] **Step 1: Blueprint**

`resources/blueprints/forms/wlist_interest.yaml`:
```yaml
title: 'Wlist interest'
fields:
  -
    handle: email
    field:
      type: text
      input_type: email
      display: Email
      validate: 'required|email|max:180'
  -
    handle: role
    field:
      type: text
      display: 'Ruolo (opzionale)'
      validate: 'nullable|string|max:120'
  -
    handle: gdpr_consent
    field:
      type: toggle
      display: 'Consenso privacy'
      validate: 'accepted'
  -
    handle: website
    field:
      type: text
      display: 'Lascia vuoto (honeypot)'
      validate: 'nullable|prohibited'
```

- [ ] **Step 2: Form config**

`content/forms/wlist_interest.yaml`:
```yaml
title: 'Wlist interest'
honeypot: website
store: true
email:
  -
    to: '{{ globals:site:contact_email_internal }}'
    from: '{{ env:MAIL_FROM_ADDRESS }}'
    subject: 'Wlist — nuovo interesse'
    reply_to: '{{ email }}'
    template: 'emails/wlist-admin'
```

- [ ] **Step 3: Commit**

```bash
git add resources/blueprints/forms/wlist_interest.yaml content/forms/wlist_interest.yaml
git commit -m "feat(forms): wlist interest form blueprint and config"
```

---

## Task 3: Email templates

**Files:**
- Create: `resources/views/emails/contact-admin.antlers.html`
- Create: `resources/views/emails/contact-user.antlers.html`
- Create: `resources/views/emails/wlist-admin.antlers.html`
- Create: `resources/views/emails/wlist-user.antlers.html`

- [ ] **Step 1: `contact-admin.antlers.html`**

```html
<h2>Nuovo contatto dal sito</h2>
<p><strong>Nome:</strong> {{ name }}</p>
<p><strong>Email:</strong> {{ email }}</p>
{{ if company }}<p><strong>Azienda:</strong> {{ company }}</p>{{ /if }}
<p><strong>Topic:</strong> {{ topic }}</p>
<hr>
<p><strong>Messaggio:</strong></p>
<p>{{ message | nl2br }}</p>
<hr>
<p style="color:#888;font-size:12px">IP: {{ ip }} · User-Agent: {{ user_agent }}</p>
```

- [ ] **Step 2: `contact-user.antlers.html`**

```html
<p>Ciao {{ name }},</p>
<p>grazie per avermi scritto. Ti rispondo entro 48 ore.</p>
<p>Nel frattempo, per contesto extra:</p>
<ul>
  <li>Blog: <a href="https://winot.tech">winot.tech</a></li>
  <li>LinkedIn: <a href="{{ globals:site:linkedin_url }}">{{ globals:site:linkedin_url }}</a></li>
</ul>
<p>— Valentino</p>
```

- [ ] **Step 3: `wlist-admin.antlers.html`**

```html
<h2>Nuovo interesse Wlist</h2>
<p><strong>Email:</strong> {{ email }}</p>
{{ if role }}<p><strong>Ruolo:</strong> {{ role }}</p>{{ /if }}
<p style="color:#888;font-size:12px">IP: {{ ip }} · UA: {{ user_agent }}</p>
```

- [ ] **Step 4: `wlist-user.antlers.html`**

```html
<p>Grazie per l'interesse in Wlist.</p>
<p>Ti avviso appena il prodotto sarà pronto per le prime demo.</p>
<p>— Valentino</p>
```

- [ ] **Step 5: Wire user auto-reply**

Append a second `email:` entry in both form configs to send the auto-reply to `{{ email }}` using the `-user` template.

Edit `content/forms/contact.yaml`:
```yaml
title: Contatti
honeypot: website
store: true
email:
  -
    to: '{{ globals:site:contact_email_internal }}'
    from: '{{ env:MAIL_FROM_ADDRESS }}'
    subject: 'Nuovo contatto: {{ name }} — {{ topic }}'
    reply_to: '{{ email }}'
    template: 'emails/contact-admin'
  -
    to: '{{ email }}'
    from: '{{ env:MAIL_FROM_ADDRESS }}'
    subject: 'Ho ricevuto il tuo messaggio'
    template: 'emails/contact-user'
```

Edit `content/forms/wlist_interest.yaml` similarly adding `emails/wlist-user` entry.

- [ ] **Step 6: Commit**

```bash
git add resources/views/emails content/forms
git commit -m "feat(forms): admin + user email templates with auto-reply"
```

---

## Task 4: SMTP config and local testing

**Files:**
- Modify: `.env`
- Modify: `.env.production.example`

- [ ] **Step 1: Local mailer — Mailtrap or log**

For local dev use log driver to avoid sending real emails:

Edit `.env`:
```
MAIL_MAILER=log
MAIL_FROM_ADDRESS="local@valentinoclementi.test"
MAIL_FROM_NAME="${APP_NAME}"
```

- [ ] **Step 2: Update `.env.production.example`**

Already contains SMTP template from M1. Verify values are documented:
```
MAIL_MAILER=smtp
MAIL_HOST=smtp.hostinger.com
MAIL_PORT=465
MAIL_USERNAME=<from Hostinger email account>
MAIL_PASSWORD=<from Hostinger email account>
MAIL_ENCRYPTION=ssl
MAIL_FROM_ADDRESS="noreply@valentinoclementi.com"
```

- [ ] **Step 3: Test local form submit**

Submit the contact form at `/contatti` (once template updated — Task 7). Check `storage/logs/laravel.log`. You should see both admin + user emails rendered to the log.

- [ ] **Step 4: Commit**

```bash
git add .env.production.example
git commit -m "chore(mail): document smtp config and use log driver locally"
```

---

## Task 5: Rate limiting

**Files:**
- Create: `app/Http/Middleware/LimitFormSubmissions.php`
- Modify: `bootstrap/app.php`

- [ ] **Step 1: Middleware**

`app/Http/Middleware/LimitFormSubmissions.php`:
```php
<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\RateLimiter;
use Symfony\Component\HttpKernel\Exception\TooManyRequestsHttpException;

class LimitFormSubmissions
{
    public function handle(Request $request, Closure $next)
    {
        if (!$request->isMethod('post')) {
            return $next($request);
        }

        $key = 'form:'.($request->ip() ?: 'unknown');
        if (RateLimiter::tooManyAttempts($key, 3)) {
            throw new TooManyRequestsHttpException(600, 'Troppe richieste. Riprova tra 10 minuti.');
        }
        RateLimiter::hit($key, 600);

        return $next($request);
    }
}
```

- [ ] **Step 2: Register as alias**

Edit `bootstrap/app.php` inside `->withMiddleware(...)`:
```php
$middleware->alias([
    'form.throttle' => \App\Http\Middleware\LimitFormSubmissions::class,
]);
```

- [ ] **Step 3: Apply to Statamic form POST routes**

Edit `routes/web.php`, add:
```php
Route::middleware('form.throttle')->group(function () {
    Route::post('!/forms/{form}', [\Statamic\Http\Controllers\FormController::class, 'submit'])->name('statamic.forms.submit');
});
```

(Check the exact Statamic controller class path for your version by running `php artisan route:list | grep forms`. Adjust name if different.)

- [ ] **Step 4: Commit**

```bash
git add app/Http/Middleware bootstrap/app.php routes/web.php
git commit -m "feat(forms): ip-based rate limit on form submissions"
```

---

## Task 6: IP anonymization scheduled job

**Files:**
- Create: `app/Console/Commands/AnonymizeFormSubmissions.php`
- Modify: `routes/console.php`

- [ ] **Step 1: Command**

`app/Console/Commands/AnonymizeFormSubmissions.php`:
```php
<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use Statamic\Facades\Form;

class AnonymizeFormSubmissions extends Command
{
    protected $signature = 'forms:anonymize-old';
    protected $description = 'Zero out IPs on submissions older than 30 days';

    public function handle(): int
    {
        $cutoff = now()->subDays(30);

        foreach (Form::all() as $form) {
            foreach ($form->submissions() as $submission) {
                if ($submission->date()->gt($cutoff)) continue;
                $data = $submission->data();
                if (empty($data['ip'])) continue;
                if (str_ends_with($data['ip'], '.0')) continue;
                $parts = explode('.', $data['ip']);
                if (count($parts) === 4) {
                    $parts[3] = '0';
                    $data['ip'] = implode('.', $parts);
                    $submission->data($data);
                    $submission->save();
                }
            }
        }

        $this->info('Form submissions anonymized.');
        return self::SUCCESS;
    }
}
```

- [ ] **Step 2: Schedule daily**

Edit `routes/console.php` or `app/Console/Kernel.php` (Laravel 11 uses `routes/console.php`):
```php
use Illuminate\Support\Facades\Schedule;

Schedule::command('forms:anonymize-old')->daily();
```

- [ ] **Step 3: Test**

Run manually:
```bash
php artisan forms:anonymize-old
```
Expected: prints "Form submissions anonymized." Returns 0.

- [ ] **Step 4: Commit**

```bash
git add app/Console routes/console.php
git commit -m "feat(forms): scheduled anonymization of 30-day old submission ips"
```

---

## Task 7: Contact page form template

**Files:**
- Modify: `content/collections/pages/contatti.md`
- Modify: `resources/views/pages/index.antlers.html`
- Create: `resources/views/partials/contact-form.antlers.html`

- [ ] **Step 1: Contact form partial**

`resources/views/partials/contact-form.antlers.html`:
```html
{{ form:create handle="contact" class="form" id="contact-form" }}
    {{ if success }}
        <p class="form__success">{{ success }}</p>
    {{ /if }}
    {{ if errors }}
        <ul class="form__error">
            {{ errors }}<li>{{ value }}</li>{{ /errors }}
        </ul>
    {{ /if }}
    <div class="form__field">
        <label class="form__label" for="contact-name">Nome</label>
        <input class="form__input" type="text" name="name" id="contact-name" value="{{ old:name }}" required>
    </div>
    <div class="form__field">
        <label class="form__label" for="contact-email">Email</label>
        <input class="form__input" type="email" name="email" id="contact-email" value="{{ old:email }}" required>
    </div>
    <div class="form__field">
        <label class="form__label" for="contact-company">Azienda (opzionale)</label>
        <input class="form__input" type="text" name="company" id="contact-company" value="{{ old:company }}">
    </div>
    <div class="form__field">
        <label class="form__label" for="contact-topic">Tipo di progetto</label>
        <select class="form__select" name="topic" id="contact-topic" required>
            <option value="ai">AI / Automazione</option>
            <option value="wine">Consulenza enogastronomica</option>
            <option value="collab">Collaborazione</option>
            <option value="other">Altro</option>
        </select>
    </div>
    <div class="form__field">
        <label class="form__label" for="contact-message">Messaggio</label>
        <textarea class="form__textarea" name="message" id="contact-message" rows="6" required>{{ old:message }}</textarea>
    </div>
    <label class="form__checkbox">
        <input type="checkbox" name="gdpr_consent" value="1" required>
        <span>Accetto la <a href="/privacy" class="link-underline">privacy policy</a>.</span>
    </label>
    <input type="text" name="website" tabindex="-1" autocomplete="off" style="position:absolute;left:-9999px" aria-hidden="true">
    <button type="submit" class="btn">Invia<span class="btn__arrow">→</span></button>
{{ /form:create }}
```

- [ ] **Step 2: Embed on `/contatti`**

Append a new section block to `content/collections/pages/contatti.md` (under existing `sections`):
```yaml
  -
    type: text_block
    heading: 'Scrivimi direttamente'
    body: '<p>Compila il form o scrivimi a <a href="mailto:hello@valentinoclementi.com">hello@valentinoclementi.com</a>.</p>'
```

Then in `resources/views/pages/index.antlers.html`, after the `{{ sections }}` loop, add:
```html
{{ if slug == 'contatti' }}
    <section class="section">
        <div class="container container--narrow">
            {{ partial:contact-form }}
        </div>
    </section>
{{ /if }}
```

- [ ] **Step 3: Verify**

Visit `/contatti`, fill form, submit. Check `storage/logs/laravel.log` for admin + user emails. Check CP → Forms → Contatti → submissions list shows entry.

- [ ] **Step 4: Commit**

```bash
git add content/collections/pages/contatti.md resources/views
git commit -m "feat(forms): contact form rendered on /contatti"
```

---

## Task 8: Wlist interest form template

**Files:**
- Create: `resources/views/partials/wlist-form.antlers.html`
- Modify: `resources/views/pages/index.antlers.html`

- [ ] **Step 1: Partial**

`resources/views/partials/wlist-form.antlers.html`:
```html
{{ form:create handle="wlist_interest" class="form" id="wlist-interest-form" }}
    {{ if success }}<p class="form__success">Grazie, ti avviso al lancio.</p>{{ /if }}
    {{ if errors }}
        <ul class="form__error">{{ errors }}<li>{{ value }}</li>{{ /errors }}</ul>
    {{ /if }}
    <div class="form__field">
        <label class="form__label" for="wlist-email">Email</label>
        <input class="form__input" type="email" name="email" id="wlist-email" value="{{ old:email }}" required>
    </div>
    <div class="form__field">
        <label class="form__label" for="wlist-role">Ruolo (opzionale)</label>
        <input class="form__input" type="text" name="role" id="wlist-role" value="{{ old:role }}">
    </div>
    <label class="form__checkbox">
        <input type="checkbox" name="gdpr_consent" value="1" required>
        <span>Accetto la <a href="/privacy" class="link-underline">privacy policy</a>.</span>
    </label>
    <input type="text" name="website" tabindex="-1" autocomplete="off" style="position:absolute;left:-9999px" aria-hidden="true">
    <button type="submit" class="btn">Avvisami<span class="btn__arrow">→</span></button>
{{ /form:create }}
```

- [ ] **Step 2: Embed on `/wlist`**

In `pages/index.antlers.html`, below the contatti block:
```html
{{ if slug == 'wlist' }}
    <section class="section" id="wlist-interest-form">
        <div class="container container--narrow">
            {{ partial:wlist-form }}
        </div>
    </section>
{{ /if }}
```

- [ ] **Step 3: Commit**

```bash
git add resources/views
git commit -m "feat(forms): wlist interest form rendered on /wlist"
```

---

## Task 9: Wire inline `contact_cta` block to real endpoint

**Files:**
- Modify: `resources/views/blocks/contact_cta.antlers.html`

- [ ] **Step 1: Replace static form with Statamic form tag**

```html
<section class="section" data-reveal>
    <div class="container">
        <div class="contact-cta">
            <h2 class="contact-cta__heading" data-reveal-child>{{ heading }}</h2>
            {{ if subtext }}<p class="contact-cta__subtext" data-reveal-child>{{ subtext }}</p>{{ /if }}
            {{ form:create handle="contact" class="contact-cta__form" }}
                {{ if success }}<p class="form__success">{{ success }}</p>{{ /if }}
                {{ if errors }}<ul class="form__error">{{ errors }}<li>{{ value }}</li>{{ /errors }}</ul>{{ /if }}
                <div class="contact-cta__row">
                    <label class="form__field">
                        <span class="form__label">Nome</span>
                        <input class="form__input" type="text" name="name" required>
                    </label>
                    <label class="form__field">
                        <span class="form__label">Email</span>
                        <input class="form__input" type="email" name="email" required>
                    </label>
                </div>
                <input type="hidden" name="topic" value="other">
                <label class="form__field">
                    <span class="form__label">Messaggio breve</span>
                    <textarea class="form__textarea" name="message" rows="3" required></textarea>
                </label>
                <label class="form__checkbox">
                    <input type="checkbox" name="gdpr_consent" value="1" required>
                    <span>Accetto la <a href="/privacy" class="link-underline">privacy policy</a>.</span>
                </label>
                <input type="text" name="website" tabindex="-1" autocomplete="off" style="position:absolute;left:-9999px" aria-hidden="true">
                <button type="submit" class="btn contact-cta__submit">{{ submit_label ?? 'Scrivimi' }}<span class="btn__arrow">→</span></button>
            {{ /form:create }}
        </div>
    </div>
</section>
```

- [ ] **Step 2: Commit**

```bash
git add resources/views/blocks/contact_cta.antlers.html
git commit -m "feat(forms): wire inline contact cta to statamic contact form"
```

---

## Task 10: Cookie banner partial

**Files:**
- Create: `resources/views/partials/cookie-banner.antlers.html`
- Create: `resources/css/components/_cookie-banner.scss`
- Modify: `resources/css/components/_index.scss`
- Modify: `resources/views/layout.antlers.html`

- [ ] **Step 1: Partial**

`resources/views/partials/cookie-banner.antlers.html`:
```html
{{ if globals:cookie_banner:enabled }}
<div class="cookie-banner" data-cookie-banner aria-live="polite" hidden>
    <div class="cookie-banner__inner">
        <div class="cookie-banner__copy">
            <h3 class="cookie-banner__title">{{ globals:cookie_banner:title }}</h3>
            <p>{{ globals:cookie_banner:body }}</p>
        </div>
        <div class="cookie-banner__actions">
            <button type="button" class="btn btn--ghost" data-cookie-action="reject">{{ globals:cookie_banner:reject_label }}</button>
            <button type="button" class="btn btn--ghost" data-cookie-action="customize">{{ globals:cookie_banner:customize_label }}</button>
            <button type="button" class="btn btn--solid" data-cookie-action="accept">{{ globals:cookie_banner:accept_all_label }}</button>
        </div>
    </div>

    <div class="cookie-banner__panel" data-cookie-panel hidden>
        <ul class="cookie-banner__categories">
            <li>
                <div>
                    <strong>{{ globals:cookie_banner:category_necessary_label }}</strong>
                    <p>{{ globals:cookie_banner:category_necessary_desc }}</p>
                </div>
                <input type="checkbox" checked disabled>
            </li>
            <li>
                <div>
                    <strong>{{ globals:cookie_banner:category_analytics_label }}</strong>
                    <p>{{ globals:cookie_banner:category_analytics_desc }}</p>
                </div>
                <input type="checkbox" data-cookie-toggle="analytics">
            </li>
            <li>
                <div>
                    <strong>{{ globals:cookie_banner:category_marketing_label }}</strong>
                    <p>{{ globals:cookie_banner:category_marketing_desc }}</p>
                </div>
                <input type="checkbox" data-cookie-toggle="marketing" disabled>
            </li>
        </ul>
        <button type="button" class="btn btn--solid" data-cookie-action="save">{{ globals:cookie_banner:save_label }}</button>
    </div>
</div>
{{ /if }}
```

- [ ] **Step 2: Styles**

`resources/css/components/_cookie-banner.scss`:
```scss
.cookie-banner {
    position: fixed;
    left: var(--gutter);
    right: var(--gutter);
    bottom: var(--gutter);
    z-index: 9500;
    background: var(--bg-elevated);
    border: 1px solid var(--border);
    color: var(--fg-primary);
    padding: var(--space-5) var(--space-6);
    display: grid;
    gap: var(--space-4);

    @media (min-width: 768px) {
        grid-template-columns: 2fr 1fr;
        align-items: center;
    }
}

.cookie-banner__title {
    font-family: var(--font-serif);
    font-size: var(--fs-22);
    margin-bottom: var(--space-2);
}

.cookie-banner__actions {
    display: flex;
    flex-wrap: wrap;
    gap: var(--space-3);
    justify-content: flex-end;
}

.cookie-banner__panel {
    grid-column: 1 / -1;
    border-top: 1px solid var(--border);
    padding-top: var(--space-4);
}

.cookie-banner__categories {
    list-style: none;
    padding: 0;
    margin: 0 0 var(--space-4);
    display: flex;
    flex-direction: column;
    gap: var(--space-3);

    li {
        display: flex;
        align-items: flex-start;
        gap: var(--space-4);
        font-size: var(--fs-14);
        color: var(--fg-secondary);

        p { margin: 0; font-size: var(--fs-12); }
        input { margin-top: 4px; accent-color: var(--accent-primary); }
    }
}

.footer-cookie-link {
    margin-top: var(--space-2);
    font-size: var(--fs-12);
}
```

Append `@use 'cookie-banner';` to `resources/css/components/_index.scss`.

- [ ] **Step 3: Include partial in layout**

Edit `resources/views/layout.antlers.html`. Before `{{ partial:footer }}`:
```html
{{ partial:cookie-banner }}
```

- [ ] **Step 4: Commit**

```bash
git add resources/views resources/css
git commit -m "feat(gdpr): cookie banner partial and styles"
```

---

## Task 11: Consent module (Consent Mode v2 + banner logic)

**Files:**
- Create: `resources/js/modules/consent.js`
- Modify: `resources/js/app.js`

- [ ] **Step 1: `consent.js`**

```javascript
const STORAGE_KEY = 'cc_consent';
const STORAGE_DAYS = 180;

const defaults = {
    necessary: true,
    analytics: false,
    marketing: false,
    ts: 0,
};

function readConsent() {
    try {
        const raw = localStorage.getItem(STORAGE_KEY);
        if (!raw) return null;
        const parsed = JSON.parse(raw);
        const age = (Date.now() - parsed.ts) / 86400000;
        if (age > STORAGE_DAYS) return null;
        return parsed;
    } catch {
        return null;
    }
}

function writeConsent(partial) {
    const data = { ...defaults, ...partial, ts: Date.now() };
    localStorage.setItem(STORAGE_KEY, JSON.stringify(data));
    applyConsent(data);
}

function applyConsent(consent) {
    if (typeof window.gtag !== 'function') {
        window.dataLayer = window.dataLayer || [];
        window.gtag = function () { window.dataLayer.push(arguments); };
    }
    window.gtag('consent', 'update', {
        ad_storage: consent.marketing ? 'granted' : 'denied',
        ad_user_data: consent.marketing ? 'granted' : 'denied',
        ad_personalization: consent.marketing ? 'granted' : 'denied',
        analytics_storage: consent.analytics ? 'granted' : 'denied',
        functionality_storage: 'granted',
        personalization_storage: consent.analytics ? 'granted' : 'denied',
        security_storage: 'granted',
    });

    if (consent.analytics) loadAnalytics();

    document.dispatchEvent(new CustomEvent('consent:change', { detail: consent }));
}

function loadAnalytics() {
    if (window.__ga4Loaded) return;
    const gaId = document.documentElement.dataset.gaId;
    if (!gaId) return;
    window.__ga4Loaded = true;

    const s = document.createElement('script');
    s.async = true;
    s.src = `https://www.googletagmanager.com/gtag/js?id=${gaId}`;
    document.head.appendChild(s);

    window.dataLayer = window.dataLayer || [];
    window.gtag = function () { window.dataLayer.push(arguments); };
    window.gtag('js', new Date());
    window.gtag('config', gaId, {
        anonymize_ip: true,
        send_page_view: true,
    });
}

function show(banner) {
    banner.hidden = false;
}

function hide(banner) {
    banner.hidden = true;
}

export function initConsent() {
    // Default: everything denied (GDPR-first).
    window.dataLayer = window.dataLayer || [];
    window.gtag = function () { window.dataLayer.push(arguments); };
    window.gtag('consent', 'default', {
        ad_storage: 'denied',
        ad_user_data: 'denied',
        ad_personalization: 'denied',
        analytics_storage: 'denied',
        functionality_storage: 'granted',
        personalization_storage: 'denied',
        security_storage: 'granted',
        wait_for_update: 500,
    });

    const banner = document.querySelector('[data-cookie-banner]');
    const panel = banner?.querySelector('[data-cookie-panel]');
    const analyticsToggle = banner?.querySelector('[data-cookie-toggle="analytics"]');
    const existing = readConsent();

    if (existing) {
        applyConsent(existing);
    } else if (banner) {
        show(banner);
    }

    const reopenLinks = document.querySelectorAll('[data-cookie-reopen]');
    reopenLinks.forEach((link) => {
        link.addEventListener('click', (e) => {
            e.preventDefault();
            show(banner);
            panel && (panel.hidden = false);
        });
    });

    if (!banner) return;

    banner.addEventListener('click', (event) => {
        const action = event.target.closest('[data-cookie-action]')?.dataset.cookieAction;
        if (!action) return;

        if (action === 'accept') {
            writeConsent({ analytics: true, marketing: false });
            hide(banner);
        }
        if (action === 'reject') {
            writeConsent({ analytics: false, marketing: false });
            hide(banner);
        }
        if (action === 'customize') {
            panel.hidden = false;
        }
        if (action === 'save') {
            writeConsent({
                analytics: analyticsToggle?.checked ?? false,
                marketing: false,
            });
            hide(banner);
        }
    });
}
```

- [ ] **Step 2: Register in `app.js`**

Add imports and call:
```javascript
import { initConsent } from './modules/consent.js';
// after other inits:
initConsent();
```

- [ ] **Step 3: Footer link**

Edit `resources/views/partials/footer.antlers.html`. Replace the cookie link with:
```html
<a href="#" data-cookie-reopen>Cookie</a>
```

- [ ] **Step 4: Commit**

```bash
git add resources/js resources/views
git commit -m "feat(gdpr): consent mode v2 with cookie banner logic"
```

---

## Task 12: GA4 integration hook

**Files:**
- Modify: `.env`
- Modify: `.env.production.example`
- Modify: `resources/views/layout.antlers.html`

- [ ] **Step 1: Env vars**

Edit `.env`:
```
GA4_MEASUREMENT_ID=
```
Leave empty locally.

Edit `.env.production.example` similarly with placeholder comment.

- [ ] **Step 2: Surface to DOM**

Edit `resources/views/layout.antlers.html`. Update `<html>` tag to include data attribute:
```html
<html lang="{{ site:short_locale }}" data-motion="{{ globals:theme:animation_intensity ?? 'high' }}" data-ga-id="{{ env:GA4_MEASUREMENT_ID }}">
```

When empty, the consent module's `loadAnalytics` becomes a no-op (no id → no script).

- [ ] **Step 3: Custom events on key interactions**

Edit `resources/js/app.js` (at bottom):
```javascript
document.addEventListener('click', (e) => {
    const cta = e.target.closest('.btn, [data-cta]');
    if (!cta || !window.gtag) return;
    window.gtag('event', 'cta_click', {
        cta_text: cta.textContent.trim().slice(0, 80),
        cta_href: cta.getAttribute('href') || '',
    });
});

document.addEventListener('submit', (e) => {
    const form = e.target;
    if (!form.matches('form')) return;
    if (!window.gtag) return;
    window.gtag('event', 'form_submit', {
        form_id: form.id || 'unknown',
    });
});

let scrollDepth75Fired = false;
window.addEventListener('scroll', () => {
    const pct = (window.scrollY + window.innerHeight) / document.body.scrollHeight;
    if (pct > 0.75 && !scrollDepth75Fired && window.gtag) {
        scrollDepth75Fired = true;
        window.gtag('event', 'scroll_depth_75');
    }
}, { passive: true });
```

- [ ] **Step 4: Commit**

```bash
git add .env.production.example resources
git commit -m "feat(analytics): ga4 hook via data-ga-id with consent mode gating"
```

---

## Task 13: Privacy + Cookie policy pages

**Files:**
- Create: `content/collections/pages/privacy.md`
- Create: `content/collections/pages/cookie-policy.md`

- [ ] **Step 1: Privacy entry**

`content/collections/pages/privacy.md`:
```markdown
---
id: privacy-page
title: 'Privacy Policy'
slug: privacy
published: true
eyebrow: 'Privacy Policy'
heading: 'Come tratto i tuoi dati.'
heading_em: ''
subtitle: 'Placeholder legale. Revisione con consulente legale obbligatoria prima del go-live.'
variant: minimal
sections:
  -
    type: text_block
    heading: 'Titolare del trattamento'
    body: '<p>Valentino Clementi, contattabile a hello@valentinoclementi.com.</p>'
  -
    type: text_block
    heading: 'Dati raccolti'
    body: '<p>Dati forniti tramite i form di contatto (nome, email, azienda, messaggio) e, dietro consenso, dati analitici aggregati tramite Google Analytics 4.</p>'
  -
    type: text_block
    heading: 'Finalità'
    body: '<p>Rispondere alle richieste di contatto. Misurare l''uso del sito in forma aggregata, senza tracciamento personale incrociato.</p>'
  -
    type: text_block
    heading: 'Base giuridica'
    body: '<p>Consenso dell''utente (art. 6.1.a GDPR) per analytics; esecuzione di misure precontrattuali (art. 6.1.b GDPR) per i contatti.</p>'
  -
    type: text_block
    heading: 'Conservazione'
    body: '<p>Le submission dei form sono conservate massimo 24 mesi. Gli indirizzi IP sono anonimizzati dopo 30 giorni.</p>'
  -
    type: text_block
    heading: 'Diritti'
    body: '<p>Accesso, rettifica, cancellazione, limitazione, opposizione, portabilità, reclamo al Garante. Contatto: hello@valentinoclementi.com.</p>'
---
```

- [ ] **Step 2: Cookie policy entry**

`content/collections/pages/cookie-policy.md`:
```markdown
---
id: cookie-policy-page
title: 'Cookie Policy'
slug: cookie-policy
published: true
eyebrow: 'Cookie Policy'
heading: 'Cookie e tecnologie simili.'
heading_em: ''
variant: minimal
sections:
  -
    type: text_block
    heading: 'Cookie tecnici'
    body: '<p>Necessari al funzionamento del sito (sessione, CSRF, preferenza cookie). Non richiedono consenso.</p>'
  -
    type: text_block
    heading: 'Cookie analitici'
    body: '<p>Google Analytics 4 con IP anonimizzato. Attivati solo dopo consenso esplicito. Scadenza 24 mesi.</p>'
  -
    type: text_block
    heading: 'Come gestire il consenso'
    body: '<p>Puoi modificare le tue preferenze in qualsiasi momento usando il link "Cookie" nel footer.</p>'
---
```

- [ ] **Step 3: Note in source**

Add visible placeholder comment to privacy page `body` reminding legal review. The entry already says "Placeholder legale."

- [ ] **Step 4: Commit**

```bash
git add content/collections/pages/privacy.md content/collections/pages/cookie-policy.md
git commit -m "feat(content): privacy and cookie policy placeholder pages"
```

---

## Task 14: JSON-LD Person schema

**Files:**
- Create: `resources/views/partials/json-ld-person.antlers.html`
- Modify: `resources/views/layout.antlers.html`

- [ ] **Step 1: Partial**

`resources/views/partials/json-ld-person.antlers.html`:
```html
<script type="application/ld+json">
{
    "@context": "https://schema.org",
    "@type": "Person",
    "name": "{{ globals:site:brand_name }}",
    "jobTitle": "AI Software Engineer & Wine Expert",
    "url": "{{ config:app:url }}",
    "email": "mailto:{{ globals:site:contact_email }}",
    "sameAs": [
        "{{ globals:site:linkedin_url }}",
        "{{ globals:site:blog_url }}"
    ]
}
</script>
```

- [ ] **Step 2: Include in layout head**

Edit `resources/views/layout.antlers.html`. Inside `<head>`, after theme vars:
```html
{{ partial:json-ld-person }}
```

- [ ] **Step 3: Verify**

View page source on `/` and `/about` — JSON-LD present, JSON validates (copy into https://validator.schema.org).

- [ ] **Step 4: Commit**

```bash
git add resources/views
git commit -m "feat(seo): person json-ld in layout"
```

---

## Task 15: sitemap.xml + robots.txt

**Files:**
- Create: `app/Http/Controllers/SitemapController.php`
- Modify: `routes/web.php`
- Create: `public/robots.txt`

- [ ] **Step 1: Controller**

`app/Http/Controllers/SitemapController.php`:
```php
<?php

namespace App\Http\Controllers;

use Statamic\Facades\Entry;
use Illuminate\Http\Response;

class SitemapController extends Controller
{
    public function __invoke(): Response
    {
        $baseUrl = rtrim(config('app.url'), '/');
        $now = now()->toAtomString();

        $urls = collect([
            ['loc' => $baseUrl.'/', 'lastmod' => $now, 'priority' => '1.0'],
        ]);

        $pages = Entry::query()
            ->where('collection', 'pages')
            ->where('published', true)
            ->get();

        foreach ($pages as $page) {
            if ($page->slug() === 'home') continue;
            $urls->push([
                'loc' => $baseUrl.'/'.$page->slug(),
                'lastmod' => optional($page->lastModified())->toAtomString() ?? $now,
                'priority' => '0.8',
            ]);
        }

        $projects = Entry::query()->where('collection', 'projects')->where('published', true)->get();
        foreach ($projects as $project) {
            $urls->push([
                'loc' => $baseUrl.'/projects/'.$project->slug(),
                'lastmod' => optional($project->lastModified())->toAtomString() ?? $now,
                'priority' => '0.6',
            ]);
        }

        $services = Entry::query()->where('collection', 'services')->where('published', true)->get();
        foreach ($services as $service) {
            $urls->push([
                'loc' => $baseUrl.'/services/'.$service->slug(),
                'lastmod' => optional($service->lastModified())->toAtomString() ?? $now,
                'priority' => '0.5',
            ]);
        }

        $xml = view('seo.sitemap', ['urls' => $urls])->render();
        return response($xml, 200, ['Content-Type' => 'application/xml']);
    }
}
```

- [ ] **Step 2: View**

Create `resources/views/seo/sitemap.blade.php` (Blade here — simpler XML output):
```blade
<?php echo '<?xml version="1.0" encoding="UTF-8"?>'; ?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
    @foreach ($urls as $url)
    <url>
        <loc>{{ $url['loc'] }}</loc>
        <lastmod>{{ $url['lastmod'] }}</lastmod>
        <priority>{{ $url['priority'] }}</priority>
    </url>
    @endforeach
</urlset>
```

- [ ] **Step 3: Route**

Edit `routes/web.php`:
```php
use App\Http\Controllers\SitemapController;

Route::get('/sitemap.xml', SitemapController::class)->name('sitemap');
```

- [ ] **Step 4: `robots.txt`**

`public/robots.txt`:
```
User-agent: *
Allow: /
Disallow: /cp
Disallow: /cp/*

Sitemap: https://valentinoclementi.com/sitemap.xml
```

- [ ] **Step 5: Verify**

Visit `/sitemap.xml` — valid XML with entries for home, pages, projects, services.

- [ ] **Step 6: Commit**

```bash
git add app/Http/Controllers/SitemapController.php resources/views/seo public/robots.txt routes/web.php
git commit -m "feat(seo): sitemap endpoint and robots.txt"
```

---

## Task 16: Default OG image

**Files:**
- Create: `public/og-image.jpg`
- Modify: `resources/views/partials/head.antlers.html`

- [ ] **Step 1: Generate placeholder OG image**

Either:
- Design a 1200x630 image locally in Figma/Photoshop with brand name over Dark Editorial bg, export as `og-image.jpg`.
- Or temporarily use a solid black PNG with "Valentino Clementi" in gold text.

Save to `public/og-image.jpg`.

- [ ] **Step 2: Fallback**

Edit `resources/views/partials/head.antlers.html`. Update OG image logic:
```html
{{ if seo:og_image }}
    <meta property="og:image" content="{{ seo:og_image:url }}">
{{ else }}
    <meta property="og:image" content="{{ config:app:url }}/og-image.jpg">
{{ /if }}
<meta property="og:image:width" content="1200">
<meta property="og:image:height" content="630">
<meta name="twitter:card" content="summary_large_image">
```

- [ ] **Step 3: Commit**

```bash
git add public/og-image.jpg resources/views/partials/head.antlers.html
git commit -m "feat(seo): default og image and twitter card meta"
```

---

## Task 17: Hreflang stub for EN readiness

**Files:**
- Modify: `resources/views/partials/head.antlers.html`

- [ ] **Step 1: Add hreflang**

Append inside head partial:
```html
<link rel="alternate" hreflang="it" href="{{ permalink }}">
<link rel="alternate" hreflang="x-default" href="{{ permalink }}">
```

When EN site is activated, update `href="{{ config:app:url_en }}/{{ slug }}"` for the `en` alternate.

- [ ] **Step 2: Commit**

```bash
git add resources/views/partials/head.antlers.html
git commit -m "feat(seo): hreflang stub for future en locale"
```

---

## Task 18: Security headers

**Files:**
- Modify: `public/.htaccess`

- [ ] **Step 1: Add security headers**

Edit `public/.htaccess`. Near the top (after `RewriteEngine On`):
```apache
<IfModule mod_headers.c>
    Header always set X-Frame-Options "DENY"
    Header always set X-Content-Type-Options "nosniff"
    Header always set Referrer-Policy "strict-origin-when-cross-origin"
    Header always set Permissions-Policy "geolocation=(), microphone=(), camera=()"
    Header always set Strict-Transport-Security "max-age=31536000; includeSubDomains" env=HTTPS
</IfModule>
```

CSP left open intentionally — tightening CSP alongside Google Fonts, GA, inline theme-vars requires a nonce/hashing approach we defer to launch QA.

- [ ] **Step 2: Commit**

```bash
git add public/.htaccess
git commit -m "chore(security): add baseline response headers"
```

---

## Task 19: Full form QA pass

**Files:**
- Create: `docs/superpowers/plans/m5-qa.md`

- [ ] **Step 1: Test plan**

Run each case and record result.

Content:
```markdown
# M5 QA

## Contact form
- [ ] Submit valid form → success message shown, admin email logged, user auto-reply logged.
- [ ] Empty required fields → Italian validation errors.
- [ ] Invalid email → error.
- [ ] GDPR unchecked → error.
- [ ] Honeypot filled → 422, no email sent.
- [ ] 4th submission within 10 min from same IP → 429.

## Wlist form
- [ ] Valid submission → success + admin + user emails.
- [ ] Duplicate submission same email → accepted (no dedupe by design).

## Cookie banner
- [ ] First visit → banner visible.
- [ ] Accept all → banner hides, consent stored, analytics_storage granted.
- [ ] Reject → banner hides, analytics denied.
- [ ] Customize → panel visible, analytics toggleable, marketing disabled.
- [ ] Footer cookie link reopens banner.
- [ ] Second visit within 6 months → banner not shown.
- [ ] Clear localStorage → banner shown again.

## Consent Mode
- [ ] Before consent, `gtag('consent','default')` has denied analytics_storage in window.dataLayer.
- [ ] After accepting analytics, `dataLayer` contains `consent update` with `analytics_storage: 'granted'`.
- [ ] With empty GA4_MEASUREMENT_ID, no external script loads even after accepting.
- [ ] With GA4 ID set, script loads only after accept.

## SEO
- [ ] `/sitemap.xml` returns valid XML with home, about, ai-engineering, consulenze, wlist, contatti, privacy, cookie-policy.
- [ ] `robots.txt` reachable at `/robots.txt`.
- [ ] Person JSON-LD validates at schema.org validator.
- [ ] OG tags correct on social preview debugger.

## Security headers
- [ ] `curl -I https://valentinoclementi.com` shows X-Frame-Options, X-Content-Type-Options, Referrer-Policy, Permissions-Policy.
```

- [ ] **Step 2: Work through checklist, fix failures**

Each failure gets an inline commit with the fix.

- [ ] **Step 3: Commit completed QA**

```bash
git add docs/superpowers/plans/m5-qa.md
git commit -m "docs: m5 qa checklist results"
```

---

## Task 20: Deploy M5

**Files:** none.

- [ ] **Step 1: Push**

```bash
git push origin main
```

- [ ] **Step 2: Update production `.env`**

SSH Hostinger. Edit `.env`:
- Set SMTP credentials from Hostinger email account.
- Set `GA4_MEASUREMENT_ID` to real GA4 stream ID.

- [ ] **Step 3: Deploy**

```bash
./deploy/deploy.sh
```

- [ ] **Step 4: Send a real contact form**

Visit https://valentinoclementi.com/contatti, submit. Verify email arrives to inbox within a minute.

- [ ] **Step 5: Verify analytics**

In GA4 Realtime, after accepting cookies, see self as user. Before accepting, no events.

---

## Acceptance criteria

- [ ] Contact and Wlist forms deliver emails via SMTP on production.
- [ ] Forms reject honeypot-filled submissions silently.
- [ ] Rate limit triggers at 4th POST within 10 min from same IP.
- [ ] Cookie banner visible on first visit; choice persists 6 months.
- [ ] GA4 loads only after analytics consent; no load when empty measurement id.
- [ ] Consent Mode v2 `default` sent before any other gtag call.
- [ ] Sitemap and robots.txt reachable; Person JSON-LD validates.
- [ ] Security headers present on production responses.
- [ ] Privacy and Cookie Policy pages reachable and routed.

---

## Risks and mitigations

- **Hostinger SMTP throttling** for burst submissions: rate-limit covers it. Adjust `throttle` count if legitimate use triggers 429.
- **Consent Mode v2 wording changes by Google**: recheck gtag consent parameter names at go-live.
- **Privacy placeholder text**: flag obvious placeholder-only to prevent confusion; final legal copy must be reviewed before production launch (M7 gate).
- **CSP**: deferred. Add stricter Content-Security-Policy during M7 launch QA with nonce/hash for inline theme-vars style tag.
