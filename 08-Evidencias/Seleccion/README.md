# NotaChévere · Evidencias de la práctica

[Informe en PDF](../../09-Informe/NotaChevere-Informe.pdf) · [Resultados por caso](../../07-Pruebas-de-Validacion/README.md)

## 8. Modelo de datos en Visual Paradigm

### Figura 5 · Captura 063

Una nota admite cero o más asignaciones de etiquetas. Cada asignación identifica una sola nota.

![Cardinalidad](05-Cardinalidad.png)

### Figura 6 · Captura 067

La tabla nota_etiqueta enlaza las dos entidades. Su clave primaria combina nota_id y etiqueta_id para impedir que se repita una asociación.

![Tabla-intermedia](06-Tabla-intermedia.png)

## 8.1. Propiedad de las carpetas

### Figura 7 · Captura 075

En carpeta se definió una restricción de unicidad sobre el par (id, usuario_id). Un usuario puede tener varias carpetas.

![Unicidad](07-Unicidad.png)

### Figura 8 · Captura 078

La referencia compuesta compara el identificador de la carpeta y el del propietario. Si la nota tiene carpeta, ambas deben pertenecer al mismo usuario.

![Correspondencia](08-Correspondencia.png)

## 8.2. Claves del modelo físico en pgAdmin 4

### Figura 9 · Captura 089

En ERD Tool, la clave foránea de nota enlaza carpeta_id con id y usuario_id con usuario_id. La referencia separada a usuario mantiene la propiedad incluso sin carpeta.

![Referencia](09-Referencia.png)

### Figura 10 · Captura 091

En nota_etiqueta, las columnas nota_id y etiqueta_id forman una única clave primaria. Cada columna también referencia su tabla de origen.

![Clave-compuesta](10-Clave-compuesta.png)

## 8.3. Del modelo físico al script SQL

### Figura 11 · Captura 093

La opción Generate SQL de ERD Tool genera el script a partir del diagrama abierto.

![Generar-SQL](11-Generar-SQL.png)

### Figura 12 · Captura 094

El script define las tablas del esquema public, sus identificadores y sus restricciones. La tabla carpeta conserva la unicidad del par que identifica al propietario.

![Definicion-tablas](12-Definicion-tablas.png)

## 8.4. Creación de la base y del esquema

### Figura 13 · Captura 100

PostgreSQL confirmó la creación de notachevere con codificación UTF8. La instalación del esquema se realizó en una nueva conexión a esa base.

![Crear-base](13-Crear-base.png)

### Figura 14 · Captura 106

Query Tool completó la ejecución de 01-ERD.sql. CREATE INDEX corresponde a la última instrucción del archivo.

![Ejecutar-esquema](14-Ejecutar-esquema.png)

## 8.5. Restricciones e índices

### Figura 15 · Captura 110

El complemento 02-Restricciones.sql añadió seis controles CHECK y dos índices. COMMIT confirmó la transacción.

![Restricciones](15-Restricciones.png)

### Figura 16 · Captura 111

Después de aplicar el complemento, el catálogo de usuario muestra la clave primaria y los controles del correo, el rol y el tema.

![Controles-usuario](16-Controles-usuario.png)

### Figura 17 · Captura 112

El índice uq_usuario_correo compara los correos en minúsculas y sin espacios exteriores. La prueba P04 verifica el rechazo de un duplicado.

![Correo-unico](17-Correo-unico.png)

## 8.6. Verificación del catálogo

### Figura 18 · Captura 115

La consulta a los catálogos de PostgreSQL identificó ocho tablas, 34 columnas, siete identidades, ocho claves primarias y nueve foráneas. También confirmó seis controles CHECK, una restricción UNIQUE y 18 índices. El índice único del correo se contabiliza entre los índices.

![Catalogo](18-Catalogo.png)

## 8.7. Carga de datos de prueba

### Figura 19 · Captura 119

La consulta relacionó las notas de dos cuentas ficticias con sus carpetas y etiquetas. La lista de Ana tiene dos etiquetas. La nota de texto de Ana carece de carpeta y la de Leo está archivada. Las uniones externas conservan las notas sin asociaciones.

![Datos](19-Datos.png)

## 8.8. Validación de las operaciones

### Figura 20 · Captura 123

Los códigos obtenidos coinciden con los esperados en los nueve casos. P01 a P03 afectan una fila cada uno. P04 a P09 confirman el rechazo de operaciones que incumplen restricciones.

![Pruebas](20-Pruebas.png)

### Figura 21 · Captura 124

ROLLBACK revirtió las operaciones de ensayo de 05-Pruebas.sql y conservó los datos de ejemplo cargados previamente.

![Reversion](21-Reversion.png)

## 8.9. Comprobación de la reconstrucción

### Figura 22 · Captura 128

Las tres notas producen cuatro filas porque la nota 20 tiene dos etiquetas. El cambio a Parcial aparece en las notas 20 y 21. La nota 22 se conserva sin carpeta ni etiqueta.

![Reconstruccion](22-Reconstruccion.png)

### Figura 23 · Captura 129

PostgreSQL rechazó la asociación repetida y la carpeta de otro usuario. Estas pruebas ilustran la integridad del diseño. La justificación de la 3FN se basa en las dependencias funcionales de la sección 6.

![Rechazos](23-Rechazos.png)

### Figura 24 · Captura 130

La reversión final eliminó las estructuras temporales de Verificar-3FN.sql sin modificar las tablas de la aplicación.

![Fin-verificacion](24-Fin-verificacion.png)
