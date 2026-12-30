-- Complemento del SQL exportado por ERD Tool. Ejecutar una vez después de 01-ERD.sql.
BEGIN;
ALTER TABLE public.usuario
    ADD CONSTRAINT ck_usuario_correo CHECK (btrim(correo) <> ''),
    ADD CONSTRAINT ck_usuario_tema CHECK (tema IN ('CLARO', 'OSCURO')),
    ADD CONSTRAINT ck_usuario_rol CHECK (rol IN ('USUARIO', 'ADMINISTRADOR'));
ALTER TABLE public.nota
    ADD CONSTRAINT ck_nota_tipo CHECK (tipo IN ('TEXTO', 'LISTA')),
    ADD CONSTRAINT ck_nota_estado CHECK (estado IN ('ACTIVA', 'ARCHIVADA', 'PAPELERA'));
ALTER TABLE public.imagen
    ADD CONSTRAINT ck_imagen_datos CHECK (btrim(ruta) <> '' AND btrim(formato) <> '');
CREATE UNIQUE INDEX uq_usuario_correo ON public.usuario (lower(btrim(correo)));
CREATE INDEX ix_nota_usuario_estado ON public.nota (usuario_id, estado);
COMMIT;
