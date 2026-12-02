\timing on

\echo '========================================='
\echo 'BENCHMARK DISTRIBUE - RANGE'
\echo '========================================='

\echo '--- Echauffement RANGE ---'
SELECT estado, SUM(total) AS total
FROM (
    SELECT estado, COUNT(*) AS total FROM range_dist.cita GROUP BY estado
    UNION ALL
    SELECT estado, COUNT(*) AS total FROM range_b_remote.cita GROUP BY estado
    UNION ALL
    SELECT estado, COUNT(*) AS total FROM range_c_remote.cita GROUP BY estado
) AS fragments
GROUP BY estado
ORDER BY estado;

\echo '--- Mesures RANGE ---'
SELECT estado, SUM(total) AS total
FROM (
    SELECT estado, COUNT(*) AS total FROM range_dist.cita GROUP BY estado
    UNION ALL
    SELECT estado, COUNT(*) AS total FROM range_b_remote.cita GROUP BY estado
    UNION ALL
    SELECT estado, COUNT(*) AS total FROM range_c_remote.cita GROUP BY estado
) AS fragments
GROUP BY estado ORDER BY estado;

SELECT pg_sleep(1);

SELECT estado, SUM(total) AS total
FROM (
    SELECT estado, COUNT(*) AS total FROM range_dist.cita GROUP BY estado
    UNION ALL
    SELECT estado, COUNT(*) AS total FROM range_b_remote.cita GROUP BY estado
    UNION ALL
    SELECT estado, COUNT(*) AS total FROM range_c_remote.cita GROUP BY estado
) AS fragments
GROUP BY estado ORDER BY estado;

SELECT pg_sleep(1);

SELECT estado, SUM(total) AS total
FROM (
    SELECT estado, COUNT(*) AS total FROM range_dist.cita GROUP BY estado
    UNION ALL
    SELECT estado, COUNT(*) AS total FROM range_b_remote.cita GROUP BY estado
    UNION ALL
    SELECT estado, COUNT(*) AS total FROM range_c_remote.cita GROUP BY estado
) AS fragments
GROUP BY estado ORDER BY estado;

SELECT pg_sleep(1);

SELECT estado, SUM(total) AS total
FROM (
    SELECT estado, COUNT(*) AS total FROM range_dist.cita GROUP BY estado
    UNION ALL
    SELECT estado, COUNT(*) AS total FROM range_b_remote.cita GROUP BY estado
    UNION ALL
    SELECT estado, COUNT(*) AS total FROM range_c_remote.cita GROUP BY estado
) AS fragments
GROUP BY estado ORDER BY estado;

SELECT pg_sleep(1);

SELECT estado, SUM(total) AS total
FROM (
    SELECT estado, COUNT(*) AS total FROM range_dist.cita GROUP BY estado
    UNION ALL
    SELECT estado, COUNT(*) AS total FROM range_b_remote.cita GROUP BY estado
    UNION ALL
    SELECT estado, COUNT(*) AS total FROM range_c_remote.cita GROUP BY estado
) AS fragments
GROUP BY estado ORDER BY estado;

\echo '========================================='
\echo 'BENCHMARK DISTRIBUE - HASH'
\echo '========================================='

\echo '--- Echauffement HASH ---'
SELECT estado, SUM(total) AS total
FROM (
    SELECT estado, COUNT(*) AS total FROM hash_dist.cita GROUP BY estado
    UNION ALL
    SELECT estado, COUNT(*) AS total FROM hash_b_remote.cita GROUP BY estado
    UNION ALL
    SELECT estado, COUNT(*) AS total FROM hash_c_remote.cita GROUP BY estado
) AS fragments
GROUP BY estado ORDER BY estado;

\echo '--- Mesures HASH ---'
SELECT estado, SUM(total) AS total
FROM (
    SELECT estado, COUNT(*) AS total FROM hash_dist.cita GROUP BY estado
    UNION ALL
    SELECT estado, COUNT(*) AS total FROM hash_b_remote.cita GROUP BY estado
    UNION ALL
    SELECT estado, COUNT(*) AS total FROM hash_c_remote.cita GROUP BY estado
) AS fragments
GROUP BY estado ORDER BY estado;

SELECT pg_sleep(1);

SELECT estado, SUM(total) AS total
FROM (
    SELECT estado, COUNT(*) AS total FROM hash_dist.cita GROUP BY estado
    UNION ALL
    SELECT estado, COUNT(*) AS total FROM hash_b_remote.cita GROUP BY estado
    UNION ALL
    SELECT estado, COUNT(*) AS total FROM hash_c_remote.cita GROUP BY estado
) AS fragments
GROUP BY estado ORDER BY estado;

SELECT pg_sleep(1);

SELECT estado, SUM(total) AS total
FROM (
    SELECT estado, COUNT(*) AS total FROM hash_dist.cita GROUP BY estado
    UNION ALL
    SELECT estado, COUNT(*) AS total FROM hash_b_remote.cita GROUP BY estado
    UNION ALL
    SELECT estado, COUNT(*) AS total FROM hash_c_remote.cita GROUP BY estado
) AS fragments
GROUP BY estado ORDER BY estado;

SELECT pg_sleep(1);

SELECT estado, SUM(total) AS total
FROM (
    SELECT estado, COUNT(*) AS total FROM hash_dist.cita GROUP BY estado
    UNION ALL
    SELECT estado, COUNT(*) AS total FROM hash_b_remote.cita GROUP BY estado
    UNION ALL
    SELECT estado, COUNT(*) AS total FROM hash_c_remote.cita GROUP BY estado
) AS fragments
GROUP BY estado ORDER BY estado;

SELECT pg_sleep(1);

SELECT estado, SUM(total) AS total
FROM (
    SELECT estado, COUNT(*) AS total FROM hash_dist.cita GROUP BY estado
    UNION ALL
    SELECT estado, COUNT(*) AS total FROM hash_b_remote.cita GROUP BY estado
    UNION ALL
    SELECT estado, COUNT(*) AS total FROM hash_c_remote.cita GROUP BY estado
) AS fragments
GROUP BY estado ORDER BY estado;
