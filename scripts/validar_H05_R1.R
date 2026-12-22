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
# Keep the original normalizer for comparison. The original uses platform
# iconv transliteration; the C legacy profile folds Spanish letters explicitly.
normalizar_pregunta_original <- normalizar_pregunta_pln
normalizar_pregunta_pln <- function(pregunta) {
  x <- paste(pregunta, collapse = " ")
  # Explicit folding before tolower avoids locale-dependent transliteration.
  x <- chartr("áéíóúüñÁÉÍÓÚÜÑ", "aeiouunaeiouun", enc2utf8(x))
  x <- tolower(x)
  x <- gsub("[^a-z0-9_ ]+", " ", x)
  trimws(gsub("\\s+", " ", x))
}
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
failures <- character()
for (i in seq_along(cases)) {
  case <- cases[[i]]
  tryCatch({
    out <- tempfile()
    status <- system2(cli, c(shQuote(es), shQuote(case[1]), shQuote(case[2])), stdout = out)
    if (status != 0L) stop("El ejecutable C termino con codigo ", status)
    got <- read_resource(out)
    unlink(out)
    clas <- clasificar_pregunta_pln(case[2], dic)
    lex <- analizar_texto_pln(case[1], dic)
    ev <- extraer_evidencia_pln(case[1], case[2], dic)
    basic <- responder_basico_pln(case[1], case[2], dic)
    traced <- responder_trazable_pln(case[1], case[2], dic)
    selected <- paste(ev$posicion, collapse = " ")
    unknown <- if (nrow(lex)) length(unique(lex$token[!lex$registrado])) else 0L
    expected <- c(intent = clas$intencion, tokens = as.character(nrow(lex)),
      registered = as.character(sum(lex$registrado)), unknown_unique = as.character(unknown),
      selected = selected, response = basic$respuesta, traced_response = traced$respuesta)
    actual <- vapply(names(expected), function(n) as.character(got[[n]][1]), character(1))
    if (nrow(got) != 1L) stop("C produjo un numero inesperado de filas")
    diff <- names(expected)[is.na(actual) | is.na(expected) | actual != expected]
    original_norm <- normalizar_pregunta_original(case[2])
    stable_norm <- normalizar_pregunta_pln(case[2])
    if (!identical(original_norm, stable_norm)) {
      cat("Caso", i, "| normalizacion original:", original_norm,
          "| explicita:", stable_norm, "\n")
    }
    if (length(diff)) {
      cat("Caso", i, "| pregunta:", case[2], "\n")
      for (field in diff) cat(" ", field, "| C:", actual[field], "| R:", expected[field], "\n")
      failures <- c(failures, paste("caso", i, paste(diff, collapse = ", ")))
    } else cat("Caso", i, "| PASS\n")
  }, error = function(e) {
    failures <<- c(failures, paste("caso", i, conditionMessage(e)))
    cat("Caso", i, "| ERROR:", conditionMessage(e), "\n")
  })
}
if (length(failures)) stop("LSS-H05 R1 FAIL: ", paste(failures, collapse = " | "))
cat("LSS-H05 R–C PLN oracle R1 PASS:", length(cases), "cases\n")
