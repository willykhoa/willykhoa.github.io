#!/bin/sh
# Copies the AI-narrative article, its figures and the paper PDF from ~/Desktop/ai-narrative
# into the site, unchanged. The article text is NOT edited here: it is checked against the
# paper in the ai-narrative project. Only its title block is replaced by Quarto's.
# Run again whenever ARTICLE.md changes:  sh scripts/sync-article.sh
set -e
SRC="$HOME/Desktop/ai-narrative"
DEST="$(cd "$(dirname "$0")/.." && pwd)/work/ai-narratives"
mkdir -p "$DEST/article_figures"

cp "$SRC/PAPER_v6_final.pdf" "$DEST/"
cp "$SRC/article_figures/causes_named.png" "$SRC/article_figures/average_narrative.png" "$DEST/article_figures/"

{
  cat <<'EOF'
---
title: "How often do people name AI when jobs change?"
subtitle: "How people on German-language Reddit explain changes in work, and where AI fits in"
description: "Web version of the paper “Is AI blamed for changes in work? Causal narratives in German-language Reddit, 2019–2026”."
date: 2026-11-26
categories: [Research]
---

EOF
  # Drop the source's YAML block, its H1 title and its italic subtitle line; keep the rest as is.
  awk '
    NR==1 && /^---$/ { infm=1; next }
    infm && /^---$/  { infm=0; next }
    infm             { next }
    !h1 && /^# /     { h1=1; next }
    h1 && !sub_done && /^\*.*\*$/ { sub_done=1; next }
    h1 && !sub_done && /^[[:space:]]*$/ { next }
    { print }
  ' "$SRC/ARTICLE.md"
} > "$DEST/index.qmd"

echo "Article synced from $SRC/ARTICLE.md ($(date -r "$SRC/ARTICLE.md" '+%d %b %Y %H:%M'))"
