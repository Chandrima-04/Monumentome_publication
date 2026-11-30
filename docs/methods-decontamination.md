# Positive-control noise subtraction

Implemented in `decontaminate_metaphlan()` (`decontaminate_metaphlan.R`, embedded
verbatim in both notebooks).

## Inputs

* `input/metaphlan_merged_all_taxa.tsv` – merged MetaPhlAn 4 table (relative
  abundance in %, one column per sample, cumulative clade rows `k__ … t__`).
* `input/Monumentome_metadata.csv` – used to identify paper samples and to check
  the type of each positive control.

## Controls

| Sample | Role |
| --- | --- |
| `BC-0247288828` (Soldier's National Monument) | positive control, matched D6300 – **defines noise** |
| `BC-0302366907` (Orpheus) | positive control, matched D6300 – **defines noise** |
| `BC-0247292781` (Soldier's National Monument) | typed positive, profile did not match D6300 – **removed** |
| `BC-0302370816` (Seoul Tower) | typed positive, profile did not match D6300 – **removed** |

The ten D6300 organisms, in MetaPhlAn 4 names, are listed in `ZYMO_D6300_SPECIES`.
Zymo's *Lactobacillus fermentum* is *Limosilactobacillus fermentum* and its
*Bacillus subtilis* is *Bacillus spizizenii*.

## Algorithm

For a sample column *j* and a noise species *s* with ceiling *c<sub>s</sub>*:

1. **Noise list.** *s* is noise if its abundance is above 0 in either matched
   control and it is not a D6300 organism. *c<sub>s</sub>* = max over the two controls.
2. **Subtract.** *r<sub>sj</sub>* = min(*a<sub>sj</sub>*, *c<sub>s</sub>*). The species
   row becomes *a<sub>sj</sub>* − *r<sub>sj</sub>* (never negative).
3. **Propagate up.** *r<sub>sj</sub>* is subtracted from every ancestor row of *s*
   (genus, family, …, kingdom), because MetaPhlAn rows are cumulative.
4. **Propagate down.** Strain/SGB rows (`t__`) under *s* are scaled by
   (*a<sub>sj</sub>* − *r<sub>sj</sub>*) / *a<sub>sj</sub>*.
5. **Clean up.** Values below 1e-9 (floating-point residue) are set to 0.
6. **Renormalise.** Each column is multiplied by 100 / Σ(top-level rows), where the
   top-level rows are the kingdoms plus `UNCLASSIFIED`. Values are rounded to 6
   decimal places.

Sample columns that are not in the metadata are dropped. The two mislabeled
controls must be present in the raw table and are dropped (the function stops if
they are missing, so a changed input cannot slip through silently).

## Outputs

* `input/metaphlan_merged_all_taxa_decontaminated.tsv` – the original header line,
  a dated `#decontaminated` provenance line, then the transformed table.
* `input/positive_control_noise_species.tsv` – one row per noise species:
  `ceiling_abundance`, `n_positive_controls`, `positive_controls`,
  `n_samples_affected`.

The table is written atomically and replaced only when its content (ignoring the
dated line) changes.

## Current effect (committed data)

12 noise species; largest ceiling *Bacillus vallismortis* at 0.0182%. 85 of 224
samples have something subtracted; the largest total removed from one sample is
0.0398% before renormalisation.

## Tests

`tests/testthat/test-decontaminate.R` checks every step against a hand-computed
synthetic table. `tests/testthat/test-golden-data.R` checks that the committed
outputs are reproduced exactly from the committed raw table.

## Assumptions for the domain expert

* A species present in a well-characterised mock community but absent from its
  design is treated as contamination/index-hopping noise at the same absolute
  ceiling in every sample. This assumes the noise level is the same across
  sequencing runs and sample biomass.
* Only species rows define noise; genus-only or unclassified clades seen in the
  controls are not subtracted.
