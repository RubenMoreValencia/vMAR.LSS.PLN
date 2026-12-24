# Verificación del candidato H13

Entorno de esta ejecución: Linux, GCC 14.2.0, opción -std=c23.

- Compilación directa de syntax.c y test_syntax.c con -Wall -Wextra -Werror -pedantic: PASS.
- Compilación directa de PLN, Lexico, ES y núcleo con test_pln.c: PASS, incluida la llamada al adaptador H13.
- Contraste Python reference.py con CLI compilada: 10 casos deterministas PASS.
- Pruebas syntax y PLN con AddressSanitizer y UndefinedBehaviorSanitizer: PASS con detección de fugas deshabilitada por limitación del entorno.
- CMake/CTest, R y macOS: pendientes en el equipo del investigador.
- Corpus lingüístico independiente y evaluación de generalización: pendientes.

Las fuentes de dependencias usadas en la compilación directa provienen de la copia local work/ready. No se certifican revisiones remotas. Los resultados corresponden a pruebas de contrato y no acreditan exactitud lingüística general.

El puente compartido H13 se compiló directamente con GCC y se verificó mediante ctypes para cuatro textos. Los scripts R y CMake requieren ejecución en el equipo local.
