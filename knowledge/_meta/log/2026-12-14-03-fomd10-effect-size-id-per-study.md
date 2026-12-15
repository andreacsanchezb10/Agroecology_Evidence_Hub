2026-12-14 — **effect_size_id now numbered within each study (02.fomd10_formating.R, by Andrea); verified on MA_Sanch_22; nothing changed by Claude** — no knowledge doc changed.
By Andrea, with Claude. Full report in Andrea's Downloads (`fomd09_cleaning_review_MA_Sanch_22_third_pass_2026-12-14.md`).

- New format: `<metadata>_<study_id>_<n>`, n restarting at 1 per study, so removing rows in one study no longer shifts other studies' ids (supersedes the quirk noted in 2026-12-14-02).
- Sanch_22: 99 effects, ids unique and identical across steps 02–04; all other output columns unchanged.
