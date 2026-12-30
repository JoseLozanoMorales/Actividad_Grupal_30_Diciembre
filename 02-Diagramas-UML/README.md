# NotaChévere · Diagramas UML

[Proyecto](../README.md) · [Procesos y reglas de negocio](../01-Reglas-de-Negocio/README.md)

La revisión parte de los casos de uso y las clases de *NotaChévere Info Inicial.pdf* (pp. 13–16, 24–26, 45–46 y 73). Los archivos PlantUML son editables. Los SVG permiten consultar los diagramas sin instalar herramientas.

## Casos de uso

[Ver a tamaño completo](Casos-de-uso.svg) · [Editar en PlantUML](Casos-de-uso.puml)

Se mantienen los tres actores y los 19 casos de uso. El administrador hereda las funciones del usuario. Gestionar recordatorios abarca programar, reprogramar y cancelar. La sincronización se inicia automáticamente cuando vuelve la conexión.

![Casos de uso de NotaChévere](Casos-de-uso.svg)

## Clases

[Ver a tamaño completo](Clases.svg) · [Editar en PlantUML](Clases.puml)

Se conservan las nueve clases y sus once relaciones. Se añaden tres enumeraciones para delimitar los valores de tipo de nota, estado y tema. Las composiciones indican que cada elemento, imagen o recordatorio pertenece a una sola nota.

![Clases y multiplicidades de NotaChévere](Clases.svg)

## Correspondencia con las reglas

| Reglas | Decisión de modelado |
| --- | --- |
| RN01–RN03 | Usuario tiene un correo único tras normalizarlo. La API comprueba credenciales y cuenta activa, valida la recuperación y reserva la gestión de cuentas a Administrador. |
| RN04–RN07 | Cada nota tiene un propietario. Eliminar cambia el estado a PAPELERA y conserva sus componentes. Restaurar exige PAPELERA y devuelve la nota a ACTIVA. |
| RN08–RN10 | Cada nota admite cero o una carpeta y múltiples etiquetas sin duplicados. La carpeta y las etiquetas deben pertenecer al propietario de la nota. La tabla intermedia corresponde al diseño relacional. |
| RN11 | buscarNotas limita las coincidencias por título o contenido a las notas del usuario. |
| RN12–RN14 | Solo LISTA admite elementos, inicialmente pendientes. Cada imagen requiere ruta y formato. |
| RN15–RN16 | Una nota admite varios recordatorios. Solo los activos generan avisos. Reprogramar sustituye el aviso previo y cancelar lo desactiva. |
| RN17–RN18 | ServicioSincronizacion conserva los cambios locales por cuenta hasta que el servidor los confirma. Sus dependencias representan operaciones, no claves foráneas. |
| RN19 | El atributo tema de Usuario admite CLARO u OSCURO. |

## Regenerar las vistas

Con Java y PlantUML instalados, ejecutar desde esta carpeta y ajustar la ruta al archivo JAR si corresponde. Se utilizó PlantUML 1.2025.4.

~~~sh
java -jar plantuml.jar -charset UTF-8 -tsvg Casos-de-uso.puml Clases.puml
~~~