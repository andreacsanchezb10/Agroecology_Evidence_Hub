library(readxl)
library(dplyr)
library(tidyr)
library(stringr)
library(readr)
library(skimr)

path.metadata.structure<- "C:/Users/andreasanchez/OneDrive - CGIAR/Alliance-Agroecology Evidence Hub - General/Agroecology_Evidence_Hub/02.FOMD/02.metadata_structure/"
path.metadata.effectsize<- "C:/Users/andreasanchez/OneDrive - CGIAR/Alliance-Agroecology Evidence Hub - General/Agroecology_Evidence_Hub/02.FOMD/04.metadata_effectsize/"

list.files(path.metadata.structure)
list.files(path.metadata.effectsize)

#==========================================================
# Read functions
#==========================================================
source(file.path(path.metadata.effectsize, "fomd_fun/fun_ler_control_sets.R"))
source(file.path(path.metadata.effectsize, "fomd_fun/fun_pairing_CT.R"))
#==========================================================
# Read datasets
#==========================================================
#metadata<-"MD_Paut,_24_A glo_Sc" #Paut et al. 2024. A global dataset of experimental intercropping and agroforestry studies in horticulture. 10.1038/s41597-023-02831-7
#metadata<-"MD_Jones_21_A glo_Sc" #Jones et al. 2021. A global database of diversified farming effects on biodiversity and yield. 10.1038/s41597-021-01000-y
#metadata<-"MA_Sanch_22_Finan_Ec" #Sanchez et al. 2022. Financial profitability of diversified farming systems: A global meta-analysis. 10.1016/j.ecolecon.2022.107595
metadata<-"MA_Corbe_20_Limit_Na" #Corbeels et al. 2022. Limits of conservation agriculture to overcome low crop yields in sub-Saharan Africa. 10.1038/s43016-020-0114-x
#metadata<- "MA_Gelag_26_Globa_Un" #Gelagay, S., Habtamu, Wuletaw Abera, & Lulseged Tamene (2026). Global Meta Dataset of Agroecological Intervention and Innovation. Unpublished dataset.

#---09_FOMD_clean
fomd09.clean <- read_csv(
  file.path(path.metadata.effectsize, "01.fomd09_clean",
            paste0("fomd09_clean_", metadata, ".csv")),
  guess_max = Inf,
  show_col_types = FALSE)

#==========================================================
# Check content
#==========================================================
names(fomd09.clean)

for (col in c("study_id","out_subindicator", "out_indicator",
              "out_pillar", "out_subpillar",
              "country"
)) {
  cat("---", col, "---\n")
  print(sort(unique(fomd09.clean[[col]])))
}

sort(unique(fomd09.clean$out_subindicator[fomd09.clean$out_subpillar =="Biodiversity"]))
sort(unique(fomd09.clean$out_subindicator[fomd09.clean$out_subpillar =="Economics"]))
sort(unique(fomd09.clean$out_subindicator[fomd09.clean$out_subpillar =="Efficiency"]))
sort(unique(fomd09.clean$out_subindicator[fomd09.clean$out_subpillar =="Physical"]))
sort(unique(fomd09.clean$out_subindicator[fomd09.clean$out_subpillar =="Yield"]))

sort(unique(fomd09.clean$study_id[fomd09.clean$out_subpillar =="Physical" ]))
sort(unique(fomd09.clean$system_type[fomd09.clean$out_subpillar =="Physical"]))
sort(unique(fomd09.clean$out_subindicator[is.na(fomd09.clean$out_subpillar)]))
sort(unique(fomd09.clean$study_id[fomd09.clean$out_subindicator =="Partial Land Equivalent Ratio" ]))

#sort(unique(fomd09.clean$study_id[is.na(fomd09.clean$country )]))
#sort(unique(fomd09.clean$study_id[fomd09.clean$country =="South_Africa"]))
#sort(unique(fomd09.clean$study_id[fomd09.clean$out_subindicator =="Berger-Parker dominance (d)"]))

#==========================================================
# Apply pair functions
#==========================================================
#-------------------------------------------------------------------------------------
#--- Pairing context function ---
## Used for out_subpillar: "Biodiversity"
## Matching mechanism: Control row matches Treatment row when 
#pairing_base_cols + that subpillar's extra_cols are identical
#-------------------------------------------------------------------------------------
paired_bio_context<-fun_pair_bio_context(fomd09.clean)

#-------------------------------------------------------------------------------------
#--- Pairing context function ---
## Used for out_subpillar: "Economics","Efficiency","Physical"
## Matching mechanism: Control row matches Treatment row when 
#pairing_base_cols + that subpillar's extra_cols are identical
#-------------------------------------------------------------------------------------
paired_context<-fun_pair_context(fomd09.clean)

#-------------------------------------------------------------------------------------
#--- Pairing yield focal function -----
## Used for out_subpillar: "Yield"
## Applies when the study reports yield for a single, focal crop — comparing
## that same crop's yield under a control (e.g. monoculture) against the same
## crop grown under a Treatment system (e.g. intercropping, crop
## rotation, agroforestry, etc.). Only that one crop's yield is tracked, so
## no combined multi-crop calculation (LER) is needed or possible.
## Distinct from Total/Partial LER, which require yield values for *several*
## crops grown together, to compute how their combined land-use efficiency
## compares against separate monocultures.
#-------------------------------------------------------------------------------------
paired_yield_focal<-fun_pair_yield_focal(fomd09.clean)

#-------------------------------------------------------------------------------------
#-- Pairing yield system function -----
# PAIRING WHEN C_product and T_product don't match for Crop Yield and Biomass Yield
# these are for cases when yield is provided for the system in Treatment (eg. yield of maize monoculture vs.
#yield of maize+cowpea (together) intercropping)
#-------------------------------------------------------------------------------------
paired_yield_system<-fun_pair_yield_system(fomd09.clean)
sort(unique(paired_yield_system$study_id))

x<-paired_yield_system%>%
  #filter(C_product!=T_product)%>%
  #filter(#study_id=="JA_Kabir_17_A Stu_In",
    
   #    out_subindicator=="Crop Yield"
    #   )%>%
  select(      study_id,
         out_subindicator,
         C_out_value_metric,
         C_out_value,
         C_out_var_metric,
         C_out_var_value,
         C_out_var_value_l,
         C_out_var_value_u,
         C_out_sample_size,
         T_out_value_metric,
         T_out_value,
         T_out_var_metric,
         T_out_var_value,
         T_out_var_value_l,
         T_out_var_value_u,
         T_out_sample_size,
         T_ler_value_total,	T_ler_var_value_total,
         
                  C_product,
         T_product,
         T_crop_tree_diversity)

#-------------------------------------------------------------------------------------
#--- Pairing yield partial ler function -----
#-------------------------------------------------------------------------------------
paired_yield_pler<-fun_pair_yield_partial_ler(fomd09.clean)
sort(unique(paired_yield_pler$study_id))

check_ler_groups(paired_yield_pler)   # must be empty; a new study here needs a row in ler_control_sets

sort(unique(paired_yield_pler$ler_comparison_id))
names(paired_yield_pler)
y<-paired_yield_pler%>%
  filter(study_id%in%c("JA_Gitar_20_Revis_Fi",
                       "JA_Dua, _17_Effec_LR"
                       
         #,
         #out_subindicator=="Crop Yield"
  ))%>%
  select(      study_id,
               out_subindicator,
               C_out_value_metric,
               C_out_value,
               C_out_var_metric,
               C_out_var_value,
               C_out_var_value_l,
               C_out_var_value_u,
               C_out_sample_size,
               T_out_value_metric,
               T_out_value,
               T_out_var_metric,
               T_out_var_value,
               T_out_var_value_l,
               T_out_var_value_u,
               T_out_sample_size,
               pler_value,
               pler_var_value,
               
               
               ler_comparison_id,
               ler_value_total,	ler_var_value_total,
               C_product,
               T_product,
               T_crop_tree_diversity)


#-------------------------------------------------------------------------------------
#--- Yield to call partial and total ler function -----
#-------------------------------------------------------------------------------------
paired_yield_ler<-fun_pair_yield_total_ler(fomd09.clean)

sort(unique(paired_yield_ler$ler_comparison_id))

## studies providing partial and total ler
#JA_Phiri_24_Compa_Ag
#JA_Kidan_17_Maize_Op
#JA_Banti_15_Deter_Ho #no se que paso con este articulo

#==========================================================
# Code for checking if all specified pairings were done
#==========================================================
#-------------------------------------------------------------------------------------
#--- Pairing bio context function ---
#-------------------------------------------------------------------------------------
# Same dedupe as fun_pair_bio_context() - repeated country tokens
# ("Peru..Peru..Peru") shouldn't block a match against "Peru..Peru"
dedupe_country <- function(x, sep = "\\.\\.") {
  vapply(strsplit(x, sep), function(tok) paste(unique(tok), collapse = ".."), character(1))
}
fomd09.clean.bio <- fomd09.clean %>% mutate(country = dedupe_country(country))

# expected: every Control row's treatment name(s), reconstructed the same
# way pair_context() does it internally, before any matching happens
spec <- pairing_spec_cols %>% filter(subpillar == "Biodiversity",branch == "context")

# every Control row's own match key, before joining
expected <- fomd09.clean.bio %>%
  filter(grepl("C", practice_id), out_subpillar %in% c("Biodiversity")) %>%
  split_ct()
expected$comparison_id <- build_dispatch_id(
  expected, spec,
  function(extra) c("out_comparison_treatment", setdiff(c(pairing_base_cols, extra), "practice_id"))
)

# every row's own key, from the Treatment side
all_rows <- fomd09.clean.bio
all_rows$row_id <- build_dispatch_id(all_rows, spec, function(extra) c(pairing_base_cols, extra))

# Control rows whose key never appears among the Treatment rows' keys
missing_bio_context <- expected %>%
  filter(!comparison_id %in% all_rows$row_id) %>%
  select(study_id, practice_id, out_subpillar, out_subindicator, out_comparison_treatment)

missing_bio_context

bio_cols_to_check <- c(pairing_base_cols, unlist(spec$extra_cols))

rows <- fomd09.clean %>%
  filter(study_id == "JA_Kapoo_08_Effec_Jo",
         out_subindicator == "Abundance",
         practice_id %in% c("C9", "T3")) %>%
  select(practice_id, all_of(bio_cols_to_check))

c <- rows %>% filter(practice_id == "C9") %>% select(-practice_id) %>% unlist()
t <- rows %>% filter(practice_id == "T3") %>% select(-practice_id) %>% unlist()

tibble(column = names(c), C1 = c, T3 = t) %>%
  filter(C1 != T3 | is.na(C1) != is.na(T3))

#-------------------------------------------------------------------------------------
#--- Pairing context function ---
#-------------------------------------------------------------------------------------
# expected: every Control row's treatment name(s), reconstructed the same
# way pair_context() does it internally, before any matching happens
spec <- pairing_spec_cols %>% filter(subpillar != "Biodiversity",branch == "context")
spec
# every Control row's own match key, before joining
expected <- fomd09.clean %>%
  filter(grepl("C", practice_id), 
         out_subpillar %in% c("Carbon Stocks","Economics","Efficiency","Physical","Social")) %>%
  split_ct()

expected$comparison_id <- build_dispatch_id(
  expected, spec,
  function(extra) c("out_comparison_treatment", setdiff(c(pairing_base_cols, extra), "practice_id"))
)

# every row's own key, from the Treatment side
all_rows <- fomd09.clean
all_rows$row_id <- build_dispatch_id(all_rows, spec, function(extra) c(pairing_base_cols, extra))

# Control rows whose key never appears among the Treatment rows' keys
missing_context <- expected %>%
  filter(!comparison_id %in% all_rows$row_id) %>%
  select(study_id, practice_id, out_subpillar, out_subindicator, out_comparison_treatment)

missing_context

context_extra <- unlist(pairing_spec_cols %>% 
                          filter(subpillar == "Economics", branch == "context") %>%
                          pull(extra_cols))
cols_to_check <- c(pairing_base_cols, context_extra)
cols_to_check

rows <- fomd09.clean %>%
  filter(study_id == "JA_Thier_13_Conse_So",
         out_subindicator == "Soil Carbon Stocks",
         practice_id %in% c("C2", "T1")) %>%
  select(practice_id, all_of(cols_to_check))

c <- rows %>% filter(practice_id == "C2") %>% select(-practice_id) %>% unlist()
t <- rows %>% filter(practice_id == "T1") %>% select(-practice_id) %>% unlist()

tibble(column = names(c), C1 = c, T1 = t) %>%
  filter(C1 != T1 | is.na(C1) != is.na(T1))

#-------------------------------------------------------------------------------------
#--- Pairing yield focal function -----
#-------------------------------------------------------------------------------------
extra   <- unlist(pairing_spec_cols %>% dplyr::filter(subpillar == "Yield", branch == "focal") %>% dplyr::pull(extra_cols))
id_cols <- c(pairing_base_cols, extra)

# restrict to the focal universe once — same gate pair_yield_focal() uses
fomd09_focal <- fomd09.clean %>% dplyr::filter(is_focal_row(fomd09.clean))

# expected: every focal Control row's own match key, before joining
expected <- fomd09_focal %>%
  dplyr::filter(grepl("C", practice_id)) %>%
  split_ct()
expected$comparison_id <- build_row_id(expected, c("out_comparison_treatment", setdiff(id_cols, "practice_id")))

# every focal row's own key, from the Treatment side
all_rows <- fomd09_focal
all_rows$row_id <- build_row_id(all_rows, id_cols)

# expected Control rows whose key never appears among the Treatment rows' keys
missing_yield_focal <- expected %>%
  dplyr::filter(!comparison_id %in% all_rows$row_id) %>%
  dplyr::select(study_id, practice_id, out_subpillar, out_subindicator, out_comparison_treatment)

nrow(expected)  # how many focal pairs you specified
nrow(missing_yield_focal)   # how many never found their Treatment
missing_yield_focal

rows <- fomd09_focal %>%
  filter(study_id == "JA_Thier_13_Integ_In", 
         out_subindicator == "Crop Yield",
         practice_id %in% c("C1","C3")) %>%
  select(practice_id, all_of(id_cols))

c <- rows %>% filter(practice_id == "C1") %>% select(-practice_id) %>% slice(1) %>% unlist()
t <- rows %>% filter(practice_id == "C3") %>% select(-practice_id) %>% slice(1) %>% unlist()

tibble(column = names(c), C = c, T = t) %>%
  filter(C != T | is.na(C) != is.na(T))

#-------------------------------------------------------------------------------------
#--- Pairing yield system function -----
#-------------------------------------------------------------------------------------
spec    <- pairing_spec_cols %>% dplyr::filter(subpillar == "Yield", branch == "system")
extra   <- unlist(spec$extra_cols)
id_cols <- c(pairing_base_cols, extra)

# restrict to the focal universe - same gate fun_pair_yield_system() uses
fomd09_focal <- fomd09.clean %>% dplyr::filter(is_focal_row(fomd09.clean))

# expected: every focal Control row's own match key (product-agnostic), before joining
expected <- fomd09_focal %>%
  dplyr::filter(grepl("C", practice_id)) %>%
  split_ct()
expected$comparison_id <- build_row_id(expected, c("out_comparison_treatment", setdiff(id_cols, "practice_id")))

# every focal row's own key, from the Treatment side (also product-agnostic)
all_rows <- fomd09_focal
all_rows$row_id <- build_row_id(all_rows, id_cols)

# every Control row paired against whichever Treatment row(s) share its product-agnostic
# key, then kept only where that's a genuine system case: T_product is multi-crop and
# contains the Control's own crop as one of its "..-joined tokens
candidates <- expected %>%
  dplyr::inner_join(
    all_rows %>% dplyr::select(row_id, T_product = product, T_practice_id = practice_id),
    by = c("comparison_id" = "row_id")
  ) %>%
  dplyr::filter(mapply(function(cp, tp) {
    !is.na(cp) && !is.na(tp) && grepl("\\.\\.", tp) && cp %in% strsplit(tp, "\\.\\.")[[1]]
  }, product, T_product))

# which of those genuine candidates actually made it into paired_yield_system's output?
found_ids <- paste0(paired_yield_system$C_practice_id, "-", paired_yield_system$T_practice_id, "-", paired_yield_system$study_id)

missing_yield_system <- candidates %>%
  dplyr::mutate(candidate_id = paste0(practice_id, "-", T_practice_id, "-", study_id)) %>%
  dplyr::filter(!candidate_id %in% found_ids) %>%
  dplyr::select(study_id, practice_id, T_practice_id, out_subindicator, product, T_product)

nrow(candidates)           # how many genuine system-yield candidates exist in the raw data
nrow(missing_yield_system) # how many never made it into paired_yield_system
missing_yield_system

#-------------------------------------------------------------------------------------
#--- Pairing yield partial ler function -----
#-------------------------------------------------------------------------------------
spec    <- pairing_spec_cols %>% dplyr::filter(subpillar == "Yield", branch == "partial_ler")
extra   <- unlist(spec$extra_cols)

exploded_all <- explode_ler_components(fomd09.clean)
id_cols <- c(pairing_base_cols, extra)

expected <- exploded_all %>%
  dplyr::filter(grepl("C", practice_id)) %>%
  split_ct()
expected$comparison_id <- build_row_id(expected, c("out_comparison_treatment", setdiff(id_cols, "practice_id")))

all_rows <- exploded_all
all_rows$row_id <- build_row_id(all_rows, id_cols)

missing_yield_pler <- expected %>%
  dplyr::filter(!comparison_id %in% all_rows$row_id) %>%
  dplyr::select(study_id, practice_id, out_subindicator, product, out_comparison_treatment)

nrow(expected)
nrow(missing_yield_pler)
missing_yield_pler

rows <- exploded_all %>%
  filter(study_id == "JA_Bhard_23_Studi_LR", practice_id %in% c("C3","T12")) %>%
  select(practice_id, out_comparison_treatment, all_of(id_cols)) %>%
  print(width = Inf)
c <- rows %>% filter(practice_id == "C3") %>% select(-practice_id) %>% slice(1) %>% unlist()
t <- rows %>% filter(practice_id == "T12") %>% select(-practice_id) %>% slice(1) %>% unlist()

tibble(column = names(c), C = c, T = t) %>%
  filter(C != T | is.na(C) != is.na(T))

#==========================================================
# Check for missing columns
#==========================================================
fomd10.cols
list(
  only_in_pairing_outputs = setdiff(names(paired_bio_context), fomd10.cols),   # produced by a branch, but not in the 10_ schema — will get silently dropped by select(any_of(fomd10.cols))
  only_in_fomd10_schema   = setdiff(fomd10.cols, names(paired_bio_context))    # expected by the schema, but no branch currently produces it — will end up entirely missing/empty in the final output
)

list(
  only_in_pairing_outputs = setdiff(names(paired_context), fomd10.cols),   # produced by a branch, but not in the 10_ schema — will get silently dropped by select(any_of(fomd10.cols))
  only_in_fomd10_schema   = setdiff(fomd10.cols, names(paired_context))    # expected by the schema, but no branch currently produces it — will end up entirely missing/empty in the final output
)

list(
  only_in_pairing_outputs = setdiff(names(paired_yield_focal), fomd10.cols),   # produced by a branch, but not in the 10_ schema — will get silently dropped by select(any_of(fomd10.cols))
  only_in_fomd10_schema   = setdiff(fomd10.cols, names(paired_yield_focal))    # expected by the schema, but no branch currently produces it — will end up entirely missing/empty in the final output
)

list(
  only_in_pairing_outputs = setdiff(names(paired_yield_pler), fomd10.cols),   # produced by a branch, but not in the 10_ schema — will get silently dropped by select(any_of(fomd10.cols))
  only_in_fomd10_schema   = setdiff(fomd10.cols, names(paired_yield_pler))    # expected by the schema, but no branch currently produces it — will end up entirely missing/empty in the final output
)


list(
  only_in_pairing_outputs = setdiff(names(paired_yield_ler), fomd10.cols),   # produced by a branch, but not in the 10_ schema — will get silently dropped by select(any_of(fomd10.cols))
  only_in_fomd10_schema   = setdiff(fomd10.cols, names(paired_yield_ler))    # expected by the schema, but no branch currently produces it — will end up entirely missing/empty in the final output
)

all_pairing_cols <- union(union(names(paired_context), names(paired_yield_focal)), names(paired_yield_pler))

col_presence <- tibble::tibble(
  column     = all_pairing_cols,
  in_context = all_pairing_cols %in% names(paired_context),
  in_focal   = all_pairing_cols %in% names(paired_yield_focal),
  in_pler    = all_pairing_cols %in% names(paired_yield_pler)
) %>%
  dplyr::filter(!(in_context & in_focal & in_pler))  # keep only columns NOT common to all three


#==========================================================
#--- Checking: any row from this source missing in fomd10.formated? -----------------
#==========================================================
# Built the same way fomd10.formated is, but WITHOUT the schema select(any_of(fomd10.cols))
# trim - C_practice_id/T_practice_id aren't part of the 10_ schema, so they'd already be
# gone by the time fomd10.formated exists.
all_paired <- dplyr::bind_rows(
  paired_bio_context,
  paired_context,
  paired_yield_focal,
  paired_yield_system,
  paired_yield_pler,
  paired_yield_ler
)
# Every (study_id, practice_id, out_subindicator) combo eligible for pairing (i.e. its
# out_subpillar is covered by at least one branch) should end up SOMEWHERE in the final
# output - either as the Control side (C_practice_id) or the Treatment side (T_practice_id)
# of some comparison. This catches rows that fell through every branch, not just one.
raw_ids <- fomd09.clean %>%
  #dplyr::filter(out_subpillar %in% c("Biodiversity","Economics","Efficiency","Physical","Yield")) %>%
  dplyr::distinct(study_id, practice_id, out_subindicator)

found_c <- all_paired %>% dplyr::distinct(study_id, practice_id = C_practice_id, out_subindicator)
found_t <- all_paired %>% dplyr::distinct(study_id, practice_id = T_practice_id, out_subindicator)
found   <- dplyr::bind_rows(found_c, found_t) %>% dplyr::distinct()

missing_from_fomd10 <- raw_ids %>%
  dplyr::anti_join(found, by = c("study_id","practice_id","out_subindicator"))

nrow(raw_ids)
nrow(missing_from_fomd10)
missing_from_fomd10

#==========================================================
# Combine paired files and unselect unnecesary columns
#==========================================================
fomd10.formated <- dplyr::bind_rows(
  paired_bio_context,
  paired_context,
  paired_yield_focal,
  paired_yield_system,
  paired_yield_pler,
  paired_yield_ler
) %>%
  group_by(study_id) %>%
  mutate(effect_size_id = paste0(metadata, "_", study_id, "_", dplyr::row_number())) %>%
  ungroup() %>%
  select(any_of(fomd10.cols))

skim(fomd10.formated)
sort(unique(fomd10.formated$out_domain))

#==========================================================
# Monoculture on the empty Treatment side
#==========================================================
# A sole-crop control is "Monoculture" in every diversification block, but a treatment
# is coded only in the block it tests (intercrop, crop_seq OR agrof). When the treatment
# has another of these blocks coded, copy the control's Monoculture value into its empty
# block, so that block shows no false contrast. (e.g. JA_Ayala_09, JA_Ferna_23)
emp    <- function(x) is.na(x) | x == ""
div    <- c("intercrop", "crop_seq", "agrof")
T_cols <- paste0("T_", div, "_subpractice")
T_orig <- fomd10.formated[T_cols]
for (p in div) {
  cc <- paste0("C_", p, "_subpractice"); tc <- paste0("T_", p, "_subpractice")
  other <- Reduce(`|`, lapply(setdiff(T_cols, tc), function(cn) !emp(T_orig[[cn]])))
  fill  <- grepl("Monoculture", fomd10.formated[[cc]]) & emp(fomd10.formated[[tc]]) & other
  fomd10.formated[[tc]][fill] <- fomd10.formated[[cc]][fill]
}


#==========================================================
# Write fomd10.formated
#==========================================================
readr::write_csv(
  fomd10.formated, 
  paste0(path.metadata.effectsize, "02.fomd10_formated/fomd10_formated_",metadata,".csv"))

