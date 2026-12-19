library(readxl)
library(dplyr)
library(tidyr)
library(stringr)
library(readr)
library(tibble)
library(purrr)

path.metadata<- "C:/Users/andreasanchez/OneDrive - CGIAR/Alliance-Agroecology Evidence Hub - General/Agroecology_Evidence_Hub/02.FOMD/01.metadata_harmonisation/02.metadata"
path.metadata.structure<- "C:/Users/andreasanchez/OneDrive - CGIAR/Alliance-Agroecology Evidence Hub - General/Agroecology_Evidence_Hub/02.FOMD/02.metadata_structure"
path.era<-"C:/Users/andreasanchez/OneDrive - CGIAR/Alliance-Agroecology Evidence Hub - General/ERA/data"
path.functions<-"C:/Users/andreasanchez/OneDrive - CGIAR/Alliance-Agroecology Evidence Hub - General/Agroecology_Evidence_Hub/02.FOMD/04.metadata_effectsize/fomd_fun"
path.metadata.effectsize<- "C:/Users/andreasanchez/OneDrive - CGIAR/Alliance-Agroecology Evidence Hub - General/Agroecology_Evidence_Hub/02.FOMD/04.metadata_effectsize"

list.files(path.era)

list.files(path.metadata)
list.files(path.metadata.structure)
list.files(paste0(path.metadata,"/02.selected"))
list.files(path.functions)

#==========================================================
# Read functions
#==========================================================
source(file.path(path.functions,"/fun_lookup_ontologies.R"))
source(file.path(path.functions,"/fun_load_data_ontologies.R"))
source(file.path(path.functions,"/fun_cleaning.R"))
source(file.path(path.functions,"/fun_cleaning_09_FOMD.R"))
source(file.path(path.functions,"/fun_lookup_commodities.R"))
source(file.path(path.functions, "/fun_fomd09_cleaning.R"))

#==========================================================
# Read datasets
#==========================================================
#---01_FOMD_ontologies
fomd01.outcomes<-fomd01.outcomes%>%
  filter(!is.na(subindicator) )

#---04_FOMD_screening 
## TO CHECK: NEED TO UPDATE THE LIST OF PAPERS FROM ERA IN SCREENING AND IN IDENTIFIED DATASETS!!
fomd04<-read_xlsx(file.path(path.metadata.structure,"04_FOMD_screening.xlsx"), sheet = "04_FOMD_screening")%>%
  filter(ss_id=="MD_Rosen_24_Effec_Sc")%>%
  filter(status =="I")
length(unique(fomd04$study_id))#1727
length(unique(fomd04$study_id_ss))#1809

#---ERA metadata short
#md.era.short <- read.csv(file.path(path.era, "ERA_data_short_v47.csv"))
#md.era.short <- read.csv(file.path(path.era, "ERA_data_short_v50.csv"))
#md.era.short <- read.csv(file.path(path.era, "ERA_data_short_v51.csv"))
#md.era.short <- read.csv(file.path(path.era, "ERA_data_short_v52.csv"))
md.era.short <- read.csv(file.path(path.era, "ERA_data_short_v53.csv"))


length(unique(md.era.short$study_id)) #1808 studies
length(unique(md.era.short$doi)) #1590
sort(unique(md.era.short$country)) #63

###########################
###################
#--- NA and empty strings count + percentage per column
n <- nrow(md.era.short)

na_empty_summary <- data.frame(
  na_count          = colSums(is.na(md.era.short)),
  empty_count       = colSums(md.era.short == "", na.rm = TRUE),
  total_missing     = colSums(is.na(md.era.short)) + colSums(md.era.short == "", na.rm = TRUE),
  total_missing_pct = round((colSums(is.na(md.era.short)) + colSums(md.era.short == "", na.rm = TRUE)) / n * 100, 2)
)

print(na_empty_summary)
#==============================================
#---- Cleaning the dataset ----
#==============================================
md.era.short.clean<-md.era.short%>%
  mutate(across(where(is.character), trimws))

#----------------------------------------------
#---bibliographic information----
#----------------------------------------------
md.era.short.clean<-md.era.short.clean%>%
  select(-title)%>%
  left_join(fomd04%>%
              select(study_id_ss, title),
            by=c("study_id"= "study_id_ss"))%>%
  mutate(year = case_when(
    study_id == "EO0027" ~ 2014L,
    study_id == "NJ0032" ~ 2018L,
    TRUE ~ year))%>%
  mutate(
    journal = case_when(
      study_id == "EO0057" ~ "Agriculture and Natural Resources",
      TRUE ~ journal),
    doi = case_when(
      study_id == "EO0057" ~ "agris.fao.org/agris-search/search.do?recordID=TH2016003270",
      TRUE ~ doi))

# Quick checks ----
md.era.short.clean %>%
  select(study_id, effect_size_id, authors, title, year, journal, doi) %>%
  readr::write_csv(file.path(Sys.getenv("USERPROFILE"), "Downloads/era", "md_era_short_clean_bibliographic.csv"))

length(unique(md.era.short.clean$study_id)) # 1810;1808 studies
length(unique(md.era.short.clean$effect_size_id))  #232209 rows #V50 191019 ROWS;V51:166297;v53 166223
length(unique(md.era.short.clean$authors))  #1347
length(unique(md.era.short.clean$title)) #980;988;993; 1718;1742
length(unique(md.era.short.clean$doi)) #1592; #1591;1589

#----------------------------------------------
#---location----
#----------------------------------------------
# Fix site_id
sort(unique(md.era.short.clean$site_id[md.era.short.clean$country==""])) #"Cedara Research Station"
sort(unique(md.era.short.clean$site_id[md.era.short.clean$site_type==""])) #10
sort(unique(md.era.short.clean$site_id[md.era.short.clean$site_admin==""])) #13

md.era.short.clean<-md.era.short.clean%>%
  mutate(
    country=case_when(
      site_id=="Cedara Research Station"~"South Africa",
      country=="DRC"~"Congo (Democratic Republic of the)",
      TRUE~country),
    
    site_id= case_when(
      site_id=="Nkwanta Agricultural Station of the Nkwanta South District"~"Nkwanta ARS",
      TRUE~site_id),
    
    site_type=case_when(
      site_type==""&
        site_id %in%c(
          "Animal Production Research Institute, Agriculture Research Center, Ministry of Agriculture, Dokki, Giza",
          "Cedara Research Station",                                                                                            
          "Makoholi Research Station",
          "Nkwanta ARS")~"Researcher Managed & Research Facility",
      TRUE~site_type),
    site_admin=case_when(site_admin=="Ghana"&site_id=="Council for Scientific Research - Manga Station"~"Facility",
                         TRUE~site_admin))

sort(unique(md.era.short.clean$site_id[md.era.short.clean$country==""])) #character(0)
sort(unique(md.era.short.clean$site_id[md.era.short.clean$site_type==""])) #6
sort(unique(md.era.short.clean$site_id[md.era.short.clean$site_admin==""])) #13
sort(unique(md.era.short.clean$site_id[md.era.short.clean$site_latitude==""])) #11
sort(unique(md.era.short.clean$site_id[md.era.short.clean$site_longitude==""])) #11
sort(unique(md.era.short.clean$site_id[md.era.short.clean$site_buffer==""]))
sort(unique(md.era.short.clean$site_admin))

# Add missing location-related rows based on site_id
md.era.short.clean <- md.era.short.clean %>%
  left_join(fomd01.sites%>%
              select(site_id = Site.Id, 
                     country,
                     site_admin=Site.Admin,
                     site_latitude,
                     site_longitude, 
                     site_buffer) %>%
              filter(!is.na(site_id), !is.na(country)) %>%
              distinct(site_id, country,site_admin,site_latitude, site_longitude, site_buffer),
            by = "site_id", suffix = c("", "_lookup")) %>%
  mutate(site_admin = if_else(site_admin=="", site_admin_lookup, site_admin),
         site_latitude = if_else(site_latitude=="", as.character(site_latitude_lookup), site_latitude),
         site_longitude = if_else(site_longitude=="", as.character(site_longitude_lookup), site_longitude),
         site_buffer = if_else(site_buffer=="", as.character(site_buffer_lookup), site_buffer)
         
) %>%
  select(-country_lookup,-site_admin_lookup,-site_latitude_lookup)

md.era.short.clean <- md.era.short.clean %>%
  mutate(
    site_id=case_when(
      study_id=="AN0118"&site_id=="Issue: Multiple matches on Site.ID"~"Mchinji..Msakambewa, Dowa..Salima",
      TRUE ~ site_id),
    
    site_type= case_when(
      study_id == "CJ0126" & site_id == "B N1..B N2..B N3..B N4..B N5..B N6..B N7..B N8..B N9" ~
        paste(rep("Farmer Managed", 9), collapse = ".."),
      study_id == "CJ0126" & site_id == "BS W1..BS W2..BS W3..BS W4..BS W5..BS W6..BS W7..BS W8..BS W9" ~
        paste(rep("Farmer Managed", 9), collapse = ".."),
      study_id == "CJ0126" & site_id == "BS W1..BS W2..BS W3..BS W4..BS W5..BS W6..BS W7..BS W8..BS W9..B N1..B N2..B N3..B N4..B N5..B N6..B N7..B N8..B N9" ~
        paste(rep("Farmer Managed", 18), collapse = ".."),
      
      study_id == "NN0411" & site_id == "Mareko..Mito" ~ "Farmer Managed..Farmer Managed",
      study_id == "NN0499" & site_id == "South Achefer" ~"Researcher Managed & On-farm",
      study_id=="AN0118"&site_id=="Mchinji..Msakambewa, Dowa..Salima"~"Farm..Farm..Farm",
      
      study_id=="EM1044"~"Researcher Managed & Research Facility",
      TRUE ~ site_type),
    
    site_admin= case_when(
      study_id == "CJ0126" & site_id == "B N1..B N2..B N3..B N4..B N5..B N6..B N7..B N8..B N9" ~
        paste(rep("Region", 9), collapse = ".."),
      study_id == "CJ0126" & site_id == "BS W1..BS W2..BS W3..BS W4..BS W5..BS W6..BS W7..BS W8..BS W9" ~
        paste(rep("Region", 9), collapse = ".."),
      study_id == "CJ0126" & site_id == "BS W1..BS W2..BS W3..BS W4..BS W5..BS W6..BS W7..BS W8..BS W9..B N1..B N2..B N3..B N4..B N5..B N6..B N7..B N8..B N9" ~
        paste(rep("Region", 18), collapse = ".."),
      study_id == "NN0411" & site_id == "Mareko..Mito" ~ "District..District",
      study_id == "NN0499" & site_id == "South Achefer" ~"District",
      study_id=="AN0118"&site_id=="Mchinji..Msakambewa, Dowa..Salima"~"District..District..District",
      study_id=="EO0147"&site_id=="Ilala Agricultural Research Institute"~"Facility",
      study_id=="EM1044"~"Facility",
      TRUE ~ site_admin),
    
    site_agg= case_when(
      study_id == "CJ0126" & site_id == "B N1..B N2..B N3..B N4..B N5..B N6..B N7..B N8..B N9" ~
        paste(rep("Yes", 9), collapse = ".."),
      study_id == "CJ0126" & site_id == "BS W1..BS W2..BS W3..BS W4..BS W5..BS W6..BS W7..BS W8..BS W9" ~
        paste(rep("Yes", 9), collapse = ".."),
      study_id == "CJ0126" & site_id == "BS W1..BS W2..BS W3..BS W4..BS W5..BS W6..BS W7..BS W8..BS W9..B N1..B N2..B N3..B N4..B N5..B N6..B N7..B N8..B N9" ~
        paste(rep("Yes", 18), collapse = ".."),
      study_id == "NN0411" & site_id == "Mareko..Mito" ~ "No..No",
      study_id == "NN0499" & site_id == "South Achefer" ~"No",
      study_id=="AN0118"&site_id=="Mchinji..Msakambewa, Dowa..Salima"~"No..No..No",
      study_id=="EO0147"&site_id=="Ilala Agricultural Research Institute"~"No",
      study_id=="EM1044"~"No",
      study_id=="JO0204"~"No",
      study_id=="HK0157"~"No",
      study_id=="LM0108"~"No",
      study_id=="LM0117.1"~"No",
      
      study_id== "NJ0025" & site_id=="Makoholi Research Station"~"No",
      TRUE ~ site_agg),
    
    
    site_latitude = case_when(
      study_id == "CJ0126" & site_id == "B N1..B N2..B N3..B N4..B N5..B N6..B N7..B N8..B N9" ~
        paste(rep("0.675", 9), collapse = ".."),
      study_id == "CJ0126" & site_id == "BS W1..BS W2..BS W3..BS W4..BS W5..BS W6..BS W7..BS W8..BS W9" ~
        paste(rep("0.520", 9), collapse = ".."),
      study_id == "CJ0126" & site_id == "BS W1..BS W2..BS W3..BS W4..BS W5..BS W6..BS W7..BS W8..BS W9..B N1..B N2..B N3..B N4..B N5..B N6..B N7..B N8..B N9" ~
        paste(rep("0.595", 18), collapse = ".."),
      study_id == "NN0411" & site_id == "Mareko..Mito" ~ "7.64316..7.67968",
      study_id == "NN0499" & site_id == "South Achefer" ~ "11.5",
      study_id=="AN0118"&site_id=="Mchinji..Msakambewa, Dowa..Salima"~"-13.795697..-13.55..-13.76",
      study_id=="EM1044"~"31.25",
      study_id == "EO0003" & site_id == "Kisumu" ~ "-0.0843",
      
      TRUE ~ site_latitude
    ),
    site_longitude = case_when(
      study_id == "CJ0126" & site_id == "B N1..B N2..B N3..B N4..B N5..B N6..B N7..B N8..B N9" ~
        paste(rep("34.355", 9), collapse = ".."),
      study_id == "CJ0126" & site_id == "BS W1..BS W2..BS W3..BS W4..BS W5..BS W6..BS W7..BS W8..BS W9" ~
        paste(rep("34.470", 9), collapse = ".."),
      study_id == "CJ0126" & site_id == "BS W1..BS W2..BS W3..BS W4..BS W5..BS W6..BS W7..BS W8..BS W9..B N1..B N2..B N3..B N4..B N5..B N6..B N7..B N8..B N9" ~
        paste(rep("34.415", 18), collapse = ".."),
      study_id == "NN0411" & site_id == "Mareko..Mito" ~ "38.35349..38.36045",
      study_id == "NN0499" & site_id == "South Achefer" ~ "36.85",
      study_id=="AN0118"&site_id=="Mchinji..Msakambewa, Dowa..Salima"~"32.892422..33.9..34.47",
      study_id=="EM1044"~"31.75",
      study_id == "EO0003" & site_id == "Kisumu" ~ "34.6922",

      TRUE ~ site_longitude
    ),
    site_buffer = case_when(
      study_id == "CJ0126" & site_id %in% c(
        "B N1..B N2..B N3..B N4..B N5..B N6..B N7..B N8..B N9",
        "BS W1..BS W2..BS W3..BS W4..BS W5..BS W6..BS W7..BS W8..BS W9"
      ) ~ paste(rep("100", 9), collapse = ".."),
      study_id == "CJ0126" & site_id == "BS W1..BS W2..BS W3..BS W4..BS W5..BS W6..BS W7..BS W8..BS W9..B N1..B N2..B N3..B N4..B N5..B N6..B N7..B N8..B N9" ~
        paste(rep("100", 18), collapse = ".."),
      study_id == "NN0411" & site_id == "Mareko..Mito" ~ "5000..4500",
      study_id == "NN0499" & site_id == "South Achefer" ~ "5000",
      study_id=="AN0118"&site_id=="Mchinji..Msakambewa, Dowa..Salima"~"100..100..100",
      study_id=="EM1044"~"1000",
      
      TRUE ~ site_buffer))%>%
  
  #Remove (I checked the study and these rows do not correspond with the information provided by table 6)
  filter(!(study_id=="AN0027"&
           site_id=="NRC, Dokki, Cairo..Cairo University, Agricultural Experimental Station"))

sort(unique(md.era.short.clean$study_id[is.na(md.era.short.clean$site_latitude)])) #character(0)

sort(unique(md.era.short.clean$study_id[is.na(md.era.short.clean$site_admin)])) #character(0)
sort(unique(md.era.short.clean$site_id[is.na(md.era.short.clean$site_latitude)])) #character(0)
sort(unique(md.era.short.clean$site_id[is.na(md.era.short.clean$site_longitude)]))#character(0)
sort(unique(md.era.short.clean$site_id[is.na(md.era.short.clean$site_buffer)])) #554
sort(unique(md.era.short.clean$site_id[md.era.short.clean$site_type==""]))
sort(unique(md.era.short.clean$study_id[md.era.short.clean$site_agg==""]))
sort(unique(md.era.short.clean$site_id[md.era.short.clean$site_latitude==""]))

md.era.short.clean <- md.era.short.clean %>%
  mutate(
    site_buffer = case_when(
      (site_buffer == "" | is.na(site_buffer)) & grepl("B[0-9]+", site_key) ~
        str_extract(site_key, "(?<=B)[0-9]+"),
      TRUE ~ site_buffer
    )
  )

md.era.short.clean <- md.era.short.clean%>%
  mutate(site_type = case_when(
    site_type == "" ~ sapply(site_id, function(x) {
      n <- length(stringr::str_split(x, fixed(".."))[[1]])
      paste(rep("Unspecified", n), collapse = "..")
    }),
    TRUE ~ site_type))%>%
  
  mutate(site_agg = case_when(
    site_agg == "" ~ sapply(site_id, function(x) {
      n <- length(stringr::str_split(x, fixed(".."))[[1]])
      paste(rep("Unspecified", n), collapse = "..")
    }),
    TRUE ~ site_agg))%>%
  
  mutate(site_admin = case_when(
    site_admin == ""|is.na(site_admin) ~ sapply(site_id, function(x) {
      n <- length(stringr::str_split(x, fixed(".."))[[1]])
      paste(rep("Unspecified", n), collapse = "..")
    }),
    TRUE ~ site_admin))%>%
  
  mutate(site_latlong_type = case_when(
    site_latlong_type == ""|is.na(site_latlong_type) ~ sapply(site_id, function(x) {
      n <- length(stringr::str_split(x, fixed(".."))[[1]])
      paste(rep("Missing", n), collapse = "..")
    }),
    TRUE ~ site_latlong_type))%>%
  
  mutate(site_latitude = case_when(
    site_latitude == ""|is.na(site_latitude) ~ sapply(site_id, function(x) {
      n <- length(stringr::str_split(x, fixed(".."))[[1]])
      paste(rep("Unspecified", n), collapse = "..")
    }),
    TRUE ~ site_latitude))%>%
  
  mutate(site_longitude = case_when(
    site_longitude == "" |is.na(site_longitude)~ sapply(site_id, function(x) {
      n <- length(stringr::str_split(x, fixed(".."))[[1]])
      paste(rep("Unspecified", n), collapse = "..")
    }),
    TRUE ~ site_longitude))%>%
  
  mutate(site_buffer = case_when(
    site_buffer == "" |is.na(site_buffer) ~ sapply(site_id, function(x) {
      n <- length(stringr::str_split(x, fixed(".."))[[1]])
      paste(rep("Unspecified", n), collapse = "..")
    }),
    TRUE ~ site_buffer))%>%
  mutate(
    site_latitude  = gsub("\\s*\\.\\.\\s*", "..", site_latitude),
    site_longitude = gsub("\\s*\\.\\.\\s*", "..", site_longitude)
  )

# Quick checks
sort(unique(md.era.short.clean$site_id[md.era.short.clean$site_type==""])) #character(0)
sort(unique(md.era.short.clean$site_id[md.era.short.clean$site_agg==""])) #character(0)
sort(unique(md.era.short.clean$site_id[is.na(md.era.short.clean$country)])) #character(0)
sort(unique(md.era.short.clean$site_id[md.era.short.clean$country=="Missing"])) #character(0)
sort(unique(md.era.short.clean$site_id[md.era.short.clean$country=="Unspecified"]))
sort(unique(md.era.short.clean$country)) #61 countries
sort(unique(md.era.short.clean$site_type))
sort(unique(md.era.short.clean$site_id))
sort(unique(md.era.short.clean$site_admin))
sort(unique(md.era.short.clean$site_agg))
sort(unique(md.era.short.clean$site_latlong_type))
sort(unique(md.era.short.clean$site_latitude))
sort(unique(md.era.short.clean$site_longitude))
sort(unique(md.era.short.clean$site_buffer))
sort(unique(md.era.short.clean$site_key))

md.era.short.clean <- md.era.short.clean %>%
  mutate(site_buffer = gsub("\\bNA\\b", "Unspecified", site_buffer))%>%
  rowwise() %>%
  mutate(
    site_key = {
      lat  <- strsplit(as.character(site_latitude),  "\\.\\.")[[1]]
      long <- strsplit(as.character(site_longitude), "\\.\\.")[[1]]
      b    <- strsplit(as.character(site_buffer),    "\\.\\.")[[1]]
      
      n <- max(length(lat), length(long), length(b))
      
      pad <- function(x, n) { length(x) <- n; x }
      lat  <- pad(lat, n)
      long <- pad(long, n)
      b    <- pad(b, n)
      
      vals <- mapply(function(la, lo, bu) {
        if (all(is.na(c(la, lo)))) return(NA_character_)
        paste0(
          ifelse(is.na(lo) | lo == "" | lo == "Missing", "NA", trimws(lo)), " ",
          ifelse(is.na(la) | la == "" | la == "Missing", "NA", trimws(la)),
          ifelse(is.na(bu) | bu == "" | bu == "Missing", " BUnspecified", paste0(" B", trimws(bu)))
        )
      }, lat, long, b)
      
      paste0(na.omit(vals), collapse = "..")
    }
  ) %>%
  ungroup()

site_cols <- c("country",  "site_type", "site_id", "site_admin",
               "site_agg", "site_latlong_type", "site_latitude", "site_longitude",
               "site_buffer", "site_key")

# Create T_ and C_ versions, keeping originals
md.era.short.clean <- md.era.short.clean %>%
  mutate(across(all_of(site_cols), ~ .x, .names = "T_{.col}")) %>%
  mutate(across(all_of(site_cols), ~ .x, .names = "C_{.col}"))

site_lookup_type <- c(
  "KNUST, Kumasi" = "Researcher Managed & Research Facility",
  "Yawkwei" = "Farmer Managed",
  "Juaso" = "Farmer Managed",
  "Nkwanta" = "Farmer Managed"
)
site_lookup_admin <- c(
  "KNUST, Kumasi" = "Facility",
  "Yawkwei" = "Village",
  "Juaso" = "Village",
  "Nkwanta" = "Village"
)
site_lookup_buffer <- c(
  "KNUST, Kumasi" = "1000",
  "Yawkwei" = "3000",
  "Juaso" = "3000",
  "Nkwanta" = "3000"
)

fix_js0309_field <- function(site_id_str, lookup) {
  sites <- str_split(site_id_str, fixed(".."))[[1]]
  paste(lookup[sites], collapse = "..")
}

md.era.short.clean <- md.era.short.clean %>%
  rowwise() %>%
  mutate(
    C_site_type   = if_else(study_id == "JS0309", fix_js0309_field(C_site_id, site_lookup_type), C_site_type),
    C_site_admin  = if_else(study_id == "JS0309", fix_js0309_field(C_site_id, site_lookup_admin), C_site_admin),
    C_site_buffer = if_else(study_id == "JS0309", fix_js0309_field(C_site_id, site_lookup_buffer), C_site_buffer),
    T_site_type   = if_else(study_id == "JS0309", fix_js0309_field(T_site_id, site_lookup_type), T_site_type),
    T_site_admin  = if_else(study_id == "JS0309", fix_js0309_field(T_site_id, site_lookup_admin), T_site_admin),
    T_site_buffer = if_else(study_id == "JS0309", fix_js0309_field(T_site_id, site_lookup_buffer), T_site_buffer)
  ) %>%
  ungroup()

repeat_to_match_site_id <- function(df, prefix) {
  site_id_col <- paste0(prefix, "_site_id")
  cols_to_fix <- paste0(prefix, c("_country", "_site_type", "_site_admin", "_site_agg",
                                  "_site_latlong_type", "_site_latitude", "_site_longitude", "_site_buffer"))
  df %>%
    rowwise() %>%
    mutate(across(all_of(cols_to_fix), function(val) {
      n_sites <- length(str_split(.data[[site_id_col]], fixed(".."))[[1]])
      n_val   <- length(str_split(val, fixed(".."))[[1]])
      if (n_val == 1 && n_sites > 1) {
        paste(rep(val, n_sites), collapse = "..")
      } else {
        val
      }
    })) %>%
    ungroup()
}

md.era.short.clean <- md.era.short.clean %>%
  repeat_to_match_site_id("C") %>%
  repeat_to_match_site_id("T")

fill_buffer_by_group <- function(df, group_cols, col) {
  df %>%
    group_by(across(all_of(group_cols))) %>%
    mutate(
      "{col}" := {
        vals <- .data[[col]]
        is_placeholder <- grepl("^(Unspecified)(\\.\\.Unspecified)*$", vals)
        real_vals <- unique(vals[!is_placeholder])
        if (length(real_vals) == 1) {
          ifelse(is_placeholder, real_vals, vals)
        } else {
          vals
        }
      }
    ) %>%
    ungroup()
}

md.era.short.clean <- md.era.short.clean %>%
  fill_buffer_by_group(c("study_id", "C_site_latitude", "C_site_longitude"), "C_site_buffer") %>%
  fill_buffer_by_group(c("study_id", "T_site_latitude", "T_site_longitude"), "T_site_buffer")


## Fix all the studies that analysed capsicum
cols_site_admin<-c("C_site_admin",	"T_site_admin")
cols_site_type<-c("C_site_type","T_site_type")
cols_site_buffer<-c("C_site_buffer","T_site_buffer")
col_site_latlong_type<-c("C_site_latlong_type","T_site_latlong_type")

md.era.short.clean <- md.era.short.clean %>%
  mutate(across(all_of(cols_site_type),
                ~ case_when(
                  study_id=="AG0005"&C_site_type=="Farm"~"Farmer Managed",
                  study_id=="AG0005"&C_site_type=="Farm..Farm..Farm"~"Farmer Managed..Farmer Managed..Farmer Managed",
                  
                  study_id=="AG0010"~"Researcher Managed & Research Facility",
                  
                  study_id=="AG0034"& C_site_type=="Unspecified"~"Researcher Managed & Research Facility",
                  study_id=="AG0034"& C_site_type=="Unspecified..Unspecified..Unspecified..Unspecified"~"Researcher Managed & Research Facility..Researcher Managed & Research Facility..Researcher Managed & Research Facility..Researcher Managed & Research Facility",
                  
                  study_id=="AG0051"&C_site_id=="Karama"~"Researcher Managed & Research Facility",
                  
                  study_id=="AN0014"~"Farmer Managed",
                  
                  study_id=="AN0067"& C_site_type=="Farm..Farm..Farm..Farm..Farm..Farm..Farm..Farm..Farm"~"Farmer Managed..Farmer Managed..Farmer Managed..Farmer Managed..Farmer Managed..Farmer Managed..Farmer Managed..Farmer Managed..Farmer Managed",
                  study_id=="AN0067"& C_site_type=="Farm..Farm..Farm..Farm..Farm..Farm..Farm..Farm..Farm..Farm"~"Farmer Managed..Farmer Managed..Farmer Managed..Farmer Managed..Farmer Managed..Farmer Managed..Farmer Managed..Farmer Managed..Farmer Managed..Farmer Managed",
                  
                  study_id=="EO0146"~"Farmer Managed",
                  
                  study_id=="DK0007"~"Farmer Managed",
                  
                  
                  study_id=="LM0018"~"Researcher Managed & Research Facility",
                  
                  study_id=="LM0047"~"Researcher Managed & Research Facility",
                  
                  study_id%in%c("NN0109.2", "NN0109.1","NN0320")~"Researcher Managed & Research Facility",
                  
                  C_site_type == "Unspecified" & 
                    study_id %in% c("AG0052","HK0037","LM0047","LM0103",
                                    "NN0137.2","NN0165","NN0230",
                                    "NN0276.2","JO0085") ~ "Researcher Managed & Research Facility",
                  .default = .x)))%>%
  
  mutate(across(all_of(cols_site_admin),
                ~ case_when(
                  study_id=="AG0005"&C_site_admin=="Unspecified"~"Field",
                  study_id=="AG0005"&C_site_admin=="Unspecified..Unspecified..Unspecified"~"Field..Field..Field",
                    
                  study_id=="AG0010"~"State",
                  
                  study_id== "AG0034"&C_site_admin=="Unspecified"~"Sub-County",
                  study_id== "AG0034"&C_site_admin=="Unspecified..Unspecified..Facility..Unspecified"~"Sub-County..Sub-County..Facility..Sub-County",
                  
                  study_id=="AG0051"&C_site_id=="Karama"~"Field",
                  
                  study_id=="AN0014"~"Municipality",
                  
                  study_id=="AN0067"&C_site_admin=="Unspecified..Unspecified..Unspecified..Unspecified..Unspecified..Unspecified..Unspecified..Unspecified..Unspecified"~"County..County..County..County..County..County..County..County..County",
                  study_id=="AN0067"&C_site_admin=="Unspecified..Unspecified..Unspecified..Unspecified..Unspecified..Unspecified..Unspecified..Unspecified..Unspecified..Unspecified"~"County..County..County..County..County..County..County..County..County..County",
                  
                  study_id=="EO0146"~"District",
                  
                  study_id=="JO0005"&C_site_id=="Linthipe"~"District",
                  study_id=="JO0005"&C_site_id=="Chitedze ARS (LT CA Trial)..Linthipe"~"Facility..District",
                  
                  study_id%in%c("LM0047","LM0018","NN0109.2", "NN0109.1","NN0320",
                                "LM0103","NN0165")~"Station",
                  
                  study_id=="NN0469"~"Region",
                  
                  study_id== "NN0514.2"~"Farm..Farm",
                  
                  study_id=="NN0517"~"District",
                  study_id=="JO0085"~"Municipality",
                  
                  study_id=="DK0007"~"Region",
                  
                  study_id=="LM0265"&C_site_id=="Moi TTC"~"Village",
                  
                  study_id=="NN0512"&C_site_id=="Zengeza"~"Village",
                  
                  
                  .default = .x)))%>%
  
  mutate(across(all_of(col_site_latlong_type),
                ~ case_when(
                  study_id=="AG0005"&C_site_latlong_type=="Missing"~"Unspecified",
                  study_id=="AG0005"&C_site_latlong_type=="Missing..Missing..Missing"~"Unspecified..Unspecified..Unspecified",
                  
                  study_id=="AG0010"&C_site_latlong_type=="Missing"~"Unspecified",
                  
                  study_id== "AG0034"&C_site_latlong_type=="Missing"~"Original",
                  study_id== "AG0034"&C_site_latlong_type=="Missing..Missing..Missing..Missing"~"Original..Original..Original..Original",
                  
                  study_id=="AG0051"&C_site_id=="Karama"~"Unspecified",
                  
                  study_id=="AN0014"~"Original",
                  
                  study_id=="AN0067"&C_site_latlong_type=="Missing..Missing..Missing..Missing..Missing..Missing..Missing..Missing..Missing"~"Original..Original..Original..Original..Original..Original..Original..Original..Original",
                  study_id=="AN0067"&C_site_latlong_type=="Missing..Missing..Missing..Missing..Missing..Missing..Missing..Missing..Missing..Missing"~"Original..Original..Original..Original..Original..Original..Original..Original..Original..Original",
                  

                  study_id=="EO0146"~"Middle point",
                  
                  study_id=="JO0005"&C_site_id=="Chitedze ARS (LT CA Trial)"~"Original",
                  study_id=="JO0005"&C_site_id=="Linthipe"~"Unspecified",
                  study_id=="JO0005"&C_site_id=="Chitedze ARS (LT CA Trial)..Linthipe"~"Original..Unspecified",
                  
                  study_id%in%c("DK0007","LM0018","LM0103", "LM0265",
                                "NN0109.2", "NN0109.1","NN0320")~"Unspecified",
                  
                  study_id=="NN0469"~"Original",
                  study_id=="NN0512"~"Original",
                  
                  study_id== "NN0514.2"~"Original..Original",
                  
                  study_id=="NN0514.1"&C_site_latlong_type=="Missing"~"Original",
                  study_id=="NN0514.1"&C_site_latlong_type=="Missing..Missing"~"Original..Original",
                  
                  study_id=="NN0517"~"Original",
                  
                  study_id%in%c("AC0058","AC0077.1","AC0077.2","AC0077.3","AN0020","CJ0005",
                                "JO0085")~"Original",
                  
                  study_id=="HK0342"~"Unspecified..Unspecified",
                  
                  study_id== "JO0002"~"Middle point",
                  study_id== "NM0001"~"Unspecified",
                  study_id== "NN0446"~"Middle point",
                  study_id=="NN0461"~"Middle point",
                  study_id== "NN0499"~"Middle point",
                  study_id=="NN0509"&C_site_latlong_type=="Missing"~"Middle point",
                  study_id=="NN0509"&C_site_latlong_type=="Missing..Missing..Missing"~"Middle point..Middle point..Middle point",
                  

                  .default = .x)))%>%
  
  
  
  mutate(across(all_of(cols_site_buffer),
                ~ case_when(
                  study_id=="AG0010"~"66000",
                  study_id=="AC0058"~"4200",
                  study_id%in%c("AC0077.1","AC0077.2","AC0077.3")~"34400",
                  study_id== "AN0020"~"200",
                  study_id=="CJ0005"~"3950",
                  study_id=="HK0342"~"16700..22000",
                  study_id== "JO0002"&C_site_id=="Mender-49, Bambasi"~"3000",
                  study_id== "JO0002"&C_site_id=="Amba-2, Assosa"~"50500",
                  study_id== "NM0001"~"3000",
                  study_id== "NN0446"~"17500",
                  study_id=="NN0461"~"15000",
                  study_id== "NN0499"&C_site_id=="Jabitahnan-Burrie-Womberma"~"5000",
                  
                  study_id=="NN0509"&C_site_buffer=="Unspecified"~"5000",
                  study_id=="NN0509"&C_site_buffer=="Unspecified..Unspecified..Unspecified"~"5000..5000..5000",
                  
                  study_id=="NN0514.1"&C_site_latlong_type=="Original..Original"~"5000..5000",
                  
                  
                  
                  .default = .x)))%>%
  
  mutate(across(all_of(c("C_site_latitude","T_site_latitude")),
                ~ case_when(

                  study_id== "NN0446"~"8.0107",
                  .default = .x)))%>%
  
  mutate(across(all_of(c("C_site_longitude","T_site_longitude")),
                ~ case_when(
                  study_id=="AC0058"~"37.4678",
                  study_id== "NN0446"~"38.4209",
                  
                  .default = .x)))%>%
                
  mutate(across(all_of(c("C_site_id","T_site_id")),
                ~ case_when(
                  study_id=="AG0051"&C_site_id=="Karama"~"Karama Research Station of the Rwanda Agriculture Board (RAB)",
                  study_id=="JO0085"&C_site_id=="IAPAR, Londrina"~"Londrina",
                  
                   .default = .x)))%>%
  mutate(across(all_of(c("C_site_key","T_site_key")),
                ~ case_when(
                  study_id=="AC0058"~"37.4678 11.295 B4200",
                  study_id%in%c("AC0077.1","AC0077.2","AC0077.3")~"31.591 -1.358 B34400",
                  study_id== "AN0020"~"6.942577 6.1256 B200",
                  study_id=="CJ0005"~"37.6625 7.19167 B3950",
                  study_id=="HK0342"~"32.6227 0.8172 B16700..32.8749 0.97971 B22000",
                  study_id== "JO0002"&C_site_id=="Mender-49, Bambasi"~"34.7331 9.75433 B3000",
                  study_id== "JO0002"&C_site_id=="Amba-2, Assosa"~"34.5334 10.0269 B50500",
                  study_id== "NM0001"~"35.34167 -0.175 B3000",
                  study_id== "NN0446"~"38.4209 8.0107 B17500",
                  study_id=="NN0461"~"35.52947 6.279135 B15000",
                  study_id== "NN0499"&C_site_id=="Jabitahnan-Burrie-Womberma"~"36.98333 10.66667 B5000",
                  study_id=="NN0509"&C_site_buffer=="5000"~"29.128959 -3.366045 B5000",
                  study_id=="NN0509"&C_site_buffer=="5000..5000..5000"~"29.128959 -3.366045 B5000..29.128959 -3.366045 B5000..29.128959 -3.366045 B5000",
                  
                  study_id=="NN0514.1"&C_site_latlong_type=="Original..Original"~"0.010038 12.504328 B5000..-4.75 10.6 B5000",
                  
                  .default = .x)))
  
  
  
  
# Quick checks----
md.era.short.clean %>%
  select(study_id, effect_size_id, authors,title,
C_country,C_site_id,C_site_type,C_site_admin,C_site_agg,C_site_latlong_type,
         C_site_latitude,C_site_longitude,C_site_buffer,C_site_key,T_country,T_site_id,
         T_site_type,T_site_admin,T_site_agg,T_site_latlong_type,T_site_latitude,
         T_site_longitude,T_site_buffer,T_site_key) %>%
  readr::write_csv(file.path(Sys.getenv("USERPROFILE"), "Downloads/era", "md_era_short_clean_location.csv"))

length(unique(md.era.short.clean$T_site_key))  #1875
length(unique(md.era.short.clean$C_site_key))  #1875
sort(unique(md.era.short.clean$country)) #61
sort(unique(md.era.short.clean$site_type))
sort(unique(md.era.short.clean$site_id))
sort(unique(md.era.short.clean$site_admin))
sort(unique(md.era.short.clean$site_agg))
sort(unique(md.era.short.clean$site_latlong_type))
sort(unique(md.era.short.clean$site_latitude))
sort(unique(md.era.short.clean$site_longitude))
sort(unique(md.era.short.clean$site_buffer))
sort(unique(md.era.short.clean$site_key))

#----------------------------------------------
#---experiment_details----
#----------------------------------------------
md.era.short.clean <- apply_replace_in_cols( 
  md.era.short.clean, cols = c("exp_design"),
  pattern = "Unspecifified|Unspesified", replacement = "Unspecified", fixed = FALSE)

experiment_cols <- c("exp_plot_size",  "exp_field_size")

# Create T_ and C_ versions, keeping originals
md.era.short.clean <- md.era.short.clean%>% 
  mutate(across(all_of(experiment_cols), ~ .x, .names = "T_{.col}")) %>%
  mutate(across(all_of(experiment_cols), ~ .x, .names = "C_{.col}"))

# Quick checks
md.era.short.clean %>%
  select(study_id, effect_size_id, exp_design,
         C_exp_plot_size,T_exp_plot_size,C_exp_field_size,
         T_exp_field_size,exp_duration) %>%
  readr::write_csv(file.path(Sys.getenv("USERPROFILE"), "Downloads/era", "md_era_short_clean_experiment_details.csv"))

sort(unique(md.era.short.clean$exp_design))
sort(unique(md.era.short.clean$T_exp_plot_size))
sort(unique(md.era.short.clean$exp_field_size)) #does not exist in ERA
sort(unique(md.era.short.clean$exp_duration))

#----------------------------------------------
#---experiment_time----
#----------------------------------------------
## TO CHECK: see what to do here, this can differ from T and C
md.era.short.clean$time_year_start <- gsub("...", "..", md.era.short.clean$time_year_start, fixed = TRUE)
md.era.short.clean$time_season <- gsub("...", "..", md.era.short.clean$time_season, fixed = TRUE)
md.era.short.clean <- apply_replace_in_cols(md.era.short.clean, cols = c("time_season"),pattern = ",", replacement = "..")

md.era.short.clean <- md.era.short.clean %>%
  mutate(
    time_year_end = if_else(
      is.na(time_year_end) | as.character(time_year_end) == "NA",
      "Unspecified",
      as.character(time_year_end)
    ),
    time_year_start = if_else(
      (time_year_start == "" | is.na(time_year_start)) & time_year_end == "Unspecified",
      "Unspecified",
      as.character(time_year_start)
    )
  )

# Quick checks
md.era.short.clean %>%
  select(study_id, effect_size_id,
         time_raw,time_year_start,time_year_end,time_season) %>%
  readr::write_csv(file.path(Sys.getenv("USERPROFILE"), "Downloads/era", "md_era_short_clean_experiment_time.csv"))

sort(unique(md.era.short.clean$time_raw)) #does not exist in ERA
sort(unique(md.era.short.clean$time_year_start))
sort(unique(md.era.short.clean$time_year_end))
sort(unique(md.era.short.clean$time_season))

#----------------------------------------------
#---practice----
#----------------------------------------------
md.era.short.clean %>%
  select(study_id, effect_size_id, 
         C_subpractice_description_raw,T_subpractice_description_raw,
         C_system_type,T_system_type) %>%
  readr::write_csv(file.path(Sys.getenv("USERPROFILE"), "Downloads/era", "md_era_short_clean_practice.csv"))

sort(unique(md.era.short.clean$C_subpractice_description_raw))
sort(unique(md.era.short.clean$T_subpractice_description_raw))

sort(unique(md.era.short.clean$C_system_type))
sort(unique(md.era.short.clean$T_system_type))

#----------------------------------------------
#---commodity_crop_tree ----
#----------------------------------------------
# --- Rename crop_tree columns
names(md.era.short.clean) <- gsub("^C_plant_", "C_crop_tree_", names(md.era.short.clean))
names(md.era.short.clean) <- gsub("^T_plant_", "T_crop_tree_", names(md.era.short.clean))

md.era.short.clean <- md.era.short.clean %>%
  mutate(
    C_crop_tree_diversity = case_when(
      study_id == "AG0116" ~ str_replace(C_crop_tree_diversity, fixed("Lemon & Lime"), "Lemon"),
      TRUE ~ C_crop_tree_diversity),
    T_crop_tree_diversity = case_when(
      study_id == "AG0116" ~ str_replace(T_crop_tree_diversity, fixed("Lemon & Lime"), "Lemon"),
      TRUE ~ T_crop_tree_diversity))%>%
  mutate(
    C_crop_tree_variety = case_when(
      study_id == "AG0116" ~ str_replace(C_crop_tree_variety, fixed("Lemon & Lime"), "Lemon"),
      study_id == "JS0204" ~ str_replace(C_crop_tree_variety, fixed("Pepper(NA)"), "Black Pepper(NA)"),
      TRUE ~ C_crop_tree_variety),
    T_crop_tree_variety = case_when(
      study_id == "AG0116" ~ str_replace(T_crop_tree_variety, fixed("Lemon & Lime"), "Lemon"),
      study_id == "JS0204" ~ str_replace(T_crop_tree_variety, fixed("Pepper(NA)"), "Black Pepper(NA)"),
      
      TRUE ~ T_crop_tree_variety))

# Apply all fixes to any set of columns
crop_tree_cols <- c("C_crop_tree_diversity", "T_crop_tree_diversity",
                    "C_crop_tree_variety","T_crop_tree_variety",
                    "C_crop_tree_density","T_crop_tree_density")

md.era.short.clean <- md.era.short.clean %>%
  mutate(across(all_of(crop_tree_cols), ~ apply_crop_fixes(., crop_name_fixes)))

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = crop_tree_cols,
  pattern = "Ficus vallis choudae choudae",replacement =  "Ficus vallis choudae") 

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = crop_tree_cols,
  pattern = "Cashew Nut",replacement =  "Cashew")

md.era.short.clean[c("C_crop_tree_density", "T_crop_tree_density")] <- lapply(
  md.era.short.clean[c("C_crop_tree_density", "T_crop_tree_density")],
  function(x) gsub("(?<![\\w.])NA(?![\\w.])", "Unspecified(Unspecified)", x, perl = TRUE)
)

### Remove extra * from C_crop_trees_variety and T_crop_trees_variety
md.era.short.clean <- md.era.short.clean%>%
  mutate(
    # Replace ANY sequence of 1 or more * with exactly **
    C_crop_tree_variety = gsub("\\*+", "**", C_crop_tree_variety),
    C_crop_tree_variety = gsub("\\$+", "**", C_crop_tree_variety),
    C_crop_tree_variety = gsub("\\(\\s*NA\\s*\\)", "(Unspecified)", C_crop_tree_variety, ignore.case = TRUE),
    
    T_crop_tree_variety = gsub("\\*+", "**", T_crop_tree_variety),
    T_crop_tree_variety = gsub("\\$+", "**", T_crop_tree_variety),
    T_crop_tree_variety = gsub("\\(\\s*NA\\s*\\)", "(Unspecified)", T_crop_tree_variety, ignore.case = TRUE),
    
    C_crop_tree_density= case_when(C_crop_tree_diversity!=""&C_crop_tree_density==""~ "Unspecified(Unspecified)",TRUE~C_crop_tree_density),
    T_crop_tree_density= case_when(T_crop_tree_diversity!=""&T_crop_tree_density==""~ "Unspecified(Unspecified)",TRUE~T_crop_tree_density)
  )

add_unspecified_variety <- function(diversity_str) {
  if (is.na(diversity_str) || diversity_str == "") return(diversity_str)
  
  chars <- strsplit(diversity_str, "")[[1]]
  depth <- 0
  result <- character(0)
  buffer <- ""
  
  for (ch in chars) {
    if (ch == "(") depth <- depth + 1
    if (ch == ")") depth <- depth - 1
    
    if (ch %in% c("-", "/") && depth == 0) {
      result <- c(result, paste0(buffer, "(Unspecified)"), ch)
      buffer <- ""
    } else {
      buffer <- paste0(buffer, ch)
    }
  }
  result <- c(result, paste0(buffer, "(Unspecified)"))
  paste0(result, collapse = "")
}

md.era.short.clean <- md.era.short.clean %>%
  mutate(
    C_crop_tree_variety = if_else(
      C_crop_tree_variety == "" & C_crop_tree_diversity != "",
      sapply(C_crop_tree_diversity, add_unspecified_variety),
      C_crop_tree_variety
    ),
    T_crop_tree_variety = if_else(
      T_crop_tree_variety == "" & T_crop_tree_diversity != "",
      sapply(T_crop_tree_diversity, add_unspecified_variety),
      T_crop_tree_variety
    )
  )

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_crop_tree_variety","T_crop_tree_variety"),
  pattern = "Arabica(Unspecified)",replacement =  "Arabica(Arabica)") 

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_crop_tree_variety","T_crop_tree_variety"),
  pattern = "Arabica(",replacement =  "Coffee arabica(") 

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_crop_tree_diversity","T_crop_tree_diversity"),
  pattern = "Arabica",replacement =  "Coffee arabica")

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_crop_tree_variety","T_crop_tree_variety"),
  pattern = "Robusta(Unspecified)",replacement =  "Robusta(Robusta)") 

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_crop_tree_variety","T_crop_tree_variety"),
  pattern = "Robusta(",replacement =  "Coffee robusta(") 

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_crop_tree_diversity","T_crop_tree_diversity"),
  pattern = "Robusta",replacement =  "Coffee robusta")

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean, cols = crop_tree_cols,
  pattern = "Gliricida sepium", replacement = "Gliricidia sepium")

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean, cols = crop_tree_cols,
  pattern = "Glyricidia sepium", replacement = "Gliricidia sepium")

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean, cols = crop_tree_cols,
  pattern = "Gliricidia sp", replacement = "Gliricidia sp.")

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean, cols = crop_tree_cols,
  pattern = "Gliricidia sp..", replacement = "Gliricidia sp.")

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean, cols = crop_tree_cols,
  pattern = "Tarenna sp", replacement = "Tarenna sp.")

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean, cols = crop_tree_cols,
  pattern = "Tarenna sp..", replacement = "Tarenna sp.")

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean, cols = crop_tree_cols,
  pattern = "Patula Pine", replacement = "Pinus patula")

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean, cols = crop_tree_cols,
  pattern = "Ruzigrass", replacement = "Ruzi grass")

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean, cols = crop_tree_cols,
  pattern = "Ryegrass sp", replacement = "Ryegrass sp.")

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean, cols = crop_tree_cols,
  pattern = "Ryegrass Sp.", replacement = "Ryegrass sp.")


md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean, cols = crop_tree_cols,
  pattern = "Shea Nut", replacement = "Sheanut")

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_crop_tree_variety", "T_crop_tree_variety"),
  pattern = "“Quincho” [(974 × 196)-HT′-387 (RIL355)]",
  replacement = "Quincho (974 x 196) HT 387 (RIL355)")


#Combine crop_tree_diversity + crop_tree_density columns separated by "/" or "-"
md.era.short.clean <- md.era.short.clean%>%
  mutate(
    C_crop_tree_density=mapply(create_density_crop,C_crop_tree_diversity,C_crop_tree_density),
    T_crop_tree_density=mapply(create_density_crop,T_crop_tree_diversity,T_crop_tree_density)
  )

md.era.short.clean <- md.era.short.clean %>%
  mutate(
    C_crop_tree_variety= if_else(study_id == "CJ0095", "Maize(Sanzal Sima**115d)", C_crop_tree_variety),
    T_crop_tree_variety= if_else(study_id == "CJ0095", "Maize(Sanzal Sima**115d)", T_crop_tree_variety),
    C_varietal_crop_variety = if_else(study_id == "CJ0095", "Maize(Sanzal Sima**115d)", C_varietal_crop_variety),
    T_varietal_crop_variety = if_else(study_id == "CJ0095", "Maize(Sanzal Sima**115d)", T_varietal_crop_variety),
    C_varietal_crop_subpractice= if_else(study_id == "CJ0095", "Open pollinated variety..Drought Tolerance", C_varietal_crop_subpractice),
    T_varietal_crop_subpractice= if_else(study_id == "CJ0095", "Open pollinated variety..Drought Tolerance", T_varietal_crop_subpractice),
    C_varietal_crop_trait=if_else(study_id == "CJ0095", "", C_varietal_crop_trait),
    C_varietal_crop_type=if_else(study_id == "CJ0095", "", C_varietal_crop_type),
    
    C_crop_tree_variety= if_else(study_id == "JO0178", "Maize(Barka)", C_crop_tree_variety),
    C_varietal_crop_variety = if_else(study_id == "JO0178", "Maize(Barka)", C_varietal_crop_variety),
    T_varietal_crop_variety = if_else(study_id == "JO0178", "Maize(Barka)", T_varietal_crop_variety),
    C_varietal_crop_subpractice= if_else(study_id == "JO0178", "Improved Variety (Trait Unknown)", C_varietal_crop_subpractice),
    C_varietal_crop_type=if_else(study_id == "JO0178", "Hybrid", C_varietal_crop_type)
    
    )

## Quick checks----
md.era.short.clean %>%
  select(study_id, effect_size_id, 
         C_crop_tree_diversity,C_crop_tree_variety,C_crop_tree_density,
         T_crop_tree_diversity,T_crop_tree_variety,T_crop_tree_density
  ) %>%
  readr::write_csv(file.path(Sys.getenv("USERPROFILE"), "Downloads/era", "md_era_short_clean_commodity_crop_tree.csv"))

sort(unique(md.era.short.clean$C_crop_tree_diversity))
sort(unique(md.era.short.clean$T_crop_tree_diversity))

# List of missing crops from 01_product_new to pass to Lolita
unique_crops_diversity <- rbind(
  data.frame(crop_tree_diversity = md.era.short.clean %>%
               filter(C_crop_tree_diversity != "") %>%
               pull(C_crop_tree_diversity) %>%
               str_split("[/\\-]") %>%
               unlist() %>%
               str_trim()),
  data.frame(crop_tree_diversity = md.era.short.clean %>%
               filter(T_crop_tree_diversity != "") %>%
               pull(T_crop_tree_diversity) %>%
               str_split("[/\\-]") %>%
               unlist() %>%
               str_trim())) %>%
  distinct(crop_tree_diversity) %>%
  arrange(crop_tree_diversity)%>%
  left_join(fomd01.crops.trees,
            
            by="crop_tree_diversity")%>%
  filter(is.na(FAO.Food.Group)) 

length(unique(unique_crops_diversity$crop_tree_diversity)) #70-v41: 57; v45: 34;v46: 16; V47:5

unique_crops_variety <- data.frame(
  crop_tree_diversity = unique(c(
    extract_variety_names(md.era.short.clean$C_crop_tree_variety),
    extract_variety_names(md.era.short.clean$T_crop_tree_variety)
  ))) %>%
  arrange(crop_tree_diversity)%>%
  left_join(fomd01.crops.trees,
            by="crop_tree_diversity")%>%
  filter(is.na(FAO.Food.Group)) 
length(unique(unique_crops_variety$crop_tree_diversity))#v45: 63, v46:41, V47: 5

sort(unique(md.era.short.clean$C_crop_tree_density))
sort(unique(md.era.short.clean$T_crop_tree_density))

unique_crops_density <- data.frame(
  crop_tree_diversity = unique(c(
    extract_crop_names(md.era.short.clean$C_crop_tree_density),
    extract_crop_names(md.era.short.clean$T_crop_tree_density)))) %>%
  arrange(crop_tree_diversity)%>%
  left_join(fomd01.crops.trees,
            by="crop_tree_diversity")%>%
  filter(is.na(FAO.Food.Group)) 
length(unique(unique_crops_density$crop_tree_diversity)) #v45: 36; v46:22; v47: 4

#----------------------------------------------
#---commodity_animal----
#----------------------------------------------
md.era.short.clean <- md.era.short.clean%>%
  mutate(
    C_animal_diversity = gsub("\\*+", "-", C_animal_diversity),
    T_animal_diversity = gsub("\\*+", "-", T_animal_diversity),
    C_animal_breed = gsub("\\*+", "**", C_animal_breed),
    T_animal_breed = gsub("\\*+", "**", T_animal_breed))

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,cols = c("C_animal_diversity","T_animal_diversity"),
  pattern = "Gliricidia sepium",replacement =  "") 

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,cols = c("C_animal_diversity","T_animal_diversity"),
  pattern = "Gliricidia sp.",replacement =  "") 

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,cols = c("C_animal_diversity","T_animal_diversity"),
  pattern = "Durum Wheat-Wheat",replacement =  "")

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,cols = c("C_animal_diversity","T_animal_diversity"),
  pattern = "Grevillea robusta",replacement =  "")

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,cols = c("C_animal_diversity","T_animal_diversity"),
  pattern = "Zucchini",replacement =  "")

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,cols = c("C_animal_diversity","T_animal_diversity"),
  pattern = "Seed",replacement =  "")

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,cols = c("C_animal_diversity","T_animal_diversity"),
  pattern = "Unknown Plant",replacement =  "")

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,cols = c("C_animal_diversity","T_animal_diversity"),
  pattern = "Jute mallow",replacement =  "")

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,cols = c("C_animal_breed","T_animal_breed"),
  pattern = "Jute mallow(Sao Jose)",replacement =  "")

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_animal_breed", "T_animal_breed"),
  pattern = "NA(Large White)",
  replacement = "Pig(Large White)")

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_animal_breed", "T_animal_breed"),
  pattern = "NA(West African Dwarf)",
  replacement = "Goat(West African Dwarf)")

md.era.short.clean <- md.era.short.clean %>%
  mutate(
    C_animal_breed = if_else(
      C_animal_breed == "" & C_animal_diversity != "",
      sapply(C_animal_diversity, add_unspecified_variety),
      C_animal_breed
    ),
    T_animal_breed = if_else(
      T_animal_breed == "" & T_animal_diversity != "",
      sapply(T_animal_diversity, add_unspecified_variety),
      T_animal_breed
    )
  )



# Quick checks-----
md.era.short.clean %>%
  select(study_id, effect_size_id, 
         C_animal_diversity,C_animal_breed,C_animal_density,
         T_animal_diversity,T_animal_breed,T_animal_density) %>%
  readr::write_csv(file.path(Sys.getenv("USERPROFILE"), "Downloads/era", "md_era_short_clean_commodity_animal.csv"))

sort(unique(md.era.short.clean$C_animal_diversity))
sort(unique(md.era.short.clean$T_animal_diversity))

sort(unique(md.era.short.clean$C_animal_breed))
sort(unique(md.era.short.clean$T_animal_breed))

sort(unique(md.era.short.clean$C_animal_density)) # TO CHECK: Missing from ERA
sort(unique(md.era.short.clean$T_animal_density)) # TO CHECK: Missing from ERA

#----------------------------------------------
#---practice2----
#----------------------------------------------
md.era.short.clean <- md.era.short.clean %>%
  mutate(
    C_system_type = case_when(
      C_animal_diversity != "" & C_crop_tree_diversity == "" ~ "Grassland",
      C_crop_tree_diversity != "" ~ "Cropland",
      TRUE ~ "NA"
    ),
    T_system_type = case_when(
      T_animal_diversity != "" & T_crop_tree_diversity == "" ~ "Grassland",
      T_crop_tree_diversity != "" ~ "Cropland",
      TRUE ~ "NA"
    )
  )

# Quick checks-----
md.era.short.clean %>%
  select(study_id, effect_size_id, 
         C_subpractice_description_raw,T_subpractice_description_raw,
         C_system_type,T_system_type,
         C_crop_tree_diversity,C_animal_diversity,
         T_crop_tree_diversity,T_animal_diversity,
         C_product_simple,	C_econ_inputs,	T_product_component,	T_product
         ) %>%
  readr::write_csv(file.path(Sys.getenv("USERPROFILE"), "Downloads/era", "md_era_short_clean_practice.csv"))

#----------------------------------------------
#---improved_crop_varieties_practice---- 
#----------------------------------------------
## TO CHECK:  CHECK WHEN C SHOULD BE T ---------------
md.era.short.clean <- md.era.short.clean%>%
  mutate(
    C_varietal_crop_variety = gsub("\\*+", "**", C_varietal_crop_variety),
    C_varietal_crop_variety = gsub("\\$+", "**", C_varietal_crop_variety),
    T_varietal_crop_variety = gsub("\\*+", "**", T_varietal_crop_variety),
    T_varietal_crop_variety = gsub("\\$+", "**", T_varietal_crop_variety),
    
    C_varietal_crop_subpractice = gsub("\\*+", "..", C_varietal_crop_subpractice),
    C_varietal_crop_subpractice = gsub("\\$+", "..", C_varietal_crop_subpractice),
    T_varietal_crop_subpractice = gsub("\\*+", "..", T_varietal_crop_subpractice),
    T_varietal_crop_subpractice = gsub("\\$+", "..", T_varietal_crop_subpractice),
    
    C_varietal_crop_type = gsub("\\*+", "..", C_varietal_crop_type),
    C_varietal_crop_type = gsub("\\$+", "..", C_varietal_crop_type),
    T_varietal_crop_type = gsub("\\*+", "..", T_varietal_crop_type),
    T_varietal_crop_type = gsub("\\$+", "..", T_varietal_crop_type),
    
    C_varietal_crop_trait = gsub("\\*+", "..", C_varietal_crop_trait),
    C_varietal_crop_trait = gsub("\\$+", "..", C_varietal_crop_trait),
    T_varietal_crop_trait = gsub("\\*+", "..", T_varietal_crop_trait),
    T_varietal_crop_trait = gsub("\\$+", "..", T_varietal_crop_trait)
  )

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_varietal_crop_subpractice","T_varietal_crop_subpractice"),
  pattern = "Other Improved Variety (Traits Known)",replacement =  "Improved Variety (Traits Known)") 

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_varietal_crop_subpractice","T_varietal_crop_subpractice"),
  pattern = "Unspecified",replacement =  "Unspecified Variety") 

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_varietal_crop_subpractice","T_varietal_crop_subpractice"),
  pattern = "Unspecified Variety Variety",replacement =  "Unspecified Variety") 

md.era.short.clean <- md.era.short.clean %>%
mutate(
  C_varietal_crop_name = case_when(
    study_id == "JS0204" ~ str_replace(C_varietal_crop_name, fixed("Pepper"), "Black Pepper"),
    TRUE ~ C_varietal_crop_name),
  T_varietal_crop_name = case_when(
    study_id == "JS0204" ~ str_replace(T_varietal_crop_name, fixed("Pepper"), "Black Pepper"),
    
    TRUE ~ T_varietal_crop_name))

## Fix all the studies that analysed capsicum
cols_capsicum<-c("C_crop_tree_diversity",	"C_crop_tree_variety",
                 "T_crop_tree_diversity",	"T_crop_tree_variety",
                 "C_varietal_crop_name",	"C_varietal_crop_variety",
                 "T_varietal_crop_name",	"T_varietal_crop_variety")
md.era.short.clean <- md.era.short.clean %>%
  mutate(across(all_of(cols_capsicum),
                ~ case_when(
                  study_id %in% c("CJ0151","AC0173") ~ str_replace_all(.x, regex("\\bchili\\b", ignore_case = TRUE), "Hot Pepper"),
                  study_id %in% c("EO0019","EO0011") ~ str_replace_all(.x, regex("\\bpepper\\b", ignore_case = TRUE), "Hot Pepper"),
                  study_id%in% c("CJ0186")~ str_replace_all(.x, regex("\\bpepper\\b", ignore_case = TRUE), "Capsicum"),
                  study_id%in% c("DK0136")~ str_replace_all(.x, regex("\\bpepper\\b", ignore_case = TRUE), "Pepper"),
                  
                  study_id == "JO0106" ~ .x |>
                    str_replace_all(regex("(?<!chili )\\bpepper\\b", ignore_case = TRUE), "Chili Pepper") |>
                    str_replace_all(fixed("Chili Pepper(Unspecified)", ignore_case = TRUE), "Chili Pepper(Cayenne)"),
                  
                  study_id =="AC0137"~ str_replace_all(.x, regex("\\bcapsicum\\b", ignore_case = TRUE), "Bell pepper"),
                  study_id =="CJ0190"~ str_replace_all(.x, regex("\\bcapsicum\\b", ignore_case = TRUE), "Pepper"),
                  
                  study_id == "AG0116"~ str_replace_all(.x, regex("\\bpepper\\b", ignore_case = TRUE), "Bell pepper"),
                  
                  study_id == "JO0140" ~ .x |>
                    str_replace_all(regex("\\bcapsicum\\b", ignore_case = TRUE), "Bell pepper") |>
                    str_replace_all(regex("(?<!bell )\\bpepper\\b", ignore_case = TRUE), "Bell pepper"),
                  .default = .x)))


md.era.short.clean <- md.era.short.clean %>%
  mutate(
    T_varietal_crop_subpractice_raw=case_when(study_id=="DK0011"~"NHAe-47-4",TRUE~T_varietal_crop_subpractice_raw),
    T_varietal_crop_variety=case_when(study_id=="DK0011"~"Okra(NHAe-47-4)",TRUE~T_varietal_crop_variety),
    T_varietal_crop_subpractice=case_when(study_id=="DK0011"~"Improved Variety (Trait Unknown)",TRUE~T_varietal_crop_subpractice),
    T_varietal_crop_type=case_when(study_id=="DK0011"~"Cultivar",TRUE~T_varietal_crop_type))

# Quick checks-----
md.era.short.clean %>%
  select(study_id, effect_size_id, 
         "C_crop_tree_diversity",	"C_crop_tree_variety",
         "T_crop_tree_diversity",	"T_crop_tree_variety",
         C_varietal_crop_subpractice_raw,C_varietal_crop_variety,
         C_varietal_crop_subpractice,C_varietal_crop_type,C_varietal_crop_trait,
         T_varietal_crop_subpractice_raw,T_varietal_crop_variety,
         T_varietal_crop_subpractice,T_varietal_crop_type,T_varietal_crop_trait,
         C_crop_tree_diversity, T_crop_tree_diversity,
         C_product_simple,	C_econ_inputs,	T_product_component,	T_product
  ) %>%
  readr::write_csv(file.path(Sys.getenv("USERPROFILE"), "Downloads/era", "md_era_short_clean_crop_varietal_practice.csv"))

sort(unique(md.era.short.clean$C_varietal_crop_subpractice_raw))
sort(unique(md.era.short.clean$T_varietal_crop_subpractice_raw))

sort(unique(md.era.short.clean$C_varietal_crop_variety))
sort(unique(md.era.short.clean$T_varietal_crop_variety))

sort(unique(md.era.short.clean$C_varietal_crop_subpractice))
sort(unique(md.era.short.clean$T_varietal_crop_subpractice))

sort(unique(md.era.short.clean$C_varietal_crop_type))
sort(unique(md.era.short.clean$T_varietal_crop_type))

sort(unique(md.era.short.clean$C_varietal_crop_trait))
sort(unique(md.era.short.clean$T_varietal_crop_trait))

#----------------------------------------------
#---improved_animal_breed_practice---- 
#----------------------------------------------
## TO CHECK:  CHECK WHEN C SHOULD BE T ---------------
md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,cols = c("C_varietal_animal_breed","T_varietal_animal_breed"),
  pattern = "*",replacement =  "**")

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,cols = c("C_varietal_animal_subpractice","T_varietal_animal_subpractice",
                               "C_varietal_animal_type","T_varietal_animal_type"),
  pattern = "*",replacement =  "..")

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,cols = c("C_varietal_animal_subpractice","T_varietal_animal_subpractice",
                              "C_varietal_animal_type","T_varietal_animal_type"),
  pattern = "Unspecified",replacement =  "Unspecified Breed")

# LM0128 (Mohlapo 2009): both experiments used Ross 308
md.era.short.clean <- md.era.short.clean %>%
  mutate(
    across(c(C_animal_breed, T_animal_breed, C_varietal_animal_breed, T_varietal_animal_breed),
           ~ if_else(study_id == "LM0128", "Chicken(Ross 308)", .x)),
    across(c(C_varietal_animal_subpractice_raw, T_varietal_animal_subpractice_raw),
           ~ if_else(study_id == "LM0128", "Ross 308", .x)),
    across(c(C_varietal_animal_subpractice, T_varietal_animal_subpractice),
           ~ if_else(study_id == "LM0128", "Improved Breeds", .x)),
    across(c(C_varietal_animal_type, T_varietal_animal_type),
           ~ if_else(study_id == "LM0128", "Improved Breeds", .x)))

# LM0129 (Pieterse 2000)
md.era.short.clean <- md.era.short.clean %>%
  mutate(
    across(c(C_animal_breed, T_animal_breed, C_varietal_animal_breed, T_varietal_animal_breed),
           ~ if_else(study_id == "LM0129", "Pigs(Unspecified Crossbreed)", .x)),
    across(c(C_varietal_animal_subpractice_raw, T_varietal_animal_subpractice_raw),
           ~ if_else(study_id == "LM0129", "Pigs(Unspecified Crossbreed)", .x)),
    
    across(c(C_varietal_animal_subpractice, T_varietal_animal_subpractice),
           ~ if_else(study_id == "LM0129", "Hybridization or Cross Breeding", .x)))

# DK0047 (Asizua 2017)": AXF arm is Ankole x Holstein Friesian cross breed
md.era.short.clean <- md.era.short.clean %>%
  mutate(
    across(c(T_animal_breed, T_varietal_animal_breed,T_varietal_animal_subpractice_raw),
           ~ if_else(study_id == "DK0047"&T_animal_breed=="Cattle(Unspecified)", "Cattle(Ankole**Holstein Friesian cross breed)", .x)),
    across(c(T_varietal_animal_subpractice),
           ~ if_else(study_id == "DK0047"&T_animal_breed=="Cattle(Ankole**Holstein Friesian cross breed)", "Hybridization or Cross Breeding", .x)))


# Quick checks ----
md.era.short.clean %>%
  select(study_id, effect_size_id, 
         C_varietal_animal_subpractice_raw,C_varietal_animal_breed,
         C_varietal_animal_subpractice,C_varietal_animal_type,## TO CHECK: THIS COLUMN IS MISSING C_varietal_animal_trait,
         T_varietal_animal_subpractice_raw,T_varietal_animal_breed,
         T_varietal_animal_subpractice,T_varietal_animal_type, ## TO CHECK: THIS COLUMN IS MISSINGT_varietal_animal_trait,
         C_animal_diversity,T_animal_diversity,
         C_product_simple,	C_econ_inputs,	T_product_component,	T_product
  ) %>%
  readr::write_csv(file.path(Sys.getenv("USERPROFILE"), "Downloads/era", "md_era_short_clean_animal_varietal_practice.csv"))

sort(unique(md.era.short.clean$C_varietal_animal_subpractice_raw))
sort(unique(md.era.short.clean$T_varietal_animal_subpractice_raw))

sort(unique(md.era.short.clean$C_varietal_animal_breed))
sort(unique(md.era.short.clean$T_varietal_animal_breed))

sort(unique(md.era.short.clean$C_varietal_animal_subpractice))
sort(unique(md.era.short.clean$T_varietal_animal_subpractice))

sort(unique(md.era.short.clean$C_varietal_animal_type))
sort(unique(md.era.short.clean$T_varietal_animal_type))

sort(unique(md.era.short.clean$C_varietal_animal_trait)) ## TO CHECK: COLUMN MISSING
sort(unique(md.era.short.clean$T_varietal_animal_trait)) ## TO CHECK: COLUMN MISSING

#----------------------------------------------
#---soil_management_practice---- 
#----------------------------------------------
md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_tillage_subpractice", "T_tillage_subpractice"),
  pattern = "...",replacement =  "..") 

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_tillage_method", "T_tillage_method",
           "C_tillage_method_other","T_tillage_method_other",
           "C_tillage_frequency","T_tillage_frequency"),
  pattern = "; ",replacement =  "..") 

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_tillage_method", "T_tillage_method"),
  pattern = " ..",replacement =  "..") 

md.era.short.clean <-md.era.short.clean%>%
  mutate(C_tillage_subpractice=case_when(
    C_tillage_method== "Disc Plough..Harrow"&C_tillage_subpractice=="" ~ "Conventional Tillage",
    TRUE~C_tillage_subpractice))%>%
  mutate(T_tillage_subpractice=case_when(
    T_tillage_method== "Disc Plough..Harrow"&T_tillage_subpractice=="" ~ "Conventional Tillage",
    TRUE~T_tillage_subpractice))

#Remove irrelevant comparisons, I checked
md.era.short.clean <-md.era.short.clean%>%
  filter(!(study_id=="NJ0060"&
             C_subpractice_description_raw==  "No fert"&
             T_subpractice_description_raw%in%c("Rip line seeding",
                                                "Planting basins")))%>%
  filter(!(study_id=="NJ0060"&
             C_subpractice_description_raw==  "Conv tillage"&
             T_subpractice_description_raw%in%c("High rate fert",
                                                "Low rate fert",
                                                "Medium rate fert" )))
  
#Improve errors in practice for study_id=="NJ0057"
md.era.short.clean <-md.era.short.clean%>%
  mutate(
    C_tillage_subpractice=case_when(study_id=="NJ0057"~"Conventional Tillage",TRUE~C_tillage_subpractice),
    
    T_tillage_subpractice=case_when(
      study_id=="NJ0057"&grepl("RP", T_subpractice_description_raw, ignore.case = TRUE)~"Reduced or Minimum Tillage",
      study_id=="NJ0057"&grepl("Flat cultivated land", T_subpractice_description_raw, ignore.case = TRUE)~"Conventional Tillage",
      TRUE~T_tillage_subpractice))%>%
  mutate(
    C_fert_subpractice=case_when(
      study_id=="NJ0057"& C_subpractice_description_raw=="Flat cultivated land- No Fertlizer"~"No Fertilizers Applied",
      TRUE~C_fert_subpractice),
    T_fert_subpractice=case_when(
      study_id=="NJ0057"& T_subpractice_description_raw%in%c("RP- No Fertlizer","TR- No Fertlizer")~"No Fertilizers Applied",
      TRUE~T_fert_subpractice)
    )%>%
  mutate(
    C_watharv_subpractice=case_when(study_id=="NJ0057"~"No Water Harvesting",TRUE~C_watharv_subpractice),
    
    T_watharv_subpractice=case_when(
      study_id=="NJ0057"&grepl("RP", T_subpractice_description_raw, ignore.case = TRUE)~"Ripping",
      study_id=="NJ0057"&grepl("Flat cultivated land", T_subpractice_description_raw, ignore.case = TRUE)~"No Water Harvesting",
      TRUE~T_watharv_subpractice))


md.era.short.clean <-md.era.short.clean%>%
  mutate(
    T_tillage_subpractice=case_when(
      study_id=="DK0030"&
        T_subpractice_description_raw%in%c("UU+15P","UU+30P","UU+45P",'UU+OP',
                                           "UM+15P","UM+30P","UM+45P","UM+OP")~"No or Zero Tillage",
      TRUE~T_tillage_subpractice),
    
    T_tillage_method=case_when(
      study_id=="DK0030"&
        T_subpractice_description_raw%in%c("UU+15P","UU+30P","UU+45P",'UU+OP',
                                           "UM+15P","UM+30P","UM+45P","UM+OP")~"",
      TRUE~T_tillage_method))%>%
  mutate(
    C_fert_subpractice=case_when(
      study_id=="DK0030"~"No Fertilizers Applied",
      TRUE~C_fert_subpractice),
    T_fert_subpractice=case_when(
      study_id=="DK0030"& T_subpractice_description_raw%in%c("UU+OP","TU+OP","UM+OP")~"No Fertilizers Applied",
      TRUE~T_fert_subpractice))
  
md.era.short.clean <-md.era.short.clean%>%
  mutate(
    T_tillage_subpractice=case_when(study_id=="EO0103"~"Conventional Tillage",TRUE~T_tillage_subpractice),
    C_fert_subpractice=case_when(study_id=="EO0103"~"No Fertilizers Applied",TRUE~C_fert_subpractice),
    
    T_fert_subpractice=case_when(study_id=="EO0103"&
                                   T_fert_subpractice_raw=="No Fertilizer Based On MT.Out"~"No Fertilizers Applied",
                                 TRUE~T_fert_subpractice))


#Keep only the relevant comparisons for study_id=="NJ0058"
nj0058_keep <- c("Rainfed Season 1 vs Irrigation Season 1",
                 "Rainfed Season 2 vs Irrigation Season 2",
                 "No fertiliser vs Fertiliser",
                 "Hand hoeing vs Strip tillage",
                 "Hand hoeing vs Discing")

md.era.short.clean <- md.era.short.clean %>%
  filter(!(study_id == "NJ0058" &
             !paste(C_subpractice_description_raw, "vs", T_subpractice_description_raw) %in% nj0058_keep))

md.era.short.clean %>%
  filter(study_id == "NJ0058") %>%
  count(C_subpractice_description_raw, T_subpractice_description_raw)
  
md.era.short.clean <-md.era.short.clean%>%
  mutate(
    C_tillage_subpractice=case_when(
      study_id=="NJ0072"&
        T_tillage_subpractice=="Conventional Tillage"~"No or Zero Tillage",
      TRUE~C_tillage_subpractice))


md.era.short.clean <-md.era.short.clean%>%
  mutate(
    T_tillage_subpractice=case_when(
      study_id=="DK0067"&
        T_subpractice_description_raw=="TR"~"Conventional Tillage",
      TRUE~T_tillage_subpractice))

md.era.short.clean <-md.era.short.clean%>%
  filter(!(study_id=="NJ0010"&
             C_subpractice_description_raw==  "PM 0"&
             T_subpractice_description_raw%in%c("MR","MM","P+H","P+2H")))%>%
  filter(!(study_id=="NJ0010"&
             C_subpractice_description_raw==  "MC"&
             T_subpractice_description_raw%in%c("PM 2.5","PM 10","PM 5.0","PM 7.5")))

md.era.short.clean <-md.era.short.clean%>%
  mutate(
    C_tillage_subpractice=case_when(study_id=="NJ0123"~"Conventional Tillage",TRUE~C_tillage_subpractice),
    T_tillage_subpractice=case_when(study_id=="NJ0123"~"Conventional Tillage",TRUE~T_tillage_subpractice),
    C_fert_subpractice=case_when(study_id=="NJ0123"~"No Fertilizers Applied",TRUE~C_fert_subpractice),
    
    T_fert_subpractice=case_when(study_id=="NJ0123"&
                                   T_subpractice_description_raw%in%
                                   c("HI-TR tillage- 0 Fert/Biochar","LI-TR tillage- 0 Fert/Biochar")~"No Fertilizers Applied",
                                 TRUE~T_fert_subpractice),
    
    C_watharv_subpractice=case_when(study_id=="NJ0123"~"No Water Harvesting",TRUE~C_watharv_subpractice),
    
    T_watharv_subpractice=case_when(
      study_id=="NJ0123"&grepl("Flat tillage", T_subpractice_description_raw, ignore.case = TRUE)~"No Water Harvesting",
      study_id=="NJ0123"&grepl("TR tillage", T_subpractice_description_raw, ignore.case = TRUE)~"Tied Ridges",
      TRUE~T_watharv_subpractice))

md.era.short.clean <-md.era.short.clean%>%
  mutate(
    C_tillage_subpractice=case_when(study_id=="JS0278"~"",TRUE~C_tillage_subpractice),
    T_tillage_subpractice=case_when(study_id=="JS0278"~"",TRUE~T_tillage_subpractice),
    C_fert_subpractice=case_when(study_id=="JS0278"~"No Fertilizers Applied",TRUE~C_fert_subpractice),
    T_fert_subpractice=case_when(study_id=="JS0278"~"Inorganic Fertilizer",TRUE~T_fert_subpractice),
    T_fert_inorganic_category=case_when(study_id=="JS0278"~"Inorganic",TRUE~T_fert_inorganic_category),
    C_watharv_subpractice=case_when(
      study_id=="JS0278"&grepl("FBP", C_subpractice_description_raw, ignore.case = TRUE)~"No Water Harvesting",
      TRUE~C_watharv_subpractice),
    T_watharv_subpractice=case_when(
      study_id=="JS0278"&grepl("FBP", T_subpractice_description_raw, ignore.case = TRUE)~"No Water Harvesting",
      TRUE~T_watharv_subpractice))

md.era.short.clean <-md.era.short.clean%>%
  mutate(
    C_tillage_subpractice=case_when(study_id=="AN0078"~"Conventional Tillage",TRUE~C_tillage_subpractice),
    T_tillage_subpractice=case_when(study_id=="AN0078"~"Conventional Tillage",TRUE~T_tillage_subpractice),
    C_watharv_subpractice=case_when(study_id=="AN0078"~"No Water Harvesting",TRUE~C_watharv_subpractice))%>%
  
  filter(!(study_id=="AN0078"&
             C_subpractice_description_raw==  "Range Control"&
             T_subpractice_description_raw=="Range Control**Dup bunds+trench"))%>%
  filter(!(study_id=="AN0078"&
             C_subpractice_description_raw==  "Cropland control"&
             T_subpractice_description_raw=="Cropland Control**Dup bunds+trench"))
  
	
md.era.short.clean <-md.era.short.clean%>%
  mutate( C_tillage_subpractice=case_when(study_id=="EO0131"~"Reduced or Minimum Tillage",TRUE~C_tillage_subpractice))
    

md.era.short.clean <-md.era.short.clean%>%
  mutate( C_tillage_subpractice=case_when(study_id=="EO0131"~"Reduced or Minimum Tillage",TRUE~C_tillage_subpractice))


md.era.short.clean <-md.era.short.clean%>%
  mutate(C_tillage_subpractice=case_when(study_id=="NJ0014"~"Conventional Tillage",TRUE~C_tillage_subpractice),
          
         C_watharv_subpractice=case_when(study_id=="NJ0014"~"No Water Harvesting",TRUE~C_watharv_subpractice),
         T_watharv_subpractice=case_when(
           study_id=="NJ0014"&grepl("^Ridges", T_subpractice_description_raw, ignore.case = TRUE)~"Ridge & Furrow",
           TRUE~T_watharv_subpractice))

md.era.short.clean <-md.era.short.clean%>%
  mutate(
    C_tillage_subpractice=case_when(study_id=="NJ0096"~"Conventional Tillage",TRUE~C_tillage_subpractice),
    
    T_intercrop_subpractice=case_when(
      study_id=="NJ0096"&grepl("sole maize", T_subpractice_description_raw, ignore.case = TRUE)~"Monoculture",
      TRUE~T_intercrop_subpractice),
    
    C_intercrop_subpractice=case_when(
      study_id=="NJ0096"&grepl("sole maize", T_subpractice_description_raw, ignore.case = TRUE)~"Monoculture",
      TRUE~C_intercrop_subpractice))


md.era.short.clean <-md.era.short.clean%>%
  mutate(
    C_tillage_subpractice=case_when(study_id=="AG0007"~"No or Zero Tillage",TRUE~C_tillage_subpractice),
    T_tillage_subpractice=case_when(study_id=="AG0007"&
                                      T_tillage_subpractice==""~"No or Zero Tillage",TRUE~T_tillage_subpractice))
    
# Quick checks ----
md.era.short.clean %>%
  select(study_id, effect_size_id, 
         C_tillage_subpractice_raw,C_tillage_subpractice,
         C_tillage_method,C_tillage_method_other,
         C_tillage_depth,C_tillage_frequency,
         T_tillage_subpractice_raw,T_tillage_subpractice,
         T_tillage_method,T_tillage_method_other,
         T_tillage_depth,T_tillage_frequency
  ) %>%
  readr::write_csv(file.path(Sys.getenv("USERPROFILE"), "Downloads/era", "md_era_short_clean_soil_management_practice.csv"))

sort(unique(md.era.short.clean$C_tillage_subpractice_raw))
sort(unique(md.era.short.clean$T_tillage_subpractice_raw))

sort(unique(md.era.short.clean$C_tillage_subpractice))
sort(unique(md.era.short.clean$T_tillage_subpractice))

sort(unique(md.era.short.clean$C_tillage_method))
sort(unique(md.era.short.clean$T_tillage_method))

sort(unique(md.era.short.clean$C_tillage_method_other))
sort(unique(md.era.short.clean$T_tillage_method_other))

sort(unique(md.era.short.clean$C_tillage_depth))
sort(unique(md.era.short.clean$T_tillage_depth))

sort(unique(md.era.short.clean$C_tillage_frequency))
sort(unique(md.era.short.clean$T_tillage_frequency))

#----------------------------------------------
#---planting_practice----
#----------------------------------------------
# TO CHECK: WHICH SHOULD BE T OR C-----------------------
md.era.short.clean <- apply_replace_in_cols(md.era.short.clean,
  cols = c("C_planting_method", "T_planting_method"),
  pattern = "Zero-tillage Planter",replacement = "Zero-tillage planter") 

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_planting_subpractice", "T_planting_subpractice"),
  pattern = "NA",replacement = "Unspecified") 

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_planting_method", "T_planting_method"),
  pattern = "...", replacement = "..")

md.era.short.clean <-md.era.short.clean%>%
  mutate(C_planting_subpractice=case_when(
    study_id== "NN0543" ~ "Control planting arrangement",
    TRUE~C_planting_subpractice))

# Quick checks ----
md.era.short.clean %>%
  select(study_id, effect_size_id, 
         C_planting_subpractice_raw,C_planting_subpractice,
         C_planting_method,C_planting_date_start,C_planting_date_end,
         T_planting_subpractice_raw,T_planting_subpractice,
         T_planting_method,T_planting_date_start,T_planting_date_end
         
  ) %>%
  readr::write_csv(file.path(Sys.getenv("USERPROFILE"), "Downloads/era", "md_era_short_clean_planting_practice.csv"))

sort(unique(md.era.short.clean$C_planting_subpractice_raw))
sort(unique(md.era.short.clean$T_planting_subpractice_raw))

sort(unique(md.era.short.clean$C_planting_subpractice))
sort(unique(md.era.short.clean$T_planting_subpractice))

sort(unique(md.era.short.clean$C_planting_method))
sort(unique(md.era.short.clean$T_planting_method))

sort(unique(md.era.short.clean$C_planting_date_start))
sort(unique(md.era.short.clean$T_planting_date_start))

sort(unique(md.era.short.clean$C_planting_date_end))
sort(unique(md.era.short.clean$T_planting_date_end))

#----------------------------------------------
#---intercropping_practice----
#----------------------------------------------
md.era.short.clean<-md.era.short.clean%>%
  mutate(T_intercrop_subpractice=case_when(
    study_id=="CJ0050"&T_intercrop_subpractice=="Intercrop (N fixing and Non N fixing)"~"Push pull",
    study_id=="LM0168"&T_intercrop_subpractice=="Intercrop (N fixing and Non N fixing)"~"",
    study_id=="LM0171"&T_intercrop_subpractice=="Intercrop (N fixing and Non N fixing)"~"",
    study_id=="JO0177"&T_intercrop_subpractice=="Intercrop (Non N fixing)"~"",
    
    TRUE~T_intercrop_subpractice))%>%
  
  mutate(C_intercrop_subpractice=case_when(
    study_id=="LM0168"&C_intercrop_subpractice=="Monoculture"~"",
    study_id=="LM0171"&C_intercrop_subpractice=="Monoculture"~"",
    study_id=="JO0177"&C_intercrop_subpractice=="Monoculture"~"",
    
    TRUE~C_intercrop_subpractice))



#----------------------------------------------
#---AC0168 (Bado et al. 2021) sole-crop arms----
#----------------------------------------------
md.era.short.clean <- md.era.short.clean %>%
  mutate(
    C_crop_tree_diversity=case_when(
      study_id=="AC0168" &grepl("^CC", C_subpractice_description_raw)&C_crop_tree_variety=="Cowpea(Unspecified)"~"Cowpea",
      TRUE~C_crop_tree_diversity),
    C_crop_tree_density=case_when(
      study_id=="AC0168" &grepl("^CC", C_subpractice_description_raw)&C_crop_tree_variety=="Cowpea(Unspecified)"~"Cowpea[40000(plants/ha)]",
      TRUE~C_crop_tree_density),
    T_crop_tree_diversity=case_when(
      study_id=="AC0168" &grepl("^CC", T_subpractice_description_raw)&T_crop_tree_variety=="Cowpea(Unspecified)"~"Cowpea",
      TRUE~T_crop_tree_diversity),
    T_crop_tree_density=case_when(
      study_id=="AC0168" &grepl("^CC", T_subpractice_description_raw)&T_crop_tree_variety=="Cowpea(Unspecified)"~"Cowpea[40000(plants/ha)]",
      TRUE~T_crop_tree_density),
    C_crop_tree_diversity=case_when(
      study_id=="AC0168" &grepl("^MM", C_subpractice_description_raw)&C_crop_tree_variety=="Pearl Millet(ICMV IS 99001)"~"Pearl Millet",
      TRUE~C_crop_tree_diversity),
    C_crop_tree_density=case_when(
      study_id=="AC0168" &grepl("^MM", C_subpractice_description_raw)&C_crop_tree_variety=="Pearl Millet(ICMV IS 99001)"~"Pearl Millet[30000(plants/ha)]",
      TRUE~C_crop_tree_density),
    T_crop_tree_diversity=case_when(
      study_id=="AC0168" &grepl("^MM", T_subpractice_description_raw)&T_crop_tree_variety=="Pearl Millet(ICMV IS 99001)"~"Pearl Millet",
      TRUE~T_crop_tree_diversity),
    T_crop_tree_density=case_when(
      study_id=="AC0168" &grepl("^MM", T_subpractice_description_raw)&T_crop_tree_variety=="Pearl Millet(ICMV IS 99001)"~"Pearl Millet[30000(plants/ha)]",
      TRUE~T_crop_tree_density)
  )

md.era.short.clean <- md.era.short.clean %>%
  mutate(
    C_varietal_crop_variety=case_when(
      study_id=="AC0168" &grepl("^MM|^MC", C_subpractice_description_raw)~"Pearl Millet(ICMV IS 99001)",
      study_id=="AC0168"~"",
      TRUE~C_varietal_crop_variety),
    T_varietal_crop_variety=case_when(
      study_id=="AC0168" &grepl("^MM|^MC", T_subpractice_description_raw)~"Pearl Millet(ICMV IS 99001)",
      study_id=="AC0168"~"",
      TRUE~T_varietal_crop_variety),
    across(c(C_varietal_crop_subpractice_raw, C_varietal_crop_subpractice, C_varietal_crop_type, C_varietal_crop_trait,
             T_varietal_crop_subpractice_raw, T_varietal_crop_subpractice, T_varietal_crop_type, T_varietal_crop_trait),
           ~ if_else(study_id=="AC0168", "", .x)))

md.era.short.clean <- md.era.short.clean %>%
  mutate(
    C_crop_tree_variety=case_when(
      study_id=="AC0168"~C_crop_tree_variety %>%
        str_replace(fixed("Pearl Millet(CSIR-Omankwa)"), "Pearl Millet(ICMV IS 99001)") %>%
        str_replace(fixed("Cowpea(CSTHW140001)"), "Cowpea(Unspecified)"),
      TRUE~C_crop_tree_variety),
    T_crop_tree_variety=case_when(
      study_id=="AC0168"~T_crop_tree_variety %>%
        str_replace(fixed("Pearl Millet(CSIR-Omankwa)"), "Pearl Millet(ICMV IS 99001)") %>%
        str_replace(fixed("Cowpea(CSTHW140001)"), "Cowpea(Unspecified)"),
      TRUE~T_crop_tree_variety)
  )

md.era.short.clean <- md.era.short.clean %>%
  mutate(
    C_crop_tree_diversity=case_when(
      study_id=="AC0168" &grepl("^MC", C_subpractice_description_raw)&!grepl("Ziziphus", C_crop_tree_variety)~"Pearl Millet-Cowpea",
      TRUE~C_crop_tree_diversity),
    C_crop_tree_density=case_when(
      study_id=="AC0168" &grepl("^MC", C_subpractice_description_raw)&!grepl("Ziziphus", C_crop_tree_variety)~"Pearl Millet[19998(plants/ha)]-Cowpea[13333(plants/ha)]",
      TRUE~C_crop_tree_density),
    T_crop_tree_diversity=case_when(
      study_id=="AC0168" &grepl("^MC", T_subpractice_description_raw)&!grepl("Ziziphus", T_crop_tree_variety)~"Pearl Millet-Cowpea",
      TRUE~T_crop_tree_diversity),
    T_crop_tree_density=case_when(
      study_id=="AC0168" &grepl("^MC", T_subpractice_description_raw)&!grepl("Ziziphus", T_crop_tree_variety)~"Pearl Millet[19998(plants/ha)]-Cowpea[13333(plants/ha)]",
      TRUE~T_crop_tree_density)
  )

md.era.short.clean <- md.era.short.clean %>%
  mutate(
    C_intercrop_subpractice=case_when(
      study_id=="AC0168" &grepl("^CC|^MM", C_subpractice_description_raw)&grepl("^MC", T_subpractice_description_raw)~"Monoculture",
      study_id=="AC0168" &grepl("^CC|^MM", C_subpractice_description_raw)~"",
      TRUE~C_intercrop_subpractice),
    T_intercrop_subpractice=case_when(
      study_id=="AC0168" &grepl("^CC|^MM", T_subpractice_description_raw)&grepl("^MC", C_subpractice_description_raw)~"Monoculture",
      study_id=="AC0168" &grepl("^CC|^MM", T_subpractice_description_raw)~"",
      TRUE~T_intercrop_subpractice)
  )

md.era.short.clean <- md.era.short.clean %>%
  mutate(
    C_intercrop_subpractice=case_when(
      study_id=="AC0168" &((C_crop_tree_diversity=="Cowpea"&T_crop_tree_diversity=="Cowpea")|
                             (C_crop_tree_diversity=="Pearl Millet"&T_crop_tree_diversity=="Pearl Millet"))~"Monoculture",
      TRUE~C_intercrop_subpractice),
    T_intercrop_subpractice=case_when(
      study_id=="AC0168" &((C_crop_tree_diversity=="Cowpea"&T_crop_tree_diversity=="Cowpea")|
                             (C_crop_tree_diversity=="Pearl Millet"&T_crop_tree_diversity=="Pearl Millet"))~"Monoculture",
      TRUE~T_intercrop_subpractice)
  )

md.era.short.clean <- md.era.short.clean %>%
  mutate(
    C_fert_subpractice=case_when(
      study_id=="AC0168" &grepl("F0", C_subpractice_description_raw)~"No Fertilizers Applied",
      TRUE~C_fert_subpractice),
    T_fert_subpractice=case_when(
      study_id=="AC0168" &grepl("F0", T_subpractice_description_raw)~"No Fertilizers Applied",
      TRUE~T_fert_subpractice)
  )

md.era.short.clean <- md.era.short.clean %>%
  mutate(
    C_out_value=case_when(
      study_id=="AC0168" &C_subpractice_description_raw=="CC F0"&
        out_subindicator=="Water Use Efficiency"&C_out_value%in%c(0.5,2.4)~2.5,
      TRUE~C_out_value)
  )

md.era.short.clean <- md.era.short.clean %>%
  mutate(
    C_crop_tree_density=case_when(
      study_id=="AC0168" &grepl("^CC", C_subpractice_description_raw)&grepl("Ziziphus", C_crop_tree_variety)~"Cowpea[40000(plants/ha)]-Ziziphus mauritiana[80(plants/ha)]",
      study_id=="AC0168" &grepl("^MM", C_subpractice_description_raw)&grepl("Ziziphus", C_crop_tree_variety)~"Pearl Millet[30000(plants/ha)]-Ziziphus mauritiana[80(plants/ha)]",
      TRUE~C_crop_tree_density),
    T_crop_tree_density=case_when(
      study_id=="AC0168" &grepl("^CC", T_subpractice_description_raw)&grepl("Ziziphus", T_crop_tree_variety)~"Cowpea[40000(plants/ha)]-Ziziphus mauritiana[80(plants/ha)]",
      study_id=="AC0168" &grepl("^MM", T_subpractice_description_raw)&grepl("Ziziphus", T_crop_tree_variety)~"Pearl Millet[30000(plants/ha)]-Ziziphus mauritiana[80(plants/ha)]",
      TRUE~T_crop_tree_density)
  )

md.era.short.clean <- md.era.short.clean %>%
  mutate(
    # MC = millet/cowpea intercrop
    C_intercrop_subpractice=case_when(
      study_id=="AC0168" &grepl("^MC", C_subpractice_description_raw)~"Intercrop (N fixing and Non N fixing)",
      study_id=="AC0168" &grepl("^CC|^MM", C_subpractice_description_raw)&grepl("^MC", T_subpractice_description_raw)~"Monoculture",
      TRUE~C_intercrop_subpractice),
    T_intercrop_subpractice=case_when(
      study_id=="AC0168" &grepl("^MC", T_subpractice_description_raw)~"Intercrop (N fixing and Non N fixing)",
      study_id=="AC0168" &grepl("^CC|^MM", T_subpractice_description_raw)&grepl("^MC", C_subpractice_description_raw)~"Monoculture",
      TRUE~T_intercrop_subpractice)
  )

#----------------------------------------------
#---JO0154 (Ogwok et al. 2019) sole-crop arms----
#----------------------------------------------
md.era.short.clean <- md.era.short.clean %>%
  mutate(
    C_crop_tree_variety=case_when(
      study_id=="JO0154" &C_crop_tree_diversity=="Maize-Vitellaria paradoxa"~"Maize(Longe 10H)-Vitellaria paradoxa(Unspecified)",
      study_id=="JO0154" &C_crop_tree_diversity=="Soybean-Vitellaria paradoxa"~"Soybean(Maksoy 3N)-Vitellaria paradoxa(Unspecified)",
      
      TRUE~C_crop_tree_variety),
    
    T_intercrop_subpractice=case_when(
      study_id=="JO0154" &T_crop_tree_diversity=="Sheanut-Maize-Vitellaria paradoxa"~"Intercrop (Non N fixing)",
      study_id=="JO0154" &T_crop_tree_diversity=="Sheanut-Soybean-Vitellaria paradoxa"~"Intercrop (N fixing and Non N fixing)",
      TRUE~T_intercrop_subpractice))
    
    


# Quick checks ----
md.era.short.clean %>%
  filter(study_id=="AC0168")%>%
  select(study_id, effect_size_id, 
         C_subpractice_description_raw,	T_subpractice_description_raw,
         C_crop_tree_diversity,	C_crop_tree_variety,	C_crop_tree_density,
         T_crop_tree_diversity,	T_crop_tree_variety,	T_crop_tree_density,
         
         C_varietal_crop_subpractice_raw,	C_varietal_crop_variety,	C_varietal_crop_subpractice,	C_varietal_crop_type,
         T_varietal_crop_subpractice_raw,	T_varietal_crop_variety,	T_varietal_crop_subpractice,	T_varietal_crop_type,
         
         C_intercrop_subpractice_raw,C_intercrop_subpractice,
         C_intercrop_design,C_intercrop_pattern,
         C_intercrop_start_year,C_intercrop_start_season,
         C_intercrop_residues_fate,T_intercrop_subpractice_raw,
         T_intercrop_subpractice,T_intercrop_design,
         T_intercrop_pattern,T_intercrop_start_year,
         T_intercrop_start_season,T_intercrop_residues_fate,
         C_agrof_subpractice,	T_agrof_subpractice,
         C_fert_subpractice,T_fert_subpractice
         
  ) %>%
  readr::write_csv(file.path(Sys.getenv("USERPROFILE"), "Downloads/era", "md_era_short_clean_intercropping_practice.csv"))

sort(unique(md.era.short.clean$C_intercrop_subpractice_raw))
sort(unique(md.era.short.clean$T_intercrop_subpractice_raw))

sort(unique(md.era.short.clean$C_intercrop_subpractice))
sort(unique(md.era.short.clean$T_intercrop_subpractice))

sort(unique(md.era.short.clean$intercrop_design)) #Missing from ERA (in the process of getting it)
sort(unique(md.era.short.clean$intercrop_pattern)) #Missing from ERA (in the process of getting it)

sort(unique(md.era.short.clean$C_intercrop_start_year))
sort(unique(md.era.short.clean$T_intercrop_start_year))

sort(unique(md.era.short.clean$C_intercrop_start_season))
sort(unique(md.era.short.clean$T_intercrop_start_season))

sort(unique(md.era.short.clean$C_intercrop_residues_fate))
sort(unique(md.era.short.clean$T_intercrop_residues_fate))

#----------------------------------------------
#---crop_sequence_practice----
#----------------------------------------------
md.era.short.clean <- apply_replace_in_cols(md.era.short.clean,
  cols = c("C_crop_seq_residues_fate", "T_crop_seq_residues_fate"),
  pattern = "; ",replacement = "..")

md.era.short.clean <- apply_replace_in_cols(md.era.short.clean,
  cols = c("C_crop_seq_residues_fate", "T_crop_seq_residues_fate"),
  pattern = "NA",replacement = "Unspecified")

md.era.short.clean<-md.era.short.clean%>%
  mutate(T_crop_seq_subpractice=case_when(
    study_id=="AN0129"&T_crop_seq_subpractice=="Rotation (N fixing and Non N fixing)"~"Agroforestry Fallow (N fixing)",
    TRUE~T_crop_seq_subpractice))

# Quick checks ----
md.era.short.clean %>%
  select(study_id, effect_size_id, 
         C_crop_seq_subpractice_raw,C_crop_seq_subpractice,
         C_crop_seq_start_year,C_crop_seq_start_season,C_crop_seq_residues_fate,
         T_crop_seq_subpractice_raw,T_crop_seq_subpractice,T_crop_seq_start_year,
         T_crop_seq_start_season,T_crop_seq_residues_fate
  ) %>%
  readr::write_csv(file.path(Sys.getenv("USERPROFILE"), "Downloads/era", "md_era_short_clean_crop_sequence_practice.csv"))

sort(unique(md.era.short.clean$C_crop_seq_subpractice_raw))
sort(unique(md.era.short.clean$T_crop_seq_subpractice_raw))

sort(unique(md.era.short.clean$C_crop_seq_subpractice))
sort(unique(md.era.short.clean$T_crop_seq_subpractice))

sort(unique(md.era.short.clean$C_crop_seq_start_year))
sort(unique(md.era.short.clean$T_crop_seq_start_year))

sort(unique(md.era.short.clean$C_crop_seq_start_season))
sort(unique(md.era.short.clean$T_crop_seq_start_season))

sort(unique(md.era.short.clean$C_crop_seq_residues_fate))
sort(unique(md.era.short.clean$T_crop_seq_residues_fate))

#----------------------------------------------
#---agroforestry_practice----
#----------------------------------------------
md.era.short.clean<-md.era.short.clean%>% 
  mutate(
    C_agrof_subpractice= case_when(
      (doi=="10.1080/01448765.1991.9754573"& 
         C_agrof_subpractice=="Monoculture"&
         T_agrof_subpractice=="Living Fences or Hedgerows")~"No Living Fences or Hedgerows or Tree Windbreak",
      TRUE~C_agrof_subpractice)
  )
md.era.short.clean <-md.era.short.clean%>%
  mutate(C_agrof_subpractice=case_when(
    study_id=="LM0279"&out_subindicator=="Land Equivalent Ratio"~"Monoculture",
    TRUE~C_agrof_subpractice))

md.era.short.clean <-md.era.short.clean%>%
  mutate(
    C_agrof_subpractice=case_when(
      study_id=="LM0264"&C_crop_tree_diversity=="Maize"& T_crop_tree_diversity=="Gliricidia sepium-Maize"~"Monoculture",
      
      study_id%in% c("HK0261","NN0241","NN0247")&C_crop_tree_diversity=="Maize-Gliricidia sepium"& T_crop_tree_diversity=="Maize-Gliricidia sepium"~"Alleycropping (N fixing)",
      
      TRUE~C_agrof_subpractice))%>%
  
  mutate(T_agrof_subpractice=case_when(
    study_id=="LM0264"&C_crop_tree_diversity=="Maize"& T_crop_tree_diversity=="Gliricidia sepium-Maize"~"Alleycropping (N fixing)",
    study_id%in%c("HK0261","NN0241","NN0247")&
      C_crop_tree_diversity=="Maize"& T_crop_tree_diversity=="Maize-Gliricidia sepium"~"Alleycropping (N fixing)",
    
    study_id%in%c("HK0261","NN0241","NN0247")&C_crop_tree_diversity=="Maize-Gliricidia sepium"& T_crop_tree_diversity=="Maize-Gliricidia sepium"~"Alleycropping (N fixing)",
    
    study_id=="JO0177"~"Alleycropping (Non N fixing)",
    
    TRUE~T_agrof_subpractice))%>%
  
  mutate(C_intercrop_subpractice=case_when(
    study_id=="LM0264"&C_crop_tree_diversity=="Maize"& T_crop_tree_diversity=="Gliricidia sepium-Maize"~"",
    
    study_id%in%c("HK0261","NN0241","NN0247")&
      C_crop_tree_diversity=="Maize"& T_crop_tree_diversity=="Maize-Gliricidia sepium"~"",
      TRUE~C_intercrop_subpractice))%>%
  
  mutate(T_intercrop_subpractice=case_when(
    study_id=="LM0264"&C_crop_tree_diversity=="Maize"& T_crop_tree_diversity=="Gliricidia sepium-Maize"~"",
    study_id%in%c("HK0261","NN0241","NN0247")&
    C_crop_tree_diversity=="Maize"& T_crop_tree_diversity=="Maize-Gliricidia sepium"~"",
    TRUE~T_intercrop_subpractice))

# Quick checks ----
md.era.short.clean %>%
  select(study_id, effect_size_id, 
         C_agrof_subpractice_raw,C_agrof_subpractice,
         C_agrof_shade_mean_min_max,C_agrof_canopy_height_mean_min_max,
         C_agrof_dhb_mean_min_max,
         T_agrof_subpractice_raw,T_agrof_subpractice,T_agrof_shade_mean_min_max,
         T_agrof_canopy_height_mean_min_max,T_agrof_dhb_mean_min_max
         
  ) %>%
  readr::write_csv(file.path(Sys.getenv("USERPROFILE"), "Downloads/era", "md_era_short_clean_agroforestry_practice.csv"))

sort(unique(md.era.short.clean$C_agrof_subpractice_raw))
sort(unique(md.era.short.clean$T_agrof_subpractice_raw))

sort(unique(md.era.short.clean$C_agrof_subpractice)) 
sort(unique(md.era.short.clean$T_agrof_subpractice))


sort(unique(md.era.short.clean$agrof_shade_mean_min_max)) #Missing from ERA
sort(unique(md.era.short.clean$agrof_canopy_height_mean_min_max)) #Missing from ERA
sort(unique(md.era.short.clean$agrof_dhb_mean_min_max))#Missing from ERA

#----------------------------------------------
#---nutrient_management_practice (inorganic)----
#----------------------------------------------
md.era.short.clean <- md.era.short.clean%>%
  mutate(
    C_fert_subpractice_raw= case_when(study_id=="NN0540"~"0N + 20kg/ha P",TRUE~C_fert_subpractice_raw),
    C_fert_subpractice= case_when(study_id=="NN0540"~"Inorganic Fertilizer",TRUE~C_fert_subpractice),
    C_fert_inorganic_category= case_when(study_id=="NN0540"~"Inorganic",TRUE~C_fert_inorganic_category),
    C_fert_inorganic_type= case_when(study_id=="NN0540"~"P (Unspecified)",TRUE~C_fert_inorganic_type),
    C_fert_inorganic_unit= case_when(study_id=="NN0540"~"kg/ha",TRUE~C_fert_inorganic_unit),
    C_fert_inorganic_combined= case_when(study_id=="NN0540"~"P (Unspecified)(20[kg/ha])",TRUE~C_fert_inorganic_combined),
    C_fert_inorganic_amount= case_when(study_id=="NN0540"~"20",TRUE~C_fert_inorganic_amount),
    C_fert_inorganicNPK_unit= case_when(study_id=="NN0540"~"kg/ha",TRUE~C_fert_inorganicNPK_unit),
    C_fert_inorganicP= case_when(study_id=="NN0540"~"20",TRUE~C_fert_inorganicP),
    T_fert_inorganicP= case_when(study_id=="NN0540"~"20",TRUE~T_fert_inorganicP))%>%
  
  mutate(
    C_fert_subpractice_raw= case_when(study_id=="CJ0024"~"0N + 20kg/ha P",TRUE~C_fert_subpractice_raw),
    C_fert_subpractice= case_when(study_id=="CJ0024"~"Inorganic Fertilizer",TRUE~C_fert_subpractice),
    C_fert_inorganic_category= case_when(study_id=="CJ0024"~"Inorganic",TRUE~C_fert_inorganic_category),
    C_fert_inorganic_type= case_when(study_id=="CJ0024"~"Tripe Superphosphate",TRUE~C_fert_inorganic_type),
    C_fert_inorganic_unit= case_when(study_id=="CJ0024"~"kg/ha",TRUE~C_fert_inorganic_unit),
    C_fert_inorganic_combined= case_when(study_id=="CJ0024"~"Tripe Superphosphate(20[kg/ha])",TRUE~C_fert_inorganic_combined),
    C_fert_inorganic_amount= case_when(study_id=="CJ0024"~"20",TRUE~C_fert_inorganic_amount),
    C_fert_inorganicNPK_unit= case_when(study_id=="CJ0024"~"kg/ha",TRUE~C_fert_inorganicNPK_unit),
    C_fert_inorganicP= case_when(study_id=="CJ0024"~"20",TRUE~C_fert_inorganicP),
    T_fert_inorganic_type	=case_when(study_id=="CJ0024"~paste0(T_fert_inorganic_type,"; Tripe Superphosphate"),TRUE~T_fert_inorganic_type),
    T_fert_inorganic_unit	=case_when(study_id=="CJ0024"~paste0(T_fert_inorganic_unit,"; kg/ha"),TRUE~T_fert_inorganic_unit),
    T_fert_inorganic_combined	=case_when(study_id=="CJ0024"~paste0(T_fert_inorganic_combined,"; Tripe Superphosphate(20[kg/ha])"),TRUE~T_fert_inorganic_combined),
    T_fert_inorganic_amount=case_when(study_id=="CJ0024"~paste0(T_fert_inorganic_amount,"; 20"),TRUE~T_fert_inorganic_amount),
    T_fert_inorganicP= case_when(study_id=="CJ0024"~"20",TRUE~T_fert_inorganicP)
    
    )
    
    
# Apply "No Fertilizer Application" -> "No Fertilizers Applied" substitution
md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_fert_subpractice", "T_fert_subpractice"),
  pattern = "No Fertilizer Application",replacement = "No Fertilizers Applied") 

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_fert_subpractice", "T_fert_subpractice"),
  pattern = "No fertilizers added",replacement = "No Fertilizers Applied") 

# Apply "Unspecified" -> "Unspecified (if  fertilizer org or inorg was applied)" substitution
md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_fert_subpractice", "T_fert_subpractice"),
  pattern = "Unspecified",replacement = "Unspecified (if  fertilizer org or inorg was applied)")

# Apply  "; -> ".." substitution
md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_fert_subpractice", "T_fert_subpractice",
           "C_fert_inorganic_category", "T_fert_inorganic_category",
           "C_fert_inorganic_type",     "T_fert_inorganic_type",
           "C_fert_inorganic_unit",     "T_fert_inorganic_unit",
           "C_fert_inorganic_amount",   "T_fert_inorganic_amount",
           "C_fert_inorganic_combined","T_fert_inorganic_combined"),
  pattern = "; ",replacement = "..") 
 
# Apply "..." -> ".." substitution
md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_fert_inorganicNPK_unit", "T_fert_inorganicNPK_unit",
           "C_fert_inorganicN", "T_fert_inorganicN",
           "C_fert_inorganicP", "T_fert_inorganicP",
           "C_fert_inorganicK", "T_fert_inorganicK",
           "C_fert_inorganicK2O", "T_fert_inorganicK2O",
           "C_fert_inorganicP2O5", "T_fert_inorganicP2O5"),
  pattern = "...",replacement = "..") 

# Apply "..." -> ".." substitution
md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_fert_inorganicNPK_unit", "T_fert_inorganicNPK_unit",
           "C_fert_inorganicN", "T_fert_inorganicN",
           "C_fert_inorganicP", "T_fert_inorganicP",
           "C_fert_inorganicK", "T_fert_inorganicK",
           "C_fert_inorganicK2O", "T_fert_inorganicK2O",
           "C_fert_inorganicP2O5", "T_fert_inorganicP2O5"),
  pattern = ".. ",replacement = "..") 

# Apply "999999" -> "" substitution
md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_fert_inorganicN", "T_fert_inorganicN",
           "C_fert_inorganicP", "T_fert_inorganicP",
           "C_fert_inorganicK", "T_fert_inorganicK",
           "C_fert_inorganicK2O", "T_fert_inorganicK2O",
           "C_fert_inorganicP2O5", "T_fert_inorganicP2O5"),
  pattern = "999999",replacement = "") 

# Extract unique units by splitting on ".." and getting distinct non-empty values
md.era.short.clean <- md.era.short.clean %>%
  mutate(C_fert_inorganic_unit = C_fert_inorganic_unit %>%
           str_replace_all("\\.{2,}", "..") %>%   # collapse 4+ dots into exactly ".."
           str_replace_all("^\\.+|\\.+$", "")) %>%   # strip leading/trailing dots
  mutate(T_fert_inorganic_unit = T_fert_inorganic_unit %>%
           str_replace_all("\\.{2,}", "..") %>%   # collapse 4+ dots into exactly ".."
           str_replace_all("^\\.+|\\.+$", "")) %>%   # strip leading/trailing dots

  mutate(C_fert_inorganic_amount = C_fert_inorganic_amount %>%
           str_replace_all("\\.{2,}", "..") %>%   # collapse 4+ dots into exactly ".."
           str_replace_all("^\\.+|\\.+$", ""))%>%
  mutate(T_fert_inorganic_amount = T_fert_inorganic_amount %>%
           str_replace_all("\\.{2,}", "..") %>%   # collapse 4+ dots into exactly ".."
           str_replace_all("^\\.+|\\.+$", ""))

#Add manually the T_fert_inorganicNPK_unit of this study
md.era.short.clean<-md.era.short.clean%>%
  mutate(T_fert_inorganicNPK_unit=case_when(
    doi=="10.2136/sssaj2018.02.0066"&
    T_fert_inorganicK=="10"&
      T_fert_inorganicNPK_unit==""~"kg/ha",TRUE~T_fert_inorganicNPK_unit))

# Combine amount + unit columns separated by ".."
md.era.short.clean <- md.era.short.clean%>%
  mutate(C_fert_inorganicN_amount_unit= combine_amount_unit(amount = C_fert_inorganicN,unit   = C_fert_inorganicNPK_unit),
         C_fert_inorganicP_amount_unit= combine_amount_unit(amount = C_fert_inorganicP,unit   = C_fert_inorganicNPK_unit),
         C_fert_inorganicK_amount_unit= combine_amount_unit(amount = C_fert_inorganicK,unit   = C_fert_inorganicNPK_unit),
         C_fert_inorganicP2O5_amount_unit= combine_amount_unit(amount = C_fert_inorganicP2O5,unit   = C_fert_inorganicNPK_unit),
         C_fert_inorganicK2O_amount_unit= combine_amount_unit(amount = C_fert_inorganicK2O,unit   = C_fert_inorganicNPK_unit),
         
         T_fert_inorganicN_amount_unit= combine_amount_unit(amount = T_fert_inorganicN,unit   = T_fert_inorganicNPK_unit),
         T_fert_inorganicP_amount_unit= combine_amount_unit(amount = T_fert_inorganicP,unit   = T_fert_inorganicNPK_unit),
         T_fert_inorganicK_amount_unit= combine_amount_unit(amount = T_fert_inorganicK,unit   = T_fert_inorganicNPK_unit),
         T_fert_inorganicP2O5_amount_unit= combine_amount_unit(amount = T_fert_inorganicP2O5,unit   = T_fert_inorganicNPK_unit),
         T_fert_inorganicK2O_amount_unit= combine_amount_unit(amount = T_fert_inorganicK2O,unit   = T_fert_inorganicNPK_unit)
  )

# Quick checks ----
sort(unique(md.era.short.clean$C_fert_subpractice_raw))
sort(unique(md.era.short.clean$T_fert_subpractice_raw))

sort(unique(md.era.short.clean$C_fert_subpractice)) 
sort(unique(md.era.short.clean$T_fert_subpractice)) 

sort(unique(md.era.short.clean$C_fert_inorganic_type_amount_unit)) 
sort(unique(md.era.short.clean$T_fert_inorganic_type_amount_unit))

## Code to check mismatches for any amount/unit pair: This is ready, nothing to check
#mismatch_report <- do.call(rbind, lapply(inorganicNPK_fert_pairs, function(p)
 # check_length_mismatch_amount_unit(md.era.short.clean, p[1], p[2])))
#View(mismatch_report)

sort(unique(md.era.short.clean$C_fert_inorganicN_amount_unit)) 
sort(unique(md.era.short.clean$C_fert_inorganicP_amount_unit))  
sort(unique(md.era.short.clean$C_fert_inorganicK_amount_unit))
sort(unique(md.era.short.clean$C_fert_inorganicP2O5_amount_unit)) 
sort(unique(md.era.short.clean$C_fert_inorganicK2O_amount_unit))

sort(unique(md.era.short.clean$T_fert_inorganicN_amount_unit)) 
sort(unique(md.era.short.clean$T_fert_inorganicP_amount_unit))  
sort(unique(md.era.short.clean$T_fert_inorganicK_amount_unit))
sort(unique(md.era.short.clean$T_fert_inorganicP2O5_amount_unit)) 
sort(unique(md.era.short.clean$T_fert_inorganicK2O_amount_unit)) 

#----------------------------------------------
#---nutrient_management_practice (organic)----
#----------------------------------------------
# Apply  "; -> ".." substitution
md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_fert_organic_category", "T_fert_organic_category",
           "C_fert_organic_type",     "T_fert_organic_type",
           "C_fert_organic_unit",     "T_fert_organic_unit",
           "C_fert_organic_amount",   "T_fert_organic_amount",
           "C_fert_organic_source",   "T_fert_organic_source",
           "C_fert_organic_combined","T_fert_organic_combined"),
  pattern = "; ",replacement = "..") 

# Apply "..." -> ".." substitution
md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_fert_organicN", "T_fert_organicN",
           "C_fert_organicP", "T_fert_organicP",
           "C_fert_organicK", "T_fert_organicK"),
  pattern = "...",replacement = "..") 

# Apply "999999" -> "Unspecified" substitution
md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_fert_organicN", "T_fert_organicN",
           "C_fert_organicP", "T_fert_organicP",
           "C_fert_organicK", "T_fert_organicK"),
  pattern = "999999",replacement = "Unspecified") 

# Combine amount + unit columns separated by ".."
md.era.short.clean <- md.era.short.clean%>%
  mutate(C_fert_organicN_amount_unit= combine_amount_unit(amount = C_fert_organicN,unit   = C_fert_organicNPK_unit),
         C_fert_organicP_amount_unit= combine_amount_unit(amount = C_fert_organicP,unit   = C_fert_organicNPK_unit),
         C_fert_organicK_amount_unit= combine_amount_unit(amount = C_fert_organicK,unit   = C_fert_organicNPK_unit),
         
         T_fert_organicN_amount_unit= combine_amount_unit(amount = T_fert_organicN,unit   = T_fert_organicNPK_unit),
         T_fert_organicP_amount_unit= combine_amount_unit(amount = T_fert_organicP,unit   = T_fert_organicNPK_unit),
         T_fert_organicK_amount_unit= combine_amount_unit(amount = T_fert_organicK,unit   = T_fert_organicNPK_unit)
  )

md.era.short.clean <- md.era.short.clean%>%
  rename("C_fert_organic_type_amount_unit"="C_fert_organic_combined",
         "T_fert_organic_type_amount_unit"="T_fert_organic_combined")

md.era.short.clean <- md.era.short.clean %>%
  rename(
    C_fert_inorganic_type_amount_unit = C_fert_inorganic_combined,
    T_fert_inorganic_type_amount_unit = T_fert_inorganic_combined
  )

md.era.short.clean <- md.era.short.clean %>%
  mutate(
    # MC Cp F1: Table 1, "NPK (Millet and Cowpea)" = 21.0 N, 8.2 P, 17.4 K kg/ha
    C_fert_subpractice=case_when(study_id=="AC0168"&C_subpractice_description_raw=="MC Cp F1"~"Inorganic Fertilizer", TRUE~C_fert_subpractice),
    T_fert_subpractice=case_when(study_id=="AC0168"&T_subpractice_description_raw=="MC Cp F1"~"Inorganic Fertilizer", TRUE~T_fert_subpractice),
    C_fert_inorganic_category=case_when(study_id=="AC0168"&C_subpractice_description_raw=="MC Cp F1"~"Inorganic", TRUE~C_fert_inorganic_category),
    T_fert_inorganic_category=case_when(study_id=="AC0168"&T_subpractice_description_raw=="MC Cp F1"~"Inorganic", TRUE~T_fert_inorganic_category),
    C_fert_inorganicN_amount_unit=case_when(study_id=="AC0168"&C_subpractice_description_raw=="MC Cp F1"~"21(kg/ha)", TRUE~C_fert_inorganicN_amount_unit),
    T_fert_inorganicN_amount_unit=case_when(study_id=="AC0168"&T_subpractice_description_raw=="MC Cp F1"~"21(kg/ha)", TRUE~T_fert_inorganicN_amount_unit),
    C_fert_inorganicP_amount_unit=case_when(study_id=="AC0168"&C_subpractice_description_raw=="MC Cp F1"~"8.2(kg/ha)", TRUE~C_fert_inorganicP_amount_unit),
    T_fert_inorganicP_amount_unit=case_when(study_id=="AC0168"&T_subpractice_description_raw=="MC Cp F1"~"8.2(kg/ha)", TRUE~T_fert_inorganicP_amount_unit),
    C_fert_inorganicK_amount_unit=case_when(study_id=="AC0168"&C_subpractice_description_raw=="MC Cp F1"~"17.4(kg/ha)", TRUE~C_fert_inorganicK_amount_unit),
    T_fert_inorganicK_amount_unit=case_when(study_id=="AC0168"&T_subpractice_description_raw=="MC Cp F1"~"17.4(kg/ha)", TRUE~T_fert_inorganicK_amount_unit),
    
    C_fert_inorganic_type_amount_unit=case_when(
      study_id=="AC0168"&C_subpractice_description_raw=="MC Cp F1"~"NPK(Unspecified[Unspecified])",
      study_id=="AC0168"&C_subpractice_description_raw=="MC Cp F3"~"Single Super Phosphate(100[kg/ha])",
      TRUE~C_fert_inorganic_type_amount_unit),
    T_fert_inorganic_type_amount_unit=case_when(
      study_id=="AC0168"&T_subpractice_description_raw=="MC Cp F1"~"NPK(Unspecified[Unspecified])",
      study_id=="AC0168"&T_subpractice_description_raw=="MC Cp F3"~"Single Super Phosphate(100[kg/ha])",
      TRUE~T_fert_inorganic_type_amount_unit)
  )


md.era.short.clean <- md.era.short.clean %>%
  mutate(
    C_fert_subpractice=case_when(
      study_id%in%c("HK0258.1","HK0242")&
        grepl("-0N$", C_subpractice_description_raw, ignore.case = TRUE)~"No Fertilizers Applied", TRUE~C_fert_subpractice),
    T_fert_subpractice=case_when(
      study_id%in%c("HK0258.1","HK0242")&
        grepl("-0N$", T_subpractice_description_raw, ignore.case = TRUE)~"No Fertilizers Applied", TRUE~T_fert_subpractice))

md.era.short.clean <- md.era.short.clean %>%
  mutate(
    C_fert_subpractice=case_when(
      study_id=="AC0070"&C_subpractice_description_raw=="CPM"~"Inorganic Fertilizer",TRUE~C_fert_subpractice),
    C_fert_inorganic_category=case_when(
      study_id=="AC0070"&C_subpractice_description_raw=="CPM"~"Inorganic",TRUE~C_fert_inorganic_category),
    
    C_fert_inorganic_type_amount_unit=case_when(
      study_id=="AC0070"&C_subpractice_description_raw=="CPM"~"Urea(200[kg/ha])",TRUE~C_fert_inorganic_type_amount_unit),
    C_fert_inorganicN_amount_unit=case_when(
      study_id=="AC0070"&C_subpractice_description_raw=="CPM"~"92(kg/ha)",TRUE~C_fert_inorganicN_amount_unit))

    		
md.era.short.clean <- md.era.short.clean %>%
  mutate(
    C_fert_subpractice=case_when(study_id=="AC0063"~"Inorganic Fertilizer",TRUE~C_fert_subpractice),
    C_fert_inorganic_category=case_when(study_id=="AC0063"~"Inorganic",TRUE~C_fert_inorganic_category),
    C_fert_inorganic_type_amount_unit=case_when(
      study_id=="AC0063"~"NPK(250[kg/ha])..Urea(92[kg/ha])",TRUE~C_fert_inorganic_type_amount_unit),
    
    
    T_fert_subpractice=case_when(study_id=="AC0063"~"Inorganic and Organic Fertilizers",TRUE~T_fert_subpractice),
    T_fert_inorganic_category=case_when(study_id=="AC0063"~"Inorganic",TRUE~T_fert_inorganic_category),
    T_fert_inorganic_type_amount_unit=case_when(
      study_id=="AC0063"~"NPK(250[kg/ha])..Urea(92[kg/ha])",TRUE~T_fert_inorganic_type_amount_unit))
    
    
md.era.short.clean <- md.era.short.clean %>%
  mutate(
    C_fert_subpractice=case_when(
      study_id%in%c("JO0149","JO0138","CJ0183",
                    "JO0119","NM0070","CJ0144",
                    "CJ0005","CJ0192","JO0115",
                    "NN0518","AC0124","CJ0193",
                    "JO0198","JO0210")~"No Fertilizers Applied",
      
      study_id=="NN0459"&grepl("\\.\\.\\.", C_subpractice_description_raw)~"Inorganic Fertilizer",
      study_id=="NN0459"&grepl("ETc 0 NPSB", C_subpractice_description_raw, ignore.case = TRUE)~"No Fertilizers Applied",
      
      study_id=="CJ0105"~"Inorganic Fertilizer",
      
      study_id=="JS0234"&C_subpractice_description_raw%in%c("CONTROL_0_Alley_B","CONTROL_0_Alley_M")~"No Fertilizers Applied",
      
      TRUE~C_fert_subpractice),
 
    C_fert_inorganic_category=case_when(
      study_id=="CJ0105"~"Inorganic",
      study_id=="NN0459"&grepl("\\.\\.\\.", C_subpractice_description_raw)~"Inorganic",
      
      TRUE~C_fert_inorganic_category),
    
    C_fert_inorganic_type_amount_unit=case_when(
      study_id=="CJ0105"&C_subpractice_description_raw%in%
        c("S. Vicia Sativa","S. Vicia Villosa","S. Vicia Atropurpurea")~"NPS(100[kg/ha])",
      study_id=="CJ0105"&C_subpractice_description_raw=="FINGER MILLET"~"NPS(100[kg/ha])..Urea(64[kg/ha])",
      study_id=="CJ0027"&C_subpractice_description_raw=="CP_ MMC"~"Diammonium Phosphate(100[kg/ha])..Urea(50[kg/ha])",
      TRUE~C_fert_inorganic_type_amount_unit),
    
    T_fert_subpractice=case_when(
      study_id%in%c("CJ0144","JO0115","CJ0027")~"Inorganic Fertilizer",
      
      study_id=="NN0459"&grepl("\\.\\.\\.", T_subpractice_description_raw)~"Inorganic Fertilizer",
      study_id=="NN0459"&grepl("ETc 0 NPSB", T_subpractice_description_raw, ignore.case = TRUE)~"No Fertilizers Applied",
      
      study_id=="JS0234"&T_subpractice_description_raw%in%c(
        "CONTROL_Alley_B","CONTROL_Alley_M")~"No Fertilizers Applied",
      
    TRUE~T_fert_subpractice),
    
    T_fert_inorganic_category=case_when(
      study_id%in%c("CJ0144","JO0115","CJ0027")~"Inorganic",
      study_id=="NN0459"&grepl("\\.\\.\\.", T_subpractice_description_raw)~"Inorganic",
      
      TRUE~T_fert_inorganic_category),
    
    T_fert_inorganic_type_amount_unit=case_when(
      study_id=="CJ0105"~"NPS(100[kg/ha])..Urea(64[kg/ha])",
      study_id=="JO0115"&T_subpractice_description_raw=="NPS-200 Adama Red...NPS-200 Monarch...NPS-200 Nafis"~"NPS(200[kg/ha])",
      study_id=="JO0115"&T_subpractice_description_raw=="NPS-150 Adama Red...NPS-150 Monarch...NPS-150 Nafis...NPS-200 Nafis"~"NPS(150[kg/ha])",
      study_id=="CJ0027"&T_subpractice_description_raw=="CA_MBI"~"Diammonium Phosphate(100[kg/ha])..Urea(41[kg/ha])",
      study_id=="CJ0027"&T_subpractice_description_raw=="CA_MBR"~"Diammonium Phosphate(200[kg/ha])..Urea(50[kg/ha])",
      study_id=="CJ0027"&T_subpractice_description_raw=="CP_MBI"~"Diammonium Phosphate(100[kg/ha])..Urea(50[kg/ha])",
      TRUE~T_fert_inorganic_type_amount_unit),
    
    T_fert_organic_source=case_when(study_id=="JO0115"~"",TRUE~T_fert_organic_source))

# Quick checks ----
md.era.short.clean %>%
  select(study_id, effect_size_id,authors, title,
         country,
         C_fert_subpractice_raw,
         C_fert_subpractice,C_fert_inorganic_category,
         C_fert_inorganic_type_amount_unit,C_fert_inorganicN_amount_unit,
         C_fert_inorganicP_amount_unit,C_fert_inorganicK_amount_unit,
         C_fert_inorganicP2O5_amount_unit,C_fert_inorganicK2O_amount_unit,
         T_fert_subpractice_raw,T_fert_subpractice,
         T_fert_inorganic_category,T_fert_inorganic_type_amount_unit,
         T_fert_inorganicN_amount_unit,T_fert_inorganicP_amount_unit,
         T_fert_inorganicK_amount_unit,T_fert_inorganicP2O5_amount_unit,
         T_fert_inorganicK2O_amount_unit,
         C_fert_organic_category,C_fert_organic_type_amount_unit,
         C_fert_organicN_amount_unit,C_fert_organicP_amount_unit,
         C_fert_organicK_amount_unit,C_fert_organic_source,
         T_fert_organic_category,T_fert_organic_type_amount_unit,
         T_fert_organicN_amount_unit,T_fert_organicP_amount_unit,
         T_fert_organicK_amount_unit,T_fert_organic_source
         
  ) %>%
  readr::write_csv(file.path(Sys.getenv("USERPROFILE"), "Downloads/era", "md_era_short_clean_chem_org_fert_practice.csv"))

sort(unique(md.era.short.clean$C_fert_organic_category))  
sort(unique(md.era.short.clean$T_fert_organic_category))  

sort(unique(md.era.short.clean$C_fert_organicNPK_unit)) # Merged
sort(unique(md.era.short.clean$T_fert_organicNPK_unit)) # Merged

sort(unique(md.era.short.clean$C_fert_organicN)) # Merged
sort(unique(md.era.short.clean$T_fert_organicN)) # Merged

sort(unique(md.era.short.clean$C_fert_organicP)) # Merged
sort(unique(md.era.short.clean$T_fert_organicP)) # Merged

sort(unique(md.era.short.clean$C_fert_organicK)) # Merged
sort(unique(md.era.short.clean$T_fert_organicK)) # Merged

sort(unique(md.era.short.clean$C_fert_organic_source))
sort(unique(md.era.short.clean$T_fert_organic_source))

sort(unique(md.era.short.clean$C_fert_organic_type_amount_unit))  
sort(unique(md.era.short.clean$T_fert_organic_type_amount_unit))

sort(unique(md.era.short.clean$C_fert_organicN_amount_unit))
sort(unique(md.era.short.clean$C_fert_organicP_amount_unit))
sort(unique(md.era.short.clean$C_fert_organicK_amount_unit))
sort(unique(md.era.short.clean$T_fert_organicN_amount_unit))
sort(unique(md.era.short.clean$T_fert_organicP_amount_unit))
sort(unique(md.era.short.clean$T_fert_organicK_amount_unit))

#----------------------------------------------
#---weeding_management_moderator----
#----------------------------------------------
# Apply "..." -> ".." substitution
md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_weed_method", "T_weed_method",
           "C_weed_frequency_unit", "T_fert_organicP",
           "C_weed_frequency", "T_weed_frequency"),
  pattern = "...",replacement = "..") 


md.era.short.clean<-md.era.short.clean%>%
  mutate(
  C_weed_frequency_unit=case_when((
    C_weed_frequency_unit==""& C_weed_frequency!=""#&
      #study_id %in% c("AG0077","CJ0131")
    )~"season",TRUE~C_weed_frequency_unit),
  T_weed_frequency_unit=case_when((
    T_weed_frequency_unit==""& T_weed_frequency!=""#&
      #study_id %in% c("AG0077","CJ0131")
    )~"season",TRUE~T_weed_frequency_unit))

# Combine weeding frequency + unit columns separated by ".."
md.era.short.clean <- md.era.short.clean%>%
  mutate(C_weed_frequency_unit1= combine_amount_unit(amount = C_weed_frequency,unit   = C_weed_frequency_unit))%>%
  mutate(T_weed_frequency_unit1= combine_amount_unit(amount = T_weed_frequency,unit   = T_weed_frequency_unit))%>%
  mutate(C_weed_frequency_unit=C_weed_frequency_unit1,
         T_weed_frequency_unit=T_weed_frequency_unit1)
       
md.era.short.clean <- md.era.short.clean %>%
  apply_replace_in_cols(
    cols = c("T_weed_frequency_unit"),
    pattern = "\\(\\.",
    replacement = "(",
    fixed = FALSE
  )  
# Quick checks ----
md.era.short.clean %>%
  select(study_id, effect_size_id, 
         C_weed_method_raw,C_weed_method,C_weed_frequency_unit,
         T_weed_method_raw,T_weed_method,T_weed_frequency_unit
  ) %>%
  readr::write_csv(file.path(Sys.getenv("USERPROFILE"), "Downloads/era", "md_era_short_clean_weeding_practice.csv"))

sort(unique(md.era.short.clean$C_weed_method_raw))
sort(unique(md.era.short.clean$T_weed_method_raw))

sort(unique(md.era.short.clean$C_weed_method))
sort(unique(md.era.short.clean$T_weed_method))

sort(unique(md.era.short.clean$C_weed_frequency_unit)) # Merged
sort(unique(md.era.short.clean$T_weed_frequency_unit)) # Merged

sort(unique(md.era.short.clean$C_weed_frequency)) # Merged
sort(unique(md.era.short.clean$T_weed_frequency)) # Merged

sort(unique(md.era.short.clean$C_weed_frequency_unit1)) # Merged
sort(unique(md.era.short.clean$T_weed_frequency_unit1)) # Merged

#----------------------------------------------
#---chemical_management_practice----
#----------------------------------------------
# Apply "..." -> ".." substitution
md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_chem_subpractice", "T_chem_subpractice",
           "C_chem_name", "T_chem_name",
           "C_chem_amount_unit", "T_chem_amount_unit",
           "C_chem_amount","T_chem_amount",
           "C_chem_combined", "T_chem_combined"),
  pattern = "; ",replacement = "..") 

md.era.short.clean <- md.era.short.clean %>%
  mutate(C_chem_amount_unit = C_chem_amount_unit %>%
           str_replace_all("\\.{2,}", "..") %>%   # collapse 4+ dots into exactly ".."
           str_replace_all("^\\.+|\\.+$", "")) %>%   # strip leading/trailing dots
  mutate(T_chem_amount_unit = T_chem_amount_unit %>%
           str_replace_all("\\.{2,}", "..") %>%   # collapse 4+ dots into exactly ".."
           str_replace_all("^\\.+|\\.+$", ""))%>%    # strip leading/trailing dots
  
  mutate(C_chem_amount = C_chem_amount %>%
           str_replace_all("\\.{2,}", "..") %>%   # collapse 4+ dots into exactly ".."
           str_replace_all("^\\.+|\\.+$", ""))%>%
  mutate(T_chem_amount = T_chem_amount %>%
           str_replace_all("\\.{2,}", "..") %>%   # collapse 4+ dots into exactly ".."
           str_replace_all("^\\.+|\\.+$", ""))

replacements <- c(
  "Inoculation - Seed"= "Seed inoculation",
  "Inoculation - Soil" = "Soil inoculation",
  "Vaccine" = "Animal (Vaccine)",
  "Acaricide"= "Animal (Acaricide)",
  "Antihelmintic"= "Animal (Antihelmintic)",
  "Antibiotic"= "Animal (Antibiotic)",
  "Antimicrobial"="Animal (Antimicrobial)",
  "Antiparasitic"= "Animal (Antiparasitic)",
  "Antiprotozoal"="Animal (Antiprotozoal)",
  "Growth Promoter"="Animal (Growth Promoter)",
  "Chemical Weeding (Herbicides)"="Herbicide",
  "Unspecified"= "Unspecified (if pesticide org or inorg was applied)",
  "Hand Weeding"= "Hand Weeding (Unspecified)"
)

for (pat in names(replacements)) {
  md.era.short.clean <- apply_replace_in_cols(
    md.era.short.clean,
    cols        = c("C_chem_subpractice", "T_chem_subpractice"),
    pattern     = pat,
    replacement = replacements[[pat]]
  )
}
sort(unique(grep("Hand Weeding", md.era.short.clean$C_chem_subpractice, value = TRUE)))

md.era.short.clean <- md.era.short.clean%>%
  rename("C_chem_name_amount_unit"="C_chem_combined",
         "T_chem_name_amount_unit"="T_chem_combined")






# Quick checks----
md.era.short.clean %>%
  select(study_id, effect_size_id, 
         C_crop_tree_diversity,T_crop_tree_diversity,
         C_animal_diversity,T_animal_diversity,
         C_chem_subpractice_raw,C_chem_subpractice,C_chem_name_amount_unit,
         T_chem_subpractice_raw,T_chem_subpractice,T_chem_name_amount_unit,
         
  ) %>%
  readr::write_csv(file.path(Sys.getenv("USERPROFILE"), "Downloads/era", "md_era_short_clean_chem_practice.csv"))

sort(unique(md.era.short.clean$C_chem_subpractice_raw))
sort(unique(md.era.short.clean$T_chem_subpractice_raw))

sort(unique(md.era.short.clean$C_chem_subpractice))
sort(unique(md.era.short.clean$T_chem_subpractice))

sort(unique(md.era.short.clean$C_chem_name))
sort(unique(md.era.short.clean$T_chem_name))

sort(unique(md.era.short.clean$C_chem_amount_unit)) 
sort(unique(md.era.short.clean$T_chem_amount_unit))

sort(unique(md.era.short.clean$C_chem_name_amount_unit)) 
sort(unique(md.era.short.clean$T_chem_name_amount_unit))

#----------------------------------------------
#---residues_practice----
#----------------------------------------------
# Columns where "; " should become ".."
res_semicolon_cols <- c(
  "C_residues_OC_unit","T_residues_OC_unit",
  "C_residues_N_unit","T_residues_N_unit",
  "C_residues_P_unit", "T_residues_P_unit",
  "C_residues_K_unit","T_residues_K_unit",
  "C_residues_OC", "T_residues_OC",
  "C_residues_N",     "T_residues_N",
  "C_residues_P",     "T_residues_P",
  "C_residues_K",   "T_residues_K",
  "C_residues_tree",   "T_residues_tree",
  "C_residues_material","T_residues_material",
  "C_residues_material_unit","T_residues_material_unit",
  "C_residues_material_source","T_residues_material_source",
  "C_residues_material_amount","T_residues_material_amount"
)

# Apply  "; -> ".." substitution
md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = res_semicolon_cols,
  pattern = "; ",replacement = "..") 

res_space_cols <- c(
  "C_residues_OC", "T_residues_OC",
  "C_residues_N",     "T_residues_N",
  "C_residues_P",     "T_residues_P",
  "C_residues_K",   "T_residues_K",
  "C_residues_material_amount","T_residues_material_amount")

# Apply " " -> "" substitution
md.era.short.clean[res_space_cols] <- lapply(
  md.era.short.clean[res_space_cols],
  \(x) trimws(gsub("\\s+", "", x)))

# Apply "..." -> ".." substitution
md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = res_semicolon_cols,
  pattern = "...",replacement = "..") 

#Add manually the C_residues_OC_unit of this study
md.era.short.clean<-md.era.short.clean%>%
  mutate(C_residues_OC_unit=case_when(
    (doi=="10.1080/03650340.2012.684877"&
      C_residues_OC=="33.70..23.90"&
      C_residues_OC_unit=="")~"g/kg",TRUE~C_residues_OC_unit))%>%
  mutate(C_residues_OC=case_when(
    (C_residues_OC_unit==""&
    (C_residues_OC=="0.00"|
       C_residues_OC=="0.00..0.00"|
      C_residues_OC=="0.00..0.00..0.00"))~"",TRUE~C_residues_OC))%>%
  
  mutate(T_residues_OC_unit=case_when(
    (doi=="10.1080/03650340.2012.684877"&
       T_residues_OC=="33.70..23.90"&
       T_residues_OC_unit=="")~"g/kg",TRUE~T_residues_OC_unit))%>%
  mutate(T_residues_OC=case_when(
    (T_residues_OC_unit==""&
       (T_residues_OC=="0.00"|
          T_residues_OC=="0.00..0.00"|
          T_residues_OC=="0.00..0.00..0.00"))~"",TRUE~T_residues_OC))

#Add manually the C_residues_N_unit of this study
md.era.short.clean<-md.era.short.clean%>%
  mutate(C_residues_N=case_when(
    (C_residues_N_unit==""&
       (C_residues_N=="0.00..0.00"|
          C_residues_N=="0.00..0.00..0.00"|
          C_residues_N=="0.00..0.00..0.00..0.00..0.00..0.00..0.00..0.00..0.00..0.00"))~"",TRUE~C_residues_N))%>%
  mutate(T_residues_N=case_when(
    (C_residues_N_unit==""&
       (T_residues_N=="0.00"|
          T_residues_N=="0.00..0.00"|
          T_residues_N=="0.00..0.00..0.00"|
          T_residues_N=="0.00..0.00..0.00..0.00..0.00..0.00..0.00..0.00..0.00..0.00"))~"",TRUE~T_residues_N))
  
  
#Add manually the C_residues_P_unit of this study
md.era.short.clean<-md.era.short.clean%>%
  mutate(C_residues_P=case_when(
    (doi=="10.1016/j.heliyon.2021.e07881"&
       C_residues_P=="0.1..0.1;")~"0.2..0.1..0.1",TRUE~C_residues_P))%>%
  mutate(T_residues_P=case_when(
    (doi=="10.1016/j.heliyon.2021.e07881"&
       T_residues_P=="0.1..0.1;")~"0.2..0.1..0.1",TRUE~T_residues_P))%>%
  
  mutate(C_residues_P=case_when(
    (C_residues_P_unit==""&
       (C_residues_P=="0.000..0.000"|
          C_residues_P=="0.000..0.000..0.000"))~"",TRUE~C_residues_P))%>%
  
  mutate(T_residues_P=case_when(
    (T_residues_P_unit==""&
       (T_residues_P=="0.000..0.000"|
          T_residues_P=="0.000..0.000..0.000"))~"",TRUE~T_residues_P))
  

#Add manually the C_residues_K_unit and T_residues_K_unit of this study
md.era.short.clean<-md.era.short.clean%>%
  mutate(C_residues_K_unit=case_when(
    (doi=="10.1016/j.fcr.2017.05.013"&
       C_residues_K=="43.20"&
       C_residues_K_unit=="")~"mg/kg",TRUE~C_residues_K_unit))%>%
  
  mutate(C_residues_K_unit=case_when(
    (doi=="10.1007/s10705-018-9928-4"&
       C_residues_K=="13.80..15.80"&
       C_residues_K_unit=="")~"kg/ha..kg/ha",TRUE~C_residues_K_unit))%>%
  
  mutate(C_residues_K=case_when(
    (C_residues_K_unit==""&
       (C_residues_K=="0.00"|
          C_residues_K== "0.00..0.00"))~"",TRUE~C_residues_K))%>%
  
  mutate(T_residues_K_unit=case_when(
    (doi=="10.1016/j.fcr.2017.05.013"&
       T_residues_K=="43.20"&
       T_residues_K_unit=="")~"mg/kg",TRUE~T_residues_K_unit))%>%
  
  mutate(T_residues_K_unit=case_when(
    (doi=="10.1007/s10705-018-9928-4"&
       T_residues_K=="13.80..15.80"&
       T_residues_K_unit=="")~"kg/ha..kg/ha",TRUE~T_residues_K_unit))%>%
  
  mutate(T_residues_K=case_when(
    (T_residues_K_unit==""&
       (T_residues_K=="0.00"|
          T_residues_K== "0.00..0.00"))~"",TRUE~T_residues_K))%>%
  mutate(T_residues_N_unit=case_when(
    (doi=="10.1016/j.heliyon.2021.e08005"&
       T_residues_N%in%c("60","30")&
       T_residues_N_unit=="")~"kg/ha",TRUE~T_residues_N_unit))%>%
  mutate(T_residues_N_unit=case_when(
    (doi=="10.1016/j.geodrs.2018.e00193"&
       T_residues_N%in%c("60")&
       T_residues_N_unit=="")~"%",TRUE~T_residues_N_unit))

# Combine amount + unit columns separated by ".."
md.era.short.clean <- md.era.short.clean%>%
  mutate(
    C_residues_OC_amount_unit= combine_amount_unit(amount = C_residues_OC,unit   = C_residues_OC_unit),
    T_residues_OC_amount_unit= combine_amount_unit(amount = T_residues_OC,unit   = T_residues_OC_unit),
    
    C_residues_N_amount_unit= combine_amount_unit(amount = C_residues_N,unit   = C_residues_N_unit),
    T_residues_N_amount_unit= combine_amount_unit(amount = T_residues_N,unit   = T_residues_N_unit), #not ready to merge, mismatches
    
    C_residues_P_amount_unit= combine_amount_unit(amount = C_residues_P,unit   = C_residues_P_unit),
    T_residues_P_amount_unit= combine_amount_unit(amount = T_residues_P,unit   = T_residues_P_unit),
    
    C_residues_K_amount_unit= combine_amount_unit(amount = C_residues_K,unit   = C_residues_K_unit),
    T_residues_K_amount_unit= combine_amount_unit(amount = T_residues_K,unit   = T_residues_K_unit),
    
    C_residues_material_amount_unit= combine_amount_unit(amount = C_residues_material_amount,unit = C_residues_material_unit),
    T_residues_material_amount_unit= combine_amount_unit(amount = T_residues_material_amount,unit = T_residues_material_unit)
  )

md.era.short.clean <- md.era.short.clean %>%
  apply_replace_in_cols(
    cols = c("C_residues_P_amount_unit", "T_residues_P_amount_unit"),
    pattern = ";\\(",
    replacement = "(",
    fixed = FALSE
  )

md.era.short.clean <- md.era.short.clean %>%
  apply_replace_in_cols(
    cols = c("T_residues_material_amount_unit"),
    pattern = ";",
    replacement = "",
    fixed = TRUE
  )

md.era.short.clean <- md.era.short.clean %>%
  mutate(
    T_residues_material = case_when(
      study_id == "DK0069" ~ str_replace_all(T_residues_material, ", ", ".."),
      TRUE ~ T_residues_material
    )
  )

md.era.short.clean <- md.era.short.clean %>%
  mutate(
    T_residues_material = case_when(
      study_id == "DK0069" ~ str_replace_all(T_residues_material, ",\\s*", ".."),
      TRUE ~ T_residues_material
    )
  )

md.era.short.clean <- md.era.short.clean %>%
  mutate(
    C_residues_subpractice=case_when(
      study_id=="NN0540"&C_residues_subpractice=="Crop Residue Unresolved (Unspecified)"~"Crop Residue Unresolved (Non N fixing)",
     
      
       TRUE~C_residues_subpractice),
    T_residues_subpractice=case_when(
      study_id=="NN0540"&T_residues_subpractice=="Crop Residue Unresolved (Unspecified)"~"Crop Residue Unresolved (Non N fixing)",
      
      TRUE~T_residues_subpractice))

md.era.short.clean <- md.era.short.clean %>%
  mutate(
    C_residues_subpractice=case_when(
      study_id=="AN0019"&C_subpractice_description_raw%in%c("NCS 008 GS 0","Bida RH 0","NCS RH 0")~"No mulch Applied",
      TRUE~C_residues_subpractice),
    T_residues_subpractice=case_when(
      study_id=="AN0019"&T_residues_subpractice_raw=="GS0"~"No mulch Applied",
      TRUE~T_residues_subpractice))%>%
  mutate(
    .no_mulch = study_id %in% "AN0019" & C_residues_subpractice %in% "No mulch Applied",
    across(
      c(C_residues_OC_amount_unit, C_residues_N_amount_unit,
        C_residues_P_amount_unit, C_residues_K_amount_unit,
        C_residues_tree, C_residues_material,
        C_residues_material_amount_unit, C_residues_material_source),
      ~ if_else(.no_mulch, "", .x)
    )
  ) %>%
  select(-.no_mulch)%>%
  
  mutate(
    .no_mulch = study_id %in% "AN0019" & T_residues_subpractice %in% "No mulch Applied",
    across(
      c(T_residues_OC_amount_unit, T_residues_N_amount_unit,
        T_residues_P_amount_unit, T_residues_K_amount_unit,
        T_residues_tree, T_residues_material,
        T_residues_material_amount_unit, T_residues_material_source),
      ~ if_else(.no_mulch, "", .x)
    )
  ) %>%
  select(-.no_mulch)
    
# Quick checks ----
md.era.short.clean %>%
  select(study_id, effect_size_id, 
         C_residues_subpractice_raw,C_residues_subpractice,
         C_residues_OC_amount_unit,C_residues_N_amount_unit,
         C_residues_P_amount_unit,C_residues_K_amount_unit,
         C_residues_tree,C_residues_material,
         C_residues_material_amount_unit,C_residues_material_source,
         C_residues_processing,
         T_residues_subpractice_raw,T_residues_subpractice,
         T_residues_OC_amount_unit,T_residues_N_amount_unit,
         T_residues_P_amount_unit,T_residues_K_amount_unit,
         T_residues_tree,T_residues_material,
         T_residues_material_amount_unit,T_residues_material_source,
         T_residues_processing
         
  ) %>%
  readr::write_csv(file.path(Sys.getenv("USERPROFILE"), "Downloads/era", "md_era_short_clean_residues_practice.csv"))

sort(unique(md.era.short.clean$C_residues_subpractice_raw))
sort(unique(md.era.short.clean$T_residues_subpractice_raw))

sort(unique(md.era.short.clean$C_residues_subpractice)) 
sort(unique(md.era.short.clean$T_residues_subpractice)) 

sort(unique(md.era.short.clean$C_residues_OC_unit)) # Merged
sort(unique(md.era.short.clean$T_residues_OC_unit))# Merged

sort(unique(md.era.short.clean$C_residues_OC)) # Merged
sort(unique(md.era.short.clean$T_residues_OC)) # Merged

sort(unique(md.era.short.clean$C_residues_OC[is.na(md.era.short.clean$C_residues_OC_unit)]))
sort(unique(md.era.short.clean$C_residues_OC[md.era.short.clean$C_residues_OC_unit==""]))
#[1] ""             
sort(unique(md.era.short.clean$T_residues_OC[is.na(md.era.short.clean$T_residues_OC_unit)]))
sort(unique(md.era.short.clean$T_residues_OC[md.era.short.clean$T_residues_OC_unit==""]))
#[1] ""         

sort(unique(md.era.short.clean$C_residues_N_unit)) # Merged
sort(unique(md.era.short.clean$T_residues_N_unit)) # Merged

sort(unique(md.era.short.clean$C_residues_N)) # Merged
sort(unique(md.era.short.clean$T_residues_N)) # Merged

sort(unique(md.era.short.clean$C_residues_P_unit)) # Merged
sort(unique(md.era.short.clean$T_residues_P_unit)) # Merged

sort(unique(md.era.short.clean$C_residues_P)) # Merged
sort(unique(md.era.short.clean$T_residues_P)) # Merged

sort(unique(md.era.short.clean$C_residues_K_unit)) # Merged
sort(unique(md.era.short.clean$T_residues_K_unit)) # Merged

sort(unique(md.era.short.clean$C_residues_K)) # Merged
sort(unique(md.era.short.clean$T_residues_K)) # Merged
     

sort(unique(md.era.short.clean$C_residues_tree))
sort(unique(md.era.short.clean$T_residues_tree))

sort(unique(md.era.short.clean$C_residues_processing))
sort(unique(md.era.short.clean$C_residues_processing))

sort(unique(md.era.short.clean$C_residues_material))
sort(unique(md.era.short.clean$T_residues_material))

sort(unique(md.era.short.clean$C_residues_material_unit)) # Merged
sort(unique(md.era.short.clean$T_residues_material_unit)) # Merged

sort(unique(md.era.short.clean$C_residues_material_amount)) # Merged
sort(unique(md.era.short.clean$T_residues_material_amount)) # Merged

sort(unique(md.era.short.clean$C_residues_OC_amount_unit)) 
sort(unique(md.era.short.clean$T_residues_OC_amount_unit)) 

sort(unique(md.era.short.clean$C_residues_N_amount_unit))
sort(unique(md.era.short.clean$T_residues_N_amount_unit)) 

sort(unique(md.era.short.clean$C_residues_P_amount_unit))
sort(unique(md.era.short.clean$T_residues_P_amount_unit))

sort(unique(md.era.short.clean$C_residues_K_amount_unit))
sort(unique(md.era.short.clean$T_residues_K_amount_unit))

sort(unique(md.era.short.clean$C_residues_material_amount_unit))
sort(unique(md.era.short.clean$T_residues_material_amount_unit))

sort(unique(md.era.short.clean$C_residues_material_source))
sort(unique(md.era.short.clean$T_residues_material_source))

#----------------------------------------------
#---pH_amendment_practice----
#----------------------------------------------
# Apply "; " -> ".." substitution
md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_ph_material_applied", "T_ph_material_applied",
           "C_ph_material_amount",     "T_ph_material_amount"),
  pattern = "; ",replacement = "..") 

# Apply "+" -> ".." substitution
md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_ph_material_applied", "T_ph_material_applied",
           "C_ph_material_amount",     "T_ph_material_amount"),
  pattern = "+",replacement = "..") 

# Merge ph_material_amount(ph_material_unit) into ph_material_amount_unit
md.era.short.clean <- md.era.short.clean%>%
  mutate(C_ph_material_amount_unit1= combine_amount_unit(amount = C_ph_material_amount, unit   = C_ph_material_unit),
         T_ph_material_amount_unit1= combine_amount_unit(amount = T_ph_material_amount, unit   = T_ph_material_unit))%>%
  mutate(C_ph_material_amount_unit= mapply(combine_ph_material_amount_unit,C_ph_material_applied,C_ph_material_amount_unit1),
         T_ph_material_amount_unit= mapply(combine_ph_material_amount_unit,T_ph_material_applied,T_ph_material_amount_unit1)
  )

md.era.short.clean <- md.era.short.clean %>%
  mutate(
    T_ph_material_amount_unit = str_replace_all(T_ph_material_amount_unit, "kg/ha; kg/ha", "kg/ha")
  )
# Quick checks ----
md.era.short.clean %>%
  select(study_id, effect_size_id, 
         C_ph_subpractice_raw,C_ph_subpractice,C_ph_material_amount_unit,
         T_ph_subpractice_raw,T_ph_subpractice, T_ph_material_amount_unit,
  ) %>%
  readr::write_csv(file.path(Sys.getenv("USERPROFILE"), "Downloads/era", "md_era_short_clean_ph_practice.csv"))

sort(unique(md.era.short.clean$C_ph_subpractice_raw))
sort(unique(md.era.short.clean$T_ph_subpractice_raw))

sort(unique(md.era.short.clean$C_ph_subpractice))
sort(unique(md.era.short.clean$T_ph_subpractice))

sort(unique(md.era.short.clean$C_ph_material_applied))
sort(unique(md.era.short.clean$T_ph_material_applied))

sort(unique(md.era.short.clean$C_ph_material_unit)) # Merged
sort(unique(md.era.short.clean$T_ph_material_unit)) # Merged

sort(unique(md.era.short.clean$C_ph_material_amount)) # Merged
sort(unique(md.era.short.clean$T_ph_material_amount)) # Merged

sort(unique(md.era.short.clean$C_ph_material_amount_unit))
sort(unique(md.era.short.clean$T_ph_material_amount_unit))

#----------------------------------------------
#---irrigation_practice----
#----------------------------------------------
md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_irrig_subpractice", "T_irrig_subpractice"),
  pattern = "Deficit",replacement = "Deficit Irrigation") 

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_irrig_subpractice", "T_irrig_subpractice"),
  pattern = "Deficit Irrigation Irrigation",replacement = "Deficit Irrigation") 

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_irrig_subpractice", "T_irrig_subpractice"),
  pattern = "Fully Irrigated",replacement = "Fully Irrigated Control or Experiment") 

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_irrig_subpractice", "T_irrig_subpractice"),
  pattern = "Fully Irrigated Control or Experiment Control or Experiment",replacement = "Fully Irrigated Control or Experiment") 

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_irrig_subpractice", "T_irrig_subpractice"),
  pattern = "Supplemental",replacement = "Supplemental Irrigation") 

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_irrig_subpractice", "T_irrig_subpractice"),
  pattern = "Supplemental Irrigation Irrigation",replacement = "Supplemental Irrigation") 

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_irrig_subpractice", "T_irrig_subpractice"),
  pattern = "Unspecified",replacement = "Unspecified (if it was irrigated)") 

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_irrig_water_unit", "T_irrig_water_unit"),
  pattern = "mmweek",replacement = "mm/week") 

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_irrig_water_amount", "T_irrig_water_amount"),
  pattern = "; ",replacement = "..") 

# Merge irrig_water_amount(irrig_water_unit) into irrig_water_amount_unit
md.era.short.clean <- md.era.short.clean%>%
  mutate(C_irrig_water_amount_unit= combine_amount_unit(amount = C_irrig_water_amount,unit   = C_irrig_water_unit),
         T_irrig_water_amount_unit= combine_amount_unit(amount = T_irrig_water_amount,unit   = T_irrig_water_unit)
  )

md.era.short.clean <- md.era.short.clean %>%
  mutate(
    C_irrig_method = case_when(
      C_irrig_method == "Drip" ~ "Drip Irrigation",
      C_irrig_method == "Sprinkler" ~ "Sprinkler Irrigation",
      C_irrig_method == "Other" ~ "Irrigation (Other)",
      TRUE ~ C_irrig_method
    ),
    T_irrig_method = case_when(
      T_irrig_method == "Drip" ~ "Drip Irrigation",
      T_irrig_method == "Sprinkler" ~ "Sprinkler Irrigation",
      T_irrig_method == "Other" ~ "Irrigation (Other)",
      TRUE ~ T_irrig_method
    )
  )

md.era.short.clean <- md.era.short.clean %>%
  mutate(
    C_irrig_water_type = case_when(
      C_irrig_water_type == "Ground water" ~ "Ground",
      C_irrig_water_type == "River water" ~ "River",
      TRUE ~ C_irrig_water_type
    ),
    T_irrig_water_type = case_when(
      T_irrig_water_type == "Ground water" ~ "Ground",
      T_irrig_water_type == "River water" ~ "River",
      TRUE ~ T_irrig_water_type
    )
  )

md.era.short.clean <- md.era.short.clean %>%
  mutate(T_irrig_method = case_when(
    study_id == "NM0110" & T_irrig_method == "Irrigation (Other)" ~ "Drip Irrigation",
    TRUE ~ T_irrig_method))

md.era.short.clean <-md.era.short.clean%>%
  mutate(C_fert_subpractice=case_when(study_id== "AC0081" ~ "No Fertilizers Applied",TRUE~C_fert_subpractice),
         T_fert_subpractice=case_when(
           study_id== "AC0081"&T_subpractice_description_raw%in%c("Min","MI","Maize MB")~"Inorganic Fertilizer",
           study_id== "AC0081"&T_subpractice_description_raw%in%c("MM")~"Inorganic and Organic Fertilizers",
           
           TRUE~T_fert_subpractice),
         T_fert_inorganic_category=case_when(study_id== "AC0081"&
                                               T_subpractice_description_raw%in%c("Min","MI","Maize MB","MM")~"Inorganic",
                                             TRUE~T_fert_inorganic_category),
         T_fert_inorganic_type_amount_unit=case_when(
           study_id== "AC0081"&T_subpractice_description_raw%in%c("Min","MI","Maize MB","MM")~"Diammonium Phosphate(30[% of Total])..Urea(70[% of Total])",
           TRUE~T_fert_inorganic_type_amount_unit),
         
         C_irrig_subpractice=case_when(study_id== "AC0081" ~ "Irrigation Rescue",TRUE~C_irrig_subpractice),
         T_irrig_subpractice=case_when(
           study_id== "AC0081"&T_subpractice_description_raw%in%c("Min","Maize MB","MM")~ "Irrigation Rescue",

           TRUE~T_irrig_subpractice))
  

# Quick checks ----
md.era.short.clean %>%
  select(study_id, effect_size_id, 
         C_irrig_subpractice_raw,C_irrig_subpractice,
         C_irrig_method,C_irrig_date_start,
         C_irrig_date_end,C_irrig_water_amount_unit,
         C_irrig_water_type,T_irrig_subpractice_raw,
         T_irrig_subpractice,T_irrig_method,
         T_irrig_date_start,T_irrig_date_end,
         T_irrig_water_amount_unit,T_irrig_water_type
         
  ) %>%
  readr::write_csv(file.path(Sys.getenv("USERPROFILE"), "Downloads/era", "md_era_short_clean_irrigation_practice.csv"))

sort(unique(md.era.short.clean$C_irrig_subpractice_raw))
sort(unique(md.era.short.clean$T_irrig_subpractice_raw))

sort(unique(md.era.short.clean$C_irrig_subpractice))
sort(unique(md.era.short.clean$T_irrig_subpractice))

sort(unique(md.era.short.clean$C_irrig_method))
sort(unique(md.era.short.clean$T_irrig_method))

sort(unique(md.era.short.clean$C_irrig_date_start))
sort(unique(md.era.short.clean$T_irrig_date_start))

sort(unique(md.era.short.clean$C_irrig_date_end))
sort(unique(md.era.short.clean$T_irrig_date_end))

sort(unique(md.era.short.clean$C_irrig_water_unit)) # Merged
sort(unique(md.era.short.clean$T_irrig_water_unit)) # Merged

sort(unique(md.era.short.clean$C_irrig_water_amount)) # Merged
sort(unique(md.era.short.clean$T_irrig_water_amount)) # Merged

sort(unique(md.era.short.clean$C_irrig_water_amount_unit))
sort(unique(md.era.short.clean$T_irrig_water_amount_unit))

sort(unique(md.era.short.clean$C_irrig_water_type))
sort(unique(md.era.short.clean$T_irrig_water_type))

#----------------------------------------------
#---water_harvesting_practice----
#----------------------------------------------
sort(unique(md.era.short.clean$T_watharv_subpractice))
md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_watharv_subpractice", "T_watharv_subpractice"),
  pattern = ", ",replacement = "..") 

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_watharv_subpractice", "T_watharv_subpractice"),
  pattern = "No Water Harvesting",replacement = "No Water Harvesting Structure")

md.era.short.clean <- md.era.short.clean%>%
  mutate(T_watharv_subpractice=case_when(
           study_id== "EO0043"&T_watharv_subpractice=="Bunds..Other Water Harvesting Practice"~"Bunds..Grass Strips",
         TRUE~T_watharv_subpractice))

md.era.short.clean <- md.era.short.clean%>%
  mutate(C_watharv_subpractice=case_when(study_id== "NN0528"~"Bunds",TRUE~C_watharv_subpractice),
         T_watharv_subpractice=case_when(study_id== "NN0528"~"Bunds..Infiltration Pits",TRUE~T_watharv_subpractice))

md.era.short.clean <- md.era.short.clean%>%
  mutate(
    C_watharv_subpractice=case_when(study_id== "DK0045"&T_watharv_subpractice=="Tied Ridges"~"No Water Harvesting Structure",
                                    TRUE~C_watharv_subpractice))

md.era.short.clean <- md.era.short.clean%>%
  mutate(
    C_watharv_subpractice=case_when(study_id== "EO0016"&
                                      T_watharv_subpractice=="Bunds"~"No Water Harvesting Structure",
                                    TRUE~C_watharv_subpractice),
    T_watharv_subpractice=case_when(study_id== "EO0016"&
                                      T_watharv_subpractice=="Bunds"~"Tied Ridges",
                                    TRUE~T_watharv_subpractice))

md.era.short.clean <- md.era.short.clean%>%
  mutate(C_watharv_subpractice=case_when(study_id== "AG0048"~"No Water Harvesting Structure",
                                         TRUE~C_watharv_subpractice))

md.era.short.clean <- md.era.short.clean%>%
  mutate(
    C_watharv_subpractice=case_when(study_id== "JS0245"~"Zai Pits",TRUE~C_watharv_subpractice),
    T_watharv_subpractice=case_when(study_id== "JS0245"~"Zai Pits",TRUE~T_watharv_subpractice))

# Quick checks ----
md.era.short.clean %>%
  select(study_id, effect_size_id, 
         C_watharv_subpractice_raw,C_watharv_subpractice,
         T_watharv_subpractice_raw,T_watharv_subpractice
  ) %>%
  readr::write_csv(file.path(Sys.getenv("USERPROFILE"), "Downloads/era", "md_era_short_clean_waterharv_practice.csv"))

sort(unique(md.era.short.clean$C_watharv_subpractice_raw))
sort(unique(md.era.short.clean$T_watharv_subpractice_raw))

sort(unique(md.era.short.clean$C_watharv_subpractice))
sort(unique(md.era.short.clean$T_watharv_subpractice))

#----------------------------------------------
#---harvesting_practice----
#----------------------------------------------
md.era.short.clean <- md.era.short.clean%>%
  mutate(C_harvest_subpractice=case_when(study_id== "JS0011"~"",TRUE~C_harvest_subpractice))

md.era.short.clean <- md.era.short.clean%>%
  #remove irrelevant comparisons
  filter(!(study_id=="DK0120"&C_fert_subpractice==""))%>%
  mutate(T_harvest_subpractice=case_when( study_id=="DK0120"~"",TRUE~T_harvest_subpractice))

# Quick checks ----
md.era.short.clean %>%
  select(study_id, effect_size_id, 
         C_harvest_subpractice_raw,
         C_harvest_subpractice,
         C_harvest_date_start,
         C_harvest_date_end,
         C_harvest_days_after_planting,
         T_harvest_subpractice_raw,
         T_harvest_subpractice,
         T_harvest_date_start,
         T_harvest_date_end,
         T_harvest_days_after_planting
         
  ) %>%
  readr::write_csv(file.path(Sys.getenv("USERPROFILE"), "Downloads/era", "md_era_short_clean_harvest_practice.csv"))


sort(unique(md.era.short.clean$C_harvest_subpractice_raw))
sort(unique(md.era.short.clean$T_harvest_subpractice_raw))

sort(unique(md.era.short.clean$C_harvest_subpractice))
sort(unique(md.era.short.clean$T_harvest_subpractice))

sort(unique(md.era.short.clean$C_harvest_date_start))
sort(unique(md.era.short.clean$T_harvest_date_start))

sort(unique(md.era.short.clean$C_harvest_date_end))
sort(unique(md.era.short.clean$T_harvest_date_end))

sort(unique(md.era.short.clean$C_harvest_days_after_planting))
sort(unique(md.era.short.clean$T_harvest_days_after_planting))

#----------------------------------------------
#---postharvesting_practice----
#----------------------------------------------
md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_postharvest_subpractice", "T_postharvest_subpractice"),
  pattern = "; ",replacement = "..") 

md.era.short.clean <-md.era.short.clean %>%
  mutate(C_postharvest_date_start=NA,
         C_postharvest_date_start=as.character(C_postharvest_date_start),
         T_postharvest_date_start=NA,
         T_postharvest_date_start=as.character(T_postharvest_date_start)
         
         )

# Quick checks ----
md.era.short.clean %>%
  select(study_id, effect_size_id, 
         C_postharvest_subpractice_raw,C_postharvest_subpractice,
         #C_postharvest_date_start,C_postharvest_date_end,
         C_postharvest_days_after_storage,
         T_postharvest_subpractice_raw,T_postharvest_subpractice,
         #T_postharvest_date_start,T_postharvest_date_end,
         T_postharvest_days_after_storage
) %>%
  readr::write_csv(file.path(Sys.getenv("USERPROFILE"), "Downloads/era", "md_era_short_clean_Postharvest_practice.csv"))

sort(unique(md.era.short.clean$C_postharvest_subpractice_raw)) 
sort(unique(md.era.short.clean$T_postharvest_subpractice_raw)) 

sort(unique(md.era.short.clean$C_postharvest_subpractice)) # THE VALUES LOOK WRONG
sort(unique(md.era.short.clean$T_postharvest_subpractice)) # THE VALUES LOOK WRONG

sort(unique(md.era.short.clean$C_postharvest_subpractice))
sort(unique(md.era.short.clean$T_postharvest_subpractice))

sort(unique(md.era.short.clean$C_postharvest_date_start)) #MISSING
sort(unique(md.era.short.clean$T_postharvest_date_start)) #MISSING

sort(unique(md.era.short.clean$C_postharvest_date_end)) #MISSING
sort(unique(md.era.short.clean$T_postharvest_date_end)) #MISSING

sort(unique(md.era.short.clean$C_postharvest_days_after_storage)) #MISSING
sort(unique(md.era.short.clean$T_postharvest_days_after_storage)) #MISSING

#----------------------------------------------
#---outcome_experimental_design----
#----------------------------------------------
md.era.short.clean<-md.era.short.clean%>%
  mutate(C_out_exp_design=out_exp_design,
         C_out_exp_plot_size=out_exp_plot_size,
         T_out_exp_design=out_exp_design,
         T_out_exp_plot_size=out_exp_plot_size,
  )
# Quick checks
md.era.short.clean %>%
  select(study_id, effect_size_id, 
         C_out_exp_design,
         C_out_exp_plot_size,
         T_out_exp_design,
         T_out_exp_plot_size
         
  ) %>%
  readr::write_csv(file.path(Sys.getenv("USERPROFILE"), "Downloads/era", "md_era_short_clean_out_exp_design_practice.csv"))

sort(unique(md.era.short.clean$C_out_exp_design))
sort(unique(md.era.short.clean$C_out_exp_plot_size))

#=========================
#---product_outcome----
#=========================
md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_product", "T_product"),
  pattern=" & ", replacement = "..")

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_product", "T_product"),
  pattern=", ", replacement = "..")

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_product", "T_product"),
  pattern="*", replacement = "..")

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_product_type", "T_product_type",
           "C_product_subtype","T_product_subtype",
           "C_product_simple","T_product_simple"),
  pattern = "**",replacement = "..")

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("C_econ_inputs", "T_econ_inputs"),
  pattern="; ", replacement = "..")

# ort items within a string alphabetically
md.era.short.clean$C_econ_inputs <- sapply(md.era.short.clean$C_econ_inputs, sort_econ_inputs)
md.era.short.clean$T_econ_inputs <- sapply(md.era.short.clean$T_econ_inputs, sort_econ_inputs)

md.era.short.clean <- md.era.short.clean %>%
  mutate(bio_func_group = case_when(
    grepl("Social Wasp", C_product, fixed = TRUE) ~ "Social Wasp",
    C_product=="Omnivorous and carnivorous nematodes"~ "Omnivorous..Carnivorous",
    C_product=="Paratylenchus thornei"~"Plant-parasitic",
    C_product=="non parasitic nematodes"~"Non-parasitic nematodes",
    C_product=="parasitic nematodes"~"Parasitic nematodes",
    C_product=="Bacterial-feeder nematodes"~"Bacterial-feeder",
    C_product== "Fungal-feeder nematodes"~"Fungal-feeder",
    C_product=="Omnivorous and carnivorous nematodes"~ "Omnivorous..Carnivorous",
    C_product== "Detritivorous micro-arthropods"~"Detritivorous micro-arthropods",
    C_product=="Predatory micro-arthropods"~"Predatory micro-arthropods",
    C_product=="ammonia oxidizing bacteria from bulk soil"~"ammonia oxidizing bacteria from bulk soil",
    C_product=="ammonia oxidizing bacteria from rhizosphere soil"~"ammonia oxidizing bacteria from rhizosphere soil",
    study_id=="AG0089"& out_subindicator_unit%in%c("nodules/plant","mg/plant")~"symbiotic nitrogen-fixing bacteria",
    
    study_id=="NJ0060"& out_subindicator=="Beneficial Organisms"~"Non-parasitic nematodes",
    study_id=="AN0032" & out_subindicator_unit== "log(ammonia oxidizing Bacteria copies/g)"~"Ammonia oxidizers",
    study_id=="AN0032" & out_subindicator_unit== "log(ammonia oxidizing Archaea copies/g)"~"Ammonia oxidizers",
    
    study_id=="AN0032" & out_subindicator_unit== "log(nxra copies/g)"~"Nitrite oxidizers",
    study_id=="AN0032" & out_subindicator_unit== "log(16S copies/g)"~"Nitrite oxidizers",
    
    study_id=="AG0092"& out_subindicator=="Beneficial Organisms"~"symbiotic nitrogen-fixing bacteria",
    study_id=="AG0091"& out_subindicator=="Beneficial Organisms"~"symbiotic nitrogen-fixing bacteria",
    
    study_id=="AC0021"& out_subindicator=="Taxonomic Richness"~"Predators",
    C_product=="Rhizobial Diversity" ~"symbiotic nitrogen-fixing bacteria",
    study_id=="NJ0030"& out_subindicator=="Shannon-Wiener Index"~"symbiotic nitrogen-fixing bacteria",
    study_id==  "AC0012"& out_subindicator=="Pest & Pathogen (Numbers)"~"Pests",
    
    TRUE ~ bio_func_group))

md.era.short.clean <- md.era.short.clean %>%
  mutate(out_subindicator = case_when(
    
    study_id== "AC0082"& out_subindicator==  "Biodiversity"~"Abundance",
    study_id=="AC0105"&C_product %in%c("Bacterial-feeder nematodes","Fungal-feeder nematodes","Omnivorous and carnivorous nematodes")~"Abundance",
    study_id=="SP0016"&C_product=="Total Bacteria"~"Abundance",
    study_id=="SP0016"&C_product=="Total Fungi"~"Abundance",
    study_id=="AC0110" & C_product%in%c("ammonia oxidizing bacteria from bulk soil",
                                        "ammonia oxidizing bacteria from rhizosphere soil")~"Abundance",
    study_id=="AG0089"& out_subindicator_unit=="nodules/plant"~"Abundance",
    study_id=="NJ0069"&out_subindicator== "Beneficial Organisms"~"Abundance",
    study_id=="NJ0060"& out_subindicator=="Beneficial Organisms"~"Abundance",
    study_id=="AN0032" & out_subindicator_unit== "log(ammonia oxidizing Bacteria copies/g)"~"Abundance",
    study_id=="AN0032" & out_subindicator_unit== "log(ammonia oxidizing Archaea copies/g)"~"Abundance",
    study_id==  "AC0012"& out_subindicator=="Pest & Pathogen (Numbers)"~"Abundance",
    
    study_id=="AN0032" & out_subindicator_unit== "log(nxra copies/g)"~"Abundance",
    study_id=="AN0032" & out_subindicator_unit== "log(16S copies/g)"~"Abundance",
    study_id=="AG0092"& out_subindicator=="Beneficial Organisms"~"Abundance",
    study_id=="AG0091"& out_subindicator=="Beneficial Organisms"~"Abundance",
    study_id=="AG0089"& out_subindicator_unit=="mg/plant"~"Nodule biomass",
    
    grepl("Berger-Parker Index", C_product, fixed = TRUE) ~ "Berger-Parker dominance (d)",
    C_product=="Social Wasp - Richness"~"Species Richness",
    C_product=="Spider-Richness Index"~"Species Richness",
    study_id=="EO0130"& out_subindicator==  "Biodiversity"~"Species Richness",
    study_id=="JO0035" &C_product=="Richness"~"Species Richness",
    study_id==  "AG0054"&C_product=="Richness"~"Species Richness",
    
    C_product=="Shannon diversity index"~"Shannon Index",
    C_product=="Shannon Weiner Diversity index"~"Shannon-Wiener Index",
    C_product=="Social Wasp - Shannon-Wiener Index"~"Shannon-Wiener Index",
    study_id=="JO0035" &C_product=="Diversity"~"Shannon-Wiener Index",
    study_id== "NN0545"&out_subindicator=="Beneficial Organisms"~"Shannon-Wiener Index",
      
    C_product=="Spider-Eveness Index"~"Species Evenness",
    study_id=="JO0053" & out_subindicator==   "Evenness"  ~ "Pielou Index",
    study_id=="JO0070"& out_subindicator==  "Evenness"~"Pielou Index",
    study_id=="JO0035" &C_product=="Evenness"~"Pielou Index",
    
    study_id=="EO0130"& out_subindicator==  "Evenness"~"Shannon Evenness Index",
    
    study_id=="JO0070"& out_subindicator==  "Biodiversity"~"Margalef Index",
    study_id=="EO0019"&out_subindicator== "Beneficial Organisms"~"Relative activity",
    
    TRUE ~ out_subindicator))



md.era.short.clean <- md.era.short.clean %>%
  mutate(
    C_product = case_when(
      study_id == "JO0053" & out_subindicator %in% c("Abundance", "Pielou Index", "Shannon-Wiener Index") ~ "Arthropods..Gastropoda..Haplotaxida",
      study_id=="EO0130"& out_subindicator%in%  c("Shannon Evenness Index","Shannon-Wiener Index","Species Richness")~"Vascular plants",
      study_id=="JO0070"& out_subindicator%in% c("Margalef Index","Pielou Index","Shannon Index")~"Striga hermonthica",
      study_id=="JO0035" &out_subindicator%in% c("Species Richness","Shannon-Wiener Index","Pielou Index")~"Lumbricus terrestris..Coptotermes formosanus..Scarabaeus viettei..Lithobius forficatus",
      study_id==  "AG0054"&out_subindicator%in% c("Species Richness","Shannon-Wiener Index")~"Plants (herbaceous)",
      study_id=="AC0105"&C_product %in%c("Bacterial-feeder nematodes","Fungal-feeder nematodes","Omnivorous and carnivorous nematodes")~"Nematodes",
      study_id=="EO0135"&C_product=="Cattle (Meat)"~"Poaceae",
      study_id=="AG0089"& out_subindicator_unit%in%c("nodules/plant","mg/plant")~"Bradyrhizobia",
      study_id== "NN0545"&C_product=="Plantains and Cooking Banana"~"Gammaproteobacteria",
      study_id=="NJ0069"&out_subindicator%in%c("Abundance","Shannon-Wiener Index")~"Oribatida",
      study_id=="NJ0060"& out_subindicator=="Abundance"~"Nematodes",
      study_id=="AN0032" & out_subindicator_unit== "log(ammonia oxidizing Bacteria copies/g)"~"Bacteria",
      study_id=="AN0032" & out_subindicator_unit== "log(ammonia oxidizing Archaea copies/g)"~"Archaea",
      
      study_id=="AN0032" & out_subindicator_unit== "log(nxra copies/g)"~"Nitrobacter",
      study_id=="AN0032" & out_subindicator_unit== "log(16S copies/g)"~"Nitrospira",
      study_id=="AG0092"& out_subindicator=="Abundance"~"Rhizobiales",
      study_id=="AG0091"& out_subindicator=="Abundance"~"Bradyrhizobia",
      study_id=="JO0192"& out_subindicator=="Shannon-Wiener Index"~"Arthropods..Annelida..Mollusca",
      study_id=="EO0019"&out_subindicator== "Relative activity"~"Earthworm",
      study_id=="NJ0030"& out_subindicator=="Shannon-Wiener Index"~"Rhizobiales",
      study_id=="JS0374"& out_subindicator=="Shannon-Wiener Index"~"Plants (herbaceous)",
      study_id=="AC0021"& out_subindicator=="Taxonomic Richness"~"Arthropods",
      study_id=="CJ1012"~"Sheep",
      study_id=="EM1066"~ "Japanese Quail",
      study_id=="JO1014"~"Goat",
      study_id==  "AC0012"& out_subindicator=="Abundance"~"Thrips",
      
      TRUE ~ C_product))%>%
  mutate(
    T_product = case_when(
      study_id == "JO0053" & out_subindicator %in% c("Abundance", "Pielou Index", "Shannon-Wiener Index") ~ "Arthropods..Gastropoda..Haplotaxida",
      study_id=="EO0130"& out_subindicator%in%  c("Shannon Evenness Index","Shannon-Wiener Index","Species Richness")~"Vascular plants",
      study_id=="JO0070"& out_subindicator%in% c("Margalef Index","Pielou Index","Shannon Index")~"Striga hermonthica",
      study_id=="JO0035" &out_subindicator%in% c("Species Richness","Shannon-Wiener Index","Pielou Index")~"Lumbricus terrestris..Coptotermes formosanus..Scarabaeus viettei..Lithobius forficatus",
      study_id==  "AG0054"&out_subindicator%in% c("Species Richness","Shannon-Wiener Index")~"Plants (herbaceous)",

      study_id=="AC0105"&T_product %in%c("Bacterial-feeder nematodes","Fungal-feeder nematodes","Omnivorous and carnivorous nematodes")~"Nematodes",
      study_id=="EO0135"&T_product=="Cattle (Meat)"~"Poaceae",
      study_id=="AG0089"& out_subindicator_unit%in%c("nodules/plant","mg/plant")~"Bradyrhizobia",
      study_id== "NN0545"&T_product=="Plantains and Cooking Banana"~"Gammaproteobacteria",
      study_id=="NJ0069"&out_subindicator%in%c("Abundance","Shannon-Wiener Index")~"Oribatida",
      study_id=="NJ0060"& out_subindicator=="Abundance"~"Nematodes",
      study_id=="AN0032" & out_subindicator_unit== "log(ammonia oxidizing Bacteria copies/g)"~"Bacteria",
      study_id=="AN0032" & out_subindicator_unit== "log(ammonia oxidizing Archaea copies/g)"~"Archaea",
      
      study_id=="AN0032" & out_subindicator_unit== "log(nxra copies/g)"~"Nitrobacter",
      study_id=="AN0032" & out_subindicator_unit== "log(16S copies/g)"~"Nitrospira",
      study_id=="AG0092"& out_subindicator=="Abundance"~"Rhizobiales",
      study_id=="AG0091"& out_subindicator=="Abundance"~"Bradyrhizobia",
      study_id=="JO0192"& out_subindicator=="Shannon-Wiener Index"~"Arthropods..Annelida..Mollusca",
      study_id=="EO0019"&out_subindicator== "Relative activity"~"Earthworm",
      study_id=="NJ0030"& out_subindicator=="Shannon-Wiener Index"~"Rhizobiales",
      study_id=="JS0374"& out_subindicator=="Shannon-Wiener Index"~"Plants (herbaceous)",
      study_id=="AC0021"& out_subindicator=="Taxonomic Richness"~"Arthropods",
      study_id=="CJ1012"~"Sheep",
      study_id=="EM1066"~ "Japanese Quail",
      study_id=="JO1014"~"Goat",
      study_id==  "AC0012"& out_subindicator=="Abundance"~"Thrips",
      
      TRUE ~ T_product))


replacements <- c(
  "ammonia oxidizing bacteria from bulk soil"="Bacteria",
  "ammonia oxidizing bacteria from rhizosphere soil"="Bacteria",
  "bacterial (16S rDNA DGGE)"="Bacteria",
  "Detritivorous micro-arthropods"="Collembola..Oribatida",
  "fungal (ITS DGGE)"="Fungi",
  "Earthworm"= "Earthworms",
  "non parasitic nematodes"="Nematodes",
  "parasitic nematodes"="Nematodes",
  "Paratylenchus thornei"="Pratylenchus thornei",
  "Predatory micro-arthropods"="Gamasina",
  "Social Wasp - Berger-Parker Index"="Wasps",
  "Social Wasp - Richness"="Wasps",
  "Social Wasp - Shannon-Wiener Index"="Wasps",
  "Social Wasp - Total Individuals"="Wasps",
  "Spider-Eveness Index"="Spiders",
  "Shannon-Wiener-Exp 'H'-(Spider)"="Spiders",
  "Spider-Richness Index"="Spiders",
  "Termite" = "Termites",
  "Total Bacteria"="Bacteria",
  "Total Fungi"="Fungi",
  "weeds" ="Weed",

  "Acacia sp"="Acacia sp.",
  "Amaranth (Grain)"="Amaranth Grain",
  "Black oats"="Black Oats",
  "Black Oat"="Black Oats",
  "Black Pepper (Fruit)"="Black Pepper Fruit",
  "Black Pepper (Seed)"="Black Pepper Seed",

  "Broad or Fava Bean"="Fava Bean",
  "Calabash or Bottle Gourd"="Calabash",
  "Calabash (Seed)"="Calabash Seed",
  "Canola (Leaf)"="Canola Leaf",
  "Canola or Rape (Seed)"="Canola Seed",
  "Cassava or Yuca"="Cassava",
  "Castor Seed"="Castor Seeds",

  "Cattle (Meat)"="Cattle Meat",
  "Cattle (Milk)"="Cattle Milk",
  
  "Chicken (Eggs)"= "Chicken Eggs",
  "Chicken (Meat)"="Chicken Meat",
  "Coffee Arabica"="Coffee",
  "Coffee Robusta (Pods)"="Coffee Pods",
  "Coffee (Pods)"="Coffee Pods",
  
  
  "Cocoa or Cacao"="Cocoa",
  "Cocoa (Beans)"="Cocoa Bean",
  "Cocoa (Pods)"="Cocoa Pods Husk",
  
  "Cotton (Seed)"="Cotton Seed",
  "Cotton (Lint or Fibre)"="Cotton Lint",
  "Cowpea (Leaf)"="Cowpea Leaf",
  "Cowpea (Pod)"="Cowpea Pod",
  
  
  "Durum Wheat-Wheat" = "Durum Wheat..Wheat",
  "Faidherbia albida (Wood)" = "Faidherbia albida Wood",
  "Fennel (Oil)"="Fennel Oil",
  "Fennel (Seed)"="Fennel Seed",
  "Gliricidia sepium-Black Pepper-Cardamom" = "Gliricidia sepium..Black Pepper..Cardamom",
  
  "Grape (Wine)"="Grape Wine",
  "Grass Pea..Indian Pea..Blue Sweet Pea..Chickling Pea..White Pea..White Vetch"=
    "Grass Pea",
  "Grevillea robusta-Cardamom"="Grevillea robusta..Cardamom",
  "Groundnut or Peanut"="Groundnut",
  "Groundnut (Pod)"="Groundnut Pod",
  "Goat (Meat)"="Goat Meat",
  "Goat (Milk)"="Goat Milk",
  "Guar Gum or Cluster Bean"="Guar Gum Ground",
  "Jute mallow"="Jute Mallow",
  "Jute Mallow or Nalta Jute"="Jute Mallow",
  "Hibiscus or Roselle (Flowers)"="Hibiscus Flowers",
  "Leucaena leucocephala (Wood)" = "Leucaena leucocephala",
  "Lima"="Lime",
  "Lime..Butter..Sieva or Madagascar Bean"="Common Bean",
  "Maize-Gliricidia sepium" = "Maize..Gliricidia sepium",
  "Maize-Pigeon Pea-Gliricidia sepium" = "Maize..Pigeon Pea..Gliricidia sepium",
  "Millet (Other)" = "Millet",
  "Mung Bean or Green Gram"="Green Gram",
  "Oats"="Oat",
  "Olive (Fruits)"="Olive Fruits",
  "Onion and Shallot (Total Yield)"="Onion",
  "Plantains and Cooking Banana"="Plantain..Cooking Banana",
  "Patula Pine"="Pinus patula",
  "Peas" = "Pea",   
  "Pepper-Gliricidia sp." = "Pepper..Gliricidia sp.",
  "Pepper-Grevillea robusta" = "Pepper..Grevillea robusta",
  "Pigs"="Pig",
  "Rabbit" = "Rabbits",
  "Rape or Canola Leaf"="Canola Leaf",
  "Sheep (Meat)" = "Sheep Meat",
  "Sheep (Milk)" = "Sheep Milk",
  "Sheep (Wool)" = "Sheep Wool",
  "Sunflower (Seed)"="Sunflower Seed",
  "Sugar Beet (Root)"="Sugar Beet Root",
  "Sugar Beet (Sugar)"="Sugar Beet Sugar",
  
  "Sugar Cane"="Sugarcane",
  "Sugarcane (Cane)"="Sugarcane Cane",
  "Sugarcane (Sugar)"="Sugarcane Sugar",
  
  "Taro or Old Cocoyam or Arrowroot"="Taro",
  "Tomato (Total Yield)" = "Tomato",
  "Turkey berry" = "Turkey Berry",
  "Yautia or New Cocoyam"="New Cocoyam",
  "Zucchini..Summer Squash"="Zucchini"
)

for (pat in names(replacements)) {
  md.era.short.clean <- apply_replace_in_cols(
    md.era.short.clean,
    cols        = c("C_product", "T_product"),
    pattern     = pat,
    replacement = replacements[[pat]]
  )
}

sort(unique(md.era.short.clean$C_crop_tree_diversity[md.era.short.clean$study_id=="JO0140"]))
sort(unique(md.era.short.clean$T_crop_tree_diversity[md.era.short.clean$study_id=="JO0140"]))
sort(unique(md.era.short.clean$C_crop_tree_variety[md.era.short.clean$study_id=="JO0140"]))
sort(unique(md.era.short.clean$T_crop_tree_variety[md.era.short.clean$study_id=="JO0140"]))

sort(unique(md.era.short.clean$T_product[md.era.short.clean$study_id=="JO0140"]))
sort(unique(md.era.short.clean$C_product[md.era.short.clean$study_id=="JO0140"]))

## Fix all the studies that analysed capsicum
cols_capsicum_product<-c("T_product",	"C_product")
md.era.short.clean <- md.era.short.clean %>%
  mutate(across(all_of(cols_capsicum_product),
                ~ case_when(
                  study_id == "CJ0151" & .x == "Chili..Hot Peppers"    ~ "Hot Pepper Fresh Fruit",
                  study_id %in% c("DK0034","CJ0186") & .x == "Capsicum or Bell Pepper" ~ "Pepper Fresh Fruit",
                  study_id == "DK0136" & .x == "Pepper (Seed)" ~ "Pepper Dry Fruit",
                  study_id == "EO0019" & .x == "Pepper (Fruit)" ~ "Hot Pepper Fresh Fruit",
                  study_id == "JO0106" & .x == "Pepper (Fruit)" ~ "Chili Pepper Fresh Fruit",
                  study_id == "AC0137" & .x == "Capsicum or Bell Pepper" ~ "Bell pepper",
                  study_id == "CJ0190" & .x == "Capsicum or Bell Pepper" ~ "Pepper Fresh Fruit",
                  study_id == "AG0116" ~ str_replace_all(.x, fixed("Pepper (Seed)"), "Bell pepper"),
                  study_id == "JO0140"& .x == "Capsicum or Bell Pepper" ~ "Bell pepper",
                  .default = .x)))
  
sort(unique(md.era.short.clean$T_product[md.era.short.clean$study_id=="JS0204"]))
sort(unique(md.era.short.clean$C_product[md.era.short.clean$study_id=="JS0204"]))

# Quick checks ----
md.era.short.clean %>%
  select(study_id, effect_size_id, doi,title,
         C_product,C_product_type,C_product_subtype,C_product_simple,C_econ_inputs,
         T_product,T_product_type,T_product_subtype,T_product_simple,T_econ_inputs,
         bio_func_group,
         bio_ground_ref,
         out_subindicator,
         out_subindicator_unit,
         C_data_location,
         C_out_value,
         C_out_var_metric,
         C_out_var_value,
         T_out_value,
         T_out_var_metric,
         T_out_var_value,
         T_data_location
         
         
  ) %>%
  readr::write_csv(file.path(Sys.getenv("USERPROFILE"), "Downloads/era", "md_era_short_clean_out_product.csv"))

#sort(unique(md.era.short.clean$out_subindicator[md.era.short.clean$out_indicator=="Biodiversity"]))
# TO CHECK: out_subindicator- Pest & Pathogen (Losses)
sort(unique(md.era.short.clean$C_product[md.era.short.clean$out_subindicator=="Pest & Pathogen (Losses)"])) 
sort(unique(md.era.short.clean$study_id[md.era.short.clean$out_subindicator=="Pest & Pathogen (Losses)"])) 


sort(unique(md.era.short.clean$C_product)) 
sort(unique(md.era.short.clean$T_product)) 
na_empty_summary["C_product", ] #in v6 17064 missing values; in v24 3150 empty values; in v32 1646; in v46 0
na_empty_summary["T_product", ] #in v6 17064 missing values; in v24 3150 empty values; in v32 1646; in v46 0


unmatched_crops <- bind_rows(
  md.era.short.clean %>% 
    select(product = C_product),
  md.era.short.clean %>%
    select(product = T_product)
) %>%
  # Split compound strings into individual tokens
  mutate(product = str_split(product, fixed(".."))) %>%
  unnest(product) %>%
  mutate(product = str_squish(product)) %>%
  filter(!is.na(product), product != "NA", product != "") %>%
  distinct(product) %>%
  # Left join to the reference to find what's missing
  left_join(
    fomd01.product.new%>% select(Product, Product.Simple),
    by = c("product" = "Product")
  ) %>%
  filter(is.na(Product.Simple)) %>%
  arrange(product)

sort(unique(md.era.short.clean$C_econ_inputs)) 
sort(unique(md.era.short.clean$T_econ_inputs)) 

sort(unique(md.era.short.clean$bio_func_group)) 
sort(unique(md.era.short.clean$bio_ground_ref)) #MISSING FROM ERA
#=========================
#---outcome----
#=========================
md.era.short.clean$out_subindicator <- gsub("Labor Cost" , "Labour Cost" , md.era.short.clean$out_subindicator, fixed = TRUE)

md.era.short.clean <- md.era.short.clean %>%
  mutate(
    out_subindicator= case_when(
      study_id=="JS0232"&out_subindicator==""~"Weight Gain",
      study_id=="LM0227.2"&out_subindicator==""~"Variable Cost",
      TRUE~out_subindicator
  ))%>%
  mutate(
    out_subindicator_unit= case_when(
      study_id=="JS0232"&out_subindicator=="Weight Gain"~"g/d/individual",
      study_id=="LM0227.2"&out_subindicator=="Variable Cost"~"Ksh/kg milk",
      TRUE~out_subindicator_unit
    ))%>%
  
  mutate(
    C_econ_inputs= case_when(
      out_subindicator=="Variable Costs-Animal Feed"~"Animal Feed",
      out_subindicator=="Variable Costs-Electricity"~"Electricity",
      out_subindicator=="Variable Costs-Transport"~"Transport",
      out_subindicator=="Variable Costs-Veterinary"~"Veterinary",
      out_subindicator=="Fixed Cost-Animal housing"~"Animal housing",
      out_subindicator=="Fixed Cost-Animals Purchase"~"Animals Purchase",
      out_subindicator=="Fixed Cost-Equipment"~"Equipment",
      out_subindicator=="Variable Cost"&C_out_value=="2.09"~"Fertilizer",
      TRUE ~ C_econ_inputs))%>%
  mutate(
    T_econ_inputs = case_when(
      
    out_subindicator=="Variable Costs-Animal Feed"~"Animal Feed",
    out_subindicator=="Variable Costs-Electricity"~"Electricity",
    out_subindicator=="Variable Costs-Transport"~"Transport",
    out_subindicator=="Variable Costs-Veterinary"~"Veterinary",
    out_subindicator=="Fixed Cost-Animal housing"~"Animal housing",
    out_subindicator=="Fixed Cost-Animals Purchase"~"Animals Purchase",
    out_subindicator=="Fixed Cost-Equipment"~"Equipment",
    TRUE ~ T_econ_inputs))%>%
  mutate(
    C_out_subindicator_unit=out_subindicator_unit,
    T_out_subindicator_unit=out_subindicator_unit,
    out_soil_depth_l=C_out_soil_depth_l,
    out_soil_depth_u=C_out_soil_depth_u
    
  )


replacements2 <- c(
  "Aboveground Biomass"="Aboveground Carbon Biomass",
  "Apparent N Efficiency"="Nitrogen (Apparent Efficiency Animals Feed)",
  "Belowground Biomass"="Belowground Carbon Biomass",
  "Average Daily Weight Gain"="Weight Gain",
  "Daily Average Weight Gain"="Weight Gain",
  "Nitrogen Apparent Efficiency"="Nitrogen (Apparent Efficiency Animals Feed)",
  "Total Weight Gain"="Weight Gain",
  "Variable Costs-Animal Feed"="Variable Cost",
  "Variable Costs-Electricity"="Variable Cost",
  "Variable Costs-Transport"="Variable Cost",
  "Variable Costs-Veterinary"="Variable Cost",
  "Fixed Cost-Animal housing"="Fixed Cost",
  "Fixed Cost-Animals Purchase"="Fixed Cost",
  "Fixed Cost-Equipment"="Fixed Cost",
  "Final Body Weight Meat Yield"="Meat Yield-Final Body Weight"
)

for (i in seq_along(replacements2)) {
  md.era.short.clean <- apply_replace_in_cols(
    md.era.short.clean,
    cols        = "out_subindicator",
    pattern     = names(replacements2)[i],
    replacement = replacements2[[i]]
  )
}

#Remove irrelevant outcomes (I checked the study)
md.era.short.clean<-md.era.short.clean%>%
  filter(!(study_id=="BO1085"&out_subindicator%in%c(
    "Animal Value",
    "Monetary Private Benefits-Sale of manure",
    "Monetary Private Benefits-Sale of produce"
    
  )))

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("out_wg_start_unit"),
  pattern = "kg",replacement = "Kg")

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("out_wg_start_unit"),
  pattern = "KG",replacement = "Kg")

md.era.short.clean <- apply_replace_in_cols(
  md.era.short.clean,
  cols = c("out_wg_days"),
  pattern = "unspecified",replacement = "Unspecified")

md.era.short.clean <-md.era.short.clean%>%
  mutate(out_subindicator=case_when(
    study_id=="JO0094"&
      effect_size_id%in%c("109855",
                          "109857",
                          "109859",
                          "109861",
                          "109863",
                          "109865",
                          "109867",
                          "109869",
                          "109871",
                          "109873",
                          "109875")~"Gross Margin",TRUE~out_subindicator))
    

md.era.short.clean <- md.era.short.clean %>%
  mutate(dup = duplicated(select(., -effect_size_id))) %>%
  filter(!(dup &
             study_id %in% c("JO0094") &
             out_subindicator %in% c("Gross Return"))) %>%
  select(-dup)

#Remove 353 effect sizes from NM0110
md.era.short.clean <- md.era.short.clean %>%
  filter(!(study_id == "NM0110" &
             effect_size_id %in% as.character(c(
               80502:80511, 80513, 80515:80523, 80525, 80526, 80528:80535,
               80537:80539, 80541:80547, 80549:80552, 80554:80559, 80561:80565,
               80567:80571, 80573:80578, 80580:80583, 80585:80591, 80593:80595,
               80597:80604, 80606, 80607, 80609:80617, 80619, 80621:80630,
               80632, 80634:80645, 80647:80658, 80660:80671, 80673:80684,
               80686:80697, 80699:80711, 80713:80723, 80725:80736, 80738:80749,
               80751:80762, 80764, 80766:80777, 80779:80790, 80792:80803,
               80805:80816, 80818:80829, 80831:80842, 80844:80855, 80857:80868,
               80870:80880, 80882:80894, 80896))))

#Remove 122 effect sizes from AG0123
md.era.short.clean <- md.era.short.clean %>%
  filter(!(study_id == "AG0123" &
             effect_size_id %in% as.character(c(
               119965:119976, 119979:119990, 119993:120004, 120007:120018,
               120021:120032, 120037:120048, 120051:120062, 120065:120076,
               120079:120090, 120093:120104))))

# AG0123 Table 1: days after storage
ag123_days <- c(
  # % grain damage
  "119963"=0,   "119964"=0,   "119977"=49,  "119978"=49,  "119991"=98,  "119992"=98,
  "120005"=147, "120006"=147, "120019"=196, "120020"=196, "120033"=245, "120034"=245,
  "120035"=0,   "120036"=0,   "120049"=49,  "120050"=49,  "120063"=98,  "120064"=98,
  "120077"=147, "120078"=147, "120091"=196, "120092"=196, "120105"=245, "120106"=245)

md.era.short.clean <- md.era.short.clean %>%
  mutate(
    ag_days = unname(ag123_days[as.character(effect_size_id)]),
    C_postharvest_days_after_storage = if_else(study_id == "AG0123" & !is.na(ag_days),
                                               as.character(ag_days), as.character(C_postharvest_days_after_storage)),
    T_postharvest_days_after_storage = if_else(study_id == "AG0123" & !is.na(ag_days),
                                               as.character(ag_days), as.character(T_postharvest_days_after_storage))) %>%
  select(-ag_days)%>%
  
  mutate(
    out_subindicator=case_when(study_id == "AG0123" & out_subindicator=="Pest & Pathogen (Numbers)"~"Abundance",TRUE~out_subindicator),
    
    bio_func_group=case_when(study_id == "AG0123" & out_subindicator=="Abundance"~"Pests",TRUE~bio_func_group),
    
    C_product=case_when(
      study_id == "AG0123" &out_subindicator=="Abundance"&C_data_location=="Figure 5a"~"Sitophilus zeamais",
      study_id == "AG0123" &out_subindicator=="Abundance"&C_data_location=="Figure 5b"~"Tribolium castaneum",
      TRUE~C_product),
    T_product=case_when(
      study_id == "AG0123" &out_subindicator=="Abundance"&C_data_location=="Figure 5a"~"Sitophilus zeamais",
      study_id == "AG0123" &out_subindicator=="Abundance"&C_data_location=="Figure 5b"~"Tribolium castaneum",
      TRUE~T_product))

#Remove 74 more effect sizes from AG0123 (Pest & Pathogen Numbers)
#md.era.short.clean <- md.era.short.clean %>%
# filter(!(study_id == "AG0123" &
#            effect_size_id %in% as.character(c(
#             122070:122079, 122082:122091, 122094:122103, 122106:122115,
#             122120:122127, 122132:122137, 122144:122153, 122156:122165))))

# AG0123 Figures 5a and 5b: keep only control and treatment from the same date
ag5a_dates <- c("122068"="2014-05-29","122073"="2014-05-29",
                "122079"="2014-07-17","122084"="2014-07-17",
                "122090"="2014-09-03","122095"="2014-09-03",
                "122101"="2014-10-15","122106"="2014-10-15",
                "122112"="2014-12-03","122117"="2014-12-03",
                "122168"="2015-02-12","122169"="2015-02-12")
ag5b_keep  <- c("122118","122123","122129","122134","122140","122145",
                "122151","122156","122162","122167","122170","122171")

md.era.short.clean <- md.era.short.clean %>%
  filter(!(study_id == "AG0123" & C_data_location == "Figure 5a" &
             !as.character(effect_size_id) %in% names(ag5a_dates))) %>%
  filter(!(study_id == "AG0123" & C_data_location == "Figure 5b" &
             !as.character(effect_size_id) %in% ag5b_keep)) %>%
  mutate(
    ag_date = unname(ag5a_dates[as.character(effect_size_id)]),
    C_postharvest_date_start = if_else(study_id == "AG0123" & !is.na(ag_date),
                                       ag_date, as.character(C_postharvest_date_start)),
    T_postharvest_date_start = if_else(study_id == "AG0123" & !is.na(ag_date),
                                       ag_date, as.character(T_postharvest_date_start))) %>%
  select(-ag_date)

# Quick checks -----
md.era.short.clean %>%
  select(study_id, effect_size_id, 
         out_subindicator,
         out_indicator,
         out_subpillar,
         out_pillar,
         out_subindicator_unit,
         C_econ_inputs,
         
         T_econ_inputs,
         C_out_subindicator_unit,
         T_out_subindicator_unit,
         out_soil_depth_u,
         out_soil_depth_l,
         out_npv_discount_rate,
         out_npv_econ_period,
         out_wg_start,
         out_wg_start_unit,
         out_wg_days,
         C_data_location,
         C_out_value,
         C_out_var_metric,
         C_out_var_value,
         T_out_value,
         T_out_var_metric,
         T_out_var_value,
         T_data_location
         
  ) %>%
  readr::write_csv(file.path(Sys.getenv("USERPROFILE"), "Downloads/era", "md_era_short_clean_outcome.csv"))

unmatched_subindicator_type<-md.era.short.clean %>%
  left_join(fomd01.outcomes,by=c("out_subindicator"="subindicator"))%>%
  distinct(out_subindicator, subpillar, effect_size_type)%>%
  arrange(effect_size_type)%>%
  filter(is.na(effect_size_type))

sort(unique(md.era.short.clean$out_subindicator_unit))

sort(unique(md.era.short.clean$out_soil_depth_u))
sort(unique(md.era.short.clean$out_soil_depth_l))

sort(unique(md.era.short.clean$out_npv_discount_rate))
sort(unique(md.era.short.clean$out_npv_econ_period))
sort(unique(md.era.short.clean$out_wg_start))
sort(unique(md.era.short.clean$out_wg_start_unit))
sort(unique(md.era.short.clean$out_wg_days))

#=========================
#---outcome_value----
#=========================
#TO CHECK: I think the missing value for these C_out_value_metric should be efficiency index.
#Nitrogen Agronomic Efficiency
#Nitrogen Use Efficiency (ARE AGB) ->should be remove because effect size cannot be calculated without a C mean value
#Nitrogen Use Efficiency (ARE Product)-> AC0065 was removed because effect size cannot be calculated without a C mean value
#Nitrogen Use Efficiency (PNB Product)->should be remove because effect size cannot be calculated without a C mean value
#Phosphorus Agronomic Efficiency ->should be remove because effect size cannot be calculated without a C mean value

md.era.short.clean$C_out_value_metric <- gsub("mean", "Mean", md.era.short.clean$C_out_metric, fixed = TRUE)
md.era.short.clean$T_out_value_metric <- gsub("mean", "Mean", md.era.short.clean$T_out_metric, fixed = TRUE)

names(md.era.short.clean)
#There are rows with   C_out_var_metric==SE (Standard Error) & C_out_var_value<0
#That is not possible, code to convert SE to positive values
#I checked the studies one by one to be sure the values should be possitive
md.era.short.clean<-md.era.short.clean %>%
  mutate(
    C_out_value=case_when(study_id%in%c("CJ0039","CJ0014")&grepl("Yield",out_subindicator)&
                            C_out_value< 0~C_out_value*-1, TRUE~C_out_value),
    T_out_value=case_when(study_id%in%c("CJ0039","CJ0014")&grepl("Yield",out_subindicator)&
                            T_out_value< 0~T_out_value*-1, TRUE~T_out_value),
    C_out_var_value = if_else(C_out_var_metric == "SE (Standard Error)" & C_out_var_value < 0,
                                   C_out_var_value * -1,
                                   C_out_var_value),
    T_out_var_value = if_else(T_out_var_metric == "SE (Standard Error)" & T_out_var_value < 0,
                                   T_out_var_value * -1,
                                   T_out_var_value) )%>%
  mutate(T_out_year=case_when(
    study_id=="NN0489"&out_subindicator=="Crop Yield"&T_out_value ==12.7~"2016",
    study_id=="NN0489"&out_subindicator=="Crop Yield"&T_out_value ==13.8~"2017",
    TRUE~T_out_year))%>%
  mutate(C_out_year=case_when(
    study_id=="NN0489"&out_subindicator=="Crop Yield"&T_out_value ==12.7~"2016",
    study_id=="NN0489"&out_subindicator=="Crop Yield"&T_out_value ==13.8~"2017",
    TRUE~C_out_year))%>%
    
  mutate(T_out_value=case_when(
    study_id=="HK0007"&out_subindicator=="Animal Mortality"&is.na(T_out_value)~0,
    study_id=="NN0489"&out_subindicator=="Crop Yield"&T_out_value %in%c(12.7,13.8)~T_out_var_value,
    TRUE~T_out_value))%>%
  mutate(T_out_var_metric=case_when(
    study_id=="HK0007"&out_subindicator=="Animal Mortality"&T_out_var_metric==""~"Unspecified",
    TRUE~T_out_var_metric))%>%
  mutate(T_out_var_value=case_when(
    study_id=="HK0007"&out_subindicator=="Animal Mortality"&is.na(T_out_var_value)~0,
    study_id=="NN0489"&out_subindicator=="Crop Yield"&T_out_year =="2016"~12.7,
    study_id=="NN0489"&out_subindicator=="Crop Yield"&T_out_year =="2017"~13.8,
    TRUE~T_out_var_value))%>%
  mutate(C_out_value=case_when(
    study_id=="NN0489"&out_subindicator=="Crop Yield"&C_out_value %in%c(12.7,13.8)~C_out_var_value,
    TRUE~C_out_value))%>%
  mutate(C_out_var_value=case_when(
    study_id=="NN0489"&out_subindicator=="Crop Yield"&C_out_year =="2016"~12.7,
    study_id=="NN0489"&out_subindicator=="Crop Yield"&C_out_year =="2017"~13.8,
    TRUE~C_out_var_value))


#I checked the papers "AC0172", "CJ0187", "CJ0123","JO0096"
#Phosphorus Agronomic Efficiency 
#Nitrogen Use Efficiency (PNB Product)
#Nitrogen Use Efficiency (ARE AGB) 
#Nitrogen Agronomic Efficiency->"CJ0032","CJ0158","JO0065
#should be remove because there is no mean for Control, effect size cannot be calculated
md.era.short.clean<-md.era.short.clean%>%
  filter(!(out_subindicator=="Phosphorus Agronomic Efficiency"))%>%
  filter(!(out_subindicator=="Nitrogen Use Efficiency (PNB Product)"))%>%
  filter(!(out_subindicator=="Nitrogen Use Efficiency (ARE AGB)"))%>%
  filter(!(study_id%in%c("AC0065","CJ0032","CJ0158","JO0065","JO0096")&
             out_subindicator=="Nitrogen Agronomic Efficiency"))%>%
  filter(!(study_id=="AC0065"&out_subindicator=="Nitrogen Use Efficiency (ARE Product)"))


  
md.era.short.clean<-md.era.short.clean%>%
  mutate(C_fert_subpractice=case_when(
    study_id%in%c("CJ0158","CJ0187",
                  "CJ0039","JO0096")~"No Fertilizers Applied",
    study_id=="SA0007"&C_fert_subpractice==""~"No Fertilizers Applied",
    
    TRUE~C_fert_subpractice))%>%
  mutate(T_fert_subpractice=case_when(
    study_id%in%c("CJ0158")~"Inorganic N Inputs",
    
    study_id%in%c("CJ0039","SA0007")&T_fert_subpractice==""~"No Fertilizers Applied",
    
    TRUE~T_fert_subpractice))
  
  
md.era.short.clean<-md.era.short.clean%>%
  mutate(C_out_value=case_when(
    out_subindicator=="Land Equivalent Ratio"&is.na(C_out_value)~1,
    TRUE~C_out_value))
  
md.era.short.clean<-md.era.short.clean%>%
  mutate(
    C_out_var_value=as.character(C_out_var_value),
    C_out_var_value=case_when(is.na(C_out_var_value)&C_out_var_metric=="Unspecified"~"Unspecified",TRUE~C_out_var_value),
    T_out_var_value=as.character(T_out_var_value),
    T_out_var_value=case_when(is.na(T_out_var_value)&T_out_var_metric=="Unspecified"~"Unspecified",TRUE~T_out_var_value))

#Remove duplicate rows, i checked
md.era.short.clean<-md.era.short.clean%>%
  filter(!(effect_size_id%in%c(
    "64648",
    "64650",
    "64652",
    "64636",
    "64638",
    "64640"
    
  )))%>%
  filter(!(study_id=="DM0025"&out_subindicator=="Crop Yield"&T_data_location=="Table 5"))%>%
  filter(!(study_id=="AC0138"))%>%
  filter(!(study_id=="EM1100"))


library(data.table)

# JS0278  Gebrekidan 2003  SE of each mean from the 4 replicate yields (Tables 1-4)
reps <- fread(text = "
site,code,fert,r1,r2,r3,r4
A,FBP,0F,3169,3153,3090,3231
A,OTR-ORP,0F,2871,3192,2933,3106
A,OTR-IFP,0F,3608,3537,3647,3443
A,CTR-ORP,0F,3396,3373,3490,3467
A,CTR-IFP,0F,4118,3655,3796,3773
A,FBP,NP,3960,4024,3796,3984
A,OTR-ORP,NP,4188,4055,4055,4251
A,OTR-IFP,NP,4878,4839,4549,4565
A,CTR-ORP,NP,4643,4282,4094,4353
A,CTR-IFP,NP,5427,5247,5192,5349
B,FBP,0F,1608,1624,1616,1788
B,OTR-ORP,0F,1859,2071,1945,1796
B,OTR-IFP,0F,2290,2196,2424,2722
B,CTR-ORP,0F,2173,2141,2298,2110
B,CTR-IFP,0F,2220,2157,2424,2267
B,FBP,NP,2408,2494,2729,2722
B,OTR-ORP,NP,2800,2824,2800,2941
B,OTR-IFP,NP,3176,3302,3373,3247
B,CTR-ORP,NP,2933,3122,3067,3184
B,CTR-IFP,NP,3851,3733,3875,3914")

se_tab <- reps[, .(
  site_key  = site,
  trt_key   = paste(code, fert),
  mean_reps = rowMeans(.SD),
  se        = round(apply(.SD, 1, sd) / sqrt(4), 1)
), .SDcols = r1:r4]

# A = Entisols (Hirna Station), B = Vertisols (Hirna Station B).
# Soil is taken from C_site_id; treatment from the description without its A-/B- prefix
# (the Vertisol 0F arms are labelled "A-" in C_subpractice_description_raw).
js <- as.data.table(md.era.short.clean)[study_id == "JS0278"]
js[, site_key  := fifelse(C_site_id == "Alemaya University Hirna Station B", "B", "A")]
js[, C_trt_key := sub("^[AB]-", "", C_subpractice_description_raw)]
js[, T_trt_key := sub("^[AB]-", "", T_subpractice_description_raw)]

js <- merge(js, se_tab[, .(site_key, C_trt_key = trt_key, C_se = se, C_mean_reps = mean_reps)],
            by = c("site_key", "C_trt_key"), all.x = TRUE, sort = FALSE)
js <- merge(js, se_tab[, .(site_key, T_trt_key = trt_key, T_se = se, T_mean_reps = mean_reps)],
            by = c("site_key", "T_trt_key"), all.x = TRUE, sort = FALSE)

js[, `:=`(
  C_out_var_metric = "SE (Standard Error)",
  C_out_var_value  = as.character(C_se),
  T_out_var_metric = "SE (Standard Error)",
  T_out_var_value  = as.character(T_se)
)]

md.era.short.clean <- md.era.short.clean %>%
  filter(study_id != "JS0278") %>%
  bind_rows(as_tibble(js))

md.era.short.clean %>%
  filter(study_id == "JS0278") %>%
  count(C_out_var_metric, T_out_var_metric, is.na(C_out_var_value), is.na(T_out_var_value))

md.era.short.clean <- md.era.short.clean %>%
  select(-any_of(c("site_key", "C_trt_key", "T_trt_key", "C_se", "T_se", "C_mean_reps", "T_mean_reps")))

md.era.short.clean <- md.era.short.clean %>%
  mutate(
    C_out_subindicator_unit=case_when(
      study_id=="AC0158"&out_subindicator%in%c("Crop Yield","Biomass Yield")~"kg/ha",
      TRUE~C_out_subindicator_unit),
    T_out_subindicator_unit=case_when(
      study_id=="AC0158"&out_subindicator%in%c("Crop Yield","Biomass Yield")~"kg/ha",
      TRUE~T_out_subindicator_unit),
    C_out_value=case_when(
      study_id=="AC0158"&C_out_value==9.8~9800,
      study_id=="AC0158"&C_out_value==18.105~18105,
      TRUE~C_out_value),
    T_out_value=case_when(
      study_id=="AC0158"&T_out_value==9.671~9671,
      study_id=="AC0158"&T_out_value==17.827~17827,
      TRUE~T_out_value))


# Quick checks ----
md.era.short.clean %>%
  select(study_id, effect_size_id, authors, title,country,
          site_id,
         C_fert_subpractice,
         T_fert_subpractice,
         out_subindicator,
         C_out_value_metric,
         C_out_value,
         C_out_var_metric,
         C_out_var_value,
         #C_out_var_value_l,
         #C_out_var_value_u,
         C_out_sample_size,
         C_data_location,
         T_out_value_metric,
         T_out_value,
         T_out_var_metric,
         T_out_var_value,
         #T_out_var_value_l,
         #T_out_var_value_u,
         T_out_sample_size,
         T_data_location
         #out_comparison_id
         
  ) %>%
  readr::write_csv(file.path(Sys.getenv("USERPROFILE"), "Downloads/era", "md_era_short_clean_outcome_value.csv"))

sort(unique(md.era.short.clean$C_out_value_metric))
sort(unique(md.era.short.clean$T_out_value_metric))

sort(unique(md.era.short.clean$C_out_value))
sort(unique(md.era.short.clean$T_out_value))

sort(unique(md.era.short.clean$C_out_var_metric))
sort(unique(md.era.short.clean$T_out_var_metric))

sort(unique(md.era.short.clean$C_out_var_value))
sort(unique(md.era.short.clean$T_out_var_value))

#Explanation from Lolita
#C_out_value / T_out_value and C_out_sample_size / T_out_sample_size: 
#the blanks here are genuine gaps in the source papers, not a processing error. 
#For the missing outcome values it's only 9 studies, and they're all ratio/efficiency results 
#(Land Equivalent Ratio, Nitrogen/Phosphorus Agronomic Efficiency) that don't have a control value by definition. 
#Overall the outcome data is about 99.5% complete
sort(unique(md.era.short.clean$out_subindicator[is.na(md.era.short.clean$C_out_value)])) 

nrow(md.era.short.clean[md.era.short.clean$C_out_value == "", ]) #1070 missing C_out_value values
nrow(md.era.short.clean[md.era.short.clean$T_out_value == "", ]) #0 missing T_out_value values
sort(unique(md.era.short.clean$out_subindicator[is.na(md.era.short.clean$C_out_value)]))
prueba<-md.era.short.clean%>%
  filter(out_subindicator%in%
           c("Nitrogen Agronomic Efficiency"   ,     
              "Nitrogen Use Efficiency (ARE AGB)" ,    "Nitrogen Use Efficiency (ARE Product)",
             "Nitrogen Use Efficiency (PNB Product)", "Phosphorus Agronomic Efficiency"   ))%>%
  select(study_id, effect_size_id, 
         out_subindicator,
         C_out_value_metric,
         C_out_value,
         C_out_var_metric,
         C_out_var_value,
        
         C_out_sample_size,
         C_data_location,
         T_out_value_metric,
         T_out_value,
         T_out_var_metric,
         T_out_var_value,
         T_out_sample_size,
         T_data_location
        )


sort(unique(md.era.short.clean$C_out_var_metric))
sort(unique(md.era.short.clean$T_out_var_metric))
nrow(md.era.short.clean[md.era.short.clean$C_out_var_metric == "", ]) #in v50 147338; V52 130425
nrow(md.era.short.clean[md.era.short.clean$T_out_var_metric == "", ]) # in v50 146993; V52 130275


sort(unique(md.era.short.clean$C_out_var_value))
sort(unique(md.era.short.clean$T_out_var_value))
nrow(md.era.short.clean[md.era.short.clean$C_out_var_value == "", ]) #183075; in v32 183067; v52 130425
nrow(md.era.short.clean[md.era.short.clean$T_out_var_value == "", ])#182988; in v32 182996; v52 130275

sort(unique(md.era.short.clean$C_out_sample_size))
sort(unique(md.era.short.clean$T_out_sample_size))
na_empty_summary["C_out_sample_size", ] #in v6 17064 missing values; in v24 16896; in v32 12722; v52 12054
na_empty_summary["T_out_sample_size", ] #in v6 17064 missing values; in v24 16896; in v32 12722; v52 12054

sort(unique(md.era.short.clean$C_data_location))
sort(unique(md.era.short.clean$T_data_location))

#=========================
#---ler_outcome_value----
#=========================
md.era.short.clean<-md.era.short.clean%>%
  mutate(ler_value_total= case_when(
    out_subindicator=="Land Equivalent Ratio"~T_out_value,
    TRUE~NA))%>%
  mutate(ler_var_value_total=case_when(
    out_subindicator=="Land Equivalent Ratio"~T_out_var_value,
    TRUE~NA))

md.era.short.clean<-md.era.short.clean%>%
  mutate(ler_comparison_id =if_else(
    study_id=="LM0279"&
      out_subindicator == "Land Equivalent Ratio",  out_comparison_id, NA_character_))

sort(unique(md.era.short.clean$ler_comparison_id[md.era.short.clean$study_id=="LM0279"]))

#C_intercrop_subpractice=="Monoculture"&T_intercrop_subpractice
#"Green Manure"
#"Double Cropping"
#"Intercrop"

#C_product==T_product

#out_subindicator%in%c("Biomass Yield" ,"Crop Residue Yield" ,"Crop Yield"  )

#paste(study_id, 
      #Location
#    T_site_id, T_site_admin, T_site_agg, T_site_type,
#  T_site_latlong_type, T_site_latitude, T_site_longitude, T_site_buffer, T_site_key,
      #experiment_time
#  time_year_start,time_year_end,time_season,
      #
#  T_crop_tree_diversity,
      #Practice
#  T_intercrop_subpractice,
      
#  out_subindicator, out_indicator, out_subpillar, out_pillar,
      #bio_func_group, bio_ground_ref,
      #out_soil_depth_l, out_soil_depth_u,
      #out_npv_discount_rate, out_npv_econ_period,
      #out_wg_start, out_wg_start_unit, out_wg_days,
      #out_agg_stat,
      
#  out_year, C_out_year_start, T_out_year_start,
#  C_out_year_end, T_out_year_end,
#  replicate_index, sep = "/")

sort(unique(md.era.short.clean$T_intercrop_subpractice))

sort(unique(md.era.short.clean$out_subindicator[md.era.short.clean$out_indicator=="Product Yield"]))
#[1] "Biomass Yield"                       "Crop Residue Yield"                  "Crop Yield"                         

sort(unique(md.era.short.clean$out_indicator))
# Quick checks ----
md.era.short.clean %>%
  #filter(study_id=="AC0002")%>%
  readr::write_csv(file.path(Sys.getenv("USERPROFILE"), "Downloads/era", "md_era_short_clean_ler_outcome_value.csv"))%>%
  select(study_id, effect_size_id,
         C_product, T_product,
         out_subindicator,
         C_out_value, T_out_value,
         C_out_sample_size, T_out_sample_size,
         # site
         T_country,T_site_id, T_site_admin, T_site_agg, T_site_type,
         T_site_latlong_type, T_site_latitude, T_site_longitude,
         T_site_buffer, T_site_key,
         #experiment_time
         time_year_start,time_year_end,time_season,
         # timing
         #out_year,
         C_out_year_start,T_out_year_start,
         C_out_year_end,T_out_year_end,
         C_out_season_start, T_out_season_start,
         out_season_end,
       C_crop_tree_diversity,T_crop_tree_diversity,
         
      
         C_intercrop_subpractice,T_intercrop_subpractice,
         C_agrof_subpractice,T_agrof_subpractice,

         out_subindicator,
         C_out_value_metric,C_out_value,
         C_out_var_metric,C_out_var_value,
         C_out_sample_size,C_data_location,
         T_out_value_metric,T_out_value,T_out_var_metric,T_out_var_value,
         T_out_sample_size,T_data_location,
         #out_comparison_id, #MISSING FROM ERA
         #pler_value, #no partial ler in ERA
         #pler_var_value,#no partial ler in ERA
         ler_value_total,ler_var_value_total
         #ler_comparison_id
         
  ) %>%
  readr::write_csv(file.path(Sys.getenv("USERPROFILE"), "Downloads/era", "md_era_short_clean_ler_outcome_value.csv"))

sort(unique(md.era.short.clean$C_intercrop_subpractice))
sort(unique(md.era.short.clean$T_intercrop_subpractice))

#=========================
#---outcome_time----
#=========================
md.era.short.clean<-md.era.short.clean%>%
  mutate(out_year=C_out_year)


md.era.short.clean<-md.era.short.clean%>%
  mutate(across(all_of(c("C_out_year_start","T_out_year_start")),
                ~ case_when(
                  study_id== "DM0025"~"2014",

                  .default = .x)))%>%
  mutate(across(all_of(c("C_out_year_end","T_out_year_end")),
                ~ case_when(
                  study_id== "DM0025"~"2017",

                  .default = .x)))

library(dplyr); library(stringr); library(purrr)

# All years in the time part of out_comparison_id (3rd field)
get_years <- function(x) {
  # split seasons "2010/11" or "2010-11" -> 2010 and 2011 ("1999/00" -> 1999 and 2000)
  m <- str_match_all(x, "(?<!\\d)((?:19|20)\\d{2})[/-](\\d{2})(?!\\d)")[[1]]
  split_end <- if (nrow(m)) {
    s <- as.integer(m[, 2]); e <- (s %/% 100) * 100 + as.integer(m[, 3])
    if_else(e < s, e + 100L, e)
  } else integer(0)
  # 4-digit years only, so ERA's "99999" (no year) is skipped
  c(as.integer(str_extract_all(x, "(?<!\\d)(?:19|20)\\d{2}(?!\\d)")[[1]]), split_end)
}

yr <- md.era.short.clean %>%
  distinct(out_comparison_id) %>%
  mutate(time_field = str_split_i(out_comparison_id, "\\|", 3),
         yrs  = map(time_field, get_years),
         ymin = map_int(yrs, ~ if (length(.x)) min(.x) else NA_integer_),
         ymax = map_int(yrs, ~ if (length(.x)) max(.x) else NA_integer_)) %>%
  transmute(out_comparison_id,
            new_year       = if_else(ymin == ymax, as.character(ymin), NA_character_),
            new_year_start = if_else(ymin <  ymax, as.character(ymin), NA_character_),
            new_year_end   = if_else(ymin <  ymax, as.character(ymax), NA_character_))


md.era.short.clean <- md.era.short.clean %>%
  left_join(yr, by = "out_comparison_id") %>%
  mutate(out_year_start = C_out_year_start,
         out_year_end   = C_out_year_end,
         todo = (is.na(out_year)|out_year=="") &
           (is.na(out_year_start)|out_year_start=="") &
           (is.na(out_year_end)|out_year_end==""),
         out_year       = if_else(todo & !is.na(new_year),       new_year,       out_year),
         out_year_start = if_else(todo & !is.na(new_year_start), new_year_start, out_year_start),
         out_year_end   = if_else(todo & !is.na(new_year_end),   new_year_end,   out_year_end)) %>%
  select(-starts_with("new_"), -todo)

# out_year with several years -> out_year_start / out_year_end, out_year empty
multi <- md.era.short.clean %>%
  distinct(out_year) %>%
  mutate(yrs = map(str_extract_all(out_year, "(?<!\\d)(?:19|20)\\d{2}(?!\\d)"), ~ unique(as.integer(.x)))) %>%
  filter(map_int(yrs, length) >= 2) %>%
  transmute(out_year,
            ys = map_chr(yrs, ~ as.character(min(.x))),
            ye = map_chr(yrs, ~ as.character(max(.x))))

md.era.short.clean <- md.era.short.clean %>%
  left_join(multi, by = "out_year") %>%
  mutate(out_year_start = if_else(!is.na(ys) & (is.na(out_year_start) | out_year_start == ""), ys, out_year_start),
         out_year_end   = if_else(!is.na(ye) & (is.na(out_year_end)   | out_year_end   == ""), ye, out_year_end),
         out_year       = if_else(!is.na(ys), "", out_year)) %>%
  select(-ys, -ye)

md.era.short.clean %>% filter(study_id=="EO0131") %>% count(out_year, out_year_start, out_year_end)

sort(unique(md.era.short.clean$out_year))
sort(unique(md.era.short.clean$out_year_start))
sort(unique(md.era.short.clean$out_year_end))
  
# Quick checks----
sort(unique(md.era.short.clean$C_out_agg_stat))
sort(unique(md.era.short.clean$T_out_agg_stat))

sum(md.era.short.clean$C_out_agg_stat != md.era.short.clean$T_out_agg_stat, na.rm = TRUE)
#[1] 22

sort(unique(md.era.short.clean$out_year))

sum(md.era.short.clean$C_out_year != md.era.short.clean$T_out_year, na.rm = TRUE)
#0

sort(unique(md.era.short.clean$C_out_year_start))
sort(unique(md.era.short.clean$T_out_year_start))

sum(md.era.short.clean$C_out_year_start != md.era.short.clean$T_out_year_start, na.rm = TRUE)
#[1] 12183

sort(unique(md.era.short.clean$C_out_year_end))
sort(unique(md.era.short.clean$T_out_year_end))

sum(md.era.short.clean$C_out_year_end != md.era.short.clean$T_out_year_end, na.rm = TRUE)
#[1] 12353

sort(unique(md.era.short.clean$C_out_season_start))
sort(unique(md.era.short.clean$T_out_season_start))

sum(md.era.short.clean$C_out_season_start != md.era.short.clean$T_out_season_start, na.rm = TRUE)
#[1] 0

sort(unique(md.era.short.clean$out_season_end))

#Remove rows from study_id=="AN0105" and add the fixed ones
#Remove rows from AN0105 and JO0114 and add the fixed ones
an0105<-read_xlsx(file.path(path.era, "AN0105.xlsx"), sheet = "Sheet1", col_types = "text")
an0105<-an0105%>%
  mutate(effect_size_id=case_when(
    out_subindicator=="Milk Yield"&as.numeric(C_out_value)==0.7&as.numeric(T_out_value)==0.8~"115370",
    out_subindicator=="Milk Yield"&as.numeric(C_out_value)==0.7&as.numeric(T_out_value)==0.9~"115371",
    out_subindicator=="Milk Yield"&as.numeric(C_out_value)==1.1&as.numeric(T_out_value)==1.3~"115372",
    out_subindicator=="Milk Yield"&as.numeric(C_out_value)==1.1&as.numeric(T_out_value)==1.6~"115373",
    TRUE~effect_size_id))

JO0114<-read_xlsx(file.path(path.era, "JO0114.xlsx"), sheet = "Sheet1", col_types = "text")%>%
  mutate(effect_size_id = sub("^MD_Rosen_24_Effec_Sc_", "", effect_size_id))%>%
  group_by(effect_size_id)%>%
  mutate(effect_size_id = paste0(effect_size_id, "_", row_number()))%>%
  ungroup()

HK0240<-read_xlsx(file.path(path.era, "HK0240.xlsx"), sheet = "Sheet1", col_types = "text")%>%
  mutate(effect_size_id = paste0(sub("^MD_Rosen_24_Effec_Sc_", "", effect_size_id), "_HK0240"))

# turn effect_size_id into text in the working data (writes 100000 in full, not 1e+05)
md.era.short.clean <- md.era.short.clean %>%
  mutate(effect_size_id = format(effect_size_id, scientific = FALSE, trim = TRUE))

fix<-bind_rows(an0105, JO0114,HK0240)
# give the fixed rows the same column types as the working data (but keep effect_size_id as text)
for (cc in setdiff(intersect(names(fix), names(md.era.short.clean)), "effect_size_id")) {
  if (is.numeric(md.era.short.clean[[cc]])) fix[[cc]] <- as.numeric(fix[[cc]])
  if (is.logical(md.era.short.clean[[cc]])) fix[[cc]] <- as.logical(fix[[cc]])
}

md.era.short.clean<-md.era.short.clean%>%
  filter(!study_id %in% c("AN0105","JO0114","HK0240"))%>%
  bind_rows(fix)

#-----------------------------------------------
#---- Match with 01_FOMD_ontologies ----
#-----------------------------------------------
library(tibble)
library(purrr)

#=========================
#---outcome----
#=========================
#--- Reclassifying out_subindicator as out_indicator
md.era.short.clean <- apply_lookup_ontologies_ERA(
  df        = md.era.short.clean,
  ref       = fomd01.outcomes,
  key_col   = "subindicator",
  value_col = "indicator",
  src_col   = "out_subindicator",
  new_col   = "out_indicator"
)

# Quick checks
sort(unique(md.era.short.clean$out_subindicator))
sort(unique(md.era.short.clean$out_indicator))

#--- Reclassifying out_subindicator as out_subpillar
md.era.short.clean <- apply_lookup_ontologies_ERA(
  df        = md.era.short.clean,
  ref       = fomd01.outcomes,
  key_col   = "subindicator",
  value_col = "subpillar",
  src_col   = "out_subindicator",
  new_col   = "out_subpillar"
)

# Quick checks
sort(unique(md.era.short.clean$out_subindicator))
sort(unique(md.era.short.clean$out_subpillar))

sort(unique(md.era.short.clean$out_subindicator[md.era.short.clean$out_subpillar==""]))
sort(unique(md.era.short.clean$out_subindicator[is.na(md.era.short.clean$out_subpillar)]))

#--- Reclassifying out_subindicator as out_pillar
md.era.short.clean <- apply_lookup_ontologies_ERA(
  df        = md.era.short.clean,
  ref       = fomd01.outcomes,
  key_col   = "subindicator",
  value_col = "pillar",
  src_col   = "out_subindicator",
  new_col   = "out_pillar"
)

sort(unique(md.era.short.clean$out_subindicator))
sort(unique(md.era.short.clean$out_pillar))
sort(unique(md.era.short.clean$out_subindicator[md.era.short.clean$out_pillar==""]))
sort(unique(md.era.short.clean$out_subindicator[is.na(md.era.short.clean$out_pillar)]))

#--- Reclassifying out_subindicator as out_domain
md.era.short.clean <- apply_lookup_ontologies_ERA(
  df        = md.era.short.clean,
  ref       = fomd01.outcomes,
  key_col   = "subindicator",
  value_col = "domain",
  src_col   = "out_subindicator",
  new_col   = "out_domain"
)

sort(unique(md.era.short.clean$out_domain))
sort(unique(md.era.short.clean$out_pillar))
sort(unique(md.era.short.clean$out_subindicator[md.era.short.clean$out_pillar==""]))
sort(unique(md.era.short.clean$out_subindicator[is.na(md.era.short.clean$out_pillar)]))

#--- Reclassifying out_subindicator as out_domain
md.era.short.clean <- apply_lookup_ontologies_ERA(
  df        = md.era.short.clean,
  ref       = fomd01.outcomes,
  key_col   = "subindicator",
  value_col = "sub_domain",
  src_col   = "out_subindicator",
  new_col   = "out_subdomain"
)

sort(unique(md.era.short.clean$out_subdomain))
sort(unique(md.era.short.clean$out_pillar))
sort(unique(md.era.short.clean$out_subindicator[md.era.short.clean$out_pillar==""]))
sort(unique(md.era.short.clean$out_subindicator[is.na(md.era.short.clean$out_pillar)]))

#==========================================================
# Unselect unnecessary columns
#==========================================================
source(file.path(path.metadata.effectsize, "fomd_fun/fun_pairing_CT.R"))
list(
  only_in_md.era.short.clean = setdiff(names(md.era.short.clean), fomd10.cols),   # produced by a branch, but not in the 10_ schema — will get silently dropped by select(any_of(fomd10.cols))
  only_in_fomd10_schema   = setdiff(fomd10.cols, names(md.era.short.clean))    # expected by the schema, but no branch currently produces it — will end up entirely missing/empty in the final output
)

#--- Clean columns
# columns missing in md.era.short.clean
missing_cols <- setdiff(fomd10.cols, names(md.era.short.clean))
missing_cols

# add missing columns as NA
md.era.clean <- md.era.short.clean

for (col in missing_cols) {
  md.era.clean[[col]] <- NA
}

# keep only columns in fomd10.cols, in the same order
md.era.clean <- md.era.clean[, fomd10.cols, drop = FALSE]

md.era.clean<-md.era.clean%>%
  select(any_of(fomd10.cols))

names(md.era.clean)

md.era.clean<-md.era.clean%>%
  mutate(effect_size_id = paste0("MD_Rosen_24_Effec_Sc_", effect_size_id))

fomd04<-read_xlsx(file.path(path.metadata.structure,"04_FOMD_screening.xlsx"))
  
readr::write_csv(md.era.clean, paste0(path.metadata, "/04.added_to_06_FOMD_metadata_original_long/added_to_10_MD_Rosen_24_Effec_Sc.csv"))

readr::write_csv(md.era.clean, paste0(path.metadata.effectsize, "/02.fomd10_formated/fomd10_formated_MD_Rosen_24_Effec_Sc.csv"))

