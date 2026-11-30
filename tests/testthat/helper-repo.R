# Shared test helpers. testthat sources every helper-*.R file before the tests.

suppressPackageStartupMessages({
  library(readr)
  library(dplyr)
  library(tidyr)
  library(stringr)
})

#' Repository root, whether the tests are run from the root or from tests/testthat.
repo_root <- function() {
  root <- Sys.getenv("MONUMENTOME_ROOT", "")
  if (nzchar(root)) return(root)
  candidates <- c(".", "..", "../..")
  hit <- candidates[file.exists(file.path(candidates, "decontaminate_metaphlan.R"))]
  if (!length(hit)) stop("Cannot find the repository root from ", getwd())
  normalizePath(hit[[1]], winslash = "/")
}

repo_file <- function(...) file.path(repo_root(), ...)

#' Source of one named chunk of an R Markdown file, as a character vector.
#'
#' The notebooks are deliberately self-contained, so their helper functions are
#' tested in place rather than copied into a package. A chunk header looks like
#' ```{r label, option = value}; the chunk ends at the next line that is exactly ```.
rmd_chunk <- function(rmd, label) {
  lines <- readLines(rmd, warn = FALSE, encoding = "UTF-8")
  header <- grep(paste0("^```\\{r ", label, "[,}]"), lines)
  if (length(header) != 1L) stop("Chunk '", label, "' found ", length(header), " times in ", rmd)
  ends <- which(lines == "```")
  end <- ends[ends > header][1]
  lines[(header + 1L):(end - 1L)]
}

#' Evaluate chunks of a notebook in a fresh environment and return it.
#'
#' Chunks are run with the working directory set to a temporary folder, so that
#' set-up code such as dir.create(OUTPUT_DIR) does not touch the repository.
load_rmd_chunks <- function(rmd, labels) {
  env <- new.env(parent = globalenv())
  old <- setwd(tempdir())
  on.exit(setwd(old), add = TRUE)
  for (label in labels) {
    eval(parse(text = rmd_chunk(rmd, label), encoding = "UTF-8"), envir = env)
  }
  env
}

#' Source text of a top-level function definition `name <- function(...) { ... }`.
function_source <- function(lines, name) {
  start <- grep(paste0("^", name, " <- function\\("), lines)
  if (length(start) != 1L) stop("Function '", name, "' defined ", length(start), " times")
  end <- which(lines == "}")
  end <- end[end > start][1]
  lines[start:end]
}

#' Lines of a written table without the dated "#decontaminated" provenance line.
undated_lines <- function(path) {
  x <- readLines(path)
  x[!startsWith(x, "#decontaminated ")]
}

#' Write a small MetaPhlAn-style merged table and matching metadata.
#'
#' Ground truth for the decontamination tests. Columns:
#'   PC1, PC2   matched positive controls (ZymoBIOMICS D6300)
#'   MIS1/MIS2  mislabeled controls, which must be dropped from the output
#'   S1         contains noise above the ceiling (partial subtraction)
#'   S2         contains noise below the ceiling (removed completely)
#'   S3_S7      no noise; the _S7 suffix must be stripped when matching metadata
#'   S4         absent from the metadata, so it is not a paper sample
#' The noise species is Noise_one (ceiling 0.5 = max over PC1, PC2).
#' Escherichia_coli is in both controls but is a D6300 member, so it is not noise.
write_synthetic_inputs <- function(dir) {
  dir.create(dir, recursive = TRUE, showWarnings = FALSE)
  clades <- c(
    "k__Bacteria",
    "k__Bacteria|p__P1",
    "k__Bacteria|p__P1|g__G1",
    "k__Bacteria|p__P1|g__G1|s__Noise_one",
    "k__Bacteria|p__P1|g__G1|s__Noise_one|t__SGB1",
    "k__Bacteria|p__P1|g__G1|s__Escherichia_coli",
    "k__Bacteria|p__P1|g__G2",
    "k__Bacteria|p__P1|g__G2|s__Real_species",
    "UNCLASSIFIED"
  )
  #            k      p      G1     Noise  t      Ecoli  G2     Real   UNCL
  cols <- list(
    PC1   = c(100,   100,   100,   0.5,   0.5,   99.5,  0,     0,     0),
    PC2   = c(100,   100,   100,   0.2,   0.2,   99.8,  0,     0,     0),
    MIS1  = c(100,   100,   0,     0,     0,     0,     100,   100,   0),
    MIS2  = c(100,   100,   0,     0,     0,     0,     100,   100,   0),
    S1    = c(60,    60,    2,     2,     2,     0,     58,    58,    40),
    S2    = c(70,    70,    0.3,   0.3,   0.3,   0,     69.7,  69.7,  30),
    S3_S7 = c(100,   100,   0,     0,     0,     0,     100,   100,   0),
    S4    = c(100,   100,   1,     1,     1,     0,     99,    99,    0)
  )
  table <- tibble(clade_name = clades, NCBI_tax_id = as.character(seq_along(clades)), !!!cols)
  mp_file <- file.path(dir, "metaphlan.tsv")
  writeLines("#mpa_test_db", mp_file)
  write_tsv(table, mp_file, append = TRUE, col_names = TRUE)

  metadata <- tibble(
    sample_name = c("PC1", "PC2", "S1", "S2", "S3"),
    sample_type = c("positive_control", "positive_control", "experiment", "experiment", "experiment")
  )
  md_file <- file.path(dir, "metadata.csv")
  write_csv(metadata, md_file)
  list(metaphlan = mp_file, metadata = md_file, dir = dir)
}

#' Run decontaminate_metaphlan() on the synthetic inputs.
run_synthetic <- function(dir = tempfile("decon_"), ...) {
  inp <- write_synthetic_inputs(dir)
  res <- decontaminate_metaphlan(
    metaphlan_file = inp$metaphlan,
    metadata_file = inp$metadata,
    noise_out = file.path(dir, "noise.tsv"),
    table_out = file.path(dir, "decontaminated.tsv"),
    positive_control_ids = c("PC1", "PC2"),
    mislabeled_ids = c("MIS1", "MIS2"),
    quiet = TRUE,
    ...
  )
  res$dir <- dir
  res$table <- read_tsv(res$table_file, comment = "#", show_col_types = FALSE)
  res
}

# Load the standalone script once. Its `if (sys.nframe() == 0)` guard keeps it
# from running on the real data when sourced.
source(repo_file("decontaminate_metaphlan.R"), local = globalenv())
