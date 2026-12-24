# Evidencias de preparación

Se ejecutaron compilaciones directas GCC 14.2 con -std=c23 en Linux. Pasaron los contratos H15, H14, H13 y H05, el contraste Python H05 de 10 casos y el recorrido nativo PLN/UDTMT/ADTR.Textual en dos frases. El contrato de alcance pasó ASan y UBSan con detección de fugas deshabilitada. Las pruebas CMake/CTest y R se prepararon para la ejecución local y quedan pendientes de confirmación en macOS.

La evaluación lingüística independiente requiere un corpus anotado. La validación de reglas y contratos no establece precisión general sobre lenguaje natural.
