# Troubleshooting

| Symptom | Cause | Fix |
| --- | --- | --- |
| Labels show `<U+2014>`; "unable to translate … to native encoding" | R is running in the C locale | `export LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8` (the Makefile does this) |
| `Figure text is not plain ASCII` | A new label contains a non-ASCII character | Wrap it in `plot_label()` |
| `function 'as_cholmod_sparse' not provided by package 'Matrix'` (UMAP chunks) | `irlba` binary built against a different `Matrix` | Reinstall `irlba` from source (needs gfortran) or use the conda environment |
| `there is no package called 'ggtreeExtra'` | Bioconductor package | `BiocManager::install(c("ggtree", "ggtreeExtra"))` |
| `pandoc version 1.12.3 or higher is required` | No pandoc | Install pandoc, or set `RSTUDIO_PANDOC` to the pandoc bundled with RStudio/Quarto |
| `Mislabeled samples missing from the MetaPhlAn table` | The raw table changed | Check `MISLABELED_SAMPLES` against the new table before continuing |
| `These QC positive controls are not typed positive_control` | Metadata `sample_type` changed | Fix the metadata, or update `QC_POSITIVE_CONTROLS` deliberately |
| `stopifnot(...)` fails in Figure 5, Figure 7 or S6 | A hard-coded sample count no longer matches the data | Expected after a data change: check the new count, then update the assertion and the text |
| `… taller than the A4 page allows` | A print page grew | Reduce panel heights for print mode (`by_mode()`) |
| Conda: `__osx >=11.0 … missing on the system` | conda cannot detect the macOS version | `export CONDA_OVERRIDE_OSX=$(sw_vers -productVersion)` and retry |
| Microbe Directory file unavailable | `input/TMD_data.csv` missing | Skip the `figure-sup6` chunk (`eval = FALSE`) |
