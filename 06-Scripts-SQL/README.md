# NotaChévere · Implementación en PostgreSQL 18

[Modelo físico](../04-Modelo-Fisico/README.md) · [Diccionario de datos](../05-Diccionario-de-Datos/README.md) · [Reglas de negocio](../01-Reglas-de-Negocio/README.md)

## Orden de ejecución en pgAdmin 4

Usar una base de práctica vacía y una pestaña de Query Tool sin transacciones pendientes. Abrir cada archivo con **Open File** y ejecutar con **F5**. Comprobar la base seleccionada en la barra de conexión. Si una sentencia falla, revisar **Messages** antes de continuar.

| Paso | Base | Archivo | Resultado esperado |
| --- | --- | --- | --- |
| 00 | postgres | [Crear base](00-Crear-base.sql) | Crea notachevere. Ejecutar por separado con Auto-commit activo y permiso CREATEDB. |
| 01 | notachevere | [Esquema de ERD Tool](01-ERD.sql) | Crea ocho tablas en public, sus claves y los índices de apoyo. |
| 02 | notachevere | [Restricciones](02-Restricciones.sql) | Agrega seis CHECK, el índice único de correo y el índice por usuario y estado. |
| 03 | notachevere | [Verificar esquema](03-Verificar-esquema.sql) | Muestra una fila por tabla y un total del catálogo. |
| 04 | notachevere | [Datos de prueba](04-Datos-prueba.sql) | Guarda ejemplos en las ocho tablas y muestra tres notas de dos cuentas ficticias. |
| 05 | notachevere | [Pruebas](05-Pruebas.sql) | Evalúa nueve operaciones y revierte los cambios de la prueba. |

Después del paso 00, actualizar **Databases** y abrir una nueva pestaña de **Query Tool** sobre **notachevere**. Si la base ya existe, omitir el paso 00 y comprobar su contenido. Los pasos 01 y 02 son de instalación inicial. No repetirlos sobre un esquema ya creado. Los dos archivos son copias de los originales de 04-Modelo-Fisico.

## Cómo interpretar los resultados

El paso 03 debe mostrar 34 columnas, 7 identidades, 8 claves primarias, 9 claves foráneas, 6 CHECK, 1 restricción UNIQUE y 18 índices. El correo se protege con un índice único sobre lower(btrim(correo)), contabilizado entre los índices.

El paso 04 confirma sus cambios. Las cuentas contienen valores de demostración sin credenciales válidas y la ruta de imagen es ilustrativa. Si existe cualquiera de las dos cuentas, se omite la carga completa para evitar duplicados. Las pruebas requieren los ejemplos originales.

El paso 05 usa el identificador temporal -901. Para capturar la cuadrícula en pgAdmin, seleccionar desde BEGIN hasta el SELECT final incluido, ejecutar la selección y guardar **Data Output**. A continuación, ejecutar únicamente ROLLBACK en la misma pestaña. Si se ejecuta el archivo completo, la reversión se realiza al final y algunas vistas solo muestran el último comando.

| Casos | Operaciones | SQLSTATE esperado |
| --- | --- | --- |
| P01–P03 | Insertar, archivar y borrar físicamente una nota de ensayo sin dependencias | 00000 |
| P04 y P06 | Repetir un correo normalizado o una asignación de etiqueta | 23505 |
| P05 y P08 | Asignar una carpeta ajena o eliminar una carpeta referenciada | 23503 |
| P07 y P09 | Guardar un estado inválido o una imagen con ruta en blanco | 23514 |

El borrado físico de P03 prueba DELETE. En el uso normal, enviar una nota a la papelera cambia su estado a PAPELERA.

## Verificación realizada

Se ejecutó la secuencia con psql en una instancia temporal de PostgreSQL 18. Los nueve casos devolvieron CUMPLE. Tras la reversión y una segunda ejecución de la carga permanecieron las tres notas iniciales. La ejecución posterior en Query Tool quedó documentada en el [informe de pruebas](../07-Pruebas-de-Validacion/README.md) y las [capturas de pgAdmin](../08-Evidencias/README.md).