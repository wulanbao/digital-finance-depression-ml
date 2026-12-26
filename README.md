# Digital Financial Inclusion and Depression: Explanation vs. Prediction

Individual project for ECON 522 (Applied Machine Learning in Economics), University of Illinois Urbana-Champaign, Spring 2026.

## Question

Is digital financial inclusion (DFI) linked to lower depression among middle-aged and older adults in China? And for predicting depression, do machine-learning models beat a well-specified linear model?

## Data

- **CHARLS** (China Health and Retirement Longitudinal Study), 2011 and 2018 waves: CES-D depression score, demographics, income, health, employment, insurance.
- **Peking University Digital Financial Inclusion Index**, city level, matched to each respondent's city and year.
- **Sample:** 32,900 observations (21,679 people, 121 cities) in the baseline model; 21,506 observations in the full model with richer controls.
- The data are not included here. CHARLS data are free to download after registering at the CHARLS website; the DFI index is published by Peking University's Institute of Digital Finance.

## Method

1. **Data preparation (Stata):** merged CHARLS with community location (PSU) data, recoded CHARLS missing-value codes, built analysis variables for each wave, and matched city-level DFI.
2. **Explanatory models (R):** pooled OLS with province and year fixed effects, first with basic controls, then adding income, health, chronic disease, employment and insurance.
3. **Prediction (R):** split people (not rows) into training and test halves, then compared test-set MSE for the linear models, LASSO, Ridge (both tuned by cross-validation), and Random Forest.
4. **Heterogeneity and robustness:** DFI × rural interaction; weighted city-level first-difference regression on 121 cities.

## Main findings

| Model | DFI coefficient (per SD) | Test MSE |
|---|---|---|
| Baseline OLS | −0.400 | 38.03 |
| Full OLS | −0.289 (p = 0.012) | **32.46** |
| LASSO | — | 32.47 |
| Ridge | — | 32.46 |
| Random Forest | — | 32.64 |

- Higher DFI is consistently linked to lower depression scores.
- For prediction, **richer covariates matter more than more complex algorithms**: adding controls cut test MSE from 38.0 to 32.5, while LASSO, Ridge and Random Forest did not beat the full linear model.
- Random Forest ranks self-rated health and log income as the strongest predictors; DFI plays a moderate role.
- The DFI × rural interaction is negative but not significant (−0.102, p = 0.255).
- The city-level first difference is close to zero (−0.018, p = 0.908), so I read the results as an association, not a causal effect.

## Files

| Path | What it is |
|---|---|
| `code/01_data_cleaning.do` | Stata: merge, recoding, variable construction, DFI matching |
| `code/dfi_depression_ml.Rmd` | R Markdown: all models, prediction comparison, robustness |
| `report/dfi_depression_ml.html` | Knitted report with results and figures |

## How to run

1. Put the CHARLS and DFI files in a `data/` folder.
2. Run `code/01_data_cleaning.do` in Stata to create `data/Data_for_run.dta`.
3. Knit `code/dfi_depression_ml.Rmd` in RStudio (packages: haven, dplyr, glmnet, randomForest, tidyr).

**Tools:** R, Stata
