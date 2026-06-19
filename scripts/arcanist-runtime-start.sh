#!/usr/bin/env bash
set -euo pipefail

mkdir -p /tmp/metabase-arcanist

export CI="${CI:-1}"
export HUSKY="${HUSKY:-0}"
export MB_EDITION="${MB_EDITION:-ee}"
export MB_JETTY_HOST="${MB_JETTY_HOST:-0.0.0.0}"
export MB_JETTY_PORT="${MB_JETTY_PORT:-3000}"
export MB_DB_FILE="${MB_DB_FILE:-/tmp/metabase-arcanist/metabase}"
export MB_ANON_TRACKING_ENABLED="${MB_ANON_TRACKING_ENABLED:-false}"
export MB_SEND_EMAIL_ON_FIRST_LOGIN_FROM_NEW_DEVICE="${MB_SEND_EMAIL_ON_FIRST_LOGIN_FROM_NEW_DEVICE:-false}"

git config --global --add safe.directory /app

bun install --frozen-lockfile
exec bun run dev-ee
