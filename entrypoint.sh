#!/bin/sh
# Container entrypoint.
#   - With arguments: runs `coli <args>` (e.g. `setup --dir /models`).
#   - Otherwise: starts nginx (public ports 8790 and 8000) and the colibri web UI,
#     which serves the Models page and starts the API gateway once a model is chosen.
set -e

if [ "$#" -gt 0 ]; then
    exec python3 /app/coli "$@"
fi

if [ -z "${COLI_API_KEY}" ]; then
    echo "entrypoint: COLI_API_KEY not set, the API on port 8000 is unauthenticated" >&2
fi

# nginx daemonizes; it forwards to colibri, which only listens on loopback.
nginx -c /app/nginx.conf

exec python3 /app/coli ui \
    --host 127.0.0.1 \
    --port 8791 \
    --backend http://127.0.0.1:8100 \
    --models-dir /models \
    --no-browser
