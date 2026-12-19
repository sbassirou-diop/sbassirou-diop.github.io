#!/usr/bin/env bash
# _publications-fr.md = _publications.md with translated section headings (the references themselves are not translated).
# Re-run after editing _publications.md.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
sed -e 's/^## Journal articles and preprints$/## Articles de revues et prépublications/' \
    -e 's/^## Conference proceedings and abstracts$/## Actes et résumés de conférences/' \
    -e 's/^## Supplementary material$/## Matériel supplémentaire/' \
    -e 's/^## Submitted manuscripts$/## Manuscrits soumis/' \
    "$ROOT/_publications.md" > "$ROOT/_publications-fr.md"
