# Stan fit of the Meyer and Millar (1999) Schaefer model (m = 2) to
# data_limited_tuna, as in Best and Punt (2020). Depletion P has lognormal
# process error in every year, with P_1 centered on 1. log q is the mean of
# log(I / (P K)) (Walters and Ludwig 1994). The priors on the variances are
# inverse gamma, as in Meyer and Millar (1999). Their prior on K is for K in
# thousands of metric tons, so log(1000) is added to its log-scale mean.
#
# This needs rstan, which is not a FIMS dependency, so the update-data
# workflow does not run it. Run it from the package root after
# data-raw/data_limited_tuna.R, then run that script again to save the
# medians it writes.
load("data/data_limited_tuna.rda")
catch <- data_limited_tuna[data_limited_tuna[["type"]] == "catch", ]
index <- data_limited_tuna[data_limited_tuna[["type"]] == "index", ]
tuna <- data.frame(
  year = catch[["timing"]],
  catch = catch[["observed"]],
  index = index[["observed"]][match(catch[["timing"]], index[["timing"]])]
)
stan_code <- "
functions {
  real pella_tomlinson(real P0, real r, real K, real m, real C) {
    return P0 + r / (m - 1) * P0 * (1 - P0 ^ (m - 1)) - C / K;
  }
}
data {
  int<lower=0> T;
  vector[T] C;
  vector[T] I;
  real m;
}
parameters {
  real<lower=0> r;
  real<lower=0> K;
  real<lower=0> sigma2;
  real<lower=0> tau2;
  vector<lower=0>[T] P;
}
transformed parameters {
  vector[T] P_med;
  vector[T] Z;
  real log_q_hat;
  P_med[1] = 1;
  for (t in 2:T) {
    P_med[t] = fmax(pella_tomlinson(P[t - 1], r, K, m, C[t - 1]), 0.001);
  }
  for (t in 1:T) {
    Z[t] = log(I[t]) - log(P[t]) - log(K);
  }
  log_q_hat = mean(Z);
}
model {
  r ~ lognormal(-1.38, 1 / sqrt(3.845));
  K ~ lognormal(5.042905 + log(1000), 1 / sqrt(3.7603664));
  sigma2 ~ inv_gamma(3.785518, 0.010223);
  tau2 ~ inv_gamma(1.708603, 0.008613854);
  P ~ lognormal(log(P_med), sqrt(sigma2));
  Z ~ normal(log_q_hat, sqrt(tau2));
}
generated quantities {
  real P_final;
  P_final = lognormal_rng(
    log(fmax(pella_tomlinson(P[T], r, K, m, C[T]), 0.001)), sqrt(sigma2)
  );
}
"
stan_fit <- rstan::stan(
  model_code = stan_code,
  data = list(T = nrow(tuna), C = tuna[["catch"]], I = tuna[["index"]], m = 2),
  warmup = 5000, iter = 30000, chains = 4, seed = 1,
  control = list(adapt_delta = 0.99)
)
posterior <- as.data.frame(stan_fit)
posterior_median <- function(name) stats::median(posterior[[name]])
stan_posterior_medians <- data.frame(
  label = c(
    "growth_rate", "carrying_capacity", "sigma2_obs", "sigma2_depletion",
    rep("depletion", nrow(tuna) + 1), "q"
  ),
  median = c(
    posterior_median("r"), posterior_median("K"), posterior_median("tau2"),
    posterior_median("sigma2"),
    vapply(paste0("P[", seq_len(nrow(tuna)), "]"), posterior_median, numeric(1)),
    posterior_median("P_final"), exp(posterior_median("log_q_hat"))
  )
)
# 17 significant digits keep each double to within 1 unit in the last place.
stan_posterior_medians[["median"]] <- sprintf(
  "%.17g", stan_posterior_medians[["median"]]
)
utils::write.csv(
  stan_posterior_medians,
  "data-raw/data_limited_tuna/stan_posterior_medians.csv",
  row.names = FALSE
)
