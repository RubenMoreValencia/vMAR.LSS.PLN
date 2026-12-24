h15_validacion_completa <- function() {
  args <- commandArgs(trailingOnly=TRUE)
  base <- Sys.getenv("LSS_ROOT","/Users/rubenmorevalencia/Desktop/vMAR_LSS_Proyecto")
  run <- if(nzchar(Sys.getenv("LSS_H15_RUN"))) Sys.getenv("LSS_H15_RUN") else
    if(length(args)) args[1] else readLines(file.path(base,".h15-validation","latest.txt"),warn=FALSE)[1]
  run <- normalizePath(run,mustWork=TRUE)
  stopifnot(file.exists(file.path(run,"C_PASS.txt")))
  old <- getwd()
  keys <- c("LSS_H15_RUN","LSS_H14_RUN","LSS_H13_RUN")
  oldenv <- Sys.getenv(keys,unset=NA_character_)
  state <- file.path(run,"H15_ULTIMO_ESTADO.txt")
  ok <- FALSE
  writeLines("IN_PROGRESS",state)
  on.exit({
    if(!ok) writeLines("FAIL",state)
    setwd(old)
    for(i in seq_along(keys)) {
      if(is.na(oldenv[i])) Sys.unsetenv(keys[i]) else do.call(Sys.setenv,as.list(setNames(oldenv[i],keys[i])))
    }
  },add=TRUE)
  Sys.setenv(LSS_H15_RUN=run,LSS_H14_RUN=run,LSS_H13_RUN=run)
  setwd(file.path(run,"vMAR.LSS.PLN"))
  source("scripts/validar_H15.R",encoding="UTF-8",local=new.env(parent=globalenv()))
  source("scripts/validar_H14_completo.R",encoding="UTF-8",local=new.env(parent=globalenv()))
  writeLines(c("H15_C_R_H14_H13_H05_PASS",paste("R",getRversion()),R.version$platform),
             file.path(run,"H15_COMPLETO_PASS.txt"))
  writeLines("PASS",state)
  ok <- TRUE
  cat("H15 C + R + regresiones H14/H13/H05 PASS\n")
}
h15_validacion_completa()
