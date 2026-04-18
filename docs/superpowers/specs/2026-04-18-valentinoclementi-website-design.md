# valentinoclementi.com — Design Spec

**Date**: 2026-04-18
**Owner**: Valentino Clementi
**Status**: Approved for implementation planning

---

## 1. Overview

### Purpose
Personal website for Valentino Clementi. Primary positioning: **AI Software Engineer** specialized in agentic AI applied to business automation. Enogastronomy (wine consulting, divulgation, Wlist product) is a domain vertical of the same practitioner.

### Primary goals
- Generic contact/opportunity generation (mixed: AI consulting, wine consulting, collaborations, Wlist interest).
- Present multiple facets coherently without fragmenting identity.
- Full admin editability from v1 (add/edit pages, images, text, navigation, theme) with config-driven theme system.

### Non-goals (v1)
- Complete Wlist landing page (placeholder only + interest form).
- Integrated blog (external link to winot.tech; optional RSS teaser on home).
- E-commerce, restricted user areas, WordPress-style theme zip upload.
- Live EN locale (structure ready, activation deferred to Statamic Pro).

### Success criteria
- Site live on `valentinoclementi.com` served from Hostinger.
- Admin can create a new page, compose blocks, save, and see it live without developer involvement.
- Admin can change theme colors, fonts, and density from UI and see changes applied immediately site-wide.
- Contact form delivers to user's inbox via SMTP Hostinger with anti-spam protection.
- Lighthouse Performance ≥ 85, Accessibility ≥ 95 on desktop.
- GDPR compliant (cookie banner, Google Consent Mode v2, form consent).

---

## 2. Stack

- **CMS**: Statamic 5 (Laravel 11, PHP 8.2+), Solo free tier v1.
- **Storage**: flat-file content (YAML + Markdown). SQLite for users/sessions/forms only.
- **Templating**: Antlers (Statamic-native) or Blade (decision during implementation).
- **Frontend build**: Vite (integrated in Statamic), SCSS, ES module JS.
- **Animations**: GSAP 3 + ScrollTrigger + SplitText, Lenis smooth scroll, Canvas 2D for hero effect (particle/line-grain — decision during implementation).
- **Email**: Statamic Forms + Laravel mailer → SMTP Hostinger.
- **i18n**: Statamic multisite (requires Pro, deferred). v1 IT only with content fields structured to be translated later.
- **Analytics**: GA4 via gtag, loaded only after consent. Custom cookie banner with Google Consent Mode v2.

---

## 3. Architecture

### Request flow
```
Request → Laravel router → Statamic route resolver
    → Collection/Entry match → Antlers/Blade view
    → Layout + partials + globals (theme vars injected)
    → HTML response
```

### Admin
- URL: `/cp`
- One super-admin user (password + optional 2FA).
- Laravel throttle on login.

### Directory structure
```
/ (Laravel + Statamic root)
  /app, /bootstrap, /config, /database, /routes     # Laravel
  /content
    /collections (pages, projects, services — YAML + MD)
    /globals (site.yaml, theme.yaml, cookie_banner.yaml)
    /assets (uploads media)
  /resources
    /views (layouts, partials, blocks)
    /css, /js (sources)
    /blueprints, /fieldsets (Statamic schema)
  /public (Hostinger document root)
    index.php, .htaccess, /build (Vite output)
  /storage, /vendor
  .env, composer.json, package.json, vite.config.js
```

### Hostinger deployment
- Plan required: **Business or Cloud** (SSH + Composer + PHP 8.2+).
- Document root: `public/` (symlink from domain root).
- Cron: `* * * * * php .../artisan schedule:run`.
- Deploy: git pull + `composer install --no-dev --optimize-autoloader` + `npm ci && npm run build` + `php artisan statamic:stache:warm`.

---

## 4. Content model

### Collection `pages`
Shared blueprint fields:
- `title` (text, required)
- `slug` (auto)
- `hero` (group):
  - `eyebrow` (text)
  - `heading` (text)
  - `heading_em` (text, rendered inside `<em>` with accent color)
  - `subtitle` (textarea)
  - `cta_label` (text)
  - `cta_link` (link)
  - `variant` (select: minimal | split | fullscreen)
- `sections` (Replicator — see Blocks set)
- `seo` (group): `meta_title`, `meta_description`, `og_image`, `no_index`
- `published` (toggle)

### Replicator block set
Available on all pages via `sections` Replicator:
- **text_block** — title, eyebrow, body (rich-text), alignment.
- **text_image** — image, title, body, cta, reverse toggle, image_aspect.
- **cta_banner** — heading, subtext, cta_label, cta_link, bg_style (dark | gold-accent).
- **stats_row** — 3–4 items (number, label).
- **services_grid** — auto-pull from `services` collection, or manual pick, with category filter.
- **projects_grid** — auto-pull from `projects`, tag filter (ai | wine | both).
- **testimonial** — quote, author_name, author_role, author_photo.
- **two_column_feature** — heading + two columns (icon, title, body each).
- **pricing_cards** — array of (title, price, features[], cta).
- **faq** — accordion items (question, answer).
- **contact_cta** — inline reduced contact form (name, email, short message).
- **divider** — decorative animated separator.

### Collection `projects`
Fields: `title`, `client_name`, `tags` (multi: ai | wine | both), `summary`, `description` (rich-text), `cover_image`, `gallery` (assets), `results` (array of metric/value), `year`, `external_link`, `featured` (bool).

### Collection `services`
Fields: `title`, `category` (ai | wine), `summary`, `description`, `deliverables` (array), `price_from`, `cta_label`, `order`.

### Global `site`
Brand name, contact email, social URLs, footer links, legal links.

### Global `theme`
Editable CSS variables (see Theme System section).

### Global `cookie_banner`
All banner copy (title, body, button labels, categories descriptions) editable by admin.

### Global `navigation`
Statamic Navigation tree — admin adds/reorders top nav and footer items.

---

## 5. Pages (v1 seeded entries)

### `/` Home
- Hero variant: `fullscreen`.
- Copy: eyebrow "Valentino Clementi · AI Engineer & Wine Expert"; heading "Due mondi."; heading_em "Una mente."; subtitle narrative (bridge AI + wine + method); CTA "Parliamo del tuo progetto".
- Sections: `stats_row` → `two_column_feature` (AI Engineering / Enogastronomia) → `projects_grid` mixed (6 featured) → `testimonial` → `cta_banner` final → `contact_cta`.

### `/about`
- Hero variant: `split` (photo + title).
- Sections: `text_block` (bio narrative) → `text_image` (path / journey) → `stats_row` → `testimonial` → `cta_banner`.

### `/ai-engineering`
- Hero variant: `minimal` — "Agenti AI che pensano come il tuo business".
- Sections: `text_block` intro → `two_column_feature` (approach pillars: flow automation / vertical assistants) → `projects_grid` (filter = ai) → `services_grid` (AI audit, custom agent build, team training) → optional `pricing_cards` → `faq` → `cta_banner`.

### `/consulenze`
- Hero variant: `minimal` — "Enogastronomia con visione tecnologica".
- Sections: `text_block` intro → `services_grid` (wine list design, food pairing, staff training, event pairing) → `text_image` (Wlist as professional tool case study) → `pricing_cards` → `testimonial` → `cta_banner`.

### `/wlist` (placeholder)
- Hero variant: `fullscreen` — "Wlist — sta arrivando". Sub: AI-powered inventory + wine list management.
- Single section: teaser body + `wlist_interest` form (email + opt role).

### `/contatti`
- Hero variant: `minimal`.
- Sections: `text_block` (preferred contact modes) → full `contact` form (name, email, company, topic select, message) → contact info card (email, LinkedIn, winot.tech link).

### External
- Blog link `https://winot.tech` in nav and footer.
- Optional home block: RSS fetch of latest 3 articles (cache 1h) — decision during implementation.

---

## 6. Visual system — Dark Editorial

### Palette (default preset, overridable in Global `theme`)
```
--bg-base:        #0a0a0a
--bg-elevated:    #141414
--bg-subtle:      #1c1c1c
--fg-primary:     #f5f5f0
--fg-secondary:   rgba(245,245,240,0.65)
--fg-muted:       rgba(245,245,240,0.40)
--accent-gold:    #c9a961
--accent-gold-dim:#8a7540
--border:         rgba(245,245,240,0.12)
--danger:         #d4462e
```
Contrast check: gold `#c9a961` on `#0a0a0a` = 8.3:1 (passes WCAG AA).

### Typography
- **Serif display**: Fraunces variable (Google Fonts). Weights via axis; italics for `<em>` (accent color).
- **Sans UI**: Inter variable.
- Fluid scale (clamp-based): 10 / 12 / 14 / 16 / 18 / 22 / 28 / 36 / 48 / 64 / 88 px.
- Line-height: 1.15 display, 1.5 body, 1.3 sub.
- Headings weight 400 (editorial, not bold).
- `font-display: swap`, woff2 preloaded variable.

### Spacing
Base-4 scale: 4/8/12/16/24/32/48/64/96/128/160. Exposed as `--space-1` … `--space-12`. Density multiplier from theme global (compact 0.85 / normal 1 / spacious 1.15).

### Grid
12 columns, 24px gutter, max-width 1440px. Breakpoints 480 / 768 / 1024 / 1280 / 1536.

### UI components
- **Primary button**: 1px gold border, transparent bg. Hover: fill gold + dark text, arrow slide-in.
- **Secondary button**: text + underline reveal.
- **Card**: elevated bg, subtle border. Hover: lift 4px, border-color → gold, image scale 1.03.
- **Form input**: underline only, floating label, focus underline gold.
- **Cursor (desktop only)**: custom dot + ring, ring scales on CTA proximity.
- **Icons**: Lucide, stroke 1.5, `fg-secondary`. No emoji.
- **Imagery**: portrait photos B&W high contrast with optional gold duotone hover; project covers 3:4 or 16:9 with subtle grain overlay.

---

## 7. Animation system

### Principles
- Easing: `cubic-bezier(0.22, 1, 0.36, 1)`.
- Durations: fast 200ms (hover), base 600ms (reveal), slow 1200ms (hero).
- Stagger: 60–100ms between sequential elements.
- Respect `prefers-reduced-motion`: GSAP + Lenis disabled, fall back to 200ms fade/instant.

### Key animations

**Preloader (first visit only — localStorage flag)**
Dark screen, initials fade-in, accent gold line grows 0→100%, wipe from top. ~1.2s.

**Home hero**
- Eyebrow fade+up (100ms delay).
- Heading SplitText per word, stagger reveal up (80ms stagger, 900ms each).
- `<em>` gold underline draws left→right after its word.
- Subtitle fade+up.
- CTA scale-in + border draw.
- Background: Canvas 2D with grain + thin lines animating in response to scroll.

**Scroll reveals**
- IntersectionObserver → GSAP timeline per section.
- Text: line/word split + opacity + translate up, staggered.
- Images: scale(1.08) → 1 + top-to-bottom mask reveal.
- Cards: slide-up + fade, staggered.

**Parallax**: subtle ratios 0.2–0.4 on hero images and section dividers.

**Nav**
- Transparent at top → solid blur on scroll down. Hide-on-scroll-down, show-on-scroll-up.
- Gold progress underline tracks scroll.

**Page transitions**
- Black overlay slide-in → fetch new page content → swap `<main>` → overlay slide-out. ~600ms. Custom small intercept layer (no full SPA framework).

**Micro-interactions**
- Magnetic cursor on CTAs (max 8px offset).
- Link hover: letter-by-letter vertical slide swap.

### Performance budget
- LCP < 2.5s, FID < 100ms, CLS < 0.1.
- Lighthouse Performance ≥ 85 (accept moderate penalty for animations).
- JS chunks: GSAP + Lenis separate; canvas hero code-split dynamic import.
- Images: AVIF/WebP with fallback, lazy-loading, blur placeholder, `<picture>` responsive.
- No third-party script in critical path (GA loads post-consent).

### Accessibility
- Contrast ≥ 4.5:1 on text.
- Visible gold focus ring on keyboard nav; skip-link to main.
- ARIA landmarks, form labels, dialog roles on modals.
- Admin enforces required alt text on image uploads.

---

## 8. Theme system (config-driven)

Single Global `theme.yaml` edited via CP blueprint form.

### Fields
- `preset` (select: `dark_editorial` | `custom`).
- `palette` group — color pickers for each CSS variable listed in section 6.
- `typography` group:
  - `font_serif` (select from curated list: Fraunces, Playfair Display, Cormorant Garamond, EB Garamond).
  - `font_sans` (select: Inter, Geist, Manrope, Space Grotesk).
  - `scale_ratio` (number 1.2–1.35 for typographic scale).
- `radius` (slider 0–16px).
- `density` (select: compact | normal | spacious → spacing multiplier).
- `animation_intensity` (select: off | subtle | high).

### Rendering
Main layout emits `<style id="theme-vars">:root { --bg-base: {{ theme:palette:bg_base }}; /* … */ }</style>` immediately after opening `<head>`. Fonts loaded via dynamic `<link rel="preload">` based on selected fonts. Zero rebuild required when theme changes.

### Preset switcher
"Apply Dark Editorial defaults" button fills fields with documented defaults. User can save current field state as new named preset (stored in `content/globals/theme-presets.yaml`) and select it later.

### Live preview
CP field "Preview on page" opens target page in new tab with `?preview_theme=draft` param reading uncommitted draft values.

---

## 9. Forms

### `contact` (Statamic Form)
Fields: `name`, `email`, `company` (optional), `topic` (select: AI automation | Consulenza vino | Collaborazione | Altro), `message`, `website` (honeypot), `gdpr_consent` (required checkbox).

Behavior:
- Laravel validation: email valid, message ≥ 10 chars.
- Rate limit: 3 submissions / 10 min / IP.
- Honeypot filled → silent drop.
- Optional reCAPTCHA v3 (threshold 0.5), admin-toggleable.
- Submission stored in `storage/forms/contact/*.yaml` and visible in CP inbox.
- Email via SMTP Hostinger to recipient address in `site` global (default: user's email).
- Optional auto-reply with editable template.

### `wlist_interest`
Fields: `email`, `role` (optional), `gdpr_consent`. Same anti-spam and storage treatment.

### SMTP `.env`
```
MAIL_MAILER=smtp
MAIL_HOST=smtp.hostinger.com
MAIL_PORT=465
MAIL_USERNAME=...
MAIL_PASSWORD=...
MAIL_ENCRYPTION=ssl
MAIL_FROM_ADDRESS=noreply@valentinoclementi.com
MAIL_FROM_NAME="Valentino Clementi"
```

---

## 10. GDPR / privacy

### Cookie banner (custom)
- First visit: bottom-sheet banner with "Accetta tutto" / "Solo necessari" / "Personalizza".
- "Personalizza" opens modal with toggles: Necessari (always on), Analytics (GA4), Marketing (off v1).
- Consent stored in cookie `cc_consent` (6-month validity).
- Google Consent Mode v2: `analytics_storage=denied` default, upgraded on consent.
- Footer link "Preferenze cookie" re-opens banner.
- All text content editable via `cookie_banner` global.

### Privacy and Cookie policy pages
Populated by admin via standard page entries. Placeholder Italian legal text v1 — user must review with legal counsel before production launch.

### Form compliance
- Required GDPR checkbox with link to `/privacy`.
- Submissions logged with timestamp and IP; IP anonymized (last octet zeroed) via Laravel scheduled job after 30 days.

---

## 11. SEO

- Per-entry meta title and description.
- Per-entry OG image, site-wide fallback.
- `sitemap.xml` auto-generated (Statamic).
- `robots.txt`.
- JSON-LD in layout: `Person` schema (name, job title, URL, sameAs social).
- JSON-LD on service/faq pages: `Service`, `FAQPage`.
- Canonical URLs, `hreflang` stubs ready for EN activation.

---

## 12. Analytics

- GA4 via gtag inline, script injected only after consent category "Analytics" accepted.
- IP anonymization enabled.
- Custom events: `cta_click`, `form_submit` (with form id), `wlist_interest_submit`, `scroll_depth_75`.

---

## 13. Security

- HTTPS forced (Hostinger-managed SSL).
- `.env` outside `public_html`.
- Laravel CSRF on all forms.
- Response headers: baseline CSP, `X-Frame-Options: DENY`, `X-Content-Type-Options: nosniff`, `Referrer-Policy: strict-origin-when-cross-origin`.
- Laravel throttle on `/cp` login route.
- Admin password ≥ 12 characters, bcrypt.
- Keep Statamic and Laravel on security patch releases.

### Backup
- Git = authoritative content backup (flat-file).
- Daily cron: compress `storage/` + `.env` → email or external storage (to configure during launch).

---

## 14. Milestones (estimate)

| # | Scope | Effort |
|---|-------|--------|
| M1 | Foundation: repo, Statamic install, Hostinger deploy pipeline, domain + SSL, base layout, tokens. Home stub live. | ~1 week |
| M2 | Content structure: blueprints (pages/projects/services), replicator blocks, globals (site, theme, navigation), seed v1 pages with draft copy. | ~1 week |
| M3 | Visual + animation layer: full Dark Editorial UI kit, hero canvas effect, GSAP reveals, Lenis, page transitions, micro-interactions, responsive. | ~1.5 weeks |
| M4 | Admin theme UI: theme blueprint, dynamic CSS var injection, preset switcher, live preview. | ~0.5 week |
| M5 | Forms + GDPR + SEO + analytics: contact + wlist_interest, SMTP, cookie banner + Consent Mode, GA4, schema.org, sitemap, privacy/cookie policy templates. | ~1 week |
| M6 | Real content integration, QA cross-browser, Lighthouse pass, accessibility audit. | ~1 week |
| M7 | Launch: DNS cutover, monitoring, hotfix buffer. | ~0.5 week |

**Total ~6.5 weeks full-time**, 9–10 weeks part-time.

---

## 15. Risks

- **Hostinger plan inadequate** (Starter can't run Laravel) → verify and upgrade before M1.
- **Animation-heavy mobile performance** may blow performance budget → fallback to subtle tier on mobile.
- **Custom theme scope creep** (more presets, font upload, etc.) → keep to documented preset scope; flag new asks as scope changes.
- **EN locale requires Statamic Pro** (~$259 license) → out of v1 budget; deferred.
- **Content delivery delays** block M6 → track parallel writing against milestones from M1.
- **Legal text in privacy/cookie pages** is placeholder → mandatory legal review before production launch.

---

## 16. Open questions for implementation

- Antlers vs Blade for templating (Antlers simpler in admin previews; Blade more familiar for Laravel devs).
- Canvas hero effect exact design (grain + lines vs particles vs neither — prototype and compare).
- Home RSS block from winot.tech: include or drop (depends on RSS availability and performance).
- Magnetic cursor and custom cursor: desktop only, opt-in via theme `animation_intensity`.
- Auto-reply email on forms: enable by default or off.
