2026-11-24 — **New doc `07a_extraction_guide.md`: the extraction rules, the team's rulings, common mistakes,
the drop-down vocabulary and a checker's checklist, gathered in one place** — `07a_extraction_guide.md` (new),
`07_extraction.md` (pointer; exact multi-year rule; new-term file note; training material is partly out of
date), `05_data_schemas.md` (two undocumented columns of `04_FOMD_screening`; pointer to readme/sheet
mismatches), `CLAUDE.md` (doc map row). By Lolita, with Claude.

**Why.** The rules an extractor needs were spread over four places: the readme sheets,
`05_FOMD_extraction_criteria.xlsx`, `02.FOMD/Training Sessions Summary.docx` (last saved 2 Sep 2026) and the
private Teams channel "Data extraction group". Most rulings made in Teams were written nowhere else. The goal
is an AI-assisted extraction that uses what the extractors already learned.

**What was read.** The whole Teams channel, 21 May to 21 Nov 2026, with the replies of every question thread;
the Training Sessions Summary; `how_to_use_extration_file.pptx`; `05_` and `03_` criteria files; the
`09_FOMD_readme` sheets (master and V3); the V3 blank template (header, cell validation, `09_look_up_levels`,
named lists); `01_FOMD_ontologies.xlsx`. All read-only. No workbook was changed.

**Things found and not fixed** (all recorded in the guide, §4.9, §9, §10, §11):

- Three rulings disagree with each other or with the written guidance: the code for missing values
  (`Unspecified` / `NA` / empty against "remove the NAs", 17 Nov); tree variety ("Unspecified" 19 Jun, "NA"
  24 Jun); sample size (Training Summary against readme). `time_year_start` was ruled "per paper" on 17 Nov,
  after two extractors had filled it per experiment.
- No written rule for the control in a study with three or more arms, nor for `out_comparison_treatment`.
- V3 blank template: `exp_duration` accepts whole numbers only although the readme allows 0.5; the named list
  behind `residues_tree` points to `#REF!`; several drop-downs start at row 39, not row 3; from row 1257 the
  `crop_tree04:15` cells carry the arrangement list; both fertiliser category columns share one list.
- `01_lookuplevels` files its lists under ERA-style names (`Site.Type`, `Crop.Trait`, `F.Unit`), not under the
  template field names. The guide §4.2 gives the translation.
- The blank template's embedded lists are behind the live ontology for outcomes, products and crop traits.
- `MA_Gelag_26_Globa_Un` and `MA_Corbe_20_Limit_Na` are in `00_FOMD_ROSES.xlsx` but not in `_status/sources.md`.
  Not added: that file belongs to whoever ingested them.
- `06_ontologies.md` still lists the new-term file's sheets without `Land structures`; `00_START_HERE.md` says
  `analysis.md` no longer exists although a file of that name is in the folder. Not edited.

**Outside `knowledge/`** (in Lolita's Downloads, not shared): the register of the Teams problems
(`Teams_extraction_problems_vs_template_2026-11-24.csv` and `.md`) and a table of every V3 field with its
current options (`extraction_field_options_2026-11-24.csv`). Term lists are deliberately not copied into
`knowledge/` (`06_ontologies.md`).

**Keeping it alive.** When a rule is agreed in Teams, add one line to the guide with its date. Teams was read
up to 21 Nov 2026.
