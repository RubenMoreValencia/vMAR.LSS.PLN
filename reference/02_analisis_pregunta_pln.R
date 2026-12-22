#' Analizar pregunta con PLN.DSNeuralRNAS
#'
#' Analiza una pregunta del usuario utilizando los patrones de pregunta de
#' Lexico.DSNeuralRNAS. Devuelve intencion, modulo activado, tipo de respuesta
#' y necesidad de evidencia.
#'
#' @details
#' Procesa la pregunta como objeto textual propio. La pregunta no se usa solo como texto auxiliar;
#' se clasifica por intencion, modulo esperado y tipo de respuesta. Esta decision dirige la seleccion de evidencia.
#'
#' @examples
#' if (requireNamespace("Lexico.DSNeuralRNAS", quietly = TRUE)) {
#'   dic <- cargar_diccionarios_pln()
#'   analizar_pregunta_pln("Que cambia en el texto?", dic)
#' }
#'
#' @param pregunta Cadena de pregunta.
#' @param diccionarios Lista de diccionarios. Si es NULL, se cargan desde Lexico.DSNeuralRNAS.
#' @return Data frame con la intencion detectada.
#' @export
analizar_pregunta_pln <- function(pregunta, diccionarios = NULL) {
  if (is.null(diccionarios)) diccionarios <- cargar_diccionarios_pln()
  f <- .pln_obtener_funcion_lexico("analizar_pregunta_ds")
  base_df <- f(pregunta, diccionarios$preguntas)

  base <- if (!nrow(base_df)) {
    list(
      intencion = NA_character_,
      modulo_activado = NA_character_,
      tipo_respuesta = NA_character_,
      requiere_evidencia = NA_character_,
      nivel_dificultad = NA_character_
    )
  } else {
    list(
      intencion = .pln_valor_unico(base_df$intencion),
      modulo_activado = .pln_valor_unico(base_df$modulo_activado),
      tipo_respuesta = .pln_valor_unico(base_df$tipo_respuesta),
      requiere_evidencia = .pln_valor_unico(base_df$requiere_evidencia),
      nivel_dificultad = .pln_valor_unico(base_df$nivel_dificultad)
    )
  }

  refinada <- resolver_intencion_funcional_pln(pregunta, base)
  if (!is.na(refinada$intencion) && (
      !nrow(base_df) || is.na(base$intencion) || !identical(base$intencion, refinada$intencion)
  )) {
    return(data.frame(
      id_pregunta = "QFUNC",
      patron_pregunta = pregunta,
      intencion = refinada$intencion,
      modulo_activado = refinada$modulo_activado,
      tipo_respuesta = refinada$tipo_respuesta,
      requiere_evidencia = refinada$requiere_evidencia,
      nivel_dificultad = refinada$nivel_dificultad,
      stringsAsFactors = FALSE
    ))
  }
  base_df
}

#' Detectar intencion de pregunta
#'
#' Devuelve la intencion principal de una pregunta. Si no hay coincidencia,
#' devuelve NA.
#'
#' @details
#' Extrae la intencion principal de la pregunta. La intencion permite decidir si la respuesta debe enfocarse en
#' transformacion, emocion, naturaleza, frecuencia u otra categoria registrada en los patrones de pregunta.
#'
#' @examples
#' if (requireNamespace("Lexico.DSNeuralRNAS", quietly = TRUE)) {
#'   dic <- cargar_diccionarios_pln()
#'   detectar_intencion_pln("Que cambia en el texto?", dic)
#' }
#'
#' @param pregunta Cadena de pregunta.
#' @param diccionarios Lista de diccionarios. Si es NULL, se cargan desde Lexico.DSNeuralRNAS.
#' @return Cadena con la intencion principal.
#' @export
detectar_intencion_pln <- function(pregunta, diccionarios = NULL) {
  clas <- clasificar_pregunta_pln(pregunta, diccionarios)
  if (is.null(clas$intencion) || is.na(clas$intencion)) return(NA_character_)
  as.character(clas$intencion)
}

#' Clasificar pregunta PLN
#'
#' Devuelve una lista compacta con intencion, modulo y tipo de respuesta.
#'
#' @details
#' Devuelve una estructura compacta para conectar pregunta, modulo activado, tipo de respuesta y necesidad de evidencia.
#' Esta salida permite que otras funciones no dependan directamente del data frame completo de patrones.
#'
#' @examples
#' if (requireNamespace("Lexico.DSNeuralRNAS", quietly = TRUE)) {
#'   dic <- cargar_diccionarios_pln()
#'   clasificar_pregunta_pln("Que cambia en el texto?", dic)
#' }
#'
#' @param pregunta Cadena de pregunta.
#' @param diccionarios Lista de diccionarios. Si es NULL, se cargan desde Lexico.DSNeuralRNAS.
#' @return Lista de clasificacion.
#' @export
clasificar_pregunta_pln <- function(pregunta, diccionarios = NULL) {
  p <- analizar_pregunta_pln(pregunta, diccionarios)
  if (!nrow(p)) {
    base <- list(
      intencion = NA_character_,
      modulo_activado = NA_character_,
      tipo_respuesta = NA_character_,
      requiere_evidencia = NA_character_,
      nivel_dificultad = NA_character_
    )
  } else {
    base <- list(
      intencion = .pln_valor_unico(p$intencion),
      modulo_activado = .pln_valor_unico(p$modulo_activado),
      tipo_respuesta = .pln_valor_unico(p$tipo_respuesta),
      requiere_evidencia = .pln_valor_unico(p$requiere_evidencia),
      nivel_dificultad = .pln_valor_unico(p$nivel_dificultad)
    )
  }
  resolver_intencion_funcional_pln(pregunta, base)
}
