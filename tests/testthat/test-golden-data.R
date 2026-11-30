# Numerical regression tests on the real study data.
#
# These pin the published analysis inputs: if a refactor of the decontamination
# changes a single value in the transformed table or the noise list, these fail.

test_that("decontaminating the raw table reproduces the committed outputs exactly", {
  raw <- repo_file("input", "metaphlan_merged_all_taxa.tsv")
  skip_if_not(file.exists(raw), "raw MetaPhlAn table not present")
  out <- tempfile("golden_")
  dir.create(out)
  res <- decontaminate_metaphlan(
    repo_root(),
    noise_out = file.path(out, "noise.tsv"),
    table_out = file.path(out, "table.tsv"),
    quiet = TRUE
  )
  expect_identical(
    undated_lines(res$table_file),
    undated_lines(repo_file("input", "metaphlan_merged_all_taxa_decontaminated.tsv"))
  )
  expect_identical(
    readLines(res$noise_file),
    readLines(repo_file("input", "positive_control_noise_species.tsv"))
  )
})

test_that("headline numbers of the decontamination are stable", {
  raw <- repo_file("input", "metaphlan_merged_all_taxa.tsv")
  skip_if_not(file.exists(raw), "raw MetaPhlAn table not present")
  out <- tempfile("golden_")
  dir.create(out)
  res <- decontaminate_metaphlan(
    repo_root(),
    noise_out = file.path(out, "noise.tsv"),
    table_out = file.path(out, "table.tsv"),
    quiet = TRUE
  )
  expect_equal(nrow(res$noise), 12L)
  expect_equal(res$noise$species[1], "Bacillus_vallismortis")
  expect_equal(nrow(res$sample_summary), 224L)
  expect_equal(sum(res$sample_summary$removed_before_renormalisation > 0), 85L)
  expect_equal(max(res$sample_summary$removed_before_renormalisation), 0.03978, tolerance = 1e-6)
})

test_that("the metadata has unique sample names and the expected control counts", {
  md <- read_csv(repo_file("input", "Monumentome_metadata.csv"), show_col_types = FALSE, name_repair = "unique")
  expect_false(anyDuplicated(md$sample_name) > 0)
  counts <- table(md$sample_type)
  expect_equal(as.integer(counts[["positive_control"]]), 2L)
  expect_equal(as.integer(counts[["negative_control"]]), 11L)
  expect_true(all(QC_POSITIVE_CONTROLS %in% str_remove(md$sample_name[md$sample_type == "positive_control"], "_S[0-9]+.*$")))
  expect_false(any(str_remove(md$sample_name, "_S[0-9]+.*$") %in% MISLABELED_SAMPLES))
})

test_that("Figure 1B counts monument samples only, not sequencing controls (regression)", {
  md <- read_csv(repo_file("input", "Monumentome_metadata.csv"), show_col_types = FALSE, name_repair = "unique")
  monument_samples <- md[!md$sample_type %in% c("positive_control", "negative_control"), ]
  expect_equal(nrow(md), 229L)
  expect_equal(nrow(monument_samples), 216L)
  # The figure chunk must drop the controls before counting.
  chunk <- rmd_chunk(repo_file("paper_figures.Rmd"), "figure1")
  start <- grep("^original_counts <- metadata %>%", chunk)
  expect_length(start, 1L)
  expect_match(chunk[start + 1L], "filter\\(!sample_type %in% SEQUENCING_CONTROL_TYPES\\)")
  expect_true(any(grepl("stopifnot(sum(original_counts$n_samples) == 216L)", chunk, fixed = TRUE)))
})
