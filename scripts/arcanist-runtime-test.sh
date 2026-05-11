#!/usr/bin/env bash
set -euo pipefail

curl -fsS "http://127.0.0.1:${MB_JETTY_PORT:-3000}/api/health"
