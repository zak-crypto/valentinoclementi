# M2 — Content Structure Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Define blueprints, fieldsets, collections, globals, navigation, and seed v1 page entries so admin can compose content through the Control Panel.

**Architecture:** Statamic flat-file content model. Shared hero + seo fieldsets reused across blueprints. Replicator field `sections` on `pages` blueprint with one block per fieldset. Collections `pages`, `projects`, `services` with dedicated blueprints. Globals `site`, `theme`, `cookie_banner`, plus Statamic navigation tree `primary` and `footer`.

**Tech Stack:** Statamic 5 YAML blueprints and fieldsets, Markdown entries.

**Spec reference:** [specs §4, §5](../specs/2026-04-18-valentinoclementi-website-design.md).
**Depends on:** M1 foundation plan complete.

---

## Task 1: Shared SEO fieldset

**Files:**
- Create: `resources/fieldsets/seo.yaml`

- [ ] **Step 1: Write fieldset**

Content:
```yaml
title: SEO
fields:
  -
    handle: meta_title
    field:
      type: text
      display: 'Meta title'
      instructions: 'Override default title. Keep under 60 chars.'
      max_items: 1
  -
    handle: meta_description
    field:
      type: textarea
      display: 'Meta description'
      instructions: 'Under 160 chars.'
  -
    handle: og_image
    field:
      type: assets
      container: assets
      max_files: 1
      display: 'Open Graph image'
  -
    handle: no_index
    field:
      type: toggle
      display: 'Prevent indexing'
      default: false
```

- [ ] **Step 2: Commit**

Run:
```bash
git add resources/fieldsets/seo.yaml
git commit -m "feat(cms): add seo fieldset"
```

---

## Task 2: Shared Hero fieldset

**Files:**
- Create: `resources/fieldsets/hero.yaml`

- [ ] **Step 1: Write fieldset**

Content:
```yaml
title: Hero
fields:
  -
    handle: eyebrow
    field:
      type: text
      display: 'Eyebrow (kicker)'
  -
    handle: heading
    field:
      type: textarea
      display: 'Heading'
      instructions: 'Main heading. Plain text. Use line breaks to control visual wrap.'
  -
    handle: heading_em
    field:
      type: text
      display: 'Heading emphasis'
      instructions: 'Short phrase rendered italic in accent color.'
  -
    handle: subtitle
    field:
      type: textarea
      display: 'Subtitle'
  -
    handle: cta_label
    field:
      type: text
      display: 'CTA label'
  -
    handle: cta_link
    field:
      type: link
      display: 'CTA link'
  -
    handle: variant
    field:
      type: select
      display: 'Hero layout variant'
      options:
        minimal: Minimal
        split: 'Split (image + title)'
        fullscreen: 'Fullscreen narrative'
      default: minimal
  -
    handle: image
    field:
      type: assets
      container: assets
      max_files: 1
      display: 'Hero image (split/fullscreen variants)'
```

- [ ] **Step 2: Commit**

```bash
git add resources/fieldsets/hero.yaml
git commit -m "feat(cms): add hero fieldset"
```

---

## Task 3: Block fieldset — text_block

**Files:**
- Create: `resources/fieldsets/blocks/text_block.yaml`

- [ ] **Step 1: Write fieldset**

Content:
```yaml
title: 'Text block'
fields:
  -
    handle: eyebrow
    field:
      type: text
      display: Eyebrow
  -
    handle: heading
    field:
      type: text
      display: Heading
  -
    handle: body
    field:
      type: bard
      display: Body
      save_html: true
      buttons:
        - bold
        - italic
        - unorderedlist
        - orderedlist
        - link
        - h2
        - h3
        - blockquote
  -
    handle: alignment
    field:
      type: select
      display: Alignment
      options:
        left: Left
        center: Center
      default: left
```

- [ ] **Step 2: Commit**

```bash
git add resources/fieldsets/blocks/text_block.yaml
git commit -m "feat(cms): add text_block fieldset"
```

---

## Task 4: Block fieldset — text_image

**Files:**
- Create: `resources/fieldsets/blocks/text_image.yaml`

- [ ] **Step 1: Write fieldset**

Content:
```yaml
title: 'Text + image'
fields:
  -
    handle: image
    field:
      type: assets
      container: assets
      max_files: 1
      display: Image
  -
    handle: heading
    field:
      type: text
      display: Heading
  -
    handle: body
    field:
      type: bard
      display: Body
      save_html: true
      buttons: [bold, italic, link, unorderedlist]
  -
    handle: cta_label
    field:
      type: text
      display: 'CTA label'
  -
    handle: cta_link
    field:
      type: link
      display: 'CTA link'
  -
    handle: reverse
    field:
      type: toggle
      display: 'Reverse (image right)'
      default: false
  -
    handle: image_aspect
    field:
      type: select
      display: 'Image aspect'
      options:
        '3:4': 'Portrait 3:4'
        '16:9': 'Wide 16:9'
        '1:1': 'Square'
      default: '3:4'
```

- [ ] **Step 2: Commit**

```bash
git add resources/fieldsets/blocks/text_image.yaml
git commit -m "feat(cms): add text_image fieldset"
```

---

## Task 5: Block fieldset — cta_banner

**Files:**
- Create: `resources/fieldsets/blocks/cta_banner.yaml`

- [ ] **Step 1: Write fieldset**

Content:
```yaml
title: 'CTA banner'
fields:
  -
    handle: heading
    field: { type: text, display: Heading }
  -
    handle: subtext
    field: { type: textarea, display: Subtext }
  -
    handle: cta_label
    field: { type: text, display: 'CTA label' }
  -
    handle: cta_link
    field: { type: link, display: 'CTA link' }
  -
    handle: bg_style
    field:
      type: select
      display: Background
      options:
        dark: 'Dark base'
        gold: 'Gold accent'
      default: dark
```

- [ ] **Step 2: Commit**

```bash
git add resources/fieldsets/blocks/cta_banner.yaml
git commit -m "feat(cms): add cta_banner fieldset"
```

---

## Task 6: Block fieldset — stats_row

**Files:**
- Create: `resources/fieldsets/blocks/stats_row.yaml`

- [ ] **Step 1: Write fieldset**

Content:
```yaml
title: 'Stats row'
fields:
  -
    handle: items
    field:
      type: grid
      display: Stats
      min_rows: 2
      max_rows: 4
      mode: stacked
      fields:
        -
          handle: number
          field: { type: text, display: 'Number or short string', width: 50 }
        -
          handle: label
          field: { type: text, display: Label, width: 50 }
```

- [ ] **Step 2: Commit**

```bash
git add resources/fieldsets/blocks/stats_row.yaml
git commit -m "feat(cms): add stats_row fieldset"
```

---

## Task 7: Block fieldset — services_grid

**Files:**
- Create: `resources/fieldsets/blocks/services_grid.yaml`

- [ ] **Step 1: Write fieldset**

Content:
```yaml
title: 'Services grid'
fields:
  -
    handle: heading
    field: { type: text, display: Heading }
  -
    handle: subheading
    field: { type: textarea, display: Subheading }
  -
    handle: source
    field:
      type: select
      display: Source
      options:
        auto: 'Auto from Services collection'
        manual: 'Manual pick'
      default: auto
  -
    handle: category_filter
    field:
      type: select
      display: 'Category filter (auto only)'
      options:
        all: All
        ai: 'AI only'
        wine: 'Wine only'
      default: all
      if:
        source: 'equals auto'
  -
    handle: manual_items
    field:
      type: entries
      collections: [services]
      display: 'Pick services'
      if:
        source: 'equals manual'
```

- [ ] **Step 2: Commit**

```bash
git add resources/fieldsets/blocks/services_grid.yaml
git commit -m "feat(cms): add services_grid fieldset"
```

---

## Task 8: Block fieldset — projects_grid

**Files:**
- Create: `resources/fieldsets/blocks/projects_grid.yaml`

- [ ] **Step 1: Write fieldset**

Content:
```yaml
title: 'Projects grid'
fields:
  -
    handle: heading
    field: { type: text, display: Heading }
  -
    handle: tag_filter
    field:
      type: select
      display: 'Tag filter'
      options:
        all: All
        ai: AI
        wine: Wine
        both: Both
      default: all
  -
    handle: limit
    field:
      type: integer
      display: 'Max items'
      default: 6
  -
    handle: featured_only
    field:
      type: toggle
      display: 'Featured only'
      default: false
```

- [ ] **Step 2: Commit**

```bash
git add resources/fieldsets/blocks/projects_grid.yaml
git commit -m "feat(cms): add projects_grid fieldset"
```

---

## Task 9: Block fieldset — testimonial

**Files:**
- Create: `resources/fieldsets/blocks/testimonial.yaml`

- [ ] **Step 1: Write fieldset**

Content:
```yaml
title: Testimonial
fields:
  -
    handle: quote
    field: { type: textarea, display: Quote }
  -
    handle: author_name
    field: { type: text, display: 'Author name' }
  -
    handle: author_role
    field: { type: text, display: 'Author role' }
  -
    handle: author_photo
    field:
      type: assets
      container: assets
      max_files: 1
      display: 'Author photo (optional)'
```

- [ ] **Step 2: Commit**

```bash
git add resources/fieldsets/blocks/testimonial.yaml
git commit -m "feat(cms): add testimonial fieldset"
```

---

## Task 10: Block fieldset — two_column_feature

**Files:**
- Create: `resources/fieldsets/blocks/two_column_feature.yaml`

- [ ] **Step 1: Write fieldset**

Content:
```yaml
title: 'Two-column feature'
fields:
  -
    handle: heading
    field: { type: text, display: Heading }
  -
    handle: columns
    field:
      type: grid
      min_rows: 2
      max_rows: 2
      mode: stacked
      fields:
        -
          handle: icon
          field:
            type: select
            display: Icon
            options:
              bot: Bot
              flask: Flask
              grape: Grape
              sparkles: Sparkles
              code: Code
              vineyard: Vineyard
              none: None
            default: none
        -
          handle: title
          field: { type: text, display: Title }
        -
          handle: body
          field: { type: textarea, display: Body }
```

- [ ] **Step 2: Commit**

```bash
git add resources/fieldsets/blocks/two_column_feature.yaml
git commit -m "feat(cms): add two_column_feature fieldset"
```

---

## Task 11: Block fieldset — pricing_cards

**Files:**
- Create: `resources/fieldsets/blocks/pricing_cards.yaml`

- [ ] **Step 1: Write fieldset**

Content:
```yaml
title: 'Pricing cards'
fields:
  -
    handle: heading
    field: { type: text, display: Heading }
  -
    handle: cards
    field:
      type: grid
      min_rows: 1
      max_rows: 4
      mode: stacked
      fields:
        -
          handle: title
          field: { type: text, display: Title }
        -
          handle: price
          field: { type: text, display: Price (display string) }
        -
          handle: summary
          field: { type: textarea, display: Summary }
        -
          handle: features
          field:
            type: list
            display: Features
        -
          handle: cta_label
          field: { type: text, display: 'CTA label' }
        -
          handle: cta_link
          field: { type: link, display: 'CTA link' }
        -
          handle: featured
          field: { type: toggle, display: 'Highlight card' }
```

- [ ] **Step 2: Commit**

```bash
git add resources/fieldsets/blocks/pricing_cards.yaml
git commit -m "feat(cms): add pricing_cards fieldset"
```

---

## Task 12: Block fieldset — faq

**Files:**
- Create: `resources/fieldsets/blocks/faq.yaml`

- [ ] **Step 1: Write fieldset**

Content:
```yaml
title: FAQ
fields:
  -
    handle: heading
    field: { type: text, display: Heading }
  -
    handle: items
    field:
      type: grid
      min_rows: 1
      mode: stacked
      fields:
        -
          handle: question
          field: { type: text, display: Question }
        -
          handle: answer
          field:
            type: bard
            display: Answer
            save_html: true
            buttons: [bold, italic, link, unorderedlist]
```

- [ ] **Step 2: Commit**

```bash
git add resources/fieldsets/blocks/faq.yaml
git commit -m "feat(cms): add faq fieldset"
```

---

## Task 13: Block fieldset — contact_cta (inline form)

**Files:**
- Create: `resources/fieldsets/blocks/contact_cta.yaml`

- [ ] **Step 1: Write fieldset**

Content:
```yaml
title: 'Inline contact CTA'
fields:
  -
    handle: heading
    field: { type: text, display: Heading }
  -
    handle: subtext
    field: { type: textarea, display: Subtext }
  -
    handle: submit_label
    field: { type: text, display: 'Submit label', default: 'Scrivimi' }
```

- [ ] **Step 2: Commit**

```bash
git add resources/fieldsets/blocks/contact_cta.yaml
git commit -m "feat(cms): add contact_cta fieldset"
```

---

## Task 14: Block fieldset — divider

**Files:**
- Create: `resources/fieldsets/blocks/divider.yaml`

- [ ] **Step 1: Write fieldset**

Content:
```yaml
title: Divider
fields:
  -
    handle: style
    field:
      type: select
      display: Style
      options:
        line: 'Hairline'
        gold: 'Gold accent'
        ornament: 'Ornament'
      default: line
```

- [ ] **Step 2: Commit**

```bash
git add resources/fieldsets/blocks/divider.yaml
git commit -m "feat(cms): add divider fieldset"
```

---

## Task 15: `pages` blueprint with Replicator sections

**Files:**
- Create: `resources/blueprints/collections/pages/page.yaml`

- [ ] **Step 1: Write blueprint**

Content:
```yaml
title: Page
tabs:
  main:
    display: Main
    sections:
      -
        display: Basics
        fields:
          -
            handle: title
            field:
              type: text
              display: Title
              validate: required
          -
            handle: slug
            field:
              type: slug
              display: Slug
              from: title
              validate: required
          -
            handle: published
            field: { type: toggle, display: Published, default: true }
      -
        display: Hero
        fields:
          -
            import: hero
      -
        display: Sections
        fields:
          -
            handle: sections
            field:
              type: replicator
              display: Sections
              collapse: accordion
              sets:
                text_block: { import: 'blocks/text_block' }
                text_image: { import: 'blocks/text_image' }
                cta_banner: { import: 'blocks/cta_banner' }
                stats_row: { import: 'blocks/stats_row' }
                services_grid: { import: 'blocks/services_grid' }
                projects_grid: { import: 'blocks/projects_grid' }
                testimonial: { import: 'blocks/testimonial' }
                two_column_feature: { import: 'blocks/two_column_feature' }
                pricing_cards: { import: 'blocks/pricing_cards' }
                faq: { import: 'blocks/faq' }
                contact_cta: { import: 'blocks/contact_cta' }
                divider: { import: 'blocks/divider' }
  seo:
    display: SEO
    sections:
      -
        fields:
          -
            import: seo
```

- [ ] **Step 2: Verify CP renders blueprint**

Open http://valentinoclementi.test/cp → Collections → Pages → Edit Home entry. You should see tabs Main + SEO and the Sections replicator with all 12 block types available.

If blueprint error, check `php artisan statamic:stache:clear` and reload.

- [ ] **Step 3: Commit**

```bash
git add resources/blueprints/collections/pages/page.yaml
git commit -m "feat(cms): add pages blueprint with replicator sections"
```

---

## Task 16: `pages` collection config update

**Files:**
- Modify: `content/collections/pages.yaml`

- [ ] **Step 1: Update config**

Replace contents of `content/collections/pages.yaml`:
```yaml
title: Pages
route: '{slug}'
blueprints:
  - page
template: pages/index
sort_dir: asc
inject: true
```

- [ ] **Step 2: Reload CP, verify**

Home entry now shows the full blueprint UI.

- [ ] **Step 3: Commit**

```bash
git add content/collections/pages.yaml
git commit -m "feat(cms): wire pages blueprint"
```

---

## Task 17: `projects` collection and blueprint

**Files:**
- Create: `content/collections/projects.yaml`
- Create: `resources/blueprints/collections/projects/project.yaml`

- [ ] **Step 1: Create collection config**

`content/collections/projects.yaml`:
```yaml
title: Projects
route: /projects/{slug}
blueprints:
  - project
template: projects/show
sort_field: year
sort_dir: desc
```

- [ ] **Step 2: Create blueprint**

`resources/blueprints/collections/projects/project.yaml`:
```yaml
title: Project
tabs:
  main:
    display: Main
    sections:
      -
        fields:
          -
            handle: title
            field: { type: text, display: Title, validate: required }
          -
            handle: slug
            field: { type: slug, display: Slug, from: title, validate: required }
          -
            handle: client_name
            field: { type: text, display: 'Client name' }
          -
            handle: year
            field: { type: integer, display: Year }
          -
            handle: tags
            field:
              type: checkboxes
              display: Tags
              options:
                ai: 'AI / Automation'
                wine: 'Wine / Consulting'
                both: 'Both worlds'
          -
            handle: featured
            field: { type: toggle, display: Featured }
          -
            handle: summary
            field: { type: textarea, display: Summary }
          -
            handle: description
            field:
              type: bard
              display: Description
              save_html: true
              buttons: [bold, italic, link, unorderedlist, h2, h3, blockquote]
          -
            handle: cover_image
            field:
              type: assets
              container: assets
              max_files: 1
              display: 'Cover image'
          -
            handle: gallery
            field:
              type: assets
              container: assets
              display: Gallery
          -
            handle: results
            field:
              type: grid
              display: Results
              mode: stacked
              fields:
                -
                  handle: metric
                  field: { type: text, display: Metric, width: 50 }
                -
                  handle: value
                  field: { type: text, display: Value, width: 50 }
          -
            handle: external_link
            field: { type: link, display: 'External link' }
  seo:
    display: SEO
    sections:
      -
        fields:
          - { import: seo }
```

- [ ] **Step 3: Commit**

```bash
git add content/collections/projects.yaml resources/blueprints/collections/projects
git commit -m "feat(cms): add projects collection and blueprint"
```

---

## Task 18: `services` collection and blueprint

**Files:**
- Create: `content/collections/services.yaml`
- Create: `resources/blueprints/collections/services/service.yaml`

- [ ] **Step 1: Create collection config**

`content/collections/services.yaml`:
```yaml
title: Services
route: /services/{slug}
blueprints: [service]
template: services/show
sort_field: order
sort_dir: asc
```

- [ ] **Step 2: Create blueprint**

`resources/blueprints/collections/services/service.yaml`:
```yaml
title: Service
tabs:
  main:
    display: Main
    sections:
      -
        fields:
          -
            handle: title
            field: { type: text, display: Title, validate: required }
          -
            handle: slug
            field: { type: slug, from: title, validate: required }
          -
            handle: category
            field:
              type: select
              display: Category
              options:
                ai: 'AI / Automation'
                wine: 'Wine / Enogastronomy'
              validate: required
          -
            handle: summary
            field: { type: textarea, display: Summary }
          -
            handle: description
            field:
              type: bard
              display: Description
              save_html: true
              buttons: [bold, italic, link, unorderedlist]
          -
            handle: deliverables
            field:
              type: list
              display: Deliverables
          -
            handle: price_from
            field: { type: text, display: 'Price from (display)' }
          -
            handle: cta_label
            field: { type: text, display: 'CTA label', default: 'Parliamone' }
          -
            handle: order
            field: { type: integer, display: Order, default: 100 }
  seo:
    display: SEO
    sections:
      -
        fields:
          - { import: seo }
```

- [ ] **Step 3: Commit**

```bash
git add content/collections/services.yaml resources/blueprints/collections/services
git commit -m "feat(cms): add services collection and blueprint"
```

---

## Task 19: Global — site

**Files:**
- Create: `resources/blueprints/globals/site.yaml`
- Create: `content/globals/site.yaml`

- [ ] **Step 1: Blueprint**

`resources/blueprints/globals/site.yaml`:
```yaml
title: Site
fields:
  -
    handle: brand_name
    field: { type: text, display: 'Brand name', default: 'Valentino Clementi' }
  -
    handle: tagline
    field: { type: text, display: 'Tagline', default: 'AI Engineer & Wine Expert' }
  -
    handle: contact_email
    field: { type: text, display: 'Public contact email' }
  -
    handle: contact_email_internal
    field: { type: text, display: 'Email destinations for form submissions (comma-separated)' }
  -
    handle: linkedin_url
    field: { type: text, display: 'LinkedIn URL' }
  -
    handle: github_url
    field: { type: text, display: 'GitHub URL' }
  -
    handle: blog_url
    field: { type: text, display: 'Blog URL', default: 'https://winot.tech' }
  -
    handle: copyright_suffix
    field: { type: text, display: 'Footer copyright suffix' }
```

- [ ] **Step 2: Global config**

`content/globals/site.yaml`:
```yaml
title: Site
blueprint: site
```

(Values live in `content/globals/site/default.yaml`, auto-created by Statamic when admin first saves. Step 3 below pre-seeds.)

- [ ] **Step 3: Seed default values**

Create `content/globals/site/default.yaml`:
```yaml
brand_name: 'Valentino Clementi'
tagline: 'AI Engineer & Wine Expert'
contact_email: 'hello@valentinoclementi.com'
contact_email_internal: 'hello@valentinoclementi.com'
linkedin_url: 'https://www.linkedin.com/in/valentinoclementi/'
github_url: ''
blog_url: 'https://winot.tech'
copyright_suffix: ''
```

- [ ] **Step 4: Verify in CP**

CP → Globals → Site. All fields visible and populated.

- [ ] **Step 5: Commit**

```bash
git add resources/blueprints/globals/site.yaml content/globals/site.yaml content/globals/site
git commit -m "feat(cms): add site global with default values"
```

---

## Task 20: Global — theme (scaffold)

**Files:**
- Create: `resources/blueprints/globals/theme.yaml`
- Create: `content/globals/theme.yaml`
- Create: `content/globals/theme/default.yaml`

Full theme logic (dynamic CSS var injection, preset switcher, preview) ships in M4. Here we only create the blueprint and seed Dark Editorial defaults so M3 can read the values.

- [ ] **Step 1: Blueprint**

`resources/blueprints/globals/theme.yaml`:
```yaml
title: Theme
fields:
  -
    handle: preset
    field:
      type: select
      display: Preset
      options:
        dark_editorial: 'Dark Editorial'
        custom: 'Custom'
      default: dark_editorial
  -
    handle: palette
    field:
      type: group
      display: Palette
      fields:
        - { handle: bg_base, field: { type: color, display: 'Background base' } }
        - { handle: bg_elevated, field: { type: color, display: 'Background elevated' } }
        - { handle: bg_subtle, field: { type: color, display: 'Background subtle' } }
        - { handle: fg_primary, field: { type: color, display: 'Foreground primary' } }
        - { handle: fg_secondary, field: { type: text, display: 'Foreground secondary (rgba ok)' } }
        - { handle: fg_muted, field: { type: text, display: 'Foreground muted (rgba ok)' } }
        - { handle: accent_primary, field: { type: color, display: 'Accent primary' } }
        - { handle: accent_secondary, field: { type: color, display: 'Accent secondary' } }
        - { handle: border, field: { type: text, display: 'Border color (rgba ok)' } }
        - { handle: danger, field: { type: color, display: Danger } }
  -
    handle: typography
    field:
      type: group
      display: Typography
      fields:
        -
          handle: font_serif
          field:
            type: select
            display: 'Serif font'
            options:
              Fraunces: Fraunces
              'Playfair Display': 'Playfair Display'
              'Cormorant Garamond': 'Cormorant Garamond'
              'EB Garamond': 'EB Garamond'
            default: Fraunces
        -
          handle: font_sans
          field:
            type: select
            display: 'Sans font'
            options:
              Inter: Inter
              Geist: Geist
              Manrope: Manrope
              'Space Grotesk': 'Space Grotesk'
            default: Inter
        -
          handle: scale_ratio
          field: { type: float, display: 'Scale ratio', default: 1.25 }
  -
    handle: radius
    field: { type: integer, display: 'Border radius (px)', default: 0 }
  -
    handle: density
    field:
      type: select
      display: Density
      options:
        compact: Compact
        normal: Normal
        spacious: Spacious
      default: normal
  -
    handle: animation_intensity
    field:
      type: select
      display: 'Animation intensity'
      options:
        off: Off
        subtle: Subtle
        high: High
      default: high
```

- [ ] **Step 2: Global config**

`content/globals/theme.yaml`:
```yaml
title: Theme
blueprint: theme
```

- [ ] **Step 3: Seed defaults**

`content/globals/theme/default.yaml`:
```yaml
preset: dark_editorial
palette:
  bg_base: '#0a0a0a'
  bg_elevated: '#141414'
  bg_subtle: '#1c1c1c'
  fg_primary: '#f5f5f0'
  fg_secondary: 'rgba(245,245,240,0.65)'
  fg_muted: 'rgba(245,245,240,0.40)'
  accent_primary: '#c9a961'
  accent_secondary: '#8a7540'
  border: 'rgba(245,245,240,0.12)'
  danger: '#d4462e'
typography:
  font_serif: Fraunces
  font_sans: Inter
  scale_ratio: 1.25
radius: 0
density: normal
animation_intensity: high
```

- [ ] **Step 4: Commit**

```bash
git add resources/blueprints/globals/theme.yaml content/globals/theme.yaml content/globals/theme
git commit -m "feat(cms): add theme global with dark editorial defaults"
```

---

## Task 21: Global — cookie_banner (copy only)

**Files:**
- Create: `resources/blueprints/globals/cookie_banner.yaml`
- Create: `content/globals/cookie_banner.yaml`
- Create: `content/globals/cookie_banner/default.yaml`

- [ ] **Step 1: Blueprint**

`resources/blueprints/globals/cookie_banner.yaml`:
```yaml
title: 'Cookie banner'
fields:
  -
    handle: enabled
    field: { type: toggle, display: Enabled, default: true }
  -
    handle: title
    field: { type: text, display: Title, default: 'Cookie e privacy' }
  -
    handle: body
    field:
      type: textarea
      display: Body
      default: 'Utilizziamo cookie per migliorare la tua esperienza. Puoi accettare tutti, solo i necessari, o personalizzare.'
  -
    handle: accept_all_label
    field: { type: text, default: 'Accetta tutto' }
  -
    handle: reject_label
    field: { type: text, default: 'Solo necessari' }
  -
    handle: customize_label
    field: { type: text, default: 'Personalizza' }
  -
    handle: save_label
    field: { type: text, default: 'Salva preferenze' }
  -
    handle: category_necessary_label
    field: { type: text, default: 'Necessari' }
  -
    handle: category_necessary_desc
    field: { type: textarea, default: 'Cookie indispensabili al funzionamento del sito.' }
  -
    handle: category_analytics_label
    field: { type: text, default: 'Analytics' }
  -
    handle: category_analytics_desc
    field: { type: textarea, default: 'Misurano in modo anonimo come viene usato il sito.' }
  -
    handle: category_marketing_label
    field: { type: text, default: 'Marketing' }
  -
    handle: category_marketing_desc
    field: { type: textarea, default: 'Non utilizzati in questa versione.' }
```

- [ ] **Step 2: Global config**

`content/globals/cookie_banner.yaml`:
```yaml
title: 'Cookie banner'
blueprint: cookie_banner
```

- [ ] **Step 3: Seed defaults**

`content/globals/cookie_banner/default.yaml`:
```yaml
enabled: true
title: 'Cookie e privacy'
body: 'Utilizziamo cookie per migliorare la tua esperienza. Puoi accettare tutti, solo i necessari, o personalizzare.'
accept_all_label: 'Accetta tutto'
reject_label: 'Solo necessari'
customize_label: 'Personalizza'
save_label: 'Salva preferenze'
category_necessary_label: Necessari
category_necessary_desc: 'Cookie indispensabili al funzionamento del sito.'
category_analytics_label: Analytics
category_analytics_desc: 'Misurano in modo anonimo come viene usato il sito.'
category_marketing_label: Marketing
category_marketing_desc: 'Non utilizzati in questa versione.'
```

- [ ] **Step 4: Commit**

```bash
git add resources/blueprints/globals/cookie_banner.yaml content/globals/cookie_banner.yaml content/globals/cookie_banner
git commit -m "feat(cms): add cookie_banner global with italian copy"
```

---

## Task 22: Navigation trees — primary and footer

**Files:**
- Create: `content/navigation/primary.yaml`
- Create: `content/navigation/footer.yaml`
- Create: `content/trees/navigation/primary.yaml`
- Create: `content/trees/navigation/footer.yaml`

- [ ] **Step 1: Nav definitions**

`content/navigation/primary.yaml`:
```yaml
title: 'Primary navigation'
collections:
  - pages
max_depth: 1
```

`content/navigation/footer.yaml`:
```yaml
title: 'Footer navigation'
collections:
  - pages
max_depth: 1
```

- [ ] **Step 2: Seed trees**

`content/trees/navigation/primary.yaml`:
```yaml
tree:
  -
    entry: home-page
  -
    title: 'AI Engineering'
    url: /ai-engineering
  -
    title: Consulenze
    url: /consulenze
  -
    title: Wlist
    url: /wlist
  -
    title: About
    url: /about
  -
    title: 'Blog ↗'
    url: 'https://winot.tech'
  -
    title: Contatti
    url: /contatti
```

`content/trees/navigation/footer.yaml`:
```yaml
tree:
  -
    title: About
    url: /about
  -
    title: 'AI Engineering'
    url: /ai-engineering
  -
    title: Consulenze
    url: /consulenze
  -
    title: Contatti
    url: /contatti
  -
    title: Blog
    url: 'https://winot.tech'
  -
    title: Privacy
    url: /privacy
  -
    title: Cookie
    url: /cookie-policy
```

- [ ] **Step 3: Commit**

```bash
git add content/navigation content/trees
git commit -m "feat(cms): add primary and footer navigation trees"
```

---

## Task 23: Seed v1 page entries — About, AI Engineering, Consulenze, Wlist, Contatti

**Files:**
- Create: `content/collections/pages/about.md`
- Create: `content/collections/pages/ai-engineering.md`
- Create: `content/collections/pages/consulenze.md`
- Create: `content/collections/pages/wlist.md`
- Create: `content/collections/pages/contatti.md`
- Modify: `content/collections/pages/home.md`

- [ ] **Step 1: Update home entry with hero and blocks**

Replace `content/collections/pages/home.md`:
```markdown
---
id: home-page
title: 'Home'
slug: home
published: true
eyebrow: 'Valentino Clementi · AI Engineer & Wine Expert'
heading: 'Due mondi.'
heading_em: 'Una mente.'
subtitle: 'AI agentica per automatizzare il lavoro. Consulenza enogastronomica per chi fa vino sul serio. Stesso metodo: capire profondamente, costruire su misura.'
cta_label: 'Parliamo del tuo progetto'
cta_link:
  url: /contatti
variant: fullscreen
sections:
  -
    type: two_column_feature
    heading: 'Due mondi, un metodo.'
    columns:
      -
        icon: bot
        title: 'AI Engineering'
        body: 'Agenti AI su misura per automatizzare processi complessi dentro aziende e studi professionali.'
      -
        icon: grape
        title: 'Enogastronomia'
        body: 'Consulenze per cantine, ristoranti e sommelier che vogliono unire tradizione e strumenti digitali.'
  -
    type: projects_grid
    heading: 'Progetti selezionati'
    tag_filter: all
    limit: 6
    featured_only: true
  -
    type: cta_banner
    heading: 'Hai un progetto in mente?'
    subtext: 'Automazione, consulenza enogastronomica, collaborazioni: scrivimi e ne parliamo.'
    cta_label: 'Parliamone'
    cta_link:
      url: /contatti
    bg_style: gold
  -
    type: contact_cta
    heading: 'Dimmi di più con due righe'
    subtext: 'Ti rispondo entro 48 ore.'
    submit_label: 'Scrivimi'
---
```

- [ ] **Step 2: About entry**

`content/collections/pages/about.md`:
```markdown
---
id: about-page
title: 'About'
slug: about
published: true
eyebrow: 'Chi sono'
heading: 'Costruisco ponti'
heading_em: 'tra mondi lontani.'
subtitle: 'Ingegnere del software, sommelier digitale, divulgatore. Dove la tecnologia incontra tradizioni, lì lavoro meglio.'
cta_label: 'Lavoriamo insieme'
cta_link:
  url: /contatti
variant: split
sections:
  -
    type: text_block
    eyebrow: 'Percorso'
    heading: 'Da dove arrivo'
    body: '<p>Placeholder bio — da completare in M6 con testo fornito dall''utente.</p>'
  -
    type: stats_row
    items:
      - { number: '7+', label: 'Anni in tech' }
      - { number: '20+', label: 'Aziende assistite' }
      - { number: '100+', label: 'Carte vini costruite' }
  -
    type: text_image
    heading: 'Un metodo, due applicazioni'
    body: '<p>Ascolto, analisi, prototipo, iterazione. Vale sia per un''automazione AI sia per una carta vini.</p>'
    reverse: false
    image_aspect: '3:4'
  -
    type: cta_banner
    heading: 'Parliamo del tuo progetto'
    cta_label: 'Scrivimi'
    cta_link: { url: /contatti }
    bg_style: dark
---
```

- [ ] **Step 3: AI Engineering entry**

`content/collections/pages/ai-engineering.md`:
```markdown
---
id: ai-engineering-page
title: 'AI Engineering'
slug: ai-engineering
published: true
eyebrow: 'AI Engineering'
heading: 'Agenti AI che pensano'
heading_em: 'come il tuo business.'
subtitle: 'Automazione agentica applicata ai flussi reali di lavoro: nessun hype, solo risultati misurabili.'
cta_label: 'Raccontami il tuo flusso'
cta_link: { url: /contatti }
variant: minimal
sections:
  -
    type: text_block
    heading: 'Cosa faccio, concretamente'
    body: '<p>Progetto agenti conversazionali e workflow automation custom. Partendo dai processi attuali, identifico dove l''AI può togliere attrito senza sostituire persone.</p>'
  -
    type: two_column_feature
    heading: 'Due pilastri'
    columns:
      -
        icon: bot
        title: 'Flow automation'
        body: 'Orchestrazione di agenti che gestiscono pipeline complesse: documenti, email, dati, decisioni.'
      -
        icon: sparkles
        title: 'Assistenti verticali'
        body: 'Agenti addestrati su dominio specifico: tecnico, legale, enogastronomico. Parlano la lingua del settore.'
  -
    type: projects_grid
    heading: 'Casi recenti'
    tag_filter: ai
    limit: 6
  -
    type: services_grid
    heading: 'Servizi'
    subheading: 'Dal primo audit al rollout in produzione.'
    source: auto
    category_filter: ai
  -
    type: faq
    heading: 'Domande frequenti'
    items:
      -
        question: 'Da dove si parte?'
        answer: '<p>Da un audit gratuito del processo: una call da 45 minuti per capire se l''AI ha senso o no.</p>'
      -
        question: 'Quanto dura un progetto?'
        answer: '<p>Il primo prototipo di solito in 3-4 settimane. Rollout completo, 2-4 mesi.</p>'
  -
    type: cta_banner
    heading: 'Pronto a iniziare?'
    cta_label: 'Audit gratuito'
    cta_link: { url: /contatti }
    bg_style: gold
---
```

- [ ] **Step 4: Consulenze entry**

`content/collections/pages/consulenze.md`:
```markdown
---
id: consulenze-page
title: 'Consulenze'
slug: consulenze
published: true
eyebrow: 'Consulenze enogastronomiche'
heading: 'Vino, cibo,'
heading_em: 'visione tecnologica.'
subtitle: 'Per ristoranti, cantine e sommelier che vogliono unire competenza tradizionale e strumenti digitali.'
cta_label: 'Prenota una call'
cta_link: { url: /contatti }
variant: minimal
sections:
  -
    type: text_block
    heading: 'Come lavoro con te'
    body: '<p>Ogni realtà ha una sua carta d''identità enologica. Il mio compito è ascoltarla prima di proporre.</p>'
  -
    type: services_grid
    heading: 'Pacchetti'
    source: auto
    category_filter: wine
  -
    type: text_image
    heading: 'Wlist — lo strumento che uso ogni giorno'
    body: '<p>App di gestione magazzino e carta vini AI-powered che ho progettato. Nasce dal mio lavoro sul campo e torna ad aiutarlo.</p>'
    cta_label: 'Scopri Wlist'
    cta_link: { url: /wlist }
    reverse: true
    image_aspect: '16:9'
  -
    type: testimonial
    quote: 'Placeholder testimonial — da aggiornare in M6 con citazione reale.'
    author_name: 'Cliente'
    author_role: 'Ruolo / Locale'
  -
    type: cta_banner
    heading: 'Pronto a ripensare la tua carta?'
    cta_label: 'Parliamone'
    cta_link: { url: /contatti }
    bg_style: gold
---
```

- [ ] **Step 5: Wlist placeholder entry**

`content/collections/pages/wlist.md`:
```markdown
---
id: wlist-page
title: 'Wlist'
slug: wlist
published: true
eyebrow: 'Wlist'
heading: 'Sta arrivando.'
heading_em: ''
subtitle: 'Gestione magazzino e carta vini, potenziata dall''AI. Lasciami la tua email: ti avviso al lancio.'
cta_label: 'Voglio essere avvisato'
cta_link: { url: '#wlist-interest-form' }
variant: fullscreen
sections:
  -
    type: text_block
    heading: 'Cosa sarà Wlist'
    body: '<p>Uno strumento pratico per chi gestisce vino ogni giorno: inventario in tempo reale, carta vini dinamica, suggerimenti AI per abbinamenti e riordini.</p>'
---
```

- [ ] **Step 6: Contatti entry**

`content/collections/pages/contatti.md`:
```markdown
---
id: contatti-page
title: 'Contatti'
slug: contatti
published: true
eyebrow: 'Contatti'
heading: 'Dimmi cosa ti serve.'
heading_em: ''
subtitle: 'Rispondo entro 48 ore. Nessun bot, nessuna agenzia.'
cta_label: ''
cta_link: null
variant: minimal
sections:
  -
    type: text_block
    heading: 'Come preferisci'
    body: '<p>Email, LinkedIn o il form qui sotto. Usa l''oggetto che descrive meglio — AI, vino, collaborazione, altro.</p>'
---
```

- [ ] **Step 7: Update primary nav tree to reference entries by slug**

The seed tree in Task 22 uses `entry: home-page` and URL-based items. URL items remain stable even without entries. Verify at CP → Navigation → Primary that the tree renders correctly.

- [ ] **Step 8: Warm stache**

Run:
```bash
php artisan statamic:stache:warm
```

- [ ] **Step 9: Verify all pages route**

Open each URL in browser (will render through `default.antlers.html` placeholder until M3 adds real templates):
- http://valentinoclementi.test/about
- http://valentinoclementi.test/ai-engineering
- http://valentinoclementi.test/consulenze
- http://valentinoclementi.test/wlist
- http://valentinoclementi.test/contatti

Each should return 200 with the page title.

- [ ] **Step 10: Commit**

```bash
git add content/collections/pages
git commit -m "feat(content): seed v1 pages with hero + sections"
```

---

## Task 24: Create content/assets container and uploads dir

**Files:**
- Create: `content/assets/assets.yaml`
- Create: `public/assets/uploads/.gitkeep`

- [ ] **Step 1: Asset container config**

`content/assets/assets.yaml`:
```yaml
title: Assets
disk: assets
```

- [ ] **Step 2: Configure disk**

Edit `config/filesystems.php`. Inside `disks` array, add:
```php
'assets' => [
    'driver' => 'local',
    'root' => public_path('assets/uploads'),
    'url' => env('APP_URL').'/assets/uploads',
    'visibility' => 'public',
    'throw' => false,
],
```

- [ ] **Step 3: Create directory**

Run:
```bash
mkdir -p public/assets/uploads
touch public/assets/uploads/.gitkeep
```

- [ ] **Step 4: Verify in CP**

CP → Assets → `Assets`. Upload any test image to confirm.

- [ ] **Step 5: Commit**

```bash
git add content/assets config/filesystems.php public/assets
git commit -m "feat(cms): configure assets container with local disk"
```

---

## Acceptance criteria

- [ ] All 12 block fieldsets exist and load in the `pages` blueprint replicator with no YAML errors.
- [ ] `pages`, `projects`, `services` collections are visible in CP.
- [ ] `site`, `theme`, `cookie_banner` globals editable in CP with seeded default values.
- [ ] Primary + footer navigation trees visible in CP Navigation.
- [ ] All six v1 pages (home, about, ai-engineering, consulenze, wlist, contatti) routed and render 200.
- [ ] Admin can create a new blank page from CP, save, publish, and reach it at `/<slug>`.
- [ ] `php artisan statamic:stache:warm` completes without error.

---

## Risks and mitigations

- **Blueprint YAML syntax errors** surface only when a CP page loads: add entries incrementally and reload CP after each commit rather than batching.
- **Slug routing collisions**: `wlist` page exists and is a menu item; ensure no future collection uses slug `wlist`.
- **Replicator imports**: if `import: 'blocks/text_block'` errors, confirm the fieldset file path is exactly `resources/fieldsets/blocks/text_block.yaml`.
- **`type: color` field** is a Statamic add-on in some versions; if CP errors, fall back to `type: text` and document the expected hex format in field instructions.
