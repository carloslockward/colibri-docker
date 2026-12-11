#!/bin/sh
# Container entrypoint.
#   - With arguments: runs `coli <args>` (e.g. `setup --dir /models`).
#   - Without arguments and COLI_MODEL set to a downloaded model directory:
#     serves it with the chat UI, bound to all interfaces.
#   - Otherwise: stays idle so a shell can be opened to download a model.
set -e

if [ "$#" -gt 0 ]; then
    exec python3 /app/coli "$@"
fi

if [ -n "${COLI_MODEL}" ] && [ -d "${COLI_MODEL}" ]; then
    exec python3 /app/coli web \
        --model "${COLI_MODEL}" \
        --host 0.0.0.0 \
        --port "${COLI_PORT:-8000}" \
        --no-browser
fi

cat <<EOF
No model to serve (COLI_MODEL='${COLI_MODEL}').
Open a console in this container and download one:
    python3 /app/coli setup --dir /models
Then set COLI_MODEL to the downloaded model directory under /models and restart.
Downloaded so far:
EOF
ls -1 /models 2>/dev/null || true
exec sleep infinity
