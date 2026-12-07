#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
[ -f .env ] || cp .env.example .env
if [ ! -f secrets/db_password.txt ]; then
  openssl rand -hex 24 > secrets/db_password.txt
  chmod 644 secrets/db_password.txt
fi
docker compose up -d --build --wait
docker compose ps
