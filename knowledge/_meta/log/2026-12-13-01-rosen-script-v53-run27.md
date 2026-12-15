2026-12-13 — Rosen ERA v53 script run27 (Andrea's 12:37 version, new fertilizer block for 13 studies) — no docs updated

- No R errors. Final file 164,931 rows x 300, no duplicate effect_size_id. Changes against run26 only in the 13 studies of the new block.
- Works: JO0149, JO0138, CJ0183, JO0119, NM0070, CJ0005, CJ0192, JO0115, NN0518 controls now No Fertilizers Applied; JO0115 NPS amounts by rate; NN0459 0 NPSB arms No Fertilizers Applied.
- Open: CJ0027 control description is "CP_ MMC" (with a space), so the =="CP_MMC" line never matches; control keeps Urea(50) only.
- Open: CJ0144 control is No Fertilizers Applied but its inorganic category is set to Inorganic (60 rows).
- Open: NN0459 4 pooled rows ("100 % ETc 0 NPSB...100 % ETc 50 NPSB...") match " 0 " and get No Fertilizers Applied on both arms, though they pool 0 to 150 NPSB.
- Question: CJ0105 treatment amount NPS 100 + Urea 64 on all 24 rows, though descriptions carry F25, F50, F75 rates.
