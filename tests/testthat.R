# Entry point for the automated test suite.
#
#   Rscript tests/testthat.R          # from the repository root
#   make test                         # same thing
#
# The repository is an analysis project, not an R package, so the tests load
# code straight from decontaminate_metaphlan.R and from named chunks of the
# two R Markdown notebooks (see tests/testthat/helper-repo.R).

library(testthat)

# The notebooks contain UTF-8 text (em dashes in group names). Under a C locale
# R cannot represent them, so make sure the tests run in a UTF-8 locale.
if (!l10n_info()$`UTF-8`) {
  for (loc in c("en_US.UTF-8", "C.UTF-8")) {
    if (nzchar(suppressWarnings(Sys.setlocale("LC_CTYPE", loc)))) break
  }
}

root <- normalizePath(".", winslash = "/")
if (!file.exists(file.path(root, "decontaminate_metaphlan.R"))) {
  root <- normalizePath("..", winslash = "/")
}
Sys.setenv(MONUMENTOME_ROOT = root)

reporter <- if (interactive()) "progress" else ProgressReporter$new(show_praise = FALSE)
result <- test_dir(file.path(root, "tests", "testthat"), reporter = reporter, stop_on_failure = TRUE)
