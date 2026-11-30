# Unit tests for decontaminate_metaphlan() against a hand-computed ground truth.
# See write_synthetic_inputs() in helper-repo.R for the fixture layout.

value <- function(table, clade, sample) {
  table[[sample]][table$clade_name == clade]
}

test_that("the noise list holds only non-standard species seen in the matched controls", {
  res <- run_synthetic()
  expect_equal(res$noise$species, "Noise_one")
  expect_equal(unname(res$noise$ceiling_abundance), 0.5)
  expect_equal(unname(res$noise$n_positive_controls), 2)
  expect_equal(unname(res$noise$positive_controls), "PC1;PC2")
  # PC1, PC2, S1 and S2 contain Noise_one; S3 does not, and S4 is not a paper sample.
  expect_equal(res$noise$n_samples_affected, 4L)
  # Escherichia_coli is in both controls but is one of the ten D6300 organisms.
  expect_false("Escherichia_coli" %in% res$noise$species)
})

test_that("mislabeled controls and samples missing from the metadata are dropped", {
  res <- run_synthetic()
  samples <- setdiff(names(res$table), c("clade_name", "NCBI_tax_id"))
  expect_setequal(samples, c("PC1", "PC2", "S1", "S2", "S3_S7"))
  expect_equal(names(res$table)[1:2], c("clade_name", "NCBI_tax_id"))
})

test_that("noise above the ceiling is reduced by the ceiling and carried up and down the lineage", {
  res <- run_synthetic()
  tab <- res$table
  # S1: Noise_one 2 -> 1.5. Removed 0.5 from the species, its genus, phylum and
  # kingdom; the strain bin scales by 1.5/2. Top level is then 59.5 + 40 = 99.5,
  # so every row is multiplied by 100 / 99.5.
  f <- 100 / 99.5
  expect_equal(value(tab, "k__Bacteria|p__P1|g__G1|s__Noise_one", "S1"), round(1.5 * f, 6))
  expect_equal(value(tab, "k__Bacteria|p__P1|g__G1|s__Noise_one|t__SGB1", "S1"), round(1.5 * f, 6))
  expect_equal(value(tab, "k__Bacteria|p__P1|g__G1", "S1"), round(1.5 * f, 6))
  expect_equal(value(tab, "k__Bacteria|p__P1", "S1"), round(59.5 * f, 6))
  expect_equal(value(tab, "k__Bacteria", "S1"), round(59.5 * f, 6))
  expect_equal(value(tab, "k__Bacteria|p__P1|g__G2|s__Real_species", "S1"), round(58 * f, 6))
  expect_equal(value(tab, "UNCLASSIFIED", "S1"), round(40 * f, 6))
})

test_that("noise below the ceiling is removed completely, floored at zero", {
  res <- run_synthetic()
  tab <- res$table
  expect_equal(value(tab, "k__Bacteria|p__P1|g__G1|s__Noise_one", "S2"), 0)
  expect_equal(value(tab, "k__Bacteria|p__P1|g__G1|s__Noise_one|t__SGB1", "S2"), 0)
  expect_equal(value(tab, "k__Bacteria|p__P1|g__G1", "S2"), 0)
  expect_true(all(unlist(tab[, -(1:2)]) >= 0))
})

test_that("samples without noise are unchanged", {
  res <- run_synthetic()
  expect_equal(res$table$S3_S7, c(100, 100, 0, 0, 0, 0, 100, 100, 0))
})

test_that("every sample's top-level rows sum to 100 after renormalisation", {
  res <- run_synthetic()
  top <- !str_detect(res$table$clade_name, fixed("|"))
  sums <- colSums(as.matrix(res$table[top, -(1:2)]))
  expect_equal(unname(sums), rep(100, length(sums)), tolerance = 1e-5)
})

test_that("the sample summary reports removal and renormalisation per sample", {
  res <- run_synthetic()
  s <- res$sample_summary
  expect_equal(s$removed_before_renormalisation[s$sample == "S1"], 0.5)
  expect_equal(s$removed_before_renormalisation[s$sample == "S2"], 0.3)
  expect_equal(s$renormalisation_factor[s$sample == "S1"], 100 / 99.5)
  expect_equal(s$renormalisation_factor[s$sample == "S3"], 1)
})

test_that("the source header is kept and a provenance line is added", {
  res <- run_synthetic()
  head <- readLines(res$table_file, n = 2)
  expect_equal(head[1], "#mpa_test_db")
  expect_match(head[2], "^#decontaminated [0-9]{4}-[0-9]{2}-[0-9]{2}: 1 positive-control noise species")
})

test_that("re-running does not rewrite an unchanged table (regression: date-only churn)", {
  res <- run_synthetic()
  lines <- readLines(res$table_file)
  stamp <- which(startsWith(lines, "#decontaminated "))
  lines[stamp] <- sub("[0-9]{4}-[0-9]{2}-[0-9]{2}", "2000-01-01", lines[stamp])
  writeLines(lines, res$table_file)

  run_synthetic(dir = res$dir)
  expect_identical(readLines(res$table_file), lines)
  # No temporary files are left next to the output.
  expect_setequal(list.files(res$dir), c("metaphlan.tsv", "metadata.csv", "noise.tsv", "decontaminated.tsv"))
})

test_that("a changed result does replace the table on disk", {
  res <- run_synthetic()
  lines <- readLines(res$table_file)
  writeLines(c(lines[1:2], "clade_name\tstale"), res$table_file)
  run_synthetic(dir = res$dir)
  expect_identical(undated_lines(res$table_file), undated_lines(file.path(run_synthetic()$table_file)))
})

test_that("missing or mistyped controls fail loudly", {
  inp <- write_synthetic_inputs(tempfile("decon_err_"))
  call <- function(...) {
    decontaminate_metaphlan(
      metaphlan_file = inp$metaphlan, metadata_file = inp$metadata,
      noise_out = file.path(inp$dir, "n.tsv"), table_out = file.path(inp$dir, "t.tsv"),
      quiet = TRUE, ...
    )
  }
  expect_error(
    call(positive_control_ids = c("PC1", "PC2"), mislabeled_ids = c("MIS1", "MISSING")),
    "Mislabeled samples missing from the MetaPhlAn table: MISSING"
  )
  expect_error(
    call(positive_control_ids = c("PC1", "S1"), mislabeled_ids = c("MIS1", "MIS2")),
    "not typed positive_control in the metadata: S1"
  )
  md <- read_csv(inp$metadata, show_col_types = FALSE)
  write_csv(bind_rows(md, tibble(sample_name = "PC3", sample_type = "positive_control")), inp$metadata)
  expect_error(
    call(positive_control_ids = c("PC1", "PC3"), mislabeled_ids = c("MIS1", "MIS2")),
    "have no MetaPhlAn column: PC3"
  )
})

test_that("an empty noise list leaves every sample unchanged", {
  res <- run_synthetic(zymo_species = c(ZYMO_D6300_SPECIES, "Noise_one"))
  expect_equal(nrow(res$noise), 0)
  inp_tab <- read_tsv(file.path(res$dir, "metaphlan.tsv"), comment = "#", show_col_types = FALSE)
  expect_equal(res$table$S1, inp_tab$S1)
})
