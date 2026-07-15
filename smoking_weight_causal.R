library(causaldata)
library(dplyr)
library(ggplot2)
library(survey)
library(cobalt)

# Data 
data("nhefs")

# Restrict to complete cases on the outcome 
nhefs_analysis <- nhefs %>%
  filter(!is.na(wt82_71))

# Convert categorical confounders to factors
nhefs_analysis <- nhefs_analysis %>%
  mutate(
    sex       = as.factor(sex),
    race      = as.factor(race),
    education = as.factor(education),
    exercise  = as.factor(exercise),
    active    = as.factor(active)
  )

# Descriptive comparison: quitters vs non-quitters 
baseline_table <- nhefs_analysis %>%
  group_by(qsmk) %>%
  summarise(
    n                   = n(),
    mean_age            = mean(age, na.rm = TRUE),
    pct_male            = mean(sex == 0, na.rm = TRUE) * 100,
    mean_baseline_wt    = mean(wt71, na.rm = TRUE),
    mean_smokeintensity = mean(smokeintensity, na.rm = TRUE),
    mean_smokeyrs       = mean(smokeyrs, na.rm = TRUE),
    mean_wtchange       = mean(wt82_71, na.rm = TRUE)
  )
print(baseline_table)

# 1. Naive estimate (no adjustment)
naive_model <- lm(wt82_71 ~ qsmk, data = nhefs_analysis)
summary(naive_model)
confint(naive_model)

# 2. Confounder-adjusted regression 
adjusted_model <- lm(
  wt82_71 ~ qsmk + sex + race + age + education +
    smokeintensity + smokeyrs + exercise + active + wt71,
  data = nhefs_analysis
)
summary(adjusted_model)
confint(adjusted_model)

# 3. Propensity score model (logistic regression) 
ps_model <- glm(
  qsmk ~ sex + race + age + education +
    smokeintensity + smokeyrs + exercise + active + wt71,
  family = binomial(),
  data = nhefs_analysis
)

# Predicted probability of quitting for each person
nhefs_analysis$propensity <- predict(ps_model, type = "response")
summary(nhefs_analysis$propensity)

# Check overlap 
ggplot(nhefs_analysis, aes(x = propensity, fill = factor(qsmk))) +
  geom_density(alpha = 0.5) +
  scale_fill_manual(
    values = c("0" = "steelblue", "1" = "salmon"),
    labels = c("0" = "No", "1" = "Yes")
  ) +
  labs(
    title = "Propensity Score Overlap: Quitters vs Non-Quitters",
    x     = "Propensity Score (probability of quitting)",
    y     = "Density",
    fill  = "Quit smoking"
  ) +
  theme_minimal()

# 4. Inverse probability weighting (IPW) 
# Treated get 1/propensity; untreated get 1/(1 - propensity)
nhefs_analysis$ipw <- ifelse(
  nhefs_analysis$qsmk == 1,
  1 / nhefs_analysis$propensity,
  1 / (1 - nhefs_analysis$propensity)
)
summary(nhefs_analysis$ipw)

# Weighted regression -> causal estimate
design    <- svydesign(ids = ~1, weights = ~ipw, data = nhefs_analysis)
ipw_model <- svyglm(wt82_71 ~ qsmk, design = design)
summary(ipw_model)
confint(ipw_model)

# 5. Covariate balance check 
covariates <- qsmk ~ sex + race + age + education +
  smokeintensity + smokeyrs + exercise + active + wt71

bal.tab(
  covariates,
  data    = nhefs_analysis,
  weights = nhefs_analysis$ipw,
  method  = "weighting",
  un      = TRUE
)

love.plot(
  covariates,
  data       = nhefs_analysis,
  weights    = nhefs_analysis$ipw,
  method     = "weighting",
  binary     = "std",
  thresholds = c(m = 0.1),
  var.order  = "unadjusted"
) +
  labs(title = "Covariate Balance Before and After IPW")
