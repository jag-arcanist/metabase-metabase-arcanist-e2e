#!/usr/bin/env bash
set -euo pipefail

if [ ! -d node_modules ]; then
  bun install --frozen-lockfile
fi
