# 2026-12-04-01 · Website rebuilt to the team's content review

The team reviewed a Word export of the site (61 comments, tracked changes on almost every sentence;
`Downloads/Website_content_review_2026-11-10.pdf` on Lolita's machine, reviewers Andrea and one other).
Lolita approved a plan the same day and it was implemented in one pass. Numbers: `_status/website.md`,
first section.

## What changed

- **Data.** Rebuilt from the 27 Nov clean sources, which carry `out_domain` / `out_subdomain`. The site
  now groups outcomes by domain and sub-domain; pillar / sub-pillar are gone from it. New fields:
  continent, practice family and type, practice and comparator commodity, crops with their food group,
  measured-on. Sanchez 2022 is in the folder but skipped (no domains yet).
- **Structure.** Home absorbs About; new Contributors page; menu is Home, Explore the evidence,
  Methodology, Contributors, Get involved, Contact. Site name "Agroecology Evidence Hub (AE-Hub)".
- **Explore the evidence.** Map, summary and table one below the other; filters sticky; five filters as
  trees (Location, Commodity, Agroecological practice, Comparator, Outcome); a data card with both
  downloads that stays in view; heatmap rows are practice × comparator and columns sub-domains under
  domains, with its own legend, k for the count and hatched empty cells; new summary sentence; 26 table
  columns with the review's labels and hover text.
- **Text.** Every page carries the review's wording, taken from the PDF's right-hand column by script,
  not retyped.

## Things found on the way

- The November sources arrive already oriented: the build swaps 0 rows (43 in October). `Pest chemical
  control` and `No Soil Conservation Structure` were added to `COMPARATOR_TERMS` (new names in the
  sources); neither changed a count.
- Six Paut rows of Gebru 2015 lost authors, year, title and DOI in the clean file ("NA"). The build now
  names such a study from its code (`JA_Gebru_15_Eval_Jo` → "Gebru et al. 2015"). Source quirk, not fixed
  upstream.
- DOIs in the source include "nd", an ISSN, and one `http://dx.doi.org/` URL; the build drops "nd", keeps
  the ISSN as text and strips the URL prefix.
- Crops and FAO food groups sit in two cells that do not line up; `learn_groups()` infers each crop's
  group from single-crop arms, then from mixtures, with 25 hand entries (`CROP_GROUP_FIXES`). Five crops
  remain under "Other crops".
- The ontology's `01_practices` sheet could not supply the practice tree (its practice names differ from
  the labels in the clean files) or definitions (1 description in 170). The tree uses the theme the
  contrast was found in (`PRACTICE_TREE`).
- AS19 ("all points grey until clicked") was the dimming of the other points once a record is selected.
  They now fade but keep their colour. Country hover is grey, not pink (AS20).

## Not done, on purpose

Translations (es, fr, pt) wait for the English to be agreed. The AI-model sentence (AS41) waits for
Lolita. Placeholders are visible on the site wherever the team still owes content; the list is in
`website.md`, open items.

## Same day, after publishing

- Home text set as one centred column with the four domains as rows (`fe98cfc`), at Lolita's request.
- Alliance, CIRAD and Multifunctional Landscapes logos added from Lolita's Downloads; the three footer
  lines (draft name, data licence, boundaries credit) removed at her request (`59824b0`, `07a84fa`).
  **Open:** geoBoundaries' licence asks for credit and the site no longer shows one anywhere.
- Lolita reported lag. Measured: the page held about 100,000 elements. Table windowing and a canvas map
  brought a filter click from 2 to 5 s down to under 0.2 s (`07a84fa`; figures in `_status/website.md`).
- Photographs: a reverse image search (Yandex, then compared by eye) showed the Methodology image was Adobe
  Stock 162870948 (© Oulailux), the Get involved image came from internationalbudget.org (IBP, Bolgatanga,
  March 2022) and the Contact image was already Pexels 3266777 (Tom Fisk); the Contributors image could
  not be traced. At Lolita's request all five page photographs are now from Pexels, credited on each page
  (`54cb06a`); sources and photographers are in `website/docs/img/README.md`. Photo rights are no longer
  an open item.
