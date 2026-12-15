2026-12-15 — Rosen ERA v53 script run38 (Andrea's 15 Dec 10:37 version: no-mulch block, DK0120 cleanup) — no docs updated

- No R errors. Final file 164,089 rows x 300; effect_size_id unique and clean.
- DK0120: 12 rows with empty fertilizer on both arms removed, T harvest blanked; now 18 rows, No Fertilizers Applied vs Inorganic Fertilizer, no one-sided harvest left.
- The new no-mulch block is keyed on study_id "NN0540", but the descriptions it names ("NCS 008 GS 0", "Bida RH 0", "NCS RH 0", T raw "GS0") are in AN0019. It changed nothing; AN0019 residues stay one-sided (24 rows). Fix: use "AN0019" in the four study_id tests. "No mulch Applied" is an ontology term.
- Still open: 8,981 exact duplicate rows (5,362 groups, 109 studies; 18 of them in AN0121, accepted as not duplicates), fertilizer one-sided 10,742 rows in 121 studies.
