# ---------- Stage 1: build (legacy) frontend ----------
# Node 10 works with your deps; avoid apt-get (old Debian repos 404).
FROM node:10-buster AS fe
WORKDIR /app

# Install FE deps and try to build with gulp (or npm scripts)
COPY package*.json gulpfile.js ./
RUN npm install -g gulp-cli && (npm ci || npm install)
COPY . .

# Build the bundle if possible; always end with dist/src/build.js
COPY docker/bundle.sh /usr/local/bin/bundle.sh
RUN chmod +x /usr/local/bin/bundle.sh && /usr/local/bin/bundle.sh

# ---------- Stage 2: Python 2.7 + App Engine SDK ----------
FROM python:2.7-buster
ENV LANG=C.UTF-8
ENV GAE_SDK_VER=1.9.91
WORKDIR /app

# Download & unpack the App Engine SDK (without apt)
RUN python - <<'PY'
import os, zipfile, ssl, urllib2
ctx = ssl._create_unverified_context()
opener = urllib2.build_opener(urllib2.HTTPSHandler(context=ctx))
url = "https://storage.googleapis.com/appengine-sdks/featured/google_appengine_%s.zip" % os.environ.get("GAE_SDK_VER","1.9.91")
open("/tmp/gae.zip",'wb').write(opener.open(url).read())
zipfile.ZipFile("/tmp/gae.zip").extractall("/opt")
print("SDK extracted to /opt")
PY

ENV PATH="/opt/google_appengine:${PATH}"

# Copy source and the built dist from stage 1
COPY . /app
COPY --from=fe /app/dist /app/dist

# Remove files that would trigger dev_appserver DockerfileError
RUN rm -f /app/Dockerfile /app/Dockerfile.* /app/docker-compose.yml /app/docker-compose.yaml /app/Makefile

# Py2 toolchain + deps
RUN python -m ensurepip || true \
 && python -m pip install --no-cache-dir --upgrade "pip<21" "setuptools<45" "wheel<0.34"

COPY constraints-py2.txt /app/constraints-py2.txt
RUN if [ -f requirements.txt ]; then \
      sed -E 's/^rsa==[0-9.]+/rsa==3.4.2/' requirements.txt > /tmp/reqs.txt; \
      python -m pip install --no-cache-dir -t lib -r /tmp/reqs.txt -c constraints-py2.txt ; \
    fi
RUN if [ -f local.requirements.txt ]; then \
      sed -E 's/^rsa==[0-9.]+/rsa==3.4.2/' local.requirements.txt > /tmp/local-reqs.txt; \
      python -m pip install --no-cache-dir -t lib -r /tmp/local-reqs.txt -c constraints-py2.txt || true ; \
    fi

ENV GOOGLE_APPLICATION_CREDENTIALS=/dev/null
EXPOSE 8080 8000

# Entrypoint launches dev_appserver with safe flags (no update prompt)
COPY docker/entrypoint.sh /app/entrypoint.sh
RUN chmod +x /app/entrypoint.sh
ENTRYPOINT ["/app/entrypoint.sh"]
