# vMAR.LSS.PLN

[Español](README.md) · [English](README.en.md)

## Purpose

Analyzes intent, candidate syntax and evidence.

## Flow

```mermaid
flowchart TD
  n0["Text and question"]
  n1["lexical analysis"]
  n2["evidence"]
  n0 --> n1 --> n2
```

## Dependencies

- [vMAR.LSS.Lexico](https://github.com/RubenMoreValencia/vMAR.LSS.Lexico)

Place LSS repositories in sibling directories with the names shown. Transitive dependencies are required. External revisions are pinned in the existing contracts and lock files. Record LSS commits after publication.

## Python

Requires Python 3.10+, CMake 3.21+ and a C23 compiler. The interface runs the C engine without additional Python packages. Run from the project root.

```bash
python3 python/vmar_lss_pln.py build
python3 python/vmar_lss_pln.py run -- "../vMAR.LSS.ES/resources/es" 'La evidencia confirma la mejora.' '¿Qué evidencia hay?'
```

```python
from vmar_lss_pln import analyze
result = analyze('../vMAR.LSS.ES/resources/es', 'La evidencia confirma la mejora.', '¿Qué evidencia hay?')
```

From the project root, run examples with PYTHONPATH=python to enable imports.

## Validation and publication

See RELEASE_ID.json for historical status and docs/VALIDACION_PUBLICACION.md for current checks. Preserve contracts and R references. Publish this directory as the repository root. The owner manages commits and publication.

## H13 candidate extension

An optional C API in `vmar_lss_pln/syntax.h` generates dependency candidates from tagged tokens. The PLN adapter in `pln.h` accepts caller-supplied clause IDs and optional number features. See [H13 scope](docs/ALCANCE_H13.md). Historical H05 behavior remains available.

## H14 candidate

The optional coreference API records antecedents, candidate chains and abstentions. The lexical mention extractor is provisional. See [H14 scope](docs/ALCANCE_H14.md).
