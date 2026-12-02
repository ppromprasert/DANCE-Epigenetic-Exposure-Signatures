# MRS computation and data dictionary

The original script loads processed CpG-by-sample methylation beta values and metadata (`sample_id`, `age_at_diagnosis`, `Sex`, plus other study fields). Sample identifiers are lowercased; the intersection follows methylation column order. The first metadata record per matched ID is retained. The original script reset the object named `beta` after loading, so its effective matrix selection order was `beta_mat`, `beta_final`, `beta_by_clean`. This extraction explicitly preserves that effective order in an isolated environment; confirm the selected object against the historical run.

Each signature CSV requires `CpG`, `Beta` (published weight), and `Trait`. Missing entries in these three columns are removed. Within each trait, unique exact CpG matches are used, retaining the first coefficient for duplicate CpGs. At least two matched CpGs are required. Raw MRS is the sum of weight times methylation beta across matched CpGs, without division by probe count or weight sum. Missing matched beta values propagate to the score. Standardization uses R scale() across aligned samples; all-missing or constant scores are returned as NA. No age-group-specific scaling is performed.

Outputs (prefix DANCE_EOCRCexposome_):
- signature_scores_raw.csv: sample_id and threshold__Trait raw weighted scores.
- signature_scores_scaled.csv: same columns, cohort-standardized scores.
- CpG_overlap.csv: threshold, trait, n_signature (filtered signature rows), n_overlap (unique matched CpGs), pct_overlap (fraction, not percentage).
- analysis_dataset.csv: original aligned metadata, age groups and sex_for_model, plus standardized scores. Age categories <50, 50–64, 65+; extreme comparison <50 vs >=65. These are original export fields, not a claim about final SAS model definitions.

The three excluded definitions were CombGW HEPTACHLOR, CombGW METOLACHLOR, and CombP1E5 DDT (one matched CpG each). Exploratory downstream R analyses are not included pending manuscript scope confirmation.
