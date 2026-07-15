# smoking-cessation-causal-inference

**Causal Effect of Smoking Cessation on Weight Gain**

R | Regression adjustment | Propensity scores | Inverse probability weighting

**Overview**

This project estimates the causal effect of quitting smoking on weight gain using observational data from the National Health and Nutrition Examination Survey (NHEFS; roughly 1971 to 1982; n = 1,566). The challenge is that quitters differ systematically from non-quitters. They tend to be older, heavier, and lighter smokers, so a naive comparison confounds the effect of quitting with these pre-existing differences.

**Methods**

Three approaches were used to estimate the effect, each handling confounding in a different way. A naive unadjusted regression served as the biased baseline. A confounder-adjusted linear regression estimated the effect while holding age, sex, race, education, smoking history, activity, and baseline weight constant. A propensity score model (logistic regression) predicted each subject's probability of quitting, which was then used for inverse probability weighting to create a pseudo-population in which treatment is independent of measured confounders.

**Results**

The naive unadjusted estimate was 2.54 kg (95% CI 1.66 to 3.43). Regression adjustment produced 3.38 kg (95% CI 2.52 to 4.25). Inverse probability weighting produced 3.34 kg (95% CI 2.31 to 4.36).
After adjusting for confounding, quitting smoking causes roughly 3.3 to 3.4 kg of weight gain.
Notably, adjustment increased the estimate rather than shrinking it. Because quitters were lighter smokers at baseline, and lighter smoking works against weight gain, the naive comparison understated quitting's true effect. The two causal methods converge closely, indicating the estimate is robust rather than an artifact of a single model.

**Validation**

Covariate balance was assessed before and after weighting using standardized mean differences. Age improved from 0.28 to 0.03, smoking intensity from -0.22 to 0.01, and baseline weight from 0.13 to -0.01. All confounders fall below the 0.1 balance threshold after weighting. Propensity scores ranged from 0.04 to 0.78, confirming overlap between groups.

**Contents**

smoking_weight_causal.R contains the full analysis script. propensity_overlap.png shows propensity score distributions by group. love_plot.png shows covariate balance before and after weighting.
Tools: dplyr, ggplot2, survey, cobalt, causaldata
Data: Hernán MA, Robins JM. Causal Inference: What If. CRC Press, 2020.
