# Statistical analysis

- Descriptive statistics were calculated for the sample according to CRC onset. Chi-square, Fisher’s exact (instances of small cell count), and analysis of variance (ANOVA) tests estimated statistical differences by CRC onset. We estimated group means of epigenetic exposure signatures according to age of onset and used ANOVAs to test for statistically significant differences. See "Table 1.sas" under SAS code subfolder and "Fig 1. MRS x age plot.R" under R code subfolder.


- We tested whether epigenetic exposure signatures were associated with age of CRC onset. Linear regression models estimated associations between SD-increase in MRS and difference in years for age of CRC onset (β coefficients, 95% confidence intervals, CIs). We evaluated crude associations and investigated race and ADI as separate covariates. We included sex as a potential covariate, but results were unchanged compared to crude models and thus were not included in reported results. Crude linear models were additionally stratified by race, ADI, state, and MEEI to assess for heterogeneity. We used polytomous regression to test whether MRS is associated with CRC onset category (early, intermediate, late). Polytomous models estimated odds ratios (ORs) and 95% CIs of EOCRC and IOCRC associated with SD-increase in MRS compared to LOCRC, the referent outcome. Polytomous models were run crudely and with separate adjustment for race and ADI. See "Age of onset models.sas" under SAS code subfolder and "Fig 3. MRS stratified forest plot.R" in R code subfolder.

- As a sensitivity analysis, we used generalized additive models (GAMs) to capture nonlinear associations between MRS and age of onset (continuous). See "GAM models_Fig2_SupplementalFigs.Rmd" in R code subfolder.

- Due to multiple comparisons, we used Benjamini-Hochberg correction for 10% and 20% false discovery rates (FDRs) for the main linear and polytomous regression models. See "Benjamini-Hochberg FDR test.xlsx" in SAS code subfolder.

- Spearman correlations were used to assess the relationship between epigenetic exposure signatures and observed individual- and area-level exposures. Correlational analyses were split by environmental vs lifestyle/body composition domains. See "Correlations.sas" in SAS code subfolder and "Fig 4. MRS x exposures heatmap.R" in R code subfolder.

- Statistical analyses were conducted using SAS 9.4 (Cary, NC); DNA methylation processing, MRS computation, and figure generation were performed using R version 4.5.3. 
