#--read gmacs.rep1 fore Tanner crab model
require(wtsGMACS);

if (!exists("dir_prj")){
  dir_prj = ".";
  if (rstudioapi::isAvailable())
    dir_prj = file.path(rstudioapi::getActiveProject(),"data-raw/Tanner_crab");
  cat(paste0("Using base folder '",dir_prj,"'\n"));
}

fn = file.path(dir_prj,"gmacs.rep1");
if (file.exists(fn)){
  rep1 = wtsGMACS::readGmacsRep1(fn);
} else {
  stop(paste0(fn," does not exist. Check filename."));
}

load(file.path(dir_prj,"../../data/data_snow_crab_two_sex.rda"));
colnms = names(data_snow_crab_two_sex);
##--"type","fleet","timing","age","length","sex","maturity","observed","unit","uncertainty"
tbl_distinct_sc = data_snow_crab_two_sex |> 
                    dplyr::select(!c(timing, age, length, observed)) |> 
                    dplyr::distinct();
data_tc = data_snow_crab_two_sex[0,];

#--fishery retained catch data (type="catch_retained")
tbl_ret = rep1$Catch_fit_summary |> dplyr::filter(type=="retained");
fleets = unique(tbl_ret$fleet);
data_tc_ret = data_snow_crab_two_sex[0,];
for (f in fleets){
  #--testing: f = fleets[1];
  tbl = tbl_ret |> dplyr::filter(fleet==f) |> 
          dplyr::mutate(type="catch_retained",
                        fleet=fleet,
                        timing=as.numeric(year),
                        age=NA_real_,
                        length=NA_real_,
                        sex="male",
                        maturity=NA_character_,
                        observed=1000*as.numeric(obs),  #--obs in 1000 mt
                        unit="mt",
                        log_sd=log(sqrt(1+as.numeric(cv)^2)),
                        uncertainty=paste0("~ dlnorm(meanlog = log_",type,"_expected, sdlog = ",log_sd,")"));
  tbl = tbl |> dplyr::select(dplyr::all_of(colnms));
  data_tc_ret = dplyr::rows_append(data_tc_ret,tbl);
  rm(tbl);
}
rm(tbl_ret);

#--fishery total catch data (type="catch_total")
tbl_tot = rep1$Catch_fit_summary |> dplyr::filter(type=="total",units="biomass");
fleets = unique(tbl_tot$fleet);
data_tc_tot = data_snow_crab_two_sex[0,];
for (f in fleets){
  #--testing: f = fleets[1];
  tbl = tbl_tot |> dplyr::filter(fleet==f) |> 
          dplyr::mutate(type="catch_total",
                        fleet=fleet,
                        timing=as.numeric(year),
                        age=NA_real_,
                        length=NA_real_,
                        sex=sex,
                        maturity=NA_character_,
                        observed=1000*as.numeric(obs), #--obs in 1000 mt
                        unit="mt",
                        log_sd=log(sqrt(1+as.numeric(cv)^2)),
                        uncertainty=paste0("~ dlnorm(meanlog = log_",type,"_expected, sdlog = ",log_sd,")"));
  tbl = tbl |> dplyr::select(dplyr::all_of(colnms));
  data_tc_tot = dplyr::rows_append(data_tc_tot,tbl);
  rm(tbl);
}
rm(tbl_tot);

##--GTF total catch abundance data??

#--index catch data (type="index")
tbl_idx = rep1$Index_fit_summary |> dplyr::filter(units=="biomass");
fleets = unique(tbl_idx$fleet);
data_tc_idx = data_snow_crab_two_sex[0,];
for (f in fleets){
  #--testing: f = fleets[1];
  tbl = tbl_idx |> dplyr::filter(fleet==f) |> 
          dplyr::mutate(type="index",
                        fleet=fleet,
                        timing=as.numeric(year),
                        age=NA_real_,
                        length=NA_real_,
                        sex=sex,
                        maturity=maturity,
                        observed=as.numeric(obs)*1000,  #--obs in 1000 mt
                        unit="mt",
                        log_sd=log(sqrt(1+as.numeric(base_CV)^2)),
                        uncertainty=paste0("~ dlnorm(meanlog = log_",type,"_expected, sdlog = ",log_sd,")"));
  tbl = tbl |> dplyr::select(dplyr::all_of(colnms));
  data_tc_idx = dplyr::rows_append(data_tc_idx,tbl);
  rm(tbl);
}
rm(tbl_idx);

#--retained catch size comps (type=:length_comp)
tbl_zcs = rep1$Size_fit_summary |> dplyr::filter(comp_type=="retained");
fleets = unique(tbl_zcs$fleet);
data_tc_ret_zcs = data_snow_crab_two_sex[0,];
for (f in fleets){
  #--testing: f = fleets[1];
  tbl = tbl_zcs |> dplyr::filter(fleet==f) |> 
          dplyr::mutate(type="length_comp",
                        fleet=fleet,
                        timing=as.numeric(year),
                        age=NA_real_,
                        length=size,
                        sex=sex,
                        maturity=maturity,
                        observed=as.numeric(obs),
                        unit="proprtion",
                        inp_ss=inpSS,
                        uncertainty=paste0("~ dmultinom(prob = lengthcomp_",type,"_proportion, size = ",inp_ss,")"));
  tbl = tbl |> dplyr::select(dplyr::all_of(colnms));
  data_tc_idx = dplyr::rows_append(data_tc_idx,tbl);
  rm(tbl);
}
rm(tbl_idx);

