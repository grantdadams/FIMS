#--substitute "size" for "length" in snow crab examples files

##--data----
data_snow_crab_two_sex_sizes =
  FIMS::data_snow_crab_two_sex;

###--find where "length"/"Length" is used in column names before we change to "size/Size"----
names(data_snow_crab_two_sex_sizes);

###--find where "length"/"Length" in `type` is used before we change to "size/Size"----
data_snow_crab_two_sex_sizes |>
  dplyr::filter(stringr::str_detect(type,stringr::regex("length", ignore_case = TRUE))) |>
  dplyr::distinct(type);

###--drop "age" column, rename column "length" to "size"   ----
###  and convert "length"/"Length" `type`s to "size"/"Size"----
data_snow_crab_two_sex_sizes = data_snow_crab_two_sex_sizes |>
    dplyr::select(!age) |>
    dplyr::rename(size=length) |>
    dplyr::mutate(type=stringr::str_replace_all(type,"length","size"));
###--check change to "size" in `type`----
unique(data_snow_crab_two_sex_sizes$type);

###--check for "length" in `uncertainty`
data_snow_crab_two_sex_sizes |>
  dplyr::filter(stringr::str_detect(uncertainty,stringr::regex("length", ignore_case = TRUE))) |>
  dplyr::mutate(result=stringr::str_detect(uncertainty,stringr::regex("length", ignore_case = TRUE))) |>
  dplyr::summarize(n=sum(result)); #--if n>0, `uncertainty` includes "length"
###--convert "length"/"Length" `to "size"/"Size" in `uncertainty`----
data_snow_crab_two_sex_sizes = data_snow_crab_two_sex_sizes |>
    dplyr::mutate(uncertainty=stringr::str_replace_all(uncertainty,"length","size"));
###--check for "size" in `uncertainty`
data_snow_crab_two_sex_sizes |>
  dplyr::filter(stringr::str_detect(uncertainty,stringr::regex("size", ignore_case = TRUE))) |>
  dplyr::mutate(result=stringr::str_detect(uncertainty,stringr::regex("size", ignore_case = TRUE))) |>
  dplyr::summarize(n=sum(result)); #--if n>0, `uncertainty` includes "size"+> should match number rows w/ "length"

###--change working directory to this file's parent
save(data_snow_crab_two_sex_sizes,file=file.path("data_snow_crab_two_sex_sizes.rda"));
save(data_snow_crab_two_sex_sizes,file=file.path("../../data/data_snow_crab_two_sex_sizes.rda"));

################################################################################

##--parameters----
parameters_snow_crab_two_sex_sizes =
  FIMS::parameters_snow_crab_two_sex;

###--find where "length"/"Length" is used before we change to "size/Size"----
tmp1 = parameters_snow_crab_two_sex_sizes |>
        dplyr::distinct(module_name,module_type,label,target_label) |>
        dplyr::filter(stringr::str_detect(module_name,"Growth")|
                      stringr::str_detect(module_type,"Length")|
                      stringr::str_detect(label,"length")|
                      stringr::str_detect(target_label,"length"));
View(tmp1);

###--convert "length"/"Length" labels to "size"/"Size"----
parameters_snow_crab_two_sex_sizes = parameters_snow_crab_two_sex_sizes |>
    dplyr::rename(size=length) |>
    dplyr::mutate(module_type=stringr::str_replace_all(module_type,"LinearGammaIncrement","LinearGammaSizeIncrement"),
                  module_type=stringr::str_replace_all(module_type,"Length","Size"),
                  label=stringr::str_replace_all(label,"length","size"),
                  target_label=stringr::str_replace_all(target_label,"length","size"));
tmp2 = parameters_snow_crab_two_sex_sizes |>
        dplyr::distinct(module_name,module_type,label,target_label) |>
        dplyr::filter(stringr::str_detect(module_type,"Length")|
                      stringr::str_detect(label,"length")|
                      stringr::str_detect(target_label,"length"));
View(tmp2);
tmp3 = parameters_snow_crab_two_sex_sizes |>
        dplyr::distinct(module_name,module_type,label,target_label) |>
        dplyr::filter(stringr::str_detect(module_name,"Growth")|
                      stringr::str_detect(module_type,"Size")|
                      stringr::str_detect(label,"size")|
                      stringr::str_detect(target_label,"size"));
View(tmp3);


attr(parameters_snow_crab_two_sex_sizes,"model_type") = "GMACS";

###--change working directory to this file's parent
save(parameters_snow_crab_two_sex_sizes,file=file.path("parameters_snow_crab_two_sex_sizes.rda"));
save(parameters_snow_crab_two_sex_sizes,file=file.path("../../data/parameters_snow_crab_two_sex_sizes.rda"));

rm(tmp1,tmp2,tmp3);
