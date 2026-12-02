# Known issues and questions for the authors

Found in the 2026-11-30 audit (see `REPOSITORY_AUDIT.md`). **All items below were
implemented on 2026-11-30 at the maintainer's request**; before/after values are in
`CHANGELOG.md`. The table is kept as the record of what changed and why.

## Would change a figure or number

| ID | Where | Issue | Effect if changed |
| --- | --- | --- | --- |
| ~~K1~~ | `paper_figures.Rmd`, Figure 1B (`original_counts`) | **Fixed 2026-11-30; sample count clarified 2026-12-02.** Counted the 13 sequencing controls as monument samples, against the notebook's own rule. The no-data record `BC-0302366932` was subsequently removed. | Bars now total 215 instead of 228; Thessaloniki 14 → 8 (6th → 8th); Ulaanbaatar 7th → 6th; Seoul Tower 10 → 9 (8th → 7th); Soldiers Nat Monument 30 → 28; Fort McHenry 23 → 21; Minas Gerais 8 → 7; Horse Rider 4 → 3 |
| ~~K2~~ (fixed: S2A uses profiled samples only) | `supplementary_figures.Rmd`, `size_samples` (Figure S2A) | 4 metadata samples have no MetaPhlAn profile (BC-0302366878, BC-0302382633, BC-0302381989, BC-0302378790). `replace_na(n_species, 0)` plots them as "0 species, Dropped" and includes them in the Spearman test. | n 215 → 211; rho 0.812 → 0.833; Dropped 76 → 72 |
| ~~K3~~ (fixed: samples listed in `paper_figures.Rmd`) | Both notebooks, sample filter | Four samples marked "Sequenced" in the metadata have no MetaPhlAn profile: BC-0302366878, BC-0302382633, BC-0302381989 and BC-0302378790. They are listed rather than treated as samples with fewer than 2 species. All four (Orpheus marble, 3× Charging Bull metal) would otherwise be focal samples. | No change to figures; Methods should say why they have no profile |
| ~~K4~~ (fixed: disclosed in the S7 text; not drawn as zero, because the table cannot tell zero from not assembled) | `supplementary_figures.Rmd`, Figure S7 | 8 focal samples have no rows in the IS table and are dropped. If no rows means zero IS elements (rather than "not assembled"), panels A and C should show them as 0. | KW p-values (currently 0.28) would change |

## Statistical framing (no code defect)

| ID | Where | Note |
| --- | --- | --- |
| ~~Q1~~ (PERMDISP added to every NMDS subtitle) | Figure 2E / S4 PERMANOVA | Group dispersions differ (`betadisper` F = 6.27, p = 1.4e-4) and n ranges from 14 to 39, so PERMANOVA R² mixes location and spread |
| ~~Q2~~ (caveat added to the Figure 2 text) | All group tests | Swabs are treated as independent; four of five focal groups are a single monument, so tests compare monuments with pseudo-replicated swabs |
| ~~Q3~~ (Spearman added to the Figure 5B label) | Figure 5B | The OLS fit across groups is driven by the US-metal contrast; a within-group or rank-based analysis (Spearman rho = 0.10, p = 0.28) gives the same conclusion more defensibly |
| ~~Q4~~ (one BH family across 60 tests, gated on Kruskal-Wallis) | Figure 4 | BH correction is applied within each ecosystem (10 tests), not across the 60 tests; brackets are drawn without requiring a significant omnibus test |
| ~~Q5~~ (test removed; median % of bases kept shown instead) | Figure S2B | The paired Wilcoxon of clean vs original bases is true by construction (clean ⊂ original) |
| ~~Q6~~ (stated in the S4 text) | Figure S4 | `GGB*`/`*_unclassified` bins are counted as genera and phyla (233 of 697 genera); state this in the legend |
| ~~Q7~~ (stated in the S6 text) | Figure S6 | Microbe Directory join is by exact species name: renamed taxa are missed (e.g. *Rhodococcoides* vs *Rhodococcus fascians*), and conflicting duplicate TMD rows are combined, so a trait reported in any row counts |
| ~~Q8~~ (stated in the Figure 2F text) | Figure 2F | Uses 111 samples (one sample has no shared species after the singleton filter); the Panel E text says so, the Panel F text does not |

## Housekeeping (all done)

* `bowtie_humanremoval.sh` now declares `--array=0-231` like the other steps.
* The personal e-mail address was removed from `trim_gallore.sh`.
* The `who_swabbed` column (people's names) was removed from the metadata. Swab
  coordinates are of public monuments and were kept. The names remain in Git
  history; rewriting history would be needed to purge them.
* Figure 2F variables renamed from `bray_*` to `jaccard_*`.

## Still open

* Whether "no rows in the IS table" (K4) means zero IS elements or not assembled is
  a fact only the authors can confirm. If it means zero, those 8 samples should be
  drawn as 0 in Figure S7 A and C.
* Swabs remain the unit of every test (Q2). A monument-level analysis is not possible
  with one monument in four of the five groups; this is now stated, not changed.
