# LSS-H14 — Correferencia candidata

La API coref.h resuelve referencias hacia menciones anteriores de un documento. Recibe intervalos de bytes UTF-8 semiabiertos, oración, tipo de mención, género, número, persona y rol. Los rasgos desconocidos se representan con cero. Las menciones deben estar ordenadas y no solaparse. Se admiten hasta 4096 menciones.

## Regla inicial

Las menciones nominales y propias forman raíces. Los pronombres de primera o segunda persona y las menciones externas se registran como deícticos. Para cada pronombre restante se examinan antecedentes previos dentro de las ventanas configuradas. Las ventanas máximas son 8 oraciones y 64 menciones. Una incompatibilidad conocida con el antecedente o su raíz descarta el candidato.

La puntuación suma 4 de base, 5 menos la distancia en menciones para distancias de 1 a 4, 2 por rol sujeto y 2, 2 y 1 por coincidencia conocida de género, número y persona. Resta 2 por oración de distancia. Se comparan las mejores puntuaciones de raíces distintas. La configuración de prueba usa ventana de 2 oraciones y 8 menciones, mínimo 9 y margen 2. La puntuación es heurística y carece de calibración probabilística.

Las decisiones registran raíz, antecedente, motivo y un intervalo de candidatos. Cuando faltan candidatos, la puntuación es insuficiente o dos raíces quedan demasiado próximas, el sistema se abstiene. La API conserva candidatos y rasgos de acuerdo para auditoría.

## Integración PLN

lss_pln_coref_mentions propone menciones de un token a partir de categorías léxicas y oraciones suministradas. Los rasgos y roles quedan desconocidos. La propuesta no cubre menciones de varios tokens, anáfora cero, correferencia de eventos ni catáfora. El extractor es provisional. El llamador puede suministrar menciones anotadas de varios tokens directamente a lss_coref_resolve.

## Evaluación

CTest comprueba contratos H14 y regresiones H13/H05. El consumidor R contrasta reglas y decisiones, incluidas alternativas y abstenciones, sobre casos anotados manualmente y casos aleatorios. También consume propuestas léxicas PLN. La prueba de texto usa una única oración y rasgos desconocidos. El oráculo R comparte la detección léxica C en ese recorrido.

Se requiere evaluación con un corpus independiente y anotaciones de cadenas para estimar calidad lingüística. Se recomienda evaluar menciones y enlaces por separado y usar métricas de correferencia por documento. La tarea SemEval-2010 de correferencia y AnCora-CO orientan el diseño del banco. Revisar las licencias antes de incorporar datos.

Referencia https://aclanthology.org/S10-1001/
