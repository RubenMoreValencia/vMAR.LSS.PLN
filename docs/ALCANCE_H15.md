# LSS-H15 — Negación, modalidad y ambigüedad

La API alcance.h analiza un predicado seleccionado dentro de tokens ordenados. Las palabras deben estar normalizadas en minúsculas y sin tildes para las reglas españolas. Los intervalos de evidencia corresponden a bytes UTF-8 del texto original. El identificador de documento se presta al resultado y debe permanecer válido durante su uso. La regla registrada es lss.h15.es.scope.v1.

## Alcance inicial

La búsqueda examina hasta cinco tokens anteriores al predicado en la misma cláusula. Se detiene ante otro verbo no modal. El llamador proporciona los límites de cláusula y las marcas de contexto. La adaptación PLN utiliza las categorías léxicas disponibles y los identificadores de cláusula suministrados.

Las reglas distinguen negación de predicado, posibilidad, obligación o inferencia y apariencia. Los casos de negación de un modal, negaciones múltiples, foco «no solo», marcadores «sin» o «ni», preguntas, citas y condicionales pueden requerir abstención. Los últimos tres contextos se declaran explícitamente mediante flags del llamador. La lista de reglas tiene cobertura limitada.

La certeza es una categoría lingüística. Se registra si está sin evaluar, sin marcar, expresada como posibilidad o indeterminada. No se calcula probabilidad de verdad. Una lectura sin marca no verifica un hecho del mundo.

## Coordinación con ADTR.Textual

lss_atx_h15_project vincula el alcance con la transformación del mismo objeto UDTMT usado por ADTR.Textual. Comprueba identidad de unidad, índice de predicado y posiciones de evidencia. Devuelve permiso para lectura sin marcas, lectura cualificada o abstención. El consumidor debe consultar esta proyección antes de presentar una relación como afirmación. Las redes y métricas históricas de H07 permanecen intactas.

## Límites científicos

El alcance de cuantificadores, la negación coordinada, la ironía, la modalidad compleja, las citas no marcadas y los predicados discontinuos requieren ampliación. Los casos sin indicios reconocidos pueden producir lectura sin marcas aun cuando exista ambigüedad. El banco de contratos y las pruebas R no acreditan validez lingüística general.

Se recomienda contrastar con un corpus independiente anotado para marcas y alcance de negación, modalidad y contexto. SFU ReviewSP-NEG y la literatura de negación en español orientan el diseño, previa revisión de licencias. Medir precisión, exhaustividad y F1 de marcas y alcance por separado, junto con tasa de abstención y errores por fenómeno.
