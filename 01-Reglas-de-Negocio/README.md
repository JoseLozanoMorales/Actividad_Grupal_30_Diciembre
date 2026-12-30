# NotaChévere · Procesos y reglas de negocio

[Volver al proyecto](../README.md)

**Parte 1 · Herramientas de Programación**

NotaChévere permite reunir apuntes personales y académicos en Android, encontrarlos por su contenido y consultarlos sin conexión. Este documento describe qué puede hacer cada actor y qué condiciones deben cumplirse para conservar la integridad de sus datos.

## Procesos de negocio

| ID | Proceso y actor | Flujo y resultado | Reglas |
| --- | --- | --- | --- |
| P01 | Acceso · Visitante | Registra una cuenta, inicia sesión o solicita recuperar su contraseña. Tras validar su identidad, accede a su cuenta. | RN01–RN02 |
| P02 | Administración · Administrador | Consulta las cuentas, selecciona una y activa o desactiva su acceso. | RN03 |
| P03 | Gestión de notas · Usuario | Crea una nota de texto o una lista, edita su contenido y puede archivarla, enviarla a la papelera o restaurarla. | RN04–RN07 |
| P04 | Organización · Usuario | Crea carpetas y etiquetas, mueve una nota a una carpeta y le asigna etiquetas para clasificarla. | RN08–RN10 |
| P05 | Búsqueda · Usuario | Introduce una palabra o frase y obtiene sus notas coincidentes por título o contenido. | RN11 |
| P06 | Listas e imágenes · Usuario | Agrega tareas a una lista, cambia su estado de cumplimiento o adjunta imágenes a una nota. | RN12–RN14 |
| P07 | Recordatorios · Usuario | Programa, reprograma o cancela un aviso asociado a una nota. | RN15–RN16 |
| P08 | Trabajo sin conexión · Usuario y aplicación | El usuario registra y consulta notas en el móvil. Al recuperar la conexión, la aplicación envía los cambios pendientes al servidor. | RN17–RN18 |
| P09 | Personalización · Usuario | Selecciona el tema claro u oscuro y conserva su preferencia. | RN19 |

## Catálogo de reglas

La columna de implementación indica dónde se propone aplicar cada control. **BD** corresponde a restricciones de PostgreSQL. **Aplicación** incluye el cliente Android y la API. Las reglas **mixtas** requieren ambos niveles. Los nombres de claves foráneas y de la tabla intermedia son propuestas para el diseño relacional.

### P01 y P02 · Cuentas y acceso

| ID | Regla | Entidades, atributos y relaciones | Implementación |
| --- | --- | --- | --- |
| RN01 | Cada cuenta debe tener un correo único. Dos registros que solo difieran en mayúsculas o espacios exteriores se consideran iguales. | Usuario(id, correo). El correo identifica una cuenta. | **BD** · Correo obligatorio y no vacío. Índice único sobre `lower(btrim(correo))`. |
| RN02 | Solo una cuenta activa con credenciales válidas puede iniciar sesión. Para cambiar la contraseña por recuperación, el solicitante debe acreditar el control del correo registrado. | Usuario(correo, claveHash, activo). El visitante solicita acceso a una cuenta. | **Aplicación** · La API comprueba el estado y las credenciales, valida la recuperación y actualiza el hash. |
| RN03 | Solo un administrador puede consultar el listado de cuentas y cambiar su estado de acceso. | Administrador hereda de Usuario. El administrador actúa sobre Usuario(id, activo). | **Aplicación** · La API verifica el rol antes de listar cuentas o actualizar el estado. |

### P03 · Propiedad y ciclo de vida de las notas

| ID | Regla | Entidades, atributos y relaciones | Implementación |
| --- | --- | --- | --- |
| RN04 | Cada nota pertenece a un único usuario. Solo su propietario puede consultarla o modificarla. | Usuario(id) 1 a 0..* Nota(id, usuario_id). | **Mixta** · BD exige una referencia obligatoria a Usuario. La API compara el propietario con la identidad autenticada en cada operación. |
| RN05 | Toda nota debe ser de texto o de lista y tener un estado válido. | Nota(tipo, estado). Cada nota tiene un tipo y un estado. | **BD** · `NOT NULL` y `CHECK` para tipo en TEXTO o LISTA y estado en ACTIVA, ARCHIVADA o PAPELERA. |
| RN06 | Archivar conserva la nota fuera de la vista principal. Eliminar la envía a la papelera y conserva sus elementos, imágenes y recordatorios. | Nota(id, estado) y sus composiciones con ItemLista, Imagen y Recordatorio mediante nota_id. | **Aplicación** · Actualizar el estado sin borrar la fila ni sus relaciones. La vista principal muestra las notas activas. |
| RN07 | Solo se puede restaurar una nota que esté en la papelera. Al restaurarla vuelve a la vista principal. | Usuario(id) propietario de Nota(usuario_id, estado). | **Aplicación** · Actualizar a ACTIVA solo si coinciden propietario, nota y estado PAPELERA. Si no hay coincidencia, rechazar la operación. |

### P04 y P05 · Organización y búsqueda

| ID | Regla | Entidades, atributos y relaciones | Implementación |
| --- | --- | --- | --- |
| RN08 | Cada carpeta y cada etiqueta pertenecen a un único usuario. Un usuario puede tener varias o ninguna. | Usuario(id) 1 a 0..* Carpeta(id, usuario_id, nombre) y 1 a 0..* Etiqueta(id, usuario_id, nombre). | **BD** · Claves foráneas obligatorias hacia Usuario en ambas tablas. |
| RN09 | Una nota puede estar sin carpeta o en una sola carpeta de su propietario. Moverla reemplaza la asignación anterior. | Carpeta(id, usuario_id) 1 a 0..* Nota(carpeta_id, usuario_id). La referencia desde Nota es opcional. | **BD** · Una columna carpeta_id anulable y una clave foránea compuesta (carpeta_id, usuario_id) hacia el par único (id, usuario_id) de Carpeta. |
| RN10 | Una nota admite varias etiquetas del mismo propietario. Una etiqueta puede clasificar varias notas, sin repetir la misma asignación. | Nota(id, usuario_id) N a M Etiqueta(id, usuario_id) mediante NotaEtiqueta(nota_id, etiqueta_id). | **Mixta** · BD exige ambas claves foráneas y una clave primaria sobre el par. La API verifica que ambos recursos pertenezcan al usuario autenticado. |
| RN11 | La búsqueda por título o contenido solo devuelve coincidencias entre las notas del usuario que consulta. | Usuario(id) posee Nota(usuario_id, titulo, contenido). | **Aplicación** · Aplicar el filtro de propietario a ambas alternativas de búsqueda, tanto localmente como en la API. |

### P06 y P07 · Contenido y avisos

| ID | Regla | Entidades, atributos y relaciones | Implementación |
| --- | --- | --- | --- |
| RN12 | Cada elemento pertenece a una sola nota de tipo LISTA. Una nota de texto no admite elementos de verificación. | Nota(id, tipo) 1 a 0..* ItemLista(nota_id, texto). | **Mixta** · BD exige una nota existente. La aplicación verifica el tipo al agregar elementos e impide cambiar a TEXTO mientras queden elementos. |
| RN13 | Cada elemento de una lista debe indicar si está completado o pendiente. | ItemLista(nota_id, completado) depende de Nota(id). | **BD** · `completado BOOLEAN NOT NULL DEFAULT FALSE`. |
| RN14 | Cada imagen adjunta corresponde a una sola nota y debe tener una ruta y un formato. Una nota admite varias imágenes. | Nota(id) 1 a 0..* Imagen(nota_id, ruta, formato). | **BD** · Clave foránea obligatoria y campos de texto obligatorios con comprobación de que no estén vacíos. |
| RN15 | Un recordatorio debe pertenecer a una nota e indicar fecha, hora y estado de activación. | Nota(id) 1 a 0..* Recordatorio(nota_id, fechaHora, activo). | **BD** · Clave foránea obligatoria, fecha y hora no nulas y estado booleano obligatorio. |
| RN16 | Solo un recordatorio activo puede generar un aviso. Reprogramarlo sustituye el aviso anterior y cancelarlo impide su emisión. | Recordatorio(nota_id, fechaHora, activo) asociado a Nota(id). | **Aplicación** · Actualizar o retirar el aviso del programador de Android y comprobar su vigencia antes de notificar. |

### P08 y P09 · Sincronización y preferencias

| ID | Regla | Entidades, atributos y relaciones | Implementación |
| --- | --- | --- | --- |
| RN17 | Sin conexión, el usuario puede registrar y consultar sus notas locales. Los cambios deben conservarse aunque cierre la aplicación. | ServicioSincronizacion guarda Nota(id, usuario_id, modificadaEn) para Usuario(id). | **Aplicación** · Guardar la nota y el cambio pendiente en almacenamiento local persistente separado por cuenta. |
| RN18 | Al recuperar la conexión, la aplicación debe sincronizar automáticamente los cambios de la cuenta correspondiente. Un envío fallido debe seguir pendiente. | ServicioSincronizacion(ultimaConexion) coordina Usuario(id) y Nota(id, usuario_id, modificadaEn). | **Aplicación** · Reintentar los envíos y retirar cada cambio pendiente solo tras la confirmación del servidor. |
| RN19 | Cada usuario puede elegir y conservar un tema claro u oscuro. | Usuario(id, tema). La preferencia corresponde a una cuenta. | **BD** · `NOT NULL` y `CHECK` que admita únicamente CLARO u OSCURO. |

## Decisiones para el diseño

El planteamiento inicial no especifica cómo comparar correos, a qué estado vuelve una nota restaurada ni el estado inicial de cada tarea. Se propone normalizar el correo para detectar duplicados (RN01), restaurar como ACTIVA incluso una nota antes archivada (RN07) e iniciar las tareas como pendientes (RN13).

**Revisión UML.** Los tres actores y las nueve clases del modelo inicial cubren estos procesos. No se requieren nuevos casos de uso. Al revisar el diagrama de clases, conviene anotar los dominios de tipo, estado y tema y la condición de propietario común. NotaEtiqueta representa la relación muchos a muchos en el modelo relacional. ServicioSincronizacion coordina operaciones de la aplicación y no requiere por sí mismo una tabla.

**Ejemplo de validación.** Ana crea una lista sin carpeta y le asigna dos etiquetas propias. Ambas asignaciones son válidas. Si intenta repetir la primera etiqueta, la clave primaria de NotaEtiqueta impide el duplicado (RN10). Si intenta mover la lista a una carpeta de otra cuenta, la clave foránea compuesta rechaza el cambio (RN09). La lista conserva sus dos etiquetas y permanece sin carpeta.

## Referencias del proyecto

- *NotaChévere Info Inicial.pdf*, 20 de diciembre de 2026. Objetivos, alcance y funcionalidades, pp. 4–6. Actores y casos de uso, pp. 13–16. Clases y relaciones, pp. 24–26, 45–46 y 73.
- *Diseño e implementación de bases de datos mediante herramientas CASE y reglas de negocio*, Parte 1. Identificación y documentación de las reglas de negocio.
