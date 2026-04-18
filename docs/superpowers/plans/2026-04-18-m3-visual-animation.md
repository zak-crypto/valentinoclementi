# M3 — Visual System + Animation Layer Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Produce the full Dark Editorial visual system (tokens, components, block templates, responsive layout) and the animation layer (GSAP scroll reveals, Lenis smooth scroll, hero canvas, page transitions, micro-interactions) with reduced-motion fallback.

**Architecture:** SCSS split into `tokens`, `base`, `components`, `layouts`, `blocks`, compiled by Vite. JS is a single entry `app.js` that lazy-loads animation modules; GSAP + Lenis become separate chunks via dynamic import. Every block fieldset gets a matching Antlers partial. `pages/index` iterates `sections` and renders the partial for each block type.

**Tech Stack:** SCSS 1.x, GSAP 3 + ScrollTrigger + SplitText (free alternative to SplitText: custom split helper — see Task 11), Lenis 1.x, vanilla ES modules, IntersectionObserver.

**Spec reference:** [specs §6, §7](../specs/2026-04-18-valentinoclementi-website-design.md).
**Depends on:** M1, M2 complete.

---

## Task 1: Install frontend dependencies

**Files:**
- Modify: `package.json`

- [ ] **Step 1: Install libraries**

Run:
```bash
npm install gsap lenis
```
Expected: `gsap` and `lenis` in `dependencies`.

- [ ] **Step 2: Install dev tools**

Run:
```bash
npm install --save-dev postcss autoprefixer
```

- [ ] **Step 3: Configure PostCSS**

Create `postcss.config.js`:
```javascript
export default {
    plugins: {
        autoprefixer: {},
    },
};
```

- [ ] **Step 4: Commit**

```bash
git add package.json package-lock.json postcss.config.js
git commit -m "chore(build): add gsap, lenis, autoprefixer"
```

---

## Task 2: Establish SCSS directory structure

**Files:**
- Create: `resources/css/tokens/_colors.scss`
- Create: `resources/css/tokens/_typography.scss`
- Create: `resources/css/tokens/_space.scss`
- Create: `resources/css/tokens/_motion.scss`
- Create: `resources/css/tokens/_layout.scss`
- Create: `resources/css/tokens/_index.scss`
- Modify: `resources/css/app.scss`

- [ ] **Step 1: `_colors.scss`**

```scss
// Canonical color tokens exposed as CSS custom properties so admin theme can override.
:root {
    --bg-base: #0a0a0a;
    --bg-elevated: #141414;
    --bg-subtle: #1c1c1c;
    --fg-primary: #f5f5f0;
    --fg-secondary: rgba(245, 245, 240, 0.65);
    --fg-muted: rgba(245, 245, 240, 0.40);
    --accent-primary: #c9a961;
    --accent-secondary: #8a7540;
    --border: rgba(245, 245, 240, 0.12);
    --danger: #d4462e;
    --focus-ring: var(--accent-primary);
}
```

- [ ] **Step 2: `_typography.scss`**

```scss
:root {
    --font-serif: 'Fraunces', Georgia, serif;
    --font-sans: 'Inter', system-ui, -apple-system, sans-serif;

    --fs-10: 0.625rem;
    --fs-12: 0.75rem;
    --fs-14: 0.875rem;
    --fs-16: 1rem;
    --fs-18: 1.125rem;
    --fs-22: 1.375rem;
    --fs-28: clamp(1.5rem, 1.9vw, 1.75rem);
    --fs-36: clamp(1.75rem, 3vw, 2.25rem);
    --fs-48: clamp(2.25rem, 4.5vw, 3rem);
    --fs-64: clamp(2.75rem, 6vw, 4rem);
    --fs-88: clamp(3.5rem, 9vw, 5.5rem);

    --lh-tight: 1.05;
    --lh-display: 1.15;
    --lh-sub: 1.3;
    --lh-body: 1.55;

    --letter-tight: -0.01em;
    --letter-wide: 0.18em;
}
```

- [ ] **Step 3: `_space.scss`**

```scss
:root {
    --space-1: 0.25rem;
    --space-2: 0.5rem;
    --space-3: 0.75rem;
    --space-4: 1rem;
    --space-5: 1.5rem;
    --space-6: 2rem;
    --space-7: 3rem;
    --space-8: 4rem;
    --space-9: 6rem;
    --space-10: 8rem;
    --space-11: 10rem;
    --space-12: 12rem;

    // Density multiplier overridable in M4.
    --density: 1;
}
```

- [ ] **Step 4: `_motion.scss`**

```scss
:root {
    --ease-out: cubic-bezier(0.22, 1, 0.36, 1);
    --ease-in: cubic-bezier(0.55, 0, 1, 0.45);
    --ease-in-out: cubic-bezier(0.65, 0, 0.35, 1);
    --dur-fast: 200ms;
    --dur-base: 600ms;
    --dur-slow: 1200ms;
}

@media (prefers-reduced-motion: reduce) {
    :root {
        --dur-fast: 0ms;
        --dur-base: 0ms;
        --dur-slow: 0ms;
    }
}
```

- [ ] **Step 5: `_layout.scss`**

```scss
:root {
    --container-max: 1440px;
    --gutter: 1.5rem;
    --radius: 0px;
}

@media (min-width: 768px) {
    :root {
        --gutter: 2rem;
    }
}
```

- [ ] **Step 6: `_index.scss`**

```scss
@forward 'colors';
@forward 'typography';
@forward 'space';
@forward 'motion';
@forward 'layout';
```

- [ ] **Step 7: Update `app.scss` to import tokens**

Replace `resources/css/app.scss`:
```scss
@use 'tokens';
@use 'base';
@use 'components';
@use 'layouts';
@use 'blocks';
```

(Other partials created in subsequent tasks.)

- [ ] **Step 8: Create stub partials so build does not break**

Run:
```bash
mkdir -p resources/css/base resources/css/components resources/css/layouts resources/css/blocks
touch resources/css/base/_index.scss resources/css/components/_index.scss resources/css/layouts/_index.scss resources/css/blocks/_index.scss
```

- [ ] **Step 9: Build check**

```bash
npm run build
```
Expected: no errors. Manifest rebuilt.

- [ ] **Step 10: Commit**

```bash
git add resources/css
git commit -m "feat(styles): scss structure with design tokens"
```

---

## Task 3: Base resets and typography

**Files:**
- Create: `resources/css/base/_reset.scss`
- Create: `resources/css/base/_typography.scss`
- Create: `resources/css/base/_focus.scss`
- Modify: `resources/css/base/_index.scss`

- [ ] **Step 1: `_reset.scss`**

```scss
*,
*::before,
*::after {
    box-sizing: border-box;
}

html {
    -webkit-text-size-adjust: 100%;
    text-rendering: optimizeLegibility;
    scroll-behavior: auto; // Lenis takes over
}

body {
    margin: 0;
    min-height: 100dvh;
    background: var(--bg-base);
    color: var(--fg-primary);
    font-family: var(--font-sans);
    font-size: var(--fs-16);
    line-height: var(--lh-body);
    -webkit-font-smoothing: antialiased;
    -moz-osx-font-smoothing: grayscale;
    overflow-x: clip;
}

img,
video,
canvas {
    max-width: 100%;
    height: auto;
    display: block;
}

button,
input,
textarea,
select {
    font: inherit;
    color: inherit;
}

a {
    color: inherit;
    text-decoration: none;
}
```

- [ ] **Step 2: `_typography.scss`**

```scss
h1,
h2,
h3,
h4 {
    font-family: var(--font-serif);
    font-weight: 400;
    line-height: var(--lh-display);
    letter-spacing: var(--letter-tight);
    margin: 0;
}

h1 {
    font-size: var(--fs-88);
    line-height: var(--lh-tight);
}

h2 {
    font-size: var(--fs-48);
}

h3 {
    font-size: var(--fs-28);
}

p {
    margin: 0 0 var(--space-4) 0;
    max-width: 62ch;
}

em {
    color: var(--accent-primary);
    font-style: italic;
}

.eyebrow {
    font-family: var(--font-sans);
    font-size: var(--fs-12);
    letter-spacing: var(--letter-wide);
    text-transform: uppercase;
    color: var(--fg-muted);
    margin: 0 0 var(--space-4) 0;
    display: block;
}

.lead {
    font-size: var(--fs-22);
    line-height: var(--lh-sub);
    color: var(--fg-secondary);
}
```

- [ ] **Step 3: `_focus.scss`**

```scss
:focus {
    outline: none;
}

:focus-visible {
    outline: 2px solid var(--focus-ring);
    outline-offset: 4px;
}

.skip-link {
    position: absolute;
    left: -9999px;

    &:focus {
        left: var(--gutter);
        top: var(--gutter);
        background: var(--accent-primary);
        color: var(--bg-base);
        padding: var(--space-2) var(--space-4);
        z-index: 9999;
    }
}
```

- [ ] **Step 4: `_index.scss`**

```scss
@use 'reset';
@use 'typography';
@use 'focus';
```

- [ ] **Step 5: Commit**

```bash
git add resources/css/base
git commit -m "feat(styles): base resets, typography, focus states"
```

---

## Task 4: Layout primitives — container, grid, section

**Files:**
- Create: `resources/css/layouts/_container.scss`
- Create: `resources/css/layouts/_grid.scss`
- Create: `resources/css/layouts/_section.scss`
- Modify: `resources/css/layouts/_index.scss`

- [ ] **Step 1: `_container.scss`**

```scss
.container {
    max-width: var(--container-max);
    margin-inline: auto;
    padding-inline: var(--gutter);
    width: 100%;
}

.container--narrow {
    max-width: 960px;
}
```

- [ ] **Step 2: `_grid.scss`**

```scss
.grid {
    display: grid;
    gap: var(--space-6);
}

.grid--2 { grid-template-columns: 1fr; }
.grid--3 { grid-template-columns: 1fr; }
.grid--4 { grid-template-columns: 1fr; }

@media (min-width: 768px) {
    .grid--2 { grid-template-columns: 1fr 1fr; }
    .grid--3 { grid-template-columns: repeat(3, 1fr); }
    .grid--4 { grid-template-columns: repeat(2, 1fr); }
}

@media (min-width: 1024px) {
    .grid--4 { grid-template-columns: repeat(4, 1fr); }
}
```

- [ ] **Step 3: `_section.scss`**

```scss
.section {
    padding-block: calc(var(--space-9) * var(--density));
    position: relative;
}

.section--tight {
    padding-block: calc(var(--space-7) * var(--density));
}

.section--hero {
    padding-block: calc(var(--space-10) * var(--density));
}
```

- [ ] **Step 4: `_index.scss`**

```scss
@use 'container';
@use 'grid';
@use 'section';
```

- [ ] **Step 5: Commit**

```bash
git add resources/css/layouts
git commit -m "feat(styles): container, grid, section primitives"
```

---

## Task 5: Site header + footer styles

**Files:**
- Create: `resources/css/components/_site-header.scss`
- Create: `resources/css/components/_site-footer.scss`
- Create: `resources/css/components/_button.scss`
- Create: `resources/css/components/_link.scss`
- Create: `resources/css/components/_card.scss`
- Create: `resources/css/components/_form.scss`
- Modify: `resources/css/components/_index.scss`

- [ ] **Step 1: `_button.scss`**

```scss
.btn {
    display: inline-flex;
    align-items: center;
    gap: var(--space-2);
    padding: 0.75rem 1.5rem;
    border: 1px solid var(--accent-primary);
    background: transparent;
    color: var(--accent-primary);
    font-family: var(--font-sans);
    font-size: var(--fs-14);
    letter-spacing: 0.04em;
    text-transform: uppercase;
    cursor: pointer;
    transition: background var(--dur-fast) var(--ease-out),
                color var(--dur-fast) var(--ease-out);

    .btn__arrow {
        display: inline-block;
        transition: transform var(--dur-fast) var(--ease-out);
    }

    &:hover,
    &:focus-visible {
        background: var(--accent-primary);
        color: var(--bg-base);

        .btn__arrow {
            transform: translateX(4px);
        }
    }
}

.btn--solid {
    background: var(--accent-primary);
    color: var(--bg-base);

    &:hover,
    &:focus-visible {
        background: var(--accent-secondary);
        border-color: var(--accent-secondary);
        color: var(--fg-primary);
    }
}

.btn--ghost {
    border-color: var(--border);
    color: var(--fg-primary);

    &:hover,
    &:focus-visible {
        border-color: var(--accent-primary);
        background: transparent;
        color: var(--accent-primary);
    }
}
```

- [ ] **Step 2: `_link.scss`**

```scss
.link-underline {
    display: inline-block;
    position: relative;
    color: inherit;

    &::after {
        content: '';
        position: absolute;
        left: 0;
        right: 0;
        bottom: -2px;
        height: 1px;
        background: currentColor;
        transform: scaleX(0);
        transform-origin: left;
        transition: transform var(--dur-fast) var(--ease-out);
    }

    &:hover::after,
    &:focus-visible::after {
        transform: scaleX(1);
    }
}
```

- [ ] **Step 3: `_site-header.scss`**

```scss
.site-header {
    position: fixed;
    inset: 0 0 auto 0;
    z-index: 50;
    display: flex;
    align-items: center;
    justify-content: space-between;
    padding: var(--space-4) var(--gutter);
    mix-blend-mode: normal;
    color: var(--fg-primary);
    transition: background var(--dur-fast) var(--ease-out),
                backdrop-filter var(--dur-fast) var(--ease-out);
}

.site-header[data-scrolled='true'] {
    background: rgba(10, 10, 10, 0.72);
    backdrop-filter: blur(14px) saturate(140%);
    border-bottom: 1px solid var(--border);
}

.site-header[data-hidden='true'] {
    transform: translateY(-100%);
    transition: transform var(--dur-base) var(--ease-out);
}

.site-header__brand {
    font-family: var(--font-serif);
    font-size: var(--fs-18);
    letter-spacing: 0.1em;
}

.site-nav ul {
    list-style: none;
    margin: 0;
    padding: 0;
    display: flex;
    gap: var(--space-5);
    align-items: center;
}

.site-nav a {
    font-size: var(--fs-14);
    color: var(--fg-secondary);
    transition: color var(--dur-fast) var(--ease-out);

    &:hover,
    &:focus-visible {
        color: var(--accent-primary);
    }
}

.site-nav__cta {
    color: var(--accent-primary) !important;
    border-left: 1px solid var(--border);
    padding-left: var(--space-5);
}

.site-nav__toggle {
    display: none;
}

@media (max-width: 768px) {
    .site-nav ul { display: none; }
    .site-nav__toggle {
        display: inline-flex;
        background: transparent;
        border: 1px solid var(--border);
        color: var(--fg-primary);
        padding: 0.5rem 0.9rem;
        letter-spacing: 0.1em;
        font-size: var(--fs-12);
        text-transform: uppercase;
    }
    .site-nav[data-open='true'] ul {
        display: flex;
        flex-direction: column;
        gap: var(--space-6);
        position: fixed;
        inset: 0;
        background: var(--bg-base);
        align-items: center;
        justify-content: center;
        z-index: 60;
    }
}
```

- [ ] **Step 4: `_site-footer.scss`**

```scss
.site-footer {
    border-top: 1px solid var(--border);
    padding: var(--space-8) var(--gutter) var(--space-6);
    margin-top: var(--space-10);
    color: var(--fg-secondary);
    font-size: var(--fs-14);
}

.site-footer__inner {
    max-width: var(--container-max);
    margin-inline: auto;
    display: grid;
    grid-template-columns: 1fr;
    gap: var(--space-6);
}

@media (min-width: 768px) {
    .site-footer__inner {
        grid-template-columns: 1.5fr 2fr 1.5fr;
        align-items: center;
    }
}

.site-footer__brand {
    display: flex;
    flex-direction: column;
    gap: var(--space-1);
}

.site-footer__tag {
    font-size: var(--fs-12);
    color: var(--fg-muted);
}

.site-footer__nav {
    display: flex;
    flex-wrap: wrap;
    gap: var(--space-4);
}

.site-footer__nav a:hover,
.site-footer__nav a:focus-visible {
    color: var(--accent-primary);
}

.site-footer__meta {
    display: flex;
    flex-direction: column;
    gap: var(--space-1);
    font-size: var(--fs-12);
    color: var(--fg-muted);
}
```

- [ ] **Step 5: `_card.scss`**

```scss
.card {
    display: flex;
    flex-direction: column;
    background: var(--bg-elevated);
    border: 1px solid var(--border);
    overflow: hidden;
    transition: transform var(--dur-fast) var(--ease-out),
                border-color var(--dur-fast) var(--ease-out);

    &:hover {
        transform: translateY(-4px);
        border-color: var(--accent-primary);
    }
}

.card__media {
    aspect-ratio: 3 / 4;
    overflow: hidden;
    background: var(--bg-subtle);

    img {
        width: 100%;
        height: 100%;
        object-fit: cover;
        transition: transform var(--dur-base) var(--ease-out);
    }
}

.card:hover .card__media img {
    transform: scale(1.03);
}

.card__body {
    padding: var(--space-5);
    display: flex;
    flex-direction: column;
    gap: var(--space-2);
}

.card__title {
    font-family: var(--font-serif);
    font-size: var(--fs-22);
}

.card__summary {
    color: var(--fg-secondary);
    font-size: var(--fs-14);
}

.card__tag {
    font-size: var(--fs-10);
    letter-spacing: var(--letter-wide);
    text-transform: uppercase;
    color: var(--accent-primary);
}
```

- [ ] **Step 6: `_form.scss`**

```scss
.form {
    display: flex;
    flex-direction: column;
    gap: var(--space-5);
    max-width: 640px;
}

.form__field {
    position: relative;
    display: flex;
    flex-direction: column;
    gap: var(--space-1);
}

.form__label {
    font-size: var(--fs-12);
    letter-spacing: var(--letter-wide);
    text-transform: uppercase;
    color: var(--fg-muted);
}

.form__input,
.form__textarea,
.form__select {
    width: 100%;
    background: transparent;
    border: 0;
    border-bottom: 1px solid var(--border);
    padding: 0.75rem 0;
    font-family: inherit;
    font-size: var(--fs-16);
    color: var(--fg-primary);
    transition: border-color var(--dur-fast) var(--ease-out);

    &:focus {
        border-bottom-color: var(--accent-primary);
        outline: none;
    }
}

.form__textarea {
    min-height: 160px;
    resize: vertical;
}

.form__checkbox {
    display: flex;
    align-items: flex-start;
    gap: var(--space-3);
    font-size: var(--fs-14);
    color: var(--fg-secondary);

    input {
        accent-color: var(--accent-primary);
        margin-top: 4px;
    }
}

.form__error {
    font-size: var(--fs-12);
    color: var(--danger);
}

.form__success {
    font-size: var(--fs-14);
    color: var(--accent-primary);
}
```

- [ ] **Step 7: `components/_index.scss`**

```scss
@use 'button';
@use 'link';
@use 'site-header';
@use 'site-footer';
@use 'card';
@use 'form';
```

- [ ] **Step 8: Build check**

```bash
npm run build
```
Expected: no errors. Home page reload should show refined header/footer.

- [ ] **Step 9: Commit**

```bash
git add resources/css/components
git commit -m "feat(styles): header, footer, buttons, cards, forms"
```

---

## Task 6: Block style files

**Files:**
- Create: `resources/css/blocks/_hero.scss`
- Create: `resources/css/blocks/_text-block.scss`
- Create: `resources/css/blocks/_text-image.scss`
- Create: `resources/css/blocks/_cta-banner.scss`
- Create: `resources/css/blocks/_stats-row.scss`
- Create: `resources/css/blocks/_services-grid.scss`
- Create: `resources/css/blocks/_projects-grid.scss`
- Create: `resources/css/blocks/_testimonial.scss`
- Create: `resources/css/blocks/_two-column-feature.scss`
- Create: `resources/css/blocks/_pricing-cards.scss`
- Create: `resources/css/blocks/_faq.scss`
- Create: `resources/css/blocks/_contact-cta.scss`
- Create: `resources/css/blocks/_divider.scss`
- Modify: `resources/css/blocks/_index.scss`

- [ ] **Step 1: `_hero.scss`**

```scss
.hero {
    position: relative;
    padding-block: calc(var(--space-10) * var(--density));
    overflow: hidden;
}

.hero__canvas {
    position: absolute;
    inset: 0;
    z-index: 0;
    pointer-events: none;
    opacity: 0.7;
}

.hero__inner {
    position: relative;
    z-index: 1;
    display: flex;
    flex-direction: column;
    gap: var(--space-5);
}

.hero--fullscreen {
    min-height: 100dvh;
    display: flex;
    align-items: center;
}

.hero--split {
    .hero__inner {
        display: grid;
        gap: var(--space-7);
        grid-template-columns: 1fr;
    }

    @media (min-width: 1024px) {
        .hero__inner {
            grid-template-columns: 1.2fr 1fr;
            align-items: center;
        }
    }
}

.hero__eyebrow {
    color: var(--fg-muted);
    letter-spacing: var(--letter-wide);
    text-transform: uppercase;
    font-size: var(--fs-12);
}

.hero__heading {
    font-family: var(--font-serif);
    font-size: var(--fs-88);
    line-height: var(--lh-tight);
    font-weight: 400;
    margin: 0;
    word-break: keep-all;

    em {
        font-style: italic;
        color: var(--accent-primary);
    }
}

.hero__subtitle {
    font-size: var(--fs-22);
    line-height: var(--lh-sub);
    color: var(--fg-secondary);
    max-width: 56ch;
}

.hero__cta {
    margin-top: var(--space-4);
    align-self: flex-start;
}

.hero__image {
    position: relative;
    aspect-ratio: 3 / 4;
    overflow: hidden;
    background: var(--bg-subtle);

    img {
        width: 100%;
        height: 100%;
        object-fit: cover;
        filter: grayscale(1) contrast(1.05);
        transition: filter var(--dur-base) var(--ease-out);
    }

    &:hover img {
        filter: grayscale(0.2) contrast(1) sepia(0.15);
    }
}
```

- [ ] **Step 2: `_text-block.scss`**

```scss
.text-block {
    max-width: 720px;
    margin-inline: auto;

    &[data-align='center'] {
        text-align: center;

        p { margin-inline: auto; }
    }

    &__heading {
        margin-bottom: var(--space-4);
    }

    &__body {
        color: var(--fg-secondary);
        font-size: var(--fs-18);
        line-height: var(--lh-body);

        a {
            color: var(--accent-primary);
            border-bottom: 1px solid var(--accent-primary);
        }
    }
}
```

- [ ] **Step 3: `_text-image.scss`**

```scss
.text-image {
    display: grid;
    grid-template-columns: 1fr;
    gap: var(--space-7);
    align-items: center;

    @media (min-width: 1024px) {
        grid-template-columns: 1fr 1fr;
    }

    &[data-reverse='true'] {
        @media (min-width: 1024px) {
            .text-image__image { order: 2; }
            .text-image__body { order: 1; }
        }
    }

    &__image {
        overflow: hidden;
        background: var(--bg-subtle);
        border: 1px solid var(--border);

        img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        &[data-aspect='3:4'] { aspect-ratio: 3 / 4; }
        &[data-aspect='16:9'] { aspect-ratio: 16 / 9; }
        &[data-aspect='1:1'] { aspect-ratio: 1 / 1; }
    }

    &__heading {
        font-size: var(--fs-36);
        margin-bottom: var(--space-4);
    }

    &__body {
        color: var(--fg-secondary);
        font-size: var(--fs-18);
    }

    &__cta {
        margin-top: var(--space-5);
    }
}
```

- [ ] **Step 4: `_cta-banner.scss`**

```scss
.cta-banner {
    padding: var(--space-8) var(--gutter);
    border: 1px solid var(--border);
    text-align: center;

    &[data-bg='gold'] {
        background: var(--accent-primary);
        color: var(--bg-base);
        border-color: transparent;

        .cta-banner__subtext { color: rgba(10, 10, 10, 0.7); }
    }

    &__heading {
        font-size: var(--fs-48);
        margin-bottom: var(--space-3);
    }

    &__subtext {
        color: var(--fg-secondary);
        font-size: var(--fs-18);
        max-width: 56ch;
        margin-inline: auto;
        margin-bottom: var(--space-5);
    }
}
```

- [ ] **Step 5: `_stats-row.scss`**

```scss
.stats-row {
    display: grid;
    gap: var(--space-5);
    grid-template-columns: 1fr;

    @media (min-width: 768px) {
        grid-template-columns: repeat(var(--stats-count, 3), 1fr);
    }
}

.stat {
    border-top: 1px solid var(--border);
    padding-top: var(--space-4);

    &__number {
        font-family: var(--font-serif);
        font-size: var(--fs-64);
        line-height: 1;
        color: var(--accent-primary);
    }

    &__label {
        margin-top: var(--space-2);
        color: var(--fg-secondary);
        font-size: var(--fs-14);
        letter-spacing: var(--letter-wide);
        text-transform: uppercase;
    }
}
```

- [ ] **Step 6: `_services-grid.scss`**

```scss
.services-grid {
    &__header {
        display: flex;
        flex-direction: column;
        gap: var(--space-3);
        margin-bottom: var(--space-7);
    }

    &__list {
        display: grid;
        gap: var(--space-5);
        grid-template-columns: 1fr;

        @media (min-width: 768px) {
            grid-template-columns: 1fr 1fr;
        }

        @media (min-width: 1280px) {
            grid-template-columns: 1fr 1fr 1fr;
        }
    }
}

.service-card {
    display: flex;
    flex-direction: column;
    gap: var(--space-3);
    padding: var(--space-6);
    border: 1px solid var(--border);
    background: var(--bg-elevated);
    transition: border-color var(--dur-fast) var(--ease-out),
                transform var(--dur-fast) var(--ease-out);

    &:hover {
        border-color: var(--accent-primary);
        transform: translateY(-2px);
    }

    &__category {
        font-size: var(--fs-10);
        letter-spacing: var(--letter-wide);
        text-transform: uppercase;
        color: var(--accent-primary);
    }

    &__title {
        font-family: var(--font-serif);
        font-size: var(--fs-28);
    }

    &__summary {
        color: var(--fg-secondary);
        font-size: var(--fs-16);
    }

    &__price {
        font-size: var(--fs-14);
        color: var(--fg-muted);
    }

    &__cta {
        margin-top: auto;
        padding-top: var(--space-3);
    }
}
```

- [ ] **Step 7: `_projects-grid.scss`**

```scss
.projects-grid {
    &__list {
        display: grid;
        gap: var(--space-5);
        grid-template-columns: 1fr;

        @media (min-width: 768px) {
            grid-template-columns: 1fr 1fr;
        }

        @media (min-width: 1280px) {
            grid-template-columns: repeat(3, 1fr);
        }
    }
}
```

- [ ] **Step 8: `_testimonial.scss`**

```scss
.testimonial {
    max-width: 880px;
    margin-inline: auto;
    padding-block: var(--space-7);
    text-align: center;

    &__quote {
        font-family: var(--font-serif);
        font-size: var(--fs-36);
        font-style: italic;
        line-height: var(--lh-display);
        color: var(--fg-primary);
        margin-bottom: var(--space-5);

        &::before {
            content: '“';
            color: var(--accent-primary);
            font-size: 1em;
        }
    }

    &__author {
        display: inline-flex;
        align-items: center;
        gap: var(--space-3);
    }

    &__avatar {
        width: 48px;
        height: 48px;
        border-radius: 999px;
        overflow: hidden;
        background: var(--bg-subtle);

        img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
    }

    &__name {
        font-size: var(--fs-14);
        color: var(--fg-primary);
    }

    &__role {
        font-size: var(--fs-12);
        color: var(--fg-muted);
    }
}
```

- [ ] **Step 9: `_two-column-feature.scss`**

```scss
.two-column-feature {
    display: grid;
    gap: var(--space-6);
    grid-template-columns: 1fr;

    @media (min-width: 768px) {
        grid-template-columns: 1fr 1fr;
    }

    &__heading {
        grid-column: 1 / -1;
        margin-bottom: var(--space-4);
    }

    &__column {
        padding: var(--space-6);
        border-top: 1px solid var(--border);

        h3 {
            font-size: var(--fs-28);
            margin-top: var(--space-3);
        }

        p {
            color: var(--fg-secondary);
            font-size: var(--fs-16);
        }
    }

    &__icon {
        width: 32px;
        height: 32px;
        color: var(--accent-primary);
    }
}
```

- [ ] **Step 10: `_pricing-cards.scss`**

```scss
.pricing-cards {
    &__grid {
        display: grid;
        gap: var(--space-5);
        grid-template-columns: 1fr;

        @media (min-width: 768px) {
            grid-template-columns: repeat(var(--pricing-count, 3), 1fr);
        }
    }
}

.pricing-card {
    display: flex;
    flex-direction: column;
    gap: var(--space-4);
    padding: var(--space-6);
    border: 1px solid var(--border);
    background: var(--bg-elevated);

    &[data-featured='true'] {
        border-color: var(--accent-primary);
        background: linear-gradient(180deg, rgba(201, 169, 97, 0.08), transparent 60%);
    }

    &__title {
        font-family: var(--font-serif);
        font-size: var(--fs-28);
    }

    &__price {
        font-size: var(--fs-36);
        color: var(--accent-primary);
    }

    &__summary {
        color: var(--fg-secondary);
    }

    &__features {
        list-style: none;
        padding: 0;
        margin: 0;
        display: flex;
        flex-direction: column;
        gap: var(--space-2);

        li {
            display: flex;
            gap: var(--space-2);
            font-size: var(--fs-14);
            color: var(--fg-secondary);

            &::before {
                content: '+';
                color: var(--accent-primary);
            }
        }
    }

    &__cta {
        margin-top: auto;
    }
}
```

- [ ] **Step 11: `_faq.scss`**

```scss
.faq {
    max-width: 880px;
    margin-inline: auto;

    &__heading {
        margin-bottom: var(--space-6);
    }

    &__item {
        border-top: 1px solid var(--border);

        &:last-child {
            border-bottom: 1px solid var(--border);
        }
    }

    &__trigger {
        width: 100%;
        display: flex;
        justify-content: space-between;
        gap: var(--space-4);
        padding: var(--space-5) 0;
        background: transparent;
        border: 0;
        text-align: left;
        color: var(--fg-primary);
        font-family: var(--font-serif);
        font-size: var(--fs-22);
        cursor: pointer;

        &::after {
            content: '+';
            color: var(--accent-primary);
            font-size: var(--fs-28);
            transition: transform var(--dur-fast) var(--ease-out);
        }

        &[aria-expanded='true']::after {
            transform: rotate(45deg);
        }
    }

    &__content {
        padding: 0 0 var(--space-5);
        color: var(--fg-secondary);
        font-size: var(--fs-16);
        line-height: var(--lh-body);
        display: none;
    }

    &__item[data-open='true'] &__content {
        display: block;
    }
}
```

- [ ] **Step 12: `_contact-cta.scss`**

```scss
.contact-cta {
    max-width: 720px;
    margin-inline: auto;
    padding: var(--space-7);
    border: 1px solid var(--border);
    background: var(--bg-elevated);

    &__heading {
        margin-bottom: var(--space-2);
    }

    &__subtext {
        color: var(--fg-secondary);
        margin-bottom: var(--space-5);
    }

    &__form {
        display: flex;
        flex-direction: column;
        gap: var(--space-3);
    }

    &__row {
        display: grid;
        gap: var(--space-3);
        grid-template-columns: 1fr;

        @media (min-width: 640px) {
            grid-template-columns: 1fr 1fr;
        }
    }

    &__submit {
        align-self: flex-start;
    }
}
```

- [ ] **Step 13: `_divider.scss`**

```scss
.divider {
    position: relative;
    width: 100%;
    padding-block: var(--space-6);

    &[data-style='line'] {
        border-top: 1px solid var(--border);
    }

    &[data-style='gold'] {
        &::before {
            content: '';
            display: block;
            width: 120px;
            height: 1px;
            background: var(--accent-primary);
            margin-inline: auto;
        }
    }

    &[data-style='ornament'] {
        text-align: center;
        color: var(--accent-primary);
        letter-spacing: 1em;

        &::before {
            content: '· · ·';
        }
    }
}
```

- [ ] **Step 14: `blocks/_index.scss`**

```scss
@use 'hero';
@use 'text-block';
@use 'text-image';
@use 'cta-banner';
@use 'stats-row';
@use 'services-grid';
@use 'projects-grid';
@use 'testimonial';
@use 'two-column-feature';
@use 'pricing-cards';
@use 'faq';
@use 'contact-cta';
@use 'divider';
```

- [ ] **Step 15: Build + reload**

```bash
npm run build
```
Reload home in browser — still mostly empty until Antlers partials render in Task 8.

- [ ] **Step 16: Commit**

```bash
git add resources/css/blocks
git commit -m "feat(styles): block component styles"
```

---

## Task 7: Fonts — preload and declare

**Files:**
- Modify: `resources/views/partials/head.antlers.html`

- [ ] **Step 1: Add Google Fonts preconnect + preload**

Replace `resources/views/partials/head.antlers.html`:
```html
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0, viewport-fit=cover">
<meta http-equiv="X-UA-Compatible" content="IE=edge">

<title>{{ seo:meta_title ?? title }} — {{ config:app:name }}</title>
<meta name="description" content="{{ seo:meta_description ?? globals:site:tagline }}">

<meta property="og:type" content="website">
<meta property="og:url" content="{{ permalink }}">
<meta property="og:title" content="{{ seo:meta_title ?? title }}">
<meta property="og:description" content="{{ seo:meta_description ?? globals:site:tagline }}">
{{ if seo:og_image }}
    <meta property="og:image" content="{{ seo:og_image:url }}">
{{ /if }}

<link rel="icon" type="image/svg+xml" href="/favicon.svg">
<link rel="apple-touch-icon" href="/apple-touch-icon.png">

<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link rel="preload" as="style" href="https://fonts.googleapis.com/css2?family=Fraunces:ital,opsz,wght@0,9..144,300..700;1,9..144,300..700&family=Inter:wght@300..700&display=swap">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Fraunces:ital,opsz,wght@0,9..144,300..700;1,9..144,300..700&family=Inter:wght@300..700&display=swap">
```

- [ ] **Step 2: Add temporary favicon**

Create `public/favicon.svg`:
```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"><rect width="64" height="64" fill="#0a0a0a"/><text x="50%" y="55%" text-anchor="middle" fill="#c9a961" font-family="serif" font-size="32">V</text></svg>
```

- [ ] **Step 3: Commit**

```bash
git add resources/views/partials/head.antlers.html public/favicon.svg
git commit -m "feat(fonts): preload fraunces and inter variable fonts"
```

---

## Task 8: Block partial views

**Files:**
- Create: `resources/views/blocks/text_block.antlers.html`
- Create: `resources/views/blocks/text_image.antlers.html`
- Create: `resources/views/blocks/cta_banner.antlers.html`
- Create: `resources/views/blocks/stats_row.antlers.html`
- Create: `resources/views/blocks/services_grid.antlers.html`
- Create: `resources/views/blocks/projects_grid.antlers.html`
- Create: `resources/views/blocks/testimonial.antlers.html`
- Create: `resources/views/blocks/two_column_feature.antlers.html`
- Create: `resources/views/blocks/pricing_cards.antlers.html`
- Create: `resources/views/blocks/faq.antlers.html`
- Create: `resources/views/blocks/contact_cta.antlers.html`
- Create: `resources/views/blocks/divider.antlers.html`

- [ ] **Step 1: `text_block.antlers.html`**

```html
<section class="section" data-reveal>
    <div class="container">
        <div class="text-block" data-align="{{ alignment ?? 'left' }}">
            {{ if eyebrow }}<p class="eyebrow" data-reveal-child>{{ eyebrow }}</p>{{ /if }}
            {{ if heading }}<h2 class="text-block__heading" data-reveal-child data-split-words>{{ heading }}</h2>{{ /if }}
            <div class="text-block__body" data-reveal-child>{{ body }}</div>
        </div>
    </div>
</section>
```

- [ ] **Step 2: `text_image.antlers.html`**

```html
<section class="section" data-reveal>
    <div class="container">
        <div class="text-image" data-reverse="{{ reverse ?? 'false' }}">
            <div class="text-image__image" data-aspect="{{ image_aspect ?? '3:4' }}" data-reveal-child>
                {{ if image }}
                    <img src="{{ image:url }}" alt="{{ image:alt ?? heading }}" loading="lazy">
                {{ /if }}
            </div>
            <div class="text-image__body" data-reveal-child>
                {{ if heading }}<h2 class="text-image__heading" data-split-words>{{ heading }}</h2>{{ /if }}
                <div>{{ body }}</div>
                {{ if cta_label && cta_link }}
                    <a href="{{ cta_link:url }}" class="btn text-image__cta">{{ cta_label }}<span class="btn__arrow">→</span></a>
                {{ /if }}
            </div>
        </div>
    </div>
</section>
```

- [ ] **Step 3: `cta_banner.antlers.html`**

```html
<section class="section" data-reveal>
    <div class="container">
        <div class="cta-banner" data-bg="{{ bg_style ?? 'dark' }}">
            <h2 class="cta-banner__heading" data-reveal-child data-split-words>{{ heading }}</h2>
            {{ if subtext }}<p class="cta-banner__subtext" data-reveal-child>{{ subtext }}</p>{{ /if }}
            {{ if cta_label && cta_link }}
                <a href="{{ cta_link:url }}" class="btn {{ bg_style == 'gold' ?= 'btn--ghost' }}">{{ cta_label }}<span class="btn__arrow">→</span></a>
            {{ /if }}
        </div>
    </div>
</section>
```

- [ ] **Step 4: `stats_row.antlers.html`**

```html
<section class="section section--tight" data-reveal>
    <div class="container">
        <div class="stats-row" style="--stats-count: {{ items | length }};">
            {{ items }}
                <div class="stat" data-reveal-child>
                    <div class="stat__number" data-counter-target="{{ number }}">{{ number }}</div>
                    <div class="stat__label">{{ label }}</div>
                </div>
            {{ /items }}
        </div>
    </div>
</section>
```

- [ ] **Step 5: `services_grid.antlers.html`**

```html
<section class="section services-grid" data-reveal>
    <div class="container">
        <header class="services-grid__header">
            {{ if heading }}<h2 data-reveal-child data-split-words>{{ heading }}</h2>{{ /if }}
            {{ if subheading }}<p class="lead" data-reveal-child>{{ subheading }}</p>{{ /if }}
        </header>
        <div class="services-grid__list">
            {{ if source == 'manual' }}
                {{ manual_items }}
                    {{ partial:blocks/service_card }}
                {{ /manual_items }}
            {{ else }}
                {{ collection:services limit="12" }}
                    {{ if category_filter == 'all' || category == category_filter }}
                        {{ partial:blocks/service_card }}
                    {{ /if }}
                {{ /collection:services }}
            {{ /if }}
        </div>
    </div>
</section>
```

- [ ] **Step 6: Create nested partial `resources/views/blocks/service_card.antlers.html`**

```html
<article class="service-card" data-reveal-child>
    <span class="service-card__category">{{ category == 'ai' ?= 'AI & Automation' }}{{ category == 'wine' ?= 'Enogastronomia' }}</span>
    <h3 class="service-card__title">{{ title }}</h3>
    {{ if summary }}<p class="service-card__summary">{{ summary }}</p>{{ /if }}
    {{ if price_from }}<p class="service-card__price">Da {{ price_from }}</p>{{ /if }}
    <a href="{{ url }}" class="btn btn--ghost service-card__cta">{{ cta_label ?? 'Scopri' }}<span class="btn__arrow">→</span></a>
</article>
```

- [ ] **Step 7: `projects_grid.antlers.html`**

```html
<section class="section projects-grid" data-reveal>
    <div class="container">
        {{ if heading }}<h2 data-reveal-child data-split-words style="margin-bottom: var(--space-7);">{{ heading }}</h2>{{ /if }}
        <div class="projects-grid__list">
            {{ collection:projects sort="year:desc" limit="{{ limit ?? 6 }}" }}
                {{ if featured_only == true && featured != true }}{{ continue }}{{ /if }}
                {{ if tag_filter != 'all' }}
                    {{ unless tags | contains(tag_filter) }}{{ continue }}{{ /unless }}
                {{ /if }}
                <a href="{{ url }}" class="card" data-reveal-child>
                    <div class="card__media">
                        {{ if cover_image }}
                            <img src="{{ cover_image:url }}" alt="{{ title }}" loading="lazy">
                        {{ /if }}
                    </div>
                    <div class="card__body">
                        <span class="card__tag">{{ year }}</span>
                        <h3 class="card__title">{{ title }}</h3>
                        {{ if summary }}<p class="card__summary">{{ summary }}</p>{{ /if }}
                    </div>
                </a>
            {{ /collection:projects }}
        </div>
    </div>
</section>
```

- [ ] **Step 8: `testimonial.antlers.html`**

```html
<section class="section" data-reveal>
    <div class="container">
        <blockquote class="testimonial">
            <p class="testimonial__quote" data-reveal-child>{{ quote }}</p>
            <figcaption class="testimonial__author" data-reveal-child>
                {{ if author_photo }}
                    <span class="testimonial__avatar"><img src="{{ author_photo:url }}" alt="{{ author_name }}"></span>
                {{ /if }}
                <span>
                    <span class="testimonial__name">{{ author_name }}</span><br>
                    <span class="testimonial__role">{{ author_role }}</span>
                </span>
            </figcaption>
        </blockquote>
    </div>
</section>
```

- [ ] **Step 9: `two_column_feature.antlers.html`**

```html
<section class="section" data-reveal>
    <div class="container">
        <div class="two-column-feature">
            {{ if heading }}<h2 class="two-column-feature__heading" data-reveal-child data-split-words>{{ heading }}</h2>{{ /if }}
            {{ columns }}
                <div class="two-column-feature__column" data-reveal-child>
                    {{ if icon != 'none' }}
                        <svg class="two-column-feature__icon" aria-hidden="true" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round">
                            {{ if icon == 'bot' }}<rect x="3" y="7" width="18" height="13" rx="2"/><path d="M12 3v4M8 12h.01M16 12h.01M9 17h6"/>{{ /if }}
                            {{ if icon == 'grape' }}<circle cx="8" cy="14" r="3"/><circle cx="15" cy="16" r="3"/><circle cx="11" cy="9" r="3"/><path d="M12 4v3"/>{{ /if }}
                            {{ if icon == 'sparkles' }}<path d="M12 3v18M3 12h18M5.5 5.5l13 13M18.5 5.5l-13 13"/>{{ /if }}
                            {{ if icon == 'flask' }}<path d="M10 2v6l-6 10a2 2 0 002 2h12a2 2 0 002-2l-6-10V2"/>{{ /if }}
                            {{ if icon == 'code' }}<polyline points="16 18 22 12 16 6"/><polyline points="8 6 2 12 8 18"/>{{ /if }}
                            {{ if icon == 'vineyard' }}<path d="M4 20h16M7 20V8M17 20V8M12 20V4"/>{{ /if }}
                        </svg>
                    {{ /if }}
                    <h3>{{ title }}</h3>
                    <p>{{ body }}</p>
                </div>
            {{ /columns }}
        </div>
    </div>
</section>
```

- [ ] **Step 10: `pricing_cards.antlers.html`**

```html
<section class="section pricing-cards" data-reveal>
    <div class="container">
        {{ if heading }}<h2 data-reveal-child data-split-words style="margin-bottom: var(--space-7);">{{ heading }}</h2>{{ /if }}
        <div class="pricing-cards__grid" style="--pricing-count: {{ cards | length }};">
            {{ cards }}
                <article class="pricing-card" data-featured="{{ featured ?? 'false' }}" data-reveal-child>
                    <h3 class="pricing-card__title">{{ title }}</h3>
                    <p class="pricing-card__price">{{ price }}</p>
                    {{ if summary }}<p class="pricing-card__summary">{{ summary }}</p>{{ /if }}
                    {{ if features }}
                        <ul class="pricing-card__features">
                            {{ features }}<li>{{ value }}</li>{{ /features }}
                        </ul>
                    {{ /if }}
                    {{ if cta_label && cta_link }}
                        <a href="{{ cta_link:url }}" class="btn pricing-card__cta">{{ cta_label }}<span class="btn__arrow">→</span></a>
                    {{ /if }}
                </article>
            {{ /cards }}
        </div>
    </div>
</section>
```

- [ ] **Step 11: `faq.antlers.html`**

```html
<section class="section" data-reveal>
    <div class="container">
        <div class="faq">
            {{ if heading }}<h2 class="faq__heading" data-reveal-child data-split-words>{{ heading }}</h2>{{ /if }}
            <div class="faq__list">
                {{ items }}
                    <div class="faq__item" data-faq-item>
                        <button class="faq__trigger" aria-expanded="false" data-faq-trigger>{{ question }}</button>
                        <div class="faq__content">{{ answer }}</div>
                    </div>
                {{ /items }}
            </div>
        </div>
    </div>
</section>
```

- [ ] **Step 12: `contact_cta.antlers.html`**

```html
<section class="section" data-reveal>
    <div class="container">
        <div class="contact-cta">
            <h2 class="contact-cta__heading" data-reveal-child>{{ heading }}</h2>
            {{ if subtext }}<p class="contact-cta__subtext" data-reveal-child>{{ subtext }}</p>{{ /if }}
            <form class="contact-cta__form" data-contact-inline-form>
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
                <label class="form__field">
                    <span class="form__label">Messaggio breve</span>
                    <textarea class="form__textarea" name="message" rows="3" required></textarea>
                </label>
                <button type="submit" class="btn contact-cta__submit">{{ submit_label ?? 'Scrivimi' }}<span class="btn__arrow">→</span></button>
            </form>
        </div>
    </div>
</section>
```

M5 attaches this form to the backend endpoint. For now `data-contact-inline-form` is a hook.

- [ ] **Step 13: `divider.antlers.html`**

```html
<div class="divider" data-style="{{ style ?? 'line' }}" aria-hidden="true"></div>
```

- [ ] **Step 14: Commit**

```bash
git add resources/views/blocks
git commit -m "feat(templates): block partials with reveal hooks"
```

---

## Task 9: `pages/index` template — render hero + sections loop

**Files:**
- Modify: `resources/views/pages/index.antlers.html`

- [ ] **Step 1: Replace template**

```html
<section class="hero hero--{{ variant ?? 'minimal' }}">
    {{ if variant == 'fullscreen' }}
        <canvas class="hero__canvas" data-hero-canvas aria-hidden="true"></canvas>
    {{ /if }}
    <div class="container hero__inner">
        {{ if eyebrow }}<p class="hero__eyebrow" data-reveal-child>{{ eyebrow }}</p>{{ /if }}
        <h1 class="hero__heading" data-split-lines data-reveal-child>
            {{ heading }}{{ if heading_em }} <em>{{ heading_em }}</em>{{ /if }}
        </h1>
        {{ if subtitle }}<p class="hero__subtitle" data-reveal-child>{{ subtitle }}</p>{{ /if }}
        {{ if cta_label && cta_link }}
            <a href="{{ cta_link:url }}" class="btn hero__cta" data-reveal-child>
                {{ cta_label }}<span class="btn__arrow">→</span>
            </a>
        {{ /if }}
        {{ if variant == 'split' && image }}
            <div class="hero__image" data-reveal-child>
                <img src="{{ image:url }}" alt="{{ image:alt ?? title }}">
            </div>
        {{ /if }}
    </div>
</section>

{{ sections }}
    {{ partial:"blocks/{{ type }}" }}
{{ /sections }}
```

- [ ] **Step 2: Warm stache**

```bash
php artisan statamic:stache:warm
```

- [ ] **Step 3: Load homepage**

Expected: hero renders with heading + em, blocks from M2 seed render (stats, two_column_feature, projects_grid empty, cta_banner). Styling now visible in Dark Editorial.

- [ ] **Step 4: Commit**

```bash
git add resources/views/pages/index.antlers.html
git commit -m "feat(templates): pages/index hero and sections loop"
```

---

## Task 10: Lenis smooth scroll integration

**Files:**
- Create: `resources/js/modules/smooth-scroll.js`
- Modify: `resources/js/app.js`

- [ ] **Step 1: Create `smooth-scroll.js`**

```javascript
import Lenis from 'lenis';

const reduceMotion = () => window.matchMedia('(prefers-reduced-motion: reduce)').matches;

export function initSmoothScroll() {
    if (reduceMotion()) return null;

    const intensity = document.documentElement.dataset.motion;
    if (intensity === 'off') return null;

    const lenis = new Lenis({
        duration: 1.05,
        easing: (t) => Math.min(1, 1.001 - Math.pow(2, -10 * t)),
        smoothWheel: true,
        smoothTouch: false,
    });

    const raf = (time) => {
        lenis.raf(time);
        requestAnimationFrame(raf);
    };
    requestAnimationFrame(raf);

    return lenis;
}
```

- [ ] **Step 2: Update `app.js`**

```javascript
import { initSmoothScroll } from './modules/smooth-scroll.js';
import { initNav } from './modules/nav.js';
import { initReveals } from './modules/reveals.js';
import { initFaq } from './modules/faq.js';
import { initCursor } from './modules/cursor.js';
import { initHeroCanvas } from './modules/hero-canvas.js';
import { initPageTransitions } from './modules/page-transitions.js';

const lenis = initSmoothScroll();
initNav();
initReveals(lenis);
initFaq();
initCursor();
initHeroCanvas();
initPageTransitions(lenis);
```

Lenis stub exists. Other modules created in the following tasks; the import lines will fail build until the files exist — we create empty stubs now to keep builds green.

Create stub files:
```bash
mkdir -p resources/js/modules
```

Each of these with stub export `export function initXxx() {}`:
- `resources/js/modules/nav.js`
- `resources/js/modules/reveals.js`
- `resources/js/modules/faq.js`
- `resources/js/modules/cursor.js`
- `resources/js/modules/hero-canvas.js`
- `resources/js/modules/page-transitions.js`

Example stub (`resources/js/modules/nav.js`):
```javascript
export function initNav() {}
```
Repeat for each stub file with its matching exported init name.

- [ ] **Step 3: Build and smoke-test**

```bash
npm run build
```
Expected: build passes. Reload site: smooth scroll active (try scrolling with trackpad).

- [ ] **Step 4: Commit**

```bash
git add resources/js
git commit -m "feat(motion): integrate lenis smooth scroll with reduced-motion fallback"
```

---

## Task 11: Text split helper (no paid GSAP plugin)

**Files:**
- Create: `resources/js/modules/split-text.js`

- [ ] **Step 1: Create split helper**

```javascript
export function splitIntoWords(element) {
    if (!element || element.dataset.splitApplied) return [];
    const text = element.textContent;
    element.textContent = '';
    const words = text.trim().split(/\s+/);
    const spans = words.map((word) => {
        const outer = document.createElement('span');
        outer.className = 'split-word';
        outer.style.display = 'inline-block';
        outer.style.overflow = 'hidden';
        const inner = document.createElement('span');
        inner.className = 'split-word__inner';
        inner.style.display = 'inline-block';
        inner.textContent = word + ' ';
        outer.appendChild(inner);
        element.appendChild(outer);
        return inner;
    });
    element.dataset.splitApplied = 'true';
    return spans;
}

export function splitIntoLines(element) {
    // Best-effort line split: wrap words, measure, group by line.
    const wordInners = splitIntoWords(element);
    if (!wordInners.length) return [];
    const linesMap = new Map();
    wordInners.forEach((inner) => {
        const top = inner.getBoundingClientRect().top;
        const key = Math.round(top);
        if (!linesMap.has(key)) linesMap.set(key, []);
        linesMap.get(key).push(inner);
    });
    const lines = [];
    linesMap.forEach((inners) => {
        const container = document.createElement('span');
        container.className = 'split-line';
        container.style.display = 'block';
        container.style.overflow = 'hidden';
        inners.forEach((inner) => {
            container.appendChild(inner.parentElement);
        });
        lines.push(container);
    });
    return lines;
}
```

- [ ] **Step 2: Commit**

```bash
git add resources/js/modules/split-text.js
git commit -m "feat(motion): custom split-words/split-lines helpers"
```

---

## Task 12: Scroll reveal module (GSAP + IntersectionObserver)

**Files:**
- Modify: `resources/js/modules/reveals.js`

- [ ] **Step 1: Replace stub with implementation**

```javascript
import { gsap } from 'gsap';
import { ScrollTrigger } from 'gsap/ScrollTrigger';
import { splitIntoWords } from './split-text.js';

gsap.registerPlugin(ScrollTrigger);

const reduceMotion = () => window.matchMedia('(prefers-reduced-motion: reduce)').matches;

function revealNow(el) {
    el.style.opacity = '1';
    el.style.transform = 'none';
}

export function initReveals(lenis) {
    const motion = document.documentElement.dataset.motion ?? 'high';

    // Link Lenis to ScrollTrigger so scroll-linked animations match smooth scroll.
    if (lenis) {
        lenis.on('scroll', ScrollTrigger.update);
        gsap.ticker.add((time) => lenis.raf(time * 1000));
        gsap.ticker.lagSmoothing(0);
    }

    if (reduceMotion() || motion === 'off') {
        document.querySelectorAll('[data-reveal], [data-reveal-child]').forEach(revealNow);
        return;
    }

    // Split-words / split-lines preparation.
    document.querySelectorAll('[data-split-words]').forEach((el) => splitIntoWords(el));
    document.querySelectorAll('[data-split-lines]').forEach((el) => splitIntoWords(el));

    // Set up reveals.
    gsap.set('[data-reveal-child]', { opacity: 0, y: 24 });
    gsap.set('.split-word__inner', { yPercent: 100 });

    const sections = document.querySelectorAll('[data-reveal]');
    sections.forEach((section) => {
        ScrollTrigger.create({
            trigger: section,
            start: 'top 80%',
            once: true,
            onEnter: () => {
                const children = section.querySelectorAll('[data-reveal-child]');
                const words = section.querySelectorAll('.split-word__inner');

                const tl = gsap.timeline({ defaults: { ease: 'power3.out', duration: 0.9 } });
                if (words.length) {
                    tl.to(words, { yPercent: 0, stagger: 0.04 }, 0);
                }
                if (children.length) {
                    tl.to(children, { opacity: 1, y: 0, stagger: 0.08 }, words.length ? 0.2 : 0);
                }
            },
        });
    });

    // Hero first-load animation (always runs, no scroll trigger).
    const hero = document.querySelector('.hero');
    if (hero) {
        const words = hero.querySelectorAll('.split-word__inner');
        const children = hero.querySelectorAll('[data-reveal-child]');
        const tl = gsap.timeline({ defaults: { ease: 'power3.out' } });
        if (words.length) tl.to(words, { yPercent: 0, duration: 0.9, stagger: 0.04 });
        if (children.length) tl.to(children, { opacity: 1, y: 0, duration: 0.7, stagger: 0.08 }, '-=0.5');
    }

    // Refresh ScrollTrigger after fonts/images load so trigger points are accurate.
    window.addEventListener('load', () => ScrollTrigger.refresh());
}
```

- [ ] **Step 2: Add minimal SCSS for split elements**

Append to `resources/css/base/_typography.scss`:
```scss
.split-word {
    white-space: normal;
}
.split-word__inner {
    will-change: transform;
}
```

- [ ] **Step 3: Build + smoke-test**

```bash
npm run build
```
Reload homepage: hero heading should reveal with words sliding up, sections below fade/slide on scroll.

- [ ] **Step 4: Commit**

```bash
git add resources/js/modules/reveals.js resources/css/base/_typography.scss
git commit -m "feat(motion): scroll reveal with split-word hero animation"
```

---

## Task 13: Site header scroll behavior

**Files:**
- Modify: `resources/js/modules/nav.js`

- [ ] **Step 1: Implement scroll-linked nav**

```javascript
export function initNav() {
    const header = document.querySelector('[data-site-header]');
    if (!header) return;

    let lastY = window.scrollY;
    const threshold = 80;

    const onScroll = () => {
        const y = window.scrollY;
        header.dataset.scrolled = y > threshold ? 'true' : 'false';
        if (Math.abs(y - lastY) < 8) return;
        header.dataset.hidden = y > lastY && y > 200 ? 'true' : 'false';
        lastY = y;
    };

    onScroll();
    window.addEventListener('scroll', onScroll, { passive: true });

    // Mobile nav toggle.
    const nav = document.querySelector('.site-nav');
    const toggle = document.createElement('button');
    toggle.className = 'site-nav__toggle';
    toggle.setAttribute('aria-expanded', 'false');
    toggle.textContent = 'Menu';
    header.appendChild(toggle);

    toggle.addEventListener('click', () => {
        const open = nav.dataset.open === 'true';
        nav.dataset.open = open ? 'false' : 'true';
        toggle.setAttribute('aria-expanded', String(!open));
        toggle.textContent = open ? 'Menu' : 'Chiudi';
    });
}
```

- [ ] **Step 2: Commit**

```bash
git add resources/js/modules/nav.js
git commit -m "feat(nav): scroll-linked header and mobile toggle"
```

---

## Task 14: FAQ accordion behavior

**Files:**
- Modify: `resources/js/modules/faq.js`

- [ ] **Step 1: Implement**

```javascript
export function initFaq() {
    const triggers = document.querySelectorAll('[data-faq-trigger]');
    triggers.forEach((trigger) => {
        trigger.addEventListener('click', () => {
            const item = trigger.closest('[data-faq-item]');
            if (!item) return;
            const isOpen = item.dataset.open === 'true';
            item.dataset.open = isOpen ? 'false' : 'true';
            trigger.setAttribute('aria-expanded', String(!isOpen));
        });
    });
}
```

- [ ] **Step 2: Commit**

```bash
git add resources/js/modules/faq.js
git commit -m "feat(ui): faq accordion behavior"
```

---

## Task 15: Custom magnetic cursor (desktop only)

**Files:**
- Modify: `resources/js/modules/cursor.js`
- Create: `resources/css/components/_cursor.scss`
- Modify: `resources/css/components/_index.scss`

- [ ] **Step 1: `_cursor.scss`**

```scss
.cursor {
    position: fixed;
    top: 0;
    left: 0;
    width: 6px;
    height: 6px;
    border-radius: 999px;
    background: var(--accent-primary);
    z-index: 9998;
    pointer-events: none;
    transform: translate3d(-100px, -100px, 0);
    mix-blend-mode: difference;
    display: none;
}

.cursor-ring {
    position: fixed;
    top: 0;
    left: 0;
    width: 32px;
    height: 32px;
    border: 1px solid var(--accent-primary);
    border-radius: 999px;
    z-index: 9997;
    pointer-events: none;
    transform: translate3d(-100px, -100px, 0);
    transition: width 200ms var(--ease-out), height 200ms var(--ease-out);
    display: none;
}

@media (pointer: fine) {
    .cursor,
    .cursor-ring {
        display: block;
    }
    body {
        cursor: none;
    }
    a,
    button {
        cursor: none;
    }
}

.cursor-ring[data-hover='true'] {
    width: 56px;
    height: 56px;
}
```

Append `@use 'cursor';` to `resources/css/components/_index.scss`.

- [ ] **Step 2: `cursor.js`**

```javascript
const reduceMotion = () => window.matchMedia('(prefers-reduced-motion: reduce)').matches;
const isFine = () => window.matchMedia('(pointer: fine)').matches;

export function initCursor() {
    if (reduceMotion() || !isFine()) return;

    const dot = document.createElement('div');
    dot.className = 'cursor';
    const ring = document.createElement('div');
    ring.className = 'cursor-ring';
    document.body.append(dot, ring);

    let mouseX = 0;
    let mouseY = 0;
    let ringX = 0;
    let ringY = 0;

    window.addEventListener('mousemove', (e) => {
        mouseX = e.clientX;
        mouseY = e.clientY;
        dot.style.transform = `translate3d(${mouseX - 3}px, ${mouseY - 3}px, 0)`;
    });

    const loop = () => {
        ringX += (mouseX - ringX) * 0.15;
        ringY += (mouseY - ringY) * 0.15;
        ring.style.transform = `translate3d(${ringX - 16}px, ${ringY - 16}px, 0)`;
        requestAnimationFrame(loop);
    };
    loop();

    const hoverables = document.querySelectorAll('a, button, .card, .service-card, .pricing-card');
    hoverables.forEach((el) => {
        el.addEventListener('mouseenter', () => (ring.dataset.hover = 'true'));
        el.addEventListener('mouseleave', () => (ring.dataset.hover = 'false'));
    });
}
```

- [ ] **Step 3: Commit**

```bash
git add resources/js/modules/cursor.js resources/css/components/_cursor.scss resources/css/components/_index.scss
git commit -m "feat(ui): desktop magnetic cursor with hover expansion"
```

---

## Task 16: Hero canvas effect (grain + floating lines)

**Files:**
- Modify: `resources/js/modules/hero-canvas.js`

- [ ] **Step 1: Implement canvas animation**

```javascript
const reduceMotion = () => window.matchMedia('(prefers-reduced-motion: reduce)').matches;

export function initHeroCanvas() {
    const motion = document.documentElement.dataset.motion ?? 'high';
    if (motion !== 'high' || reduceMotion()) return;

    const canvas = document.querySelector('[data-hero-canvas]');
    if (!canvas) return;
    const ctx = canvas.getContext('2d');
    let width = 0;
    let height = 0;
    const dpr = Math.min(window.devicePixelRatio || 1, 2);

    const resize = () => {
        const rect = canvas.getBoundingClientRect();
        width = rect.width;
        height = rect.height;
        canvas.width = width * dpr;
        canvas.height = height * dpr;
        ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    };
    resize();
    window.addEventListener('resize', resize);

    const points = [];
    const pointCount = 48;
    for (let i = 0; i < pointCount; i++) {
        points.push({
            x: Math.random(),
            y: Math.random(),
            vx: (Math.random() - 0.5) * 0.0006,
            vy: (Math.random() - 0.5) * 0.0006,
        });
    }

    let running = true;
    const onVisibility = () => (running = !document.hidden);
    document.addEventListener('visibilitychange', onVisibility);

    const draw = () => {
        if (!running) {
            requestAnimationFrame(draw);
            return;
        }
        ctx.clearRect(0, 0, width, height);

        // Grain dots.
        ctx.fillStyle = 'rgba(201, 169, 97, 0.08)';
        for (const p of points) {
            p.x += p.vx;
            p.y += p.vy;
            if (p.x < 0 || p.x > 1) p.vx *= -1;
            if (p.y < 0 || p.y > 1) p.vy *= -1;
            ctx.beginPath();
            ctx.arc(p.x * width, p.y * height, 1.2, 0, Math.PI * 2);
            ctx.fill();
        }

        // Thin lines between close points.
        ctx.strokeStyle = 'rgba(201, 169, 97, 0.10)';
        ctx.lineWidth = 0.6;
        for (let i = 0; i < points.length; i++) {
            for (let j = i + 1; j < points.length; j++) {
                const dx = (points[i].x - points[j].x) * width;
                const dy = (points[i].y - points[j].y) * height;
                const dist = Math.hypot(dx, dy);
                if (dist < 160) {
                    ctx.globalAlpha = 1 - dist / 160;
                    ctx.beginPath();
                    ctx.moveTo(points[i].x * width, points[i].y * height);
                    ctx.lineTo(points[j].x * width, points[j].y * height);
                    ctx.stroke();
                }
            }
        }
        ctx.globalAlpha = 1;

        requestAnimationFrame(draw);
    };
    requestAnimationFrame(draw);
}
```

- [ ] **Step 2: Commit**

```bash
git add resources/js/modules/hero-canvas.js
git commit -m "feat(motion): hero canvas with grain and linked-dot effect"
```

---

## Task 17: Page transitions (lightweight, non-SPA)

**Files:**
- Modify: `resources/js/modules/page-transitions.js`
- Create: `resources/css/components/_page-transition.scss`
- Modify: `resources/css/components/_index.scss`

- [ ] **Step 1: `_page-transition.scss`**

```scss
.page-transition-overlay {
    position: fixed;
    inset: 0;
    background: var(--bg-base);
    z-index: 10000;
    transform: translateY(100%);
    pointer-events: none;
    will-change: transform;
}
```

Append `@use 'page-transition';` to `resources/css/components/_index.scss`.

- [ ] **Step 2: `page-transitions.js`**

```javascript
import { gsap } from 'gsap';

const reduceMotion = () => window.matchMedia('(prefers-reduced-motion: reduce)').matches;

export function initPageTransitions(lenis) {
    if (reduceMotion()) return;

    const overlay = document.createElement('div');
    overlay.className = 'page-transition-overlay';
    document.body.appendChild(overlay);

    const isInternal = (href) => {
        try {
            const url = new URL(href, window.location.href);
            return url.origin === window.location.origin;
        } catch {
            return false;
        }
    };

    const shouldIntercept = (anchor) => {
        if (!anchor || !anchor.href) return false;
        if (anchor.target === '_blank') return false;
        if (anchor.hasAttribute('download')) return false;
        if (anchor.dataset.noTransition === 'true') return false;
        if (!isInternal(anchor.href)) return false;
        if (anchor.getAttribute('href')?.startsWith('#')) return false;
        return true;
    };

    document.addEventListener('click', (event) => {
        if (event.metaKey || event.ctrlKey || event.shiftKey) return;
        const anchor = event.target.closest('a');
        if (!shouldIntercept(anchor)) return;
        event.preventDefault();
        const href = anchor.href;

        const tl = gsap.timeline();
        tl.to(overlay, { y: 0, duration: 0.45, ease: 'power3.in' });
        tl.call(() => {
            window.location.href = href;
        });
    });

    // Entry animation on fresh load.
    gsap.set(overlay, { y: 0 });
    requestAnimationFrame(() => {
        gsap.to(overlay, {
            y: '-100%',
            duration: 0.6,
            ease: 'power3.out',
            onComplete: () => {
                gsap.set(overlay, { y: '100%' });
            },
        });
    });
}
```

- [ ] **Step 3: Commit**

```bash
git add resources/js/modules/page-transitions.js resources/css/components/_page-transition.scss resources/css/components/_index.scss
git commit -m "feat(motion): lightweight page transitions with overlay"
```

---

## Task 18: Expose theme animation intensity to the DOM

**Files:**
- Modify: `resources/views/layout.antlers.html`

- [ ] **Step 1: Read global and attach to `<html>`**

Replace `<html lang="{{ site:short_locale }}">` with:
```html
<html lang="{{ site:short_locale }}" data-motion="{{ globals:theme:animation_intensity ?? 'high' }}">
```

Also add data attribute for density on body:
```html
<body class="theme-dark-editorial" data-density="{{ globals:theme:density ?? 'normal' }}">
```

- [ ] **Step 2: Density → CSS var**

Append to `resources/css/tokens/_space.scss`:
```scss
body[data-density='compact'] { --density: 0.85; }
body[data-density='spacious'] { --density: 1.15; }
```

- [ ] **Step 3: Commit**

```bash
git add resources/views/layout.antlers.html resources/css/tokens/_space.scss
git commit -m "feat(theme): expose motion intensity and density attributes"
```

---

## Task 19: Responsive QA pass

**Files:**
- Modify (as needed): any SCSS file surfacing issues

- [ ] **Step 1: Test at 375px, 768px, 1024px, 1440px**

Use browser DevTools device toolbar or resize window. For each breakpoint open each seeded page:
- `/`
- `/about`
- `/ai-engineering`
- `/consulenze`
- `/wlist`
- `/contatti`

Note any issues (overflowing text, broken grid, unreadable contrast, layout stacking).

- [ ] **Step 2: Fix inline**

For each issue, open the relevant SCSS file and patch. Common cases:
- Hero heading overflow at 375 → reduce clamp min.
- Two-column feature columns glued → add gap.
- Nav items wrapping → hide behind mobile toggle (already done ≤ 768).

- [ ] **Step 3: Lighthouse local run**

Run in Chrome DevTools → Lighthouse → Mobile → Performance + Accessibility. Record scores (target ≥ 85 perf, ≥ 95 a11y).

Create `docs/superpowers/plans/m3-lighthouse.md` with:
```markdown
# M3 Local Lighthouse

Date: <YYYY-MM-DD>
Device: Mobile
Performance: <score>
Accessibility: <score>
Best Practices: <score>
SEO: <score>

Notes:
- <observations>
```

Commit:
```bash
git add resources/css docs/superpowers/plans/m3-lighthouse.md
git commit -m "fix(responsive): tighten breakpoints based on lighthouse pass"
```

---

## Task 20: Deploy M3 to production

**Files:**
- None.

- [ ] **Step 1: Push main**

```bash
git push origin main
```

- [ ] **Step 2: On Hostinger run deploy**

SSH into Hostinger, cd into project root, run:
```bash
./deploy/deploy.sh
```
Expected: pulls, installs, builds, warms cache.

- [ ] **Step 3: Verify production**

Open https://valentinoclementi.com and spot-check hero animation, scroll reveals, nav scrolled state, page transition.

- [ ] **Step 4: Commit note**

Append to `docs/superpowers/plans/m1-live.md`:
```
M3 deployed: <YYYY-MM-DD>
```
Commit + push.

---

## Acceptance criteria

- [ ] All 12 block partials render their seeded content with correct styling.
- [ ] Hero heading animates in with word reveal on first load.
- [ ] Scroll reveals trigger on every section on every page.
- [ ] Lenis smooth scroll active when motion not reduced; native scroll when reduced.
- [ ] Hero canvas runs at ≥ 50 fps on mid-range laptop.
- [ ] FAQ items expand/collapse on click.
- [ ] Page transitions slide the overlay on link click and at page enter.
- [ ] Custom cursor visible on desktop with fine pointer; absent on touch devices.
- [ ] `prefers-reduced-motion: reduce` disables Lenis, GSAP animations, cursor, hero canvas, and page transitions.
- [ ] Lighthouse performance ≥ 85 on mobile local run.

---

## Risks and mitigations

- **FOUC with preloaded Google Fonts**: acceptable; font-display swap already keeps text readable. If jarring, self-host the two variable fonts in M6.
- **SplitText free implementation edge cases** (non-Latin scripts, emoji): all copy is Italian/English, safe.
- **Hero canvas perf on low-end phones**: hidden automatically when `animation_intensity !== 'high'` — admin can downgrade in M4.
- **Page transition intercept breaks browser back/forward**: forward always works (normal navigation). Back relies on the overlay starting hidden again via `pageshow` — if regressions appear, wire a `pageshow` listener that resets overlay to `y: 100%`.
- **Lenis + native anchor jumps**: internal `#hash` links excluded from intercept; Lenis `scrollTo` can be wired later if smooth anchor behavior is needed.
