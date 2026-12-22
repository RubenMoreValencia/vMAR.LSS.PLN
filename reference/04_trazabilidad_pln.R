#' Generar matriz texto-pregunta PLN
#'
#' Integra el analisis del texto, el analisis de pregunta y la evidencia sugerida
#' en un solo objeto trazable.
#'
#' @details
#' Integra en un solo objeto el analisis del texto, la clasificacion de la pregunta y la evidencia sugerida.
#' Es una salida puente para depuracion, auditoria y transferencia posterior hacia la arquitectura UDT-MT.
#'
#' @examples
#' if (requireNamespace("Lexico.DSNeuralRNAS", quietly = TRUE)) {
#'   dic <- cargar_diccionarios_pln()
#'   generar_matriz_texto_pregunta_pln("La calma llega", "Que cambia?", dic)
#' }
#'
#' @param texto Cadena de texto.
#' @param pregunta Cadena de pregunta.
#' @param diccionarios Lista de diccionarios. Si es NULL, se cargan desde Lexico.DSNeuralRNAS.
#' @return Lista con matrices de texto, pregunta y evidencia.
#' @export
generar_matriz_texto_pregunta_pln <- function(texto, pregunta, diccionarios = NULL) {
  if (is.null(diccionarios)) diccionarios <- cargar_diccionarios_pln()
  list(
    texto = analizar_texto_pln(texto, diccionarios),
    pregunta = analizar_pregunta_pln(pregunta, diccionarios),
    evidencia = extraer_evidencia_pln(texto, pregunta, diccionarios)
  )
}

#' Trazar consulta PLN
#'
#' Construye una ruta trazable texto-pregunta-evidencia-respuesta. Si esta
#' disponible la funcion trazar_consulta_ds de Lexico.DSNeuralRNAS, la usa como
#' base y agrega la respuesta basica PLN.
#'
#' @details
#' Construye una ruta completa de consulta. Si `Lexico.DSNeuralRNAS` provee trazabilidad lexica, la conserva y le agrega
#' capas propias de PLN: respuesta basica, respuesta trazable expandida y trayectoria interpretativa.
#'
#' @examples
#' if (requireNamespace("Lexico.DSNeuralRNAS", quietly = TRUE)) {
#'   dic <- cargar_diccionarios_pln()
#'   trazar_consulta_pln("La calma llega despues de la lluvia", "Que cambia en el texto?", dic)
#' }
#'
#' @param texto Cadena de texto.
#' @param pregunta Cadena de pregunta.
#' @param diccionarios Lista de diccionarios. Si es NULL, se cargan desde Lexico.DSNeuralRNAS.
#' @return Lista trazable.
#' @export
trazar_consulta_pln <- function(texto, pregunta, diccionarios = NULL) {
  if (is.null(diccionarios)) diccionarios <- cargar_diccionarios_pln()
  traza_lex <- tryCatch({
    f <- .pln_obtener_funcion_lexico("trazar_consulta_ds")
    f(texto, pregunta, diccionarios)
  }, error = function(e) NULL)

  resp <- responder_basico_pln(texto, pregunta, diccionarios)
  resp_trazable <- tryCatch(responder_trazable_pln(texto, pregunta, diccionarios), error = function(e) NULL)
  if (is.null(traza_lex)) {
    return(list(
      texto = analizar_texto_pln(texto, diccionarios),
      pregunta = analizar_pregunta_pln(pregunta, diccionarios),
      evidencia_sugerida = resp$evidencia,
      respuesta = resp$respuesta,
      respuesta_trazable = if (!is.null(resp_trazable)) resp_trazable$respuesta else NA_character_,
      trayectoria_interpretativa = if (!is.null(resp_trazable)) resp_trazable$trayectoria else NULL,
      ruta = c("texto_crudo", "resolucion_lexica", "intencion_pregunta", "evidencia", "respuesta_basica_pln", "respuesta_trazable_pln")
    ))
  }

  traza_lex$respuesta_pln <- resp$respuesta
  if (!is.null(resp_trazable)) {
    traza_lex$respuesta_trazable_pln <- resp_trazable$respuesta
    traza_lex$trayectoria_interpretativa_pln <- resp_trazable$trayectoria
  }
  traza_lex$ruta_pln <- c(
    "texto_crudo", "resolucion_lexica_lexico_dsneuralrnas", "analisis_pregunta",
    "extraccion_evidencia", "respuesta_basica_trazable", "respuesta_trazable_expandida", "base_para_udtmt"
  )
  traza_lex
}

#' Catalogo conceptual PLN.DSNeuralRNAS
#'
#' Devuelve una tabla con los componentes principales de la primera version de
#' PLN.DSNeuralRNAS.
#'
#' @details
#' El catalogo sintetiza los componentes del proyecto marco: texto, pregunta, resolucion lexica, intencion,
#' evidencia, trayectoria interpretativa, respuesta y trazabilidad. Sirve como referencia conceptual rapida.
#'
#' @examples
#' catalogo_pln_ds()
#'
#' @return Data frame conceptual.
#' @export
catalogo_pln_ds <- function() {
  data.frame(
    componente = c("texto", "pregunta", "resolucion_lexica", "intencion", "evidencia", "trayectoria_interpretativa", "respuesta", "trazabilidad"),
    funcion = c(
      "Objeto textual observado",
      "Consulta intencional del usuario",
      "Transforma tokens en lemas, semantica y roles DSNeuralRNAS",
      "Clasifica que solicita la pregunta",
      "Selecciona unidades textuales que sostienen la respuesta",
      "Organiza estado inicial, transiciones, contexto y cambio final",
      "Produce una respuesta basica y una respuesta trazable expandida",
      "Registra la ruta texto-pregunta-evidencia-respuesta"
    ),
    stringsAsFactors = FALSE
  )
}
