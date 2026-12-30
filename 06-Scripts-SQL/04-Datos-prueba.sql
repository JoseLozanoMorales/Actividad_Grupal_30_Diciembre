-- Solo en la base de práctica. Los datos ficticios quedan guardados.
BEGIN;
DO $carga$
DECLARE
    ana integer; leo integer; curso integer; parcial integer; repaso integer;
    lista integer; apunte integer;
BEGIN
    IF current_database() <> 'notachevere' THEN
        RAISE EXCEPTION 'Selecciona la base notachevere';
    END IF;
    IF EXISTS (SELECT FROM public.usuario WHERE lower(btrim(correo)) IN ('ana@example.test','leo@example.test')) THEN
        RAISE NOTICE 'Carga omitida. Ya existe al menos una cuenta de ejemplo. Comprueba los datos.';
        RETURN;
    END IF;
    INSERT INTO public.usuario(correo,clave_hash) VALUES ('ana@example.test','DEMO_SIN_ACCESO') RETURNING id INTO ana;
    INSERT INTO public.usuario(correo,clave_hash,tema) VALUES ('leo@example.test','DEMO_SIN_ACCESO','OSCURO') RETURNING id INTO leo;
    INSERT INTO public.carpeta(usuario_id,nombre) VALUES (ana,'Bases de datos') RETURNING id INTO curso;
    INSERT INTO public.etiqueta(usuario_id,nombre) VALUES (ana,'Parcial') RETURNING id INTO parcial;
    INSERT INTO public.etiqueta(usuario_id,nombre) VALUES (ana,'Repaso') RETURNING id INTO repaso;
    INSERT INTO public.nota(usuario_id,carpeta_id,titulo,tipo)
        VALUES (ana,curso,'Preparar el parcial','LISTA') RETURNING id INTO lista;
    INSERT INTO public.nota(usuario_id,titulo,contenido,tipo)
        VALUES (ana,'Dependencias funcionales','Revisar las claves candidatas','TEXTO') RETURNING id INTO apunte;
    INSERT INTO public.nota(usuario_id,titulo,tipo,estado) VALUES (leo,'Bibliografía','TEXTO','ARCHIVADA');
    INSERT INTO public.nota_etiqueta(nota_id,etiqueta_id) VALUES (lista,parcial),(lista,repaso),(apunte,repaso);
    INSERT INTO public.item_lista(nota_id,texto,completado) VALUES
        (lista,'Identificar claves primarias',true),(lista,'Justificar la 3FN',false);
    INSERT INTO public.imagen(nota_id,ruta,formato) VALUES (apunte,'ejemplo/diagrama.png','PNG');
    INSERT INTO public.recordatorio(nota_id,fecha_hora) VALUES (lista,CURRENT_TIMESTAMP + INTERVAL '1 day');
END
$carga$;
COMMIT;

SELECT u.correo, n.titulo, n.tipo, n.estado, c.nombre AS carpeta,
       string_agg(e.nombre, ', ' ORDER BY e.nombre) AS etiquetas
FROM public.nota n JOIN public.usuario u ON u.id=n.usuario_id
LEFT JOIN public.carpeta c ON c.id=n.carpeta_id
LEFT JOIN public.nota_etiqueta ne ON ne.nota_id=n.id
LEFT JOIN public.etiqueta e ON e.id=ne.etiqueta_id
WHERE u.correo IN ('ana@example.test','leo@example.test')
GROUP BY u.correo,n.id,c.nombre ORDER BY u.correo,n.id;