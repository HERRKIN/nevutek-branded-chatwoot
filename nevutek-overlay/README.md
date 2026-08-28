# NevuTek — branded Chatwoot (additive overlay)

Whitelabels Chatwoot as **NevuTek** — name, logo, favicon, texts, and a
Starlink-inspired black theme.

## Design principle: additive, never edited

The Chatwoot source tree is **never modified**. Everything NevuTek lives in this
`nevutek-overlay/` folder and is layered on top of the official Chatwoot image at
Docker build time. `git status` on the Chatwoot tree stays clean.

**Why:** editing Chatwoot's own files means resolving merge conflicts on every
upgrade. With an overlay, upgrading is just bumping one version number.

## What each piece does

| File | Purpose |
|------|---------|
| `public/brand-assets/logo*.png` | Dashboard / login logos (main app, config-driven) |
| `public/brand-assets/logo*.svg` | Logos for pages that hardcode `.svg` paths (install onboarding, super-admin) |
| `public/favicon-*`, `apple-*`, `android-*`, `ms-*` | Favicons & app icons |
| `public/manifest.json` | PWA name → NevuTek |
| `public/nevutek-theme.css` | Theme — LIGHT (`:root`, kept light + mono accent) and DARK (`.dark`, NevuTek black) modes, plus the scoped super-admin console restyle (`.nevutek-admin`) |
| `app/views/layouts/super_admin/application.html.erb` | Console layout overlay: title "- Nevutek" + `nevutek-admin` body class |
| `app/views/super_admin/application/_navigation.html.erb` | Console nav overlay: header "NevuTek `<version>`" + logo alt |
| `config/initializers/nevutek_branding.rb` | Enforces name/logo/URL branding in the DB on boot |
| `config/initializers/nevutek_theme.rb` | Rack middleware: injects the theme `<link>` (cache-busted by file mtime) + a few safe literal brand-text replacements for super-admin/onboarding |
| `Dockerfile` | Rides `chatwoot/chatwoot:<tag>` and copies this overlay on top |
| `docker-compose.local.yml` | Local production-style stack (postgres + redis + rails + sidekiq) to preview the image |

### How the theme works without recompiling

Chatwoot v4's colors are CSS custom properties (`--slate-*`, `--background-color`,
`--blue-11`, …). `nevutek-theme.css` is loaded **after** the compiled app CSS as an
unlayered stylesheet, so its `:root`/`.dark` redefinitions win the cascade over
Chatwoot's `@layer base` values. The primary button (`n-brand`, the one hardcoded
hex) is overridden at the utility-class level. No SCSS/Vite rebuild needed.

## Build

From the repo root (build context must be the repo root):

```bash
docker build -f nevutek-overlay/Dockerfile -t nevutek-chatwoot:v4.11.2 .
```

Then point your `docker-compose.yml` `image:` (for both `rails` and `sidekiq`
services) at `nevutek-chatwoot:v4.11.2`.

Requires `RAILS_SERVE_STATIC_FILES=true` (or an nginx serving `/app/public`) so
`/nevutek-theme.css` and the brand assets are reachable.

## Upgrade Chatwoot

1. Change the tag on the `FROM` line in `Dockerfile` (e.g. `v4.12.0`).
2. Rebuild. That's it — no conflicts to resolve.
3. If a new version changes the design-token names, re-check `nevutek-theme.css`.

## Light + dark

Both modes work and are branded. Light mode keeps Chatwoot's light surfaces and
only rebrands the blue accent to NevuTek black; dark mode is the full NevuTek
black "Starlink" canvas with a silver accent. The user's appearance toggle
(light / dark / system) works normally.

## Additive vs. file-overlay

Config, assets, theme CSS and the middleware are purely additive (new files).
The two `app/views/super_admin/*.erb` files are full-file overlays copied over
Chatwoot's originals at build time — the only way to change hardcoded ERB text.
The git tree still stays clean, but re-sync these two files if Chatwoot changes
its super-admin layout/navigation upstream (rare).

## Notes / follow-ups

- The install-onboarding and super-admin sign-in pages render on a light
  background (one-time / operator pages). Logo and text are NevuTek. Full dark
  theming of those two pages is deferred (low priority).
- `DISPLAY_MANIFEST=false` hides Chatwoot's "new version available" banner and
  default metadata; the favicon still loads via `LOGO_THUMBNAIL`. Apple-touch /
  PWA icon `<link>`s are not emitted in this mode — overlay the layout if the
  client needs full PWA install icons.
- Brand URLs (`BRAND_URL`, `TERMS_URL`, `PRIVACY_URL`) currently point to
  `https://nevutek.com` — adjust in `nevutek_branding.rb` if the client has
  dedicated terms/privacy pages.
- The logo is the silver-on-black circular wordmark. At 16px favicon sizes the
  text is not legible (renders as a dark disc). Add a dedicated "N" icon mark for
  small sizes if desired.
