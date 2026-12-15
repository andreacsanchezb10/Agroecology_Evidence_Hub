2026-12-11 — Rosen ERA v53 script, audit run19 (script saved 18:33) — no docs updated

- New NJ0058 filter keeps the 5 relevant comparisons (24 rows), removes 48; final file 164,997 rows, no duplicate IDs.
- New NJ0072 block sets control tillage to No or Zero Tillage in the 18 subsoiling rows (treatment Conventional Tillage).
- Not yet fixed: NJ0057 control water harvesting is "No Water Harvesting Structure Structure" (44 rows).
- Only remaining R error is the accepted select(study_id, ...) quick check (now L3729).
- Still open: final writes go to shared folders; exact duplicate rows.
