#' Extraer evidencia textual para una pregunta
#'
#' Selecciona evidencia textual a partir del analisis lexico-semantico y la
#' intencion de pregunta. Esta funcion no genera una respuesta neuronal; produce
#' evidencia trazable para una respuesta basica.
#'
#' @details
#' La evidencia se selecciona de acuerdo con la intencion detectada. Para transformacion se priorizan flujos,
#' transiciones y cambios; para emocion se priorizan stocks afectivos; para naturaleza se priorizan dominios ambientales.
#' La funcion conserva trazabilidad porque devuelve filas originales de la matriz lexico-semantica.
#'
#' @examples
#' if (requireNamespace("Lexico.DSNeuralRNAS", quietly = TRUE)) {
#'   dic <- cargar_diccionarios_pln()
#'   extraer_evidencia_pln("La calma llega despues de la lluvia", "Que cambia en el texto?", dic)
#' }
#'
#' @param texto Cadena de texto.
#' @param pregunta Cadena de pregunta.
#' @param diccionarios Lista de diccionarios. Si es NULL, se cargan desde Lexico.DSNeuralRNAS.
#' @return Data frame con evidencia sugerida.
#' @export
extraer_evidencia_pln <- function(texto, pregunta, diccionarios = NULL) {
  if (is.null(diccionarios)) diccionarios <- cargar_diccionarios_pln()
  a <- analizar_texto_pln(texto, diccionarios)
  if (!nrow(a)) return(a)
  intencion <- detectar_intencion_pln(pregunta, diccionarios)

  evidencia <- a[!is.na(a$evidencia) & a$evidencia, , drop = FALSE]

  if (!is.na(intencion)) {
    roles <- .pln_col(a, "rol_funcional")
    tipos <- .pln_col(a, "tipo_semantico")
    dominios <- .pln_col(a, "dominio")

    idx <- rep(FALSE, nrow(a))
    if (intencion %in% c("transformacion", "cambio")) {
      idx <- grepl("flujo|transicion|transformacion", roles, ignore.case = TRUE) |
        grepl("transformacion|tiempo", tipos, ignore.case = TRUE)
    } else if (intencion %in% c("emocion", "afectivo")) {
      idx <- grepl("afect|emocion|stock", roles, ignore.case = TRUE) |
        grepl("emocion", tipos, ignore.case = TRUE) |
        grepl("afectivo", dominios, ignore.case = TRUE)
    } else if (intencion %in% c("naturaleza", "campo_semantico")) {
      idx <- grepl("naturaleza|ambiente", tipos, ignore.case = TRUE) |
        grepl("naturaleza", dominios, ignore.case = TRUE)
    } else if (intencion %in% c("contexto")) {
      idx <- grepl("contexto", roles, ignore.case = TRUE) |
        grepl("naturaleza|espacio|tiempo", tipos, ignore.case = TRUE) |
        grepl("naturaleza|ambiente|temporalidad|social|academico|aprendizaje", dominios, ignore.case = TRUE)
      idx <- idx & !grepl("marcador_referencial|operador_adicion", roles, ignore.case = TRUE)
    } else if (intencion %in% c("senales_dinamicas")) {
      idx <- grepl("flujo|transformacion|accion|evidencia|stock|contexto", roles, ignore.case = TRUE) |
        grepl("transformacion|accion|aprendizaje|estado|memoria|regimen|control", tipos, ignore.case = TRUE) |
        grepl("dinamico|aprendizaje|control|afectivo", dominios, ignore.case = TRUE)
      idx <- idx & !grepl("marcador_referencial|operador_adicion", roles, ignore.case = TRUE)
    } else if (intencion %in% c("evidencia")) {
      idx <- (!is.na(a$evidencia) & a$evidencia) |
        grepl("evidencia|stock|flujo|contexto", roles, ignore.case = TRUE)
      idx <- idx & !grepl("marcador_referencial|operador_adicion", roles, ignore.case = TRUE)
    } else if (intencion %in% c("trayectoria", "relaciones", "temporalidad")) {
      idx <- grepl("stock|flujo|transicion|contexto|evidencia", roles, ignore.case = TRUE) |
        grepl("transformacion|accion|tiempo|estado|memoria|naturaleza|aprendizaje", tipos, ignore.case = TRUE)
      idx <- idx & !grepl("marcador_referencial|operador_adicion", roles, ignore.case = TRUE)
    } else if (intencion %in% c("causalidad")) {
      idx <- grepl("flujo|transformacion|transicion|evidencia|contexto", roles, ignore.case = TRUE) |
        grepl("causalidad|transformacion|accion|tiempo", tipos, ignore.case = TRUE)
      idx <- idx & !grepl("marcador_referencial", roles, ignore.case = TRUE)
    } else if (intencion %in% c("contraste")) {
      idx <- grepl("contraste|flujo|transformacion|evidencia|contexto", roles, ignore.case = TRUE) |
        grepl("contraste|transformacion|estado", tipos, ignore.case = TRUE)
      idx <- idx & !grepl("marcador_referencial", roles, ignore.case = TRUE)
    } else if (intencion %in% c("memoria")) {
      idx <- grepl("memoria|stock", roles, ignore.case = TRUE) |
        grepl("memoria|estado", tipos, ignore.case = TRUE)
    } else if (intencion %in% c("dsneuralrnas", "roles")) {
      pregunta_norm <- if (exists("normalizar_pregunta_pln")) normalizar_pregunta_pln(pregunta) else tolower(pregunta)
      if (grepl("memoria", pregunta_norm, ignore.case = TRUE)) {
        idx <- grepl("memoria|stock", roles, ignore.case = TRUE) |
          grepl("memoria|estado", tipos, ignore.case = TRUE)
      } else if (grepl("flujo|accion|transicion", pregunta_norm, ignore.case = TRUE)) {
        idx <- grepl("flujo|transicion|accion|transformacion", roles, ignore.case = TRUE) |
          grepl("accion|transformacion|tiempo", tipos, ignore.case = TRUE)
      } else {
        idx <- !is.na(roles) & roles != "" &
          !grepl("marcador_referencial|operador_adicion", roles, ignore.case = TRUE)
      }
    } else if (intencion %in% c("frecuencia", "lexico")) {
      idx <- rep(TRUE, nrow(a))
    }
    if (any(idx, na.rm = TRUE)) evidencia <- a[idx, , drop = FALSE]
  }
  evidencia
}

#' Generar respuesta basica trazable
#'
#' Genera una respuesta basica a partir de la intencion de la pregunta y de la
#' evidencia textual. No es una LSTM ni un modelo generativo; es una respuesta
#' explicativa basada en reglas trazables.
#'
#' @details
#' Genera una respuesta textual breve usando evidencia y reglas trazables. No usa modelos generativos ni memoria dinamica.
#' Su proposito es ofrecer una respuesta inicial verificable antes de pasar a la respuesta trazable expandida y a UDT-MT.
#'
#' @examples
#' if (requireNamespace("Lexico.DSNeuralRNAS", quietly = TRUE)) {
#'   dic <- cargar_diccionarios_pln()
#'   responder_basico_pln("La calma llega despues de la lluvia", "Que cambia en el texto?", dic)
#' }
#'
#' @param texto Cadena de texto.
#' @param pregunta Cadena de pregunta.
#' @param diccionarios Lista de diccionarios. Si es NULL, se cargan desde Lexico.DSNeuralRNAS.
#' @return Lista con pregunta, intencion, evidencia y respuesta.
#' @export
responder_basico_pln <- function(texto, pregunta, diccionarios = NULL) {
  if (is.null(diccionarios)) diccionarios <- cargar_diccionarios_pln()
  clas <- clasificar_pregunta_pln(pregunta, diccionarios)
  ev <- extraer_evidencia_pln(texto, pregunta, diccionarios)
  tokens <- unique(ev$token)
  tokens <- tokens[!is.na(tokens)]

  if (!length(tokens)) {
    respuesta <- "No se encontro evidencia textual suficiente con la configuracion actual del diccionario."
  } else if (!is.na(clas$intencion) && clas$intencion %in% c("transformacion", "cambio")) {
    respuesta <- paste0("El texto sugiere una transformacion apoyada en: ", paste(tokens, collapse = ", "), ".")
  } else if (!is.na(clas$intencion) && clas$intencion %in% c("emocion", "afectivo")) {
    respuesta <- paste0("La lectura afectiva se apoya en: ", paste(tokens, collapse = ", "), ".")
  } else if (!is.na(clas$intencion) && clas$intencion %in% c("naturaleza", "campo_semantico")) {
    respuesta <- paste0("Los elementos semanticos relevantes son: ", paste(tokens, collapse = ", "), ".")
  } else {
    respuesta <- paste0("La evidencia textual principal es: ", paste(tokens, collapse = ", "), ".")
  }

  list(
    pregunta = pregunta,
    intencion = clas$intencion,
    modulo_activado = clas$modulo_activado,
    evidencia = ev,
    respuesta = respuesta
  )
}
