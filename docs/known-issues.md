# Known issues and questions for the authors

Found in the 2026-11-30 audit (see `REPOSITORY_AUDIT.md`). None of these was
changed, because each one would alter a published figure or statistic. Each needs
a decision from the corresponding author.

## Would change a figure or number

| ID | Where | Issue | Effect if changed |
| --- | --- | --- | --- |
| K1 | `paper_figures.Rmd`, Figure 1B (`original_counts`) | Counts the 13 sequencing controls as monument samples (the panel text says "every sample in the metadata", while the notebook's own rule says controls are never analysed as monument samples). The 7 air controls appear as material "others". | Bars total 216 instead of 229; Thessaloniki 14 → 8 and moves from 6th to 8th; Seoul Tower moves from 8th to 7th |
| K2 | `supplementary_figures.Rmd`, `size_samples` (Figure S2A) | 4 metadata samples have no MetaPhlAn profile (BC-0302366878, BC-0302382633, BC-0302381989, BC-0302378790). `replace_na(n_species, 0)` plots them as "0 species, Dropped" and includes them in the Spearman test. | n 215 → 211; rho 0.812 → 0.833; Dropped 76 → 72 |
| K3 | Both notebooks, sample filter | Five samples marked "Sequenced" in the metadata have no MetaPhlAn profile: the four above plus BC-0302366932 (Fort McHenry, no base count recorded). They are dropped silently, as if they had fewer than 2 species. Four of them (Orpheus marble, 3× Charging Bull metal) would otherwise be focal samples. | No change to figures; Methods should say why they have no profile |
| K4 | `supplementary_figures.Rmd`, Figure S7 | 8 focal samples have no rows in the IS table and are dropped. If no rows means zero IS elements (rather than "not assembled"), panels A and C should show them as 0. | KW p-values (currently 0.28) would change |

## Statistical framing (no code defect)

| ID | Where | Note |
| --- | --- | --- |
| Q1 | Figure 2E / S4 PERMANOVA | Group dispersions differ (`betadisper` F = 6.27, p = 1.4e-4) and n ranges from 14 to 39, so PERMANOVA R² mixes location and spread |
| Q2 | All group tests | Swabs are treated as independent; four of five focal groups are a single monument, so tests compare monuments with pseudo-replicated swabs |
| Q3 | Figure 5B | The OLS fit across groups is driven by the US-metal contrast; a within-group or rank-based analysis (Spearman rho = 0.10, p = 0.28) gives the same conclusion more defensibly |
| Q4 | Figure 4 | BH correction is applied within each ecosystem (10 tests), not across the 60 tests; brackets are drawn without requiring a significant omnibus test |
| Q5 | Figure S2B | The paired Wilcoxon of clean vs original bases is true by construction (clean ⊂ original) |
| Q6 | Figure S4 | `GGB*`/`*_unclassified` bins are counted as genera and phyla (233 of 697 genera); state this in the legend |
| Q7 | Figure S6 | Microbe Directory join is by exact species name: renamed taxa are missed (e.g. *Rhodococcoides* vs *Rhodococcus fascians*), and conflicting duplicate TMD rows are combined, so a trait reported in any row counts |
| Q8 | Figure 2F | Uses 111 samples (one sample has no shared species after the singleton filter); the Panel E text says so, the Panel F text does not |

## Housekeeping

* `bash_script/bowtie_humanremoval.sh` declares `--array=0` (first sample only),
  while the other two scripts declare `--array=0-231`. Pass `--array` on the
  `sbatch` command line, or confirm which range was used.
* `bash_script/trim_gallore.sh` contains a personal e-mail address for SLURM
  notifications; consider replacing it with a placeholder.
* `input/Monumentome_metadata.csv` has a `who_swabbed` column with people's names
  and exact coordinates of each swab. Confirm that publishing these is intended.
* In Figure 2F the Jaccard distance matrix is stored in variables named
  `bray_matrix` / `bray_curtis`, which is easy to misread as Bray–Curtis.
