\timing on

\echo '--- ECHAUFFEMENT RANGE ---'
SELECT estado, SUM(total) AS total FROM (
 SELECT estado, COUNT(*) AS total FROM range_dist.cita GROUP BY estado
 UNION ALL
 SELECT estado, COUNT(*) AS total FROM range_b_remote.cita GROUP BY estado
 UNION ALL
 SELECT estado, COUNT(*) AS total FROM range_c_remote.cita GROUP BY estado
) f GROUP BY estado ORDER BY estado;

\echo '--- ECHAUFFEMENT HASH ---'
SELECT estado, SUM(total) AS total FROM (
 SELECT estado, COUNT(*) AS total FROM hash_dist.cita GROUP BY estado
 UNION ALL
 SELECT estado, COUNT(*) AS total FROM hash_b_remote.cita GROUP BY estado
 UNION ALL
 SELECT estado, COUNT(*) AS total FROM hash_c_remote.cita GROUP BY estado
) f GROUP BY estado ORDER BY estado;

\echo '--- MESURE 1 RANGE ---'
SELECT estado, SUM(total) AS total FROM (
 SELECT estado, COUNT(*) AS total FROM range_dist.cita GROUP BY estado
 UNION ALL
 SELECT estado, COUNT(*) AS total FROM range_b_remote.cita GROUP BY estado
 UNION ALL
 SELECT estado, COUNT(*) AS total FROM range_c_remote.cita GROUP BY estado
) f GROUP BY estado ORDER BY estado;

\echo '--- MESURE 1 HASH ---'
SELECT estado, SUM(total) AS total FROM (
 SELECT estado, COUNT(*) AS total FROM hash_dist.cita GROUP BY estado
 UNION ALL
 SELECT estado, COUNT(*) AS total FROM hash_b_remote.cita GROUP BY estado
 UNION ALL
 SELECT estado, COUNT(*) AS total FROM hash_c_remote.cita GROUP BY estado
) f GROUP BY estado ORDER BY estado;

\echo '--- MESURE 2 HASH ---'
SELECT estado, SUM(total) AS total FROM (
 SELECT estado, COUNT(*) AS total FROM hash_dist.cita GROUP BY estado
 UNION ALL
 SELECT estado, COUNT(*) AS total FROM hash_b_remote.cita GROUP BY estado
 UNION ALL
 SELECT estado, COUNT(*) AS total FROM hash_c_remote.cita GROUP BY estado
) f GROUP BY estado ORDER BY estado;

\echo '--- MESURE 2 RANGE ---'
SELECT estado, SUM(total) AS total FROM (
 SELECT estado, COUNT(*) AS total FROM range_dist.cita GROUP BY estado
 UNION ALL
 SELECT estado, COUNT(*) AS total FROM range_b_remote.cita GROUP BY estado
 UNION ALL
 SELECT estado, COUNT(*) AS total FROM range_c_remote.cita GROUP BY estado
) f GROUP BY estado ORDER BY estado;

\echo '--- MESURE 3 RANGE ---'
SELECT estado, SUM(total) AS total FROM (
 SELECT estado, COUNT(*) AS total FROM range_dist.cita GROUP BY estado
 UNION ALL
 SELECT estado, COUNT(*) AS total FROM range_b_remote.cita GROUP BY estado
 UNION ALL
 SELECT estado, COUNT(*) AS total FROM range_c_remote.cita GROUP BY estado
) f GROUP BY estado ORDER BY estado;

\echo '--- MESURE 3 HASH ---'
SELECT estado, SUM(total) AS total FROM (
 SELECT estado, COUNT(*) AS total FROM hash_dist.cita GROUP BY estado
 UNION ALL
 SELECT estado, COUNT(*) AS total FROM hash_b_remote.cita GROUP BY estado
 UNION ALL
 SELECT estado, COUNT(*) AS total FROM hash_c_remote.cita GROUP BY estado
) f GROUP BY estado ORDER BY estado;

\echo '--- MESURE 4 HASH ---'
SELECT estado, SUM(total) AS total FROM (
 SELECT estado, COUNT(*) AS total FROM hash_dist.cita GROUP BY estado
 UNION ALL
 SELECT estado, COUNT(*) AS total FROM hash_b_remote.cita GROUP BY estado
 UNION ALL
 SELECT estado, COUNT(*) AS total FROM hash_c_remote.cita GROUP BY estado
) f GROUP BY estado ORDER BY estado;

\echo '--- MESURE 4 RANGE ---'
SELECT estado, SUM(total) AS total FROM (
 SELECT estado, COUNT(*) AS total FROM range_dist.cita GROUP BY estado
 UNION ALL
 SELECT estado, COUNT(*) AS total FROM range_b_remote.cita GROUP BY estado
 UNION ALL
 SELECT estado, COUNT(*) AS total FROM range_c_remote.cita GROUP BY estado
) f GROUP BY estado ORDER BY estado;

\echo '--- MESURE 5 RANGE ---'
SELECT estado, SUM(total) AS total FROM (
 SELECT estado, COUNT(*) AS total FROM range_dist.cita GROUP BY estado
 UNION ALL
 SELECT estado, COUNT(*) AS total FROM range_b_remote.cita GROUP BY estado
 UNION ALL
 SELECT estado, COUNT(*) AS total FROM range_c_remote.cita GROUP BY estado
) f GROUP BY estado ORDER BY estado;

\echo '--- MESURE 5 HASH ---'
SELECT estado, SUM(total) AS total FROM (
 SELECT estado, COUNT(*) AS total FROM hash_dist.cita GROUP BY estado
 UNION ALL
 SELECT estado, COUNT(*) AS total FROM hash_b_remote.cita GROUP BY estado
 UNION ALL
 SELECT estado, COUNT(*) AS total FROM hash_c_remote.cita GROUP BY estado
) f GROUP BY estado ORDER BY estado;
