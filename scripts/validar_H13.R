# R consumer and independent rule oracle. Run with the validation run directory.
args <- commandArgs(trailingOnly = TRUE)
root <- Sys.getenv("LSS_ROOT", "/Users/rubenmorevalencia/Desktop/vMAR_LSS_Proyecto")
run <- if (nzchar(Sys.getenv("LSS_H13_RUN"))) Sys.getenv("LSS_H13_RUN") else if (length(args)) args[1] else readLines(file.path(root, ".h13-validation", "latest.txt"), warn=FALSE)[1]
stopifnot(length(run)==1L, dir.exists(run))
ext <- if (Sys.info()[["sysname"]]=="Darwin") ".dylib" else .Platform$dynlib.ext
lib <- file.path(run, "build-h13", paste0("liblss_h13_bridge", ext))
es <- file.path(run, "vMAR.LSS.ES", "resources", "es")
stopifnot(file.exists(lib), dir.exists(es), file.exists(file.path(run,"C_PASS.txt")))

# Positions are zero-based UTF-8 bytes. Token indices returned to R are one-based.
# POS: other=0 noun=1 pronoun=2 verb=3 determiner=4 adjective=5 boundary=6.
# Number: unknown=0 singular=1 plural=2.
oracle <- function(t, distance) {
  rows <- list()
  add <- function(h,d,relation,flags) {
    rows[[length(rows)+1L]] <<- as.integer(c(h,d,min(t$start[c(h,d)]),
      max(t$end[c(h,d)]),relation,bitwOr(flags,8L)))
  }
  agree <- function(a,b) if (a==0L || b==0L) 2L else if (a==b) 1L else -1L
  n <- nrow(t)
  for (i in seq_len(n)) {
    if (t$pos[i] %in% c(4L,5L) && i<n && t$pos[i+1L]==1L &&
        t$clause[i]==t$clause[i+1L]) {
      a <- agree(t$num[i],t$num[i+1L])
      if (a>=0L) add(i+1L,i,if (t$pos[i]==4L) 2L else 3L,a)
    }
    if (t$pos[i]!=3L) next
    for (side in c(-1L,1L)) {
      found <- integer()
      for (k in seq_len(distance)) {
        j <- i+side*k
        if (j<1L || j>n) break
        if (t$clause[j]!=t$clause[i] || t$pos[j] %in% c(3L,6L)) break
        if (t$pos[j] %in% c(1L,2L)) {
          if (side<0L && agree(t$num[i],t$num[j])<0L) next
          found <- c(found,j)
        }
      }
      for (j in found) {
        a <- if (side<0L) agree(t$num[i],t$num[j]) else 2L
        if (length(found)>1L) a <- bitwOr(a,4L)
        add(i,j,if (side<0L) 0L else 1L,a)
      }
    }
  }
  if (!length(rows)) return(matrix(integer(),nrow=0L,ncol=6L))
  unname(do.call(rbind,rows))
}
as_edges <- function(x) {
  n <- x$needed
  if (!n) return(matrix(integer(),nrow=0L,ncol=6L))
  unname(cbind(x$h[seq_len(n)],x$d[seq_len(n)],x$s[seq_len(n)],
    x$z[seq_len(n)],x$rel[seq_len(n)],x$flags[seq_len(n)]))
}
tagged <- function(t,distance=4L,cap=256L) {
  .C("lss_h13_tagged",n=as.integer(nrow(t)),start=as.integer(t$start),
    end=as.integer(t$end),pos=as.integer(t$pos),num=as.integer(t$num),
    clause=as.integer(t$clause),distance=as.integer(distance),cap=as.integer(cap),
    needed=integer(1),status=integer(1),h=integer(max(1L,cap)),d=integer(max(1L,cap)),
    s=integer(max(1L,cap)),z=integer(max(1L,cap)),rel=integer(max(1L,cap)),
    flags=integer(max(1L,cap)),PACKAGE=dll[["name"]])
}
fixture <- function(pos,num,clause=rep(0L,length(pos))) {
  data.frame(start=seq_along(pos)*3L-3L,end=seq_along(pos)*3L-1L,
    pos=pos,num=num,clause=clause)
}
text_case <- function(text,distance=6L,cap=4096L) {
  .C("lss_h13_text",path=as.character(es),text=enc2utf8(text),
    distance=as.integer(distance),cap=as.integer(cap),nt=integer(1),
    starts=integer(4096),ends=integer(4096),pos=integer(4096),
    needed=integer(1),status=integer(1),h=integer(cap),d=integer(cap),
    s=integer(cap),z=integer(cap),rel=integer(cap),flags=integer(cap),
    PACKAGE=dll[["name"]])
}
dll <- dyn.load(lib)
tryCatch({
  fixtures <- list(
    fixture(c(4,1,3,4,1),c(1,1,1,1,1)),
    fixture(c(1,1,3,6,1),c(1,1,1,0,1)),
    fixture(c(5,1,3,1),c(2,1,1,2)),
    fixture(c(1,3,1,3,1),rep(0,5),c(0,0,0,1,1)),
    fixture(c(0,0),c(0,0))
  )
  for (i in seq_along(fixtures)) {
    t <- fixtures[[i]]
    x <- tagged(t)
    stopifnot(x$status==0L,identical(as_edges(x),oracle(t,4L)))
    q <- tagged(t,cap=0L)
    stopifnot(q$status==0L,q$needed==nrow(oracle(t,4L)))
    if (q$needed>1L) stopifnot(tagged(t,cap=1L)$status==2L)
    cat("H13 tagged",i,"PASS\n")
  }
  bad <- fixtures[[1]]; bad$start[2] <- 0L
  stopifnot(tagged(bad)$status==1L)
  for (text in c("La evidencia confirma la mejora del proceso",
                 "La memoria conserva el estado","Niño ve sol","")) {
    x <- text_case(text)
    stopifnot(x$status==0L,x$nt>=0L,x$nt<=4096L)
    ix <- seq_len(x$nt)
    t <- data.frame(start=x$starts[ix],end=x$ends[ix],pos=x$pos[ix],
      num=rep(0L,length(ix)),clause=rep(0L,length(ix)))
    stopifnot(identical(as_edges(x),oracle(t,6L)))
    cat("H13 PLN text PASS | tokens",x$nt,"edges",x$needed,"\n")
  }
  writeLines(c("H13_R_PASS","Tagged oracle and PLN text bridge PASS",
    paste("R",getRversion()),R.version$platform),file.path(run,"H13_R_PASS.txt"))
  cat("LSS-H13 R PASS\n")
},finally=dyn.unload(lib))
