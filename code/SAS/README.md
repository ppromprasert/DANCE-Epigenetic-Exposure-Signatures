# SAS analyses
- The analytic dataset is "mrs.sas7bdat". The formats used and necessary to open the dataset are "formats.sas7bcat". The "Formats_dictionary.pdf" shows the coding and formats applied. 

- A list of variables in the analytic dataset along with any applied formats can be found in "Data contents.pdf".

- Descriptive statistics were calculated for the sample according to CRC onset. Chi-square, Fisher’s exact (instances of small cell count), and analysis of variance (ANOVA) tests estimated statistical differences by CRC onset. We estimated group means of epigenetic exposure signatures according to age of onset and used ANOVAs to test for statistically significant differences. See "Table 1.sas".

- We tested whether epigenetic exposure signatures were associated with age of CRC onset. Linear regression models estimated associations between SD-increase in MRS and difference in years for age of CRC onset (β coefficients, 95% confidence intervals, CIs). We evaluated crude associations and investigated race and ADI as separate covariates. We included sex as a potential covariate, but results were unchanged compared to crude models and thus were not included in reported results. Crude linear models were additionally stratified by race, ADI, state, and MEEI to assess for heterogeneity. We used polytomous regression to test whether MRS is associated with CRC onset category (early, intermediate, late). Polytomous models estimated odds ratios (ORs) and 95% CIs of EOCRC and IOCRC associated with SD-increase in MRS compared to LOCRC, the referent outcome. Polytomous models were run crudely and with separate adjustment for race and ADI. See "Age of onset models.sas".

- Due to multiple comparisons, we used Benjamini-Hochberg correction for 10% and 20% false discovery rates (FDRs) for the main linear and polytomous regression models. See "Benjamini-Hochberg FDR test.xlsx".

- Spearman correlations were used to assess the relationship between epigenetic exposure signatures and observed individual- and area-level exposures. Correlational analyses were split by environmental vs lifestyle/body composition domains. See "Correlations.sas".

Statistical analyses were conducted using SAS 9.4 (Cary, NC). 
