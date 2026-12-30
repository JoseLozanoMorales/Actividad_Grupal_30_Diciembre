# NotaChévere · Normalización hasta la tercera forma normal

[Modelo físico](README.md) · [Reglas de negocio](../01-Reglas-de-Negocio/README.md) · [Prueba reproducible](Verificar-3FN.sql)

## Resultado y alcance

El modelo de ocho tablas ya separa los datos de las cuentas, las notas y sus componentes. Se conservan las tablas de [ERD Tool](01-ERD.sql) y las [restricciones complementarias](02-Restricciones.sql). La justificación de 3FN usa las dependencias funcionales generales que se desprenden de las reglas RN01–RN19. La carpeta opcional de una nota requiere una precisión que se desarrolla en la sección de 3FN.

El análisis parte de un ejemplo didáctico para reconstruir las decisiones de diseño. Las tablas intermedias del ejemplo no son versiones anteriores de la base instalada.

## Punto de partida

Ana guarda la nota 20, «Repasar claves», en la carpeta «Bases de datos». Le asigna las etiquetas «Examen» y «Repaso». Su nota 21, «Preguntas», comparte la etiqueta «Examen» y no tiene carpeta. Leo tiene la nota 22, «Bibliografía», sin carpeta ni etiquetas.

Si una sola ficha almacenara el correo, el título, la carpeta, una lista de etiquetas y otra de recordatorios, cambiar el correo obligaría a corregir todas las fichas de Ana. Eliminar la última nota que usa una etiqueta podría borrar también la definición de esa etiqueta. Además, sería difícil registrar una carpeta antes de tener notas.

## 1FN · Un valor por atributo

Cada columna representa un solo valor del dominio elegido. El texto completo de una nota se trata como una unidad. Las etiquetas, las tareas, las imágenes y los avisos tienen existencia individual y se registran en filas separadas.

| Grupo repetitivo | Representación aplicada | Reglas |
| --- | --- | --- |
| Etiquetas de una nota | Una fila por par en nota_etiqueta | RN10 |
| Tareas de una lista | Una fila por tarea en item_lista, con su propio indicador completado | RN12–RN13 |
| Imágenes | Una fila por archivo en imagen | RN14 |
| Avisos | Una fila por fecha y estado en recordatorio | RN15–RN16 |

Separar los grupos evita multiplicar registros. Una nota con dos etiquetas y tres imágenes necesita dos asociaciones y tres filas de imagen. Una tabla que combinara ambas colecciones produciría seis combinaciones.

## 2FN · Dependencia de la clave completa

Consideremos una relación intermedia con clave (nota_id, etiqueta_id).

| nota_id | etiqueta_id | titulo | nombre_etiqueta |
| --- | --- | --- | --- |
| 20 | 30 | Repasar claves | Examen |
| 20 | 31 | Repasar claves | Repaso |
| 21 | 30 | Preguntas | Examen |

El título depende solo de nota_id y el nombre solo de etiqueta_id. Para eliminar ambas dependencias parciales, se guarda el título en nota, el nombre en etiqueta y únicamente los pares (20, 30), (20, 31) y (21, 30) en nota_etiqueta. Las uniones por las claves foráneas recuperan los datos de cada asociación. La nota 22 existe independientemente de esas filas.

La clave primaria de nota_etiqueta es el par completo. Ninguno de sus componentes identifica por sí solo una asociación. No hay atributos ajenos a esa clave. Las siete tablas restantes tienen claves candidatas simples bajo las reglas definidas. En carpeta, el par (id, usuario_id) es una superclave no mínima porque id ya es único.

## 3FN · Dependencias entre atributos

Para cada dependencia funcional no trivial X → A, X debe ser una superclave o A debe formar parte de alguna clave candidata. Una clave candidata identifica una fila de forma única y mínima. La flecha indica que un valor del lado izquierdo determina un único valor del lado derecho.

Si nota guardara el correo del autor, aparecería la cadena id de nota → usuario_id → correo. Un usuario puede escribir muchas notas y su correo no identifica una nota. Por eso el correo se conserva en usuario. El mismo criterio sitúa el nombre de la carpeta en carpeta y el nombre de cada etiqueta en etiqueta.

### Dependencias funcionales del diseño final

| Tabla | Determinante | Atributos determinados y justificación |
| --- | --- | --- |
| usuario | id | correo, clave_hash, activo, tema y rol. El correo obligatorio también identifica la cuenta por el índice único sobre su valor normalizado (RN01–RN03, RN19). |
| carpeta | id | usuario_id y nombre. Un usuario puede crear varias carpetas (RN08). |
| etiqueta | id | usuario_id y nombre. No se presupone que el nombre sea único (RN08). |
| nota | id | usuario_id, carpeta_id, titulo, contenido, tipo, estado y modificada_en. Tipo y estado no determinan el contenido (RN04–RN09, RN11). |
| nota_etiqueta | (nota_id, etiqueta_id) | No hay atributos adicionales. El par identifica una asociación (RN10). |
| item_lista | id | nota_id, texto y completado. El cumplimiento pertenece a cada tarea (RN12–RN13). |
| imagen | id | nota_id, ruta y formato. Las reglas no establecen que la ruta sea única ni que indique necesariamente el formato (RN14). |
| recordatorio | id | nota_id, fecha_hora y activo. Una nota admite varios avisos (RN15–RN16). |

La sincronización y los reintentos de RN17–RN18 son operaciones de la aplicación. No añaden dependencias entre las columnas del esquema analizado.

### Caso especial de RN09 · Carpeta opcional

El propietario de la nota es obligatorio, incluso cuando no hay carpeta. En las notas clasificadas se cumple la dependencia condicional carpeta_id → usuario_id, porque una carpeta pertenece a una sola cuenta. En las notas sin carpeta no existe un identificador de carpeta del cual derivar el propietario. La clave foránea compuesta garantiza que las dos cuentas coincidan al clasificar la nota.

Para aplicar el criterio relacional clásico sin depender del tratamiento de los nulos, la prueba separa lógicamente dos relaciones.

- **NotaBase** contiene id, usuario_id y los demás atributos de nota salvo carpeta_id. Su clave es id.
- **Ubicación** contiene nota_id como clave y carpeta_id obligatorio. Solo existe una fila cuando la nota está clasificada.

En ambas relaciones los determinantes generales son claves. Una unión externa izquierda desde NotaBase recupera también las notas sin ubicación. Una unión interna las excluiría. En la base física se mantiene la referencia opcional dentro de nota para que PostgreSQL compruebe RN09 mediante la clave foránea compuesta. La separación anterior es una demostración lógica. No se creó una novena tabla permanente.

**Conclusión.** El diseño lógico satisface 3FN para las dependencias identificadas. La representación física de ocho tablas conserva la dependencia condicional de las notas clasificadas y la protege mediante integridad referencial. Si se exigiera aplicar 3FN por separado al subconjunto de notas clasificadas, habría que materializar la separación y añadir un control de propietario común.

## Comprobación en PostgreSQL 18

Se ejecutó [Verificar-3FN.sql](Verificar-3FN.sql) tras los dos scripts del modelo físico en una instancia temporal. El archivo utiliza tablas temporales y termina con ROLLBACK. Para repetir la prueba en pgAdmin 4, abrir el archivo completo en Query Tool sobre una base con el esquema creado y ejecutarlo en una sola sesión.

| Operación | Resultado observado |
| --- | --- |
| Reconstruir las notas desde NotaBase y Ubicación | Las tres notas coincidieron con las originales. La comparación con EXCEPT ALL en ambos sentidos no encontró diferencias. |
| Repetir el par (20, 30) | La clave primaria rechazó la asociación duplicada. |
| Asignar la carpeta 10 de Ana a la nota 22 de Leo | La clave foránea compuesta rechazó el cambio. |
| Renombrar la etiqueta 30 de «Examen» a «Parcial» | Una actualización se reflejó en las notas 20 y 21. La nota 22 siguió disponible sin etiquetas. |

Las pruebas ilustran la conservación de datos y las restricciones. La justificación de las formas normales se basa en las dependencias funcionales, no en el número de registros probados.
