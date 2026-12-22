#' Verificar disponibilidad de Lexico.DSNeuralRNAS
#'
#' Comprueba si la libreria Lexico.DSNeuralRNAS esta disponible como espacio de nombres.
#' Esta funcion permite que PLN.DSNeuralRNAS use la resolucion lexica sin forzar una
#' dependencia dura durante la carga del paquete.
#'
#' @details
#' Esta funcion permite verificar el acoplamiento minimo con `Lexico.DSNeuralRNAS` antes de ejecutar flujos de PLN.
#' Dentro de la arquitectura, actua como control previo de dependencia y evita iniciar analisis sin resolucion lexica disponible.
#'
#' @examples
#' lexico_disponible_pln()
#'
#' @return TRUE si Lexico.DSNeuralRNAS esta disponible; FALSE en caso contrario.
#' @export
lexico_disponible_pln <- function() {
  ns <- tryCatch(asNamespace("Lexico.DSNeuralRNAS"), error = function(e) NULL)
  !is.null(ns)
}

.pln_obtener_funcion_lexico <- function(nombre) {
  ns <- tryCatch(asNamespace("Lexico.DSNeuralRNAS"), error = function(e) NULL)
  if (is.null(ns)) {
    stop(
      "Se requiere Lexico.DSNeuralRNAS. Instale o cargue primero la libreria Lexico.DSNeuralRNAS.",
      call. = FALSE
    )
  }
  if (!exists(nombre, envir = ns, mode = "function", inherits = FALSE)) {
    stop("La funcion requerida no existe en Lexico.DSNeuralRNAS: ", nombre, call. = FALSE)
  }
  get(nombre, envir = ns, mode = "function", inherits = FALSE)
}

.pln_col <- function(x, columna, defecto = NA_character_) {
  if (is.null(x) || !is.data.frame(x) || !(columna %in% names(x))) {
    return(rep(defecto, ifelse(is.null(x), 0L, nrow(x))))
  }
  x[[columna]]
}

.pln_valor_unico <- function(x, defecto = NA_character_) {
  if (length(x) == 0 || all(is.na(x))) return(defecto)
  as.character(x[which(!is.na(x))[1]])
}

#' Cargar diccionarios lexicos para PLN
#'
#' Carga los diccionarios de Lexico.DSNeuralRNAS para utilizarlos dentro de
#' PLN.DSNeuralRNAS. Esta funcion es el punto de acoplamiento entre la capa
#' de resolucion lexica y el procesamiento de texto/pregunta.
#'
#' @details
#' Carga los diccionarios administrados por `Lexico.DSNeuralRNAS` y los deja disponibles para los modulos de texto,
#' pregunta, evidencia y respuesta trazable. Es la entrada operativa desde la resolucion lexica hacia PLN.DSNeuralRNAS.
#'
#' @examples
#' if (requireNamespace("Lexico.DSNeuralRNAS", quietly = TRUE)) {
#'   dic <- cargar_diccionarios_pln()
#'   names(dic)
#' }
#'
#' @return Lista de diccionarios proveniente de Lexico.DSNeuralRNAS.
#' @export
cargar_diccionarios_pln <- function() {
  f <- .pln_obtener_funcion_lexico("cargar_diccionarios_ds")
  f()
}

#' Validar entorno base de PLN.DSNeuralRNAS
#'
#' Verifica si Lexico.DSNeuralRNAS esta disponible y, si es posible, valida
#' los diccionarios cargados.
#'
#' @details
#' Ejecuta una verificacion minima del entorno: disponibilidad de `Lexico.DSNeuralRNAS` y validacion de diccionarios.
#' Debe usarse antes de iniciar una sesion de trabajo o antes de validar una version del paquete.
#'
#' @examples
#' verificar_pln_ds()
#'
#' @return Lista con estado de disponibilidad y validacion.
#' @export
verificar_pln_ds <- function() {
  disponible <- lexico_disponible_pln()
  if (!disponible) {
    return(list(ok = FALSE, lexico_disponible = FALSE, mensaje = "Lexico.DSNeuralRNAS no esta disponible."))
  }
  dic <- cargar_diccionarios_pln()
  validar <- .pln_obtener_funcion_lexico("validar_diccionarios_ds")
  val <- validar(dic)
  list(ok = isTRUE(val$ok_global), lexico_disponible = TRUE, validacion_lexico = val)
}
