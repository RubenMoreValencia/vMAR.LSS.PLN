# Source in RStudio or run with Rscript --vanilla script.R RUN_DIRECTORY.
h13_validacion_completa <- function() {
  args <- commandArgs(trailingOnly=TRUE)
  base <- Sys.getenv("LSS_ROOT","/Users/rubenmorevalencia/Desktop/vMAR_LSS_Proyecto")
  run_dir <- if (nzchar(Sys.getenv("LSS_H13_RUN"))) Sys.getenv("LSS_H13_RUN") else if (length(args)) args[1] else readLines(file.path(base,".h13-validation","latest.txt"),warn=FALSE)[1]
  run_dir <- normalizePath(run_dir,mustWork=TRUE)
  stopifnot(file.exists(file.path(run_dir,"C_PASS.txt")))
  old <- getwd()
  old_env <- Sys.getenv("LSS_H13_RUN",unset=NA_character_)
  on.exit({
    setwd(old)
    if(is.na(old_env)) Sys.unsetenv("LSS_H13_RUN") else Sys.setenv(LSS_H13_RUN=old_env)
  },add=TRUE)
  Sys.setenv(LSS_H13_RUN=run_dir)
  setwd(file.path(run_dir,"vMAR.LSS.PLN"))
  source("scripts/validar_H13.R",encoding="UTF-8",local=new.env(parent=globalenv()))
  source("scripts/validar_H05_R1.R",encoding="UTF-8",local=globalenv())
  writeLines(c("H13_C_R_H05_PASS",paste("R",getRversion()),R.version$platform),
             file.path(run_dir,"H13_COMPLETO_PASS.txt"))
  cat("H13 C + R + regresión H05 PASS\n")
}
h13_validacion_completa()
