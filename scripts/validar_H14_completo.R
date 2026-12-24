# RStudio source or Rscript --vanilla script.R RUN_DIRECTORY.
h14_validacion_completa <- function() {
  args <- commandArgs(trailingOnly=TRUE)
  base <- Sys.getenv("LSS_ROOT","/Users/rubenmorevalencia/Desktop/vMAR_LSS_Proyecto")
  run <- if(nzchar(Sys.getenv("LSS_H14_RUN"))) Sys.getenv("LSS_H14_RUN") else
    if(length(args)) args[1] else readLines(file.path(base,".h14-validation","latest.txt"),warn=FALSE)[1]
  run <- normalizePath(run,mustWork=TRUE)
  stopifnot(file.exists(file.path(run,"C_PASS.txt")))
  old <- getwd()
  old14 <- Sys.getenv("LSS_H14_RUN",unset=NA_character_)
  old13 <- Sys.getenv("LSS_H13_RUN",unset=NA_character_)
  ok <- FALSE
  state <- file.path(run,"H14_ULTIMO_ESTADO.txt")
  writeLines("IN_PROGRESS",state)
  on.exit({
    if(!ok) writeLines("FAIL",state)
    setwd(old)
    if(is.na(old14)) Sys.unsetenv("LSS_H14_RUN") else Sys.setenv(LSS_H14_RUN=old14)
    if(is.na(old13)) Sys.unsetenv("LSS_H13_RUN") else Sys.setenv(LSS_H13_RUN=old13)
  },add=TRUE)
  Sys.setenv(LSS_H14_RUN=run,LSS_H13_RUN=run)
  setwd(file.path(run,"vMAR.LSS.PLN"))
  source("scripts/validar_H14.R",encoding="UTF-8",local=new.env(parent=globalenv()))
  source("scripts/validar_H13_completo.R",encoding="UTF-8",local=new.env(parent=globalenv()))
  writeLines(c("H14_C_R_H13_H05_PASS",paste("R",getRversion()),R.version$platform),
             file.path(run,"H14_COMPLETO_PASS.txt"))
  writeLines("PASS",state)
  ok <- TRUE
  cat("H14 C + R + regresiones H13/H05 PASS\n")
}
h14_validacion_completa()
