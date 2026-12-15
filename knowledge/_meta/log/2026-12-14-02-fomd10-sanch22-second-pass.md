2026-12-14 — **Second pass on MA_Sanch_22_Finan_Ec; Swink_97 fixes verified; no new issue; nothing changed by Claude** — no knowledge doc changed.
By Andrea, with Claude. Full report in Andrea's Downloads (`fomd09_cleaning_review_MA_Sanch_22_second_pass_2026-12-14.md`).

- Andrea removed Swink_97 projected years 3–5 (Net Return and NPV, 12 rows), set out_npv_discount_rate to 20 and out_year_start to 1992/1993.
- 123 rows after step 01; 99 effects; no repeated ids; other three studies' yi and vi unchanged.
- Data quirk: effect_size_id is a row number, so ids shift between runs when rows are removed; join on study and comparison when comparing runs.
