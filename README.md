# DANCE epigenetic exposure signatures

Draft code release for review. This repository contains the MRS computation extracted from the original DANCE workflow.

## Requirements and inputs
R >= 4.1 (native pipe), dplyr. Install dplyr with `install.packages("dplyr")`. Obtain the processed methylation RDA, metadata CSV, and five archived EOCRCexposome signature CSVs through approved access. Keep all study data outside this repository. Signature source: https://github.com/CancerCompBioLab/EOCRCexposome (InputData); exact historical commit not yet established. The script checks the archived file MD5 values before scoring.

## Expected benchmark
reference run: 146 aligned samples, 63 threshold-trait definitions, 60 retained scores; raw and scaled tables 146 x 61, overlap 63 x 5, merged table 146 x 216. All 60 standardized columns were independently reproduced from the historical raw scores at tolerance 1e-10.

Data access and licensing require author approval before public release. No actual study data or third-party weights are included.
