2026-12-17 — Exploratory check of synthetic-N rate coverage in the six `03.fomd10_clean/` files, to scope an "N replacement by agroecological practices" analysis. Read-only; no data or shared docs changed.

Method notes for the next person:
- Synthetic N per arm was taken from `*_fert_inorganicN_amount_unit` (multi-value entries summed when every part had a convertible unit). An arm with `*_fert_subpractice` = "No Fertilizers Applied" and no N entry was counted as 0 kg N/ha. This is an analyst assumption, not ratified.
- Most comparisons where T has more synthetic N than C have a zero-N control. That is the ERA orientation issue in `control_treatment_scoring.md`; re-orientation would turn them into N-reduction contrasts.
- About half of all rows have no fertiliser information on either arm ("fertiliser not recorded"), so they can't enter an N analysis.
- Organic N rates are rarely given, so a total-N framing is weak; synthetic N only is feasible.

Values to check (possible data issues, not verified against the papers):
- Rosen, study AG0120: T inorganic N = 99999 (g/m2), which looks like a placeholder.
- Paut, JA_Jinge_24_Enhan_Jo: inorganic N of 1812.5 to 6444.4 kg/ha, implausible as N; may be product amount.

Docs updated: none.
