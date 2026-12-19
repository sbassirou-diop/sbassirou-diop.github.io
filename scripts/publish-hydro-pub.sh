#!/usr/bin/env bash
# Build the hydro-climatic modelling course as a stand-alone Quarto project and publish it on Quarto Pub.
# Source of truth stays courses/hydro-modelling/ (same files as the main site). Re-run after each update.
# Usage: scripts/publish-hydro-pub.sh [--no-publish]
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BUILD="${HYDRO_BUILD_DIR:-$ROOT/_hydro-pub}"
export QUARTO_PYTHON="${QUARTO_PYTHON:-/home/bachir/anaconda3/envs/td_l3_geo/bin/python}"

(cd "$ROOT/courses/hydro-modelling" && rm -f hydro-course-data.zip && zip -qrX hydro-course-data.zip data helper_functions)
rm -rf "$BUILD"; mkdir -p "$BUILD/assets"
cp -r "$ROOT"/courses/hydro-modelling/. "$BUILD"/
cp "$ROOT"/theme.scss "$ROOT"/theme-dark.scss "$ROOT"/_site-rules.scss "$ROOT"/_modern.scss "$BUILD"/
cp -r "$ROOT"/assets/fonts "$ROOT"/assets/side-nav.html "$BUILD"/assets/
# the frozen R outputs of the main site are reused, keyed by the new document paths
mkdir -p "$BUILD/_freeze"
for d in "$ROOT"/_freeze/courses/hydro-modelling/*/; do cp -r "$d" "$BUILD/_freeze/$(basename "$d")"; done
cp -r "$ROOT"/_freeze/courses/hydro-modelling/../../site_libs "$BUILD/_freeze/" 2>/dev/null || true

# stand-alone site: no link back to the main site (drop the "Next: Courses & Guides" card of the last chapter)
sed -i '/\.\.\/\.\.\/\(fr\/\)\?courses\.qmd/d' "$BUILD"/0*.qmd "$BUILD"/index.qmd "$BUILD"/index.fr.qmd
# Quarto Pub rejects the data zip (413 Payload Too Large): the download buttons point to the copy pushed on GitHub
ZIP_URL="https://raw.githubusercontent.com/sbassirou-diop/sbassirou-diop.github.io/main/courses/hydro-modelling/hydro-course-data.zip"
sed -i "s#(hydro-course-data.zip)#($ZIP_URL)#g" "$BUILD"/0*.qmd "$BUILD"/index.qmd "$BUILD"/index.fr.qmd
rm "$BUILD"/hydro-course-data.zip

cat > "$BUILD/_quarto.yml" <<'YML'
project:
  type: website
  output-dir: _site
  render:
    - "*.qmd"
  resources:
    - assets/fonts/*.woff2
website:
  title: "Hydro-climatic modelling workflow: a practical guide"
  page-footer:
    left: "© 2026 S. Bassirou Diop and Y. Tramblay"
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
[ -f "$ROOT/scripts/hydro-pub.yml" ] && cp "$ROOT/scripts/hydro-pub.yml" "$BUILD/_publish.yml"
cd "$BUILD" && quarto render
# fonts served from the site folder, not from the domain root
sed -i 's#url("/assets/fonts/#url("../../assets/fonts/#g' _site/site_libs/bootstrap/bootstrap*.min.css
[ "${1:-}" = "--no-publish" ] && exit 0
if [ -f _publish.yml ]; then
  # quarto can exit with 0 after a failed upload, so check its output
  out="$(quarto publish quarto-pub --no-prompt --no-browser 2>&1)" || { echo "$out"; exit 1; }
  echo "$out"
  grep -q "Published site" <<<"$out" || { echo "Publishing failed, see the message above." >&2; exit 1; }
else
  # first time only: interactive, asks for the account and the address (slug) of the new site
  quarto publish quarto-pub
fi
[ -f _publish.yml ] && cp _publish.yml "$ROOT/scripts/hydro-pub.yml"
