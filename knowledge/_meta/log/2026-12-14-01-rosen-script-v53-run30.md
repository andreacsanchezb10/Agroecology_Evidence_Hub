2026-12-14 — Rosen ERA v53 script run30 (Andrea's 09:25 version, AN0105 and JO0114 replacement block moved to L4193) — no docs updated

- 4 errors "object 'md.era.clean' not found" at L4203, 4208, 4214, 4219: the block now runs before md.era.clean is created (L4322).
- Result: AN0105 and JO0114 not replaced (22 and 358 original rows kept); final file 164,939 rows with no effect_size_id prefix (prefix lines were inside the moved block).
- Andrea wants the fixed rows to go through the ontology matching, so the block must stay early but act on md.era.short.clean; prefix added once after select(any_of(fomd10.cols)). Code given (with type matching and stripping the prefix JO0114.xlsx already carries).
- Open: ERA/data/JO0114.xlsx has 92 rows but only 3 effect_size_ids (68798 x20, 68799 x48, 68858 x24); run29 had 358 JO0114 rows with unique ids.
