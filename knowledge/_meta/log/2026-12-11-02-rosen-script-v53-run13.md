# 2026-12-11 — Rosen ERA script, rerun after varietal, breed and tillage fixes (v53)

Who: Andrea (with Claude). Follows `2026-12-10-06-rosen-script-v53-run12.md`.

Script saved 2026-12-11 11:34. Final output 165,073 rows, 1,803 studies (no row change).

Working: CJ0095 and JO0178 varieties; LM0128, LM0129 and DK0047 breeds; `Disc Plough..Harrow` set to Conventional
Tillage (315 cells, 7 studies); NN0543 control planting; the earlier test-line errors at L3352 and L3407–3414 are gone.

New problems: L981 and L987 use another column as the `if_else` default, which overwrites `C_varietal_crop_trait`
(98,529 cells) and `C_varietal_crop_type` (98,556 cells) in 972 studies. The AN0105 breed block (L1316) repeats the
LM0129 code and changes nothing. The AN0105 block at the end (L3657–3662) fails (`.csv` read as Excel, missing
`Sheet1`), and its trailing `%>%` makes the first final write (added_to_10) part of the failing statement.

Still open: 2 test-line errors (L3416–3436, L3450–3486); the final writes go to shared folders; 9,263 exact
duplicates from raw ERA.

Docs updated: none (audit only).
