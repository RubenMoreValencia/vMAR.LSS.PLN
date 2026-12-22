# Correspondencia H05

| Origen R | Implementación C | Alcance |
|---|---|---|
| 01_analisis_texto_pln | lexical de H04 | Resolución delegada |
| 02_analisis_pregunta_pln y 07_intenciones_funcionales_pln | intent, module, response_type, intent_rule | Patrón por fracción de palabras y refinamiento ordenado |
| 03_evidencia_respuesta_pln | annotations y response | Filtro funcional y respaldo por evidencia elegible |
| 05_respuesta_trazable_pln | flags y traced_response | Estado, transición, contexto y cambio |
| 06_diagnostico_cobertura_pln | registered y unknown_unique | Conteo y diagnóstico de desconocidos únicos |
| Extensión C | edges | Candidatos locales nsubj, obj, det y amod |

La clasificación por patrón conserva el primer máximo. base_score contiene la fracción sin redondear y pattern_id indica QFUNC si intervino una regla funcional. Las reglas funcionales tienen prioridad sobre el patrón base. Los indicadores de trayectoria se inspeccionan por token. INITIAL marca hasta las tres primeras filas de estado, CHANGE las dos últimas de transformación o la última transición cuando no hay transformación.

La sintaxis usa categoría léxica y límites de oración aproximados (. ! ? ; y salto de línea). Busca sujetos y objetos próximos a verbos, y determinantes o adjetivos inmediatamente anteriores a sustantivos. No resuelve concordancia, subordinación ni ambigüedad. Los intervalos permiten revisar cada candidato en el texto original.

La normalización hereda H04 y puede diferir de iconv para caracteres ajenos al repertorio español, signos o guiones bajos. Las reglas y respuestas conservan las cadenas históricas sin tildes. El oráculo R cubre casos representativos, requiere validación local y no demuestra equivalencia para toda entrada posible.
