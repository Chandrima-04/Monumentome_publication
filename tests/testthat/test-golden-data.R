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

test_that("figure code keeps the review fixes in place (regression)", {
  main <- readLines(repo_file("paper_figures.Rmd"), encoding = "UTF-8")
  supp <- readLines(repo_file("supplementary_figures.Rmd"), encoding = "UTF-8")
  # S2A: samples without a MetaPhlAn profile are not plotted as 0 species.
  load <- rmd_chunk(repo_file("supplementary_figures.Rmd"), "load-size-data")
  expect_true(any(grepl("filter(sample_name_clean %in% sample_cols)", load, fixed = TRUE)))
  # S2B: no paired test of clean against original bases (true by construction).
  expect_false(any(grepl("wilcox_test", supp)))
  # Figure 4: one BH family across all panels, gated on the Kruskal-Wallis test.
  fig4 <- rmd_chunk(repo_file("paper_figures.Rmd"), "figure4")
  expect_true(any(grepl('all_pairwise$p_adj <- p.adjust(all_pairwise$p_raw, method = "BH")', fig4, fixed = TRUE)))
  expect_true(any(grepl("kw$p.value >= 0.05) pw$p_adj <- NA_real_", fig4, fixed = TRUE)))
  # Figure 5B reports a rank correlation next to the linear fit.
  fig5 <- rmd_chunk(repo_file("paper_figures.Rmd"), "figure5")
  expect_true(any(grepl('method = "spearman"', fig5, fixed = TRUE)))
  # Unprofiled samples are listed, not dropped silently.
  expect_true(any(grepl("unprofiled_samples <- metadata", main, fixed = TRUE)))
})

test_that("five sequenced samples have no MetaPhlAn profile", {
  md <- read_csv(repo_file("input", "Monumentome_metadata.csv"), show_col_types = FALSE, name_repair = "unique")
  cols <- names(read_tsv(repo_file("input", "metaphlan_merged_all_taxa_decontaminated.tsv"),
                         comment = "#", n_max = 1, show_col_types = FALSE))
  ids <- str_remove(md$sample_name, "_S[0-9]+.*$")
  missing <- ids[!md$sample_type %in% c("positive_control", "negative_control") &
                   !ids %in% str_remove(cols, "_S[0-9]+.*$")]
  expect_setequal(missing, c("BC-0302366932", "BC-0302366878", "BC-0302382633", "BC-0302381989", "BC-0302378790"))
})

test_that("the metadata carries no names of people", {
  md <- read_csv(repo_file("input", "Monumentome_metadata.csv"), show_col_types = FALSE, name_repair = "unique")
  expect_false("who_swabbed" %in% names(md))
})
