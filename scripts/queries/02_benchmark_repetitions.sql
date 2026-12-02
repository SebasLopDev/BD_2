\timing on

\echo === ECHAUFFEMENT RANGE ===
SELECT estado, COUNT(*)
FROM range_dist.cita
WHERE fecha >= DATE '2025-02-01'
  AND fecha < DATE '2025-03-01'
GROUP BY estado ORDER BY estado;

\echo === ECHAUFFEMENT HASH ===
SELECT estado, COUNT(*)
FROM hash_dist.cita_global
WHERE fecha >= DATE '2025-02-01'
  AND fecha < DATE '2025-03-01'
GROUP BY estado ORDER BY estado;

\echo === MESURE 1 RANGE ===
SELECT estado, COUNT(*)
FROM range_dist.cita
WHERE fecha >= DATE '2025-02-01'
  AND fecha < DATE '2025-03-01'
GROUP BY estado ORDER BY estado;

\echo === MESURE 1 HASH ===
SELECT estado, COUNT(*)
FROM hash_dist.cita_global
WHERE fecha >= DATE '2025-02-01'
  AND fecha < DATE '2025-03-01'
GROUP BY estado ORDER BY estado;

\echo === MESURE 2 HASH ===
SELECT estado, COUNT(*)
FROM hash_dist.cita_global
WHERE fecha >= DATE '2025-02-01'
  AND fecha < DATE '2025-03-01'
GROUP BY estado ORDER BY estado;

\echo === MESURE 2 RANGE ===
SELECT estado, COUNT(*)
FROM range_dist.cita
WHERE fecha >= DATE '2025-02-01'
  AND fecha < DATE '2025-03-01'
GROUP BY estado ORDER BY estado;

\echo === MESURE 3 RANGE ===
SELECT estado, COUNT(*)
FROM range_dist.cita
WHERE fecha >= DATE '2025-02-01'
  AND fecha < DATE '2025-03-01'
GROUP BY estado ORDER BY estado;

\echo === MESURE 3 HASH ===
SELECT estado, COUNT(*)
FROM hash_dist.cita_global
WHERE fecha >= DATE '2025-02-01'
  AND fecha < DATE '2025-03-01'
GROUP BY estado ORDER BY estado;

\echo === MESURE 4 HASH ===
SELECT estado, COUNT(*)
FROM hash_dist.cita_global
WHERE fecha >= DATE '2025-02-01'
  AND fecha < DATE '2025-03-01'
GROUP BY estado ORDER BY estado;

\echo === MESURE 4 RANGE ===
SELECT estado, COUNT(*)
FROM range_dist.cita
WHERE fecha >= DATE '2025-02-01'
  AND fecha < DATE '2025-03-01'
GROUP BY estado ORDER BY estado;

\echo === MESURE 5 RANGE ===
SELECT estado, COUNT(*)
FROM range_dist.cita
WHERE fecha >= DATE '2025-02-01'
  AND fecha < DATE '2025-03-01'
GROUP BY estado ORDER BY estado;

\echo === MESURE 5 HASH ===
SELECT estado, COUNT(*)
FROM hash_dist.cita_global
WHERE fecha >= DATE '2025-02-01'
  AND fecha < DATE '2025-03-01'
GROUP BY estado ORDER BY estado;
