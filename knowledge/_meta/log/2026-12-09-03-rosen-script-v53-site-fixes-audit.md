# 2026-12-09 — Rosen ERA script, audit of new site fixes (v53)

Who: Andrea (with Claude). Follows `2026-12-09-02-rosen-script-v53-cleanup-run.md`.

Script saved 2026-12-09 21:27. It did not parse (3 syntax errors in the new site block: missing `&` at L581–582,
missing commas at L632 and L646). Audited a scratch copy with only those 3 fixed.

- Working: new site_type/admin/latlong_type/buffer/coordinate/site_key fixes (12–15 studies each); site_buffer
  "Unspecified" now 0; NN0247 T_intercrop cleared (207 cells); NM0081 residues P now `0.2(%)..0.1(%)..0.1(%)`.
- Not working: AC0172/AC0065 block (L3141) and LER `C_out_value = "1"` (L3186) fail because C_out_value is
  numeric and the code assigns text; L3142 also ends in a stray `%>%`. AN0067 site_admin and the AG0034 4-site
  admin rule do not match (they test `site_admin`, not the C_/T_ column inside `across()`); AG0005 combined row
  gets "Field" not "Field..Field..Field".
- Regression: deleting the residues zero-blanking lines (old L1925–1928) brought back "0.000()" in 75 C_residues_N
  and 909 C/T_residues_P rows. Only the T_residues_N line was obsolete.
- Lesson: audit lists of "zero-change" lines must name the exact line, not the block, or a whole block gets deleted.
