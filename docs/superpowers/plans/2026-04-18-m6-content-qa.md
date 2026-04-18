# M6 — Real Content Integration + QA Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace placeholder copy and media with real content, seed projects + services collections, run full cross-browser + accessibility + performance audits, and fix surface-level issues before launch prep.

**Architecture:** Content ingestion goes through the CP where possible. Long bios and case studies as Markdown-frontmatter entries for reviewability in git. Audits captured as checklists in `docs/superpowers/plans/` so regressions can be traced.

**Tech Stack:** Statamic CP, Chromium / Firefox / Safari for cross-browser, Lighthouse, axe DevTools, `curl` for header checks.

**Spec reference:** [specs §6–§13](../specs/2026-04-18-valentinoclementi-website-design.md).
**Depends on:** M1–M5 complete.

---

## Prerequisites — content inputs from user

Before starting, collect:

- [ ] Final bio (short: 2–3 sentences; long: 300–500 words) — IT.
- [ ] Professional headshot (portrait, min 1600px wide).
- [ ] 3–6 project/case-study items (AI + wine): title, summary, description, 1 cover image each, year, 1–3 result metrics, client if disclosable.
- [ ] 3–6 service descriptions (AI + wine): title, summary, deliverables list, price-from if public, category.
- [ ] 1–3 real testimonials (quote, author, role, optional photo).
- [ ] Stats numbers for home and about (experience years, clients, cantine assistite, etc.).
- [ ] Final Wlist teaser copy (1 paragraph).
- [ ] Social URLs (LinkedIn, GitHub if public, Instagram for wine if any).
- [ ] Final legal-reviewed privacy + cookie policy text (lawyer deliverable).

Record in `docs/superpowers/plans/m6-inputs.md` as each item arrives.

---

## Task 1: Upload hero and bio photo

**Files:**
- Upload via CP to `content/assets/`.

- [ ] **Step 1: Upload photo**

CP → Assets → Assets → upload headshot. Confirm alt text filled: "Valentino Clementi".

- [ ] **Step 2: Test retina rendering**

Edit `/about` in CP. In the Hero group, set variant `split` and attach the uploaded photo. Save. Load page, check image crispness at 1x and 2x.

- [ ] **Step 3: Commit asset reference**

Git will track the uploaded file in `public/assets/uploads/`. Commit:
```bash
git add public/assets/uploads
git commit -m "chore(assets): add hero headshot"
```

---

## Task 2: Replace placeholder bios on `/about`

**Files:**
- Modify: `content/collections/pages/about.md`

- [ ] **Step 1: Paste real bio**

Open `about.md`. Replace the `text_block` body with the long-form bio supplied by user (rich text HTML). Example shape:
```yaml
  -
    type: text_block
    eyebrow: 'Percorso'
    heading: 'Da dove arrivo'
    body: |
      <p><strong>[Paste real bio opening — 2-3 sentence punch]</strong></p>
      <p>[Paragraph 2 — origin in tech]</p>
      <p>[Paragraph 3 — wine world discovery and Wlist genesis]</p>
      <p>[Paragraph 4 — how AI eng and wine converge today]</p>
```

- [ ] **Step 2: Update stats**

Set real numbers in the `stats_row` items list.

- [ ] **Step 3: Update hero subtitle**

Replace placeholder subtitle with final one-liner.

- [ ] **Step 4: Commit**

```bash
git add content/collections/pages/about.md
git commit -m "content: real about page bio and stats"
```

---

## Task 3: Populate `projects` collection

**Files:**
- Create: `content/collections/projects/<slug>.md` for each project (5 expected).

- [ ] **Step 1: Create entry per project**

For each project, create a Markdown file in `content/collections/projects/`. Example `content/collections/projects/wlist.md`:
```markdown
---
id: project-wlist
title: 'Wlist — AI per la carta vini'
slug: wlist
published: true
client_name: 'Progetto proprietario'
year: 2025
tags: [wine, both]
featured: true
summary: 'App di gestione magazzino e carta vini con suggerimenti AI per abbinamenti e riordini.'
description: |
  <p>[Paragraph describing the problem]</p>
  <p>[Paragraph describing the solution — agentic AI pipeline + inventory]</p>
  <p>[Paragraph describing outcome]</p>
cover_image: assets/uploads/projects/wlist-cover.jpg
results:
  - { metric: 'Ore risparmiate / settimana', value: '8+' }
  - { metric: 'Carta aggiornata in', value: '< 1 min' }
external_link: null
---
```

Repeat with real data for remaining 4 projects (AI automation cases, wine consulting cases). At least 2 must be `featured: true` and have distinct `tags`.

- [ ] **Step 2: Upload per-project cover images**

For each project entry, upload cover image via CP Assets into `assets/uploads/projects/`. Ensure dimensions ≥ 1400x1050 (3:4) or 1600x900 (16:9). Compress to < 250kb each via `tinypng` or `squoosh.app`.

- [ ] **Step 3: Verify home projects grid populated**

Load `/` — home `projects_grid` should now show 6 cards (max) of featured projects.

- [ ] **Step 4: Verify AI Engineering grid**

Load `/ai-engineering` — only AI-tagged projects should appear.

- [ ] **Step 5: Commit**

```bash
git add content/collections/projects public/assets/uploads/projects
git commit -m "content: seed projects collection with real case studies"
```

---

## Task 4: Populate `services` collection

**Files:**
- Create: `content/collections/services/<slug>.md` for each service (6–8 expected).

- [ ] **Step 1: AI services**

Example `content/collections/services/ai-audit.md`:
```markdown
---
id: service-ai-audit
title: 'AI audit & roadmap'
slug: ai-audit
published: true
category: ai
summary: 'Call da 45 minuti per capire se l''AI ha senso nel tuo contesto. Senza impegno, senza hype.'
description: |
  <p>[Descrizione dettagliata del servizio, approach, cosa include]</p>
deliverables:
  - 'Documento di sintesi 3 pagine'
  - 'Lista di quick-wins e progetti medio termine'
  - 'Stima di effort e impatto per ognuno'
price_from: 'Gratuito'
cta_label: 'Prenota call'
order: 10
---
```

Repeat for:
- `ai-agent-custom.md` — Build di agente AI custom.
- `ai-team-training.md` — Training team su AI agentica.

- [ ] **Step 2: Wine services**

Create:
- `wine-carta.md` — Costruzione carta vini.
- `wine-pairing.md` — Food pairing evento/menu.
- `wine-staff-training.md` — Staff training sommellerie.

Each with real copy, 3–5 deliverables, price_from.

- [ ] **Step 3: Verify grids**

- `/ai-engineering` `services_grid` with `category_filter: ai` shows AI services.
- `/consulenze` grid filtered `wine` shows wine services.

- [ ] **Step 4: Commit**

```bash
git add content/collections/services
git commit -m "content: seed services collection with ai and wine offerings"
```

---

## Task 5: Replace placeholder testimonials

**Files:**
- Modify: `content/collections/pages/consulenze.md`
- Modify: `content/collections/pages/about.md` (if testimonial block present)
- Modify: `content/collections/pages/home.md` (if needed)

- [ ] **Step 1: Swap quote text and author**

In each `testimonial` block replace:
```yaml
  -
    type: testimonial
    quote: '[Real customer quote]'
    author_name: '[Real name]'
    author_role: '[Role / Cantina]'
    author_photo: assets/uploads/testimonials/<slug>.jpg
```

- [ ] **Step 2: Upload author photos (optional)**

Upload to `content/assets/uploads/testimonials/`. Crop 256x256 square.

- [ ] **Step 3: Commit**

```bash
git add content public/assets/uploads/testimonials
git commit -m "content: real testimonials across pages"
```

---

## Task 6: Wlist teaser copy

**Files:**
- Modify: `content/collections/pages/wlist.md`

- [ ] **Step 1: Final teaser text**

Replace placeholder paragraph in the single `text_block` block with user-supplied paragraph describing Wlist positioning and launch timeline.

- [ ] **Step 2: Commit**

```bash
git add content/collections/pages/wlist.md
git commit -m "content: wlist teaser copy"
```

---

## Task 7: Site global real values

**Files:**
- Modify: `content/globals/site/default.yaml`

- [ ] **Step 1: Fill real emails, socials**

```yaml
brand_name: 'Valentino Clementi'
tagline: '<real tagline>'
contact_email: '<public email>'
contact_email_internal: '<internal destination email>'
linkedin_url: '<linkedin>'
github_url: '<github or empty>'
blog_url: 'https://winot.tech'
copyright_suffix: '<any extra text you want after year>'
```

- [ ] **Step 2: Commit**

```bash
git add content/globals/site/default.yaml
git commit -m "content: real site global values"
```

---

## Task 8: Favicon and OG image polish

**Files:**
- Replace: `public/favicon.svg`
- Replace: `public/og-image.jpg`
- Create: `public/apple-touch-icon.png`

- [ ] **Step 1: Design final favicon**

Using Figma or similar, design 64x64 SVG with brand mark. Export `favicon.svg`. Additionally export 180x180 PNG to `public/apple-touch-icon.png`.

- [ ] **Step 2: Design final OG image**

1200x630 JPG with heading "Valentino Clementi — AI Engineer & Wine Expert" on Dark Editorial background. Save as `public/og-image.jpg`.

- [ ] **Step 3: Verify social previews**

Test via:
- https://www.opengraph.xyz/?url=https%3A%2F%2Fvalentinoclementi.com
- https://cards-dev.twitter.com/validator

- [ ] **Step 4: Commit**

```bash
git add public/favicon.svg public/apple-touch-icon.png public/og-image.jpg
git commit -m "design: final favicon, apple icon, og image"
```

---

## Task 9: Cross-browser QA

**Files:**
- Create: `docs/superpowers/plans/m6-cross-browser.md`

- [ ] **Step 1: Matrix**

Target:
- Chrome latest (macOS, Windows)
- Safari 17 (macOS, iOS)
- Firefox latest (macOS)
- Edge latest (Windows)
- Chrome Android

- [ ] **Step 2: Manual walkthrough on each**

Steps per browser:
1. Load `/`, verify hero animation + canvas.
2. Scroll full page, verify section reveals and nav scroll behavior.
3. Navigate to `/about` via nav. Verify page transition.
4. Back button. Verify overlay does not stick.
5. Load `/contatti`, submit form with dummy data. Verify success page.
6. Cookie banner interactions (accept, reject, customize).
7. Resize 375 → 1440.

Record issues in `m6-cross-browser.md`:
```markdown
# M6 Cross-browser QA

## Matrix

| Browser | OS | Status | Notes |
|---------|----|----|----|
| Chrome 126 | macOS 14 | | |
| Safari 17 | macOS 14 | | |
| Safari 17 | iOS 17 | | |
| Firefox | macOS | | |
| Edge | Windows 11 | | |
| Chrome Android | Android 14 | | |
```

- [ ] **Step 3: Fix issues**

Common findings:
- Safari: `backdrop-filter` partial support → already in `-webkit-backdrop-filter` pattern; add prefix if missing.
- iOS: `100dvh` well supported on modern. If fallback needed, use `min-height: 100svh` then `@supports` for `100dvh`.
- Firefox: no `accent-color` issues expected.

Commit per fix.

- [ ] **Step 4: Commit**

```bash
git add docs/superpowers/plans/m6-cross-browser.md resources
git commit -m "test: cross-browser qa matrix and fixes"
```

---

## Task 10: Accessibility audit

**Files:**
- Create: `docs/superpowers/plans/m6-a11y.md`

- [ ] **Step 1: Automated pass**

Install axe DevTools browser extension. Run on each of:
- `/`
- `/about`
- `/ai-engineering`
- `/consulenze`
- `/wlist`
- `/contatti`
- `/privacy`
- `/cookie-policy`

Record violations, severities, and fix each.

- [ ] **Step 2: Manual keyboard pass**

For each page:
- Tab through all interactive elements. Focus ring visible.
- Skip-link visible on first Tab.
- Enter opens CTA links.
- Esc closes open mobile nav and open cookie-customize panel.

Add Esc handler if missing. Edit `resources/js/modules/nav.js` and `consent.js` to listen for `Escape` and close overlays.

- [ ] **Step 3: Manual screen-reader spot-check**

Use VoiceOver (macOS) or NVDA (Windows). For `/`:
- Landmarks announced: banner, navigation, main, contentinfo.
- Hero heading reads as single h1 with "Valentino Clementi" in main.
- Nav items reachable.
- Form labels announced on `/contatti`.

Fix any issue with ARIA labels or landmarks. Common:
- `<header>` needs `role="banner"` or just `<header>` top-level.
- `<nav aria-label="...">` required when multiple navs exist.

- [ ] **Step 4: Color contrast pass**

Verify WCAG AA:
- `fg-primary` on `bg-base`: already passes.
- Gold on dark: passes.
- Gold bg with dark text (CTA banner): check ≥ 4.5:1.
- Muted text on dark: 3:1 minimum for UI text — accept for labels, not body.

Use Chrome DevTools → Elements → Styles → color picker → contrast indicator.

- [ ] **Step 5: Commit audit results + fixes**

```bash
git add docs/superpowers/plans/m6-a11y.md resources
git commit -m "test: accessibility audit and remediation"
```

---

## Task 11: Lighthouse + performance pass

**Files:**
- Create: `docs/superpowers/plans/m6-lighthouse.md`

- [ ] **Step 1: Run Lighthouse on each key page**

Chrome DevTools → Lighthouse → Mobile + Desktop, Performance/Accessibility/Best Practices/SEO.

Run on:
- `/`
- `/about`
- `/ai-engineering`
- `/consulenze`
- `/contatti`

Record scores in `m6-lighthouse.md`.

Target:
- Performance ≥ 85 mobile, ≥ 95 desktop.
- Accessibility ≥ 95.
- Best practices ≥ 95.
- SEO 100.

- [ ] **Step 2: Common fixes**

If LCP high:
- Ensure hero image (if used) has `fetchpriority="high"` and is in `<img>`, not background.
- Preload hero font (add `<link rel="preload">` for a primary weight woff2 if Google Fonts proves too slow; consider self-hosting in Task 12).

If CLS high:
- Add explicit `width`/`height` on images, not just CSS aspect ratio.
- Reserve space for hero canvas (already absolute, fine).

If TBT high:
- Lazy-init cursor and hero canvas after `requestIdleCallback` instead of immediately.
- Code-split GSAP via dynamic import.

Apply fixes and re-run until targets met. Commit per fix.

- [ ] **Step 3: Optional — self-host fonts**

If Google Fonts load is a measured bottleneck:
1. Download the two variable woff2 files from Google Fonts.
2. Place in `public/fonts/`.
3. Replace `theme-fonts.antlers.html` with local `@font-face` CSS inlined in `<style>`.
4. Drop the dynamic font switch for now (hardcode the two chosen fonts). Document in theme admin spec that font switching now requires a devops step for new fonts.

Skip this task if targets are already met.

- [ ] **Step 4: Commit**

```bash
git add docs/superpowers/plans/m6-lighthouse.md resources public/fonts
git commit -m "perf: lighthouse pass and optimizations"
```

---

## Task 12: Real privacy + cookie policy from lawyer

**Files:**
- Modify: `content/collections/pages/privacy.md`
- Modify: `content/collections/pages/cookie-policy.md`

- [ ] **Step 1: Replace placeholder text**

Paste lawyer-approved Italian legal copy into each entry's `text_block` bodies. Keep HTML minimal — lawyers often deliver plain text; wrap in `<p>` tags.

- [ ] **Step 2: Record review date**

Add to each page's `text_block`:
```yaml
  -
    type: text_block
    heading: 'Ultimo aggiornamento'
    body: '<p>Questa policy è stata revisionata il <time datetime="YYYY-MM-DD">DD mese YYYY</time>.</p>'
```

- [ ] **Step 3: Commit**

```bash
git add content/collections/pages/privacy.md content/collections/pages/cookie-policy.md
git commit -m "content: lawyer-reviewed privacy and cookie policy"
```

---

## Task 13: Final copy pass

**Files:**
- Any `.md` under `content/collections/pages/`.

- [ ] **Step 1: Read every page start-to-finish**

Catch typos, awkward phrasing, duplicate ideas, inconsistent tone (tu vs lei — keep `tu` throughout per initial direction). Patch inline.

- [ ] **Step 2: Eyebrow/heading/subtitle consistency**

Each page: eyebrow short uppercase label, heading statement, heading_em italic accent, subtitle narrative. Remove if anything unused is cluttering.

- [ ] **Step 3: Commit**

```bash
git add content
git commit -m "content: final italian copy pass"
```

---

## Task 14: Deploy M6 and final pre-launch smoke

**Files:** none.

- [ ] **Step 1: Push**

```bash
git push origin main
```

- [ ] **Step 2: Deploy**

SSH → `./deploy/deploy.sh`.

- [ ] **Step 3: Smoke test on prod**

Walk through every page on prod while signed out. Confirm:
- All images load (no broken thumbs).
- All CTAs work.
- Cookie banner appears only on first visit.
- Form submissions deliver email (send a final real test).
- GA4 Realtime shows a session when consent granted.
- All pages render HTTPS with valid cert.

- [ ] **Step 4: Record outcome**

Append to `docs/superpowers/plans/m1-live.md`:
```
M6 deployed: <YYYY-MM-DD>
Content finalized: <list of any outstanding items>
Lighthouse mobile perf: <score>
Accessibility axe violations remaining: <count>
```

Commit + push.

---

## Acceptance criteria

- [ ] All placeholder text replaced with real copy.
- [ ] At least 5 project entries published.
- [ ] At least 6 service entries published.
- [ ] At least 1 real testimonial per featured section.
- [ ] Headshot visible on `/about` hero.
- [ ] Lighthouse mobile performance ≥ 85, accessibility ≥ 95 on all key pages.
- [ ] axe DevTools reports 0 critical violations.
- [ ] Works on Chrome, Safari (desktop + iOS), Firefox, Edge, Chrome Android.
- [ ] Privacy and cookie policies carry lawyer-reviewed copy with explicit "last updated" date.
- [ ] All three forms (contact, wlist, inline cta) deliver email on production.

---

## Risks and mitigations

- **Content delays from user**: stage partial content updates as they arrive; do not block audits on content gaps.
- **Legal text availability**: if lawyer copy slips, launch with explicit "placeholder — legal review pending" banner on those two pages; block public marketing promotion until replaced.
- **Performance regression after content heavy**: large project images are the usual culprit; enforce image compression step in every content commit.
- **Lighthouse variance**: scores drift 3–5 points across runs; treat a score ≥ target once as acceptance, but re-run three times and record median.
