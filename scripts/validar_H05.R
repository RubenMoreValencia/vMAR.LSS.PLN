# Execute from the vMAR.LSS.PLN root after building build-h05.
root <- normalizePath(".", mustWork = TRUE)
cli <- file.path(root, "build-h05", "lss_pln_cli")
es <- normalizePath(file.path(root, "..", "vMAR.LSS.ES", "resources", "es"), mustWork = TRUE)
stopifnot(file.exists(cli))
files <- sort(list.files(es, pattern = "\\.csv$", full.names = TRUE))
stopifnot(length(files) == 5L)
read_resource <- function(path) read.csv(path, encoding = "UTF-8",
  fileEncoding = "UTF-8", check.names = FALSE, colClasses = "character",
  na.strings = character(), stringsAsFactors = FALSE)
dic <- lapply(files, read_resource)
names(dic) <- c("lexico", "semantico", "funcional", "preguntas", "variantes")
source("reference/06_procesamiento_texto.R", encoding = "UTF-8")
source("reference/07_analisis_preguntas.R", encoding = "UTF-8")
for (f in sort(list.files("reference", pattern = "^[0-9][0-9]_.*\\.R$", full.names = TRUE))) {
  if (!basename(f) %in% c("06_procesamiento_texto.R", "07_analisis_preguntas.R"))
    source(f, encoding = "UTF-8")
}
# Use the original lexical functions sourced above without installing the R package.
.pln_obtener_funcion_lexico <- function(nombre) get(nombre, envir = .GlobalEnv, inherits = FALSE)
cases <- list(
 c("La calma llega despues de la lluvia", "¿Qué cambia en el texto?"),
 c("La evidencia confirma la mejora del proceso", "¿Qué relaciones aparecen?"),
 c("La calma llega despues de la lluvia", "¿Qué ocurre antes?"),
 c("La evidencia confirma la mejora", "¿Qué evidencia sostiene la respuesta?"),
 c("La memoria conserva el estado", "¿Qué recuerda la memoria?"),
 c("La lluvia provoca cambios", "¿Cuál es la causa?"),
 c("El cambio ocurre pero el estado permanece", "¿Qué contraste aparece?"),
 c("La evidencia confirma el proceso", "¿Qué señales dinámicas aparecen?"),
 c("La lluvia en la ciudad", "¿Qué contexto aparece?"),
 c("zxqabc zxqabc", "memoria"),
 c("Niño ve sol", "¿Qué evidencia hay?"),
 c("", "")
)
for (case in cases) {
  out <- tempfile()
  status <- system2(cli, c(shQuote(es), shQuote(case[1]), shQuote(case[2])), stdout = out)
  stopifnot(status == 0L)
  got <- read_resource(out)
  unlink(out)
  clas <- clasificar_pregunta_pln(case[2], dic)
  lex <- analizar_texto_pln(case[1], dic)
  ev <- extraer_evidencia_pln(case[1], case[2], dic)
  basic <- responder_basico_pln(case[1], case[2], dic)
  traced <- responder_trazable_pln(case[1], case[2], dic)
  selected <- paste(ev$posicion, collapse = " ")
  unknown <- if (nrow(lex)) length(unique(lex$token[!lex$registrado])) else 0L
  stopifnot(nrow(got) == 1L, got$intent == clas$intencion,
    as.integer(got$tokens) == nrow(lex),
    as.integer(got$registered) == sum(lex$registrado),
    as.integer(got$unknown_unique) == unknown,
    got$selected == selected, got$response == basic$respuesta,
    got$traced_response == traced$respuesta)
}
cat("LSS-H05 R–C PLN oracle PASS:", length(cases), "cases\n")
