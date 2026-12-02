-- ============================================================
-- COMPARACION RANGE VS HASH
-- Consulta: citas del mes de febrero de 2025
-- Coordinador: nodo_a
-- ============================================================

-- 1. RANGE : consulta local en nodo_a
-- Febrero 2025 pertenece integramente al fragmento A.

SELECT
    'RANGE_LOCAL_A' AS estrategia,
    estado,
    COUNT(*) AS total
FROM range_dist.cita
WHERE fecha >= DATE '2025-02-01'
  AND fecha < DATE '2025-03-01'
GROUP BY estado
ORDER BY estado;


-- 2. HASH : consulta distribuida en los tres nodos
-- Los registros de febrero estan repartidos entre A, B y C.

SELECT
    'HASH_GLOBAL' AS estrategia,
    estado,
    COUNT(*) AS total
FROM hash_dist.cita_global
WHERE fecha >= DATE '2025-02-01'
  AND fecha < DATE '2025-03-01'
GROUP BY estado
ORDER BY estado;


-- 3. PLAN DE EJECUCION RANGE
EXPLAIN (ANALYZE, BUFFERS, VERBOSE)
SELECT
    estado,
    COUNT(*) AS total
FROM range_dist.cita
WHERE fecha >= DATE '2025-02-01'
  AND fecha < DATE '2025-03-01'
GROUP BY estado;


-- 4. PLAN DE EJECUCION HASH
EXPLAIN (ANALYZE, BUFFERS, VERBOSE)
SELECT
    estado,
    COUNT(*) AS total
FROM hash_dist.cita_global
WHERE fecha >= DATE '2025-02-01'
  AND fecha < DATE '2025-03-01'
GROUP BY estado;
