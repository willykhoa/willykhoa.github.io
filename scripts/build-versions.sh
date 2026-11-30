#!/bin/sh
# Builds every design version in _design-versions/<name>/ into _preview/<name>/, for comparing
# side by side. Each version folder holds theme.scss and (optionally) index.qmd; everything else
# comes from the main project. The published site (root theme-editorial.scss + index.qmd) is
# not touched. Usage:  sh scripts/build-versions.sh [version-name ...]
set -e
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
export QUARTO_DART_SASS="$HOME/.local/share/dart-sass-1.97.3/dart-sass/sass"
WORK="${TMPDIR:-/tmp}/portfolio-versions-build"
mkdir -p "$ROOT/_preview"

if [ $# -gt 0 ]; then VERSIONS="$*"; else VERSIONS=$(ls "$ROOT/_design-versions"); fi

for v in $VERSIONS; do
  SRC="$ROOT/_design-versions/$v"
  [ -f "$SRC/theme.scss" ] || { echo "skip $v (no theme.scss)"; continue; }
  rm -rf "$WORK" && mkdir -p "$WORK"
  rsync -a --exclude _site --exclude _preview --exclude _design-versions --exclude .git \
        --exclude .quarto --exclude .claude "$ROOT/" "$WORK/"
  cp "$SRC/theme.scss" "$WORK/theme-editorial.scss"
  [ -f "$SRC/index.qmd" ] && cp "$SRC/index.qmd" "$WORK/index.qmd"
  (cd "$WORK" && quarto render --quiet >/dev/null 2>&1) || { echo "FAILED: $v"; continue; }
  rm -rf "$ROOT/_preview/$v" && mv "$WORK/_site" "$ROOT/_preview/$v"
  # Put the version name in the browser tab title so the tabs can be told apart
  find "$ROOT/_preview/$v" -name '*.html' -exec perl -pi -e "s|<title>|<title>[$v] |" {} +
  echo "built $v"
done
rm -rf "$WORK"
