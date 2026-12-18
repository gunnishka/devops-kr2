#!/bin/bash
set -euo pipefail
cd ~/kr2
test "$(id -un)" = devops
umask 077
unset REDIS_PASSWORD
if [[ ! -e .env ]]; then
  key=$(openssl rand -hex 32)
  (set -C; printf 'REDIS_PASSWORD=%s\n' "$key" > .env)
  unset key
fi
test "$(stat -c %a:%U .env)" = 600:devops
docker compose up -d --build --wait
docker compose top
curl --retry 5 --retry-connrefused -fsS http://127.0.0.1:8004/health
for i in 1 2 3; do curl -fsS http://127.0.0.1:8004/; done
