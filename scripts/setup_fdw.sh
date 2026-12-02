#!/usr/bin/env bash
set -euo pipefail

# Ir a la carpeta raiz del proyecto
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

# Cargar variables de entorno
if [[ ! -f .env ]]; then
    echo "ERROR: No se encontro el archivo .env"
    exit 1
fi

set -a
source .env
set +a

FDW_USER="${FDW_USER:-fdw_user}"

if [[ ! "$FDW_USER" =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ ]]; then
    echo "ERROR: FDW_USER no es valido."
    exit 1
fi

if [[ -z "${FDW_PASSWORD:-}" ]]; then
    echo "ERROR: FDW_PASSWORD no esta definido en .env"
    exit 1
fi

configure_node() {
    local node="$1"
    shift

    echo ""
    echo "Configurando FDW en ${node}..."

    # Instalar extension
    docker exec "$node" psql -v ON_ERROR_STOP=1 \
        -U postgres -d clinica_dist \
        -c "CREATE EXTENSION IF NOT EXISTS postgres_fdw;"

    # Crear usuario si no existe
    docker exec "$node" psql -v ON_ERROR_STOP=1 \
        -U postgres -d clinica_dist \
        -c "DO \$\$ BEGIN
            IF NOT EXISTS (
                SELECT 1 FROM pg_roles WHERE rolname = '${FDW_USER}'
            ) THEN
                CREATE ROLE ${FDW_USER} LOGIN;
            END IF;
        END \$\$;"

    # Actualizar contraseña
    printf '%s\n' \
        "ALTER ROLE ${FDW_USER} LOGIN PASSWORD :'fdw_password';" |
        docker exec -i "$node" psql -v ON_ERROR_STOP=1 \
            -v fdw_password="$FDW_PASSWORD" \
            -U postgres -d clinica_dist

    # Conceder permisos
    docker exec "$node" psql -v ON_ERROR_STOP=1 \
        -U postgres -d clinica_dist \
        -c "GRANT CONNECT ON DATABASE clinica_dist TO ${FDW_USER};
            GRANT USAGE ON SCHEMA public TO ${FDW_USER};
            GRANT SELECT ON ALL TABLES IN SCHEMA public TO ${FDW_USER};"

    # Configurar servidores remotos
    while [[ "$#" -gt 0 ]]; do
        local remote_name="$1"
        local remote_ip="$2"
        shift 2

        echo "Configurando conexion con nodo ${remote_name}..."

        docker exec "$node" psql -v ON_ERROR_STOP=1 \
            -U postgres -d clinica_dist \
            -c "CREATE SERVER IF NOT EXISTS servidor_${remote_name}
                FOREIGN DATA WRAPPER postgres_fdw
                OPTIONS (host '${remote_ip}', port '5432', dbname 'clinica_dist');"

        # Reemplazar mapeo anterior
        docker exec "$node" psql -v ON_ERROR_STOP=1 \
            -U postgres -d clinica_dist \
            -c "DROP USER MAPPING IF EXISTS FOR postgres SERVER servidor_${remote_name};"

        # Crear nuevo mapeo
        printf '%s\n' \
            "CREATE USER MAPPING FOR postgres
             SERVER servidor_${remote_name}
             OPTIONS (user '${FDW_USER}', password :'fdw_password');" |
            docker exec -i "$node" psql -v ON_ERROR_STOP=1 \
                -v fdw_password="$FDW_PASSWORD" \
                -U postgres -d clinica_dist
    done

    echo "FDW configurado correctamente en ${node}."
}

# Configurar los tres nodos
configure_node nodo_a b 172.25.0.20 c 172.25.0.30
configure_node nodo_b a 172.25.0.10 c 172.25.0.30
configure_node nodo_c a 172.25.0.10 b 172.25.0.20

echo ""
echo "Configuracion FDW completada en los tres nodos."
