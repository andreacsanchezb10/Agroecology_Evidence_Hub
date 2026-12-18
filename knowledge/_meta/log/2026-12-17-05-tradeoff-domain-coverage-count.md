2026-12-17 — Exploratory count of geolocated evidence per outcome domain, domain pair and practice family in the six `03.fomd10_clean/` files, to scope a spatial synergy and trade-off modelling paper (predicted lnRR rasters per outcome, overlaid, masked by area of applicability). Read-only; no data or shared docs changed. Output table in Andrea's Downloads (`AE_Hub_domain_count_2026-12-17.csv`).

Things noticed for the next person:
- Domains were mapped from `out_subdomain` to the four project domains as an analyst assumption (Agronomic: crop yield, animal productivity, crop loss, animal health; Economic: costs, income, profitability; Environmental: biodiversity, carbon stocks, GHG, soil quality, resource use efficiency; Social: labour, gender equity, nutrition). Livestock diet, cookstove and blank subdomains were left out. Not ratified by Andrea.
- `fomd10_clean_MD_Rosen_24_Effec_Sc.csv` holds studies outside Africa (Brazil, Mexico, India), so the current data are not Africa-only.
- In the Rosen file most rows have `C_site_latlong_type` = "Missing" while latitude and longitude are filled. Rows typed "Unspecified" also carry coordinates. Multi-site rows store coordinates as "a..b"; the count used the first site.
- C_country can hold several countries joined with "..", so `uniqueN(C_country)` overstates the number of countries; split it first.

Docs updated: none.
