#!/usr/bin/env bash
set -uo pipefail

: "${PORT:=10000}"
: "${WS_PUBLIC_URL:?Set WS_PUBLIC_URL to the public wss:// service URL}"

envsubst '${PORT}' < /etc/nginx/templates/default.conf.template > /etc/nginx/conf.d/default.conf
nginx -t

python /app/app.py &
APP_PID=$!

nginx -g 'daemon off;' &
NGINX_PID=$!

wait -n "$APP_PID" "$NGINX_PID"
STATUS=$?

kill "$APP_PID" "$NGINX_PID" 2>/dev/null || true
wait "$APP_PID" 2>/dev/null || true
wait "$NGINX_PID" 2>/dev/null || true

exit "$STATUS"
