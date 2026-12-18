2026-12-17 — **Zero / near-zero means under lnRR: options discussed; Andrea ruled out SMD and mean difference** — no knowledge doc changed, no script changed.

- Decision (Andrea): switching to SMD (Hedges' g) or mean difference is **not an option**. lnRR stays the effect size; zeros must be handled within lnRR.
- Options still open (decision is Andrea's): drop pairs with both arms 0 (no information); drop or treat pairs with one arm 0; outcome-scaled constant (not the fixed 0.0001 now in the script) with sensitivity over 2–3 sizes; aggregate zero-containing rows within a study before taking the ratio; Geary flag (mean/SD·√n ≥ 3 per arm) with bias-corrected lnRR (Lajeunesse 2015) and a with/without sensitivity run.
- A Geary flag does not by itself mean exclusion; it tests the mean relative to its SE, not absolute size. Rows with an imputed SD cannot be tested meaningfully.
- Still open from the 17 Dec reruns: 0.0001 placeholders feed the CV imputation averages.
- Key references: Hedges et al. 1999 Ecology 80:1150; Lajeunesse 2015 Ecology 96:2056; Nakagawa et al. 2023 Ecol Lett 26:232; Bakbergenuly et al. 2020 BMC Med Res Methodol 20:263; Pustejovsky 2018 J Sch Psychol 68:99.
