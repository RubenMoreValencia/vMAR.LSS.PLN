run <- Sys.getenv("LSS_H15_RUN")
stopifnot(nzchar(run),file.exists(file.path(run,"C_PASS.txt")))
ext <- if(Sys.info()[["sysname"]]=="Darwin") ".dylib" else .Platform$dynlib.ext
lib <- file.path(run,"build-h15",paste0("liblss_h15_bridge",ext))
es <- file.path(run,"vMAR.LSS.ES","resources","es")
stopifnot(file.exists(lib),dir.exists(es))
# Expected linguistic interpretations, independent of the C implementation.
case <- function(words,pred,verbs,expected,ctx=0L,surface=words) {
  text <- paste(surface,collapse=" ")
  lens <- nchar(surface,type="bytes")
  starts <- c(0L,head(cumsum(lens+1L),-1L))
  ends <- starts+lens
  x <- .C("lss_h15_tokens",text=enc2utf8(text),doc="r-test",n=as.integer(length(words)),
    words=as.character(words),start=as.integer(starts),end=as.integer(ends),
    clause=integer(length(words)),verb=as.integer(seq_along(words) %in% verbs),
    pred=as.integer(pred),ctx=as.integer(ctx),summary=integer(10),ev=integer(32),
    status=integer(1),PACKAGE=dll[["name"]])
  stopifnot(x$status==0L,identical(x$summary[1:5],as.integer(expected)))
  k <- x$summary[9]
  ev <- matrix(x$ev[seq_len(4L*k)],nrow=4L)
  stopifnot(k>=1L,ev[1,1]==pred,ev[4,1]==0L,
    all(ev[2,]==starts[ev[1,]]),all(ev[3,]==ends[ev[1,]]))
  invisible(x)
}
dll <- dyn.load(lib)
tryCatch({
  case(c("la","evidencia","confirma","la","mejora"),3,3,c(0,0,0,0,0))
  case(c("la","evidencia","no","confirma","la","mejora"),4,4,c(1,0,1,1,0))
  case(c("la","evidencia","puede","confirmar"),4,c(3,4),c(0,1,0,1,0))
  case(c("la","evidencia","no","puede","confirmar"),5,c(4,5),c(2,1,3,2,8))
  case(c("no","solo","confirma"),3,3,c(2,0,3,2,4))
  case(c("no","nunca","confirma"),3,3,c(2,0,3,2,2))
  case(c("puede","no","confirmar"),3,c(1,3),c(1,1,1,1,0))
  case(c("debe","confirmar"),2,c(1,2),c(0,2,0,1,0))
  case(c("sin","confirmar"),2,2,c(2,0,3,2,8))
  case(c("confirma"),1,1,c(0,0,0,2,1),ctx=1)
  case(c("quiza","confirma"),2,2,c(0,1,0,1,0),surface=c("quizá","confirma"))
  cat("H15 11 casos y evidencia PASS\n")
  pipeline <- function(text,pred,expected,guard) {
    x <- .C("lss_h15_pipeline",path=as.character(es),text=enc2utf8(text),
      pred=as.integer(pred),ctx=0L,summary=integer(10),ev=integer(32),
      native=integer(1),guard=integer(1),status=integer(1),PACKAGE=dll[["name"]])
    stopifnot(x$status==0L,x$native>0L,x$guard==guard,
              identical(x$summary[1:4],as.integer(expected)))
  }
  pipeline("La evidencia confirma la mejora",3,c(0,0,0,0),0L)
  pipeline("La evidencia no confirma la mejora",4,c(1,0,1,1),1L)
  cat("H15 PLN/UDTMT/ADTR.Textual R 2/2 PASS\n")
  writeLines(c("H15_R_PASS",paste("R",getRversion()),R.version$platform),
             file.path(run,"H15_R_PASS.txt"))
},finally=dyn.unload(lib))
