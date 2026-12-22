#' Normalizar texto para analisis lexico-semantico
#' @param texto Cadena de texto.
#' @param quitar_tildes Logico. Si TRUE elimina tildes para facilitar coincidencias.
#' @export
normalizar_texto_ds <- function(texto, quitar_tildes = TRUE) {
  if (length(texto) == 0 || is.na(texto[1])) return("")
  x <- paste(texto, collapse = " ")
  x <- enc2utf8(x)
  x <- tolower(x)
  if (quitar_tildes) {
    # Normalizacion explicita de tildes para evitar diferencias de iconv entre sistemas.
    x <- chartr(
      old = "áéíóúüñÁÉÍÓÚÜÑ",
      new = "aeiouunAEIOUUN",
      x = x
    )
    x <- iconv(x, from = "UTF-8", to = "ASCII//TRANSLIT", sub = "")
  }
  x <- gsub("[¿?¡!;:,.()\\[\\]{}\"']", " ", x, perl = TRUE)
  x <- gsub("[-_/]", " ", x, perl = TRUE)
  x <- gsub("\\s+", " ", x, perl = TRUE)
  trimws(x)
}

.normalizar_vector_ds <- function(x, quitar_tildes = TRUE) {
  vapply(as.character(x), normalizar_texto_ds, character(1), quitar_tildes = quitar_tildes, USE.NAMES = FALSE)
}

#' Tokenizar texto normalizado
#' @export
tokenizar_texto_ds <- function(texto, quitar_tildes = TRUE) {
  x <- normalizar_texto_ds(texto, quitar_tildes = quitar_tildes)
  if (!nzchar(x)) return(character(0))
  unlist(strsplit(x, "\\s+", perl = TRUE), use.names = FALSE)
}

.preparar_diccionario_integrado_ds <- function(diccionarios = cargar_diccionarios_ds()) {
  lexico <- diccionarios$lexico
  sem <- diccionarios$semantico
  fun <- diccionarios$funcional
  df <- merge(lexico, sem, by = c("id_palabra", "lema"), all.x = TRUE, suffixes = c("", "_sem"))
  df <- merge(df, fun, by = c("id_palabra", "lema"), all.x = TRUE, suffixes = c("", "_fun"))
  df
}

#' Buscar una palabra en el diccionario lexico-semantico integrado
#' @export
buscar_palabra_ds <- function(palabra, diccionarios = cargar_diccionarios_ds()) {
  integ <- .preparar_diccionario_integrado_ds(diccionarios)
  p <- normalizar_texto_ds(palabra)
  integ$palabra_norm <- .normalizar_vector_ds(integ$palabra)
  integ$lema_norm <- .normalizar_vector_ds(integ$lema)
  res <- integ[integ$palabra_norm == p | integ$lema_norm == p, , drop = FALSE]
  res$palabra_norm <- NULL
  res$lema_norm <- NULL
  res
}


#' Normalizar una forma observada con tabla de variantes y reglas prudentes
#'
#' Devuelve una lista con la forma observada, el lema resuelto, el metodo de coincidencia
#' y, cuando existe, el id_palabra asociado.
#' @export
resolver_forma_lexica_ds <- function(token, diccionarios = cargar_diccionarios_ds(), quitar_tildes = TRUE) {
  tk <- normalizar_texto_ds(token, quitar_tildes = quitar_tildes)
  lexico <- diccionarios$lexico
  variantes <- diccionarios$variantes
  lexico$palabra_norm <- .normalizar_vector_ds(lexico$palabra, quitar_tildes = quitar_tildes)
  lexico$lema_norm <- .normalizar_vector_ds(lexico$lema, quitar_tildes = quitar_tildes)

  # Primero se prioriza la coincidencia exacta con la forma observada.
  # Esto evita que una forma flexionada registrada como palabra, por ejemplo
  # "llego", sea resuelta antes por el lema general "llegar" y pierda
  # su rol funcional especifico dentro de la matriz trazable.
  hit_palabra <- lexico[lexico$palabra_norm == tk, , drop = FALSE]
  if (nrow(hit_palabra) > 0) {
    return(list(forma = tk, lema = hit_palabra$lema[1], id_palabra = hit_palabra$id_palabra[1], metodo = "directo", regla = "coincidencia_palabra_lexico"))
  }

  hit_lema <- lexico[lexico$lema_norm == tk, , drop = FALSE]
  if (nrow(hit_lema) > 0) {
    return(list(forma = tk, lema = hit_lema$lema[1], id_palabra = hit_lema$id_palabra[1], metodo = "directo", regla = "coincidencia_lema_lexico"))
  }

  if (!is.null(variantes) && nrow(variantes) > 0) {
    variantes$forma_norm <- .normalizar_vector_ds(variantes$forma, quitar_tildes = quitar_tildes)
    vh <- variantes[variantes$forma_norm == tk, , drop = FALSE]
    if (nrow(vh) > 0) {
      return(list(forma = tk, lema = vh$lema[1], id_palabra = vh$id_palabra[1], metodo = "variante", regla = vh$regla[1]))
    }
  }

  candidatos <- character(0)
  if (grepl("ces$", tk)) candidatos <- c(candidatos, sub("ces$", "z", tk))
  if (grepl("es$", tk) && nchar(tk) > 3) candidatos <- c(candidatos, sub("es$", "", tk))
  if (grepl("s$", tk) && nchar(tk) > 2) candidatos <- c(candidatos, sub("s$", "", tk))
  if (grepl("as$", tk) && nchar(tk) > 3) candidatos <- c(candidatos, sub("as$", "o", tk), sub("as$", "a", tk))
  if (grepl("os$", tk) && nchar(tk) > 3) candidatos <- c(candidatos, sub("os$", "o", tk))
  if (grepl("a$", tk) && nchar(tk) > 2) candidatos <- c(candidatos, sub("a$", "o", tk))
  candidatos <- unique(candidatos[nzchar(candidatos)])
  if (length(candidatos) > 0) {
    for (cand in candidatos) {
      hit2 <- lexico[lexico$palabra_norm == cand | lexico$lema_norm == cand, , drop = FALSE]
      if (nrow(hit2) > 0) {
        return(list(forma = tk, lema = hit2$lema[1], id_palabra = hit2$id_palabra[1], metodo = "regla_flexion", regla = "plural_genero_prudente"))
      }
    }
  }
  list(forma = tk, lema = NA_character_, id_palabra = NA_character_, metodo = "no_registrado", regla = "sin_coincidencia")
}

#' Analizar texto con diccionarios DSNeuralRNAS
#' @export
analizar_texto_ds <- function(texto, diccionarios = cargar_diccionarios_ds(), quitar_tildes = TRUE) {
  tokens <- tokenizar_texto_ds(texto, quitar_tildes = quitar_tildes)
  if (length(tokens) == 0) {
    return(data.frame(token = character(), posicion = integer(), registrado = logical(), stringsAsFactors = FALSE))
  }
  integ <- .preparar_diccionario_integrado_ds(diccionarios)
  integ$palabra_norm <- .normalizar_vector_ds(integ$palabra)
  integ$lema_norm <- .normalizar_vector_ds(integ$lema)
  out <- lapply(seq_along(tokens), function(i) {
    tk <- tokens[i]
    resuelto <- resolver_forma_lexica_ds(tk, diccionarios = diccionarios, quitar_tildes = quitar_tildes)
    if (is.na(resuelto$id_palabra) || !nzchar(as.character(resuelto$id_palabra))) {
      hit <- integ[FALSE, , drop = FALSE]
    } else {
      hit <- integ[integ$id_palabra == resuelto$id_palabra, , drop = FALSE]
    }
    if (nrow(hit) == 0) {
      data.frame(
        token = tk, posicion = i, registrado = FALSE, lema = NA_character_,
        categoria_gramatical = NA_character_, tipo_semantico = NA_character_, dominio = NA_character_,
        polaridad = NA_character_, emocion_asociada = NA_character_, rol_funcional = NA_character_,
        tipo_dinamico = NA_character_, peso_semantico = NA_character_, peso_funcional = NA_character_,
        procesar_como_stopword = NA_character_, evidencia = FALSE,
        metodo_coincidencia = resuelto$metodo, regla_flexion = resuelto$regla, stringsAsFactors = FALSE
      )
    } else {
      h <- hit[1, , drop = FALSE]
      data.frame(
        token = tk, posicion = i, registrado = TRUE, lema = h$lema,
        categoria_gramatical = h$categoria_gramatical, tipo_semantico = h$tipo_semantico,
        dominio = h$dominio, polaridad = h$polaridad, emocion_asociada = h$emocion_asociada,
        rol_funcional = h$rol_funcional, tipo_dinamico = h$tipo_dinamico,
        peso_semantico = h$peso_semantico, peso_funcional = h$peso_funcional,
        procesar_como_stopword = h$procesar_como_stopword,
        evidencia = h$peso_semantico %in% c("alto", "medio") && h$procesar_como_stopword != "si",
        metodo_coincidencia = resuelto$metodo, regla_flexion = resuelto$regla, stringsAsFactors = FALSE
      )
    }
  })
  do.call(rbind, out)
}

#' Detectar palabras no registradas en un texto
#' @export
palabras_no_registradas_ds <- function(texto, diccionarios = cargar_diccionarios_ds()) {
  a <- analizar_texto_ds(texto, diccionarios)
  unique(a$token[!a$registrado])
}

