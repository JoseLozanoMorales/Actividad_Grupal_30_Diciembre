# NotaChévere · Validación de la base de datos

**9 de 9 casos satisfactorios** en PostgreSQL 18, tanto en la base original de práctica como en la copia restaurada.

Se ejecutó [05-Pruebas.sql](../06-Scripts-SQL/05-Pruebas.sql) en Query Tool, tras cargar los [registros ficticios](../06-Scripts-SQL/04-Datos-prueba.sql). Cada operación compara el código SQLSTATE esperado con el obtenido. El código 00000 exige además que la operación afecte a una fila. Los rechazos previstos confirman que las restricciones actuaron correctamente.

| Caso | Operación | Resultado esperado | Resultado observado | Evidencia |
| --- | --- | --- | --- | --- |
| P01 | Insertar la nota de ensayo sin carpeta | Aceptar, 00000 | Una fila insertada, 00000 | [P01](../08-Evidencias/Seleccion/20-Pruebas.png) |
| P02 | Archivar la nota activa | Actualizar, 00000 | Una fila actualizada, 00000 | [P02](../08-Evidencias/Seleccion/20-Pruebas.png) |
| P03 | Borrar la nota de ensayo sin dependencias | Eliminar, 00000 | Una fila eliminada, 00000 | [P03](../08-Evidencias/Seleccion/20-Pruebas.png) |
| P04 | Repetir el correo de Ana con mayúsculas y espacios | Rechazar duplicado, 23505 | uq_usuario_correo, 23505 | [P04](../08-Evidencias/Seleccion/20-Pruebas.png) |
| P05 | Mover la nota de Leo a la carpeta de Ana | Rechazar propietario distinto, 23503 | nota_carpeta_id_usuario_id_fkey, 23503 | [P05](../08-Evidencias/Seleccion/20-Pruebas.png) |
| P06 | Asignar por segunda vez la etiqueta Parcial a la lista | Rechazar el par duplicado, 23505 | nota_etiqueta_pkey, 23505 | [P06](../08-Evidencias/Seleccion/20-Pruebas.png) |
| P07 | Cambiar el estado a INVALIDO | Rechazar valor fuera del dominio, 23514 | ck_nota_estado, 23514 | [P07](../08-Evidencias/Seleccion/20-Pruebas.png) |
| P08 | Eliminar la carpeta que contiene la lista | Impedir una referencia huérfana, 23503 | nota_carpeta_id_usuario_id_fkey, 23503 | [P08](../08-Evidencias/Seleccion/20-Pruebas.png) |
| P09 | Insertar una imagen cuya ruta solo contiene espacios | Rechazar ruta vacía, 23514 | ck_imagen_datos, 23514 | [P09](../08-Evidencias/Seleccion/20-Pruebas.png) |

## Interpretación

P05 y P08 prueban la integridad referencial en ambos sentidos. La base impide asignar una carpeta ajena y eliminar una carpeta que otra fila todavía utiliza. P03 comprueba DELETE sobre una fila desechable. El flujo habitual de la aplicación conserva la nota en papelera.

La consulta de [resultados](../08-Evidencias/06-Resumen.png) se ejecutó antes de ROLLBACK para conservar la cuadrícula visible. Después de [revertir los cambios](../08-Evidencias/07-Reversion.png) quedaron dos usuarios, una carpeta, dos etiquetas, tres notas, tres asociaciones, dos tareas, una imagen y un recordatorio. No se probaron aquí los permisos de la API ni la sincronización del móvil.

## Recuperación del respaldo

Se generó NotaChevere-Practica.backup con pg_dump en formato personalizado. Se restauró en la base vacía nc_restaurada mediante pg_restore con --no-owner y --no-acl. Se verificaron [los 15 registros](../08-Evidencias/08-Restauracion.png) y el catálogo. Para [repetir las pruebas](../08-Evidencias/09-Revalidacion.png) se adaptó únicamente el nombre de la base en la comprobación inicial del script. Los nueve casos volvieron a pasar. El respaldo se conserva fuera del repositorio.