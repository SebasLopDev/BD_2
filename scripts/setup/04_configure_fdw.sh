#!/usr/bin/env bash
# Configure postgres_fdw between nodo_a, nodo_b and nodo_c.
# Run from the repository root, after: docker compose up -d
set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT_DIR"

if [[ ! -f .env ]]; then
  echo "ERROR: .env introuvable à la racine du projet (copiez .env.example vers .env)." >&2
  exit 1
fi

# .env is expected to contain simple KEY=value entries, as in .env.example.
set -a
# shellcheck disable=SC1091
source .env
set +a

: "${POSTGRES_USER:=postgres}"
: "${POSTGRES_DB:=clinica_dist}"
: "${POSTGRES_PASSWORD:?POSTGRES_PASSWORD doit être défini dans .env}"

nodes=(nodo_a nodo_b nodo_c)

for source in "${nodes[@]}"; do
  echo "== Configuration FDW sur ${source} =="

  docker compose exec -T "$source" \
    psql -X -v ON_ERROR_STOP=1 \
      -U "$POSTGRES_USER" -d "$POSTGRES_DB" \
      -v remote_user="$POSTGRES_USER" \
      -v fdw_password="$POSTGRES_PASSWORD" <<'SQL'
CREATE EXTENSION IF NOT EXISTS postgres_fdw;
SQL

  for target in "${nodes[@]}"; do
    [[ "$source" == "$target" ]] && continue

    server="srv_${target}"
    echo "   ${source} -> ${target} (${server})"

    docker compose exec -T "$source" \
      psql -X -v ON_ERROR_STOP=1 \
        -U "$POSTGRES_USER" -d "$POSTGRES_DB" \
        -v remote_user="$POSTGRES_USER" \
        -v fdw_password="$POSTGRES_PASSWORD" \
        -v server_name="$server" \
        -v remote_host="$target" \
        -v remote_db="$POSTGRES_DB" <<'SQL'
SELECT format(
  'CREATE SERVER %I FOREIGN DATA WRAPPER postgres_fdw OPTIONS (host %L, dbname %L, port %L)',
  :'server_name', :'remote_host', :'remote_db', '5432'
)
WHERE NOT EXISTS (
  SELECT 1 FROM pg_foreign_server WHERE srvname = :'server_name'
)
\gexec

-- Keep an existing server and its foreign tables; refresh its connection options.
ALTER SERVER :"server_name"
  OPTIONS (SET host :'remote_host', SET dbname :'remote_db', SET port '5432');

DROP USER MAPPING IF EXISTS FOR CURRENT_USER SERVER :"server_name";
CREATE USER MAPPING FOR CURRENT_USER
  SERVER :"server_name"
  OPTIONS (user :'remote_user', password :'fdw_password');
SQL
  done
done

echo "FDW configuré sur les trois nœuds."
