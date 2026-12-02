#!/usr/bin/env Rscript
# DANCE MRS computation, extracted from original May 2026 workflow.
# Run in a fresh R session. Inputs remain outside the repository.
suppressPackageStartupMessages(library(dplyr))
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 4L) stop("Usage: Rscript code/R/01_compute_MRS.R methylation.rda metadata.csv signature_dir output_dir")
meth_rda <- args[1]; scores_file <- args[2]; sig_dir <- args[3]; out_dir <- args[4]
stopifnot(file.exists(meth_rda), file.exists(scores_file), dir.exists(sig_dir))
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
signature_files <- c("CombGW.csv", "CombP1E5.csv", "CombF01.csv", "CombF005.csv", "CombF001.csv")
expected <- c("a5b2db9f2f29956a616e02f9ff442dd0", "e8a23737005d0657863b6817b9dd3ad5", "d52cea5fc333a4b75cc11aa01c1f2e0d", "aecf36856c28e8c17a4748f7063d66ec", "bde0166473145f29dd8bea4798993607")
actual <- unname(tools::md5sum(file.path(sig_dir, signature_files)))
if (!identical(actual, expected)) stop("Signature files missing or checksum mismatch; use archived original weights.")
# DANCE methylation data

input_env <- new.env(parent = emptyenv())
load(meth_rda, envir = input_env)

beta <- NULL

for (nm in c("beta_mat", "beta_final", "beta_by_clean")) {
  if (exists(nm, envir = input_env, inherits = FALSE)) {
    tmp <- tryCatch(as.matrix(get(nm, envir = input_env, inherits = FALSE)), error = function(e) NULL)
    if (!is.null(tmp) && !is.null(rownames(tmp)) && !is.null(colnames(tmp))) {
      beta <- tmp
      cat("Using beta matrix:", nm, "\n")
      break
    }
  }
}

stopifnot(!is.null(beta))
storage.mode(beta) <- "double"

cat("Beta matrix dimensions:\n")
print(dim(beta))


# DANCE clinical/sample metadata

meta <- read.csv(
  scores_file,
  stringsAsFactors = FALSE,
  check.names = FALSE
)

cat("Metadata dimensions:\n")
print(dim(meta))

# Based on your file
id_col <- "sample_id"
age_col <- "age_at_diagnosis"
sex_col <- "Sex"

stopifnot(id_col %in% names(meta))
stopifnot(age_col %in% names(meta))
stopifnot(sex_col %in% names(meta))

meta <- meta |>
  mutate(
    sample_id = as.character(.data[[id_col]]),
    age_at_diagnosis = as.numeric(.data[[age_col]]),
    sex_for_model = as.factor(.data[[sex_col]]),
    age_group_3cat = case_when(
      age_at_diagnosis < 50 ~ "<50",
      age_at_diagnosis >= 50 & age_at_diagnosis < 65 ~ "50-64",
      age_at_diagnosis >= 65 ~ "65+",
      TRUE ~ NA_character_
    ),
    age_group_EO_LO = case_when(
      age_at_diagnosis < 50 ~ "EO_<50",
      age_at_diagnosis >= 70 ~ "LO_>=70",
      TRUE ~ NA_character_
    )
  )

cat("Age group counts:\n")
print(table(meta$age_group_3cat, useNA = "ifany"))
print(table(meta$age_group_EO_LO, useNA = "ifany"))

# Align methylation samples with metadata

# Standardize sample IDs to lowercase for matching
colnames(beta) <- tolower(colnames(beta))
meta$sample_id <- tolower(meta$sample_id)

common_samples <- intersect(colnames(beta), meta$sample_id)

cat("Number of methylation samples with metadata:", length(common_samples), "\n")

if (length(common_samples) < 10) {
  stop("Too few matching samples. Check sample IDs in beta colnames and metadata sample_id.")
}

beta <- beta[, common_samples, drop = FALSE]

meta <- meta |>
  filter(sample_id %in% common_samples) |>
  distinct(sample_id, .keep_all = TRUE)

meta <- meta[match(colnames(beta), meta$sample_id), ]

stopifnot(all(meta$sample_id == colnames(beta)))

# Score exposure signatures in DANCE

score_signature_file <- function(sig_file, beta_mat) {
  
  sig <- read.csv(
    sig_file,
    stringsAsFactors = FALSE,
    check.names = TRUE
  )
  
  # Drop row-number column from GitHub file if present
  if ("X" %in% names(sig)) {
    sig <- sig[, names(sig) != "X", drop = FALSE]
  }
  
  needed <- c("CpG", "Beta", "Trait")
  
  if (!all(needed %in% names(sig))) {
    stop(
      "Signature file missing required columns: ",
      sig_file,
      "\nColumns found: ",
      paste(names(sig), collapse = ", ")
    )
  }
  
  sig <- sig |>
    dplyr::filter(
      !is.na(CpG),
      !is.na(Beta),
      !is.na(Trait)
    )
  
  traits <- sort(unique(sig$Trait))
  
  score_list <- list()
  overlap_list <- list()
  
  for (tr in traits) {
    
    s <- sig |>
      dplyr::filter(Trait == tr)
    
    overlap <- intersect(s$CpG, rownames(beta_mat))
    
    overlap_list[[tr]] <- data.frame(
      trait = tr,
      n_signature = nrow(s),
      n_overlap = length(overlap),
      pct_overlap = length(overlap) / nrow(s),
      stringsAsFactors = FALSE
    )
    
    if (length(overlap) < 2) {
      next
    }
    
    s2 <- s[match(overlap, s$CpG), ]
    
    beta_sub <- beta_mat[
      overlap,
      ,
      drop = FALSE
    ]
    
    raw_score <- as.numeric(
      crossprod(
        s2$Beta,
        beta_sub
      )
    )
    
    score_list[[tr]] <- raw_score
  }
  
  score_df <- as.data.frame(score_list, check.names = FALSE)
  rownames(score_df) <- colnames(beta_mat)
  
  score_df <- score_df |>
    dplyr::mutate(sample_id = rownames(score_df)) |>
    dplyr::relocate(sample_id)
  
  overlap_df <- dplyr::bind_rows(overlap_list)
  
  list(
    scores = score_df,
    overlap = overlap_df
  )
}

all_raw_scores <- list()
all_overlap <- list()

for (f in signature_files) {
  
  threshold <- gsub(".csv", "", f, fixed = TRUE)
  
  cat("Scoring:", threshold, "\n")
  
  res <- score_signature_file(
    file.path(sig_dir, f),
    beta
  )
  
  score_names <- setdiff(names(res$scores), "sample_id")
  
  names(res$scores)[names(res$scores) %in% score_names] <- paste0(
    threshold,
    "__",
    score_names
  )
  
  res$overlap$threshold <- threshold
  
  all_raw_scores[[threshold]] <- res$scores
  all_overlap[[threshold]] <- res$overlap
}

raw_score_df <- Reduce(
  function(x, y) full_join(x, y, by = "sample_id"),
  all_raw_scores
)

overlap_df <- bind_rows(all_overlap) |>
  relocate(threshold, trait)

write.csv(
  raw_score_df,
  file.path(out_dir, "DANCE_EOCRCexposome_signature_scores_raw.csv"),
  row.names = FALSE
)

write.csv(
  overlap_df,
  file.path(out_dir, "DANCE_EOCRCexposome_CpG_overlap.csv"),
  row.names = FALSE
)

#  Z-scale scores, DANCE samples

scaled_score_df <- raw_score_df

score_cols <- setdiff(names(scaled_score_df), "sample_id")

scaled_score_df[score_cols] <- lapply(
  scaled_score_df[score_cols],
  function(x) {
    if (all(is.na(x)) || sd(x, na.rm = TRUE) == 0) {
      rep(NA_real_, length(x))
    } else {
      as.numeric(scale(x))
    }
  }
)

write.csv(
  scaled_score_df,
  file.path(out_dir, "DANCE_EOCRCexposome_signature_scores_scaled.csv"),
  row.names = FALSE
)

cat("Number of samples scored:", nrow(scaled_score_df), "\n")
cat("Number of signatures scored:", length(score_cols), "\n")

cat("CpG overlap summary:\n")
print(summary(overlap_df$pct_overlap))


# Merge scaled scores with metadata

analysis_df <- meta |>
  left_join(scaled_score_df, by = "sample_id")

write.csv(
  analysis_df,
  file.path(out_dir, "DANCE_EOCRCexposome_analysis_dataset.csv"),
  row.names = FALSE
)

writeLines(
  capture.output(sessionInfo()),
  file.path(out_dir, "sessionInfo.txt")
)

cat("\nMRS computation completed successfully.\n")
