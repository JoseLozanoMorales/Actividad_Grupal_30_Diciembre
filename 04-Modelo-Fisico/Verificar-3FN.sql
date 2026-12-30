-- Ejecutar después de 01-ERD.sql y 02-Restricciones.sql.
-- Solo crea copias temporales. No se leen ni cambian los registros de la aplicación.
BEGIN;

CREATE TEMP TABLE n3_usuario (LIKE public.usuario INCLUDING ALL);
CREATE TEMP TABLE n3_carpeta (LIKE public.carpeta INCLUDING ALL);
CREATE TEMP TABLE n3_nota (LIKE public.nota INCLUDING ALL);
CREATE TEMP TABLE n3_etiqueta (LIKE public.etiqueta INCLUDING ALL);
CREATE TEMP TABLE n3_asignacion (LIKE public.nota_etiqueta INCLUDING ALL);
-- LIKE no copia claves foráneas. Se reproducen las de las cinco tablas.
ALTER TABLE n3_carpeta ADD FOREIGN KEY (usuario_id) REFERENCES n3_usuario(id);
ALTER TABLE n3_etiqueta ADD FOREIGN KEY (usuario_id) REFERENCES n3_usuario(id);
ALTER TABLE n3_nota ADD FOREIGN KEY (usuario_id) REFERENCES n3_usuario(id),
    ADD FOREIGN KEY (carpeta_id, usuario_id) REFERENCES n3_carpeta(id, usuario_id);
ALTER TABLE n3_asignacion ADD FOREIGN KEY (nota_id) REFERENCES n3_nota(id),
    ADD FOREIGN KEY (etiqueta_id) REFERENCES n3_etiqueta(id);

INSERT INTO n3_usuario(id, correo, clave_hash) VALUES
    (1,'ana@example.test','prueba'), (2,'leo@example.test','prueba');
INSERT INTO n3_carpeta(id, usuario_id, nombre) VALUES (10,1,'Bases de datos');
INSERT INTO n3_nota(id, usuario_id, carpeta_id, titulo, tipo) VALUES
    (20,1,10,'Repasar claves','TEXTO'), (21,1,NULL,'Preguntas','LISTA'),
    (22,2,NULL,'Bibliografía','TEXTO');
INSERT INTO n3_etiqueta(id, usuario_id, nombre) VALUES (30,1,'Examen'), (31,1,'Repaso');
INSERT INTO n3_asignacion VALUES (20,30), (20,31), (21,30);

-- Descomposición lógica de la relación opcional y reconstrucción.
CREATE TEMP VIEW n3_base AS
    SELECT id, usuario_id, titulo, contenido, tipo, estado, modificada_en FROM n3_nota;
CREATE TEMP VIEW n3_ubicacion AS
    SELECT id AS nota_id, carpeta_id FROM n3_nota WHERE carpeta_id IS NOT NULL;
CREATE TEMP VIEW n3_reconstruida AS
    SELECT b.id, b.usuario_id, u.carpeta_id, b.titulo, b.contenido, b.tipo,
           b.estado, b.modificada_en
    FROM n3_base b LEFT JOIN n3_ubicacion u ON u.nota_id = b.id;

DO $$
BEGIN
    IF EXISTS ((SELECT * FROM n3_nota EXCEPT ALL SELECT * FROM n3_reconstruida)
        UNION ALL (SELECT * FROM n3_reconstruida EXCEPT ALL SELECT * FROM n3_nota)) THEN
        RAISE EXCEPTION 'La reconstrucción alteró las notas';
    END IF;
    BEGIN
        INSERT INTO n3_asignacion VALUES (20,30);
        RAISE EXCEPTION 'Se admitió un par duplicado';
    EXCEPTION WHEN unique_violation THEN RAISE NOTICE 'Par duplicado rechazado';
    END;
    BEGIN
        UPDATE n3_nota SET carpeta_id=10 WHERE id=22;
        RAISE EXCEPTION 'Se admitió una carpeta ajena';
    EXCEPTION WHEN foreign_key_violation THEN RAISE NOTICE 'Carpeta ajena rechazada';
    END;
END $$;

UPDATE n3_etiqueta SET nombre='Parcial' WHERE id=30;
SELECT n.id, n.titulo, c.nombre AS carpeta, e.nombre AS etiqueta
FROM n3_reconstruida n
LEFT JOIN n3_carpeta c ON c.id=n.carpeta_id
LEFT JOIN n3_asignacion a ON a.nota_id=n.id
LEFT JOIN n3_etiqueta e ON e.id=a.etiqueta_id
ORDER BY n.id, e.id;
ROLLBACK;