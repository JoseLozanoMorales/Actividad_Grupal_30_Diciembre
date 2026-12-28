# NotaChévere · Base de datos

NotaChévere es un proyecto de aplicación Android para reunir apuntes personales y académicos en un solo lugar. Permitirá crear notas de texto y listas de verificación, organizarlas por carpetas y etiquetas, y buscarlas por título o contenido. Los usuarios podrán registrar y consultar notas sin conexión y sincronizarlas con el servidor al recuperar el acceso a Internet.

Este repositorio reunirá el diseño, la implementación y las pruebas de la base de datos relacional en **PostgreSQL**. El punto de partida es el diagrama de clases de NotaChévere.

## Modelo de datos inicial

- Cada nota pertenece a un usuario. El usuario también puede crear sus propias carpetas y etiquetas.
- Una nota puede estar en una sola carpeta o quedar sin clasificar. Puede tener varias etiquetas y cada etiqueta puede aplicarse a varias notas.
- Una nota puede incluir elementos de una lista, imágenes y recordatorios con fecha y hora.
- El modelo distingue entre archivar una nota y enviarla a la papelera, desde donde el usuario puede restaurarla.

Por ejemplo, un estudiante podrá guardar una lista de tareas en la carpeta «Bases de datos», asignarle las etiquetas «Proyecto» y «Entrega» y programar un recordatorio. Las etiquetas le permitirán encontrar la misma lista en distintos contextos sin duplicarla.

## Entregables previstos

| Etapa | Contenido |
| --- | --- |
| Reglas de negocio | Al menos diez reglas con identificador, descripción, entidades y atributos implicados. Para cada regla se indicará si la aplica la base de datos o la aplicación. |
| Diseño | Diagramas UML actualizados si hay cambios, modelo entidad-relación en Visual Paradigm Community Edition y modelo físico en ERD Tool de pgAdmin 4. |
| Normalización | Justificación de la tercera forma normal (3FN) y diccionario de datos con tipos, longitudes y restricciones. |
| Implementación | Script SQL generado con ERD Tool para crear las tablas, claves y restricciones en PostgreSQL, junto con datos de prueba. |
| Validación | Al menos cinco pruebas con operaciones válidas e inválidas, resultados esperados y obtenidos, y evidencias. Se incluirán inserciones, actualizaciones, eliminaciones y comprobaciones de integridad referencial. |

## Equipo

**Facultad de Ciencias de la Computación** · Herramientas de Programación

- Jhinson Stalyn Aucatoma Celorio
- Jeremy Ruperto Gaibor Rodriguez
- Jose Alejandro Lozano Morales
- Andy Paúl Sánchez Pilaloa