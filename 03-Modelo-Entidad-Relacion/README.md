# NotaChévere · Modelo entidad-relación

[Reglas de negocio](../01-Reglas-de-Negocio/README.md) · [Modelo UML](../02-Diagramas-UML/README.md) · [Esquema SQL](NotaChevere.sql) · [Fuente PlantUML](NotaChevere.puml)

El modelo organiza las notas por cuenta. Cada usuario puede clasificar una nota en una carpeta y asignarle varias etiquetas sin duplicar su contenido.

[Proyecto editable en Visual Paradigm Community Edition 18.1](NotaChevere.vpp) · [Imagen original](NotaChevere-VP.png)

![Modelo de ocho entidades y nueve relaciones](NotaChevere-VP.png)

El diagrama lógico se generó con la API de Visual Paradigm y se exportó desde el proyecto guardado. Muestra 34 atributos. Las llaves indican las claves primarias y la marca N identifica los tres atributos opcionales de nota. Los tipos genéricos internos del editor se omiten en la vista lógica. Para los tipos exactos de PostgreSQL y la referencia compuesta de carpeta y usuario, consultar el [modelo físico](../04-Modelo-Fisico/README.md) y el [diccionario](../05-Diccionario-de-Datos/README.md).

## Relaciones y cardinalidades

Cada fila se lee de izquierda a derecha. La última columna indica cuántos registros de origen corresponden a cada registro de destino.

| Origen | Destino | Destinos por origen | Orígenes por destino |
| --- | --- | --- | --- |
| usuario | carpeta | 0..N | 1 |
| usuario | etiqueta | 0..N | 1 |
| usuario | nota | 0..N | 1 |
| carpeta | nota | 0..N | 0..1 |
| nota | nota_etiqueta | 0..N | 1 |
| etiqueta | nota_etiqueta | 0..N | 1 |
| nota | item_lista | 0..N | 1 |
| nota | imagen | 0..N | 1 |
| nota | recordatorio | 0..N | 1 |

## Decisiones de diseño

- **RN01–RN03 y RN19.** El atributo rol de usuario representa la especialización Administrador del UML. Se propone una cuenta activa con rol USUARIO y tema CLARO por defecto. El índice único compara correos sin espacios exteriores ni diferencias de mayúsculas.
- **RN04–RN07 y RN11.** Cada nota tiene propietario, tipo y estado. El título y el contenido se dejan opcionales para admitir listas. La aplicación controla los permisos, filtra las búsquedas y cambia el estado sin borrar los componentes al enviar la nota a la papelera.
- **RN08–RN09.** La clave foránea (carpeta_id, usuario_id) de nota referencia el par único (id, usuario_id) de carpeta. Solo carpeta_id admite nulos. Una nota puede quedar sin carpeta y siempre conserva su propietario.
- **RN10.** Nota y etiqueta tienen una relación N a M. La clave primaria de nota_etiqueta combina nota_id y etiqueta_id para evitar duplicados. La API debe comprobar que ambos recursos pertenezcan al usuario autenticado.
- **RN12–RN16.** Cada elemento, imagen y recordatorio tiene un identificador propio y pertenece a una nota. La aplicación permite elementos solo en listas y programa avisos solo para recordatorios activos.
- **RN17–RN18.** ServicioSincronizacion coordina el almacenamiento local y los reintentos. La fecha modificada_en no sustituye la cola local de cambios pendientes. El modelo físico usa columnas de identidad para generar los identificadores.

## Archivos de referencia

Para editar el diagrama, abrir NotaChevere.vpp en Visual Paradigm y elegir NotaChévere en el navegador de diagramas. Se conserva la [versión previa en PlantUML](NotaChevere.svg) para consulta. Para implementar la base se utilizan los [scripts de la Parte 3](../06-Scripts-SQL/README.md).

