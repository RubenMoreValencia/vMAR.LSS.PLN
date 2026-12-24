h17_validacion_completa <- function() {
  args <- commandArgs(trailingOnly=TRUE)
  base <- Sys.getenv("LSS_ROOT","/Users/rubenmorevalencia/Desktop/vMAR_LSS_Proyecto")
  run <- if(nzchar(Sys.getenv("LSS_H17_RUN"))) Sys.getenv("LSS_H17_RUN") else
    if(length(args)) args[1] else readLines(file.path(base,".h17-validation","latest.txt"),warn=FALSE)[1]
  run <- normalizePath(run,mustWork=TRUE)
  stopifnot(file.exists(file.path(run,"C_PASS.txt")))
  old <- getwd(); keys <- c("LSS_H16_RUN","LSS_H17_RUN"); oldenv <- Sys.getenv(keys,unset=NA_character_)
  state <- file.path(run,"H17_ULTIMO_ESTADO.txt"); ok <- FALSE
  writeLines("IN_PROGRESS",state)
  on.exit({
    if(!ok) writeLines("FAIL",state)
    setwd(old)
    for(i in seq_along(keys)) {
      if(is.na(oldenv[i])) Sys.unsetenv(keys[i]) else do.call(Sys.setenv,as.list(setNames(oldenv[i],keys[i])))
    }
  },add=TRUE)
  Sys.setenv(LSS_H17_RUN=run)
  source(file.path(run,"vMAR.LSS.Expansion","scripts","validar_H17.R"),local=new.env(parent=globalenv()))
  Sys.setenv(LSS_H16_RUN=run)
  source(file.path(run,"vMAR.LSS.PLN","scripts","validar_H16_completo.R"),local=new.env(parent=globalenv()))
  writeLines("H17_C_R_REGRESIONES_H16_H06_H15_H14_H13_H05_PASS",file.path(run,"H17_COMPLETO_PASS.txt"))
  writeLines("PASS",state);ok <- TRUE
  cat("H17 C + R + regresiones H16/H06/H15/H14/H13/H05 PASS\n")
}
h17_validacion_completa()
