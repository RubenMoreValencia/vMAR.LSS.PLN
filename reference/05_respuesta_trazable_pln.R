.pln_tokens_limpios <- function(x) {
  x <- unique(as.character(x))
  x <- x[!is.na(x) & nzchar(x)]
  x
}

.pln_col_logico <- function(x, columna, defecto = FALSE) {
  if (is.null(x) || !is.data.frame(x) || !(columna %in% names(x))) {
    return(rep(defecto, ifelse(is.null(x), 0L, nrow(x))))
  }
  as.logical(x[[columna]])
}

.pln_filtrar_patron <- function(a, columnas, patron) {
  if (!nrow(a)) return(a[FALSE, , drop = FALSE])
  idx <- rep(FALSE, nrow(a))
  for (col in columnas) {
    if (col %in% names(a)) {
      idx <- idx | grepl(patron, as.character(a[[col]]), ignore.case = TRUE)
    }
  }
  a[idx & !is.na(idx), , drop = FALSE]
}

.pln_filtrar_contexto_relevante <- function(a) {
  if (!nrow(a)) return(a[FALSE, , drop = FALSE])
  roles <- .pln_col(a, "rol_funcional")
  tipos <- .pln_col(a, "tipo_semantico")
  dominios <- .pln_col(a, "dominio")
  pesos <- .pln_col(a, "peso_semantico")
  stopw <- .pln_col(a, "procesar_como_stopword")
  idx <- grepl("contexto", roles, ignore.case = TRUE) |
    grepl("naturaleza|espacio", tipos, ignore.case = TRUE) |
    grepl("naturaleza|ambiente|social|academico|aprendizaje", dominios, ignore.case = TRUE)
  idx <- idx & !grepl("marcador_referencial|operador_adicion", roles, ignore.case = TRUE)
  idx <- idx & !(tolower(stopw) %in% c("si", "sí", "parcial") & tolower(pesos) == "bajo")
  a[idx & !is.na(idx), , drop = FALSE]
}

#' Construir trayectoria interpretativa PLN
#'
#' Organiza una lectura textual en componentes interpretativos: estado inicial,
#' transiciones, contexto, evidencias y cambio final. Esta funcion no aprende una
#' memoria dinamica; prepara una salida trazable para la futura UDT-MT.
#'
#' @details
#' Construye una trayectoria interpretativa sin afirmar memoria dinamica. Separa estado inicial, transiciones,
#' contexto, evidencia y cambio final. La salida prepara estructuras que luego podran convertirse en stocks y flujos UDT-MT.
#'
#' @examples
#' if (requireNamespace("Lexico.DSNeuralRNAS", quietly = TRUE)) {
#'   dic <- cargar_diccionarios_pln()
#'   construir_trayectoria_pln("La calma llega despues de la lluvia", "Que cambia en el texto?", dic)
#' }
#'
#' @param texto Cadena de texto.
#' @param pregunta Cadena de pregunta.
#' @param diccionarios Lista de diccionarios. Si es NULL, se cargan desde Lexico.DSNeuralRNAS.
#' @return Lista con componentes de trayectoria interpretativa.
#' @export
construir_trayectoria_pln <- function(texto, pregunta, diccionarios = NULL) {
  if (is.null(diccionarios)) diccionarios <- cargar_diccionarios_pln()
  a <- analizar_texto_pln(texto, diccionarios)
  clas <- clasificar_pregunta_pln(pregunta, diccionarios)
  if (!nrow(a)) {
    return(list(
      intencion = clas$intencion,
      estado_inicial = character(0),
      transiciones = character(0),
      contexto = character(0),
      evidencia = character(0),
      cambio_final = character(0),
      lectura = "No se encontraron tokens suficientes para construir una trayectoria interpretativa."
    ))
  }

  estados <- .pln_filtrar_patron(a, c("rol_funcional", "tipo_dinamico"), "stock|estado|afectivo|memoria")
  transiciones <- .pln_filtrar_patron(a, c("rol_funcional", "tipo_semantico"), "flujo|transicion|transformacion|tiempo|accion")
  contexto <- .pln_filtrar_contexto_relevante(a)
  evidencia <- a[.pln_col_logico(a, "evidencia", FALSE), , drop = FALSE]

  flujo_transformacion <- .pln_filtrar_patron(a, c("rol_funcional", "tipo_semantico"), "flujo_transformacion|transformacion")

  estado_inicial <- .pln_tokens_limpios(head(estados$token, 3))
  tokens_transicion <- .pln_tokens_limpios(transiciones$token)
  tokens_contexto <- .pln_tokens_limpios(contexto$token)
  tokens_evidencia <- .pln_tokens_limpios(evidencia$token)
  cambio_final <- .pln_tokens_limpios(tail(flujo_transformacion$token, 2))

  if (!length(cambio_final) && length(tokens_transicion)) {
    cambio_final <- tail(tokens_transicion, 1)
  }

  partes <- character(0)
  if (length(estado_inicial)) partes <- c(partes, paste0("estado o condicion inicial: ", paste(estado_inicial, collapse = ", ")))
  if (length(tokens_transicion)) partes <- c(partes, paste0("transicion o flujo textual: ", paste(tokens_transicion, collapse = ", ")))
  if (length(tokens_contexto)) partes <- c(partes, paste0("contexto: ", paste(tokens_contexto, collapse = ", ")))
  if (length(cambio_final)) partes <- c(partes, paste0("cambio final sugerido: ", paste(cambio_final, collapse = ", ")))

  lectura <- if (length(partes)) {
    paste(partes, collapse = " | ")
  } else {
    "La trayectoria interpretativa requiere mayor evidencia o ampliacion del diccionario."
  }

  list(
    intencion = clas$intencion,
    modulo_activado = clas$modulo_activado,
    estado_inicial = estado_inicial,
    transiciones = tokens_transicion,
    contexto = tokens_contexto,
    evidencia = tokens_evidencia,
    cambio_final = cambio_final,
    lectura = lectura
  )
}

#' Generar respuesta trazable PLN
#'
#' Produce una respuesta mas explicativa que la respuesta basica, incorporando
#' estado inicial, transiciones, contexto, evidencia y cambio final cuando estos
#' componentes pueden resolverse desde la matriz lexico-semantica.
#'
#' @details
#' Produce una respuesta expandida que explica la transformacion textual mediante evidencia y trayectoria interpretativa.
#' Es una respuesta basada en reglas trazables, no una LSTM ni un modelo generativo. Su salida es base para UDT-MT.
#'
#' @examples
#' if (requireNamespace("Lexico.DSNeuralRNAS", quietly = TRUE)) {
#'   dic <- cargar_diccionarios_pln()
#'   responder_trazable_pln("La calma llega despues de la lluvia", "Que cambia en el texto?", dic)
#' }
#'
#' @param texto Cadena de texto.
#' @param pregunta Cadena de pregunta.
#' @param diccionarios Lista de diccionarios. Si es NULL, se cargan desde Lexico.DSNeuralRNAS.
#' @return Lista con respuesta trazable y trayectoria interpretativa.
#' @export
responder_trazable_pln <- function(texto, pregunta, diccionarios = NULL) {
  if (is.null(diccionarios)) diccionarios <- cargar_diccionarios_pln()
  clas <- clasificar_pregunta_pln(pregunta, diccionarios)
  ev <- extraer_evidencia_pln(texto, pregunta, diccionarios)
  tray <- construir_trayectoria_pln(texto, pregunta, diccionarios)

  evidencia_tokens <- .pln_tokens_limpios(ev$token)

  if (!length(evidencia_tokens)) {
    respuesta <- "No se encontro evidencia textual suficiente con la configuracion actual del diccionario."
  } else if (!is.na(clas$intencion) && clas$intencion %in% c("transformacion", "cambio")) {
    base <- "El texto puede leerse como una trayectoria de transformacion"
    if (length(tray$estado_inicial)) {
      base <- paste0(base, " que parte de ", paste(tray$estado_inicial, collapse = ", "))
    }
    if (length(tray$transiciones)) {
      base <- paste0(base, "; la transicion se apoya en ", paste(tray$transiciones, collapse = ", "))
    }
    if (length(tray$contexto)) {
      base <- paste0(base, "; el contexto aparece en ", paste(tray$contexto, collapse = ", "))
    }
    if (length(tray$cambio_final)) {
      base <- paste0(base, "; el cambio final se refuerza con ", paste(tray$cambio_final, collapse = ", "))
    }
    respuesta <- paste0(base, ".")
  } else if (!is.na(clas$intencion) && clas$intencion %in% c("emocion", "afectivo")) {
    respuesta <- paste0("La lectura afectiva se sostiene en: ", paste(evidencia_tokens, collapse = ", "), ".")
  } else if (!is.na(clas$intencion) && clas$intencion %in% c("naturaleza", "campo_semantico")) {
    respuesta <- paste0("Los elementos semanticos relevantes son: ", paste(evidencia_tokens, collapse = ", "), ".")
  } else if (!is.na(clas$intencion) && clas$intencion %in% c("contexto")) {
    respuesta <- paste0("El contexto textual relevante se sostiene en: ", paste(evidencia_tokens, collapse = ", "), ".")
  } else if (!is.na(clas$intencion) && clas$intencion %in% c("senales_dinamicas")) {
    respuesta <- paste0("Las senales dinamicas principales son: ", paste(evidencia_tokens, collapse = ", "), ".")
  } else if (!is.na(clas$intencion) && clas$intencion %in% c("evidencia")) {
    respuesta <- paste0("La evidencia textual principal es: ", paste(evidencia_tokens, collapse = ", "), ".")
  } else if (!is.na(clas$intencion) && clas$intencion %in% c("relaciones")) {
    respuesta <- paste0("La lectura de relaciones textuales se apoya en: ", paste(evidencia_tokens, collapse = ", "), ".")
  } else if (!is.na(clas$intencion) && clas$intencion %in% c("temporalidad")) {
    respuesta <- paste0("La lectura temporal se resume asi: ", tray$lectura, ".")
  } else if (!is.na(clas$intencion) && clas$intencion %in% c("trayectoria")) {
    respuesta <- paste0("La trayectoria textual se resume asi: ", tray$lectura, ".")
  } else if (!is.na(clas$intencion) && clas$intencion %in% c("causalidad")) {
    respuesta <- paste0("La posible relacion causal o de apoyo se observa en: ", paste(evidencia_tokens, collapse = ", "), ".")
  } else if (!is.na(clas$intencion) && clas$intencion %in% c("contraste")) {
    respuesta <- paste0("El posible contraste textual se sostiene en: ", paste(evidencia_tokens, collapse = ", "), ".")
  } else if (!is.na(clas$intencion) && clas$intencion %in% c("memoria")) {
    respuesta <- paste0("La memoria textual se sostiene en: ", paste(evidencia_tokens, collapse = ", "), ".")
  } else {
    respuesta <- paste0("La evidencia textual principal es: ", paste(evidencia_tokens, collapse = ", "), ".")
  }

  list(
    pregunta = pregunta,
    intencion = clas$intencion,
    modulo_activado = clas$modulo_activado,
    evidencia = ev,
    trayectoria = tray,
    respuesta = respuesta,
    ruta_respuesta = c(
      "pregunta", "intencion", "evidencia", "trayectoria_interpretativa",
      "respuesta_trazable", "base_para_udtmt"
    )
  )
}

#' Explicar respuesta PLN
#'
#' Devuelve una explicacion compacta de como se construyo la respuesta trazable.
#'
#' @details
#' Resume la forma en que se produjo la respuesta trazable. Es util para auditoria, docencia y depuracion del flujo
#' texto-pregunta-evidencia-respuesta dentro del ecosistema DSNeuralRNAS.
#'
#' @examples
#' if (requireNamespace("Lexico.DSNeuralRNAS", quietly = TRUE)) {
#'   dic <- cargar_diccionarios_pln()
#'   explicar_respuesta_pln("La calma llega despues de la lluvia", "Que cambia en el texto?", dic)
#' }
#'
#' @param texto Cadena de texto.
#' @param pregunta Cadena de pregunta.
#' @param diccionarios Lista de diccionarios. Si es NULL, se cargan desde Lexico.DSNeuralRNAS.
#' @return Lista explicativa.
#' @export
explicar_respuesta_pln <- function(texto, pregunta, diccionarios = NULL) {
  if (is.null(diccionarios)) diccionarios <- cargar_diccionarios_pln()
  resp <- responder_trazable_pln(texto, pregunta, diccionarios)
  list(
    pregunta = pregunta,
    intencion = resp$intencion,
    lectura_trayectoria = resp$trayectoria$lectura,
    respuesta = resp$respuesta,
    ruta = resp$ruta_respuesta
  )
}
