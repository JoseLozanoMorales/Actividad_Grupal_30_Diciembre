-- Ejecutar completo en Query Tool tras cargar los ejemplos. No confirma cambios.
BEGIN;
CREATE TEMP TABLE resultado_nc (
    caso text, operacion text, esperado text, obtenido text, detalle text
) ON COMMIT DROP;
DO $pruebas$
DECLARE
    ana integer; curso integer; lista integer; marca integer; ajena integer;
    codigo text; mensaje text; filas integer;
BEGIN
    IF current_database() <> 'notachevere' THEN RAISE EXCEPTION 'Selecciona notachevere'; END IF;
    SELECT u.id,n.id,n.carpeta_id,e.id INTO STRICT ana,lista,curso,marca
    FROM public.usuario u JOIN public.nota n ON n.usuario_id=u.id
    JOIN public.nota_etiqueta ne ON ne.nota_id=n.id JOIN public.etiqueta e ON e.id=ne.etiqueta_id
    WHERE u.correo='ana@example.test' AND n.titulo='Preparar el parcial' AND e.nombre='Parcial';
    SELECT n.id INTO STRICT ajena FROM public.nota n JOIN public.usuario u ON u.id=n.usuario_id
    WHERE u.correo='leo@example.test' AND n.titulo='Bibliografía';
    IF curso IS NULL OR EXISTS (SELECT FROM public.nota WHERE id=-901)
       OR EXISTS (SELECT FROM public.usuario WHERE id=-901) OR EXISTS (SELECT FROM public.imagen WHERE id=-901)
    THEN RAISE EXCEPTION 'Revisar datos de ejemplo y disponibilidad del identificador -901'; END IF;

    BEGIN
        INSERT INTO public.nota(id,usuario_id,titulo,tipo) VALUES (-901,ana,'Ensayo','TEXTO');
        GET DIAGNOSTICS filas = ROW_COUNT;
        codigo := CASE WHEN filas=1 THEN '00000' ELSE 'FILAS' END;
        mensaje := format('%s fila(s) afectada(s)', filas);
    EXCEPTION WHEN integrity_constraint_violation THEN
        codigo := SQLSTATE;
        mensaje := SQLERRM;
    END;
    INSERT INTO resultado_nc VALUES ('P01','Insertar nota sin carpeta','00000',codigo,mensaje);

    BEGIN
        UPDATE public.nota SET estado='ARCHIVADA', modificada_en=clock_timestamp() WHERE id=-901 AND usuario_id=ana AND estado='ACTIVA';
        GET DIAGNOSTICS filas = ROW_COUNT;
        codigo := CASE WHEN filas=1 THEN '00000' ELSE 'FILAS' END;
        mensaje := format('%s fila(s) afectada(s)', filas);
    EXCEPTION WHEN integrity_constraint_violation THEN
        codigo := SQLSTATE;
        mensaje := SQLERRM;
    END;
    INSERT INTO resultado_nc VALUES ('P02','Archivar la nota','00000',codigo,mensaje);

    BEGIN
        DELETE FROM public.nota WHERE id=-901 AND usuario_id=ana AND estado='ARCHIVADA';
        GET DIAGNOSTICS filas = ROW_COUNT;
        codigo := CASE WHEN filas=1 THEN '00000' ELSE 'FILAS' END;
        mensaje := format('%s fila(s) afectada(s)', filas);
    EXCEPTION WHEN integrity_constraint_violation THEN
        codigo := SQLSTATE;
        mensaje := SQLERRM;
    END;
    INSERT INTO resultado_nc VALUES ('P03','Eliminar nota de ensayo sin dependencias','00000',codigo,mensaje);

    BEGIN
        INSERT INTO public.usuario(id,correo,clave_hash) VALUES (-901,' ANA@EXAMPLE.TEST ','DEMO');
        GET DIAGNOSTICS filas = ROW_COUNT;
        codigo := CASE WHEN filas=1 THEN '00000' ELSE 'FILAS' END;
        mensaje := format('%s fila(s) afectada(s)', filas);
    EXCEPTION WHEN integrity_constraint_violation THEN
        codigo := SQLSTATE;
        mensaje := SQLERRM;
    END;
    INSERT INTO resultado_nc VALUES ('P04','Repetir correo normalizado','23505',codigo,mensaje);

    BEGIN
        UPDATE public.nota SET carpeta_id=curso WHERE id=ajena;
        GET DIAGNOSTICS filas = ROW_COUNT;
        codigo := CASE WHEN filas=1 THEN '00000' ELSE 'FILAS' END;
        mensaje := format('%s fila(s) afectada(s)', filas);
    EXCEPTION WHEN integrity_constraint_violation THEN
        codigo := SQLSTATE;
        mensaje := SQLERRM;
    END;
    INSERT INTO resultado_nc VALUES ('P05','Asignar carpeta ajena','23503',codigo,mensaje);

    BEGIN
        INSERT INTO public.nota_etiqueta(nota_id,etiqueta_id) VALUES (lista,marca);
        GET DIAGNOSTICS filas = ROW_COUNT;
        codigo := CASE WHEN filas=1 THEN '00000' ELSE 'FILAS' END;
        mensaje := format('%s fila(s) afectada(s)', filas);
    EXCEPTION WHEN integrity_constraint_violation THEN
        codigo := SQLSTATE;
        mensaje := SQLERRM;
    END;
    INSERT INTO resultado_nc VALUES ('P06','Repetir etiqueta','23505',codigo,mensaje);

    BEGIN
        UPDATE public.nota SET estado='INVALIDO' WHERE id=lista;
        GET DIAGNOSTICS filas = ROW_COUNT;
        codigo := CASE WHEN filas=1 THEN '00000' ELSE 'FILAS' END;
        mensaje := format('%s fila(s) afectada(s)', filas);
    EXCEPTION WHEN integrity_constraint_violation THEN
        codigo := SQLSTATE;
        mensaje := SQLERRM;
    END;
    INSERT INTO resultado_nc VALUES ('P07','Usar estado inválido','23514',codigo,mensaje);

    BEGIN
        DELETE FROM public.carpeta WHERE id=curso;
        GET DIAGNOSTICS filas = ROW_COUNT;
        codigo := CASE WHEN filas=1 THEN '00000' ELSE 'FILAS' END;
        mensaje := format('%s fila(s) afectada(s)', filas);
    EXCEPTION WHEN integrity_constraint_violation THEN
        codigo := SQLSTATE;
        mensaje := SQLERRM;
    END;
    INSERT INTO resultado_nc VALUES ('P08','Eliminar carpeta con una nota','23503',codigo,mensaje);

    BEGIN
        INSERT INTO public.imagen(id,nota_id,ruta,formato) VALUES (-901,lista,'   ','PNG');
        GET DIAGNOSTICS filas = ROW_COUNT;
        codigo := CASE WHEN filas=1 THEN '00000' ELSE 'FILAS' END;
        mensaje := format('%s fila(s) afectada(s)', filas);
    EXCEPTION WHEN integrity_constraint_violation THEN
        codigo := SQLSTATE;
        mensaje := SQLERRM;
    END;
    INSERT INTO resultado_nc VALUES ('P09','Insertar imagen sin ruta útil','23514',codigo,mensaje);
END
$pruebas$;
SELECT *, CASE WHEN esperado=obtenido THEN 'CUMPLE' ELSE 'REVISAR' END AS resultado
FROM resultado_nc ORDER BY caso;
ROLLBACK;