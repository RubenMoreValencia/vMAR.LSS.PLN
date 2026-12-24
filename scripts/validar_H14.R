# Independent R oracle for the documented H14 scoring and abstention rules.
run <- Sys.getenv("LSS_H14_RUN")
stopifnot(nzchar(run),file.exists(file.path(run,"C_PASS.txt")))
ext <- if(Sys.info()[["sysname"]]=="Darwin") ".dylib" else .Platform$dynlib.ext
lib <- file.path(run,"build-h14",paste0("liblss_h14_bridge",ext))
es <- file.path(run,"vMAR.LSS.ES","resources","es")
stopifnot(file.exists(lib),dir.exists(es))
# kind nominal=0 proper=1 pronoun=2 external=3; role subject=1.
oracle <- function(t,sw=2L,mw=8L,minimum=9L,margin=2L) {
  n <- nrow(t)
  root <- ante <- integer(n)
  reason <- first <- count <- integer(n)
  candidates <- list()
  for(i in seq_len(n)) {
    first[i] <- length(candidates)
    if(t$kind[i]==3L || (t$kind[i]==2L && t$person[i] %in% 1:2)) {
      reason[i] <- 5L; next
    }
    if(t$kind[i]!=2L) { root[i] <- i; next }
    local <- list()
    for(step in seq_len(min(mw,i-1L))) {
      j <- i-step
      gap <- t$sentence[i]-t$sentence[j]
      if(gap>sw) break
      if(root[j]==0L) next
      x <- c(t$gender[i],t$number[i],t$person[i])
      y <- c(t$gender[j],t$number[j],t$person[j])
      yr <- c(t$gender[root[j]],t$number[root[j]],t$person[root[j]])
      if(any(x!=0L & y!=0L & x!=y) || any(x!=0L & yr!=0L & x!=yr)) next
      matched <- x!=0L & y!=0L & x==y
      ag <- sum(c(1L,2L,4L)[matched])
      score <- 4L+max(0L,5L-step)*(step<=4L)-2L*gap+
        2L*(t$role[j]==1L)+2L*matched[1]+2L*matched[2]+matched[3]
      local[[length(local)+1L]] <- as.integer(c(j,root[j],score,ag))
    }
    count[i] <- length(local)
    if(!length(local)) { reason[i] <- 2L; next }
    candidates <- c(candidates,local)
    tab <- do.call(rbind,local)
    best <- which.max(tab[,3])
    other <- tab[tab[,2]!=tab[best,2],3]
    if(tab[best,3]<minimum) {
      reason[i] <- 3L
    } else if(length(other) && tab[best,3]-max(other)<margin) {
      reason[i] <- 4L
    } else {
      reason[i] <- 1L; root[i] <- tab[best,2]; ante[i] <- tab[best,1]
    }
  }
  list(root=root,ante=ante,reason=reason,first=first,count=count,
    candidates=if(length(candidates)) unname(do.call(rbind,candidates)) else matrix(integer(),0L,4L))
}
resolve <- function(t,sw=2L,mw=8L,minimum=9L,margin=2L,capacity=nrow(t)*mw) {
  .C("lss_h14_resolve",n=as.integer(nrow(t)),start=as.integer(t$start),
    end=as.integer(t$end),sentence=as.integer(t$sentence),kind=as.integer(t$kind),
    gender=as.integer(t$gender),number=as.integer(t$number),person=as.integer(t$person),
    role=as.integer(t$role),sw=as.integer(sw),mw=as.integer(mw),
    minimum=as.integer(minimum),margin=as.integer(margin),capacity=as.integer(capacity),
    needed=integer(1),status=integer(1),root=integer(max(1L,nrow(t))),
    ante=integer(max(1L,nrow(t))),reason=integer(max(1L,nrow(t))),
    first=integer(max(1L,nrow(t))),count=integer(max(1L,nrow(t))),
    ca=integer(max(1L,capacity)),cr=integer(max(1L,capacity)),
    score=integer(max(1L,capacity)),agreement=integer(max(1L,capacity)),PACKAGE=dll[["name"]])
}
check <- function(t) {
  expected <- oracle(t)
  got <- resolve(t)
  stopifnot(got$status==0L,got$needed==nrow(expected$candidates))
  ix <- seq_len(nrow(t))
  for(k in c("root","ante","reason","first","count"))
    stopifnot(identical(as.integer(got[[k]][ix]),as.integer(expected[[k]])))
  j <- seq_len(got$needed)
  actual <- unname(cbind(got$ca[j],got$cr[j],got$score[j],got$agreement[j]))
  stopifnot(identical(actual,expected$candidates))
  if(got$needed>0L) stopifnot(resolve(t,capacity=0L)$status==2L)
}
fixture <- function(kind,gender,number,person,role,sentence=rep(0L,length(kind))) {
  data.frame(start=seq_along(kind)*4L-4L,end=seq_along(kind)*4L-1L,
    sentence=sentence,kind=kind,gender=gender,number=number,person=person,role=role)
}
dll <- dyn.load(lib)
tryCatch({
  cases <- list(
    fixture(c(1,2,2,2),c(2,2,2,0),c(1,1,1,1),c(3,3,3,1),c(1,1,3,1)),
    fixture(c(0,0,2),c(2,2,2),c(1,1,1),c(3,3,3),c(3,3,3)),
    fixture(c(0,2),c(1,2),c(1,1),c(3,3),c(1,1)),
    fixture(c(0,2),c(1,1),c(1,1),c(3,3),c(1,1),c(0,4)),
    fixture(c(3,2),c(0,0),c(0,0),c(0,0),c(0,0)))
  for(i in seq_along(cases)) { check(cases[[i]]); cat("H14 caso",i,"PASS\n") }
  set.seed(1401)
  for(i in seq_len(50)) {
    n <- 12L
    check(fixture(sample(0:3,n,TRUE),sample(0:3,n,TRUE),sample(0:2,n,TRUE),
      sample(0:3,n,TRUE),sample(0:3,n,TRUE),sort(sample(0:4,n,TRUE))))
  }
  cat("H14 50 casos aleatorios PASS\n")
  for(text in c("La evidencia confirma la mejora","La memoria conserva el estado","","Niño ve sol")) {
    x <- .C("lss_h14_text",path=as.character(es),text=enc2utf8(text),n=integer(1),
      start=integer(4096),end=integer(4096),sentence=integer(4096),kind=integer(4096),
      gender=integer(4096),number=integer(4096),person=integer(4096),role=integer(4096),
      status=integer(1),PACKAGE=dll[["name"]])
    stopifnot(x$status==0L,x$n>=0L,x$n<=4096L)
    ix <- seq_len(x$n)
    t <- as.data.frame(lapply(x[c("start","end","sentence","kind","gender","number","person","role")],
                              function(v) v[ix]))
    check(t)
    cat("H14 PLN texto PASS | menciones",x$n,"\n")
  }
  writeLines(c("H14_R_PASS",paste("R",getRversion()),R.version$platform),
    file.path(run,"H14_R_PASS.txt"))
  cat("LSS-H14 R PASS\n")
},finally=dyn.unload(lib))
