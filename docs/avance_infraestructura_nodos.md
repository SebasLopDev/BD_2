# Infraestructura de la base de datos distribuida --- Avance

## 1. Objetivo y alcance

Este documento registra el avance de la parte de **infraestructura y
configuración de nodos** del proyecto de Bases de Datos II.

La guía permite repetir en otra máquina los pasos que ya se realizaron
para levantar los tres nodos PostgreSQL y comprobar la comunicación
entre ellos.

**Alcance documentado:** - Levantar los tres contenedores PostgreSQL con
Docker Compose. - Verificar que estén activos. - Habilitar
`postgres_fdw` en cada nodo. - Configurar conectividad, usuario remoto,
servidores FDW y mapeos. - Probar consultas entre los tres nodos. -
Limpiar los objetos temporales usados en la prueba.

**Todavía pendiente:** configurar y verificar las latencias, preparar
los scripts definitivos del esquema relacional y comprobar la carga de
los datos entregados por el compañero responsable del dataset. La
fragmentación, asignación de fragmentos y replicación corresponden a los
otros integrantes del equipo.

> Esta guía describe el avance actual. No significa que las tareas
> pendientes ya estén implementadas.

------------------------------------------------------------------------

## 2. Requisitos para otra máquina

Instalar o tener disponible:

-   Git.
-   Docker Desktop, con el motor de contenedores iniciado.
-   Docker Compose (normalmente incluido en Docker Desktop).
-   PowerShell en Windows, o una terminal compatible.

Clonar el repositorio del proyecto y entrar a su carpeta:

``` powershell
git clone <URL_DEL_REPOSITORIO>
cd BD_2
```

Si el repositorio ya está clonado, basta con entrar a la carpeta
correspondiente.

------------------------------------------------------------------------

## 3. Configurar las variables de entorno

En la raíz del proyecto debe existir el archivo `.env`. Si el
repositorio contiene `.env.example`, crear una copia:

``` powershell
Copy-Item .env.example .env
```

Revisar el archivo `.env` y configurar las variables que espera el
`docker-compose.yml`. En el avance actual se utilizaron estas variables:

``` env
POSTGRES_USER=postgres
POSTGRES_PASSWORD=<CONTRASEÑA_LOCAL>
POSTGRES_DB=clinica_dist
```

Usar una contraseña propia para el entorno local. No subir `.env` al
repositorio si contiene contraseñas.

Comprobar que Compose puede interpretar la configuración:

``` powershell
docker compose config
```

Si el comando muestra la configuración sin errores, continuar.

------------------------------------------------------------------------

## 4. Construir e iniciar los tres nodos

Desde la raíz del repositorio:

``` powershell
docker compose up -d --build
```

Este comando construye las imágenes necesarias e inicia los servicios
definidos en Compose.

En el proyecto los contenedores se llaman:

  Nodo   Contenedor     Puerto del host IP interna
  ------ ------------ ----------------- ---------------
  A      `nodo_a`                  5433 `172.25.0.10`
  B      `nodo_b`                  5434 `172.25.0.20`
  C      `nodo_c`                  5435 `172.25.0.30`

Los tres PostgreSQL escuchan internamente en el puerto `5432`. Los
puertos `5433`, `5434` y `5435` permiten conectarse desde la máquina
anfitriona.

Verificar el estado:

``` powershell
docker compose ps
```

Los tres servicios deben aparecer activos y saludables (`Up` /
`healthy`).

También se puede comprobar PostgreSQL dentro de cada contenedor:

``` powershell
docker exec nodo_a pg_isready
docker exec nodo_b pg_isready
docker exec nodo_c pg_isready
```

------------------------------------------------------------------------

## 5. Comprobar la conectividad entre nodos

Las conexiones entre contenedores deben utilizar las IP internas y el
puerto `5432`, no los puertos publicados del host.

Ejecutar las seis comprobaciones:

``` powershell
docker exec nodo_a pg_isready -h 172.25.0.20 -p 5432
docker exec nodo_a pg_isready -h 172.25.0.30 -p 5432

docker exec nodo_b pg_isready -h 172.25.0.10 -p 5432
docker exec nodo_b pg_isready -h 172.25.0.30 -p 5432

docker exec nodo_c pg_isready -h 172.25.0.10 -p 5432
docker exec nodo_c pg_isready -h 172.25.0.20 -p 5432
```

Cada comando debe responder:

``` text
accepting connections
```

Esto comprueba que PostgreSQL acepta conexiones TCP desde los otros
contenedores. Todavía no comprueba por sí solo las credenciales; eso se
verifica más adelante.

------------------------------------------------------------------------

## 6. Habilitar `postgres_fdw` en los tres nodos

Primero se puede comprobar que la extensión está disponible:

``` powershell
docker exec nodo_a psql -U postgres -d clinica_dist -c "SELECT name, default_version, installed_version FROM pg_available_extensions WHERE name = 'postgres_fdw';"
docker exec nodo_b psql -U postgres -d clinica_dist -c "SELECT name, default_version, installed_version FROM pg_available_extensions WHERE name = 'postgres_fdw';"
docker exec nodo_c psql -U postgres -d clinica_dist -c "SELECT name, default_version, installed_version FROM pg_available_extensions WHERE name = 'postgres_fdw';"
```

Después, instalarla en cada base de datos:

``` powershell
docker exec nodo_a psql -U postgres -d clinica_dist -c "CREATE EXTENSION IF NOT EXISTS postgres_fdw;"
docker exec nodo_b psql -U postgres -d clinica_dist -c "CREATE EXTENSION IF NOT EXISTS postgres_fdw;"
docker exec nodo_c psql -U postgres -d clinica_dist -c "CREATE EXTENSION IF NOT EXISTS postgres_fdw;"
```

La extensión debe instalarse en cada base de datos que vaya a utilizar
FDW.

------------------------------------------------------------------------

## 7. Crear el usuario para conexiones remotas

En cada nodo se creó un usuario dedicado llamado `fdw_user`, con
permisos de conexión y lectura. Ejecutar en los tres nodos:

``` powershell
docker exec nodo_a psql -U postgres -d clinica_dist -c "CREATE ROLE fdw_user LOGIN PASSWORD '<CONTRASEÑA_FDW>';"
docker exec nodo_b psql -U postgres -d clinica_dist -c "CREATE ROLE fdw_user LOGIN PASSWORD '<CONTRASEÑA_FDW>';"
docker exec nodo_c psql -U postgres -d clinica_dist -c "CREATE ROLE fdw_user LOGIN PASSWORD '<CONTRASEÑA_FDW>';"
```

En el entorno de trabajo usado durante la prueba, la contraseña
configurada fue `fdw_dist_pass`. Para otro entorno se puede establecer
una contraseña propia, siempre usando el mismo valor en los tres nodos y
en los mapeos siguientes.

Dar los permisos necesarios en cada nodo:

``` powershell
docker exec nodo_a psql -U postgres -d clinica_dist -c "GRANT CONNECT ON DATABASE clinica_dist TO fdw_user; GRANT USAGE ON SCHEMA public TO fdw_user; GRANT SELECT ON ALL TABLES IN SCHEMA public TO fdw_user; ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public GRANT SELECT ON TABLES TO fdw_user;"
```

Repetir el mismo comando cambiando `nodo_a` por `nodo_b` y `nodo_c`.

> Si el rol ya existe al repetir la configuración, `CREATE ROLE` dará un
> error. En ese caso no volver a crearlo: verificar el rol y sus
> permisos, o ajustar el script de configuración para que sea
> idempotente. Los permisos anteriores son de lectura; no habilitan
> escrituras remotas.

------------------------------------------------------------------------

## 8. Crear los servidores FDW

Cada nodo necesita un servidor FDW para cada uno de los otros dos nodos.

### En nodo A

``` powershell
docker exec nodo_a psql -U postgres -d clinica_dist -c "CREATE SERVER servidor_b FOREIGN DATA WRAPPER postgres_fdw OPTIONS (host '172.25.0.20', port '5432', dbname 'clinica_dist');"
docker exec nodo_a psql -U postgres -d clinica_dist -c "CREATE SERVER servidor_c FOREIGN DATA WRAPPER postgres_fdw OPTIONS (host '172.25.0.30', port '5432', dbname 'clinica_dist');"
```

### En nodo B

``` powershell
docker exec nodo_b psql -U postgres -d clinica_dist -c "CREATE SERVER servidor_a FOREIGN DATA WRAPPER postgres_fdw OPTIONS (host '172.25.0.10', port '5432', dbname 'clinica_dist');"
docker exec nodo_b psql -U postgres -d clinica_dist -c "CREATE SERVER servidor_c FOREIGN DATA WRAPPER postgres_fdw OPTIONS (host '172.25.0.30', port '5432', dbname 'clinica_dist');"
```

### En nodo C

``` powershell
docker exec nodo_c psql -U postgres -d clinica_dist -c "CREATE SERVER servidor_a FOREIGN DATA WRAPPER postgres_fdw OPTIONS (host '172.25.0.10', port '5432', dbname 'clinica_dist');"
docker exec nodo_c psql -U postgres -d clinica_dist -c "CREATE SERVER servidor_b FOREIGN DATA WRAPPER postgres_fdw OPTIONS (host '172.25.0.20', port '5432', dbname 'clinica_dist');"
```

Verificar los servidores desde cada nodo:

``` powershell
docker exec -it nodo_a psql -U postgres -d clinica_dist -c "\des"
docker exec -it nodo_b psql -U postgres -d clinica_dist -c "\des"
docker exec -it nodo_c psql -U postgres -d clinica_dist -c "\des"
```

Cada nodo debe mostrar dos servidores remotos.

------------------------------------------------------------------------

## 9. Crear los mapeos de usuario

Los mapeos indican qué credenciales utilizará el usuario local
`postgres` cuando consulte mediante cada servidor remoto.

### En nodo A

``` powershell
docker exec nodo_a psql -U postgres -d clinica_dist -c "CREATE USER MAPPING FOR postgres SERVER servidor_b OPTIONS (user 'fdw_user', password '<CONTRASEÑA_FDW>');"
docker exec nodo_a psql -U postgres -d clinica_dist -c "CREATE USER MAPPING FOR postgres SERVER servidor_c OPTIONS (user 'fdw_user', password '<CONTRASEÑA_FDW>');"
```

### En nodo B

``` powershell
docker exec nodo_b psql -U postgres -d clinica_dist -c "CREATE USER MAPPING FOR postgres SERVER servidor_a OPTIONS (user 'fdw_user', password '<CONTRASEÑA_FDW>');"
docker exec nodo_b psql -U postgres -d clinica_dist -c "CREATE USER MAPPING FOR postgres SERVER servidor_c OPTIONS (user 'fdw_user', password '<CONTRASEÑA_FDW>');"
```

### En nodo C

``` powershell
docker exec nodo_c psql -U postgres -d clinica_dist -c "CREATE USER MAPPING FOR postgres SERVER servidor_a OPTIONS (user 'fdw_user', password '<CONTRASEÑA_FDW>');"
docker exec nodo_c psql -U postgres -d clinica_dist -c "CREATE USER MAPPING FOR postgres SERVER servidor_b OPTIONS (user 'fdw_user', password '<CONTRASEÑA_FDW>');"
```

Reemplazar `<CONTRASEÑA_FDW>` por la contraseña establecida para
`fdw_user`.

Verificar los mapeos:

``` powershell
docker exec -it nodo_a psql -U postgres -d clinica_dist -c "\deu"
docker exec -it nodo_b psql -U postgres -d clinica_dist -c "\deu"
docker exec -it nodo_c psql -U postgres -d clinica_dist -c "\deu"
```

Cada nodo debe mostrar dos mapeos para el usuario local `postgres`.

------------------------------------------------------------------------

## 10. Probar la autenticación remota

Ejecutar las seis conexiones directas. `PGPASSWORD` permite pasar la
contraseña al cliente `psql` dentro del contenedor:

``` powershell
docker exec -e PGPASSWORD=<CONTRASEÑA_FDW> nodo_a psql -h 172.25.0.20 -p 5432 -U fdw_user -d clinica_dist -c "SELECT current_user, inet_server_addr();"
docker exec -e PGPASSWORD=<CONTRASEÑA_FDW> nodo_a psql -h 172.25.0.30 -p 5432 -U fdw_user -d clinica_dist -c "SELECT current_user, inet_server_addr();"

docker exec -e PGPASSWORD=<CONTRASEÑA_FDW> nodo_b psql -h 172.25.0.10 -p 5432 -U fdw_user -d clinica_dist -c "SELECT current_user, inet_server_addr();"
docker exec -e PGPASSWORD=<CONTRASEÑA_FDW> nodo_b psql -h 172.25.0.30 -p 5432 -U fdw_user -d clinica_dist -c "SELECT current_user, inet_server_addr();"

docker exec -e PGPASSWORD=<CONTRASEÑA_FDW> nodo_c psql -h 172.25.0.10 -p 5432 -U fdw_user -d clinica_dist -c "SELECT current_user, inet_server_addr();"
docker exec -e PGPASSWORD=<CONTRASEÑA_FDW> nodo_c psql -h 172.25.0.20 -p 5432 -U fdw_user -d clinica_dist -c "SELECT current_user, inet_server_addr();"
```

En cada resultado se espera: - `current_user` igual a `fdw_user`. -
`inet_server_addr()` igual a la IP del nodo remoto consultado.

Esta prueba confirma conectividad y autenticación directa.

------------------------------------------------------------------------

## 11. Prueba funcional de consultas FDW

Para comprobar que FDW puede leer datos remotos, se utilizaron tablas
temporales de prueba. No forman parte del esquema definitivo.

### 11.1 Crear una tabla local temporal en cada nodo

``` powershell
docker exec nodo_a psql -U postgres -d clinica_dist -c "CREATE SCHEMA fdw_check; CREATE TABLE fdw_check.probe (node text); INSERT INTO fdw_check.probe VALUES ('nodo_a'); GRANT USAGE ON SCHEMA fdw_check TO fdw_user; GRANT SELECT ON fdw_check.probe TO fdw_user;"
docker exec nodo_b psql -U postgres -d clinica_dist -c "CREATE SCHEMA fdw_check; CREATE TABLE fdw_check.probe (node text); INSERT INTO fdw_check.probe VALUES ('nodo_b'); GRANT USAGE ON SCHEMA fdw_check TO fdw_user; GRANT SELECT ON fdw_check.probe TO fdw_user;"
docker exec nodo_c psql -U postgres -d clinica_dist -c "CREATE SCHEMA fdw_check; CREATE TABLE fdw_check.probe (node text); INSERT INTO fdw_check.probe VALUES ('nodo_c'); GRANT USAGE ON SCHEMA fdw_check TO fdw_user; GRANT SELECT ON fdw_check.probe TO fdw_user;"
```

### 11.2 Crear las tablas extranjeras

En A:

``` powershell
docker exec nodo_a psql -U postgres -d clinica_dist -c "CREATE FOREIGN TABLE fdw_check.probe_b (node text) SERVER servidor_b OPTIONS (schema_name 'fdw_check', table_name 'probe'); CREATE FOREIGN TABLE fdw_check.probe_c (node text) SERVER servidor_c OPTIONS (schema_name 'fdw_check', table_name 'probe');"
```

En B:

``` powershell
docker exec nodo_b psql -U postgres -d clinica_dist -c "CREATE FOREIGN TABLE fdw_check.probe_a (node text) SERVER servidor_a OPTIONS (schema_name 'fdw_check', table_name 'probe'); CREATE FOREIGN TABLE fdw_check.probe_c (node text) SERVER servidor_c OPTIONS (schema_name 'fdw_check', table_name 'probe');"
```

En C:

``` powershell
docker exec nodo_c psql -U postgres -d clinica_dist -c "CREATE FOREIGN TABLE fdw_check.probe_a (node text) SERVER servidor_a OPTIONS (schema_name 'fdw_check', table_name 'probe'); CREATE FOREIGN TABLE fdw_check.probe_b (node text) SERVER servidor_b OPTIONS (schema_name 'fdw_check', table_name 'probe');"
```

### 11.3 Consultar las tablas remotas

En A:

``` powershell
docker exec nodo_a psql -U postgres -d clinica_dist -c "SELECT 'B' AS origen, node FROM fdw_check.probe_b UNION ALL SELECT 'C', node FROM fdw_check.probe_c;"
```

En B:

``` powershell
docker exec nodo_b psql -U postgres -d clinica_dist -c "SELECT 'A' AS origen, node FROM fdw_check.probe_a UNION ALL SELECT 'C', node FROM fdw_check.probe_c;"
```

En C:

``` powershell
docker exec nodo_c psql -U postgres -d clinica_dist -c "SELECT 'A' AS origen, node FROM fdw_check.probe_a UNION ALL SELECT 'B', node FROM fdw_check.probe_b;"
```

Cada consulta debe devolver los nombres de los otros dos nodos. En la
ejecución realizada, las tres consultas devolvieron los dos registros
esperados.

------------------------------------------------------------------------

## 12. Limpiar los objetos de prueba

Después de comprobar las consultas, eliminar el esquema temporal de cada
nodo:

``` powershell
docker exec nodo_a psql -U postgres -d clinica_dist -c "DROP SCHEMA fdw_check CASCADE;"
docker exec nodo_b psql -U postgres -d clinica_dist -c "DROP SCHEMA fdw_check CASCADE;"
docker exec nodo_c psql -U postgres -d clinica_dist -c "DROP SCHEMA fdw_check CASCADE;"
```

La limpieza elimina únicamente las tablas locales y extranjeras creadas
dentro de `fdw_check`. No elimina los servidores FDW, los mapeos ni la
extensión.

------------------------------------------------------------------------

## 13. Estado del avance

  -----------------------------------------------------------------------
  Actividad                           Estado
  ----------------------------------- -----------------------------------
  Configuración de Docker Compose y   Realizada
  tres nodos                          

  Verificación de contenedores        Realizada
  saludables                          

  Conectividad TCP entre los seis     Comprobada
  pares de nodos                      

  Instalación de `postgres_fdw` en    Realizada
  los tres nodos                      

  Creación del usuario remoto y       Realizada
  permisos de lectura                 

  Creación de los seis servidores FDW Realizada

  Creación de los seis mapeos de      Realizada
  usuario                             

  Autenticación directa entre nodos   Comprobada

  Consultas FDW entre todos los nodos Comprobadas

  Limpieza de tablas temporales de    Realizada
  prueba                              

  Configuración y prueba de latencias Pendiente

  Scripts definitivos del esquema     Pendiente
  relacional                          

  Prueba de carga de los datos del    Pendiente
  equipo                              

  Documentación final de toda la      Pendiente de completar
  infraestructura                     
  -----------------------------------------------------------------------

## 14. Consideraciones importantes

-   Para las conexiones entre contenedores se utilizan las IP internas y
    el puerto `5432`.
-   Los puertos `5433`, `5434` y `5435` se usan desde la máquina
    anfitriona.
-   Si se reinician o recrean los contenedores, se debe volver a
    comprobar el estado y la conectividad.
-   Las reglas de latencia configuradas con `tc` no persisten al
    reiniciar o recrear los contenedores; cuando se implementen, habrá
    que volver a ejecutar el script correspondiente.
-   Los scripts de inicialización de PostgreSQL se ejecutan
    automáticamente solo cuando el volumen de datos se inicializa por
    primera vez.
-   **No ejecutar `docker compose down -v` como procedimiento normal:**
    la opción `-v` elimina los volúmenes y, con ellos, los datos
    almacenados en las bases de datos.
-   Los archivos y CSV del dataset pertenecen al integrante responsable
    de esa parte. Esta guía no requiere modificarlos.
-   Los comandos de creación de roles, servidores y mapeos son pasos
    manuales del avance actual. Más adelante conviene convertirlos en
    scripts SQL reproducibles y seguros para el equipo.
