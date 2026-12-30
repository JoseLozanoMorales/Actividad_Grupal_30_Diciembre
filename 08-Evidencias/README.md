# NotaChévere · Evidencias de la práctica

[20 capturas comentadas del informe](Seleccion/README.md) · [PDF](../09-Informe/NotaChevere-Informe.pdf)

Las figuras 5 a 24 documentan el diseño, la implementación y las pruebas. La figura 20 reúne los nueve casos de validación. Las figuras 25 y 26 corresponden a la recuperación del respaldo y su comprobación.

## Ejecución inicial y restauración

[Scripts SQL](../06-Scripts-SQL/README.md) · [Informe de validación](../07-Pruebas-de-Validacion/README.md)

Capturas de Query Tool en pgAdmin 4 con PostgreSQL 18. La instancia de práctica utilizó exclusivamente datos ficticios. Los pasos 00 a 05 corresponden a los scripts del mismo número. Las capturas 06 a 09 muestran las comprobaciones adicionales.

## 00 · Creación de la base

Creación de la base desde postgres con CREATE DATABASE.

![Creación de la base desde postgres con CREATE DATABASE](00-Creacion.png)

## 01 · Estructura

Ejecución del esquema generado por ERD Tool en notachevere.

![Ejecución del esquema generado por ERD Tool en notachevere](01-Estructura.png)

## 02 · Restricciones

Confirmación de los seis controles CHECK y los dos índices complementarios.

![Confirmación de los seis controles CHECK y los dos índices complementarios](02-Restricciones.png)

## 03 · Catálogo

Consulta al catálogo de PostgreSQL. La fila TOTAL muestra 34 columnas, 7 identidades, 8 claves primarias, 9 foráneas, 6 CHECK, una restricción UNIQUE y 18 índices.

![Consulta al catálogo de PostgreSQL](03-Catalogo.png)

## 04 · Datos de ejemplo

Consulta de tres notas de ejemplo. Dos pertenecen a Ana y una a Leo. La lista de Ana reúne dos etiquetas.

![Consulta de tres notas de ejemplo](04-Datos.png)

## 05 · Pruebas

Resultados de las nueve operaciones, incluidos los mensajes de las restricciones que rechazaron datos inválidos.

![Resultados de las nueve operaciones, incluidos los mensajes de las restricciones que rechazaron datos inválidos](05-Pruebas.png)

## 06 · Resumen

Comparación de los códigos esperados y obtenidos antes de revertir las pruebas.

![Comparación de los códigos esperados y obtenidos antes de revertir las pruebas](06-Resumen.png)

## 07 · Reversión

Recuento tras ROLLBACK. Permanecen 15 registros distribuidos entre las ocho tablas.

![Recuento tras ROLLBACK](07-Reversion.png)

## 08 · Restauración

Recuento en nc_restaurada después de recuperar el respaldo. Cada tabla conserva la misma cantidad de filas.

![Recuento en nc_restaurada después de recuperar el respaldo](08-Restauracion.png)

## 09 · Revalidación

Segunda ejecución de los nueve casos sobre la copia restaurada. Todos devolvieron CUMPLE.

![Segunda ejecución de los nueve casos sobre la copia restaurada](09-Revalidacion.png)