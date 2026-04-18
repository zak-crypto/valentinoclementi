# M4 — Admin Theme UI Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Wire the `theme` global so editing palette, typography, radius, density, and animation intensity in the CP updates the public site immediately — no rebuild. Add preset switcher + simple live-preview.

**Architecture:** Layout reads `globals:theme:*` and emits a `<style id="theme-vars">` block with CSS custom properties and a dynamic Google Fonts `<link>`. A Statamic "Action" registered on the Theme global adds "Apply Dark Editorial preset" that fills fields from a YAML preset file. Live preview uses a query-string flag that loads draft values from a temporary preview file.

**Tech Stack:** Statamic 5 Actions, Antlers, small Laravel service class.

**Spec reference:** [specs §8](../specs/2026-04-18-valentinoclementi-website-design.md).
**Depends on:** M1, M2, M3 complete.

---

## Task 1: Inject theme CSS variables into `<head>`

**Files:**
- Create: `resources/views/partials/theme-vars.antlers.html`
- Modify: `resources/views/layout.antlers.html`

- [ ] **Step 1: Create partial**

`resources/views/partials/theme-vars.antlers.html`:
```html
<style id="theme-vars">
    :root {
        --bg-base: {{ globals:theme:palette:bg_base ?? '#0a0a0a' }};
        --bg-elevated: {{ globals:theme:palette:bg_elevated ?? '#141414' }};
        --bg-subtle: {{ globals:theme:palette:bg_subtle ?? '#1c1c1c' }};
        --fg-primary: {{ globals:theme:palette:fg_primary ?? '#f5f5f0' }};
        --fg-secondary: {{ globals:theme:palette:fg_secondary ?? 'rgba(245,245,240,0.65)' }};
        --fg-muted: {{ globals:theme:palette:fg_muted ?? 'rgba(245,245,240,0.40)' }};
        --accent-primary: {{ globals:theme:palette:accent_primary ?? '#c9a961' }};
        --accent-secondary: {{ globals:theme:palette:accent_secondary ?? '#8a7540' }};
        --border: {{ globals:theme:palette:border ?? 'rgba(245,245,240,0.12)' }};
        --danger: {{ globals:theme:palette:danger ?? '#d4462e' }};
        --font-serif: '{{ globals:theme:typography:font_serif ?? 'Fraunces' }}', Georgia, serif;
        --font-sans: '{{ globals:theme:typography:font_sans ?? 'Inter' }}', system-ui, sans-serif;
        --radius: {{ globals:theme:radius ?? 0 }}px;
    }
</style>
```

- [ ] **Step 2: Reference partial from layout head**

Edit `resources/views/layout.antlers.html`. Inside `<head>`, after `{{ partial:head }}` and before the Vite directive, insert:
```html
{{ partial:theme-vars }}
```

- [ ] **Step 3: Verify**

Open homepage, inspect `<head>` → `<style id="theme-vars">` present with expected values. Change a value in CP → Globals → Theme → save → reload. Value updates without rebuild.

- [ ] **Step 4: Commit**

```bash
git add resources/views/partials/theme-vars.antlers.html resources/views/layout.antlers.html
git commit -m "feat(theme): inject css vars from theme global"
```

---

## Task 2: Dynamic Google Fonts loader

**Files:**
- Create: `resources/views/partials/theme-fonts.antlers.html`
- Modify: `resources/views/partials/head.antlers.html`

- [ ] **Step 1: Create partial**

`resources/views/partials/theme-fonts.antlers.html`:
```html
{{-
    Build Google Fonts URL from theme selections.
    Inter and Geist are available on Google Fonts as variable; Manrope, Space Grotesk variable too.
-}}
{{ serif = globals:theme:typography:font_serif | url_encode }}
{{ sans = globals:theme:typography:font_sans | url_encode }}
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link rel="preload" as="style" href="https://fonts.googleapis.com/css2?family={{ serif }}:ital,wght@0,300..700;1,300..700&family={{ sans }}:wght@300..700&display=swap">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family={{ serif }}:ital,wght@0,300..700;1,300..700&family={{ sans }}:wght@300..700&display=swap">
```

- [ ] **Step 2: Remove hardcoded fonts from `head.antlers.html`**

Edit `resources/views/partials/head.antlers.html`. Remove the hardcoded Google Fonts `<link rel="preconnect">`, `<link rel="preload" as="style" ...>`, and `<link rel="stylesheet" href="https://fonts.googleapis.com/...">` lines.

Then add after the favicon lines:
```html
{{ partial:theme-fonts }}
```

- [ ] **Step 3: Verify**

Change `font_serif` to `Playfair Display` in CP, save, reload page. Inspect: font loaded is Playfair Display; typography updates.

- [ ] **Step 4: Commit**

```bash
git add resources/views/partials
git commit -m "feat(theme): dynamic google fonts from theme global"
```

---

## Task 3: Density and animation intensity propagation

**Files:**
- Modify: `resources/views/layout.antlers.html` (verify M3 attributes still set)
- No other new files — M3 already read `globals:theme:animation_intensity` and `density`.

- [ ] **Step 1: Verify `html` and `body` attributes**

Open browser DevTools → Inspect `<html>` and `<body>`:
- `<html data-motion="high">` (or current value).
- `<body data-density="normal">`.

- [ ] **Step 2: Change in CP, re-verify**

CP → Globals → Theme → set `animation_intensity` to `subtle` → save. Reload. `<html data-motion="subtle">`.

Result in JS: `resources/js/modules/smooth-scroll.js` returns null on `off`; `hero-canvas.js` skips on non-high. `subtle` still runs Lenis and GSAP reveals but skips canvas. This matches the intent documented in spec §8.

- [ ] **Step 3: Commit (if any tweaks needed)**

If no edits required, skip. Otherwise commit with message `chore(theme): verify motion/density propagation`.

---

## Task 4: Preset switcher — "Apply Dark Editorial preset" action

**Files:**
- Create: `app/Actions/ApplyDarkEditorialPreset.php`
- Create: `app/Providers/StatamicActionProvider.php`
- Modify: `config/app.php` (register provider)

- [ ] **Step 1: Preset values in YAML**

Create `resources/presets/theme/dark_editorial.yaml`:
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

- [ ] **Step 2: Action class**

Create `app/Actions/ApplyDarkEditorialPreset.php`:
```php
<?php

namespace App\Actions;

use Statamic\Actions\Action;
use Statamic\Facades\GlobalSet;
use Symfony\Component\Yaml\Yaml;

class ApplyDarkEditorialPreset extends Action
{
    public static $title = 'Apply Dark Editorial preset';

    public function visibleTo($item): bool
    {
        return $item instanceof \Statamic\Globals\Variables
            && $item->globalSet()->handle() === 'theme';
    }

    public function visibleToBulk($items): bool
    {
        return false;
    }

    public function run($items, $values)
    {
        $preset = Yaml::parseFile(resource_path('presets/theme/dark_editorial.yaml'));

        foreach ($items as $variables) {
            $variables->data(array_merge($variables->data()->all(), $preset));
            $variables->save();
        }
    }
}
```

- [ ] **Step 3: Register action via service provider**

Create `app/Providers/StatamicActionProvider.php`:
```php
<?php

namespace App\Providers;

use Illuminate\Support\ServiceProvider;
use Statamic\Facades\CP\ActionResolver;
use Statamic\Statamic;
use App\Actions\ApplyDarkEditorialPreset;

class StatamicActionProvider extends ServiceProvider
{
    public function boot(): void
    {
        Statamic::booted(function () {
            ActionResolver::register(ApplyDarkEditorialPreset::class);
        });
    }
}
```

- [ ] **Step 4: Register provider**

Edit `bootstrap/providers.php` (Laravel 11 uses this file, not `config/app.php`):
```php
return [
    App\Providers\AppServiceProvider::class,
    App\Providers\StatamicActionProvider::class,
];
```

- [ ] **Step 5: Verify CP**

CP → Globals → Theme → top-right "..." or Actions dropdown should show "Apply Dark Editorial preset". Run it. Confirm fields reset to preset values.

If action API changed between Statamic versions and the button does not appear, fall back: add a button in the blueprint using the `html` field type that calls a small Laravel route (see appendix).

- [ ] **Step 6: Commit**

```bash
git add app/Actions app/Providers bootstrap/providers.php resources/presets
git commit -m "feat(theme): apply dark editorial preset action"
```

---

## Task 5: "Save current as preset" mechanism

**Files:**
- Create: `app/Actions/SaveCurrentThemeAsPreset.php`
- Modify: `app/Providers/StatamicActionProvider.php`
- Create: `content/globals/theme-presets.yaml` (seed empty)

- [ ] **Step 1: Create preset storage file**

`content/globals/theme-presets.yaml`:
```yaml
presets: []
```

- [ ] **Step 2: Action class**

`app/Actions/SaveCurrentThemeAsPreset.php`:
```php
<?php

namespace App\Actions;

use Statamic\Actions\Action;
use Symfony\Component\Yaml\Yaml;
use Illuminate\Support\Str;

class SaveCurrentThemeAsPreset extends Action
{
    public static $title = 'Save current as preset';

    public function visibleTo($item): bool
    {
        return $item instanceof \Statamic\Globals\Variables
            && $item->globalSet()->handle() === 'theme';
    }

    public function visibleToBulk($items): bool
    {
        return false;
    }

    public function fields(): array
    {
        return [
            'name' => [
                'type' => 'text',
                'display' => 'Preset name',
                'validate' => 'required|string|max:80',
            ],
        ];
    }

    public function run($items, $values)
    {
        $path = base_path('content/globals/theme-presets.yaml');
        $store = Yaml::parseFile($path) ?? ['presets' => []];

        foreach ($items as $variables) {
            $store['presets'][] = [
                'id' => Str::slug($values['name']).'-'.Str::random(4),
                'name' => $values['name'],
                'data' => $variables->data()->all(),
            ];
        }

        file_put_contents($path, Yaml::dump($store, 6, 2));
    }
}
```

- [ ] **Step 3: Register in provider**

Edit `app/Providers/StatamicActionProvider.php`, add import and registration:
```php
use App\Actions\SaveCurrentThemeAsPreset;
// ...
ActionResolver::register(SaveCurrentThemeAsPreset::class);
```

- [ ] **Step 4: Test**

CP → Globals → Theme → Actions → "Save current as preset" → enter "My variant" → run. Confirm `content/globals/theme-presets.yaml` now lists the preset.

- [ ] **Step 5: Commit**

```bash
git add app content
git commit -m "feat(theme): save current theme as preset action"
```

---

## Task 6: "Apply saved preset" action with dynamic field

**Files:**
- Create: `app/Actions/ApplySavedPreset.php`
- Modify: `app/Providers/StatamicActionProvider.php`

- [ ] **Step 1: Action class**

`app/Actions/ApplySavedPreset.php`:
```php
<?php

namespace App\Actions;

use Statamic\Actions\Action;
use Symfony\Component\Yaml\Yaml;

class ApplySavedPreset extends Action
{
    public static $title = 'Apply saved preset';

    public function visibleTo($item): bool
    {
        return $item instanceof \Statamic\Globals\Variables
            && $item->globalSet()->handle() === 'theme';
    }

    public function visibleToBulk($items): bool
    {
        return false;
    }

    public function fields(): array
    {
        $store = Yaml::parseFile(base_path('content/globals/theme-presets.yaml')) ?? ['presets' => []];
        $options = collect($store['presets'])->mapWithKeys(fn ($p) => [$p['id'] => $p['name']])->all();

        return [
            'preset_id' => [
                'type' => 'select',
                'display' => 'Preset',
                'options' => $options,
                'validate' => 'required',
            ],
        ];
    }

    public function run($items, $values)
    {
        $store = Yaml::parseFile(base_path('content/globals/theme-presets.yaml')) ?? ['presets' => []];
        $preset = collect($store['presets'])->firstWhere('id', $values['preset_id']);
        if (!$preset) return;

        foreach ($items as $variables) {
            $variables->data(array_merge($variables->data()->all(), $preset['data']));
            $variables->save();
        }
    }
}
```

- [ ] **Step 2: Register**

In `StatamicActionProvider.php`, import and `ActionResolver::register(ApplySavedPreset::class);`.

- [ ] **Step 3: Test end-to-end**

1. CP → Theme → change some colors → save.
2. Action → "Save current as preset" → name "Cream test".
3. Action → "Apply Dark Editorial preset" → theme resets.
4. Action → "Apply saved preset" → choose "Cream test" → back to your custom palette.

- [ ] **Step 4: Commit**

```bash
git add app
git commit -m "feat(theme): apply saved preset action"
```

---

## Task 7: Draft/preview flow — draft theme file

**Files:**
- Create: `app/Http/Middleware/ThemePreview.php`
- Modify: `app/Http/Kernel.php` (or `bootstrap/app.php` in Laravel 11)
- Modify: `resources/views/partials/theme-vars.antlers.html`
- Create: `app/Actions/SaveThemeDraft.php`
- Modify: `app/Providers/StatamicActionProvider.php`

Goal: admin can save a "draft" of current theme form values, then open the site with `?preview_theme=draft` to see them applied without affecting the live theme.

- [ ] **Step 1: Draft storage**

Draft lives at `content/globals/theme-draft.yaml`. We do not commit it by default — add to `.gitignore`:
```
/content/globals/theme-draft.yaml
```

- [ ] **Step 2: Action — save draft**

`app/Actions/SaveThemeDraft.php`:
```php
<?php

namespace App\Actions;

use Statamic\Actions\Action;
use Symfony\Component\Yaml\Yaml;

class SaveThemeDraft extends Action
{
    public static $title = 'Save current as draft preview';

    public function visibleTo($item): bool
    {
        return $item instanceof \Statamic\Globals\Variables
            && $item->globalSet()->handle() === 'theme';
    }

    public function visibleToBulk($items): bool
    {
        return false;
    }

    public function run($items, $values)
    {
        foreach ($items as $variables) {
            file_put_contents(
                base_path('content/globals/theme-draft.yaml'),
                Yaml::dump($variables->data()->all(), 6, 2)
            );
        }
    }
}
```

Register via provider as before.

- [ ] **Step 3: Middleware**

`app/Http/Middleware/ThemePreview.php`:
```php
<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\Yaml\Yaml;
use Statamic\Facades\GlobalSet;

class ThemePreview
{
    public function handle(Request $request, Closure $next)
    {
        if ($request->query('preview_theme') === 'draft' && auth()->check()) {
            $path = base_path('content/globals/theme-draft.yaml');
            if (is_file($path)) {
                $draft = Yaml::parseFile($path);
                $global = GlobalSet::findByHandle('theme')?->in('default');
                if ($global) {
                    $global->data(array_merge($global->data()->all(), $draft));
                    // In-memory only — do not save.
                }
            }
        }

        return $next($request);
    }
}
```

- [ ] **Step 4: Register middleware globally**

Edit `bootstrap/app.php` (Laravel 11). Inside `->withMiddleware(function (Middleware $middleware) { ... })` block, add:
```php
$middleware->web(append: [
    \App\Http\Middleware\ThemePreview::class,
]);
```

- [ ] **Step 5: Document the flow**

Append to `README.md` under a new "Theme preview" section:
```markdown
## Theme preview

1. Edit Theme global in the CP.
2. Run action "Save current as draft preview".
3. Visit any page with `?preview_theme=draft` appended (while logged in) — fields show live.
4. If happy, click Save on the global to promote draft to production.
```

- [ ] **Step 6: Verify**

Logged in as admin, change a palette value, save draft, open `/?preview_theme=draft` → see preview. Open `/` (no query) → original theme.

- [ ] **Step 7: Commit**

```bash
git add app bootstrap/app.php .gitignore README.md
git commit -m "feat(theme): draft preview flow with query-string flag"
```

---

## Task 8: Acceptance test script

**Files:**
- Create: `docs/superpowers/plans/m4-qa.md`

- [ ] **Step 1: Write QA checklist**

Content:
```markdown
# M4 QA

Date: <YYYY-MM-DD>
Tester: <name>

## Theme edits reflect on reload
- [ ] Change accent_primary → save → reload home → accent color updates.
- [ ] Change font_serif to Playfair Display → headings render in Playfair.
- [ ] Change density to compact → spacing tightens (visible margin reduction on sections).
- [ ] Set animation_intensity to off → hero canvas absent, reveals instant.

## Presets
- [ ] "Apply Dark Editorial preset" resets fields.
- [ ] "Save current as preset" writes to `content/globals/theme-presets.yaml`.
- [ ] "Apply saved preset" restores a previously saved preset.

## Draft preview
- [ ] "Save current as draft preview" writes `content/globals/theme-draft.yaml`.
- [ ] `/?preview_theme=draft` (logged in) shows draft values.
- [ ] `/?preview_theme=draft` (logged out) does NOT show draft values.
- [ ] `/` without query param always shows production values.

Notes:
- <observations>
```

- [ ] **Step 2: Run and record**

Go through checklist. Fix any failures inline before moving on.

- [ ] **Step 3: Commit filled QA doc**

```bash
git add docs/superpowers/plans/m4-qa.md
git commit -m "docs: m4 qa checklist results"
```

---

## Task 9: Deploy M4

**Files:** none.

- [ ] **Step 1: Push**

```bash
git push origin main
```

- [ ] **Step 2: Deploy**

SSH Hostinger → `./deploy/deploy.sh`.

- [ ] **Step 3: Smoke test on prod**

Visit https://valentinoclementi.com/cp → Globals → Theme. Run all three actions once as non-destructive smoke test (apply preset, save preset with dummy name, apply saved preset, apply dark editorial preset again).

---

## Acceptance criteria

- [ ] Theme global edits in CP change the live site appearance on reload without rebuild.
- [ ] Dark Editorial preset action restores documented defaults.
- [ ] Admin can save a current theme state as a named preset and reapply it later.
- [ ] Draft preview works for logged-in admin via `?preview_theme=draft`.
- [ ] Logged-out visitors cannot see draft values.
- [ ] `animation_intensity` and `density` changes propagate to DOM data attributes and affect visuals.

---

## Risks and mitigations

- **Statamic Action API differences across minor versions**: appendix below documents a fallback via direct Laravel route if the registration pattern changes.
- **Google Fonts URL construction**: if a selected font name contains spaces, `| url_encode` handles it. If a font is added that isn't on Google Fonts, page will degrade to system stack — acceptable within curated list.
- **Theme file race conditions on save**: admin saves are serial, no concurrent-write risk.

## Appendix — Action registration fallback

If `ActionResolver::register` stops working in a future Statamic release, replace with:
```php
\Statamic\Statamic::booted(function () {
    \Statamic\Facades\Action::register(ApplyDarkEditorialPreset::class);
});
```
or expose via a small Laravel route protected by `auth:cp` middleware calling the action code directly.
