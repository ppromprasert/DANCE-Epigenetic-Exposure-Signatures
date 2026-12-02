# DANCE epigenetic exposure signatures

Draft code release for author review. This repository contains the MRS computation extracted from the original DANCE workflow. SAS manuscript analyses are pending addition by the study team.

## Requirements and inputs
R >= 4.1 (native pipe), dplyr. Historical package versions are not yet confirmed. Install dplyr with `install.packages("dplyr")`. Obtain the processed methylation RDA, metadata CSV, and five archived EOCRCexposome signature CSVs through approved access. Keep all study data outside this repository. Signature source: https://github.com/CancerCompBioLab/EOCRCexposome (InputData); exact historical commit not yet established. The script checks the archived file MD5 values before scoring.

## Run from repository root
```sh
Rscript code/R/01_compute_MRS.R /path/to/qc_meth_filtered.rda /path/to/Immune_ADI_MEII.csv /path/to/signatures /path/to/new_results
Rscript tests/compare_original.R /path/to/original_results /path/to/new_results
```
Use a fresh output directory. The second command compares all four CSVs locally without printing patient-level values. Do not commit outputs or session logs.

## Expected benchmark
May 27, 2026 reference run: 146 aligned samples, 63 threshold-trait definitions, 60 retained scores; raw and scaled tables 146 x 61, overlap 63 x 5, merged table 146 x 216. All 60 historical standardized columns were independently reproduced from the historical raw scores at tolerance 1e-10. Full raw-score reproduction from methylation remains pending, as does confirmation of the SAS input used in the submitted manuscript.

See documentation/MRS_methodology.md for details. Data access and licensing require author approval before public release. No actual study data or third-party weights are included.
