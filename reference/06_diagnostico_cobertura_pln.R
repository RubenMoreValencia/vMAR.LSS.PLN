#' Diagnosticar cobertura lexica de un texto en PLN.DSNeuralRNAS
#'
#' Evalua como un texto fue resuelto por la capa lexica procedente de
#' `Lexico.DSNeuralRNAS`. La funcion resume tokens registrados, no registrados,
#' coincidencias directas, variantes, reglas de flexion y posibles emergencias
#' semanticas.
#'
#' @details
#' Esta funcion no reemplaza a `Lexico.DSNeuralRNAS`; la usa como infraestructura
#' de resolucion lexica. Su utilidad dentro de `PLN.DSNeuralRNAS` es decidir si el
#' texto esta suficientemente cubierto para responder preguntas o si requiere
#' curacion previa del diccionario. Cuando `Lexico.DSNeuralRNAS` dispone de
#' `detectar_emergencia_semantica_ds()`, se incorpora una tabla de emergencias
#' candidatas para apoyar la evolucion semantica del ecosistema.
#'
#' @param texto Cadena de texto en español general.
#' @param diccionarios Lista de diccionarios. Si es `NULL`, se cargan con
#'   [cargar_diccionarios_pln()].
#' @return Lista con resumen de cobertura, tokens no registrados, conteo por
#'   metodo de coincidencia y emergencias semanticas si estan disponibles.
#' @examples
#' if (requireNamespace("Lexico.DSNeuralRNAS", quietly = TRUE)) {
#'   dic <- cargar_diccionarios_pln()
#'   diagnosticar_cobertura_pln("La metacalma nace despues de la lluvia", dic)
#' }
#' @export
diagnosticar_cobertura_pln <- function(texto, diccionarios = NULL) {
  if (is.null(diccionarios)) diccionarios <- cargar_diccionarios_pln()
  a <- analizar_texto_pln(texto, diccionarios)
  if (!nrow(a)) {
    return(list(
      n_tokens = 0L,
      n_registrados = 0L,
      n_no_registrados = 0L,
      tokens_no_registrados = character(0),
      por_metodo = data.frame(),
      emergencias = data.frame()
    ))
  }
  registrados <- !is.na(a$registrado) & a$registrado
  no_reg <- unique(a$token[!registrados])
  no_reg <- no_reg[!is.na(no_reg)]

  por_metodo <- if ("metodo_coincidencia" %in% names(a)) {
    as.data.frame(table(a$metodo_coincidencia), stringsAsFactors = FALSE)
  } else {
    data.frame(Var1 = character(0), Freq = integer(0))
  }
  names(por_metodo) <- c("metodo_coincidencia", "n")

  emergencias <- data.frame()
  if (requireNamespace("Lexico.DSNeuralRNAS", quietly = TRUE) &&
      "detectar_emergencia_semantica_ds" %in% getNamespaceExports("Lexico.DSNeuralRNAS")) {
    emergencias <- tryCatch(
      Lexico.DSNeuralRNAS::detectar_emergencia_semantica_ds(texto, diccionarios),
      error = function(e) data.frame()
    )
  }

  list(
    n_tokens = nrow(a),
    n_registrados = sum(registrados, na.rm = TRUE),
    n_no_registrados = length(no_reg),
    tokens_no_registrados = no_reg,
    por_metodo = por_metodo,
    emergencias = emergencias,
    cobertura = if (nrow(a) > 0) sum(registrados, na.rm = TRUE) / nrow(a) else NA_real_,
    recomendacion = if (length(no_reg)) {
      "Revisar tokens no registrados y decidir si son variantes, errores, emergencias o nuevas clases."
    } else {
      "Cobertura lexica completa para el texto analizado."
    }
  )
}

#' Generar insumos de curacion PLN
#'
#' Produce una plantilla de curacion a partir de los tokens no registrados de un
#' texto, reutilizando las capacidades de `Lexico.DSNeuralRNAS` cuando estan
#' disponibles.
#'
#' @details
#' Esta funcion es una puerta operativa entre `PLN.DSNeuralRNAS` y la evolucion
#' de `Lexico.DSNeuralRNAS`. Permite que una prueba de poema, pregunta o texto
#' narrativo genere insumos de curacion sin editar manualmente los diccionarios.
#'
#' @param texto Cadena de texto.
#' @param diccionarios Lista de diccionarios.
#' @return Data frame con plantilla de curacion.
#' @examples
#' if (requireNamespace("Lexico.DSNeuralRNAS", quietly = TRUE)) {
#'   dic <- cargar_diccionarios_pln()
#'   generar_insumos_curacion_pln("La metacalma nace", dic)
#' }
#' @export
generar_insumos_curacion_pln <- function(texto, diccionarios = NULL) {
  if (is.null(diccionarios)) diccionarios <- cargar_diccionarios_pln()
  if (requireNamespace("Lexico.DSNeuralRNAS", quietly = TRUE) &&
      "plantilla_no_registradas_ds" %in% getNamespaceExports("Lexico.DSNeuralRNAS")) {
    return(Lexico.DSNeuralRNAS::plantilla_no_registradas_ds(texto, diccionarios))
  }
  diag <- diagnosticar_cobertura_pln(texto, diccionarios)
  data.frame(
    palabra = diag$tokens_no_registrados,
    lema = diag$tokens_no_registrados,
    categoria_gramatical = "otro",
    tipo_semantico = "otro",
    dominio = "general",
    rol_funcional = "sin_rol",
    observacion = "pendiente_curacion_pln",
    stringsAsFactors = FALSE
  )
}
