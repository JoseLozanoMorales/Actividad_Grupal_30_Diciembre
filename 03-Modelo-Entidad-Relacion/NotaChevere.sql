-- NotaChévere | DDL de intercambio para PostgreSQL. Diseño preliminar.

CREATE TABLE usuario (
    id INTEGER NOT NULL,
    correo TEXT NOT NULL,
    clave_hash TEXT NOT NULL,
    activo BOOLEAN DEFAULT TRUE NOT NULL,
    tema VARCHAR(6) DEFAULT 'CLARO' NOT NULL,
    rol VARCHAR(15) DEFAULT 'USUARIO' NOT NULL,
    PRIMARY KEY (id),
    CHECK (trim(correo) <> ''),
    CHECK (tema IN ('CLARO','OSCURO')),
    CHECK (rol IN ('USUARIO','ADMINISTRADOR'))
);

CREATE TABLE carpeta (
    id INTEGER NOT NULL,
    usuario_id INTEGER NOT NULL,
    nombre TEXT NOT NULL,
    PRIMARY KEY (id),
    UNIQUE (id, usuario_id),
    FOREIGN KEY (usuario_id) REFERENCES usuario (id)
);

CREATE TABLE etiqueta (
    id INTEGER NOT NULL,
    usuario_id INTEGER NOT NULL,
    nombre TEXT NOT NULL,
    PRIMARY KEY (id),
    FOREIGN KEY (usuario_id) REFERENCES usuario (id)
);

CREATE TABLE nota (
    id INTEGER NOT NULL,
    usuario_id INTEGER NOT NULL,
    carpeta_id INTEGER,
    titulo TEXT,
    contenido TEXT,
    tipo VARCHAR(5) NOT NULL,
    estado VARCHAR(10) DEFAULT 'ACTIVA' NOT NULL,
    modificada_en TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    PRIMARY KEY (id),
    CHECK (tipo IN ('TEXTO','LISTA')),
    CHECK (estado IN ('ACTIVA','ARCHIVADA','PAPELERA')),
    FOREIGN KEY (usuario_id) REFERENCES usuario (id),
    FOREIGN KEY (carpeta_id, usuario_id) REFERENCES carpeta (id, usuario_id)
);

CREATE TABLE nota_etiqueta (
    nota_id INTEGER NOT NULL,
    etiqueta_id INTEGER NOT NULL,
    PRIMARY KEY (nota_id, etiqueta_id),
    FOREIGN KEY (nota_id) REFERENCES nota (id),
    FOREIGN KEY (etiqueta_id) REFERENCES etiqueta (id)
);

CREATE TABLE item_lista (
    id INTEGER NOT NULL,
    nota_id INTEGER NOT NULL,
    texto TEXT NOT NULL,
    completado BOOLEAN DEFAULT FALSE NOT NULL,
    PRIMARY KEY (id),
    FOREIGN KEY (nota_id) REFERENCES nota (id)
);

CREATE TABLE imagen (
    id INTEGER NOT NULL,
    nota_id INTEGER NOT NULL,
    ruta TEXT NOT NULL,
    formato TEXT NOT NULL,
    PRIMARY KEY (id),
    CHECK (trim(ruta) <> '' AND trim(formato) <> ''),
    FOREIGN KEY (nota_id) REFERENCES nota (id)
);

CREATE TABLE recordatorio (
    id INTEGER NOT NULL,
    nota_id INTEGER NOT NULL,
    fecha_hora TIMESTAMP WITH TIME ZONE NOT NULL,
    activo BOOLEAN DEFAULT TRUE NOT NULL,
    PRIMARY KEY (id),
    FOREIGN KEY (nota_id) REFERENCES nota (id)
);

CREATE UNIQUE INDEX uq_usuario_correo ON usuario (lower(btrim(correo)));
