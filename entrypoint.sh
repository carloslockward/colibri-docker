#!/bin/sh
# Container entrypoint.
#   - With arguments: runs `coli <args>` (e.g. `setup --dir /models`).
#   - Otherwise: starts the chat UI and its Models page on port 8790. The UI starts
#     the API gateway (port 8000) when a model is chosen on the Models page.
set -e

if [ "$#" -gt 0 ]; then
    exec python3 /app/coli "$@"
fi

# The API gateway (started by the UI) binds to all interfaces; its Host guard
# needs the names clients use to reach it. Default: accept any host, since the
# container is only meant to be reachable from the home network.
if [ -z "${COLI_ALLOWED_HOSTS}" ]; then
    COLI_ALLOWED_HOSTS="*"
    echo "entrypoint: COLI_ALLOWED_HOSTS not set, accepting any Host header" >&2
fi
export COLI_ALLOWED_HOSTS

if [ -z "${COLI_API_KEY}" ]; then
    echo "entrypoint: COLI_API_KEY not set, the API on port 8000 is unauthenticated" >&2
fi

exec python3 /app/coli ui \
    --host 0.0.0.0 \
    --port "${COLI_UI_PORT:-8790}" \
    --backend "http://0.0.0.0:${COLI_API_PORT:-8000}" \
    --models-dir /models \
    --no-browser
