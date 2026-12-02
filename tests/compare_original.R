args <- commandArgs(trailingOnly=TRUE)
stopifnot(length(args)==2L)
files <- paste0("DANCE_EOCRCexposome_", c("signature_scores_raw", "signature_scores_scaled", "CpG_overlap", "analysis_dataset"), ".csv")
for (f in files) {
  a <- read.csv(file.path(args[1], f), check.names=FALSE, stringsAsFactors=FALSE)
  b <- read.csv(file.path(args[2], f), check.names=FALSE, stringsAsFactors=FALSE)
  if (!identical(names(a), names(b)) || !identical(dim(a), dim(b))) stop("Schema mismatch: ", f)
  if ("sample_id" %in% names(a) && !identical(a$sample_id,b$sample_id)) stop("Sample order mismatch: ", f)
  ok <- isTRUE(all.equal(a,b,tolerance=1e-10,check.attributes=FALSE))
  cat(f, if(ok) "PASS" else "FAIL", "\n")
  if (!ok) stop("Output differs from reference")
}
