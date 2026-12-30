options(warn=2)
dest=getwd()
recovery=commandArgs(TRUE)[1]
source(file.path(recovery,"mq_seasonal.R"))
source(file.path(recovery,"packet_steps.R"))
repo=normalizePath(commandArgs(TRUE)[2],mustWork=TRUE)
rev="ce54c280153723f97a2ad46dce33cedefbd8a505"
home=normalizePath("../r006_release_v70")
ref=read.csv("../r006_recovery_v118/transition.csv")
plan=jsonlite::read_json(file.path(home,"regime_shift/transfer/once/plan.json"))
source(file.path(home,"quantile.R"))
out=tempdir()
dir.create(file.path(out,"scratch"))
env=boot27(home,out,plan,function(f){stopifnot(unname(tools::sha256sum(f))==plan$pins[[f]]);f})
registry=app_joint_sw_read_registry()
hash=function(x)digest::digest(x,algo="sha256",serializeVersion=3L)
setwd(dest)
source("../r006_bound_routes_v7c_20261215/controls7.R")
fingerprint=hash
sha=function(p)unname(tools::sha256sum(p))
# Keep the original stream length (mixture RNG) and trend denominator.
# Generate response values only through full-clock 11000.
prefix=function(sc){
 n=as.integer(sc$simulated_length)
 cls=sc$dynamics_class
 features=app_joint_qvp_registry_feature_names(cls)
 defaults=app_joint_qvp_registry_default_beta(cls)
 bl=app_joint_qvp_parse_named_numeric_spec(sc$beta_location,defaults)
 bs=app_joint_qvp_parse_named_numeric_spec(sc$beta_scale,defaults)
 set.seed(as.integer(sc$seed))
 noise=app_joint_qvp_registry_standardized_innovation(n,sc)$standardized[1:11000]
 y=numeric(11000)
 for(tt in seq_along(y)){
   z=app_joint_qvp_registry_feature_row(tt,y,n,sc,features)
   scale=as.numeric(sc$scale_intercept)+sum(bs*z)
   stopifnot(scale>0)
   y[tt]=as.numeric(sc$location_intercept)+sum(bl*z)+scale*noise[tt]
 }
 stopifnot(all(is.finite(y)))
 y
}
k7=c(.05,.10,.25,.50,.75,.90,.95)

setwd("../r006_mq_v139")
stopifnot(sha("mix.so")=="65003ba9418ddb66eede071b13bdaa751fede3310edbf3fea618ec3eb917c0b5")
source("kernel.R")
source("../r006_laplace_development_v11_20261215/banks/path.R")
setwd(dest)
tau11=k7
packets=read.csv("../r006_bind_v121/training.csv")
N=1300L
short=FALSE
name="corrected_v3"
results=list()
 tab=system2("git",c("-C",repo,"show",paste0(rev,":tables/joint_qdesn_",name,"_selected_backbones.csv")),stdout=TRUE)
 tab=read.csv(text=paste(tab,collapse="\n"))
 setwd(home)
 ct=modifyList(app_joint_sw_read_contract(),app_joint_mq_window(if(short)"T500" else "T1300"))
 for(i in which(ref$N==N & ref$id %in% c("regime_shift","student_t_location_scale"))){
  b=ref[i,];id=b$id
  a=tab[tab$scenario_id==id,c("scenario_id","candidate_id","D","n","n_tilde","retained_state_budget","response_lags","alpha","rho","pi_w","pi_in","input_scale","reservoir_seed","raw_inputs_in_readout","full_states_all_layers","architecture_signature","rhs_tau0","article_seed")]
  stopifnot(nrow(a)==1,a$candidate_id==b$candidate,a$article_seed!=b$seed)
  sc=app_joint_sw_derived_dgp_registry(registry=registry[registry$scenario_id==id,])
  if(short)sc=app_joint_mq_tt500_dgp_row(sc)

  sc$seed=a$article_seed
  stopifnot(sc$seed==registry$article_seed[registry$scenario_id==id])
  y=prefix(sc)
  times=(11001L-N-500L):11000L
  s=list(scenario_id=id,registry_row=sc,y_history=y,y=y[times],tau=k7,
    detailed_split=data.frame(role=c(rep("desn_washout",500),rep("fit",N)),full_time_index=times))
  d=mq_design(s,a,ct,FALSE)
  tr=d$train_local
  Z=d$Z[tr,,drop=FALSE]
  obs=as.numeric(d$y[tr])

  setwd(dest)
  key=paste0(id,"_1300")
  path=file.path("../r006_bind_v121",paste0(key,".rds"))
  stopifnot(sha(path)==unique(packets$packet[packets$id==id & packets$N==N]))
  x=readRDS(path)
  stopifnot(identical(Z,x$Z),identical(obs,x$y),d$diagnostic$protected_rows_loaded==0)
  role=if(id=="regime_shift")"joint_exAL" else "joint_AL"
  loc=file.path(if(id=="regime_shift")"../r006_g4_v132" else "../r006_g4_v134",key)
  pl=read.csv(file.path(loc,paste0(role,".csv")),colClasses=c(streams="character"))
  stopifnot(length(unique(pl$target))==1,!anyDuplicated(pl$streams))
  meta=app_joint_pure_reservoir_meta(a,length(x$lags)+3L)
  scal=sd(x$y)
  n=6000L
  p=ncol(x$Z)
  block=function(o,h,lag){
    j=list(seed=1560000L,id=i)
 set.seed(j$seed+100L+o)
 H=lapply(h,function(s)matrix(s,length(s),n))
 L=matrix(lag,n,length(lag),byrow=TRUE)
 rows=list()
 for(k in 1:30){
   step=mq_step(x,meta,H,L,9700L+o+k)
   H=step$states
   raw=raw11(step$z,beta,alpha)
   q=app_joint_qmix_contract_rows(raw,tau11)
   val=invert(q,scal)
   stopifnot(all(is.finite(val)),all(diff(val)>=-1e-10))
   half=invert(q[seq(1,n,2),,drop=FALSE],scal)
   u=runif(n)
   y=app_joint_qmix_inverse_rows(q,tau11,u,"exponential_tail",scal,10)
   L=cbind(y,L[,-ncol(L),drop=FALSE])
   rows[[k]]=data.frame(id,origin=7700L+o,lead=k,tau=tau11,action=val,
      gap=abs(val-half)/scal,crossings=cross11(raw),n,seed=j$seed+100L+o,scored=FALSE)
 }
 do.call(rbind,rows)
}

  for(chain in 1:3){
    folder=file.path(loc,"jobs",paste0(role,"_",chain))
    rec=read.csv(file.path(folder,"route.csv"),colClasses=c(actual="character"))
    f=file.path(folder,"draws.rds")
    stopifnot(rec$target==pl$target[chain],rec$actual==pl$streams[chain],
              rec$init==pl$init[chain],rec$draw==sha(f))
    draw=readRDS(f)
    beta=draw$beta_draws
    alpha=draw$alpha_draws
    stopifnot(nrow(beta)==n,nrow(alpha)==n,ncol(beta)==7*p)
    for(o in c(650L,813L,1138L)){
      h=lapply(d$teacher_forced_states,function(z)as.numeric(z[tr[o],]))
      lag=x$y[o-seq_along(x$lags)+1L]
      z=mq_step(x,meta,lapply(h,function(v)matrix(v,ncol=1)),matrix(lag,1),9700L+o+1L)
      stopifnot(max(abs(z$z-x$Z[o+1,]))<1e-8)
      b=block(o,h,lag)
      results[[length(results)+1]]=data.frame(key,chain,origin=b$origin,lead=b$lead,tau=b$tau,action=b$action/scal,gap=b$gap)
    }
  }
  setwd(home)
}
setwd(dest)
allrows=do.call(rbind,results)
stopifnot(nrow(allrows)==3780,!anyDuplicated(allrows[1:5]))
ranges=aggregate(action~key+origin+lead+tau,allrows,function(z){stopifnot(length(z)==3);diff(range(z))})
gaps=aggregate(gap~key+origin+lead+tau,allrows,max)
summary=aggregate(cbind(action,gap)~key+origin,merge(ranges,gaps),max)
names(summary)[3:4]=c("max_chain_range_sd","max_half_gap_sd")
print(summary)
write.csv(summary,"stability.csv",row.names=FALSE)
