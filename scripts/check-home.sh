#!/usr/bin/env bash
# Structural check for the editorial foyer, plus the Flint 冷石灰 token lock.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
html="$root/index.html"
css="$root/css/home.css"
fail=0

need() {
  local file="$1"
  local text="$2"
  if ! grep -q -F -- "$text" "$file"; then
    echo "MISSING in ${file#"$root"/}: $text"
    fail=1
  fi
}

forbid() {
  local file="$1"
  local text="$2"
  if grep -q -F -- "$text" "$file"; then
    echo "FORBIDDEN in ${file#"$root"/}: $text"
    fail=1
  fi
}

need "$html" "<title>Veiled Empyrean</title>"
need "$html" ">Veiled Empyrean</a>"
need "$html" "<h1>Veiled Empyrean</h1>"
forbid "$html" "yurKing"
need "$html" "Reading, notes, and quiet tools."
need "$html" "Good Reads"
need "$html" "One X post, one page."
need "$html" 'href="/x-good-reads/"'
need "$html" "Briefings"
need "$html" "Short intelligence notes."
need "$html" 'class="entry" href="/briefings/"'
need "$html" 'href="/briefings/"'

forbid "$html" "Coming soon"
forbid "$html" "is-soon"
forbid "$html" "aria-disabled"
need "$html" "Independent pages. Sources stay with their authors."
need "$html" 'localStorage.getItem("ygh-theme")'
need "$html" 'var storageKey = "ygh-theme";'
need "$html" 'role="group"'
need "$html" 'aria-label="Color theme"'
need "$html" 'data-theme-set="system"'
need "$html" 'data-theme-set="day"'
need "$html" 'data-theme-set="night"'
need "$html" ">Auto</button>"
need "$html" ">Day</button>"
need "$html" ">Night</button>"
need "$html" 'aria-hidden="true">·</span>'
need "$html" 'class="foyer-card"'

forbid "$html" "xgr-theme"
forbid "$html" "Get started"
forbid "$html" "Learn more"
forbid "$html" "OpenAI"
forbid "$html" "Saved"
forbid "$html" "About"

entries="$(grep -c '<a class="entry' "$html" || true)"
if [[ "$entries" -ne 2 ]]; then
  echo "Expected 2 entry rows, found $entries"
  fail=1
fi

for font in \
  fonts/cormorant-garamond-latin-400-normal.woff2 \
  fonts/cormorant-garamond-latin-500-normal.woff2 \
  fonts/plus-jakarta-sans-latin-400-normal.woff2 \
  fonts/plus-jakarta-sans-latin-500-normal.woff2
do
  if [[ ! -f "$root/$font" ]]; then
    echo "MISSING file: $font"
    fail=1
  fi
done

need "$css" "--s-1: 4px;"
need "$css" "--s-8: 64px;"
need "$css" "--measure-home: 36rem;"
need "$css" "--ground: #E8E6E5;"
need "$css" "--card: #F8F7F6;"
need "$css" "--card-hover: #F1EFEE;"
need "$css" "--ink: #242221;"
need "$css" "--body: #4A4846;"
need "$css" "--meta: #5C5A58;"
need "$css" "--line: #D3D1CF;"
need "$css" "--pill: #D3D1CF;"
need "$css" "--pill-hover: #C5C3C1;"
need "$css" "--cta: #242221;"
need "$css" "--cta-contrast: #F8F7F6;"
need "$css" "--shadow-card: 0 1px 2px rgba(36, 34, 33, 0.04), 0 10px 28px rgba(36, 34, 33, 0.06);"
need "$css" "--radius-md: 16px;"
need "$css" "--radius-lg: 20px;"
need "$css" "--radius-pill: 999px;"
need "$css" '--font-serif: "Cormorant Garamond", Georgia, serif;'
need "$css" '--font-sans: "Plus Jakarta Sans", "Noto Sans SC", "PingFang SC", ui-sans-serif, sans-serif;'
need "$css" "--pad-x: var(--s-5);"
need "$css" "--pad-x: var(--s-4);"
need "$css" "--inset-card: 44px;"
need "$css" "--inset-card: 24px;"
need "$css" "width: min(640px, calc(100% - 2 * var(--pad-x)));"
need "$css" "width: min(640px, 100%);"
need "$css" "background-color: var(--ground);"
need "$css" "background: var(--card);"
need "$css" "box-shadow: var(--shadow-card);"
need "$css" "border-radius: var(--radius-lg);"
need "$css" "border-radius: var(--radius-pill);"
need "$css" "background: var(--pill);"
need "$css" "background: var(--cta);"
need "$css" "color: var(--cta-contrast);"
need "$css" "background: var(--card-hover);"
need "$css" "font-family: var(--font-serif);"
need "$css" "font-size: 40px;"
need "$css" "line-height: 48px;"
need "$css" "font-size: 28px;"
need "$css" "font-size: 24px;"
need "$css" "line-height: 31px;"
need "$css" "font-size: 16px;"
need "$css" "line-height: 24px;"
need "$css" "font-size: 13px;"
need "$css" "letter-spacing: -0.02em;"
need "$css" "outline: 1px solid var(--ink);"
need "$css" "height: 44px;"
need "$css" "translateY(6px)"
need "$css" "200ms ease-out"
need "$css" "prefers-reduced-motion: no-preference"
need "$css" "prefers-reduced-motion: reduce"
need "$css" "animation: none"
need "$css" "200ms ease"
need "$css" "cormorant-garamond-latin-400-normal.woff2"
need "$css" "plus-jakarta-sans-latin-400-normal.woff2"

forbid "$css" "--accent"
forbid "$css" "--bg:"
forbid "$css" "--surface"
forbid "$css" "#2f5f9e"
forbid "$css" "#2F5F9E"
forbid "$css" "#b54a4a"
forbid "$css" "#B54A4A"
forbid "$css" "#EFE6DA"
forbid "$css" "#efe6da"
forbid "$css" "#F8F4ED"
forbid "$css" "#f8f4ed"
forbid "$css" "#1A1613"
forbid "$css" "#1a1613"
forbid "$css" "#82807E"
forbid "$css" "#82807e"
forbid "$css" "#8C8A88"
forbid "$css" "#8c8a88"
forbid "$css" "#B2B0AF"
forbid "$css" "#b2b0af"
forbid "$css" "#6B6967"
forbid "$css" "#6b6967"
forbid "$css" "#ebe9e6"
forbid "$css" "#0a0b0c"
forbid "$css" "backdrop-filter"
forbid "$css" "--shadow-card: none"
forbid "$css" "--shadow: none"
forbid "$css" "grid-template-columns: 1fr 1fr"
forbid "$css" "background: #000"
forbid "$css" "Inter"
forbid "$css" "purple"
forbid "$css" "particles"
forbid "$css" "meteors"
forbid "$css" "OpenAI"
forbid "$css" "xgr-theme"
forbid "$css" "border-radius: 0;"

# Night elevation must exist for explicit Night and for system dark.
count_exact() {
  local text="$1"
  local n
  n="$(grep -c -F -- "$text" "$css" || true)"
  if [[ "$n" -lt 2 ]]; then
    echo "NEED >=2 in css/home.css: $text (found $n)"
    fail=1
  fi
}

count_exact "--ground: #1E1C1B;"
count_exact "--card: #2B2928;"
count_exact "--card-hover: #242221;"
count_exact "--ink: #E8E6E5;"
count_exact "--body: #B8B6B4;"
count_exact "--meta: #9C9A98;"
count_exact "--line: rgba(232, 230, 229, 0.12);"
count_exact "--pill: #373533;"
count_exact "--pill-hover: #444240;"
count_exact "--cta: #E8E6E5;"
count_exact "--cta-contrast: #1E1C1B;"
count_exact "--shadow-card: 0 0 0 1px rgba(232, 230, 229, 0.10), 0 16px 40px rgba(0, 0, 0, 0.40);"

if ! awk '
  BEGIN { ink = 0; serif = 0; bad = 0; blk = 0 }
  $0 ~ /^h1 \{/ { blk = 1; buf = "" }
  blk { buf = buf $0 "\n" }
  blk && /^}/ {
    if (buf ~ /color: var\(--ink\)/) ink = 1
    if (buf ~ /font-family: var\(--font-serif\)/) serif = 1
    if (buf ~ /var\(--body\)/ || buf ~ /var\(--meta\)/) bad = 1
    blk = 0
  }
  END {
    if (!ink || !serif || bad) exit 1
  }
' "$css"; then
  echo "h1 must use --font-serif and --ink, never --body or --meta"
  fail=1
fi

if ! awk '
  BEGIN { ink = 0; blk = 0 }
  $0 ~ /^\.entry:hover \.entry-title,/ { blk = 1; buf = "" }
  blk { buf = buf $0 "\n" }
  blk && /^}/ {
    if (buf ~ /color: var\(--ink\)/) ink = 1
    if (buf ~ /var\(--body\)/ || buf ~ /var\(--meta\)/) bad = 1
    blk = 0
  }
  END {
    if (!ink || bad) exit 1
  }
' "$css"; then
  echo "entry title hover must stay --ink"
  fail=1
fi

if [[ "$fail" -ne 0 ]]; then
  echo "check-home: failed"
  exit 1
fi

echo "check-home: ok"
