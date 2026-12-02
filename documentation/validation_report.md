# MRS Reproducibility Validation

Validation date: 2026-12-02

## Input data

- Methylation matrix: beta_final
- CpG probes: 625,725
- Tumor samples: 146
- Signature weight files: 5
- Signatures evaluated: 63
- Signatures retained: 60
- Minimum CpG overlap: 2 probes

## Validation results

```
DANCE_EOCRCexposome_signature_scores_raw.csv PASS 
DANCE_EOCRCexposome_signature_scores_scaled.csv PASS 
DANCE_EOCRCexposome_CpG_overlap.csv PASS 
DANCE_EOCRCexposome_analysis_dataset.csv PASS 
```

## Age categorization

- Early onset: <50 years (n = 29)
- Late onset: >=70 years (n = 27)
- Intermediate: 50-69 years (n = 90)

The reproduced outputs were compared against
the original outputs generated on May 27, 2026.

No individual-level patient data are included
in this validation report.
