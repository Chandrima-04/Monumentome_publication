# Line coverage of decontaminate_metaphlan.R by the test suite.
#   Rscript scripts/coverage.R            (or: make coverage)
# The notebook helpers are evaluated from Rmd chunks and are not instrumented.
suppressPackageStartupMessages({
  library(testthat)
  library(covr)
})
Sys.setenv(MONUMENTOME_ROOT = normalizePath("."))
env <- new.env(parent = globalenv())
sys.source("tests/testthat/helper-repo.R", envir = env)
tests <- list.files("tests/testthat", "^test-(decontaminate|golden-data)[.]R$", full.names = TRUE)
cov <- file_coverage("decontaminate_metaphlan.R", tests, parent_env = env)
print(cov)
cat(sprintf("Total line coverage of decontaminate_metaphlan.R: %.1f%%\n", percent_coverage(cov)))
