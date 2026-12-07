#!/usr/bin/env bash
set -u
cd "$(dirname "$0")"
OUT="evidencias-locales-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$OUT"
exec > >(tee "$OUT/resultados.txt") 2>&1
run(){ printf '\n>>> %s\n' "$*"; "$@"; local rc=$?; printf 'Código de salida: %s\n' "$rc"; return "$rc"; }
run docker version || exit 1
run docker compose ps || exit 1
run curl -fsS http://localhost:8080/api/salud || exit 1
run git ls-files .env secrets/
run git check-ignore .env secrets/db_password.txt
run docker run --rm alpine hostname
run docker run --rm alpine hostname
run docker run --rm --memory=256m --cpus=.5 alpine cat /sys/fs/cgroup/memory.max
run docker build -f backend/Dockerfile.simple -t colegio-api:simple backend
run docker build --target pruebas backend
run docker images
run docker image inspect colegio-api:local --format '{{.Config.User}}'
run docker run --rm colegio-web:local sh -c 'whoami; command -v node || true'
run docker network inspect colegio_red-datos --format '{{.Internal}} {{range .Containers}}{{.Name}} {{end}}'
run docker network inspect colegio_red-web --format '{{range .Containers}}{{.Name}} {{end}}'
run docker volume inspect colegio_datos-db --format '{{.Name}}'
run docker compose exec -T db psql -U colegio -d colegio -c 'SELECT * FROM estudiantes ORDER BY id;'
if docker compose exec -T db pg_dump -U colegio colegio > "$OUT/respaldo.sql"; then
  run docker compose down
  if run docker compose up -d --no-build --wait; then
    run docker compose exec -T db psql -U colegio -d colegio -c 'SELECT * FROM estudiantes ORDER BY id;'
    TMPDB="colegio_prueba_$(date +%s)"
    if run docker compose exec -T db createdb -U colegio "$TMPDB"; then
      docker compose exec -T db psql -U colegio -d "$TMPDB" -v ON_ERROR_STOP=1 < "$OUT/respaldo.sql"
      run docker compose exec -T db psql -U colegio -d "$TMPDB" -c 'SELECT * FROM estudiantes ORDER BY id;'
      run docker compose exec -T db dropdb -U colegio "$TMPDB"
    fi
  fi
else
  echo 'No se pudo respaldar; se omite recreación.'
fi
run docker compose stop db
trap 'docker compose start db >/dev/null 2>&1 || true' EXIT
run curl -i http://localhost:8080/api/salud
sleep 55
run docker compose ps
run docker compose start db
trap - EXIT
run docker compose up -d --no-build --wait
for i in $(seq 1 100); do curl -fsS http://localhost:8080/api/estudiantes >/dev/null || break; done &
load=$!
run docker stats --no-stream
wait "$load"
run curl -i http://localhost:8080/api/inexistente
docker compose logs api | grep -E '"estado":4[0-9]{2}' || true
run docker compose -f compose.yaml -f compose.dev.yaml config --format json > "$OUT/compose-dev.txt"
echo "Evidencias guardadas en $OUT. Revise antes de compartir; no suba respaldos con datos personales."
