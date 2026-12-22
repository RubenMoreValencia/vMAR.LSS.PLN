#' Normalizar pregunta
#' @export
normalizar_pregunta_ds <- function(pregunta, quitar_tildes = TRUE) {
  normalizar_texto_ds(pregunta, quitar_tildes = quitar_tildes)
}

#' Analizar pregunta basica y detectar intencion
#' @export
analizar_pregunta_ds <- function(pregunta, preguntas = cargar_preguntas_ds()) {
  q <- normalizar_pregunta_ds(pregunta)
  patrones <- .normalizar_vector_ds(preguntas$patron_pregunta)
  score <- vapply(patrones, function(p) {
    if (!nzchar(p)) return(0)
    palabras <- unlist(strsplit(p, "\\s+", perl = TRUE), use.names = FALSE)
    sum(palabras %in% unlist(strsplit(q, "\\s+", perl = TRUE), use.names = FALSE)) / max(1, length(palabras))
  }, numeric(1))
  if (length(score) == 0 || max(score) == 0) {
    return(data.frame(
      pregunta_normalizada = q, intencion = "otro", modulo_activado = "modulo_generico",
      tipo_respuesta = "interpretacion", requiere_evidencia = "si", nivel_dificultad = "basico",
      score = 0, stringsAsFactors = FALSE
    ))
  }
  idx <- which.max(score)
  data.frame(
    pregunta_normalizada = q,
    intencion = preguntas$intencion[idx],
    modulo_activado = preguntas$modulo_activado[idx],
    tipo_respuesta = preguntas$tipo_respuesta[idx],
    requiere_evidencia = preguntas$requiere_evidencia[idx],
    nivel_dificultad = preguntas$nivel_dificultad[idx],
    score = round(score[idx], 3),
    stringsAsFactors = FALSE
  )
}
