#!/usr/bin/env bash
# Build the extreme value course as a stand-alone Quarto project and publish it on Quarto Pub.
# Source of truth stays courses/extreme-value/ (same files as the main site). Re-run after each update.
# Usage: scripts/publish-eva-pub.sh [--no-publish]
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BUILD="${EVA_BUILD_DIR:-$ROOT/_eva-pub}"
export QUARTO_PYTHON="${QUARTO_PYTHON:-/home/bachir/anaconda3/envs/td_l3_geo/bin/python}"

rm -rf "$BUILD"; mkdir -p "$BUILD/assets"
cp -r "$ROOT"/courses/extreme-value/. "$BUILD"/
cp "$ROOT"/theme.scss "$ROOT"/theme-dark.scss "$ROOT"/_site-rules.scss "$BUILD"/
cp -r "$ROOT"/assets/fonts "$ROOT"/assets/side-nav.html "$BUILD"/assets/
# the frozen R outputs of the main site are reused, keyed by the new document paths
mkdir -p "$BUILD/_freeze"
for d in "$ROOT"/_freeze/courses/extreme-value/*/; do cp -r "$d" "$BUILD/_freeze/$(basename "$d")"; done
cp -r "$ROOT"/_freeze/courses/extreme-value/../../site_libs "$BUILD/_freeze/" 2>/dev/null || true

# links that leave the course go back to the main site
sed -i 's#\.\./\.\./courses\.qmd#https://sbassirou-diop.github.io/courses.html#g' "$BUILD"/0*.qmd "$BUILD"/index.qmd

cat > "$BUILD/_quarto.yml" <<'YML'
project:
  type: website
  output-dir: _site
  render:
    - "*.qmd"
  resources:
    - assets/fonts/*.woff2
website:
  title: "Extreme value analysis: a practical tutorial"
  page-footer:
    left: "© 2026 S. Bassirou Diop and Y. Tramblay"
    right: "[Main site](https://sbassirou-diop.github.io/courses.html)"
lang: en
format:
  html:
    theme:
      light: [default, theme.scss]
      dark: [default, theme-dark.scss]
    toc: false
    respect-user-color-scheme: true
    anchor-sections: false
    link-external-newwindow: true
    include-after-body:
      - assets/side-nav.html
YML
[ -f "$ROOT/scripts/eva-pub.yml" ] && cp "$ROOT/scripts/eva-pub.yml" "$BUILD/_publish.yml"
cd "$BUILD" && quarto render
# fonts served from the site folder, not from the domain root
sed -i 's#url("/assets/fonts/#url("../../assets/fonts/#g' _site/site_libs/bootstrap/bootstrap*.min.css
[ "${1:-}" = "--no-publish" ] && exit 0
if [ -f _publish.yml ]; then
  quarto publish quarto-pub --no-prompt --no-browser
else
  # first time only: interactive, asks for the account and the address (slug) of the new site
  quarto publish quarto-pub
fi
[ -f _publish.yml ] && cp _publish.yml "$ROOT/scripts/eva-pub.yml"
