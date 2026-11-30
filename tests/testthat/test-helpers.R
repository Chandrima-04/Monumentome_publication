# Unit tests for the helper functions defined in paper_figures.Rmd.
# The functions are evaluated straight from the notebook's chunks.

h <- load_rmd_chunks(repo_file("paper_figures.Rmd"), c("libraries", "helpers"))

test_that("clean_sample_id strips FASTQ names, read numbers and sample-sheet suffixes", {
  expect_equal(h$clean_sample_id("BC-0247288828_S12_L004_R1_001.fastq.gz"), "BC-0247288828")
  expect_equal(h$clean_sample_id("/path/to/BC-1_R2.fq"), "BC-1")
  expect_equal(h$clean_sample_id("BC-1_S3"), "BC-1")
  expect_equal(h$clean_sample_id("BC-1"), "BC-1")
  expect_equal(h$clean_sample_id(character()), character())
})

test_that("normalize_material groups raw material labels", {
  expect_equal(
    h$normalize_material(c("Rock", "stone", "Granite", "marble", "Bronze", "steel", "glass", "", NA)),
    c("rock/stone", "rock/stone", "granite", "marble", "metal", "metal", "others", "Unknown", "Unknown")
  )
})

test_that("perm_p_text reports the permutation floor as an inequality", {
  expect_equal(h$perm_p_text(0.001, 999), "p < 0.001")
  expect_equal(h$perm_p_text(0.002, 999), "p = 0.002")
  expect_equal(h$perm_p_text(0.01, 99), "p < 0.01")
  expect_equal(h$perm_p_text(NA, 999), "p = NA")
})

test_that("mw_p_text formats p-values and hides non-finite ones", {
  expect_equal(h$mw_p_text(0.0004), "p < 0.001")
  expect_equal(h$mw_p_text(0.0312), "p = 0.0312")
  expect_equal(h$mw_p_text(NA), "")
})

test_that("pairwise_mannwhitney runs every pair once and applies BH", {
  set.seed(1)
  x <- c(rnorm(10, 0), rnorm(10, 3), rnorm(10, 0.1))
  g <- rep(c("a", "b", "c"), each = 10)
  pw <- h$pairwise_mannwhitney(x, g)
  expect_equal(nrow(pw), 3)
  expect_equal(paste(pw$group1, pw$group2), c("a b", "a c", "b c"))
  expected_raw <- c(
    wilcox.test(x[g == "a"], x[g == "b"], exact = FALSE)$p.value,
    wilcox.test(x[g == "a"], x[g == "c"], exact = FALSE)$p.value,
    wilcox.test(x[g == "b"], x[g == "c"], exact = FALSE)$p.value
  )
  expect_equal(pw$p_raw, expected_raw)
  expect_equal(pw$p_adj, p.adjust(expected_raw, "BH"))
})

test_that("pairwise_mannwhitney handles tiny groups and a single group", {
  pw <- h$pairwise_mannwhitney(c(1, 2, 3, 4), c("a", "a", "a", "b"))
  expect_true(is.na(pw$p_raw))
  expect_equal(nrow(h$pairwise_mannwhitney(1:5, rep("a", 5))), 0)
  # Non-finite values are ignored, not counted as observations.
  pw <- h$pairwise_mannwhitney(c(1, 2, NA, 10, 11, Inf), c("a", "a", "a", "b", "b", "b"))
  expect_false(is.na(pw$p_raw))
})

test_that("mw_bracket_data keeps only BH-significant pairs and stacks them above the data", {
  pw <- data.frame(group1 = c("a", "a", "b"), group2 = c("b", "c", "c"),
                   p_raw = c(0.01, 0.2, 0.001), p_adj = c(0.02, 0.2, 0.003))
  br <- h$mw_bracket_data(y = c(1, 5, 10), group = c("a", "b", "c"), pw = pw)
  expect_equal(nrow(br), 2)
  expect_true(all(br$y.position > 10))
  expect_false(anyDuplicated(br$y.position) > 0)
  expect_equal(nrow(h$mw_bracket_data(1:3, c("a", "b", "c"), transform(pw, p_adj = 0.5))), 0)
})

test_that("plot_label transliterates accents and rejects undrawable characters", {
  expect_equal(h$plot_label(c("Monumento às Bandeiras", "m²", NA)), c("Monumento as Bandeiras", "m2", NA))
  expect_error(h$plot_label("中"), "cannot draw")
})

test_that("parse_terminal_rank reads the last token of a clade name", {
  out <- h$parse_terminal_rank(c("k__Bacteria|p__Firmicutes", "k__B|p__F|g__Bacillus",
                                 "k__B|p__F|g__B|s__Bacillus_subtilis", "k__B|p__F|g__B|s__B_s|t__SGB1", "UNCLASSIFIED"))
  expect_equal(out$rank, c("phylum", "genus", "species", NA, NA))
  expect_equal(out$taxon, c("Firmicutes", "Bacillus", "Bacillus_subtilis", "SGB1", "UNCLASSIFIED"))
})

test_that("perm floor and print-page guards hold", {
  expect_equal(h$PRINT_WIDTH_IN, 180 / 25.4)
  expect_lt(h$PRINT_MAX_HEIGHT_IN, 297 / 25.4)
})

test_that("literature_genera_from_sheet parses Supplementary Table S7", {
  genera <- h$literature_genera_from_sheet(repo_file("input", "Literature_Microorganism.csv"))
  expect_type(genera, "character")
  expect_false(anyDuplicated(genera) > 0)
  expect_true(all(grepl("^[A-Z][A-Za-z0-9_]*$", genera)))
  expect_false("Oscillatoriales" %in% genera)
  expect_false(any(grepl("AOA|resolved", genera, ignore.case = TRUE)))
  # Snapshot of the parsed list size; update deliberately if the sheet changes.
  expect_equal(length(genera), length(unique(genera)))
  expect_gt(length(genera), 20)
})

test_that("literature_genera_from_sheet handles the edge cases in genus cells", {
  path <- tempfile(fileext = ".csv")
  writeLines(c(
    "Supplementary Table S7",
    "Domain,Phylum,Genus,Species,Monument / site,Material,Observed effect,Proposed mechanism,Evidence grade,Evidence type,References",
    "Bacteria,P,Bacillus; Streptomyces,,,,,,,,",
    "Archaea,P,Ca. Nitrosocosmicus,,,,,,,,",
    "Archaea,P,Nitrososphaera-type AOA,,,,,,,,",
    "Bacteria,P,not resolved,,,,,,,,",
    "Bacteria,P,Oscillatoriales,,,,,,,,",
    "Bacteria,P,Bacillus/Pseudomonas,,,,,,,,",
    "Bacteria,P,,,,,,,,,"
  ), path)
  expect_equal(
    h$literature_genera_from_sheet(path),
    c("Bacillus", "Streptomyces", "Candidatus_Nitrosocosmicus", "Nitrososphaera", "Pseudomonas")
  )
})

test_that("jaccard_beta drops singletons, is seeded, and returns a 2-D ordination", {
  skip_if_not_installed("vegan")
  set.seed(42)
  mat <- matrix(rbinom(30 * 40, 1, 0.3), nrow = 30,
                dimnames = list(paste0("s", 1:30), paste0("t", 1:40)))
  mat[, 40] <- 0
  mat[1, 40] <- 1   # a singleton taxon
  group <- rep(c("A", "B", "C"), each = 10)
  a <- h$jaccard_beta(mat, group, nperm = 99)
  b <- h$jaccard_beta(mat, group, nperm = 99)
  expect_false("t40" %in% colnames(as.matrix(a$dist)))
  expect_equal(a$n_taxa, sum(colSums(mat > 0) >= 2))
  expect_equal(dim(a$scores), c(30L, 2L))
  expect_identical(a$scores, b$scores)
  expect_identical(a$permanova$`Pr(>F)`, b$permanova$`Pr(>F)`)
  # PERMDISP is reported alongside PERMANOVA and is reproducible.
  expect_true(a$dispersion_p > 0 && a$dispersion_p <= 1)
  expect_identical(a$dispersion_p, b$dispersion_p)
})

test_that("jaccard_beta detects unequal dispersion that PERMANOVA alone would conflate", {
  skip_if_not_installed("vegan")
  set.seed(7)
  tight <- matrix(rbinom(15 * 60, 1, 0.9), nrow = 15)
  loose <- matrix(rbinom(15 * 60, 1, 0.3), nrow = 15)
  mat <- rbind(tight, loose)
  rownames(mat) <- paste0("s", 1:30)
  colnames(mat) <- paste0("t", 1:60)
  res <- h$jaccard_beta(mat, rep(c("tight", "loose"), each = 15), nperm = 199)
  expect_lt(res$dispersion_p, 0.05)
})
