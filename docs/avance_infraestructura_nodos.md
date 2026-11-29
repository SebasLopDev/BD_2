# Infraestructura de la base de datos distribuida --- Avance

## 1. Objetivo y alcance

Este documento registra el avance de la parte de **infraestructura y
configuración de nodos** del proyecto de Bases de Datos II.

La guía permite repetir en otra máquina los pasos realizados para
levantar los tres nodos PostgreSQL y comprobar la comunicación entre
ellos.

**Alcance documentado:**

-   Levantar los tres contenedores PostgreSQL con Docker Compose.
-   Verificar que estén activos y saludables.
-   Habilitar `postgres_fdw` en cada nodo.
-   Configurar conexiones, usuario remoto, servidores FDW y mapeos.
-   Probar consultas entre los tres nodos.
-   Configurar y verificar las latencias entre nodos.
-   Adaptar el esquema relacional de cuatro tablas a PostgreSQL.
-   Cargar y comprobar los datos del dataset en el nodo A.

**Estado actual:** se levantaron los tres nodos PostgreSQL, se configuró
y probó la comunicación mediante `postgres_fdw`, se verificaron las
latencias entre nodos y se adaptó el esquema relacional de cuatro tablas
a PostgreSQL. También se cargó y verificó el dataset completo en el nodo
A.

**Todavía pendiente:**

-   Automatizar los procedimientos de configuración FDW para que puedan
    repetirse fácilmente.
-   Dejar documentado un procedimiento reproducible para la creación del
    esquema y la carga de datos en otra máquina.
-   Completar las pruebas de integración con la fragmentación y
    replicación que desarrollarán los otros integrantes del equipo.

La fragmentación, asignación de fragmentos y replicación corresponden a
los otros integrantes del equipo y no forman parte de esta sección de
infraestructura.

> Esta guía describe el avance realizado. No significa que las tareas
> pendientes ya estén implementadas.

------------------------------------------------------------------------

## 2. Requisitos para otra máquina

Instalar o tener disponible:

-   Git.
-   Docker Desktop, con el motor de contenedores iniciado.
-   Docker Compose (normalmente incluido en Docker Desktop).
-   PowerShell en Windows o una terminal compatible.
-   Git Bash o WSL para ejecutar los scripts de configuración de
    latencia.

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
permisos de conexión y lectura.

Para una instalación nueva, ejecutar en los tres nodos:

``` powershell
docker exec nodo_a psql -U postgres -d clinica_dist -c "CREATE ROLE fdw_user LOGIN PASSWORD '<CONTRASEÑA_FDW>';"
docker exec nodo_b psql -U postgres -d clinica_dist -c "CREATE ROLE fdw_user LOGIN PASSWORD '<CONTRASEÑA_FDW>';"
docker exec nodo_c psql -U postgres -d clinica_dist -c "CREATE ROLE fdw_user LOGIN PASSWORD '<CONTRASEÑA_FDW>';"
```

Utilizar la misma contraseña en los tres nodos y en los mapeos
siguientes.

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
docker exec nodo_a psql -U postgres -d clinica_dist -c "\des"
docker exec nodo_b psql -U postgres -d clinica_dist -c "\des"
docker exec nodo_c psql -U postgres -d clinica_dist -c "\des"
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
docker exec nodo_a psql -U postgres -d clinica_dist -c "\deu"
docker exec nodo_b psql -U postgres -d clinica_dist -c "\deu"
docker exec nodo_c psql -U postgres -d clinica_dist -c "\deu"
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

En cada resultado se espera:

-   `current_user` igual a `fdw_user`.
-   `inet_server_addr()` igual a la IP del nodo remoto consultado.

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

## 13. Configurar y verificar las latencias entre nodos

Para simular diferentes tiempos de comunicación entre los nodos se
utilizaron reglas de `tc` (Traffic Control) dentro de los contenedores.

Las latencias establecidas fueron:

  Conexión            Latencia configurada
  ----------------- ----------------------
  Nodo A - Nodo B                    20 ms
  Nodo A - Nodo C                    40 ms
  Nodo B - Nodo C                    25 ms

Los scripts utilizados se encuentran en la carpeta `scripts`:

-   `scripts/setup_latencies.sh`: configura las latencias.
-   `scripts/verify_latencies.sh`: permite comprobar los tiempos de
    comunicación.

Estos scripts deben ejecutarse desde Git Bash o WSL, ubicándose primero
en la raíz del proyecto.

Ejecutar:

``` bash
./scripts/setup_latencies.sh
```

Después, verificar:

``` bash
./scripts/verify_latencies.sh
```

En las pruebas realizadas se obtuvieron los siguientes tiempos promedio
aproximados:

  Conexión     Latencia esperada   Resultado promedio
  ---------- ------------------- --------------------
  A - B                    20 ms            20.278 ms
  A - C                    40 ms            40.361 ms
  B - C                    25 ms            25.225 ms

Los tres resultados estuvieron dentro del margen de tolerancia de las
pruebas.

> Las reglas de latencia configuradas con `tc` no persisten al reiniciar
> o recrear los contenedores. Después de un reinicio será necesario
> volver a ejecutar `setup_latencies.sh` y comprobar los resultados con
> `verify_latencies.sh`.

------------------------------------------------------------------------

## 14. Adaptar el esquema relacional a PostgreSQL

El dataset entregado para el proyecto utiliza cuatro tablas:

-   `Paciente`
-   `Medico`
-   `Sala`
-   `Cita`

El archivo original `dataset_clinica/01_schema_y_carga.sql` estaba
preparado para MySQL. Se adaptó para utilizar PostgreSQL, manteniendo
las cuatro tablas y sus relaciones.

Entre los cambios realizados se encuentran:

-   Retirar las instrucciones `CREATE DATABASE` y `USE`, porque la base
    de datos `clinica_dist` ya se crea mediante la configuración de
    Docker.
-   Mantener las definiciones de las cuatro tablas y sus restricciones.
-   Sustituir las instrucciones de carga propias de MySQL por
    instrucciones `\copy` de PostgreSQL.

El esquema se creó en el nodo A, dentro de la base de datos
`clinica_dist`.

Para comprobar las tablas creadas:

``` powershell
docker exec nodo_a psql -U postgres -d clinica_dist -c "\dt"
```

El resultado esperado incluye:

``` text
cita
medico
paciente
sala
```

### Consideración sobre las rutas de los CSV

Las instrucciones `\copy` leen los archivos desde el entorno donde se
ejecuta el cliente `psql`.

Cuando se ejecuta `psql` dentro del contenedor Docker, las rutas
relativas se interpretan dentro del contenedor y no en Windows. Por ese
motivo, no basta con ejecutar el archivo desde PowerShell si los CSV
todavía están fuera del contenedor.

Para la carga realizada se copiaron primero los archivos CSV al
contenedor `nodo_a`. El procedimiento se explica en la siguiente
sección.

> El archivo `01_schema_y_carga.sql` contiene instrucciones
> `DROP TABLE IF EXISTS`. No debe ejecutarse nuevamente sobre una base
> de datos que ya contiene los datos, salvo que se quiera reconstruir
> las tablas desde cero, porque esas instrucciones eliminan las tablas
> existentes y sus registros.

------------------------------------------------------------------------

## 15. Cargar y verificar el dataset en nodo A

Los archivos CSV utilizados fueron:

-   `dataset_clinica/paciente.csv`
-   `dataset_clinica/medico.csv`
-   `dataset_clinica/sala.csv`
-   `dataset_clinica/cita.csv`

Para realizar la carga en el contenedor `nodo_a`, primero se copiaron
los archivos desde Windows hacia `/tmp` dentro del contenedor.

Desde PowerShell, en la raíz del proyecto:

``` powershell
docker cp dataset_clinica/paciente.csv nodo_a:/tmp/paciente.csv
docker cp dataset_clinica/medico.csv nodo_a:/tmp/medico.csv
docker cp dataset_clinica/sala.csv nodo_a:/tmp/sala.csv
docker cp dataset_clinica/cita.csv nodo_a:/tmp/cita.csv
```

Después se cargaron los archivos en sus respectivas tablas utilizando
`\copy`:

``` powershell
docker exec nodo_a psql -U postgres -d clinica_dist -v ON_ERROR_STOP=1 -c "\copy paciente FROM '/tmp/paciente.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8')"
```

``` powershell
docker exec nodo_a psql -U postgres -d clinica_dist -v ON_ERROR_STOP=1 -c "\copy medico FROM '/tmp/medico.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8')"
```

``` powershell
docker exec nodo_a psql -U postgres -d clinica_dist -v ON_ERROR_STOP=1 -c "\copy sala FROM '/tmp/sala.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8')"
```

``` powershell
docker exec nodo_a psql -U postgres -d clinica_dist -v ON_ERROR_STOP=1 -c "\copy cita FROM '/tmp/cita.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8')"
```

El resultado de cada comando confirmó la cantidad de registros cargados.

### 15.1 Verificar la cantidad de registros

Para comprobar que los cuatro archivos se cargaron correctamente:

``` powershell
docker exec nodo_a psql -U postgres -d clinica_dist -c "SELECT 'paciente' AS tabla, COUNT(*) AS registros FROM paciente UNION ALL SELECT 'medico', COUNT(*) FROM medico UNION ALL SELECT 'sala', COUNT(*) FROM sala UNION ALL SELECT 'cita', COUNT(*) FROM cita;"
```

Los resultados obtenidos fueron:

  Tabla          Registros cargados
  ------------ --------------------
  `paciente`                 50 000
  `medico`                      500
  `sala`                         60
  `cita`                  1 000 000
  **Total**           **1 050 560**

### 15.2 Verificar las relaciones entre las tablas

También se comprobó que las citas tengan sus respectivos pacientes,
médicos y salas:

``` powershell
docker exec nodo_a psql -U postgres -d clinica_dist -c "SELECT COUNT(*) AS total_citas, COUNT(p.id_paciente) AS pacientes_encontrados, COUNT(m.id_medico) AS medicos_encontrados, COUNT(s.id_sala) AS salas_encontradas FROM cita c LEFT JOIN paciente p ON c.id_paciente = p.id_paciente LEFT JOIN medico m ON c.id_medico = m.id_medico LEFT JOIN sala s ON c.id_sala = s.id_sala;"
```

El resultado obtenido fue:

  Comprobación              Resultado
  ----------------------- -----------
  Total de citas            1 000 000
  Pacientes encontrados     1 000 000
  Médicos encontrados       1 000 000
  Salas encontradas         1 000 000

Esto confirma que las claves foráneas de las citas encuentran registros
correspondientes en las otras tres tablas.

> La carga descrita se realizó únicamente en el nodo A. La distribución
> de los datos entre los nodos A, B y C dependerá del diseño de
> fragmentación y asignación que desarrollen los integrantes
> responsables de esa parte.

------------------------------------------------------------------------

## 16. Estado del avance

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

  Configuración de latencias A-B, A-C Realizada y verificada
  y B-C                               

  Adaptación del esquema relacional a Realizada
  PostgreSQL                          

  Creación de las cuatro tablas en    Realizada
  nodo A                              

  Carga de los cuatro archivos CSV en Realizada
  nodo A                              

  Verificación de cantidades de       Comprobada
  registros                           

  Verificación de relaciones entre    Comprobada
  citas, pacientes, médicos y salas   

  Automatización de la configuración  Pendiente
  FDW                                 

  Procedimiento reproducible de carga Pendiente de completar
  de datos en otra máquina            

  Integración con fragmentación y     Pendiente de coordinación con los
  replicación                         responsables

  Documentación final de toda la      En actualización
  infraestructura                     
  -----------------------------------------------------------------------

------------------------------------------------------------------------

## 17. Consideraciones importantes

-   Para las conexiones entre contenedores se utilizan las IP internas y
    el puerto `5432`.
-   Los puertos `5433`, `5434` y `5435` se usan desde la máquina
    anfitriona.
-   Si se reinician o recrean los contenedores, se debe volver a
    comprobar el estado y la conectividad.
-   Las reglas de latencia configuradas con `tc` no persisten al
    reiniciar o recrear los contenedores; se deben volver a ejecutar los
    scripts correspondientes.
-   Los scripts de inicialización de PostgreSQL se ejecutan
    automáticamente solo cuando el volumen de datos se inicializa por
    primera vez.
-   **No ejecutar `docker compose down -v` como procedimiento normal:**
    la opción `-v` elimina los volúmenes y, con ellos, los datos
    almacenados en las bases de datos.
-   Los archivos CSV pertenecen al integrante responsable del dataset.
    No se modificaron sus contenidos.
-   Los archivos CSV copiados a `/tmp` dentro del contenedor son copias
    temporales. Si el contenedor se recrea, será necesario copiarlos
    nuevamente.
-   Los datos cargados en PostgreSQL se conservan en los volúmenes de
    Docker mientras estos no se eliminen.
-   El archivo `dataset_clinica/01_schema_y_carga.sql` contiene
    instrucciones para eliminar y crear las tablas. No debe ejecutarse
    nuevamente sin tener claro que se quiere reconstruir el esquema y
    volver a cargar los datos.
-   Los comandos de creación de roles, servidores y mapeos FDW fueron
    ejecutados manualmente durante el avance. Más adelante conviene
    convertirlos en scripts SQL reproducibles y seguros para el equipo.
-   La distribución de las tablas entre los tres nodos no se ha
    realizado en esta etapa, porque depende de las decisiones de
    fragmentación, asignación y replicación del equipo.
