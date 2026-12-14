## GMACS Version 2.20.45a; ** WTS **; Compiled 2026-08-26

# Block_Groups to be used in the model (Block_Group 0 is the year range)
10
# Number of blocks per Block_Group (after the first block, i.e. 1 means two blocks)
##--group 0 (styr-endyr): base for all (no other groups: recruitment, growth, M2M)
1 #--group 1: M      1980-84
1 #--group 2: NMFS   1982-2026
5 #--group 3: TCF male selectivity, z50
3 #--group 4: TCF male retention
0 #--group 5: TCF females
2 #--group 6: SCF    1997-2004, 2005+
2 #--group 7: RKF    1997-2004, 2005+
2 #--group 8: GFA    1988-1996, 1997+
1 #--group 9: TCF male selectivity, wid 2005+
1 #--group 10: logRbar

# Block_Group definitions  (0 is last year)
## Block 0: styr endyr (always defined)
## 1948 0 #--growth, M2M

## Block_Group 1: M
1980 1984 #--1: elevated mortality period

## Block_Group 2: NMFS 
1982 2026 #--1: current catchability/selectivity (leaving 1948/1975-1981 as "base")

## Block_Group 3: TCF male selectivity
1991 1996  #--1
2005 2009  #--2
2013 2015  #--3
2017 2018  #--4
2020 2025  #--5

## Block_Group 4: TCF male Retention
1991 1996  #--1
2005 2009  #--2
2013 2025  #--3

## Block_Group 5: TCF female selectivity

## Block_Group 6: SCF males and females
1997 2004 #--1
2005 2025 #--2

## Block_Group 7: RKC males and females
1997 2004 #--1
2005 2025 #--2

## Block_Group 8: GFA males and females 
1987 1996 #--1
1997 2025 #--2

## Block_Group 9: TCF selectivity males, width
2005 2025 #--1

## Block_Group 10: logRbar (leaving 1948-1973 as "base")
1974 2026  # block_group_10_block_1

## ———————————————————————————————————————————————————————————————————————————————————— ##                                                               
## Number of environmental treatments                                                               
## ———————————————————————————————————————————————————————————————————————————————————— ##                                                               
0


##  ------------------------------------------------------------------------------------ ##
##  OTHER  CONTROLS
##  ------------------------------------------------------------------------------------ ##
1948 # First year of recruitment estimation
2025 # Last year of recruitment estimation
   1 # Consider terminal molting (0 = off; 1 = on, post-molt; 2 = on, pre-molt). If on (>0), the calc_stock_recruitment_relationship() isn't called in the procedure
   5 # Phase for recruitment estimation
  -1 # Phase for recruitment sex-ratio estimation
0.50 # Initial value for recruitment sex-ratio
   5 # Initial conditions (0 = Unfished, 1 = Steady-state fished, 2 = Free parameters, 3 = Free parameters (revised))
   1 # ILambda (proportion of mature male biomass for SPR reference points)
1.00 # Lambda (proportion of mature male biomass for SPR reference points)
   0 # Stock-Recruit-Relationship (0 = none, 1 = Beverton-Holt)
   0 # Use years specified to computed average sex ratio in the calculation of average recruitment for reference points (0 = off -i.e. Rec based on End year, 1 = on)
 200 # Years to compute equilibria
   8 # Phase for deviation parameters
 -20 # First year of bias-correction
 -20 # First full bias-correction
 -20 # Last full bias-correction
 -20 # Last year of bias-correction
   1 # recruitment size distribution option (0: standard way; 1: Tanner crab approach)
   0 # Set to 1 to copy growth from males to females)


## General parameter specificiations 
##  Initial: Initial value for the parameter (must lie between lower and upper)
##  Lower & Upper: Range for the parameter
##  Prior type:
##   0: Uniform   - parameters are the range of the uniform prior
##   1: Normal    - parameters are the mean and sd
##   2: Lognormal - parameters are the mean and sd of the log
##   3: Beta      - parameters are the two beta parameters [see dbeta]
##   4: Gamma     - parameters are the two gamma parameters [see dgamma]
##  Phase: Set equal to a negative number not to estimate
##  Block: Block number for time-varying selectivity   
##  Block_fn: 0:absolute values; 1:exponential
##  Env_L: Environmental link - options are 0:none; 1:additive; 2:multiplicative; 3:exponential
##  EnvL_var: Environmental variable
##  RW: 0 for no random walk changes; 1 otherwise
##  RW_blk: Block number for random walks
##  Sigma_RW: Sigma used for the random walk


# MAIN PARS:  Initial  Lower_bound  Upper_bound Prior_type     Prior_1      Prior_2  Phase  Block Blk_fn  Env_L Env_vr     RW RW_Blk RW_Sigma
             8.000000     0.000000    20.000000         -1     0.000000    20.000000     -2      0      0      0      0      0      0   0.0000 # Log(R0)
             8.000000     0.000000    20.000000         -1     0.000000    20.000000     -1      0      0      0      0      0      0   0.0000 # Log(Rinitial)
             6.997798     0.000000    12.000000         -1     0.000000    20.000000      1     10      0      0      0      0      0   0.0000 # Log(Rbar)
            37.692510    10.000000    42.500000         -1    32.500000     2.250000      5      0      0      0      0      0      0   0.0000 # Recruitment_ra-males
             4.162829     0.100000    10.000000         -1     0.100000     5.000000      5      0      0      0      0      0      0   0.0000 # Recruitment_rb-males
             0.000000    -1.000000     1.000000         -1     1.000000    -4.000000     -1      0      0      0      0      0      0   0.0000 # Recruitment_ra-females_(ln-scale_offset_to_males!)
             0.000000    -1.000000     1.000000         -1     1.000000    -4.000000     -1      0      0      0      0      0      0   0.0000 # Recruitment_rb-females_(ln-scale_offset_to_males!)
            -0.756116    -1.000000     1.000000         -1    -0.700000     0.750000     -4      0      0      0      0      0      0   0.0000 # log(SigmaR)
             0.750000     0.200000     1.000000         -1     0.200000     1.000000     -2      0      0      0      0      0      0   0.0000 # Steepness
             0.010000    -1.000000     1.000000         -1    -1.000000    -1.000000     -3      0      0      0      0      0      0   0.0000 # Rho
# EXTRA PARS: Initial  Lower_bound  Upper_bound Prior_type      Prior_1     Prior_2  Phase    Reltve 
             5.522404     0.000000    20.000000         -1     0.000000    20.000000      1      0 # Log(Rbar)_block_group_10_block_1

##  ------------------------------------------------------------------------------------ ##
##  Allometry
##  ------------------------------------------------------------------------------------ ##
# weight-at-length input  method:
## 1 = allometry  [w_l = a*l^b]
## 2 = vector by sex
## 3 = matrix by sex
1  #--method
   0.000000270000000 3.022134000000000 #--sex 1; maturity 1
   0.000000270000000 3.022134000000000 #--sex 1; maturity 2
   0.000000441000000 2.898686000000000 #--sex 2; maturity 1
   0.000000562000000 2.816928000000000 #--sex 2; maturity 2

# Proportion mature by sex and size
 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000
 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000
# Proportion legal by sex and size
 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000 1.000000000000000
 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000 0.000000000000000

## ==================================================================================== ##
## GROWTH PARAMETER CONTROLS                                                            ##
## ==================================================================================== ##
## 
# Maximum number of size-classes to which recruitment must occur (males, then females)
 5 5
# Use functional maturity for terminally molting animals (0=no; 1=Yes)?
0
# Growth transition
##Type_1: Options for the growth matrix
#  1: Pre-specified growth transition matrix (requires molt probability)
#  2: Pre-specified size transition matrix (molt probability is ignored)
#  3: Growth increment is gamma distributed (requires molt probability)
#  4: Post-molt size is gamma distributed (requires molt probability)
#  5: Von Bert.: kappa varies among individuals (requires molt probability)
#  6: Von Bert.: Linf varies among individuals (requires molt probability)
#  7: Von Bert.: kappa and Linf varies among individuals (requires molt probability)
#  8: Growth increment is normally distributed (requires molt probability)
#  8: Growth increment is normally distributed (requires molt probability)
#  9: TCSAM02-like growth like 3, but limits max growth and max size bin is an accumulator
# 10: TCSAM02-like growth like 4, but limits max growth and max size bin is an accumulator

## Type_2: Options for the growth increment model matrix
#  1: Linear
##     1. intercept 
##     2. slope
##     3. gamma distribution scale parameter (on ln-scale)
#  2: Individual
#  3: Individual (Same as 2)
#  4: Power law for mean post-molt size (3 parameters)
##     1. ln-scale intercept 
##     2. ln-scale slope
##     3. gamma distribution scale parameter (on ln-scale)
#  5: Alternative power law for mean post-molt size (5 parameters)
##     1. reference (small) pre-molt size (constant: must have phase < 0)
##     2. mean post-molt size corresponding to 1.
##     3. reference (large) pre-molt size (constant: must have phase < 0)
##     4. mean post-molt size corresponding to 3.
##     5. gamma distribution scale parameter (on arithmetic scale)

#  Block: Block number for time-varying growth   
## Type_1 Type_2  Block
        9      5      0 
        9      5      0 

## Molt probability
# Type: Options for the molt probability function
#  0: Pre-specified
#  1: Constant at 1
#  2: Logistic
#  3: Individual

#  Block: Block number for time-varying growth   
## Type Block
      1     0 
      1     0 

## Mature probability
# Type: Options for the mature probability function
#  0: Pre-specified
#  1: Constant at 1
#  2: Logistic
#  3: Individual
# Block: Block number for time-varying probability of maturing
## Type Block
      0     0 
      0     0 

## General parameter specificiations 
##  Initial: Initial value for the parameter (must lie between lower and upper)
##  Lower & Upper: Range for the parameter
##  Prior type:
##   0: Uniform   - parameters are the range of the uniform prior
##   1: Normal    - parameters are the mean and sd
##   2: Lognormal - parameters are the mean and sd of the log
##   3: Beta      - parameters are the two beta parameters [see dbeta]
##   4: Gamma     - parameters are the two gamma parameters [see dgamma]
##  Phase: Set equal to a negative number not to estimate
##  Relative: 0: absolute; 1 relative 
##  Block: Block number for time-varying selectivity   
##  Block_fn: 0:absolute values; 1:exponential
##  Env_L: Environmental link - options are 0:none; 1:additive; 2:multiplicative; 3:exponential
##  EnvL_var: Environmental variable
##  RW: 0 for no random walk changes; 1 otherwise
##  RW_blk: Block number for random walks
##  Sigma_RW: Sigma used for the random walk

# Inputs for sex * type 1
# MAIN PARS: Initial  Lower_bound  Upper_bound Prior_type       Prior_1      Prior_2  Phase  Block Blk_fn  Env_L Env_vr     RW RW_Blk RW_Sigma
            25.000000    24.000000    26.000000         -1     0.000000   999.000000     -1      0      0      0      0      0      0   0.3000 # Alpha0_base_male
            33.136818    25.000000    40.000000         -1     0.000000   999.000000      4      0      0      0      0      0      0   0.3000 # Alpha_male
           125.000000   124.000000   126.000000         -1     0.000000   999.000000     -1      0      0      0      0      0      0   0.3000 # Beta0_base_male
           159.559713   130.000000   180.000000         -1     0.000000   999.000000      4      0      0      0      0      0      0   0.3000 # Beta_male
             0.710735     0.300000     2.000000         -1     0.000000   999.000000     -5      0      0      0      0      0      0   0.3000 # Gscale_male_(ln-scale)
# EXTRA PARS: Initial  Lower_bound  Upper_bound Prior_type      Prior_1      Prior_2  Phase Reltve 
# Inputs for sex * type 2
# MAIN PARS: Initial  Lower_bound  Upper_bound Prior_type       Prior_1      Prior_2  Phase  Block Blk_fn  Env_L Env_vr     RW RW_Blk RW_Sigma
            25.000000    24.000000    26.000000         -1     0.000000   999.000000     -1      0      0      0      0      0      0   0.3000 # Alpha0_base_female
            33.376662    25.000000    40.000000         -1     0.000000   999.000000      4      0      0      0      0      0      0   0.3000 # Alpha_female
           100.000000    99.000000   101.000000         -1     0.000000   999.000000     -1      0      0      0      0      0      0   0.3000 # Beta0_base_female
           115.760067   110.000000   150.000000         -1     0.000000   999.000000      4      0      0      0      0      0      0   0.3000 # Beta_female
             0.710735     0.300000     2.000000         -1     0.000000   999.000000     -5      0      0      0      0      0      0   0.3000 # Gscale_female_(ln-scale)
# EXTRA PARS: Initial  Lower_bound  Upper_bound Prior_type      Prior_1      Prior_2  Phase Reltve 

# Using custom mature probability
#Pre-specified mature probability for sex 1
0.0000 0.0000 0.0000 0.0000 0.0000 0.0000 0.0000 0.0511 0.0387 0.0590 0.0836 0.1414 0.2310 0.3293 0.3702 0.4036 0.4502 0.5464 0.6674 0.7703 0.8144 0.8737 0.9209 0.9581 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000  # block1

# Using custom mature probability
#Pre-specified mature probability for sex 2
0.0000 0.0000 0.0000 0.0000 0.0000 0.0057 0.0180 0.0534 0.1602 0.3728 0.5774 0.6560 0.7559 0.8840 0.9457 0.9761 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000  # block1


## ==================================================================================== ##
## NATURAL MORTALITY PARAMETER CONTROLS                                                 ##
## ==================================================================================== ##
## 
# Relative: 0 - absolute values; 1+ - based on another M-at-size vector (indexed by ig)
# Type: 0 for standard; 1: Spline
#  For spline: set extra to the number of knots, the parameters are the knots (phase -1) and the log-differences from base M
# Extra: control the number of knots for splines
# Brkpts: number of changes in M by size
# Mirror: Mirror M-at-size over to that for another partition (indexed by ig)
# Block: Block number for time-varying M-at-size
# Block_fn: 0:absolute values; 1:exponential
# Env_L: Environmental link - options are 0: none; 1:additive; 2:multiplicative; 3:exponential
# EnvL_var: Environmental variable
# RW: 0 for no random walk changes; 1 otherwise
# RW_blk: Block number for random walks
# Sigma_RW: Sigma for the random walk parameters
# Mirror_RW: Should time-varying aspects be mirrored (Indexed by ig)
## Relative?   Type   Extra  Brkpts  Mirror   Block  Blk_fn Env_L   EnvL_Vr      RW  RW_blk Sigma_RW Mirr_RW
          0       0       0       0       0       1       0       0       0       0       0   0.3000       0
          0       0       0       0       0       0       0       0       0       0       0   0.3000       0
          0       0       0       0       0       1       0       0       0       0       0   0.3000       0
          0       0       0       0       2       0       0       0       0       0       0   0.3000       0
 # sex*maturity state: male & 1
 # sex*maturity state: male & 2
 # sex*maturity state: female & 1
 # sex*maturity state: female & 2

#      Initial    Lower_bound    Upper_bound  Prior_type        Prior_1        Prior_2  Phase 
    0.30098247     0.10000000     1.50000000           1     0.23000000     0.01150000      4 # M_base_male_mature
    0.61101665     0.10000000     1.50000000          -1     0.23000000     0.01150000      4 # M_male_mature_block_group_1_block_1
    0.26526893     0.10000000     1.50000000           1     0.23000000     0.01150000      4 # M_base_male_immature
    0.31166963     0.10000000     1.50000000           1     0.23000000     0.01150000      4 # M_base_female_mature
    0.64940643     0.10000000     1.50000000          -1     0.23000000     0.01150000      4 # M_female_mature_block_group_1_block_1

## ==================================================================================== ##
## SELECTIVITY PARAMETERS CONTROLS                                                      ##
## ==================================================================================== ##
## 
# ## Selectivity parameter controls
# ## Selectivity (and retention) types
# ##  <0: Mirror selectivity
# ##   0: Nonparametric selectivity (one parameter per class)
# ##   1: Nonparametric selectivity (one parameter per class, constant from last specified class)
# ##   2: Logistic selectivity (inflection point and width (i.e. 1/slope))
# ##   3: Logistic selectivity (50% and 95% selection)
# ##   4: Double normal selectivity (3 parameters)
# ##   5: Flat equal to zero (1 parameter; phase must be negative)
# ##   6: Flat equal to one (1 parameter; phase must be negative)
# ##   7: Flat-topped double normal selectivity (4 parameters)
# ##   8: Declining logistic selectivity with initial values (50% and 95% selection plus extra)
# ##   9: Cubic-spline (specified with knots and values at knots)
# ##      Inputs: knots (in length units); values at knots (0-1) - at least one should have phase -1
# ##  10: One parameter logistic selectivity (inflection point and slope)
# ##  11: Pre-specified selectivity (matrix by year and class)
# ##  12: Spline with 0 until one size-class and 1 after another
# ##      Inputs: knots (in length units << endl; values at knots (0-1) - at least one should have phase -1
# ##  13: Stacked logistic
# ##  14: Ascending normal (2 parameters: ascending width; size at mode)
# ##  15: 5-parameter double normal (ascending width; size at ascending mode, descending width, scaled plateau, max size at descent)
## Selectivity specifications --
# ## Extra (type 1): number of selectivity parameters to estimated
# #  TCF SCF RKF GF_All NMFS BSFRF
 1 1 1 1 1 1 # is selectivity sex=specific? (1=Yes; 0=No)
 2 15 14 2 14 11 # male selectivity type
 2 2 14 2 14 11 # female selectivity type
 0 0 0 0 0 0 # selectivity within another gear
 0 0 0 0 0 0 # male extra parameters for each pattern
 0 0 0 0 0 0 # female extra parameters for each pattern
 1 0 1 1 0 0 # male: is maximum selectivity at size forced to equal 1 (1) or not (0)
 1 1 1 1 0 0 # female: is maximum selectivity at size forced to equal 1 (1) or not (0)
 0 0 0 0 0 0 # size-class at which selectivity is forced to equal 1 (ignored if the previous input is 1)
 0 0 0 0 0 0 # size-class at which selectivity is forced to equal 1 (ignored if the previous input is 1)
## Retention specifications --
 1 0 0 0 0 0 # is retention sex=specific? (1=Yes; 0=No)
 2 5 5 5 5 5 # male retention type
 5 5 5 5 5 5 # female retention type
 1 0 0 0 0 0 # male retention flag (0 = no, 1 = yes)
 0 0 0 0 0 0 # female retention flag (0 = no, 1 = yes)
 0 0 0 0 0 0 # male extra parameters for each pattern
 0 0 0 0 0 0 # female extra parameters for each pattern
 0 0 0 0 0 0 # male - should maximum retention be estimated for males (1=Yes; 0=No)
 0 0 0 0 0 0 # female - should maximum retention be estimated for females (1=Yes; 0=No)

## General parameter specificiations 
##  Initial: Initial value for the parameter (must lie between lower and upper)
##  Lower & Upper: Range for the parameter
##  Prior type:
##   0: Uniform   - parameters are the range of the uniform prior
##   1: Normal    - parameters are the mean and sd
##   2: Lognormal - parameters are the mean and sd of the log
##   3: Beta      - parameters are the two beta parameters [see dbeta]
##   4: Gamma     - parameters are the two gamma parameters [see dgamma]
##  Phase: Set equal to a negative number not to estimate
##  Relative: 0: absolute; 1 relative 
##  Block: Block number for time-varying selectivity   
##  Block_fn: 0:absolute values; 1:exponential
##  Env_L: Environmental link - options are 0:none; 1:additive; 2:multiplicative; 3:exponential
##  EnvL_var: Environmental variable
##  RW: 0: no random walk changes; 1: devs are exponentiated and multiplied; 2: devs are additive (sel params only)
##  RW_blk: Block number for random walks
##  Sigma_RW: Sigma used for the random walk

# Inputs for type*sex*fleet: selectivity male TCF
# MAIN PARS:  Initial  Lower_bound  Upper_bound Prior_type     Prior_1      Prior_2  Phase  Block Blk_fn  Env_L Env_vr     RW RW_Blk RW_Sigma
            82.168270     5.000000   180.000000         -1   100.000000   999.000000      4      0      0      0      0      2      3   0.3000 # Sel_TCF_male_base_Logistic_mean
             8.080350     1.000000   100.000000         -1    20.000000   999.000000      4      9      0      0      0      0      0   0.3000 # Sel_TCF_male_base_Logistic_cv
# EXTRA PARS: Initial  Lower_bound  Upper_bound Prior_type      Prior_1     Prior_2  Phase    Reltve 
             5.691554     1.000000    50.000000         -1    20.000000   999.000000     -4      0 # Sel_TCF_male_Logistic_cv_block_group_9_block_1

# Inputs for type*sex*fleet: selectivity male SCF
# MAIN PARS:  Initial  Lower_bound  Upper_bound Prior_type     Prior_1      Prior_2  Phase  Block Blk_fn  Env_L Env_vr     RW RW_Blk RW_Sigma
            28.831515     1.000000   100.000000         -1    20.000000   999.000000      4      6      0      0      0      0      0   0.3000 # Sel_SCF_male_base_Double_normala_par_1
           149.426506     5.000000   180.000000         -1   100.000000   999.000000      4      6      0      0      0      0      0   0.3000 # Sel_SCF_male_base_Double_normala_par_2
            17.412633     1.000000   100.000000         -1    20.000000   999.000000      4      6      0      0      0      0      0   0.3000 # Sel_SCF_male_base_Double_normala_par_3
             0.010052     0.000100     1.000000         -1     0.500000     1.000000     -4      6      0      0      0      0      0   0.3000 # Sel_SCF_male_base_Double_normala_par_4
           182          180.000000   185.000000         -1   182.000000     1.000000     -1      0      0      0      0      0      0   0.3000 # Sel_SCF_male_base_Double_normala_par_5
# EXTRA PARS: Initial  Lower_bound  Upper_bound Prior_type      Prior_1     Prior_2  Phase    Reltve 
            15.113849     1.000000   100.000000         -1    20.000000   999.000000      4      0 # Sel_SCF_male_Double_normala_par_1_block_group_6_block_1
            13.994858     1.000000   100.000000         -1    20.000000   999.000000      4      0 # Sel_SCF_male_Double_normala_par_1_block_group_6_block_2
           117.793258     5.000000   180.000000         -1   100.000000   999.000000      4      0 # Sel_SCF_male_Double_normala_par_2_block_group_6_block_1
           124.033805     5.000000   180.000000         -1   100.000000   999.000000      4      0 # Sel_SCF_male_Double_normala_par_2_block_group_6_block_2
            20.514926     1.000000   100.000000         -1    20.000000   999.000000      4      0 # Sel_SCF_male_Double_normala_par_3_block_group_6_block_1
            13.473264     1.000000   100.000000         -1    20.000000   999.000000      4      0 # Sel_SCF_male_Double_normala_par_3_block_group_6_block_2
             0.010052     0.000100     1.000000         -1     0.500000     1.000000     -4      0 # Sel_SCF_male_Double_normala_par_4_block_group_6_block_1
             0.010052     0.000100     1.000000         -1     0.500000     1.000000     -4      0 # Sel_SCF_male_Double_normala_par_4_block_group_6_block_2

# Inputs for type*sex*fleet: selectivity male RKF
# MAIN PARS:  Initial  Lower_bound  Upper_bound Prior_type     Prior_1      Prior_2  Phase  Block Blk_fn  Env_L Env_vr     RW RW_Blk RW_Sigma
            20.092291     1.000000   100.000000         -1    20.000000   999.000000      4      7      0      0      0      0      0   0.3000 # Sel_RKF_male_base_Ascending_normal_par_1_asc_width
           179.900000     5.000000   185.000000         -1   100.000000   999.000000     -4      7      0      0      0      0      0   0.3000 # Sel_RKF_male_base_Ascending_normal_par_2_size-at-1
# EXTRA PARS: Initial  Lower_bound  Upper_bound Prior_type      Prior_1     Prior_2  Phase    Reltve 
            28.088948     1.000000   100.000000         -1    20.000000   999.000000      4      0 # Sel_RKF_male_Ascending_normal_par_1_asc_width_block_group_7_block_1
            27.398925     1.000000   100.000000         -1    20.000000   999.000000      4      0 # Sel_RKF_male_Ascending_normal_par_1_asc_width_block_group_7_block_2
           179.900000     5.000000   180.000000         -1   100.000000   999.000000     -4      0 # Sel_RKF_male_Ascending_normal_par_2_size-at-1_block_group_7_block_1
           179.900000     5.000000   180.000000         -1   100.000000   999.000000     -4      0 # Sel_RKF_male_Ascending_normal_par_2_size-at-1_block_group_7_block_2

# Inputs for type*sex*fleet: selectivity male GF_All
# MAIN PARS:  Initial  Lower_bound  Upper_bound Prior_type     Prior_1      Prior_2  Phase  Block Blk_fn  Env_L Env_vr     RW RW_Blk RW_Sigma
            71.256187     5.000000   180.000000         -1   100.000000   999.000000      4      8      0      0      0      0      0   0.3000 # Sel_GF_All_male_base_Logistic_mean
            14.431720     1.000000   100.000000         -1    20.000000   999.000000      4      8      0      0      0      0      0   0.3000 # Sel_GF_All_male_base_Logistic_cv
# EXTRA PARS: Initial  Lower_bound  Upper_bound Prior_type      Prior_1     Prior_2  Phase    Reltve 
            82.800027     5.000000   180.000000         -1   100.000000   999.000000      4      0 # Sel_GF_All_male_Logistic_mean_block_group_8_block_1
            98.772367     5.000000   180.000000         -1   100.000000   999.000000      4      0 # Sel_GF_All_male_Logistic_mean_block_group_8_block_2
            26.001655     1.000000   100.000000         -1    20.000000   999.000000      4      0 # Sel_GF_All_male_Logistic_cv_block_group_8_block_1
            16.554327     1.000000   100.000000         -1    20.000000   999.000000      4      0 # Sel_GF_All_male_Logistic_cv_block_group_8_block_2

# Inputs for type*sex*fleet: selectivity male NMFS
# MAIN PARS:  Initial  Lower_bound  Upper_bound Prior_type     Prior_1      Prior_2  Phase  Block Blk_fn  Env_L Env_vr     RW RW_Blk RW_Sigma
            60.360468     1.000000   100.000000         -1    20.000000   999.000000      4      2      0      0      0      0      0   0.3000 # Sel_NMFS_male_base_Ascending_normal_par_1_asc_width
           179.000035     5.000000   180.000000         -1   100.000000   999.000000     -4      2      0      0      0      0      0   0.3000 # Sel_NMFS_male_base_Ascending_normal_par_2_size-at-1
# EXTRA PARS: Initial  Lower_bound  Upper_bound Prior_type      Prior_1     Prior_2  Phase    Reltve 
            84.152173     1.000000   100.000000         -1    20.000000   999.000000      4      0 # Sel_NMFS_male_Ascending_normal_par_1_asc_width_block_group_2_block_1
           179.000035     5.000000   180.000000         -1   100.000000   999.000000     -4      0 # Sel_NMFS_male_Ascending_normal_par_2_size-at-1_block_group_2_block_1

# Inputs for type*sex*fleet: selectivity female TCF
# MAIN PARS:  Initial  Lower_bound  Upper_bound Prior_type     Prior_1      Prior_2  Phase  Block Blk_fn  Env_L Env_vr     RW RW_Blk RW_Sigma
            92.321187     5.000000   180.000000         -1   100.000000   999.000000      4      0      0      0      0      0      0   0.3000 # Sel_TCF_female_base_Logistic_mean
             4.920330     1.000000   100.000000         -1    20.000000   999.000000      4      0      0      0      0      0      0   0.3000 # Sel_TCF_female_base_Logistic_cv
# NO EXTRA PARS: Initial  Lower_bound  Upper_bound Prior_type      Prior_1     Prior_2  Phase    Reltve 
##--they would be defined here, but aren't required given the MAIN PARS defined above.


# Inputs for type*sex*fleet: selectivity female SCF
# MAIN PARS:  Initial  Lower_bound  Upper_bound Prior_type     Prior_1      Prior_2  Phase  Block Blk_fn  Env_L Env_vr     RW RW_Blk RW_Sigma
            78.139259     5.000000   180.000000         -1   100.000000   999.000000      4      6      0      0      0      0      0   0.3000 # Sel_SCF_female_base_Logistic_mean
             6.157643     1.000000   100.000000         -1    20.000000   999.000000      4      6      0      0      0      0      0   0.3000 # Sel_SCF_female_base_Logistic_cv
# EXTRA PARS: Initial  Lower_bound  Upper_bound Prior_type      Prior_1     Prior_2  Phase    Reltve 
            73.440550     5.000000   180.000000         -1   100.000000   999.000000      4      0 # Sel_SCF_female_Logistic_mean_block_group_6_block_1
            98.245877     5.000000   180.000000         -1   100.000000   999.000000      4      0 # Sel_SCF_female_Logistic_mean_block_group_6_block_2
             3.271881     1.000000   100.000000         -1    20.000000   999.000000      4      0 # Sel_SCF_female_Logistic_cv_block_group_6_block_1
             9.359230     1.000000   100.000000         -1    20.000000   999.000000      4      0 # Sel_SCF_female_Logistic_cv_block_group_6_block_2

# Inputs for type*sex*fleet: selectivity female RKF
# MAIN PARS:  Initial  Lower_bound  Upper_bound Prior_type     Prior_1      Prior_2  Phase  Block Blk_fn  Env_L Env_vr     RW RW_Blk RW_Sigma
            18.093785     1.000000    50.000000         -1    20.000000   999.000000      4      7      0      0      0      0      0   0.3000 # Sel_RKF_female_base_Ascending_normal_par_1_asc_width
           139.900000     5.000000   140.000000         -1   100.000000   999.000000     -4      7      0      0      0      0      0   0.3000 # Sel_RKF_female_base_Ascending_normal_par_2_size-at-1
# EXTRA PARS: Initial  Lower_bound  Upper_bound Prior_type      Prior_1     Prior_2  Phase    Reltve 
            17.400833     1.000000   100.000000         -1    20.000000   999.000000      4      0 # Sel_RKF_female_Ascending_normal_par_1_asc_width_block_group_7_block_1
            17.711628     1.000000   100.000000         -1    20.000000   999.000000      4      0 # Sel_RKF_female_Ascending_normal_par_1_asc_width_block_group_7_block_2
           130.656517     5.000000   180.000000          1   100.000000   999.000000     -4      0 # Sel_RKF_female_Ascending_normal_par_2_size-at-1_block_group_7_block_1
           133.602895     5.000000   180.000000          1   100.000000   999.000000     -4      0 # Sel_RKF_female_Ascending_normal_par_2_size-at-1_block_group_7_block_2

# Inputs for type*sex*fleet: selectivity female GF_All
# MAIN PARS:  Initial  Lower_bound  Upper_bound Prior_type     Prior_1      Prior_2  Phase  Block Blk_fn  Env_L Env_vr     RW RW_Blk RW_Sigma
            46.098360     5.000000   180.000000         -1   100.000000   999.000000      4      8      0      0      0      0      0   0.3000 # Sel_GF_All_female_base_Logistic_mean
             8.064901     1.000000   100.000000         -1    20.000000   999.000000      4      8      0      0      0      0      0   0.3000 # Sel_GF_All_female_base_Logistic_cv
# EXTRA PARS: Initial  Lower_bound  Upper_bound Prior_type      Prior_1     Prior_2  Phase    Reltve 
            40.598486     5.000000   180.000000         -1   100.000000   999.000000      4      0 # Sel_GF_All_female_Logistic_mean_block_group_8_block_1
            80.516055     5.000000   180.000000         -1   100.000000   999.000000      4      0 # Sel_GF_All_female_Logistic_mean_block_group_8_block_2
             5.974392     1.000000   100.000000         -1    20.000000   999.000000      4      0 # Sel_GF_All_female_Logistic_cv_block_group_8_block_1
            13.129376     1.000000   100.000000         -1    20.000000   999.000000      4      0 # Sel_GF_All_female_Logistic_cv_block_group_8_block_2

# Inputs for type*sex*fleet: selectivity female NMFS
# MAIN PARS:  Initial  Lower_bound  Upper_bound Prior_type     Prior_1      Prior_2  Phase  Block Blk_fn  Env_L Env_vr     RW RW_Blk RW_Sigma
            39.879649     1.000000   100.000000         -1    20.000000   999.000000      4      2      0      0      0      0      0   0.3000 # Sel_NMFS_female_base_Ascending_normal_par_1_asc_width
           129.900010     5.000000   180.000000         -1   100.000000   999.000000     -4      2      0      0      0      0      0   0.3000 # Sel_NMFS_female_base_Ascending_normal_par_2_size-at-1
# EXTRA PARS: Initial  Lower_bound  Upper_bound Prior_type      Prior_1     Prior_2  Phase    Reltve 
            71.629782     1.000000   100.000000         -1    20.000000   999.000000      4      0 # Sel_NMFS_female_Ascending_normal_par_1_asc_width_block_group_2_block_1
           129.900010     5.000000   180.000000         -1    60.000000   999.000000     -4      0 # Sel_NMFS_female_Ascending_normal_par_2_size-at-1_block_group_2_block_1

# Inputs for type*sex*fleet: retention male TCF
# MAIN PARS:  Initial  Lower_bound  Upper_bound Prior_type     Prior_1      Prior_2  Phase  Block Blk_fn  Env_L Env_vr     RW RW_Blk RW_Sigma
           139.683239     5.000000   180.000000         -1   125.000000   999.000000      4      4      0      0      0      0      0   0.3000 # Ret_TCF_male_base_Logistic_mean
             1.501979     0.010000    20.000000         -1    20.000000   999.000000      4      4      0      0      0      0      0   0.3000 # Ret_TCF_male_base_Logistic_cv
# EXTRA PARS: Initial  Lower_bound  Upper_bound Prior_type      Prior_1     Prior_2  Phase    Reltve 
           139.075581     5.000000   180.000000         -1   125.000000   999.000000      4      0 # Ret_TCF_male_Logistic_mean_block_group_4_block_1
           137.133339     5.000000   180.000000         -1   125.000000   999.000000      4      0 # Ret_TCF_male_Logistic_mean_block_group_4_block_2
           124.219215     5.000000   180.000000         -1   125.000000   999.000000      4      0 # Ret_TCF_male_Logistic_mean_block_group_4_block_3
             1.251531     0.010000    40.000000         -1    20.000000   999.000000      4      0 # Ret_TCF_male_Logistic_cv_block_group_4_block_1
             0.100000     0.010000    40.000000         -1    20.000000   999.000000     -4      0 # Ret_TCF_male_Logistic_cv_block_group_4_block_2
             3.637699     0.010000    40.000000         -1    20.000000   999.000000      4      0 # Ret_TCF_male_Logistic_cv_block_group_4_block_3

# pre-specified selectivity/retention (ordered by type, sex, fleet and year)
# Pre-specified values for selectivity for males for BSFRF
#        1         2         3         4         5         6         7         8         9        10        11        12        13        14        15        16        17        18        19        20        21        22        23        24        25        26        27        28        29        30        31        32 
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1948
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1949
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1950
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1951
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1952
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1953
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1954
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1955
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1956
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1957
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1958
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1959
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1960
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1961
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1962
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1963
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1964
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1965
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1966
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1967
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1968
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1969
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1970
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1971
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1972
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1973
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1974
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1975
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1976
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1977
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1978
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1979
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1980
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1981
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1982
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1983
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1984
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1985
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1986
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1987
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1988
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1989
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1990
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1991
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1992
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1993
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1994
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1995
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1996
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1997
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1998
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1999
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2000
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2001
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2002
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2003
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2004
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2005
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2006
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2007
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2008
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2009
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2010
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2011
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2012
0.0016331 0.0033705 0.0064424 0.0105790 0.0139534 0.0154671 0.0165836 0.0198351 0.0285981 0.0447133 0.0662343 0.0829572 0.0898623 0.0931780 0.1021162 0.1240659 0.1581910 0.1987081 0.2346777 0.2643606 0.2946109 0.3348432 0.3854630 0.4278140 0.4394742 0.4034830 0.3304234 0.2443845 0.1681316 0.0000000 0.0000000 0.0000000 # 2013
0.0029290 0.0066953 0.0136662 0.0223482 0.0266288 0.0245390 0.0211383 0.0206825 0.0259217 0.0377638 0.0558680 0.0745505 0.0903074 0.1075474 0.1356633 0.1836166 0.2426255 0.2873681 0.2900423 0.2684122 0.2604763 0.3031350 0.4151570 0.5515465 0.6402676 0.6408520 0.5800666 0.5049346 0.4690948 0.4923780 0.5563231 0.0000000 # 2014
0.0132170 0.0285157 0.0530623 0.0750833 0.0729964 0.0537441 0.0396366 0.0395728 0.0625767 0.1206222 0.2060428 0.2519770 0.2324349 0.1879692 0.1562924 0.1489552 0.1548343 0.1630095 0.1635384 0.1615086 0.1695066 0.2029828 0.2745999 0.3749157 0.4728443 0.5325082 0.5470862 0.5203690 0.4557879 0.3633773 0.0000000 0.0000000 # 2015
0.1199457 0.1092634 0.1017665 0.0992623 0.1037450 0.1171930 0.1423817 0.1843702 0.2469806 0.3192581 0.3769266 0.3943340 0.3788004 0.3590365 0.3627624 0.4018469 0.4537906 0.4880355 0.4779959 0.4356935 0.3915723 0.3737326 0.3894784 0.4176922 0.4335969 0.4188096 0.3958646 0.4002730 0.4680484 0.6084430 0.0000000 0.0000000 # 2016
0.3115137 0.3167607 0.3343673 0.3783394 0.4641420 0.5751002 0.6623519 0.6894750 0.6434103 0.5547699 0.4751945 0.4571240 0.4969562 0.5573048 0.5995879 0.6051449 0.5903564 0.5752582 0.5777283 0.5935794 0.6081349 0.6072776 0.5829520 0.5360959 0.4692179 0.3901460 0.3220018 0.2858821 0.2972279 0.3629179 0.0000000 0.0000000 # 2017
0.5152122 0.4294163 0.3628397 0.3297445 0.3404595 0.3925152 0.4693255 0.5476549 0.6080181 0.6501694 0.6779990 0.6950612 0.7030778 0.7025074 0.6933931 0.6772601 0.6596455 0.6471946 0.6457533 0.6518453 0.6575336 0.6550881 0.6407167 0.6166769 0.5859019 0.5510857 0.5114689 0.4651931 0.4110481 0.0000000 0.0000000 0.0000000 # 2018
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2019
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2020
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2021
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2022
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2023
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2024
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2025
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2026
# Pre-specified values for selectivity for females for BSFRF
#        1         2         3         4         5         6         7         8         9        10        11        12        13        14        15        16        17        18        19        20        21        22        23        24        25        26        27        28        29        30        31        32 
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1948
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1949
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1950
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1951
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1952
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1953
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1954
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1955
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1956
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1957
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1958
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1959
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1960
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1961
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1962
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1963
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1964
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1965
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1966
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1967
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1968
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1969
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1970
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1971
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1972
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1973
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1974
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1975
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1976
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1977
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1978
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1979
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1980
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1981
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1982
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1983
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1984
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1985
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1986
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1987
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1988
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1989
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1990
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1991
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1992
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1993
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1994
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1995
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1996
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1997
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1998
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 1999
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2000
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2001
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2002
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2003
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2004
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2005
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2006
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2007
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2008
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2009
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2010
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2011
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2012
0.0018165 0.0059867 0.0120030 0.0106123 0.0074009 0.0087717 0.0134310 0.0133409 0.0106989 0.0148708 0.0365369 0.0853989 0.1483108 0.2261759 0.3581964 0.6181084 0.8292825 0.7130340 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2013
0.0029118 0.0060197 0.0115114 0.0190958 0.0274481 0.0347585 0.0381278 0.0353557 0.0301122 0.0273723 0.0284624 0.0337536 0.0466967 0.0791139 0.1596744 0.3290483 0.5770673 0.7927837 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2014
0.0068808 0.0130031 0.0231221 0.0367313 0.0508580 0.0603371 0.0587438 0.0450408 0.0328517 0.0317823 0.0404534 0.0502452 0.0576972 0.0768552 0.1384870 0.3235833 0.6809857 0.9184479 0.9829665 0.9965207 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2015
0.0884108 0.0967728 0.0990167 0.0928217 0.1013223 0.1615083 0.2384508 0.1869171 0.1087663 0.1327077 0.2892467 0.4083239 0.3735183 0.4010196 0.5593461 0.6279155 0.6548330 0.9615099 0.9999535 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2016
0.3872241 0.3874446 0.4087070 0.4673267 0.5433369 0.6022596 0.6214633 0.5882422 0.5458676 0.5743818 0.6501818 0.6720855 0.6216145 0.5617391 0.4806249 0.2508185 0.0449133 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2017
0.4295606 0.4681835 0.4690570 0.4105867 0.3614672 0.4007185 0.5163268 0.6394019 0.7252659 0.7669828 0.7873171 0.8194688 0.8582474 0.8750538 0.8633813 0.8310746 0.7842028 0.7273219 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2018
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2019
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2020
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2021
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2022
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2023
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2024
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2025
0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 0.0000000 # 2026

## ==================================================================================== ##
## CATCHABILITY PARAMETER CONTROLS                                                      ##
## ==================================================================================== ##
## 
# Catchability (specifications)
# Analytic: should q be estimated analytically (1) or not (0)
# Lambda: the weight lambda
# Emphasis: the weighting emphasis
# Block: Block number for time-varying q
# Env_L: Environmental link - options are 0: none; 1:additive; 2:multiplicative; 3:exponential
# EnvL_var: Environmental variable
# RW: 0 for no random walk changes; 1 otherwise
# RW_blk: Block number for random walks
# Sigma_RW: Sigma for the random walk parameters
## Analytic  Lambda Emphasis  Mirror   Block   Env_L EnvL_Vr    RW  RW_blk  Sigma_RW
          0       1       1       0       2       0       0       0       0   0.3000  #--Survey 1
          0       1       1       0       2       0       0       0       0   0.3000  #--Survey 2
          0       1       1       2       0       0       0       0       0   0.3000  #--Survey 3
          0       1       1       0       0       0       0       0       0   0.3000  #--Survey 4
          0       1       1       4       0       0       0       0       0   0.3000  #--Survey 5
          0       1       1       4       0       0       0       0       0   0.3000  #--Survey 6
# Catchability (parameters)
#      Initial    Lower_bound    Upper_bound  Prior_type        Prior_1        Prior_2  Phase 
    0.51981803     0.01000000     1.10000000          -1     0.88000000     0.20000000      3 # Survey_q_parameter_1_for_Survey_1_in_block_group_2
    0.45335326     0.01000000     1.10000000           1     0.88000000     0.05000000      3 # Survey_q_parameter_2_for_Survey_1_in_block_group_2
    0.28807832     0.01000000     1.10000000          -1     0.88000000     0.20000000      3 # Survey_q_parameter_3_for_Survey_2_in_block_group_2
    0.24751468     0.01000000     1.10000000           1     0.88000000     0.05000000      3 # Survey_q_parameter_4_for_Survey_2_in_block_group_2
    1.00000000     0.01000000     1.10000000          -1     1.00000000     0.30000000     -5 # Survey_q_parameter_5_for_Survey_4_in_block_group_0

## ==================================================================================== ##
## ADDITIONAL CV PARAMETER CONTROLS                                                     ##
## ==================================================================================== ##
## 
# Additiional CV controls (specifications)
# Mirror: should additional variance be mirrored (value > 1) or not (0)?
# Block: Block number for time-varying additional variance
# Block_fn: 0:absolute values; 1:exponential
# Env_L: Environmental link - options are 0: none; 1:additive; 2:multiplicative; 3:exponential
# EnvL_var: Environmental variable
# RW: 0 for no random walk changes; 1 otherwise
# RW_blk: Block number for random walks
# Sigma_RW: Sigma for the random walk parameters
##   Mirror   Block   Env_L EnvL_Vr     RW   RW_blk Sigma_RW
          0       0       0       0       0       0   0.3000 
          0       0       0       0       0       0   0.3000 
          2       0       0       0       0       0   0.3000 
          0       0       0       0       0       0   0.3000 
          4       0       0       0       0       0   0.3000 
          4       0       0       0       0       0   0.3000 
## Mirror Block Env_L EnvL_Var  RW RW_blk Sigma_RW
# Additional variance (parameters)
#      Initial    Lower_bound    Upper_bound  Prior_type        Prior_1        Prior_2  Phase 
    0.00010000     0.00001000    10.00000000          -1     1.00000000   100.00000000     -4 # Add_cv_parameter_1
    0.00010000     0.00001000    10.00000000          -1     1.00000000   100.00000000     -4 # Add_cv_parameter_2
    0.00010000     0.00001000    10.00000000          -1     1.00000000   100.00000000     -4 # Add_cv_parameter_3

## ==================================================================================== ##
## CONTROLS ON F                                                                        ##
## ==================================================================================== ##
## 
# Controls on F
#   Initial_male_F Initial_fema_F   Pen_SD (mal)   Pen_SD (fem) Phz_mean_F_mal Phz_mean_F_fem   Lower_mean_F   Upper_mean_F Low_ann_male_F  Up_ann_male_F    Low_ann_f_F     Up_ann_f_F
          0.100000       0.100000       0.500000      45.500000       2.000000       4.000000     -12.000000       4.000000     -10.000000      10.000000     -10.000000      -0.500000  # TCF
          0.100000       0.100000       0.500000      45.500000       2.000000       4.000000     -12.000000       4.000000     -10.000000      10.000000     -10.000000      -0.500000  # SCF
          0.100000       0.100000       0.500000      45.500000       2.000000       4.000000     -12.000000       4.000000     -10.000000      10.000000     -10.000000      -0.500000  # RKF
          0.100000       0.100000       0.500000      45.500000       4.000000       4.000000     -12.000000       4.000000     -10.000000      10.000000     -10.000000      -0.500000  # GF_All
          0.000000       0.000000       0.000000       0.000000      -1.000000      -1.000000     -12.000000       4.000000     -10.000000      10.000000     -10.000000      -0.500000  # NMFS
          0.000000       0.000000       0.000000       0.000000      -1.000000      -1.000000     -12.000000       4.000000     -10.000000      10.000000     -10.000000      -0.500000  # BSFRF
#
 # Estimates related to fishing mortality
# Male fishing mortality by fleet
#TCF SCF RKF GF_All NMFS BSFRF 
# -2.04434147  -3.95595473  -5.18217511  -5.14147503 -10.00000000 -10.00000000 
# Female offset fishing mortality by fleet
#TCF SCF RKF GF_All NMFS BSFRF 
# -2.75592938  -2.75396687  -2.44297342  -1.21927009 -10.00000000 -10.00000000 
# Male annual offset fishing mortality deviations by fleet
# TCF         1965         1966         1967         1968         1969         1970         1971         1972         1973         1974         1975         1976         1977         1978         1979         1980         1981         1982         1983         1984         1987         1988         1989         1990         1991         1992         1993         1994         1995         1996         2005         2006         2007         2008         2009         2013         2014         2015         2017         2018         2020         2021         2022         2023         2024         2025 
# TCF  -2.06962624  -1.82217271  -0.05060178   0.34292760   0.94009407   1.05693603   0.95684135   0.72597194   0.30385735   0.30931024   0.47611909   1.21080958   1.85409441   1.93793656   2.21337731   2.64224245   1.38301426  -0.08960990  -1.83760589  -0.72182858  -1.03991145  -0.04441738   1.08701771   1.81263448   2.26859838   2.75186848   2.19755611   1.31216272   0.65313549   0.43401675  -1.88024331  -1.24647359  -1.43720585  -1.58481183  -1.65294420  -1.49736093  -0.17942215   0.07736954  -1.69400539  -1.54815838  -1.74972333  -2.05257254  -1.69703351  -1.86538219  -0.84980709  -0.33697399 
# SCF         1990         1991         1992         1993         1994         1995         1996         1997         1998         1999         2000         2001         2002         2003         2004         2005         2006         2007         2008         2009         2010         2011         2012         2013         2014         2015         2016         2017         2018         2019         2020         2021         2024         2025 
# SCF   1.49418821   1.77556721   0.77804923   1.11176569   0.49189385   0.50523415   1.19599664   0.95019704   0.46096123  -0.73984505  -0.98863705  -0.27885880  -1.09373207  -2.08255375  -1.95288355   0.12583267   0.25017729   0.32237568  -0.31982026   0.03778084   0.13250248   0.66176464   0.39572297   0.35646873   1.19836338   0.94568385   0.82281078   0.16434361   0.21962086   0.52530202  -1.05302862  -2.26669241  -2.92556802  -1.22098349 
# RKF         1990         1991         1992         1993         1996         1997         1998         1999         2000         2001         2002         2003         2004         2005         2006         2007         2008         2009         2010         2011         2012         2013         2014         2015         2016         2017         2018         2019         2020         2023         2024         2025 
# RKF   3.89776387   3.77750130   3.63836288   4.46531448   2.33172652   1.14608475   0.99580726   0.40459250   0.15621218  -0.35027202  -0.13799958  -0.39549868  -0.82508201  -0.98621227  -1.48906124  -0.94168833   0.46800345   0.10059731  -1.72389408  -2.17291506  -1.12248051  -0.06600436   0.66211035   0.22570081   0.20484024   0.31117534  -0.43571440  -1.41862608  -2.51366054  -2.58983488  -3.09465834  -2.52219025 
# GF_All         1973         1974         1975         1976         1977         1978         1979         1980         1981         1982         1983         1984         1985         1986         1987         1988         1989         1990         1991         1992         1993         1994         1995         1996         1997         1998         1999         2000         2001         2002         2003         2004         2005         2006         2007         2008         2009         2010         2011         2012         2013         2014         2015         2016         2017         2018         2019         2020         2021         2022         2023         2024         2025 
# GF_All   1.76113023   1.98280678   1.15462806   0.72139252   0.38081217   0.21725865   0.74193799   0.33142927   0.27400367  -0.65717343  -0.27789647  -0.04202451  -0.43416627  -0.23130743  -0.39209155  -0.86453503  -0.42103373   0.04884994   0.87184559   1.12247656   0.81733305   1.22751446   1.11645970   1.27275731   1.59958785   1.45277417   0.93316899   0.97376973   1.20942537   0.50608779  -0.03022318   0.26609782  -0.06154311  -0.08646343   0.00639897  -0.32924888  -0.70504380  -1.05237525  -0.74710682  -1.21502311  -0.62698359  -0.53872420  -0.68883256  -0.61120887  -1.18773452  -0.89286254  -0.77653223  -0.87340853  -0.91916890  -1.25694286  -1.51952433  -1.75156248  -1.79920529 
# NMFS 
# NMFS 
# BSFRF 
# BSFRF 
# Female annual offset fishing mortality deviations by fleet
# TCF 
# TCF 
# SCF 
# SCF 
# RKF 
# RKF 
# GF_All 
# GF_All 
# NMFS 
# NMFS 
# BSFRF 
# BSFRF 
#
 # Estimates related to recruitment
# Annual_deviations         1948         1949         1950         1951         1952         1953         1954         1955         1956         1957         1958         1959         1960         1961         1962         1963         1964         1965         1966         1967         1968         1969         1970         1971         1972         1973         1974         1975         1976         1977         1978         1979         1980         1981         1982         1983         1984         1985         1986         1987         1988         1989         1990         1991         1992         1993         1994         1995         1996         1997         1998         1999         2000         2001         2002         2003         2004         2005         2006         2007         2008         2009         2010         2011         2012         2013         2014         2015         2016         2017         2018         2019         2020         2021         2022         2023         2024         2025 
# Annual_deviations  -0.00058484  -0.00078050  -0.00103188  -0.00136633  -0.00180953  -0.00239410  -0.00314568  -0.00405809  -0.00509472  -0.00621730  -0.00745001  -0.00875898  -0.00958398  -0.00806185  -0.00060749   0.01917160   0.06004286   0.13682169   0.29079748   0.60951548   0.42468909   0.01358309  -0.09350377  -0.46095224  -0.79335296  -0.14440604   0.81722527   2.23112435   1.55506264   0.50073732  -0.11806281  -0.24403264  -0.05002445  -0.13018674   1.07789338   0.83480973   0.77906227   0.93532333   0.66299333   0.18302065  -0.45928807  -1.12546843  -1.40679384  -1.36615510  -1.32405409  -1.13091577  -0.75231062  -0.83434683  -0.09631597  -0.82320625   0.46601597  -0.39946492   0.81968729  -0.15849030   0.95287520   0.32664225  -0.71217832  -1.02535680  -0.66565906  -0.02368713   1.17364033   0.26006222  -0.57900683  -1.35669440  -0.90493925  -1.42812461  -1.32768828  -0.71758950   0.70321499   0.16786398   0.31729777  -0.11150904   1.18971673   1.42867378   1.18163095   0.41074502   0.26639089   0.04284817 
# Sex_ratio_devians         1948         1949         1950         1951         1952         1953         1954         1955         1956         1957         1958         1959         1960         1961         1962         1963         1964         1965         1966         1967         1968         1969         1970         1971         1972         1973         1974         1975         1976         1977         1978         1979         1980         1981         1982         1983         1984         1985         1986         1987         1988         1989         1990         1991         1992         1993         1994         1995         1996         1997         1998         1999         2000         2001         2002         2003         2004         2005         2006         2007         2008         2009         2010         2011         2012         2013         2014         2015         2016         2017         2018         2019         2020         2021         2022         2023         2024         2025 
# Sex_ratio_devians   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000   0.00000000 

## ==================================================================================== ##
## SIZE COMPOSITIONS OPTIONS                                                            ##
## ==================================================================================== ##
## One column for each data matrix in order of entry into dat file                      ##
## LEGEND                                                                               ##
##     Likelihood: 1 = Multinomial with estimated/fixed sample size                     ##
##                 2 = Robust approximation to multinomial                              ##
##                 3 = logistic normal (NIY)                                            ##
##                 4 = multivariate-t (NIY)                                             ##
##                 5 = Dirichlet-Multinomial                                            ##
##                 6 = Dirichlet-Multinomial Alt (Thorson et al 206 rec'd)              ##
##                 7 = Multinomial Alternative (exact fit has nll=0)                    ##
## AUTO TAIL COMPRESSION                                                                ##
##     pmin is the cumulative proportion used in tail compression                       ##
## CALCULATION/EXTENSION OPTIONS                                                        ##
##   1 - as fishery catch data, scale extended comps by sample sizes                    ##
##   2 - as survey data                                                                 ##
##  -1 - as fishery catch data, do not scale comps by sample sizes                      ##
##  -2 - as survey data, do not scale comps by sample sizes                             ##
## NOTE: when fitting 'extended' size comps                                             ##
##   for fishery comps, 1 is appropriate for normalized input comps                     ##
##                      3 ia appropriate for inputs comps scaled to catch abundance     ##
##   otherwise the choice is irrelevant                                                 ##
## ———————————————————————————————————————————————————————————————————————————————————— ##
#  TCF TCF TCF SCF SCF RKF RKF GF_All GF_All NMFS NMFS NMFS BSFRF BSFRF BSFRF
#  male male female male female male female male female male female female male female female
#  retained total total total total total total total total total total total total total total
#  all_shell all_shell all_shell all_shell all_shell all_shell all_shell all_shell all_shell all_shell all_shell all_shell all_shell all_shell all_shell
#  immature+mature immature+mature immature+mature immature+mature immature+mature immature+mature immature+mature immature+mature immature+mature immature+mature immature mature immature+mature immature mature
      7      7      7      7      7      7      7      7      7      7      7      7      6      6      6 # Type of likelihood
      1      1      1      1      1      1      1      1      1      1      1      1      1      1      1 # Auto tail compression
   0.05   0.05   0.05   0.05   0.05   0.05   0.05   0.05   0.05   0.05   0.05   0.05   0.05  0.05   0.05   # Auto tail compression (pmin)
      1      2      2      4      4      6      6      8      8     10     11     12     13     14     15 # Composition aggregator index
     -1     -1     -1     -1     -1     -1     -1     -1     -1      2      2      2      2      2      2 # CALCULATION/EXTENSION options (see above)
 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 # Lambda for effective sample size
 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 # Lambda for overall likelihood
      0      0      0      0      0      0      0      0      0      1      2      3      4      5      6 # Survey to set Q for this comp

# The number of following parameters must match max(Composition Aggregator Index) 
#      Initial    Lower_bound    Upper_bound  Prior_type        Prior_1        Prior_2  Phase 
    1.00000000     0.10000000     5.00000000          -1     1.00000000   999.00000000     -4 # Overdispersion_parameter_for_size_comp_1 (possibly extended)
    1.00000000     0.10000000     5.00000000          -1     1.00000000   999.00000000     -4 # Overdispersion_parameter_for_size_comp_2 (possibly extended)
    1.00000000     0.10000000     5.00000000          -1     1.00000000   999.00000000     -4 # Overdispersion_parameter_for_size_comp_3 (possibly extended)
    1.00000000     0.10000000     5.00000000          -1     1.00000000   999.00000000     -4 # Overdispersion_parameter_for_size_comp_4 (possibly extended)
    1.00000000     0.10000000     5.00000000          -1     1.00000000   999.00000000     -4 # Overdispersion_parameter_for_size_comp_5 (possibly extended)
    1.00000000     0.10000000     5.00000000          -1     1.00000000   999.00000000     -4 # Overdispersion_parameter_for_size_comp_6 (possibly extended)
    1.00000000     0.10000000     5.00000000          -1     1.00000000   999.00000000     -4 # Overdispersion_parameter_for_size_comp_7 (possibly extended)
    1.00000000     0.10000000     5.00000000          -1     1.00000000   999.00000000     -4 # Overdispersion_parameter_for_size_comp_8 (possibly extended)
    1.00000000     0.10000000     5.00000000          -1     1.00000000   999.00000000     -4 # Overdispersion_parameter_for_size_comp_9 (possibly extended)
    1.00000000     0.10000000     5.00000000          -1     1.00000000   999.00000000     -4 # Overdispersion_parameter_for_size_comp_10 (possibly extended)
    1.00000000     0.10000000     5.00000000          -1     1.00000000   999.00000000     -4 # Overdispersion_parameter_for_size_comp_11 (possibly extended)
    1.00000000     0.10000000     5.00000000          -1     1.00000000   999.00000000     -4 # Overdispersion_parameter_for_size_comp_12 (possibly extended)
43477.55035210     0.10000000 59874.14000000          -1     0.10000000 59874.14000000     -4 # Overdispersion_parameter_for_size_comp_13 (possibly extended)
59278.38405101     0.10000000 59874.14000000          -1     0.10000000 59874.14000000     -4 # Overdispersion_parameter_for_size_comp_14 (possibly extended)
59278.38405101     0.10000000 59874.14000000          -1     0.10000000 59874.14000000     -4 # Overdispersion_parameter_for_size_comp_15 (possibly extended)

## ==================================================================================== ##
## EMPHASIS FACTORS                                                                     ##
## ==================================================================================== ##

0.0000 # Emphasis on tagging data

 1.0000 1.0000 1.0000 1.0000 1.0000 1.0000 # Emphasis on Catch: (by catch dataframes)

# Weights for penalties 1, 11, and 12
#   Mean_M_fdevs | Mean_F_fdevs |  Ann_M_fdevs |  Ann_F_fdevs
          1.0000         0.1000         0.0000         0.0000 # TCF
          1.0000         0.1000         0.0000         0.0000 # SCF
          1.0000         0.1000         0.0000         0.0000 # RKF
          1.0000         0.1000         0.0000         0.0000 # GF_All
          0.0000         0.0000         0.0000         0.0000 # NMFS
          0.0000         0.0000         0.0000         0.0000 # BSFRF

## Emphasis Factors (Priors/Penalties: 13 values) ##
  1000.0000	#--Penalty on log_fdev (male+combined; female) to ensure they sum to zero
     0.0000	#--Penalty on mean F by fleet to regularize the solution
     0.0000	#--Not used
     0.0000	#--Not used
     0.0000	#--Not used
     0.0000	#--Smoothness penalty on the recruitment devs
     0.0000	#--Penalty on the difference of the mean_sex_ratio from 0.5
     0.0000	#--Smoothness penalty on molting probability
     0.0000	#--Smoothness penalty on selectivity patterns with class-specific coefficients
     0.0000	#--Smoothness penalty on initial numbers at length
     0.0000	#--Penalty on annual F-devs for males by fleet
     0.0000	#--Penalty on annual F-devs for females by fleet
     0.0000	#--Penalty on deviation parameters

# eof_ctl
9999
