# Guía para iniciar el proyecto de Base de Datos Distribuida

Esta guía describe cómo levantar la infraestructura del proyecto `BD_2`
en una computadora nueva y cómo volver a iniciarla cuando ya está
configurada.

## 1. Requisitos

Antes de comenzar, asegúrate de tener:

-   Git.
-   Docker Engine.
-   Docker Compose (plugin `docker compose`).
-   Permisos para ejecutar Docker sin `sudo` (recomendado).
-   El repositorio del proyecto.

En Ubuntu, si Docker requiere permisos adicionales, agrega tu usuario al
grupo `docker`:

``` bash
sudo usermod -aG docker "$USER"
```

Después, cierra la sesión e ingresa nuevamente para que se aplique el
cambio.

## 2. Obtener el proyecto

Si todavía no tienes el repositorio en tu computadora:

``` bash
git clone -b main <URL_DEL_REPOSITORIO>
cd BD_2
```

Si los scripts de automatización están en una rama aparte, cámbiate a
ella:

``` bash
git switch automatizacion-infraestructura
git pull
```

Si ya tienes el repositorio, entra a su carpeta y asegúrate de estar en
la rama que contiene los scripts.

## 3. Crear el archivo `.env`

En la carpeta raíz del proyecto debe existir un archivo llamado `.env`.
Este archivo contiene las credenciales locales de PostgreSQL y FDW.

Ejemplo de contenido:

``` env
POSTGRES_USER=postgres
POSTGRES_PASSWORD=CAMBIAR_ESTA_CONTRASENA
POSTGRES_DB=clinica_dist

FDW_USER=fdw_user
FDW_PASSWORD=CAMBIAR_ESTA_CONTRASENA_FDW
```

Reemplaza los valores de ejemplo por las contraseñas que utilizará tu
instalación.

**Importante:** - No subas `.env` a GitHub. - No compartas las
contraseñas. - Cada computadora debe tener su propio `.env`. - El script
`iniciar_proyecto.sh` necesita que `FDW_PASSWORD` esté definido. - Si
`FDW_USER` no está definido, `setup_fdw.sh` utiliza `fdw_user` como
valor predeterminado.

## 4. Iniciar el proyecto

Desde la carpeta raíz del repositorio, ejecuta:

``` bash
./iniciar_proyecto.sh
```

El script realiza estas tareas en orden:

1.  Comprueba que exista `.env` y carga sus variables.
2.  Construye las imágenes y levanta los contenedores con
    `docker compose up -d --build`.
3.  Espera a que `nodo_a`, `nodo_b` y `nodo_c` estén en estado
    `healthy`.
4.  Ejecuta `scripts/setup_fdw.sh` para configurar `postgres_fdw`, el
    usuario, los permisos, los servidores remotos y los mapeos.
5.  Ejecuta `scripts/setup_latencies.sh` para aplicar las latencias de
    red entre los nodos.
6.  Ejecuta `scripts/verify_latencies.sh` para comprobar las latencias.

Si todo termina correctamente, el script muestra el estado de los
contenedores.

## 5. Puertos y nodos

La infraestructura utiliza tres contenedores PostgreSQL:

  Nodo       IP interna        Puerto del host
  ---------- --------------- -----------------
  `nodo_a`   `172.25.0.10`              `5433`
  `nodo_b`   `172.25.0.20`              `5434`
  `nodo_c`   `172.25.0.30`              `5435`

La base de datos utilizada es `clinica_dist`. Dentro de la red Docker,
PostgreSQL escucha en el puerto `5432`.

## 6. Comprobar el estado de los contenedores

Para consultar el estado de los tres nodos:

``` bash
docker compose ps
```

Los tres deben aparecer con estado `Up` y, cuando se muestra el
healthcheck, `healthy`.

## 7. Comprobar las latencias manualmente

Si solo quieres volver a verificar las latencias sin reiniciar toda la
infraestructura:

``` bash
./scripts/verify_latencies.sh
```

Para volver a aplicar las reglas de latencia:

``` bash
./scripts/setup_latencies.sh
```

Las reglas de `tc` se aplican dentro de los contenedores y pueden
perderse cuando estos se recrean o reinician. Por eso, el script
principal vuelve a aplicarlas durante el inicio.

Los valores objetivo de RTT son:

  Comunicación     RTT objetivo
  -------------- --------------
  A ↔ B                   20 ms
  A ↔ C                   40 ms
  B ↔ C                   25 ms

La verificación admite una tolerancia de ±3 ms.

## 8. Detener el proyecto

Para detener los contenedores sin eliminar los volúmenes:

``` bash
docker compose stop
```

Para detener y retirar los contenedores y la red creada por Compose,
conservando los volúmenes:

``` bash
docker compose down
```

Para volver a iniciar después de detenerlos, ejecuta:

``` bash
./iniciar_proyecto.sh
```

**No ejecutes `docker compose down -v`**, porque la opción `-v` elimina
los volúmenes y puede borrar los datos persistentes de PostgreSQL.

## 9. Consideraciones sobre los datos

El script `iniciar_proyecto.sh` no carga nuevamente los CSV ni ejecuta
`dataset_clinica/01_schema_y_carga.sql`. Esto es intencional: ese
archivo contiene operaciones de creación/carga que no deben repetirse
sobre una base ya poblada sin revisar antes su contenido y estado.

La carga inicial de datos debe realizarse siguiendo el procedimiento de
preparación de la base de datos del proyecto. En una instalación que ya
contiene datos, no vuelvas a ejecutar la carga inicial automáticamente.

## 10. Solución de problemas

### El script no tiene permiso de ejecución

``` bash
chmod +x iniciar_proyecto.sh scripts/setup_fdw.sh scripts/setup_latencies.sh scripts/verify_latencies.sh
```

### Docker no está iniciado o no hay permisos

Comprueba Docker:

``` bash
docker info
```

Si aparece un error de conexión con el daemon, inicia Docker y verifica
los permisos del usuario.

### Un nodo no alcanza el estado `healthy`

Consulta:

``` bash
docker compose ps
docker compose logs nodo_a
docker compose logs nodo_b
docker compose logs nodo_c
```

Revisa los logs del nodo que presente el problema antes de volver a
ejecutar el inicio.

### Error relacionado con las credenciales FDW

Comprueba que `.env` exista y contenga `FDW_USER` y `FDW_PASSWORD`. No
publiques el contenido del archivo ni compartas la contraseña.

------------------------------------------------------------------------

## Resumen de comandos frecuentes

  -----------------------------------------------------------------------
  Acción                              Comando
  ----------------------------------- -----------------------------------
  Iniciar todo                        `./iniciar_proyecto.sh`

  Ver contenedores                    `docker compose ps`

  Verificar latencias                 `./scripts/verify_latencies.sh`

  Aplicar latencias                   `./scripts/setup_latencies.sh`

  Detener contenedores                `docker compose stop`

  Detener y retirar contenedores      `docker compose down`
  conservando volúmenes               
  -----------------------------------------------------------------------
