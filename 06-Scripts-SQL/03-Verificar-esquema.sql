-- Ejecutar en notachevere. Consulta de solo lectura.
WITH tablas AS (
    SELECT oid, relname FROM pg_class
    WHERE relnamespace = 'public'::regnamespace AND relkind = 'r'
      AND relname IN ('usuario','carpeta','etiqueta','nota','nota_etiqueta','item_lista','imagen','recordatorio')
), resumen AS (
    SELECT relname AS tabla,
        (SELECT count(*) FROM pg_attribute WHERE attrelid=t.oid AND attnum>0 AND NOT attisdropped) AS columnas,
        (SELECT count(*) FROM pg_attribute WHERE attrelid=t.oid AND attidentity='d') AS identidades,
        count(*) FILTER (WHERE contype='p') AS pk,
        count(*) FILTER (WHERE contype='f') AS fk,
        count(*) FILTER (WHERE contype='c') AS chequeos,
        count(*) FILTER (WHERE contype='u') AS unicas,
        (SELECT count(*) FROM pg_index WHERE indrelid=t.oid AND indisvalid) AS indices
    FROM tablas t LEFT JOIN pg_constraint c ON c.conrelid=t.oid AND c.convalidated
    GROUP BY t.oid, t.relname
)
SELECT * FROM (SELECT * FROM resumen
UNION ALL
SELECT 'TOTAL', sum(columnas), sum(identidades), sum(pk), sum(fk), sum(chequeos), sum(unicas), sum(indices)
FROM resumen) AS detalle
ORDER BY tabla = 'TOTAL', tabla;