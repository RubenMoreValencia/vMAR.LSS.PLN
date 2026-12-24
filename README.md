> **Continuidad H21** · Consulta [el expediente de cierre](docs/CIERRE_H21.md). H20 aprobado por el investigador. H21 pendiente de aceptación local.

# vMAR.LSS.PLN

[Español](README.md) · [English](README.en.md)

## Función

Analiza intención, sintaxis candidata y evidencia.

## Flujo

```mermaid
flowchart TD
  n0["Texto y pregunta"]
  n1["análisis léxico"]
  n2["evidencia"]
  n0 --> n1 --> n2
```

## Dependencias

- [vMAR.LSS.Lexico](https://github.com/RubenMoreValencia/vMAR.LSS.Lexico)

Ubica los repositorios LSS como carpetas hermanas con los nombres indicados. Se requieren las dependencias transitivas. Las revisiones externas se fijan en los contratos y archivos lock existentes. Registra los commits LSS después de publicar.

## Python

Requiere Python 3.10+, CMake 3.21+ y un compilador C23. La interfaz ejecuta el motor C sin paquetes Python adicionales. Ejecuta desde la raíz del proyecto.

```bash
python3 python/vmar_lss_pln.py build
python3 python/vmar_lss_pln.py run -- "../vMAR.LSS.ES/resources/es" 'La evidencia confirma la mejora.' '¿Qué evidencia hay?'
```

```python
from vmar_lss_pln import analyze
result = analyze('../vMAR.LSS.ES/resources/es', 'La evidencia confirma la mejora.', '¿Qué evidencia hay?')
```

Desde la raíz, ejecuta los ejemplos con PYTHONPATH=python para habilitar las importaciones.

## Validación y publicación

Consulta RELEASE_ID.json para el estado histórico y docs/VALIDACION_PUBLICACION.md para las comprobaciones actuales. Conserva los contratos y referencias R. Publica el contenido de esta carpeta como raíz del repositorio. Los commits y la publicación corresponden al propietario.

## Extensión H13 candidata

La API optativa `vmar_lss_pln/syntax.h` genera candidatos de dependencias con límites de cláusula y número suministrados. El adaptador está declarado en `pln.h`. Consulte [alcance H13](docs/ALCANCE_H13.md). La respuesta histórica H05 permanece disponible.

## H14 — Correferencia candidata

La API `vmar_lss_pln/coref.h` registra antecedentes, cadenas, alternativas y abstenciones. El extractor léxico propone menciones de un token. Consulta [alcance H14](docs/ALCANCE_H14.md) para conocer sus límites y la regla de puntuación. La validación C–R se ejecuta con el paquete de validación H14.
