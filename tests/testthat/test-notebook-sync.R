# Drift guards for code that is intentionally duplicated.
#
# Both notebooks are self-contained (they can be knitted on their own), so each
# carries its own copy of decontaminate_metaphlan() and of the shared helpers.
# These tests make sure the copies never silently diverge.

notebooks <- c("paper_figures.Rmd", "supplementary_figures.Rmd")

test_that("both notebooks embed the exact decontaminate_metaphlan() from the script", {
  script <- function_source(readLines(repo_file("decontaminate_metaphlan.R")), "decontaminate_metaphlan")
  for (nb in notebooks) {
    inline <- function_source(readLines(repo_file(nb), encoding = "UTF-8"), "decontaminate_metaphlan")
    expect_identical(inline, script, info = nb)
  }
})

test_that("both notebooks use the same control and standard definitions as the script", {
  script_env <- new.env()
  script_lines <- readLines(repo_file("decontaminate_metaphlan.R"))
  for (nb in notebooks) {
    nb_lines <- readLines(repo_file(nb), encoding = "UTF-8")
    for (const in c("QC_POSITIVE_CONTROLS", "MISLABELED_SAMPLES", "ZYMO_D6300_SPECIES")) {
      grab <- function(lines) {
        start <- grep(paste0("^", const, " <- c\\("), lines)
        end <- which(lines == ")")
        end <- end[end > start][1]
        eval(parse(text = lines[start:end]))
      }
      expect_identical(grab(nb_lines), grab(script_lines), info = paste(nb, const))
    }
  }
})

test_that("functions shared by both notebooks are defined identically", {
  shared <- c(
    "clean_sample_id", "set_figure_mode", "paper_theme", "plot_label", "figure_text",
    "save_figure", "save_panel", "perm_p_text", "jaccard_beta", "pairwise_mannwhitney",
    "mw_p_text", "mw_bracket_data", "save_page", "literature_genera_from_sheet"
  )
  main <- readLines(repo_file("paper_figures.Rmd"), encoding = "UTF-8")
  supp <- readLines(repo_file("supplementary_figures.Rmd"), encoding = "UTF-8")
  for (fn in shared) {
    expect_identical(function_source(supp, fn), function_source(main, fn), info = fn)
  }
})

test_that("normalize_material() behaves the same in both notebooks", {
  # The two copies are written differently (one has an explicit "others" branch)
  # but must map every input the same way.
  main <- load_rmd_chunks(repo_file("paper_figures.Rmd"), c("libraries", "helpers"))
  supp <- load_rmd_chunks(repo_file("supplementary_figures.Rmd"), "libraries")
  x <- c("Rock", " stone ", "rock/stone", "GRANITE", "marble", "bronze", "steel", "gold",
         "metal", "other", "others", "wood", "", NA)
  expect_identical(supp$normalize_material(x), main$normalize_material(x))
})

test_that("the analysis constants agree between the notebooks", {
  main <- load_rmd_chunks(repo_file("paper_figures.Rmd"), "libraries")
  supp <- load_rmd_chunks(repo_file("supplementary_figures.Rmd"), "libraries")
  for (const in c("MIN_DETECTED_SPECIES", "RANDOM_SEED", "N_PERMUTATIONS", "RICHNESS_PERMUTATIONS",
                  "ELLIPSE_LEVEL", "CORE_THRESHOLD", "MATERIAL_COLORS", "FOCAL_GROUP_LEVELS",
                  "FOCAL_GROUP_COLORS", "SEQUENCING_CONTROL_TYPES")) {
    expect_identical(supp[[const]], main[[const]], info = const)
  }
})
