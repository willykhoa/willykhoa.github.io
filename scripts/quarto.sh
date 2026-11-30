#!/bin/sh
# Runs Quarto with an older Sass (1.97.3), because Quarto's bundled Sass needs macOS 14
# and this Mac runs macOS 13. Usage:
#   sh scripts/quarto.sh preview   (show the site on this computer)
#   sh scripts/quarto.sh render    (build the site into _site/)
export QUARTO_DART_SASS="$HOME/.local/share/dart-sass-1.97.3/dart-sass/sass"
cd "$(dirname "$0")/.." && exec quarto "$@"
