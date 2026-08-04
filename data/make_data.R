## Session 4 teaching dataset: poverty and untreated caries (simulated, NHANES-shaped)
suppressMessages(library(tidyverse))
set.seed(2026)

n <- 3000

# ---- Confounders -----------------------------------------------------------
age      <- round(runif(n, 30, 70))
comorbid <- rbinom(n, 1, plogis(-2.6 + 0.045 * (age - 30)))
married  <- rbinom(n, 1, plogis(0.40 - 0.010 * (age - 50)))

# ---- Exposure: poverty income ratio ---------------------------------------
pir_lat <- 0.80 + 0.006 * (age - 50) + 0.65 * married - 0.70 * comorbid +
  rnorm(n, 0, 1.05)
pir  <- round(pmin(exp(pir_lat), 5), 2)
poor <- as.integer(pir < 1)

# "how far below comfortable" — drives mediators and outcome
lowinc <- pmax(0, 2.5 - pir)

# ---- Mediators -------------------------------------------------------------
insured <- rbinom(n, 1, plogis(0.75 - 0.95 * lowinc + 0.008 * (age - 50) + 0.28 * married))
smoker  <- rbinom(n, 1, plogis(-1.60 + 0.80 * lowinc + 0.25 * comorbid - 0.35 * married))
sugar   <- round(pmax(0, 0.70 + 0.52 * lowinc + 0.12 * comorbid - 0.12 * married +
                        rnorm(n, 0, 0.55)), 2)

# ---- Outcome ---------------------------------------------------------------
p_caries <- plogis(-1.35 + 0.50 * lowinc - 0.50 * insured + 0.70 * smoker +
                    0.28 * sugar + 0.040 * (age - 50) + 0.90 * comorbid - 0.60 * married)
caries <- rbinom(n, 1, p_caries)

d <- tibble(
  id = sprintf("P%04d", 1:n),
  age, comorbid, married, pir, poor, insured, smoker, sugar, caries
)

cat("=== SHAPE ===\n")
cat("n =", n, " % poor =", round(100 * mean(poor), 1),
    " % caries =", round(100 * mean(caries), 1), "\n")
cat("caries among poor  =", round(100 * mean(caries[poor == 1]), 1), "\n")
cat("caries among not   =", round(100 * mean(caries[poor == 0]), 1), "\n")
cat("median pir =", round(median(pir), 2), " 60% of median =", round(0.6 * median(pir), 2), "\n")
cat("insured poor/not:", round(100*mean(insured[poor==1]),1), round(100*mean(insured[poor==0]),1), "\n")
cat("smoker  poor/not:", round(100*mean(smoker[poor==1]),1),  round(100*mean(smoker[poor==0]),1), "\n")
cat("sugar   poor/not:", round(mean(sugar[poor==1]),2),       round(mean(sugar[poor==0]),2), "\n")

write_csv(d, "poverty_oral.csv")

# ============================================================================
# ACTIVITY 2 — three routes to controlling confounding
# ============================================================================
cat("\n=== ACTIVITY 2 ===\n")

# Crude
crude <- mean(d$caries[d$poor == 1]) - mean(d$caries[d$poor == 0])
crude_pr <- mean(d$caries[d$poor == 1]) / mean(d$caries[d$poor == 0])
cat("crude PD per 100 =", round(100 * crude, 1), " PR =", round(crude_pr, 2), "\n")

# 1. Regression (logistic, read the coefficient -> OR)
m_reg <- glm(caries ~ poor + age + comorbid + married, data = d, family = binomial)
cat("regression OR for poor =", round(exp(coef(m_reg)["poor"]), 2), "\n")
# linear probability version for a risk-difference reading
m_lin <- lm(caries ~ poor + age + comorbid + married, data = d)
cat("linear-model PD per 100 =", round(100 * coef(m_lin)["poor"], 1), "\n")

# 2. IPW
ps  <- glm(poor ~ age + comorbid + married, data = d, family = binomial)$fitted
w   <- ifelse(d$poor == 1, 1 / ps, 1 / (1 - ps))
ipw1 <- sum(w * d$poor * d$caries) / sum(w * d$poor)
ipw0 <- sum(w * (1 - d$poor) * d$caries) / sum(w * (1 - d$poor))
cat("IPW: risk if all poor =", round(100*ipw1,1), " if none poor =", round(100*ipw0,1),
    " PD =", round(100 * (ipw1 - ipw0), 1), " PR =", round(ipw1/ipw0, 2), "\n")
cat("weight range:", round(range(w), 2), " mean w poor:", round(mean(w[d$poor==1]),2),
    " mean w notpoor:", round(mean(w[d$poor==0]),2), "\n")

# 3. G-computation
gfit <- glm(caries ~ poor + age + comorbid + married, data = d, family = binomial)
g1 <- mean(predict(gfit, mutate(d, poor = 1), type = "response"))
g0 <- mean(predict(gfit, mutate(d, poor = 0), type = "response"))
cat("G-comp: all poor =", round(100*g1,1), " none poor =", round(100*g0,1),
    " PD =", round(100 * (g1 - g0), 1), " PR =", round(g1/g0, 2), "\n")

# Balance table before/after weighting
bal <- tibble(
  var = c("age", "comorbid %", "married %"),
  poor_raw    = c(mean(d$age[d$poor==1]), 100*mean(d$comorbid[d$poor==1]), 100*mean(d$married[d$poor==1])),
  notpoor_raw = c(mean(d$age[d$poor==0]), 100*mean(d$comorbid[d$poor==0]), 100*mean(d$married[d$poor==0])),
  poor_w      = c(weighted.mean(d$age[d$poor==1], w[d$poor==1]),
                  100*weighted.mean(d$comorbid[d$poor==1], w[d$poor==1]),
                  100*weighted.mean(d$married[d$poor==1], w[d$poor==1])),
  notpoor_w   = c(weighted.mean(d$age[d$poor==0], w[d$poor==0]),
                  100*weighted.mean(d$comorbid[d$poor==0], w[d$poor==0]),
                  100*weighted.mean(d$married[d$poor==0], w[d$poor==0]))
)
print(as.data.frame(bal), digits = 3)

# ============================================================================
# ACTIVITY 3 — modified treatment policy on the continuous PIR
# ============================================================================
cat("\n=== ACTIVITY 3 ===\n")

# Positivity check: who in the data has a high PIR among the most disadvantaged?
cat("n with comorbid=1 & married=0 & pir>3 :",
    sum(d$comorbid == 1 & d$married == 0 & d$pir > 3), "\n")
cat("n with comorbid=1 & married=0        :", sum(d$comorbid == 1 & d$married == 0), "\n")

# Truth machine: regenerate mediators + outcome under a given PIR vector
true_prev <- function(pir_new, reps = 40) {
  li <- pmax(0, 2.5 - pir_new)
  out <- replicate(reps, {
    ins <- rbinom(n, 1, plogis(0.75 - 0.95*li + 0.008*(age-50) + 0.28*married))
    smk <- rbinom(n, 1, plogis(-1.60 + 0.80*li + 0.25*comorbid - 0.35*married))
    sug <- pmax(0, 0.70 + 0.52*li + 0.12*comorbid - 0.12*married + rnorm(n, 0, 0.55))
    mean(plogis(-1.35 + 0.50*li - 0.50*ins + 0.70*smk + 0.28*sug +
                  0.040*(age-50) + 0.90*comorbid - 0.60*married))
  })
  mean(out)
}

# Shift function: lift a proportion `p` of those below `thr` to just above it
shift_pir <- function(pir, thr, p, seed = 99) {
  set.seed(seed)
  below <- which(pir < thr)
  k <- round(p * length(below))
  chosen <- sample(below, k)
  out <- pir
  out[chosen] <- thr * 1.05
  out
}

med_pir <- median(d$pir)
rel_thr <- 0.6 * med_pir
cat("absolute threshold PIR = 1.00 ; relative threshold =", round(rel_thr, 2), "\n")
cat("% below absolute =", round(100*mean(d$pir < 1), 1),
    " % below relative =", round(100*mean(d$pir < rel_thr), 1), "\n")

# G-computation estimator for a shifted PIR (total effect: no mediators in model)
gm <- glm(caries ~ poly(pir, 4) + age + comorbid + married, data = d, family = binomial)
est_prev <- function(pir_new) mean(predict(gm, mutate(d, pir = pir_new), type = "response"))

obs_est  <- est_prev(d$pir)
obs_true <- true_prev(d$pir)
cat("\nobserved prevalence: raw =", round(100*mean(d$caries),1),
    " model =", round(100*obs_est,1), " truth =", round(100*obs_true,1), "\n\n")

res <- map_dfr(c(0.10, 0.25, 0.50), function(p) {
  a <- shift_pir(d$pir, 1.00, p)
  r <- shift_pir(d$pir, rel_thr, p)
  tibble(
    reduction = paste0(100*p, "%"),
    abs_est = est_prev(a), abs_true = true_prev(a),
    rel_est = est_prev(r), rel_true = true_prev(r),
    n_moved_abs = sum(a != d$pir), n_moved_rel = sum(r != d$pir)
  )
})
res2 <- res |> mutate(
  abs_PR = abs_est/obs_est, rel_PR = rel_est/obs_est,
  abs_PD100 = 100*(obs_est - abs_est), rel_PD100 = 100*(obs_est - rel_est),
  abs_PR_true = abs_true/obs_true, rel_PR_true = rel_true/obs_true
)
print(as.data.frame(res2 |> select(reduction, n_moved_abs, abs_est, abs_PR, abs_PR_true, abs_PD100)), digits = 3)
print(as.data.frame(res2 |> select(reduction, n_moved_rel, rel_est, rel_PR, rel_PR_true, rel_PD100)), digits = 3)

# A static intervention for contrast: set everyone's PIR to the median
cat("\nSTATIC 'set everyone to PIR = 4' estimate =",
    round(100*est_prev(rep(4, n)), 1), "% (truth =", round(100*true_prev(rep(4, n)),1), "%)\n")
cat("  people in data with pir>3.5 & comorbid=1 & married=0:",
    sum(d$pir > 3.5 & d$comorbid == 1 & d$married == 0), "\n")

# ============================================================================
# ACTIVITY 4 — interventional mediation, SES as exposure
# ============================================================================
cat("\n=== ACTIVITY 4 ===\n")

fit_ins <- glm(insured ~ poor + age + comorbid + married, data = d, family = binomial)
fit_smk <- glm(smoker  ~ poor + age + comorbid + married, data = d, family = binomial)
fit_sug <- lm(sugar    ~ poor + age + comorbid + married, data = d)
fit_y   <- glm(caries ~ poor + insured + smoker + sugar + age + comorbid + married,
               data = d, family = binomial)
sug_sd <- sigma(fit_sug)

# Everyone in the LOW-SES (poor) group: what would their risk be under each arm?
target <- d   # whole population, following the paper's population framing

draw_m <- function(a_for_med, dat) {
  nn <- nrow(dat)
  dm <- mutate(dat, poor = a_for_med)
  list(
    insured = rbinom(nn, 1, predict(fit_ins, dm, type = "response")),
    smoker  = rbinom(nn, 1, predict(fit_smk, dm, type = "response")),
    sugar   = pmax(0, predict(fit_sug, dm) + rnorm(nn, 0, sug_sd))
  )
}

arm_prev <- function(a_out, med_source, shift = NULL, reps = 60) {
  vals <- replicate(reps, {
    base <- draw_m(med_source, target)
    if (!is.null(shift)) {
      alt <- draw_m(1 - med_source, target)
      base[[shift]] <- alt[[shift]]
    }
    dd <- target |> mutate(poor = a_out, insured = base$insured,
                           smoker = base$smoker, sugar = base$sugar)
    mean(predict(fit_y, dd, type = "response"))
  })
  mean(vals)
}

set.seed(7)
p_high <- arm_prev(0, 0)                       # arm 1: everyone high SES
p_low  <- arm_prev(1, 1)                       # arm 2: everyone low SES
p_ins  <- arm_prev(1, 1, shift = "insured")    # arm 3
p_smk  <- arm_prev(1, 1, shift = "smoker")     # arm 4
p_sug  <- arm_prev(1, 1, shift = "sugar")      # arm 5
p_all  <- arm_prev(1, 0)                       # arm 6: shift all three

gap <- p_low - p_high
cat("arm1 high SES        =", round(100*p_high, 1), "%\n")
cat("arm2 low  SES        =", round(100*p_low , 1), "%\n")
cat("GAP                  =", round(100*gap, 1), "pp\n")
cat("arm3 shift insurance =", round(100*p_ins, 1), "%  closes",
    round(100*(p_low - p_ins)/gap, 0), "% of gap\n")
cat("arm4 shift smoking   =", round(100*p_smk, 1), "%  closes",
    round(100*(p_low - p_smk)/gap, 0), "% of gap\n")
cat("arm5 shift sugar     =", round(100*p_sug, 1), "%  closes",
    round(100*(p_low - p_sug)/gap, 0), "% of gap\n")
cat("arm6 shift all three =", round(100*p_all, 1), "%  closes",
    round(100*(p_low - p_all)/gap, 0), "% of gap\n")
cat("remaining (direct)   =", round(100*(p_all - p_high), 1), "pp\n")
