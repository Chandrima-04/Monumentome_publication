# Repository audit – Monumentome_publication

**Date:** 2026-11-30 · **Branch:** `develop` (from `main` @ `ca4c4d1`) · **Scope:** whole repository

## 1. Executive summary

**Purpose.** This repository holds the analysis behind the Monumentome paper. SLURM
scripts take raw shotgun reads through trimming, human-read removal and MetaPhlAn 4
profiling. An R script subtracts the noise seen in the positive controls. Two R
Markdown notebooks produce Figures 1–7 and S1–S7 from the committed tables.

**Overall assessment.** The scientific code is careful. Assumptions are written next to
the code, colours are colour-blind checked, every stochastic step is seeded, and the
notebooks guard their own invariants with `stopifnot`. On a clean checkout the
committed tables reproduce byte for byte, and the figures reproduce up to font
rendering. The weaknesses were all in engineering:

- no tests or CI
- no dependency declaration
- a README too thin for an outsider to reproduce the work
- a decontamination step that rewrote a tracked input file on every knit
- SLURM scripts that kept going after a failed command

| | Before | After |
| --- | --- | --- |
| Weighted quality score | **38 / 100** | **73 / 100** |
| Automated tests | 0 | 123 expectations, 4 files |
| CI | none | tests, coverage, lint, ShellCheck, full render check |
| Published results changed | – | **none** |

**Most important risks still open** (each needs the authors; see §4 and
`docs/known-issues.md`):

- Figure 1B counts the sequencing controls (K1).
- Figure S2A plots 4 samples that have no profile as "0 species" (K2).
- 4 sequenced samples are dropped without any message (K3).
- Several tests treat repeated swabs from one monument as independent samples (Q2).

## 2. Inventory

| Item | Finding |
| --- | --- |
| Languages | R (≈4,700 lines in 2 notebooks and 1 script), Bash (3 SLURM scripts) |
| Entry points | `paper_figures.Rmd`, `supplementary_figures.Rmd`, `decontaminate_metaphlan.R`, `bash_script/*.sh` |
| Key dependencies | tidyverse, ggplot2 and friends, vegan, uwot, ape, ggtree/ggtreeExtra (Bioconductor), magick, readxl |
| Inputs | 8 files in `input/` (≈42 MB); raw reads are not in the repository |
| Outputs | `paper_output/` (≈90 files), 2 rendered HTML files (≈65 MB), all committed |
| History | 22 commits, one author, mostly "Add files via upload"; no tags or releases |
| Size | 265 MB working tree, 112 MB `.git` |
| License | MIT, © 2026 Chandrima Bhattacharya |
| Before the audit | README only; no tests, CI, dependency list, CITATION, changelog or contribution guide |

Data flow and notebook structure: [docs/architecture.md](docs/architecture.md).

## 3. Baseline

| Check | Result |
| --- | --- |
| Regenerate the decontaminated table from the raw table | **identical** except the dated header line (verified) |
| Render both notebooks on the local R 4.3.2 | **failed** in the UMAP chunk. The cause is local: the `irlba` binary is ABI-incompatible with `Matrix`, not a repository bug. Rendering under the C locale also corrupts the em dashes. |
| Render with an exact dense-SVD stand-in for `irlba` and a UTF-8 locale | **passed** (60 s + 76 s). All `input/` files and the 3 TSV outputs byte-identical; every PNG the same size, most under 1% of pixels different. See [docs/reproducibility.md](docs/reproducibility.md). |
| `conda env create -f environment.yml` | solve **succeeds** on osx-arm64; the install could not finish in this sandbox (codesign blocked) |
| ShellCheck, original scripts | 20+ warnings: unquoted variables, array-from-command-substitution, `cd` without a guard |
| Tests, coverage, lint | none existed |

## 4. Findings

Severity scale: P0 = critical, P1 = high, P2 = moderate, P3 = minor, P4 = optional.

### Confirmed and fixed

| ID | Sev | Location | Finding | Fix | Validation |
| --- | --- | --- | --- | --- | --- |
| F1 | P2 | `decontaminate_metaphlan.R` (and both notebooks) | Every knit rewrote `input/metaphlan_merged_all_taxa_decontaminated.tsv` with a new date, dirtying a tracked input even when no value changed. The write was not atomic either. | Write to a temp file; replace only if the content (ignoring the date line) differs; rename into place. | Regression test `re-running does not rewrite…`; after a full render, `input/` was byte-identical |
| F2 | P1 | `bash_script/metaphlan4.sh` | No `set -e`: a failed step went on to the next. With an array index past the end of the sample list, `work_dir` was empty and `rm -rf $work_dir; mkdir -p $work_dir; cd $work_dir` ran on an empty argument. | `set -euo pipefail` after conda activation; guard against an empty sample name; quote everything | ShellCheck clean, `bash -n` |
| F3 | P2 | `bash_script/bowtie_humanremoval.sh`, `trim_gallore.sh` | Same missing fail-fast and quoting. A failed Bowtie2 run would still delete the SAM and continue. | Same as F2 | ShellCheck clean, `bash -n` |
| F4 | P3 | `supplementary_figures.Rmd` S3 | The text and filter said ellipses are drawn for groups of ≥ 3, but `stat_ellipse()` needs ≥ 4, so groups of 3 silently got none. | Text and filter now say 4; drawn output unchanged | Render |
| F5 | P3 | `supplementary_figures.Rmd` S7 | The comment described a filter that cannot remove anything. | Comment now explains where the 8 samples are dropped | – |
| F6 | P3 | `decontaminate_metaphlan.R` | The mislabeled-control IDs were a hard-coded global, so the function could not be tested on synthetic data. | `mislabeled_ids` argument; default unchanged | Unit tests |
| F7 | P3 | `decontaminate_metaphlan.R` | CRLF line endings, while the copies in the notebooks used LF | Converted to LF; `.gitattributes` added | Drift test |

### Confirmed; later implemented at the maintainer's request (see CHANGELOG)

| ID | Sev | Location | Finding | Impact |
| --- | --- | --- | --- | --- |
| K1 | P2 | `paper_figures.Rmd` Fig 1B | Counted 13 sequencing controls as monument samples. **Fixed after the audit at the author's request; no-data record removed 2026-12-02** (see CHANGELOG) | 228 → 215 bars; Thessaloniki 14 → 8 (6th → 8th) |
| K2 | P2 | `supplementary_figures.Rmd` S2A | 4 samples without a profile are plotted as 0 species and included in Spearman | rho 0.812 → 0.833; n 215 → 211 |
| K3 | P2 | both notebooks | 4 "Sequenced" samples have no MetaPhlAn profile and are dropped silently (all 4 would be focal) | None on figures; Methods should explain |
| K4 | P3 | S7 | 8 focal samples have no IS rows and are dropped; if that means "zero IS", panels A/C change | KW p ≈ 0.28 would change |

### Scientific questions (no code defect)

Q1–Q8 in [docs/known-issues.md](docs/known-issues.md) cover:

- PERMANOVA with unequal dispersion
- pseudo-replication of swabs within monuments
- the Figure 5B pooled regression
- the scope of BH correction in Figure 4
- a tautological paired test in S2B
- unclassified bins counted as taxa
- exact-name Microbe Directory matching
- a missing n in the Figure 2F text

### Verified correct

Checked by two independent reviews with executable checks against the real data:

- **Focal-group rules.** Using `monument` for the US groups is required, because `monument_final` holds site codes. Groups are 14/15/15/29/39 = 112.
- **Sample identifiers.** There are no duplicates in the metadata or the table.
- **Richness.** `specnumber` equals the species counts.
- **Seeds.** Every stochastic step is seeded.
- **Jaccard / PERMANOVA inputs.** These are aligned with their groups.
- **PAIS-NN.** Proportions sum to 1.
- **Literature parser.** 50 genera.
- **S5 core species.** Values spot-checked.
- **S2 units.** The /1e9 conversion matches the `*_Gb` columns.
- **Cross-notebook consistency.** Both notebooks define identical sample sets.

### Security and privacy

| ID | Sev | Finding | Status |
| --- | --- | --- | --- |
| S1 | P3 | `trim_gallore.sh` contains a personal e-mail address (`--mail-user`) | Removed (commit 11) |
| S2 | P3 | Metadata includes `who_swabbed` (people's names) and swab coordinates | `who_swabbed` removed and purged from history; coordinates kept (study data) |
| S3 | – | No credentials, tokens or keys found in the tree | Verified by inspection of all text files |
| S4 | – | New CI uses a read-only token, `persist-credentials: false`, SHA-pinned actions | Implemented |

## 5. Changes implemented

Commits on `develop`, in Conventional Commits style. The hashes are those after
the history rewrite of 2026-11-30 (see below).

1. `480d060` `fix:` idempotent, atomic decontamination output (F1, F6, F7)
2. `641843b` `fix:` fail-fast, quoted, path-configurable SLURM scripts (F2, F3)
3. `55b1842` `docs:` S3/S7 text aligned with the code (F4, F5)
4. `8a84972` `test:` testthat suite
   - **Ground-truth tests:** a synthetic table checked by hand.
   - **Golden-file regression:** regenerates the decontaminated table from the study data and compares it exactly.
   - **Helper unit tests:** run against chunks evaluated straight from the notebook.
   - **Drift guards:** for the duplicated code.
5. `c486a60` `build:` `DESCRIPTION`, `environment.yml`, `Makefile`, `.lintr`, `scripts/coverage.R`
6. `e99eadd` `ci:` `ci.yml` (tests, coverage, lint, ShellCheck), `render.yml` (full render plus a check that inputs are unchanged, with figures as an artifact), Dependabot
7. `a9a6b0c` `docs:` README, logo, `docs/` (architecture, methods, reproducibility, developer guide, troubleshooting, releasing, 2 ADRs, known issues)
8. `5dfe941` `docs:` `AGENTS.md`, `CITATION.cff`, `CHANGELOG.md`, `CONTRIBUTING.md`, `SECURITY.md`, issue and PR templates
9. `d40d36a` `docs:` this audit report

Follow-up commits after the audit, at the maintainer's request:

10. `6152e6c` `fix:` Figure 1B excludes the sequencing controls (K1)
11. `7bc522a` `chore:` remove a personal e-mail address from `trim_gallore.sh`; Bowtie2 array range 0-231. (This commit originally also dropped the `who_swabbed` column; after the history rewrite the column is absent from every commit, so the commit no longer touches the metadata.)
12. `e1a6b58` `fix:` statistical revisions and disclosures (K2–K4, Q1–Q8); regenerated Figures 2, 4, 5, S2, S4, S7 and both HTML notebooks
13. `997b685` `docs:` this report updated with the post-rewrite commit hashes
14. `8035ecf` `ci:` keep the magrittr pipe under newer `lintr` defaults (fixed the first CI lint failure)
15. `fae6294` `chore:` commit the figures rendered by the `Render figures` workflow (Linux, R 4.6.2)
16. `1d53111` `ci:` record real package versions in the render workflow's `sessionInfo.txt`; document the CI figures
17. `8b37f07` `fix:` restore the original UMAP layout in Figure 2A, Supplementary Figure 3, the Figure 2 page and both HTML notebooks
18. `488ab10` `build:` pin `uwot` to 0.1.16
19. `9cba610` `build:` install the pinned `uwot` from the CRAN archive (`Remotes:`)
20. `e8599e0` `docs:` record that the pin does not reproduce the UMAP layout on Linux
21. `7809de1` `build:` remove the `uwot` pin, since it did not make the layout reproducible
22. `0ac8cde` `docs:` this report updated with commits 13–21 and the current status
23. `0414d12`, `a0de183`, `9295ef4` and later `docs:` commits that only update this
    report (a commit cannot list its own hash, so these are not enumerated one by one)
24. `b45464b` `docs:` fix the R version badge in the README header (a `>` in its alt
    text ended the tag on GitHub)

Renders on `7809de1` (run 46519516630), `0ac8cde` (run 46531714487), `0414d12`
(run 46535376639), `a0de183` (run 46536891651) and `b45464b` (run 46539802744), all
with `uwot` 0.2.5, matched the committed figures except for PDF timestamps and the UMAP
layouts, so they were not committed; the original UMAP figures remain the reference.

**History rewrite (2026-11-30).** The names of the people who swabbed each sample
were removed from every commit of `main` and `develop`: the original metadata CSV was
replaced by the version without the `who_swabbed` column, and the early
`input/Monumentome_metadata.xls` (deleted in the original history) was removed. Every
commit hash changed. The original `main` head `fb672b3` is now `ca4c4d1`. Commit
messages and content are otherwise unchanged. Copies of the old history may persist in
other clones and in GitHub's cache for the closed PR #1 until GitHub Support purges it.

**Deliberately not done:**

- **No move to `src/`, and no extraction of helpers into a package.** Both notebooks are self-contained by design; see ADR 0001. Drift tests replace the safety a single copy would give.
- **No re-rendered figures committed during the audit itself.** The figures changed by the later revisions (commits 10 and 12) were regenerated, and commit 15 replaced `paper_output/` with the CI render. The UMAP figures keep the original layout (commit 17).
- **No `uwot` pin.** Pinning 0.1.16 reproduced the original UMAP layout on macOS arm64 but not on Linux CI (commits 18–21); the committed UMAP files are the reference instead.
- **No `renv.lock`.** A lockfile made on this machine would record my versions, not the authors'. `environment.yml` and `DESCRIPTION` declare what is needed instead.
- **No performance work.** Renders take about 1 minute each and decontamination about 3 s, so there is no bottleneck worth the risk.
- **No code of conduct.** A single-author analysis repository; add one if outside contributions grow.

## 6. Validation evidence

| Check | Command | Result | Status |
| --- | --- | --- | --- |
| Tests | `make test` | `[ FAIL 0 \| WARN 9 \| SKIP 0 \| PASS 139 ]` (the warnings say packages were built under R 4.3.3) | Verified |
| Coverage | `make coverage` | `decontaminate_metaphlan.R`: 90.6% of lines | Verified |
| Lint | `make lint` | 0 lints | Verified |
| ShellCheck | `make shellcheck` | 0 findings | Verified |
| Clean checkout | `git archive HEAD` → `make check` | all pass | Verified |
| Golden regression | in the test suite | decontaminated table and noise list identical | Verified |
| Full render | `Render figures` workflow on GitHub | pass on `b45464b` (run 46539802744); inputs unchanged; outputs match except UMAP layout and PDF dates | Verified |
| Conda environment | `mamba env create` | solve OK; install blocked by the sandbox | Partially verified |
| CI workflows | `CI` on GitHub | pass on `b45464b` (run 46539016880): tests, lint, ShellCheck | Verified |
| Markdown links | script over README and docs | all relative links resolve | Verified |
| SLURM scripts on the cluster | – | – | Not verified (no cluster access) |
| CITATION.cff schema | YAML parses | `cffconvert --validate` not run | Partially verified |

## 7. Quality scorecard

Scores are 0–10; the weighted total is out of 100.

| Category (weight) | Before | After | Evidence |
| --- | --- | --- | --- |
| Functional correctness (15) | 7 | 8 | Results reproduce. F1–F5 and K1–K4 resolved (K4 fact and Q2 still open in `docs/known-issues.md`). |
| Code quality (10) | 6 | 6.5 | Clear, commented code with invariant checks. Large chunks and duplication remain. |
| Architecture (10) | 6 | 6.5 | Sensible 3-layer flow, now documented (ADRs). Monolithic figure chunks. |
| Automated testing (15) | 0 | 7 | 139 expectations, a golden regression and drift guards. The notebooks are covered only by the render workflow. |
| Documentation (10) | 3 | 8 | README, 8 docs, ADRs, known issues. Upstream tool versions are still unrecorded. |
| Security (10) | 6 | 8 | No secrets. Hardened scripts and CI. PII flagged. |
| Dependency management (5) | 1 | 7 | `DESCRIPTION` and `environment.yml`. No lockfile. |
| CI/CD (10) | 0 | 8 | Both workflows pass on GitHub. No release automation. |
| Reproducibility (5) | 4 | 8 | Committed inputs and outputs, a validation record, seeds. Raw-read steps can't be checked here. |
| Performance and reliability (5) | 6 | 7 | Atomic writes and fail-fast scripts. |
| Developer and AI-agent experience (5) | 2 | 8 | Makefile, AGENTS.md, developer guide, templates. |
| **Weighted total** | **38.0** | **74.5** | "Functional but requires improvement" → "Professional" is reachable (§9) |

## 8. Risk assessment

- **Compatibility.** No public interface changed. `decontaminate_metaphlan()` gained an optional argument. SLURM defaults are unchanged. One behaviour change: the sample list is now read one entry per line (`mapfile`), where the old code split on any whitespace. That is the same for a one-name-per-line file.
- **Scientific validity.** Unchanged by this work; open questions are listed in §4.
- **Breaking changes or migration.** None.
- **Unverified.** A conda install on a normal machine, and the SLURM scripts on the cluster. UMAP layouts differ between platforms and `uwot` versions, so a re-render cannot reproduce Figure 2A and Supplementary Figure 3 exactly.

## 9. Roadmap

**Now (before submission or archiving)**

1. ~~Decide K1–K4.~~ Done (commits 10 and 12; before/after values in `CHANGELOG.md`). Still open: the K4 fact check and Q2 in `docs/known-issues.md`.
2. Record the upstream tool versions and the merge command in `docs/reproducibility.md`.
3. Both workflows now pass on `develop`. Merge `develop` into `main` when the authors are ready, then tag `v1.0.0` and archive it on Zenodo for a DOI.
4. Add ORCID, affiliations and co-authors to `CITATION.cff`.
5. ~~Decide on the personal e-mail address and the `who_swabbed` column (S1, S2).~~ Done; ask GitHub Support to purge the cached blob behind the closed PR #1.

**Next minor release**

- ~~List samples that have no profile (K3).~~ Done (commit 12).
- ~~Give dispersion (`betadisper`) alongside PERMANOVA (Q1).~~ Done (commit 12). Monument-level (non-pseudo-replicated) tests (Q2) remain open.
- ~~Rename `bray_*` variables in Figure 2F.~~ Done (commit 12).

**Longer term**

- If the notebooks grow, move shared helpers into `R/` and `source()` them (ADR 0001).
- Turn the upstream processing into a small Snakemake or Nextflow workflow with recorded environments.
- Use Git LFS, or keep generated binaries out of history, to slow repository growth.

**Branch protection** (repository settings, admin only)

- Protect `main` and require the CI checks to pass.
- Enable Dependabot alerts and private vulnerability reporting.

## 10. Pull request

Drafted at the time of the audit (PR #1, closed unmerged; development stays on `develop`). Counts and status below are as of then: the suite now has 139 expectations, both workflows pass on GitHub, and K1–K4 and Q1, Q3–Q8 have been applied.

**Title:** Add tests, CI, docs and reproducibility tooling; fix knit-time input churn and fragile SLURM scripts

**Body:**

> **What and why.** This brings the analysis repository up to a reproducible,
> testable, documented state without changing any published result.
>
> - **Fixes:** decontamination no longer rewrites a tracked input on every knit (atomic, write-only-on-change); SLURM scripts fail fast, quote paths and refuse an empty sample name; the S3 ellipse rule in the text now matches what is drawn.
> - **Tests (123 expectations):** ground truth for the noise subtraction, exact golden regression on the study data, helper unit tests, drift guards for the duplicated code.
> - **CI:** tests, coverage, lint and ShellCheck on each push; a full render on relevant PRs and monthly; SHA-pinned actions with Dependabot.
> - **Docs:** new README with logo and workflow diagram, architecture, methods, reproducibility record, developer guide, troubleshooting, ADRs, AGENTS.md, CITATION.cff, CHANGELOG.
>
> **Effect on results:** none. A clean render reproduces the committed tables byte for byte and the figures up to font and anti-aliasing.
>
> **Needs the author's decision:** K1–K4 and Q1–Q8 in `docs/known-issues.md`. These are possible changes to Figures 1B, S2A and S7 and to how some tests are framed. They were deliberately not applied.
>
> **Not verified:** the GitHub Actions runs (first run on this PR), and the SLURM scripts on the cluster (ShellCheck only).
