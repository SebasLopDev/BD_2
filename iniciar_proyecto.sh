#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

echo "======================================"
echo "   INICIO DEL PROYECTO BD DISTRIBUIDA"
echo "======================================"

if [[ ! -f .env ]]; then
    echo "ERROR: No existe el archivo .env"
    exit 1
fi

set -a
source .env
set +a

if [[ -z "${FDW_PASSWORD:-}" ]]; then
    echo "ERROR: FDW_PASSWORD no esta configurado."
    exit 1
fi

echo ""
echo "[1/4] Levantando contenedores Docker..."
docker compose up -d --build

echo ""
echo "Esperando a que los tres nodos esten saludables..."

MAX_WAIT=120
ELAPSED=0

while [[ "$ELAPSED" -lt "$MAX_WAIT" ]]; do
    ALL_HEALTHY=true

    for node in nodo_a nodo_b nodo_c; do
        STATUS=$(docker inspect --format \
            '{{if .State.Health}}{{.State.Health.Status}}{{else}}{{.State.Status}}{{end}}' \
            "$node" 2>/dev/null || echo "no_encontrado")

        if [[ "$STATUS" != "healthy" ]]; then
            ALL_HEALTHY=false
            break
        fi
    done

    if [[ "$ALL_HEALTHY" == true ]]; then
        echo "Los tres nodos estan saludables."
        break
    fi

    sleep 2
    ELAPSED=$((ELAPSED + 2))
done

if [[ "$ALL_HEALTHY" != true ]]; then
    echo "ERROR: Los nodos no alcanzaron el estado healthy."
    docker compose ps
    exit 1
fi

echo ""
echo "[2/4] Configurando conexiones FDW..."
./scripts/setup_fdw.sh

echo ""
echo "[3/4] Configurando latencias..."
./scripts/setup_latencies.sh

echo ""
echo "[4/4] Verificando latencias..."
./scripts/verify_latencies.sh

echo ""
echo "======================================"
echo " PROYECTO INICIADO CORRECTAMENTE"
echo "======================================"

docker compose ps
