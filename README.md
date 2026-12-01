# Base de Datos II - Implementación de ISAM

Proyecto desarrollado para el curso de **Base de Datos II**.

El proyecto implementa una estructura de índice **ISAM (Indexed Sequential Access Method)** utilizando lenguaje C e integrándola con PostgreSQL mediante una extensión nativa.

## 📌 Descripción

El proyecto tiene como objetivo implementar y probar un índice ISAM sobre los registros de la tabla `paciente` de una base de datos PostgreSQL.

La implementación permite:

- Construir un índice ISAM a partir de los registros existentes.
- Organizar los registros en páginas de datos.
- Utilizar un índice estático para localizar las páginas.
- Realizar búsquedas mediante una clave.
- Insertar registros en la estructura ISAM en memoria.
- Manejar páginas de desbordamiento (*overflow*).
- Integrar las operaciones mediante funciones nativas de PostgreSQL.
- Consultar estadísticas y visualizar las páginas del índice.
- Comprobar determinadas condiciones de integridad de la estructura.
- Ejecutar el entorno de desarrollo mediante Docker.

## 🛠️ Tecnologías utilizadas

- **C** para la implementación de la estructura ISAM.
- **PostgreSQL 18.6** como sistema gestor de bases de datos.
- **Docker y Docker Compose** para configurar el entorno.
- **Make y PGXS** para compilar e instalar la extensión.
- **Python y Flask** para la aplicación web del proyecto.
- **HTML y CSS** para la interfaz web.
- **Git y GitHub** para el control de versiones.

## 📁 Estructura del proyecto

La estructura principal del repositorio es la siguiente:

```text
BD_2/
│
├── isam_extension/
│   ├── isam.c
│   ├── isam_core.h
│   ├── construccion.c
│   ├── busqueda.c
│   ├── insercion.c
│   ├── Makefile
│   ├── isam.control
│   └── isam--1.0.sql
│
├── templates/
├── static/
├── app.py
├── bd.py
├── consultas.py
├── tabla.sql
├── tablaNuevaMsql.sql
├── tablasPostgre.sql
├── requirements.txt
├── Dockerfile
├── compose.yml
├── .gitignore
└── README.md
```

### Archivos principales de la extensión ISAM

| Archivo | Descripción |
|---|---|
| `isam_core.h` | Define las estructuras de datos y las declaraciones de las funciones compartidas. |
| `construccion.c` | Construye el índice a partir de los registros de la tabla `paciente`. |
| `busqueda.c` | Localiza la página correspondiente a una clave mediante el índice estático. |
| `insercion.c` | Implementa la inserción de registros y el manejo de páginas de overflow. |
| `isam.c` | Expone las operaciones de la estructura mediante funciones nativas invocables desde SQL. |
| `isam--1.0.sql` | Define las funciones SQL que proporciona la extensión. |
| `isam.control` | Contiene los metadatos necesarios para registrar la extensión en PostgreSQL. |
| `Makefile` | Configura la compilación e instalación mediante PGXS. |

## ⚙️ Requisitos

Para ejecutar el proyecto se necesita:

- Git.
- Docker.
- Docker Compose.
- Un sistema operativo compatible con Docker.

El entorno de PostgreSQL y las herramientas necesarias para compilar la extensión se configuran dentro del contenedor mediante el `Dockerfile`.

## 🚀 Instalación y configuración

### 1. Clonar el repositorio

```bash
git clone https://github.com/SebasLopDev/BD_2.git
cd BD_2
```

### 2. Construir e iniciar el contenedor

Desde la raíz del proyecto, ejecutar:

```bash
sudo docker compose up -d --build
```

Verificar que el contenedor esté ejecutándose:

```bash
sudo docker ps
```

El contenedor de PostgreSQL utilizado por el proyecto se llama:

```text
postgres_isam
```

### 3. Verificar PostgreSQL

Consultar la versión del servidor:

```bash
sudo docker exec postgres_isam \
  psql -U postgres -d clinica \
  -c "SELECT version();"
```

### 4. Configurar la base de datos

Para cargar el esquema de PostgreSQL, ejecutar desde la raíz del repositorio:

```bash
sudo docker exec -i postgres_isam \
  psql -U postgres -d clinica < tablasPostgre.sql
```

**Nota:** ejecutar este paso según el estado de la base de datos. Si las tablas ya existen, la ejecución podría producir errores de objetos duplicados.

Para ingresar directamente a PostgreSQL:

```bash
sudo docker exec -it postgres_isam \
  psql -U postgres -d clinica
```

### 5. Compilar e instalar la extensión ISAM

Ingresar al contenedor:

```bash
sudo docker exec -it postgres_isam bash
```

Dentro del contenedor, ejecutar:

```bash
cd /isam_extension
make clean
make
make install
```

Estos comandos compilan los módulos C e instalan la biblioteca y los archivos de la extensión en el entorno PostgreSQL del contenedor.

Si se modifican los archivos fuente, se debe volver a compilar e instalar la extensión para que los cambios estén disponibles en PostgreSQL.

### 6. Registrar la extensión

Desde `psql`, ejecutar:

```sql
CREATE EXTENSION IF NOT EXISTS isam;
```

El archivo `isam--1.0.sql` debe contener las declaraciones de las funciones que se instalarán automáticamente.

Si la extensión ya estaba instalada y se agregaron nuevas funciones, estas deberán registrarse en la base de datos o incorporarse mediante un mecanismo de actualización de la extensión.

## 🔧 Funcionamiento de la extensión ISAM

La extensión utiliza funciones nativas de PostgreSQL implementadas en C. Estas funciones permiten ejecutar las operaciones de la estructura ISAM directamente desde consultas SQL.

### Construcción del índice

La función `isam_build()` construye el índice a partir de los registros existentes en la tabla `paciente`.

Para acceder a los datos se utiliza SPI (*Server Programming Interface*), que permite ejecutar consultas SQL desde funciones nativas de PostgreSQL.

La consulta obtiene los identificadores y nombres de los pacientes, ordenados por `id_paciente`. Después, los registros se distribuyen en páginas de datos con una capacidad máxima de 50 registros por página.

La función devuelve la cantidad de páginas principales creadas.

### Búsqueda de registros

La función `isam_search(integer)` recibe una clave y busca el registro correspondiente en la estructura ISAM.

El proceso utiliza `buscar_pagina()` para localizar la página principal apropiada mediante búsqueda binaria sobre las entradas del índice. Posteriormente, se examinan los registros de esa página y, si es necesario, sus páginas de overflow.

Si encuentra la clave, devuelve el dato asociado. Si no encuentra el registro, devuelve `NULL`.

### Inserción de registros

La función `isam_insert(integer, text)` permite solicitar la inserción de un registro en la estructura ISAM.

La función prepara el registro y delega la operación a la lógica de inserción, que busca la página correspondiente, incorpora el registro y contempla el uso de páginas de overflow cuando una página está llena.

**Limitación importante:** los registros insertados mediante `isam_insert()` se almacenan en la estructura ISAM en memoria. Esta operación no inserta automáticamente el registro en la tabla `paciente`.

Por tanto, la inserción en ISAM y la inserción persistente en la tabla PostgreSQL son operaciones distintas en la implementación actual.

### Gestión de memoria

La estructura del índice utiliza un contexto de memoria específico de PostgreSQL para conservar sus páginas entre llamadas SQL dentro del mismo backend.

Esto permite mantener los cambios de la estructura durante la vida de ese proceso. Sin embargo, no representa almacenamiento persistente en disco ni memoria compartida automáticamente entre todos los procesos de PostgreSQL.

La estructura puede perderse al reiniciar el servidor o al reconstruir el índice mediante `isam_build()`.

## 🧩 Funciones SQL disponibles

Una vez compiladas e instaladas las funciones correspondientes, las operaciones pueden ejecutarse desde PostgreSQL.

| Función | Descripción |
|---|---|
| `isam_build()` | Construye el índice ISAM a partir de la tabla `paciente`. |
| `isam_search(integer)` | Busca un registro por su clave. |
| `isam_insert(integer, text)` | Inserta un registro en la estructura ISAM en memoria. |
| `isam_stats()` | Muestra estadísticas de las páginas y los registros del índice. |
| `isam_show_pages()` | Muestra las páginas del índice, sus registros y sus enlaces de overflow. |
| `isam_validate()` | Comprueba determinadas condiciones de integridad de la estructura. |

Las tres funciones de diagnóstico deben estar implementadas, compiladas y registradas en PostgreSQL para poder utilizarlas.

## 🔎 Ejemplos de uso

Los siguientes ejemplos se ejecutan desde `psql`, una vez que las funciones estén instaladas y registradas.

### 1. Construir el índice

```sql
SELECT isam_build();
```

La función devuelve el número de páginas principales creadas a partir de los registros de la tabla `paciente`.

### 2. Buscar un registro

```sql
SELECT isam_search(1);
```

Si existe un registro con esa clave, la función devuelve su dato asociado.

Por ejemplo, si el nombre almacenado para la clave `1` es `Paciente1`, el resultado será:

```text
Paciente1
```

Si la clave no existe:

```sql
SELECT isam_search(999999);
```

El resultado será:

```text
NULL
```

### 3. Insertar un registro en ISAM

```sql
SELECT isam_insert(900001, 'PruebaISAM');
```

Para consultar el registro en la estructura ISAM:

```sql
SELECT isam_search(900001);
```

Resultado esperado:

```text
PruebaISAM
```

Este ejemplo modifica la estructura ISAM en memoria, pero no inserta automáticamente el registro en la tabla `paciente`.

### 4. Consultar estadísticas

```sql
SELECT isam_stats();
```

La función informa sobre el número de páginas principales, páginas de overflow, páginas totales y registros contabilizados.

### 5. Visualizar las páginas

```sql
SELECT isam_show_pages();
```

La función muestra las páginas principales y las páginas de overflow, junto con las claves y los datos que contienen.

### 6. Validar la estructura

```sql
SELECT isam_validate();
```

La función comprueba determinadas condiciones de integridad, como los límites de los contadores, el orden de las claves dentro de cada página y la presencia de ciclos en las cadenas de overflow.

Esta validación no garantiza todas las propiedades posibles de un índice ISAM.

## 🧪 Datos de prueba

Para cargar registros de prueba en la tabla `paciente`, se puede utilizar la siguiente consulta, siempre que la tabla esté vacía o se haya verificado que no habrá conflictos con los datos existentes:

```sql
INSERT INTO paciente
(nombre, apellido, dni, fecha_nacimiento, sexo, telefono, direccion, email)
SELECT
    'Paciente' || g,
    'Prueba',
    (70000100 + g)::varchar,
    DATE '2000-01-01' + (g % 500),
    CASE WHEN g % 2 = 0 THEN 'M' ELSE 'F' END,
    '999' || LPAD(g::varchar, 6, '0'),
    'Arequipa',
    'paciente' || g || '@test.com'
FROM generate_series(1, 120) AS g;
```

Esta consulta genera 120 registros de prueba en la tabla PostgreSQL.

Después de cargar los datos, se puede construir el índice:

```sql
SELECT isam_build();
```

De esta manera, la estructura ISAM se construye utilizando los registros persistentes de la tabla.

Para probar las inserciones y el overflow de la estructura en memoria, se pueden ejecutar llamadas a `isam_insert()` con claves que no interfieran con las utilizadas por los datos de prueba.

## 🧩 Funcionamiento general

El flujo general de construcción y búsqueda del índice es el siguiente:

```text
        Tabla paciente
      (datos persistentes)
               |
               v
      Construcción del índice
          isam_build()
               |
               v
         Índice estático
               |
               v
         Páginas de datos
          /     |     \
         v      v      v
      Página 1 Página 2 Página 3
                         |
                         v
                  Páginas overflow
```

El índice almacena la primera clave de cada página principal y un puntero hacia ella. Durante una búsqueda, se utiliza el índice estático para determinar la página candidata. A continuación, se recorren sus registros y, cuando corresponde, sus páginas de overflow.

Las inserciones mediante `isam_insert()` modifican la estructura en memoria y no actualizan automáticamente la tabla persistente.

## 🐳 Docker

El proyecto utiliza Docker para mantener un entorno de desarrollo reproducible.

La configuración del contenedor permite disponer de PostgreSQL y de las herramientas necesarias para compilar la extensión nativa.

El entorno incluye los componentes de desarrollo correspondientes a PostgreSQL 18, junto con GCC y Make, según la configuración del `Dockerfile`.

El directorio de la extensión se utiliza para compilar los módulos C dentro del entorno preparado para el proyecto.

## 👥 Participantes

Proyecto desarrollado para el curso de **Base de Datos II**.

- ALONZO ESTEFANO CUELA RODRIGUEZ
- SEBASTIAN JOSE LOPEZ PEÑA
- EDGARD EDWARD RODRIGUEZ VILCAPAZA
- GONZALO NICOLAS SUMINA QUISPE
- BARUA PROJOY
- MARIA BELEN CALLE PINTO

## 📄 Licencia

Proyecto académico desarrollado con fines educativos.
<<<<<<< HEAD


# Evaluación de rendimiento: ISAM vs B-tree vs Sequential Scan

## 1. Descripción del proyecto

Este proyecto evalúa el rendimiento de una estructura de índice ISAM implementada en C como una extensión de PostgreSQL.

Se comparan tres escenarios:

- **Sin índice:** PostgreSQL realiza una búsqueda mediante Sequential Scan.
- **B-tree:** se utiliza un índice B-tree nativo de PostgreSQL.
- **ISAM:** se utiliza la estructura de índice estático implementada en C.

El objetivo es analizar los tiempos de construcción y búsqueda, el espacio ocupado por los índices y su comportamiento al aumentar el volumen de datos.

## 2. Entorno de pruebas

- **Sistema operativo:** Windows.
- **Entorno de ejecución:** Docker Desktop.
- **Base de datos:** PostgreSQL 18.6.
- **Contenedor:** `postgres_isam`.
- **Base experimental:** `clinica_bench`.
- **Tabla utilizada:** `paciente`.
- **Extensión:** `isam`.

La tabla experimental tiene la siguiente estructura:

```sql
CREATE TABLE paciente (
    id_paciente INTEGER,
    nombre VARCHAR(60)
);
```

La tabla no tiene clave primaria ni índices iniciales.

## 3. Datasets

Se prepararon dos conjuntos de datos:

### D1: claves consecutivas

Contiene claves consecutivas desde 1 hasta N.

| Archivo | Registros |
|---|---:|
| `d1_100k.csv` | 100 000 |
| `d1_500k.csv` | 500 000 |
| `d1_1m.csv` | 1 000 000 |

### D2: claves aleatorias únicas

Contiene claves aleatorias sin duplicados, generadas de forma reproducible.

| Archivo | Registros |
|---|---:|
| `d2_100k.csv` | 100 000 |
| `d2_500k.csv` | 500 000 |
| `d2_1m.csv` | 1 000 000 |

Los archivos utilizan las columnas:

```csv
clave,nombre
```

### D3: consultas sesgadas

Se contempla un tercer conjunto de trabajo con consultas sesgadas sobre los datos de D2. Su objetivo es evaluar el comportamiento cuando algunas claves se consultan con mayor frecuencia.

**Estado:** pendiente de evaluación.

## 4. Metodología de evaluación

Se utilizan dos tipos de pruebas:

- **W1 — Búsquedas exitosas:** 10 000 consultas de claves existentes.
- **W2 — Búsquedas fallidas:** 10 000 consultas de claves inexistentes.

Para W1 se seleccionan las primeras 10 000 claves existentes, ordenadas ascendentemente. Se utiliza la misma selección en los tres escenarios.

Para W2 se utilizan claves superiores al máximo del dataset, garantizando que no existan coincidencias.

En cada escenario se mide:

- Tiempo de construcción del índice.
- Tiempo de búsqueda.
- Cantidad de consultas.
- Cantidad de coincidencias.
- Tamaño del índice, cuando corresponde.

Las mediciones de búsqueda se realizan mediante bloques `DO` de PL/pgSQL. Por tanto, incluyen el coste de ejecución de PL/pgSQL y SPI, además del acceso a los datos.

En ISAM, la construcción y las búsquedas se ejecutan en la misma conexión, porque la estructura se mantiene en memoria dentro del backend de PostgreSQL.

Se realizan dos ejecuciones por prueba cuando ha sido posible y se calcula el promedio. Las pruebas que solo tienen una ejecución se identifican expresamente.

## 5. Resultados: D1

Todos los tiempos están expresados en milisegundos.

### 5.1. D1 — 100 000 registros

| Escenario | W1 exitosas | W2 fallidas |
|---|---:|---:|
| Sin índice | 4004.722 | 77319.477 |
| B-tree | 135.683 | 85.835 |
| ISAM | 19.367 | 5.993 |

**Construcción de índices:**

| Índice | Tiempo de construcción |
|---|---:|
| B-tree | 146.440 |
| ISAM (promedio W1) | 157.650 |

**Tamaño:**

| Índice | Tamaño |
|---|---:|
| B-tree | 2 260 992 bytes |
| ISAM | 6 464 000 bytes |

### 5.2. D1 — 500 000 registros

| Escenario | W1 exitosas | W2 fallidas |
|---|---:|---:|
| Sin índice | 179986.866 | 414518.799* |
| B-tree | 239.108 | 77.237 |
| ISAM | 12.818 | 4.458 |

**Construcción de índices:**

| Índice | Tiempo de construcción |
|---|---:|
| B-tree | 462.376 |
| ISAM (promedio W1) | 818.503 |

**Tamaño:**

| Índice | Tamaño |
|---|---:|
| B-tree | 11 255 808 bytes |
| ISAM | 32 320 000 bytes |

### 5.3. D1 — 1 000 000 registros

| Escenario | W1 exitosas | W2 fallidas |
|---|---:|---:|
| Sin índice | 20393.830 | 821320.240* |
| B-tree | 295.942 | 83.996 |
| ISAM | 14.746 | 5.494 |

**Construcción de índices:**

| Índice | Tiempo de construcción |
|---|---:|
| B-tree | 1301.063 |
| ISAM (promedio W1) | 1864.485 |

**Tamaño:**

| Índice | Tamaño |
|---|---:|
| B-tree | 22 487 040 bytes |
| ISAM | 64 640 000 bytes |

\* Las mediciones W2 sin índice para 500 000 y 1 000 000 registros corresponden a una sola ejecución.

**Observación:** los tiempos de W1 sin índice para D1 presentan una variación importante al aumentar el dataset. En particular, la medición de 1 millón de registros es menor que la de 500 000. Se debe considerar esta anomalía al interpretar los resultados y repetir las pruebas bajo condiciones controladas.

## 6. Resultados: D2

### 6.1. D2 — 100 000 registros

| Escenario | W1 exitosas | W2 fallidas |
|---|---:|---:|
| Sin índice | 73477.108 | Pendiente |
| B-tree | 101.174 | 84.811 |
| ISAM | 8.388 | 4.921 |

**Construcción de índices:**

| Índice | Tiempo de construcción |
|---|---:|
| B-tree | 346.254 |
| ISAM (promedio W1) | 380.985 |

**Tamaño:**

| Índice | Tamaño |
|---|---:|
| B-tree | 2 260 992 bytes |
| ISAM | 6 464 000 bytes |

### 6.2. D2 — 500 000 registros

| Escenario | W1 exitosas | W2 fallidas |
|---|---:|---:|
| Sin índice | 365100.538 | 400454.643* |
| B-tree | 137.211 | 79.849 |
| ISAM | 8.709 | 5.150 |

**Construcción de índices:**

| Índice | Tiempo de construcción |
|---|---:|
| B-tree | 1157.863 |
| ISAM (promedio W1) | 1209.203 |

**Tamaño:**

| Índice | Tamaño |
|---|---:|
| B-tree | 11 255 808 bytes |
| ISAM | 32 320 000 bytes |

\* W2 sin índice tiene una sola ejecución.

### 6.3. D2 — 1 000 000 registros

| Escenario | W1 exitosas | W2 fallidas |
|---|---:|---:|
| Sin índice | 633565.730 | Pendiente |
| B-tree | 103.975 | 71.587 |
| ISAM | 7.309 | 4.383 |

**Construcción de índices:**

| Índice | Tiempo de construcción |
|---|---:|
| B-tree | 2037.819 |
| ISAM (promedio W1) | 1910.023 |

**Tamaño:**

| Índice | Tamaño |
|---|---:|
| B-tree | 22 487 040 bytes |
| ISAM | 64 640 000 bytes |

**Estado:** W2 sin índice todavía no se ha ejecutado para D2 de 1 millón.

## 7. Consideraciones sobre el tamaño de los índices

El tamaño del B-tree se obtiene mediante:

```sql
SELECT
    pg_relation_size('idx_paciente_btree') AS bytes,
    pg_size_pretty(
        pg_relation_size('idx_paciente_btree')
    ) AS tamanio;
```

Este valor representa el espacio ocupado por la relación del índice en disco.

El tamaño de ISAM se estima a partir de las estructuras utilizadas en la implementación:

- `DataPage`: 3216 bytes.
- `IndexEntry`: 16 bytes.
- 50 registros por página principal.

La estimación se calcula mediante:

```text
Tamaño ISAM =
    (cantidad_paginas * 3216)
    + (cantidad_entradas_indice * 16)
```

Estos valores son estimaciones nominales de las estructuras y no mediciones exactas del consumo total de RAM.

Por tanto, los tamaños de B-tree e ISAM no representan exactamente la misma magnitud: uno corresponde al espacio en disco y el otro a una estimación de memoria.

## 8. Estado actual del proyecto

| Actividad | Estado |
|---|---|
| Generación de D1 | Completada |
| Generación de D2 | Completada |
| Importación y validación de D1 | Completada |
| Importación y validación de D2 | Completada |
| Pruebas D1 W1 | Completadas |
| Pruebas D1 W2 | Completadas, algunas con una ejecución |
| Pruebas D2 W1 | Completadas |
| Pruebas D2 W2 B-tree | Completadas |
| Pruebas D2 W2 ISAM | Completadas |
| Prueba D2 1M W2 sin índice | Pendiente |
| Evaluación D3 | Pendiente |
| Pruebas de inserción W3 | Pendiente |
| Análisis de escalabilidad | Pendiente |
| Evaluación de distribución en tres nodos | Pendiente |
| Documentación final y conclusiones | Pendiente |

---


## 🌐 Entorno distribuido (3 nodos PostgreSQL)

Para levantar, configurar y verificar la infraestructura distribuida con simulación de latencias de red (`nodo_a`, `nodo_b`, `nodo_c`), consulta la guía en [docs/infraestructura.md](docs/infraestructura.md).

=======
>>>>>>> fix
