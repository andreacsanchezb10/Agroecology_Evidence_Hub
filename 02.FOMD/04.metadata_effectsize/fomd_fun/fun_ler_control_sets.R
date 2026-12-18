#==========================================================
# LER control sets
## For studies with >1 sole-crop Control per crop. Each set = one Control per
## crop; every Treatment gets one LER per set.
## A Control used by several sets (e.g. GREWA maize C3, in both Leucaena
## spacings) is COPIED once per extra set; copies have ler_set_copy = TRUE
## and must be skipped when computing yield effect sizes (they exist only
## so the LER sum has that crop).
## Add rows here as new cases appear in check_ler_groups().
#==========================================================
ler_control_sets <- tibble::tribble(
  ~study_id,              ~out_subindicator, ~ler_set,          ~C_practice_id,
  #"JA_Dua, _17_Effec_LR", "Crop Yield",      "0% N",            c("C1","C3","C5","C7","C9","C11"),
  "JA_Dua, _17_Effec_LR", "Crop Yield",      "100% N",          c("C2","C4","C6","C8","C10","C12"),
  "JA_GREWA_92_AGROF_Ag", "Crop Yield",      "Leucaena 0.75 m", c("C1","C3","C4","C5"),
  "JA_GREWA_92_AGROF_Ag", "Crop Yield",      "Leucaena 3.75 m", c("C2","C3","C4","C5"),
  "JA_Saidi_08_Effec_Ex", "Crop Yield",      "Kale sprayed",    c("C1","C3","C4","C5","C7","C8"),
  "JA_Saidi_08_Effec_Ex", "Crop Yield",      "Kale unsprayed",  c("C2","C3","C4","C6","C7","C8")
) %>% tidyr::unnest(C_practice_id)

apply_ler_control_sets <- function(result, sets = ler_control_sets) {
  result <- result %>%
    # a Control listed in 2 sets gets 2 rows (one per set)
    dplyr::left_join(sets, by = c("study_id", "out_subindicator", "C_practice_id"),
                     relationship = "many-to-many") %>%
    # first row of each pair = original, the rest = copies made for the LER
    dplyr::group_by(out_comparison_id) %>%
    dplyr::mutate(ler_set_copy = dplyr::row_number() > 1) %>%
    dplyr::ungroup()
  scope <- paste(result$study_id, result$out_subindicator) %in%
    paste(sets$study_id, sets$out_subindicator)
  result$ler_comparison_id <- dplyr::case_when(
    !scope                ~ result$ler_comparison_id,                             # study not listed: unchanged
    is.na(result$ler_set) ~ NA_character_,                                        # Control in no set: no LER
    TRUE                  ~ paste0(result$ler_comparison_id, "/", result$ler_set) # one LER per set
  )
  result
}

# LER groups that still repeat a crop or have only one crop (should be empty)
check_ler_groups <- function(result) {
  result %>%
    dplyr::filter(!is.na(ler_comparison_id)) %>%
    dplyr::group_by(study_id, out_subindicator, ler_comparison_id) %>%
    dplyr::summarise(rows = dplyr::n(), crops = dplyr::n_distinct(T_product), .groups = "drop") %>%
    dplyr::filter(rows != crops | crops < 2) %>%
    dplyr::count(study_id, out_subindicator, name = "bad_ler_groups")
}