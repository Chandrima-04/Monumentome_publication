# Common development tasks. Run `make help` for the list.
#
# All targets run from the repository root. R must be on PATH (for example
# after `conda activate monumentome-figures`, see environment.yml).

SHELL := /bin/bash
RSCRIPT ?= Rscript
# The notebooks contain UTF-8 text; never run them under the C locale.
export LANG ?= en_US.UTF-8
export LC_ALL ?= en_US.UTF-8

NOTEBOOKS := paper_figures.Rmd supplementary_figures.Rmd

.PHONY: help install env test coverage lint shellcheck check decontaminate figures main supplementary clean-render

help:  ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-15s %s\n", $$1, $$2}'

env:  ## Create the conda environment (monumentome-figures)
	conda env create -f environment.yml

install:  ## Install the R dependencies declared in DESCRIPTION into the active R
	$(RSCRIPT) -e 'if (!requireNamespace("pak", quietly = TRUE)) install.packages("pak", repos = "https://cloud.r-project.org"); pak::local_install_deps(dependencies = TRUE, ask = FALSE)'

test:  ## Run the automated tests
	$(RSCRIPT) tests/testthat.R

coverage:  ## Line coverage of decontaminate_metaphlan.R from the tests
	$(RSCRIPT) scripts/coverage.R

lint:  ## Lint the R script and tests (lintr)
	$(RSCRIPT) -e 'files <- c("decontaminate_metaphlan.R", list.files("tests", "[.]R$$", recursive = TRUE, full.names = TRUE)); l <- unlist(lapply(files, lintr::lint), recursive = FALSE); print(l); quit(status = length(l) > 0)'

shellcheck:  ## Lint the SLURM shell scripts
	shellcheck bash_script/*.sh

check: test shellcheck lint  ## Everything CI runs on every push

decontaminate:  ## Regenerate the positive-control-noise-subtracted MetaPhlAn table
	$(RSCRIPT) decontaminate_metaphlan.R

main:  ## Render paper_figures.Rmd (main figures, writes paper_output/)
	$(RSCRIPT) -e 'rmarkdown::render("paper_figures.Rmd")'

supplementary:  ## Render supplementary_figures.Rmd (writes paper_output/)
	$(RSCRIPT) -e 'rmarkdown::render("supplementary_figures.Rmd")'

figures: main supplementary  ## Render both notebooks

clean-render:  ## Discard regenerated outputs and restore the committed ones
	git checkout -- paper_output $(NOTEBOOKS:.Rmd=.html)
