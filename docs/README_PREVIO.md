# vMAR.LSS.PLN · LSS-H05

Procesamiento lingüístico en C23 del ecosistema vMAR.LSS. Implementa clasificación de preguntas, selección de evidencia, respuestas por reglas, trayectoria interpretativa y anotación sintáctica local. Español inicial. No incorpora entrenamiento neuronal.

## Directorios locales

Mantenga los proyectos previos en el mismo directorio padre

- vMAR.LSS (H02)
- vMAR.LSS.ES (H03)
- vMAR.LSS.Lexico (H04)
- vMAR.LSS.PLN (H05, este proyecto)

Los proyectos anteriores son dependencias de código locales. Los recursos se leen desde vMAR.LSS.ES. No se descarga código ni se publica nada automáticamente.

## Compilación y pruebas en macOS / Linux

Desde el directorio vMAR.LSS.PLN

~~~sh
cmake -S . -B build-h05 -DCMAKE_BUILD_TYPE=Debug
cmake --build build-h05 --parallel
ctest --test-dir build-h05 --output-on-failure
./build-h05/lss_pln_cli ../vMAR.LSS.ES/resources/es "La calma llega despues de la lluvia" "¿Qué cambia en el texto?"
~~~

Se requiere CMake 3.21 o superior y un compilador con C23. Python 3 habilita la prueba adicional de casos deterministas. Para rutas diferentes, configure VMAR_LSS_LEXICO_SOURCE_DIR, VMAR_LSS_ES_SOURCE_DIR y, en el proyecto ES, VMAR_LSS_SOURCE_DIR con rutas absolutas.

## Validación original R–C

En RStudio, desde el directorio del proyecto, después de compilar

~~~r
source("scripts/validar_H05.R", encoding = "UTF-8")
~~~

El script compara intención, conteos, posiciones de evidencia y respuestas con funciones originales R incluidas en reference. Puede tardar por el coste de resolución léxica en R. La prueba sintáctica es propia de C y se verifica mediante contratos nativos.

## API

Incluya vmar_lss_pln/pln.h. Cargue el paquete ES con lss_es_load, cree el motor léxico con lss_lex_create y después lss_pln_create. Use lss_pln_analyze y libere cada resultado con lss_pln_analysis_free. Libere el motor PLN, el léxico y al final el paquete ES. Los metadatos del resultado se toman del paquete ES o de constantes estáticas.

Las posiciones de aristas son índices desde cero. Los intervalos son bytes UTF-8 con extremo final excluido. Las anotaciones se alinean con lexical->items. Los indicadores identifican estado inicial, transición, contexto, evidencia, cambio y selección para la pregunta. Una selección por regla puede incluir tokens sin la marca de evidencia general, conforme al comportamiento R.

## Alcance

El perfil léxico histórico reproduce las convenciones de normalización de H04. Las reglas sintácticas son candidatos locales para español y pueden omitir o asignar relaciones incorrectas. Se mantienen separadas de la equivalencia R. No hay análisis sintáctico completo, inferencia causal demostrada ni generalización multilingüe automática. La clasificación depende del orden de los patrones. Las comparaciones de casos deben confirmarse en RStudio antes de aprobar el hito.

Véase docs/CONTRATOS.md para correspondencia y límites. La revisión y publicación del repositorio corresponden al propietario.
