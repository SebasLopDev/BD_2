#!/usr/bin/env bash
# Configure logical replication of the dimension tables:
# nodo_a (publisher) -> nodo_b and nodo_c (subscribers).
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

echo "== Vérification de wal_level sur les trois nœuds =="
for node in nodo_a nodo_b nodo_c; do
  level="$(docker compose exec -T "$node" \
    psql -X -At -U "$POSTGRES_USER" -d "$POSTGRES_DB" \
    -c "SHOW wal_level;" | tr -d '\r')"
  if [[ "$level" != "logical" ]]; then
    echo "ERROR: wal_level=${level} sur ${node}; il faut wal_level=logical puis redémarrer PostgreSQL." >&2
    exit 1
  fi
done

echo "== Création de la publication sur nodo_a =="
docker compose exec -T nodo_a \
  psql -X -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB" <<'SQL'
SELECT
  'CREATE PUBLICATION pub_dimensions FOR TABLE public.paciente, public.medico, public.sala'
WHERE NOT EXISTS (
  SELECT 1 FROM pg_publication WHERE pubname = 'pub_dimensions'
)
\gexec
SQL

for node in nodo_b nodo_c; do
  subscription="sub_dimensions_${node##nodo_}"
  echo "== Création/vérification de ${subscription} sur ${node} =="

  docker compose exec -T "$node" \
    psql -X -v ON_ERROR_STOP=1 \
      -U "$POSTGRES_USER" -d "$POSTGRES_DB" \
      -v conninfo="host=nodo_a port=5432 dbname=${POSTGRES_DB} user=${POSTGRES_USER} password=${POSTGRES_PASSWORD}" \
      -v subscription_name="$subscription" <<'SQL'
SELECT format(
  'CREATE SUBSCRIPTION %I CONNECTION %L PUBLICATION pub_dimensions WITH (copy_data = true, create_slot = true, enabled = true)',
  :'subscription_name',
  :'conninfo'
)
WHERE NOT EXISTS (
  SELECT 1 FROM pg_subscription WHERE subname = :'subscription_name'
)
\gexec
SQL
done

echo "Réplication logique configurée (nodo_a -> nodo_b et nodo_c)."
echo "Contrôle : SELECT subname, subenabled FROM pg_subscription;"
