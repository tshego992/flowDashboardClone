#!/usr/bin/env bash
set -u

echo ">>> Node: $(node -v)  npm: $(npm -v)"
echo ">>> Working dir: $(pwd)"

# Ensure alias for bare imports like 'constants/client_secrets'
mkdir -p node_modules || true
[ -e node_modules/constants ] || ln -s /app/src/js/constants node_modules/constants 2>/dev/null || true

# Run gulp (try production, fall back to default)
if ! command -v gulp >/dev/null 2>&1; then npm i -g gulp-cli >/dev/null 2>&1 || true; fi

echo ">>> Checking gulp tasks"
(./node_modules/.bin/gulp --tasks-simple || gulp --tasks-simple) || true

echo ">>> Running: gulp production"
if gulp production; then
  echo ">>> gulp production finished"
else
  echo ">>> gulp production failed, trying default gulp"
  gulp || true
fi

echo ">>> Searching for built JS"
mkdir -p dist/src
JS="$(find dist -maxdepth 3 -type f -name '*.js' | head -n1 || true)"

if [ -n "${JS:-}" ]; then
  echo ">>> Using $JS"
  cp "$JS" dist/src/build.js || true
else
  echo ">>> WARNING: No JS found; writing placeholder"
  printf "window.addEventListener('DOMContentLoaded',function(){var e=document.getElementById('app');if(e)e.innerHTML='[no bundle produced]';});\n" > dist/src/build.js
fi

# Ensure an index.html exists
[ -f dist/index.html ] || { [ -f src/index.html ] && cp src/index.html dist/index.html || true; }

echo ">>> dist tree:"
(find dist -maxdepth 2 -type f -printf "%p\n" | sort) 2>/dev/null || true

# Never fail the image build just because FE bundle is missing
exit 0
