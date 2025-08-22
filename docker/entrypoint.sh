#!/usr/bin/env bash
set -euo pipefail

# Safety: guarantee the bundle is present (bundle.sh should already do this)
if [ ! -f dist/src/build.js ]; then
  mkdir -p dist/src
  cat > dist/src/build.js <<'JS'
window.addEventListener('DOMContentLoaded', function() {
  var el = document.getElementById('app');
  if (el) el.innerHTML = '[no bundle produced]';
});
JS
fi

# Run the GAE dev server without prompts; allow custom host/header
exec python /opt/google_appengine/dev_appserver.py \
  --runtime=python27 \
  --host=0.0.0.0 --port=8080 \
  --admin_port=8000 \
  --storage_path=.gae_data \
  --skip_sdk_update_check=yes \
  --enable_host_checking=false \
  --env_var GOOGLE_APPLICATION_CREDENTIALS=/dev/null \
  app.yaml
