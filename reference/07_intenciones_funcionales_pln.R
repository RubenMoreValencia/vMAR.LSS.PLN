#' Normalizar pregunta para PLN.DSNeuralRNAS
#'
#' Convierte una pregunta a una forma simple, en minusculas, sin tildes ni signos
#' principales. Esta normalizacion permite detectar intenciones funcionales aunque
#' la capa lexica base no tenga una plantilla exacta para cada formulacion.
#'
#' @details
#' La normalizacion no interpreta semanticamente por si sola; solo prepara la cadena
#' para aplicar reglas prudentes de intencion. Es una capa auxiliar para que preguntas
#' como "Que senales dinamicas aparecen?" o "Que palabras funcionan como contexto?"
#' activen el modulo funcional correcto.
#'
#' @param pregunta Cadena de pregunta.
#' @return Cadena normalizada.
#' @examples
#' normalizar_pregunta_pln("¿Qué señales dinámicas aparecen?")
#' @export
normalizar_pregunta_pln <- function(pregunta) {
  x <- paste(pregunta, collapse = " ")
  x <- tolower(x)
  x <- iconv(x, from = "", to = "ASCII//TRANSLIT")
  x <- gsub("[^a-z0-9_ ]+", " ", x)
  x <- gsub("\\s+", " ", x)
  trimws(x)
}

.pln_detectar_intencion_funcional <- function(pregunta) {
  p <- normalizar_pregunta_pln(pregunta)

  if (grepl("senal(es)? dinamica(s)?|dinamica(s)? aparecen|componentes dinamicos|senales de cambio", p)) {
    return(list(
      intencion = "senales_dinamicas",
      modulo_activado = "modulo_senales_dinamicas",
      tipo_respuesta = "senales_dinamicas",
      requiere_evidencia = "si",
      nivel_dificultad = "medio"
    ))
  }

  if (grepl("relacion(es)?|vinculo(s)?|relaciones aparecen|vinculos aparecen", p)) {
    return(list(
      intencion = "relaciones",
      modulo_activado = "modulo_relaciones_textuales",
      tipo_respuesta = "relaciones",
      requiere_evidencia = "si",
      nivel_dificultad = "alto"
    ))
  }

  if (grepl("temporal|tiempo|antes|despues|luego|durante|secuencia", p)) {
    return(list(
      intencion = "temporalidad",
      modulo_activado = "modulo_temporalidad_textual",
      tipo_respuesta = "temporalidad",
      requiere_evidencia = "si",
      nivel_dificultad = "medio"
    ))
  }

  if (grepl("trayectoria|ruta del texto|proceso presenta|recorrido", p)) {
    return(list(
      intencion = "trayectoria",
      modulo_activado = "modulo_trayectoria_textual",
      tipo_respuesta = "trayectoria",
      requiere_evidencia = "si",
      nivel_dificultad = "medio"
    ))
  }

  if (grepl("evidencia|sostiene la respuesta|fundamenta|respalda|funcionan como evidencia|palabras funcionan como evidencia|soporte", p)) {
    return(list(
      intencion = "evidencia",
      modulo_activado = "modulo_evidencia_textual",
      tipo_respuesta = "evidencia",
      requiere_evidencia = "si",
      nivel_dificultad = "medio"
    ))
  }

  if (grepl("contexto|contextual|marco|entorno|funcionan como contexto|palabras funcionan como contexto", p)) {
    return(list(
      intencion = "contexto",
      modulo_activado = "modulo_contexto_textual",
      tipo_respuesta = "contexto",
      requiere_evidencia = "si",
      nivel_dificultad = "medio"
    ))
  }

  if (grepl("causa|causal|por que|porque|debido|provoca|produce|genera|causa el cambio", p)) {
    return(list(
      intencion = "causalidad",
      modulo_activado = "modulo_relacion_causal",
      tipo_respuesta = "relacion_causal",
      requiere_evidencia = "si",
      nivel_dificultad = "alto"
    ))
  }

  if (grepl("contraste|contrasta|opone|diferencia|tension|pero|aunque|sin embargo", p)) {
    return(list(
      intencion = "contraste",
      modulo_activado = "modulo_contraste_textual",
      tipo_respuesta = "contraste",
      requiere_evidencia = "si",
      nivel_dificultad = "alto"
    ))
  }

  if (grepl("memoria|recuerda|conserva|guarda", p)) {
    return(list(
      intencion = "memoria",
      modulo_activado = "modulo_memoria_textual",
      tipo_respuesta = "memoria",
      requiere_evidencia = "si",
      nivel_dificultad = "medio"
    ))
  }

  NULL
}

#' Resolver intencion funcional de pregunta PLN
#'
#' Complementa la clasificacion de pregunta procedente de Lexico.DSNeuralRNAS con
#' reglas funcionales propias de PLN.DSNeuralRNAS para contexto, evidencia,
#' trayectoria, senales dinamicas, causalidad, contraste y memoria.
#'
#' @details
#' Esta funcion no reemplaza el diccionario de preguntas. Lo refina cuando la
#' pregunta contiene una senal funcional clara. Su proposito es evitar que preguntas
#' relacionales sean clasificadas como gramaticales, resumen o dsneuralrnas cuando
#' en realidad piden contexto, evidencia, trayectoria o senales dinamicas.
#'
#' @param pregunta Cadena de pregunta.
#' @param clasificacion_base Lista base de clasificacion de pregunta antes del refinamiento funcional.
#' @return Lista con intencion funcional refinada.
#' @examples
#' resolver_intencion_funcional_pln("Que senales dinamicas aparecen?")
#' @export
resolver_intencion_funcional_pln <- function(pregunta, clasificacion_base = NULL) {
  refinada <- .pln_detectar_intencion_funcional(pregunta)
  if (!is.null(refinada)) return(refinada)

  if (is.null(clasificacion_base)) {
    return(list(
      intencion = NA_character_,
      modulo_activado = NA_character_,
      tipo_respuesta = NA_character_,
      requiere_evidencia = NA_character_,
      nivel_dificultad = NA_character_
    ))
  }

  clasificacion_base
}
