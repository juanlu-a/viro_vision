#!/usr/bin/env bash
# Exports the poster to an editable PowerPoint (one A1 slide: text boxes, shapes and pictures),
# for editing in PowerPoint, Keynote, Google Slides or Canva. Run ./build.sh first.
set -euo pipefail
cd "$(dirname "$0")"
CHROME=${CHROME:-"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"}
[ -d pptx/node_modules ] || (cd pptx && npm install --silent)
WORK_DIR=$(mktemp -d)
trap 'rm -rf "$WORK_DIR"' EXIT
mkdir "$WORK_DIR/site"
cp -R index.html fonts assets "$WORK_DIR/site/"
cp pptx/extract.js "$WORK_DIR/extract.js"
sed -i '' 's#</body>#<script src="../extract.js"></script></body>#' "$WORK_DIR/site/index.html"
"$CHROME" --headless=new --disable-gpu --hide-scrollbars --allow-file-access-from-files \
  --window-size=2245,3179 --virtual-time-budget=5000 --dump-dom "file://$WORK_DIR/site/index.html" \
  2>/dev/null > "$WORK_DIR/dom.html"
python3 - "$WORK_DIR" <<'PY'
import html, json, re, sys
work = sys.argv[1]
dom = open(f"{work}/dom.html").read()
layout = re.search(r'<pre id="__layout">(.*?)</pre>', dom, re.S).group(1)
open(f"{work}/layout.json", "w").write(json.dumps(json.loads(html.unescape(layout))))
PY
WORK_DIR="$WORK_DIR" node pptx/build.js "$PWD/virovision-poster-a1.pptx"
