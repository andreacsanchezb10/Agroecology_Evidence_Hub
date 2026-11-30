# 07a — Extraction guide: how to fill a workbook, and how to check one

This guide is for anyone who extracts a paper or checks an extraction. It also serves an AI extractor.
It gathers the rules the team agreed on, the mistakes found during checking, and how the drop-down lists work.
`07_extraction.md` describes the stage and the folders. This file tells you what to type.

**Who wins when two sources disagree.** Andrea decides the rules. The readme sheet (`09_FOMD_readme`) decides
what a column means. This guide only gathers what they said. If you find a difference, believe them and fix
this file.

**Where each rule comes from.** Every rule ends with a tag. All dates are in 2026.

| Tag | Source |
|---|---|
| **T** + date | A ruling in the Teams channel "Data extraction group". Andrea's unless another name is given. |
| **TS** + number | A section of `02.FOMD/Training Sessions Summary.docx` (last saved 2 Sep). |
| **C** | `05_FOMD_extraction_criteria.xlsx`. |
| **R** | The readme sheet `09_FOMD_readme`. |
| **S** | The slides `how_to_use_extration_file.pptx`. |
| **V3** | Seen in the V3 template on 24 Nov. |

Teams was read up to 21 Nov 2026. Anything decided later is not here yet.

---

## 1. Five words to know

- **Row.** One row holds one value, for one outcome, for one arm. A paper with many outcomes, sites or years
  gives many rows. (TS 3)
- **Arm.** One system the paper tested. For example, the maize monoculture is one arm. The maize-bean
  intercrop is another arm.
- **Control and treatment.** The control is the less agroecological arm. The treatment is the more
  agroecological arm.
- **`_raw` column.** A column whose name ends in `_raw` takes the paper's own words. The column next to it
  takes our standard term.
- **Drop-down.** A cell that only accepts a value from a list. The lists come from the ontology.

## 2. Before you type anything

Do these steps in order.

1. **Take the newest template.** It is `02.FOMD/09_FOMD_metadata_extraction_long_stats4sd_V3.xlsm`. The
   template changes. Take a fresh copy for every paper. (TS 1; T 3 Jun to 2 Sep)
2. **Save it on your own computer.** Then connect it to the ontology file. Do this again for every new paper.
   A file saved from another person's computer keeps that person's paths and may not refresh. (S; T 2 and 9 Sep)
3. **Find your papers.** Open `04_FOMD_screening.xlsx`. The column `RESPONSIBLE` says who extracts each paper. (S; T 17 Nov)
4. **Find the PDF.** PDFs are in the Zotero group library. Update the library first. (S) Many papers there
   carry a tag that starts with `study_id:`. Search for your `study_id`. Then check that the PDF matches the
   rows already in `06_` for that study. (T 14 Sep)
   - If the PDF is missing, try to find the paper and add it. If you cannot, post the `study_id` in the
     Teams channel. (T 17 Jun)
   - Some PDFs hold several papers, for example a proceedings volume. Check the title and find the right
     pages before you read. (T 14 Sep)
5. **Check that the paper is eligible.** See section 3.
6. **Name your file** `09_FOMD_<study_id>.xlsm` and keep it in your own extractor folder. (TS 1; `07_extraction.md`)
7. **Copy what we already have.** Open `06_FOMD_metadata_original_long`. Copy the rows of your study into
   your file. **Paste values only.** Pasting with formats breaks the drop-downs. (S; T 10 Jun)
8. **Read the paper first.** Start with the results. Count the outcomes, the sites, the years and the
   comparisons. Plan your rows before you fill any cell. (TS 3)
9. **Never delete the two coloured rows at the top.** Hide them if they are in your way. (T 10 Jun)
10. **Write your doubts down.** If you are not sure of a value, explain why in `extraction_obs`. The checker
    reads this column first. (TS 1)

Two free tools: https://automeris.io/ to read values from a figure, and
https://rcn.montana.edu/Resources/Converter.aspx to convert coordinates. (S)

## 3. Is the paper in or out?

A paper is **in** when all of these are true. (S; TS 2)

- It gives a location, at least the country.
- It compares an agroecological practice with a non-agroecological one, or with a natural habitat.
- It reports an outcome we extract.
- It gives the mean and the number of samples for both arms.

The Training Summary also asks for a measure of spread, such as a standard error. The slides do not. A value
with no standard error was accepted once (T 12 Oct). See section 5.8.

Cases the team already settled:

- **Both arms are agroecological but one is more so.** The paper is in. Example: rustic against commercial
  agroforestry. We compare more with less agroecological. (T 27 May)
- **No control and no treatment.** The paper is out. Two examples: a regression on tree traits, and stone
  bunds that differ only in age. (T 18 Nov)
- **No crop is named** (a mixed crop-livestock system with soil outcomes). The paper is in. (T 20 Nov)
- **An intercrop where only one crop also grows alone.** The paper is in. One common crop is enough. (T 14 Sep)
- **The result is in another paper.** Do not use it. Take only the results printed in the paper you extract. (T 7 Oct)
- **It looks like a modelling study.** Check the PDF first. It may hold several papers. (T 14 Sep)

When a paper is out, record it in `04_FOMD_screening.xlsx` with the reason. The reasons are listed in
`03_FOMD_selection_criteria.xlsx`.

## 4. Vocabulary: the drop-down lists

### 4.1 Three kinds of cell

| Kind of cell | What you do | Examples |
|---|---|---|
| Drop-down | Pick from the list. Do not type your own word. | `site_type01`, `intercrop_subpractice`, `out_subindicator` |
| Number or date | Type a number or a date. Text is refused. | `exp_plot_size`, `out_value`, `planting_date_start` |
| Free text | Type what you need. Nothing is checked. | every `_raw` column, `exp_design`, `time_season`, `bio_func_group`, `extraction_obs` |

Practices come in pairs. `tillage_subpractice_raw` takes the paper's words. `tillage_subpractice` takes our
term. Fill both.

### 4.2 Where each list comes from

All lists come from the ontology, `01_FOMD_ontologies.xlsx`. Your workbook holds a copy of each ontology
sheet. Most short lists are gathered in the sheet `09_look_up_levels`, one list per column.

One thing confuses people. In the ontology sheet `01_lookuplevels`, a list is filed under an old ERA name, not
under the name of the template column. This table translates. (V3)

| Block | Template field | Where the options are |
|---|---|---|
| Location | `country01:05` | `01_countries` |
| | `site_id01:05` | `01_sites`. Pick the country first. |
| | `site_type` | `01_lookuplevels`, list `Site.Type` |
| | `site_admin` | `01_lookuplevels`, list `Site.Admin` |
| | `site_latlong_type` | `01_lookuplevels`, list `site_latlong_type` |
| | `site_agg` | Yes or No |
| System | `system_type` | Short list in the template: cropland, grassland, natural, semi-natural |
| Crops and trees | `crop_tree01:15` | Crops: `01_vars_crops`, column `V.Product`. Trees: `01_trees`, column `tree.latin.name`. The template shows them as one list. |
| | `crop_tree_variety` | `01_vars_crops`, column `V.Var`. Pick the crop first. |
| | `crop_tree_density_unit` | `01_lookuplevels`, list `Plant.Density.Unit` |
| | `crop_tree_arrangement` | Two signs: `-` and `/` (see 5.4) |
| Animals | `animal01:05`, `animal_breed` | `01_vars_animals`. Pick the animal first. |
| | `animal_density_unit` | `01_lookuplevels`, list `animal_density_unit` |
| Practices | every `*_subpractice` | `01_practices`, column `subpractice` |
| | `tillage_method`, `tillage_method_other` | `01_lookuplevels`, lists `T.Method`, `Till.Other` |
| | `planting_method` | `01_lookuplevels`, list `Plant.Method` |
| | `varietal_crop_type`, `varietal_crop_trait` | `01_lookuplevels`, lists `Var.Type`, `Crop.Trait` |
| | `intercrop_design`, `intercrop_pattern` | Short lists in the template (see 5.6) |
| | `intercrop_residues_fate`, `crop_seq_residues_fate` | `01_lookuplevels`, list `M.Fate` |
| | `fert_inorganic_category`, `fert_organic_category` | `01_fertiliser`, the categories |
| | `fert_inorganic_type`, `fert_organic_type` | `01_fertiliser`, the types. Pick the category first. |
| | fertiliser, residue and lime units | `01_lookuplevels`, list `F.Unit` |
| | `fert_organic_source`, `residues_material_source` | `01_lookuplevels`, list `M.Source` |
| | `weed_method` | `01_practices` (weeding terms) |
| | `weed_frequency_unit` | `01_lookuplevels`, list `W.Time.Units` |
| | `chem_name01:03` | `01_chemicals`. Pick `chem_subpractice` first. |
| | `chem_unit` | `01_lookuplevels`, list `C.AI.Unit` |
| | `residues_material` | `01_residues` |
| | `residues_processing`, `residues_material_unit` | `01_lookuplevels`, lists `M.Process`, `M.Unit` |
| | `ph_material_applied` | `01_lookuplevels`, list `pH.Material` |
| | `irrig_water_unit`, `irrig_water_type` | `01_lookuplevels`, lists `I.Unit`, `I.Water.Type` |
| | `land_structure_function`, `_origin`, `_manage` | `01_lookuplevels`, lists of the same names |
| Outcome | `product01:05` | `01_product_new`, column `Product` |
| | `out_subindicator` | `01_outcomes`, column `subindicator` |
| | `out_subindicator_unit` | `01_suboutcome_units` |
| | `econ_inputs` | `01_out_econ` |
| | `bio_ground_ref` | Above ground or Below ground |
| | `out_value_metric` | Mean, Median or Total |
| | `out_var_metric` | `01_lookuplevels`, list `Error.Type` (SE, SD, CV and others) |
| | `out_agg_stat` | Mean or Sum |

The lists themselves are not copied here. They change, and a copy would soon be wrong. Read them in the
ontology. Lolita can also produce a table of every field with its current options
(`extraction_field_options_<date>.csv`, made by a script from the template and the ontology).

### 4.3 Lists that wait for another cell

Some lists stay empty until you fill another cell. Fill the first cell, then the second.

| Fill this first | Then this list appears |
|---|---|
| `country01` | `site_id01` |
| `crop_tree01` | `crop_tree_variety01` |
| `animal01` | `animal_breed01` |
| `fert_inorganic_category` | `fert_inorganic_type` (same for organic) |
| `chem_subpractice01` | `chem_name01` |
| `varietal_crop_name` | `varietal_crop_variety` |

If `site_id01` is empty or shows `#CALC!`, the country is missing. (T 10 Jun)

### 4.4 How the big vocabularies are built

- **Practices** go from broad to narrow: theme, then practice, then subpractice. You pick the
  **subpractice**. Each one has a definition in the sheet `01_practices`. Read it when you hesitate. (TS 14)
- **Outcomes** go pillar, subpillar, indicator, subindicator. You pick the **subindicator**. The sheet
  `01_outcomes` gives the definition of each one. It also shows which outcomes we extract and which we skip. (TS 19)
- **Crops** take the common name. Never the scientific name. (TS 9; T 3 Jun)
- **Trees** take the scientific name, written Genus species. (TS 10)
- Crops and trees share one list in the V3 template (`crop_tree`). (T 19 Jun)

### 4.5 The control has its own options

The control arm is written in the **same column** as the treatment. If the treatment row says an
intercropping term in `intercrop_subpractice`, the control row says `Monoculture` in that same column. (TS 13)

Most lists hold options made for the control. Examples: `Monoculture`, `No Fertilizers Applied`,
`No mulch Applied`, `No Liming (control)`, `No Herbicide Applied`, `No Weeding Applied`,
`No Irrigation Control or Rainfed Agriculture`, `Unshaded`. Use them. Do not leave the control cell empty. (V3)

### 4.6 Natural habitats are in the lists too

When the comparator is a natural habitat, you will find options such as forest, grassland, shrubland,
woodland, wetlands and abandoned cropland. They sit inside the lists for intercropping, crop sequence,
agroforestry and land structure. (V3)

Which section do you fill? (TS 18)

- **Agroforestry against a natural habitat.** Describe the agroforestry in the agroforestry section. Describe
  the natural habitat in the land structure section.
- **A landscape element against a crop**, for example flower strips against monoculture. Fill everything in
  the land structure section.

### 4.7 Options that look alike: what the team decided

| You see in the paper | Choose | Source |
|---|---|---|
| Grain yield | `Crop Yield` | T 29 Jul |
| Stalk or straw yield | The crop residue yield outcome | T 29 Jul |
| Counts of bacteria, fungi, actinomycetes | `Abundance`, one row per group | T 24 Sep |
| Bat passes per night, feeding buzzes | `Relative activity` | T 8 Jul |
| Gross or net monetary return shown without a unit | Extract it anyway | T 29 Jul, 12 Aug |
| "Intercropping", but one component is a tree | Alley cropping, in the agroforestry section | T 24 Sep |
| Push-pull, including its border plants | Intercropping section only | T 9 to 23 Sep |
| Border plants for natural enemies, pollinators or erosion | Land structure section | T 9 Sep |
| An intercrop with beans; the paper never says "N fixing" | The N fixing option. Legumes fix nitrogen. | T 10 Jun; TS 14 |
| A rainfed trial that studies water balance | The no-irrigation option | T 20 Oct |
| A herbicide compared with hand or machine weeding | Hand and machine weeding are options in `chem_subpractice`, for that reason | T 21 May |
| An insecticide used on every arm | Record it. It is useful later. | T 10 Jun |
| Coffee | A crop, not a tree. Common name. | T 27 May; TS 9 |
| Weeds kept in the plot on purpose | Enter them as crops in `crop_tree` | T 17 and 19 Jun |
| Coordinates given as a range | The middle point, and `Middle point` in `site_latlong_type01` | T 27 May; TS 6 |

The general rule behind several of these: **classify by our definitions, not by the word the authors use.**
(T 24 Sep)

### 4.8 When no option fits

Do not invent a quiet workaround. Do not edit the ontology. Follow these steps. (TS 4)

1. Type the new term in the cell. The cell shows an error. That is fine.
2. Open `New term request .xlsx` in `02.FOMD/02.metadata_structure/`.
3. Go to the right tab. Fill the whole row, except the reviewer and decision columns. "Publication code"
   means the `study_id`. (T 27 May)
4. Lolita or Andrea reviews it. If they accept it, you have nothing more to do. If they refuse it, they ask
   you to change the cell.

Which tab? (T 17 and 24 Jun)

- A **new crop** goes in the **varieties tab** (`01_vars_crops`), not the product tab. The crop list is built
  from the varieties sheet.
- The **product tab** (`01_product_new`) is for the product columns of the outcome.
- A **tree** goes in the tab `01_tree`.
- Before you ask for a new crop, look for another common name. Use the scientific name to search
  `01_vars_crops` and `01_product_new`. If you still find nothing, request the term with both names. (TS 9)
- Before you ask for a new site, look hard. The same place often has two names in the list. (TS 6)

Outcomes with no option today: weed biomass, nutrient uptake, biological yield. Do not extract nutrient
uptake (T 17 Jun). The other two are not decided (section 10).

### 4.9 Known problems in the lists

Found on 24 Nov. None is fixed yet. Report new ones to Lolita.

- The crop list says `Palm Oil` for the crop oil palm. (T 24 Jun)
- `Green bean` and `Common Bean` are two entries. Nobody has ruled whether they are one crop. (T 19 Jun)
- `irrig_subpractice` and `irrig_method` show the same list. The readme does not explain `irrig_method`. (T 21 May)
- `fert_inorganic_category` and `fert_organic_category` show the same list. `Inorganic` appears under organic.
  The list also holds a stray `0`.
- The irrigation list holds one entry that is a note about a transplanting code, not an option.
- `site_latlong_type` is spelled `Unespecified` in the blank template. The ontology says `Unspecified`.
- The blank template is behind the ontology. Some newer options are missing until you refresh, for example
  `Pest resistance` in `varietal_crop_trait` and several outcomes.
- The list for `residues_tree` is broken in the blank template. It points to a range that no longer exists.
- Some cells refuse two values joined by `..`. This is a fault of the file, not your mistake. See section 9.

## 5. The rules, block by block

### 5.1 Location

- **One row per location per outcome** when the paper reports sites separately. One row only when it reports
  a single pooled result. (C)
- **`country01` to `05` and `site_id01` to `05`** serve two cases. A mean across several countries: one
  country per slot. Several sites in one country: repeat the country and give one site per slot. (TS 6)
- **Site type** can differ between rows of the same paper. Definitions are in `01_lookuplevels`. (T 27 May; TS 6)
- **Coordinates.** Check them on Google Maps first. Papers sometimes print wrong ones. (TS 6)
  - They are right: copy them and put `Original` in `site_latlong_type01`.
  - They are wrong or missing, and the site is in the list: select the site. The coordinates fill in. Put
    `Unspecified` in `site_latlong_type01`.
  - No site and no coordinates: find the right coordinates and request a new site.
  - A range of coordinates: find the middle point and put `Middle point`. (T 27 May)
- **The point must fall on land.** If it falls in water, take the nearest farmland. (T 21 Oct)
- **Buffer.** It is a radius in metres. It says how sure you are of the place. About 200 m for a research
  station. For a village, a forest or a middle point, measure on Google Maps and choose a radius that covers
  the whole area. (TS 6; T 20 Nov)

### 5.2 Experiment and time

- **`time_year_start` and `time_year_end` describe the paper.** They are the same on every row of the paper.
  Give the full period of the study, even if you extract one year only. (T 17 Nov; TS 7)
- The year of one result goes in `out_year`, `out_year_start` and `out_year_end`.
- **`time_season`.** Write what the paper says. If it says "September to March", write that. Do not turn it
  into "Rainy". (T 17 Jun)
- **Two seasons, same systems.** Describe the systems once. Give the season in `out_season_start`. (T 24 Sep)
- Several harvest dates inside one season are not several seasons. (T 17 Jun)
- **`exp_design` and `out_exp_design` are different.** The first says how treatments were assigned. The
  second says what unit was sampled for that outcome. (T 21 May)
- **Field size and plot size.** On a real farm, fill both. On a research station, fill the plot size only. (TS 7)
- **`exp_plot_size` and `out_exp_plot_size`.** The first is the whole plot. The second is the part that was
  measured. Example: a plot of 36 m², of which 9 m² was harvested. (TS 7)
- **A value given as a range** (a plot of 25 to 70 ha): enter the middle. For shade and canopy, use the min
  and max columns. (T 3 Jun) It is good practice to note the range in `extraction_obs`.
- **Dates** are written DD/MM/YYYY. (T 3 Jun; TS 5)

### 5.3 Arms: control and treatment

- Label the control `C` and the treatments `T` with a number. Do not use the paper's own short names. (TS 8)
- The natural habitat or the monoculture is the control. The agroecological practice is the treatment. (TS 8)
- Give a new pair of labels when the setting changes: another practice, another comparator, another place.
  Keep the same pair across outcomes of the same comparison. The readme entry for `practice_id` gives an
  example. (R)
- **`subpractice_description_raw`** describes one practice only. Do not paste the whole methods section. (T 17 Nov)
- **Not decided:** which arm is the control when a paper has three or more arms on a scale. See section 10.
- **`out_comparison_treatment`:** extractors were told that Andrea and Lolita complete it. No method is
  written. Leave it unless you were shown how. (T 21 May, 14 Sep)

### 5.4 Crops, trees and weeds

- **List every crop and tree of the system**, in `crop_tree01`, `02`, `03` and so on. (TS 9)
- **Order matters.** Enter them in the order they appear in the system. (T 25 Jun)
- **The arrangement sign** tells how the crops relate. A dash `-` means intercropped: they grow together. A
  slash `/` means rotation: one follows the other. Example: maize in `crop_tree01`, acacia in `crop_tree02`,
  `-` in the arrangement. (T 19 Jun; R)
- **Variety not given:** write `Unspecified`. (TS 9)
- **Several varieties in one arm:** put them all in the variety cell. The readme says to separate them with
  `*`. A Teams message said `**`. Use the readme until Andrea confirms. (R; T 17 Jun)
- **Density.** You may work it out from row spacing and plant spacing. (TS 9) If you assumed anything, say so
  in `extraction_obs`.
- **Weeds grown or kept on purpose** go in `crop_tree`, like crops. (T 19 Jun)
- **In the outcome part**, `product01` names only the crop the value belongs to. The full list of crops stays
  in `crop_tree`. One row per crop when the paper reports crops separately. (TS 17)

### 5.5 Animals

- Up to five animals per system. For each: species, breed, density, arrangement. (TS 11)
- The arrangement column is for systems that rotate animals. It is rarely needed. (TS 11)

### 5.6 Practices

**All practices**

- Fill the practice sections even when the practice is not what the paper studies. A practice used on every
  arm is still recorded. We can use it later to explain differences. (T 10 Jun; TS 16)
- Control and treatment are written in the same column (see 4.5).

**Improved varieties**

- Use this section when the paper compares varieties, for example drought tolerant against not. (TS 12)

**Intercropping**

- `intercrop_design`: **Replacement** means some plants of one crop are replaced by the other, so the total
  density stays the same. **Additive** means both crops keep their full density, so the total is higher. (TS 13)
- `intercrop_pattern`: **Strip** is several rows of one crop, then several of the other. **Row** is single
  rows that alternate. **Mixed** is no rows at all. (TS 13)
- `intercrop_start_year`: if it is not clear when the intercropping began, write `Unspecified`. Do not copy
  the start year of the experiment. (T 9 Sep)
- Rotation and intercropping have separate columns. Check that you are in the right one. (TS 14)

**Fertiliser**

- Two sets of columns work together: product and amount, and nutrient (N, P, K, P₂O₅, K₂O). Fill both when
  you can. (TS 16)
- **Amounts are totals over the experiment**, not a yearly average. (T 8 Jul)
- **A unit that is not per hectare** (per tree, for example): enter the amount as given and put the real unit
  in the unit column. Do not convert. (T 21 May)
- **Yield averaged over several fertiliser rates:** enter the average N, P and K. (T 14 Sep)
- **Several organic fertilisers:** join them with `..`, for example `Compost..Organic_Other`. (T 10 and 17 Jun)

**Chemicals**

- There are three slots (`chem_name01` to `03`) in the V3 template. (V3)
- Amounts are totals, like fertiliser. (T 8 Jul)

**Irrigation**

- Rainfed means no irrigation. (T 20 Oct)

### 5.7 Which outcomes to extract

- **Extract every outcome that is in our list.** Look in every table and every figure. Missed outcomes are
  the most common fault found in checking (section 7). (TS 19)
- **Weeds.** Extract weed density only. One row per sampling date. One row per weed group. Name the group in
  `bio_func_group`, for example "Broad leaved Weed". (T 14 Sep)
- **Microbes.** `Abundance`, one row per group. (T 24 Sep)
- **Money.** Every financial outcome is about the **whole system**. For an intercrop, give the total return
  of the system. For a sole crop, give the return of that crop. (T 8 Jul)
- **A unit is missing or unclear.** Extract the value anyway. The analysis uses ratios, so the unit matters
  less than having both arms in the same unit. (T 12 Aug; TS 19)
- **Do not convert units.** Copy the value as the paper reports it. (TS 19)
- **`econ_inputs`** accepts several values. (T 28 Jul)

### 5.8 Values, years and sample size

**When the paper reports several years**, the rule depends on the outcome. (C; T 10 Jun to 21 Oct)

| Outcome | The paper gives a total or mean over the years | The paper gives each year only |
|---|---|---|
| Biodiversity | Take the total or mean only | Take the **last year** only |
| Economic | Take the total or mean only | Take **every year** |
| Soil moisture | Same as economic | Same as economic |
| Yield and LER | Take **every year**. Never the mean. | Take **every year** |

- One exception for biodiversity: crop stages or sampling dates inside one season are each extracted. (C)
- Why the difference: for yield we want to measure stability over years. For biodiversity we want the final
  effect. (T)
- Other soil outcomes have no written rule yet (section 10).

**Sample size.** The Training Summary says: the number of plants or animals, times the number of replicates.
Five plants in each of three replicates gives 15. Yield measured on five plots gives 5. That section is marked
"Andrea to check". The readme says: the number of independent sampling units. If the two give different
numbers for your paper, say so in `extraction_obs`. (TS 19; R)

**No standard error in the paper.** Still extract the value. One such paper was accepted (T 12 Oct). What to
put in the spread columns is not written (section 10).

**Where the value was found.** Fill `data_location` with `tab2`, `fig3` or `txt`. Lower case, no space. (R)

### 5.9 Intercropping yields and LER

Comparing one crop's yield in an intercrop and alone is unfair. The sole crop has more plants. So we use the
Land Equivalent Ratio (LER). (TS 19)

- **Rule 1.** Fill the LER columns (`ler_value_total`) **only when the paper prints an LER**. (T 8 Jul, 14 Sep)
- **Rule 2.** Fill the per-crop yield columns (`out_value_product01`, `02` and so on) when the paper gives all
  the pieces: each crop's yield in the intercrop, and each crop's yield alone, under the same management.
  (T 14 Sep)
- **Only one crop is also grown alone.** Extract `Crop Yield` for that crop. A partial LER is worked out
  later. (T 14 Sep)
- **Do not calculate LER yourself.** (T 14 Sep)
- **Do not enter one summed yield for the intercrop** when the paper gives the yield of each crop. (T 14 Sep)
- **Rows.** One row per sole crop. One row per intercrop. Never two values in one row. (TS 19)
- A yield given for the whole system goes in `out_value`. A printed LER goes in `ler_value_total`. In Spanish
  papers LER is called RET. (T 19 Nov)

### 5.10 Values that are only in a figure

- Read them with https://automeris.io/ (WebPlotDigitizer). (T 27 May; TS 19)
- Save the CSV and the PNG in `03.extraction/01.table_figure_extraction/`. (TS 19)
- Put `fig` and the number in `data_location`.
- Be extra careful with error bars. They are the hardest part to read (section 12).

## 6. How to fill a cell

- **Two values in one cell:** join them with two dots, `..`. Keep the matching cells in the same order.
  Example: `Calcium..DAP`, then `kg/ha..kg/ha`, then `25..36`. (T 3 Jun; TS 5)
- **Copy, do not guess.** Write what the paper says. Two cases where the team asks you to conclude something:
  legumes fix nitrogen, and a system with trees is agroforestry. (T 10 Jun, 17 Jun, 24 Sep)
- **Missing values.** The Training Summary says: `Unspecified` when the value exists but the paper does not
  give it; `NA` when the column does not apply; empty when there is nothing more to list. (TS 5)
  On 17 Nov Andrea asked to **remove the NAs**. The two instructions disagree. Until she confirms, do not
  type `NA`, and ask her if in doubt (section 10).
- **Dates:** DD/MM/YYYY.
- **Ranges:** the middle value (see 5.2).

## 7. Common mistakes

These came up again and again when papers were checked. Read the list before you hand in a paper.

1. **Outcomes were missed.** This is the most common fault. Often the missing values were in a figure. Go
   through every table and every figure of the paper, one by one.
2. **`time_year_start` was filled per experiment.** It is per paper (5.2).
3. **`intercrop_start_year` holds the experiment's start year.** Use `Unspecified` when the paper does not say (5.6).
4. **`NA` was typed in cells.** See section 6.
5. **`subpractice_description_raw` holds too much.** One practice only (5.3).
6. **The intercrop yield was summed** although the paper gave each crop (5.9).
7. **LER was calculated by the extractor.** Do not (5.9).
8. **The practice was named with the authors' word,** for example "intercropping" for a system with trees (4.7).
9. **A season was guessed** from the months (5.2).
10. **The coordinates fall in water,** or were copied without a check on the map (5.1).
11. **Rows were pasted from `06_` with formats.** The drop-downs broke (section 2).
12. **The two coloured rows were deleted** (section 2).
13. **The wrong paper was read** in a PDF that holds several papers (section 2).
14. **The extractor and the checker worked in the same file at the same time.** The checker's fixes were
    lost. Only one person edits a workbook at a time.
15. **A practice used on all arms was left out** (5.6).
16. **An old template was used.** Take the newest one for every paper (section 2).

## 8. Checklist for the person who checks

This list is a proposal. It is built from the mistakes above. Andrea has not approved it.

**First**

- [ ] Read `extraction_obs`. The extractor's doubts are there. (TS 1)
- [ ] Is it the right paper, and the right pages of the PDF?

**Outcomes**

- [ ] Go through every table and figure. Is every outcome from our list extracted?
- [ ] One value per row?
- [ ] Do the years follow the rule for that outcome (5.8)?
- [ ] Is `data_location` filled? Are figure values saved in the figure folder?
- [ ] Sample size and spread: present, or explained in `extraction_obs`?

**Arms**

- [ ] Is every arm labelled C or T? Is the control the monoculture or the natural habitat?
- [ ] Are control and treatment written in the same practice column?
- [ ] Is the practice named by our definition?

**Location and time**

- [ ] Is the point on land? Does the buffer cover the area?
- [ ] Is `time_year_start` the same on every row?

**Cells**

- [ ] No `NA`. No invented terms without a new-term request.
- [ ] Are `..` lists in the same order across matching cells?

**How to give feedback.** For a new extractor's first papers, write comments and do not fix the errors
yourself. That is how the extractor learns. (TS 1) When the paper is right, it moves to
`01_verified_papers/`. See `07_extraction.md`.

The columns `checking_person`, `checking_date`, `checking_obs` and `row_status` are for this step. The
readme does not describe them yet.

## 9. When the template misbehaves

| What you see | What to do | Source |
|---|---|---|
| A drop-down is empty or short | Data, then Refresh All. If it stays empty, tell Andrea. | T 3 Jun to 29 Jul |
| `site_id01` is empty or `#CALC!` | Fill `country01` first | T 10 Jun |
| The variety list does not open | Fill the crop first. If it still fails, copy a variety cell that works onto it. | T (Mario) |
| A cell refuses `A..B` | It is a fault of the file. Copy a cell that accepts it and paste it over. | T 17 Jun |
| Macros are blocked | If you can still fill the cells, carry on | T 27 May |
| "Connection only", or a path to someone else's computer | You have a file saved from another computer. Take a fresh template. | T 2 and 9 Sep |
| `exp_duration` refuses 0.5 | The cell only takes whole numbers. The readme says 0.5 is valid. Note it in `extraction_obs`. | V3; R |
| In rows 3 to 38, some cells have no list: the second to fifth animal, weeding, part of residues, lime, post-harvest | In the blank template these lists start at row 39. Copy a cell from a lower row. | V3 |
| Beyond about row 1,250 the `crop_tree04` to `15` cells show the wrong list | The validation is wrong there. Copy a cell from the first rows. | V3 |
| The master file `09_FOMD_metadata_extraction_long.xlsx` opens with errors | Known and not fixed | T 22 May |

**Column letters change between template versions.** A message that says "column NL" may point to another
column in your file. Always use the field name.

## 10. Not decided yet

Do not guess on these. Ask Andrea, and write what you did in `extraction_obs`.

| Question | Where it stands |
|---|---|
| Three or more arms on a scale: which is the control? | Asked 10 Nov. No answer. One extractor treats the middle arm as a control. `control_treatment_scoring.md` is a draft for the analysis, not an extraction rule. |
| How are `practice_id` pairs and `out_comparison_treatment` filled? | Promised in person. Not written. |
| `Unspecified`, `NA` or empty? | Training Summary and the 17 Nov message disagree. |
| Tree variety in `crop_tree_variety` | "Unspecified" on 19 Jun, "NA" on 24 Jun. |
| Older workbooks filled before a ruling (`time_year_start`, `intercrop_start_year`, NA) | Nobody has said whether they will be corrected. |
| What goes in `crop_tree` when no crop is named, or for a natural or abandoned site? | No answer. |
| Which `site_type` for a natural site? | No answer. |
| Details of the methods found in a companion paper | No answer. Results from another paper are refused (T 7 Oct). |
| How long each crop stays in a succession | No field for it. |
| Main effects or interactions, when the paper reports both? | Settled in a call. Not written. |
| Organic fertiliser reported as P₂O₅ and K₂O | Those columns exist for inorganic only. No answer. |
| Four active ingredients, three chemical slots | No answer. |
| Weed biomass; original or transformed weed counts | No answer. |
| Nutrient uptake as an outcome | Refused on 17 Jun. A later request to add it got no answer. |
| Biological yield | No answer. |
| Soil carbon measured on 0 to 30 cm | The definition says "at least 30 cm". No answer. |
| Other soil outcomes with several years | No rule. |
| If the paper prints an LER, also fill the per-crop yields? | No answer from Andrea. |
| Unit column when the unit is unknown | No answer. |
| Spread columns when the paper gives no standard error | "It is ok how you did it" (12 Oct). What was done is not described. |
| Sample size: plants times replicates, or independent units? | Training Summary and readme differ. Marked "Andrea to check". |
| Green bean and common bean: one crop? | No answer. |
| How does a requester learn that a new term was accepted? | Proposals only. |
| A column for the amount of water harvested | Suggested. No answer. |

Two things found on the way that are not extraction rules. Neither is fixed.

- The sources `MA_Gelag_26_Globa_Un` and `MA_Corbe_20_Limit_Na` are in `00_FOMD_ROSES.xlsx` but not in
  `_status/sources.md`. Whoever ingested them should register them.
- The files of `MA_Gelag_26_Globa_Un` are still in `02.selected/` although its `added_to_06` output exists.

## 11. Where the readme and the sheet do not match

The readme wins on meaning. But these entries can mislead. Found on 24 Nov. Andrea and Lolita decide the fix.

- The master readme still describes separate crop and tree sections. The V3 template has one `crop_tree` section.
- The readme says `chem_name01:05`. The V3 sheet has three slots.
- The V3 readme describes `product_component01:05`. The V3 sheet has no such column.
- No description at all for: `irrig_method`, `out_value_product01:05`, `out_var_value_product01:05`, the LER
  columns, `extraction_obs`, `checking_person`, `checking_date`, `checking_obs`, `row_status`.
- `out_comparison_treatment` has one line and no method.
- `postharvest_days_after_storage` is not defined.
- `exp_duration` is defined differently in the `09_` and `10_` readmes.
- The readme allows 0.5 in `exp_duration`. The cell refuses it.
- `intercrop_subpractice` says "two dots (-)".
- The readme does not say that `time_year_start` is per paper.
- Three date formats appear across the readmes.
- The readme sheet is still titled with an old file number.
- Most readme entries do not say whether a cell takes one value or several.

## 12. Notes for automated extraction

- **The readme alone is not enough.** Most rules in this guide are decisions, not column definitions. A
  prompt built from the readme only would ask the same questions the team asked in May and June.
- **Three decisions are needed first:** the code for missing values, the control in a paper with many arms,
  and who fills the pairing columns (section 10).
- **Use field names, never column letters.**
- **Read the options from the ontology at run time.** Do not hard-code lists. Use the map in section 4.2.
- **Checks a script can run today:** the point is on land; `time_year_start` is the same across a paper;
  `..` lists have the same length across matching cells; every outcome named in a table or figure has rows;
  no `NA`; every drop-down value exists in its list.
- **Figures.** One comparison was made, on one bar plot (T 23 Sep, Mario). An AI model and WebPlotDigitizer
  gave close means. The standard errors differed more. So values read from a figure need a check, and error
  bars most of all. Mark them through `data_location`.
- **Reference papers.** The workbooks in `01_verified_papers/` are the best examples. Those checked before a
  ruling follow the older habit (section 10).
- **PDFs with several papers** carry no page range anywhere. An automated reader must be told the pages.
- The readme column `ai_possibility_for_extraction` is almost empty. `08_FOMD_metadata_ai_long.xlsx` is empty.

## 13. Where the rules are written

No single place holds all the rules. This guide gathers them, but these are the sources.

| Source | What it holds | Limits |
|---|---|---|
| `09_FOMD_readme` (in every workbook) | What each column means | Some entries empty or out of date (section 11) |
| `05_FOMD_extraction_criteria.xlsx` | Rules for several years, location, LER | Few rules. Nothing on soil or weeds. |
| `03_FOMD_selection_criteria.xlsx` | Reasons to exclude a paper | |
| `02.FOMD/Training Sessions Summary.docx` | What was agreed in training | Last saved 2 Sep. Still describes separate crop and tree sections. |
| `how_to_use_extration_file.pptx` | The first steps, with pictures | Names the old V2 file |
| Teams channel "Data extraction group" | Questions and Andrea's answers since 21 May | Answers are inside the replies. Some were given in calls and never written. |
| `01_FOMD_ontologies.xlsx` | Every list and every definition | Maintained by Lolita only |

When a new rule is agreed in Teams, add one line here with its date. That keeps this guide alive.
