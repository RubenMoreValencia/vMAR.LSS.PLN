# LSS-H13 candidato inicial

La API syntax.h genera dependencias candidatas a partir de tokens preetiquetados y límites de cláusula suministrados. La función lss_pln_syntax_candidates adapta la salida léxica de PLN. Los valores de número son opcionales y se consideran desconocidos cuando no se proporcionan. La función admite una consulta del tamaño requerido con out=NULL y capacity=0. El llamador reserva el arreglo de salida. Ante capacidad insuficiente no se escriben aristas.

La API H05 se conserva. Las aristas nuevas requieren revisión lingüística. Los límites y las etiquetas de cláusula son responsabilidad del llamador. La segmentación automática, la concordancia completa y la evaluación en corpus independientes quedan pendientes.

## Construcción local

Ubicar vMAR.LSS, vMAR.LSS.ES y vMAR.LSS.Lexico como carpetas hermanas de PLN. Desde PLN ejecutar:

    cmake -S . -B build-h13 -DCMAKE_BUILD_TYPE=Debug -DCMAKE_C_COMPILER=clang
    cmake --build build-h13 --parallel
    ctest --test-dir build-h13 --output-on-failure

Ejecutar también la regresión R de H05 con la ruta de build-h05 que espera su script, o adaptar esa ruta a build-h13. Registrar resultados en el expediente local. La aceptación formal y publicación quedan bajo control del investigador.
