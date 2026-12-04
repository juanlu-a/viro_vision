#!/usr/bin/env bash
# Renders the poster (index.html, A1 portrait) to a print-size PDF and a PNG preview with headless Chrome.
set -euo pipefail
cd "$(dirname "$0")"
CHROME=${CHROME:-"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"}
url="file://$PWD/index.html"
"$CHROME" --headless=new --disable-gpu --no-pdf-header-footer --allow-file-access-from-files \
  --print-to-pdf="$PWD/virovision-poster-a1.pdf" "$url" 2>/dev/null
# 594 x 841 mm at 96 px/in is 2245 x 3179 px; the preview is that, at 1x.
"$CHROME" --headless=new --disable-gpu --hide-scrollbars --allow-file-access-from-files \
  --window-size=2245,3179 --screenshot="$PWD/virovision-poster-preview.png" "$url" 2>/dev/null
echo "virovision-poster-a1.pdf and virovision-poster-preview.png written"
