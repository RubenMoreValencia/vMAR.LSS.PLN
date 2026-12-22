import csv, io, subprocess, sys
cli, resources = sys.argv[1:]
cases = [
 ("La calma llega despues de la lluvia","¿Qué cambia en el texto?","transformacion"),
 ("La evidencia confirma la mejora del proceso","¿Qué relaciones aparecen?","relaciones"),
 ("La calma llega despues de la lluvia","¿Qué ocurre antes?","temporalidad"),
 ("La evidencia confirma la mejora","¿Qué evidencia sostiene la respuesta?","evidencia"),
 ("La memoria conserva el estado","¿Qué recuerda la memoria?","memoria"),
 ("La lluvia provoca cambios","¿Cuál es la causa?","causalidad"),
 ("El cambio ocurre pero el estado permanece","¿Qué contraste aparece?","contraste"),
 ("La evidencia confirma el proceso","¿Qué señales dinámicas aparecen?","senales_dinamicas"),
 ("La lluvia en la ciudad","¿Qué contexto aparece?","contexto"),
 ("","","otro"),
]
for text, question, intent in cases:
    result = subprocess.run([cli, resources, text, question], check=True, capture_output=True, text=True, encoding="utf-8")
    row = next(csv.DictReader(io.StringIO(result.stdout)))
    assert row["intent"] == intent, (question, row)
    assert int(row["registered"]) <= int(row["tokens"])
    assert row["response"]
print("LSS-H05 deterministic cases PASS:", len(cases))
