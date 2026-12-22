#' Analizar texto con PLN.DSNeuralRNAS
#'
#' Analiza un texto en espanol general utilizando la resolucion lexica de
#' Lexico.DSNeuralRNAS. Devuelve la matriz lexico-semantica con lemas, categorias,
#' tipos semanticos, roles funcionales y metodos de coincidencia.
#'
#' @details
#' Usa la resolucion lexica de `Lexico.DSNeuralRNAS` para convertir texto crudo en una matriz lexico-semantica.
#' La salida conserva token, lema, categoria gramatical, semantica, rol funcional y metodo de coincidencia.
#' Esta matriz es la base para evidencia, respuesta y futura memoria UDT-MT.
#'
#' @examples
#' if (requireNamespace("Lexico.DSNeuralRNAS", quietly = TRUE)) {
#'   dic <- cargar_diccionarios_pln()
#'   analizar_texto_pln("La calma llega despues de la lluvia", dic)
#' }
#'
#' @param texto Cadena de texto.
#' @param diccionarios Lista de diccionarios. Si es NULL, se cargan desde Lexico.DSNeuralRNAS.
#' @return Data frame con analisis lexico-semantico.
#' @export
analizar_texto_pln <- function(texto, diccionarios = NULL) {
  if (is.null(diccionarios)) diccionarios <- cargar_diccionarios_pln()
  f <- .pln_obtener_funcion_lexico("analizar_texto_ds")
  f(texto, diccionarios)
}

#' Resumir texto analizado por PLN
#'
#' Produce un resumen breve del analisis textual: cantidad de tokens,
#' registrados, no registrados, roles funcionales y metodos de resolucion.
#'
#' @details
#' Resume el grado de cobertura lexica del texto, los roles funcionales presentes y los metodos de resolucion usados.
#' Es util para diagnosticar si el texto esta suficientemente cubierto por los diccionarios antes de responder una pregunta.
#'
#' @examples
#' if (requireNamespace("Lexico.DSNeuralRNAS", quietly = TRUE)) {
#'   dic <- cargar_diccionarios_pln()
#'   resumir_texto_pln("La calma llega despues de la lluvia", dic)
#' }
#'
#' @param texto Cadena de texto.
#' @param diccionarios Lista de diccionarios. Si es NULL, se cargan desde Lexico.DSNeuralRNAS.
#' @return Lista con resumen del texto.
#' @export
resumir_texto_pln <- function(texto, diccionarios = NULL) {
  a <- analizar_texto_pln(texto, diccionarios)
  if (!nrow(a)) {
    return(list(n_tokens = 0L, n_registrados = 0L, n_no_registrados = 0L))
  }
  registrados <- isTRUE(a$registrado) | (!is.na(a$registrado) & a$registrado)
  list(
    n_tokens = nrow(a),
    n_registrados = sum(registrados, na.rm = TRUE),
    n_no_registrados = sum(!registrados, na.rm = TRUE),
    tokens_no_registrados = unique(a$token[!registrados]),
    roles = as.data.frame(table(a$rol_funcional, useNA = "ifany"), stringsAsFactors = FALSE),
    metodos = if ("metodo_coincidencia" %in% names(a)) as.data.frame(table(a$metodo_coincidencia, useNA = "ifany"), stringsAsFactors = FALSE) else data.frame()
  )
}

#' Detectar emergencias semanticas desde PLN
#'
#' Usa Lexico.DSNeuralRNAS para detectar unidades textuales no resueltas o
#' candidatas a frontera semantica/evolutiva.
#'
#' @details
#' Traslada al proyecto PLN la logica de emergencia semantica evolutiva de `Lexico.DSNeuralRNAS`.
#' Las unidades no resueltas se conservan como fronteras interpretativas o candidatas a nuevas clases, no solo como errores.
#'
#' @examples
#' if (requireNamespace("Lexico.DSNeuralRNAS", quietly = TRUE)) {
#'   dic <- cargar_diccionarios_pln()
#'   detectar_emergencias_pln("La metacalma llega", dic)
#' }
#'
#' @param texto Cadena de texto.
#' @param diccionarios Lista de diccionarios. Si es NULL, se cargan desde Lexico.DSNeuralRNAS.
#' @return Data frame de emergencias semanticas.
#' @export
detectar_emergencias_pln <- function(texto, diccionarios = NULL) {
  if (is.null(diccionarios)) diccionarios <- cargar_diccionarios_pln()
  f <- .pln_obtener_funcion_lexico("detectar_emergencia_semantica_ds")
  f(texto, diccionarios)
}
