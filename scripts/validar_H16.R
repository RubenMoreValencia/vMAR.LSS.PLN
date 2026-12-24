run <- Sys.getenv("LSS_H16_RUN")
stopifnot(nzchar(run),file.exists(file.path(run,"C_PASS.txt")))
ext <- if(Sys.info()[["sysname"]]=="Darwin") ".dylib" else .Platform$dynlib.ext
lib <- file.path(run,"build-h16",paste0("liblss_h16_bridge",ext))
es <- file.path(run,"vMAR.LSS.ES","resources","es")
stopifnot(file.exists(lib),dir.exists(es))
# One observation per revision, with predicate indices supplied by the caller.
batch <- function(ids,revs,texts,preds,ctx=rep(0L,length(ids)),
                  subjects=rep("evidencia",length(ids)),
                  verbs=rep("confirmar",length(ids)),objects=rep("mejora",length(ids))) {
  n <- length(ids); cap <- n*(n-1L)/2L
  .C("lss_h16_batch",resources=as.character(es),n=as.integer(n),ids=as.character(ids),
    revisions=as.integer(revs),texts=enc2utf8(texts),preds=as.integer(preds),
    contexts=as.integer(ctx),subjects=as.character(subjects),verbs=as.character(verbs),
    objects=as.character(objects),active=integer(n),pol=integer(n),mod=integer(n),
    decision=integer(n),start=integer(n),end=integer(n),ps=integer(n),pe=integer(n),
    capacity=as.integer(cap),left=integer(max(1L,cap)),right=integer(max(1L,cap)),
    needed=integer(1),failed=integer(1),status=integer(1),PACKAGE=dll[["name"]])
}
# Independent R oracle for revision activity and cross-document disagreement.
expected <- function(ids,revs,pol,mod,decision,subjects,verbs,objects) {
  active <- as.integer(revs==ave(revs,ids,FUN=max))
  pairs <- list()
  for(i in seq_along(ids)) for(j in seq_along(ids)) {
    if(j<=i || !active[i] || !active[j] || ids[i]==ids[j]) next
    if(decision[i]!=0L || decision[j]!=0L || mod[i]!=0L || mod[j]!=0L) next
    if(pol[i]==pol[j] || subjects[i]!=subjects[j] || verbs[i]!=verbs[j] ||
       objects[i]!=objects[j]) next
    pairs[[length(pairs)+1L]] <- c(i,j)
  }
  list(active=active,pairs=if(length(pairs)) unname(do.call(rbind,pairs)) else matrix(integer(),0L,2L))
}
dll <- dyn.load(lib)
tryCatch({
  ids <- c("A","B","C","A","D")
  revs <- c(1L,1L,1L,2L,1L)
  texts <- c("La evidencia confirma la mejora","La evidencia no confirma la mejora",
             "La evidencia posiblemente confirma la mejora","La evidencia confirma la mejora",
             "La evidencia confirma la mejora")
  preds <- c(3L,4L,4L,3L,3L)
  ctx <- c(0L,0L,0L,0L,1L)
  x <- batch(ids,revs,texts,preds,ctx)
  stopifnot(x$status==0L,x$failed==0L,
    identical(x$pol,c(0L,1L,0L,0L,0L)),
    identical(x$mod,c(0L,0L,1L,0L,0L)),
    identical(x$decision,c(0L,0L,1L,0L,2L)))
  e <- expected(ids,revs,x$pol,x$mod,x$decision,rep("evidencia",5),
                rep("confirmar",5),rep("mejora",5))
  stopifnot(identical(x$active,e$active),x$needed==nrow(e$pairs))
  pairs <- unname(cbind(x$left[seq_len(x$needed)],x$right[seq_len(x$needed)]))
  stopifnot(identical(pairs,e$pairs),all(x$start<=x$ps),all(x$pe<=x$end),
    all(x$ps<x$pe),all(x$end<=nchar(texts,type="bytes")))
  cat("H16 revisiones, evidencia y desacuerdo PLN/H15/UDTMT PASS\n")
  bad <- batch(c("A","A"),c(1L,1L),rep(texts[1],2),c(3L,3L))
  stopifnot(bad$status==2L,bad$failed==2L)
  cat("H16 revision duplicada rechazada PASS\n")
  other <- batch(c("A","B"),c(1L,1L),texts[1:2],preds[1:2],
                 objects=c("mejora","otro"))
  stopifnot(other$status==0L,other$needed==0L)
  cat("H16 claves distintas sin desacuerdo PASS\n")
  writeLines(c("H16_R_PASS",paste("R",getRversion()),R.version$platform),
             file.path(run,"H16_R_PASS.txt"))
},finally=dyn.unload(lib))
