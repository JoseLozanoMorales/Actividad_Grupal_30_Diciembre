# NotaChévere · Base de datos

NotaChévere es un proyecto de aplicación Android para reunir apuntes personales y académicos en un solo lugar. Permitirá crear notas de texto y listas de verificación, organizarlas por carpetas y etiquetas, y buscarlas por título o contenido. Los usuarios podrán registrar y consultar notas sin conexión y sincronizarlas con el servidor al recuperar el acceso a Internet.

Este repositorio reúne el diseño, la implementación y las pruebas de la base de datos relacional en **PostgreSQL**. El punto de partida es el diagrama de clases de NotaChévere.

## Modelo de datos

- Cada nota pertenece a un usuario. El usuario también puede crear sus propias carpetas y etiquetas.
- Una nota puede estar en una sola carpeta o quedar sin clasificar. Puede tener varias etiquetas y cada etiqueta puede aplicarse a varias notas.
- Una nota puede incluir elementos de una lista, imágenes y recordatorios con fecha y hora.
- El modelo distingue entre archivar una nota y enviarla a la papelera, desde donde el usuario puede restaurarla.

Por ejemplo, un estudiante podrá guardar una lista de tareas en la carpeta «Bases de datos», asignarle las etiquetas «Proyecto» y «Entrega» y programar un recordatorio. Las etiquetas le permitirán encontrar la misma lista en distintos contextos sin duplicarla.

## Entregables

[Consultar el informe en PDF](09-Informe/NotaChevere-Informe.pdf) · [Abrir la versión editable](09-Informe/NotaChevere-Informe.docx)

| Etapa | Contenido |
| --- | --- |
| [Reglas de negocio](01-Reglas-de-Negocio/README.md) | 19 reglas y su distribución entre PostgreSQL y la aplicación. |
| [Diagramas UML](02-Diagramas-UML/README.md) | Casos de uso y clases. |
| [Modelo entidad-relación](03-Modelo-Entidad-Relacion/README.md) | Ocho entidades y nueve relaciones en Visual Paradigm Community Edition. |
| [Modelo físico](04-Modelo-Fisico/README.md) | Proyecto editable de ERD Tool y [justificación de la 3FN](04-Modelo-Fisico/Normalizacion-3FN.md). |
| [Diccionario de datos](05-Diccionario-de-Datos/README.md) | 34 atributos con tipos, longitudes, restricciones y descripciones. |
| [Scripts SQL](06-Scripts-SQL/README.md) | Creación de la base, esquema, restricciones, verificación y datos de prueba. |
| [Validación](07-Pruebas-de-Validacion/README.md) | Nueve casos satisfactorios, con tres operaciones aceptadas y seis rechazos previstos. |
| [Evidencias](08-Evidencias/README.md) | [20 capturas comentadas](08-Evidencias/Seleccion/README.md) y comprobaciones de la restauración. |

## Reproducir la práctica

En pgAdmin 4 con PostgreSQL 18, seguir el [orden de ejecución de los scripts](06-Scripts-SQL/README.md). Ejecutar el paso 00 desde `postgres` para crear una base nueva y los pasos 01 a 05 en `notachevere`. Los archivos 01 y 02 de la carpeta del modelo físico son copias de los mismos scripts. Ejecutar cada uno una sola vez.

## Equipo

**Facultad de Ciencias de la Computación** · Herramientas de Programación

- Jhinson Stalyn Aucatoma Celorio
- Jeremy Ruperto Gaibor Rodriguez
- Jose Alejandro Lozano Morales
- Andy Paúl Sánchez Pilaloa