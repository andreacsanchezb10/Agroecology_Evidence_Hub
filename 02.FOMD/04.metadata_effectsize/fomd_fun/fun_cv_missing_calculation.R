library(dplyr)
library(mice) 

# ------------------------------------------------------------------------
# Goal: some studies don't report a standard deviation (SD). We can't
# compute their precision without one. The fix (Nakagawa et al. 2023,
# Ecology Letters) is to calculate an average CV (= SD / mean) from the
# studies that DO have an SD, and use that average to fill the gap.
#
# Equations used (Nakagawa et al. 2023, Table 1):
#   lnRR = log(m1/m2) + 0.5 * (cv2^2/C_n - cv1^2/T_n)
#   var  = cv1^2/T_n + cv2^2/C_n + cv1^4/(2*T_n^2) + cv2^4/(2*C_n^2)
# where 1 = treatment, 2 = control, T_n/C_n = replicate counts per group.
# ------------------------------------------------------------------------


# ----------------------------------------------------------------------
# Define here which columns define a "group" within which CV is averaged.
# Studies in the same group are assumed to have similar variability.
#
# Each rule = a set of outcomes (out_subindicator values) + the grouping
# variables for Treatment's average CV (grouping_vars_t) and Control's
# average CV (grouping_vars_c) separately — they don't have to match,
# e.g. Biodiversity groups each side by its own system_type.
# Add as many rules as you need. Order doesn't matter.
# ----------------------------------------------------------------------
outcome_grouping_rules <- list(
  list(
    #---- out_indicator=="Product Yield" ----
    outcomes        = c(
      "Crop Yield", "Biomass Yield","Egg Yield","Meat Yield","Milk Yield",
      "Other Animal Product Yield","Reproductive Yield", "Weight Gain"),
    grouping_vars_t = c("C_product_simple","T_product_simple", "out_subindicator"),
    grouping_vars_c = c("C_product_simple","T_product_simple", "out_subindicator")
  ),
  #---- out_subpillar=="Biodiverstiy" ----
  list(
    outcomes        = c("Abundance","Activity-density","Berger-Parker dominance (d)",
                        "Chao1 Index","Colonisation percent","Fisher Alpha",               
                        "Jack-knife Species Richness","Microbial biomass",
                        "Rarefied Species Richness", "Relative activity","Shannon-Wiener Index",
                        "Shannon Evenness Index","Shannon Index","Simpson Index",
                        "Species Evenness","Species Richness"),
    grouping_vars_t = c("T_system_type", "C_product_simple", "T_product_simple","bio_func_group","bio_ground_ref", "out_subindicator"),
    grouping_vars_c = c("C_system_type", "C_product_simple", "T_product_simple","bio_func_group","bio_ground_ref", "out_subindicator")
  )#,
  #---- out_subpillar=="Economics" ----
  
  #list(
  # outcomes      = c("Benefit Cost Ratio (GRTC)",        "Benefit Cost Ratio (NRTC)",
  #"Benefit Cost Ratio (Unspecified)", "Gross Return","Marginal Rate of Return" ,
  #"Net Present Value", "Net Return","Total Cost" ),
  # grouping_vars_t = c("country","T_system_type", "out_subindicator"),
  # grouping_vars_c = c("country","C_system_type", "out_subindicator")
  # )
)


n_cv_calculation <- function(dt, rules, outcome_col = "out_subindicator") {
  
  # Safety check: no outcome should appear in more than one rule
  all_outcomes <- unlist(lapply(rules, `[[`, "outcomes"))
  dupes <- all_outcomes[duplicated(all_outcomes)]
  if (length(dupes) > 0) {
    stop("These outcomes appear in more than one rule: ",
         paste(unique(dupes), collapse = ", "))
  }
  
  # Process each rule separately, then combine
  results <- lapply(rules, function(rule) {
    
    outcomes        <- rule$outcomes
    grouping_vars_t <- rule$grouping_vars_t
    grouping_vars_c <- rule$grouping_vars_c
    
    dt_sub <- dt %>% filter(.data[[outcome_col]] %in% outcomes)
    if (nrow(dt_sub) == 0) return(dt_sub)
    
    needs_product_check <- all(c("C_product", "T_product") %in% union(grouping_vars_t, grouping_vars_c))
    
    if (needs_product_check) {
      mismatches <- dt_sub %>%
        filter(!is.na(C_product), !is.na(T_product), C_product != T_product)
      
      if (nrow(mismatches) > 0) {
        warning(nrow(mismatches), " rows dropped for outcomes [",
                paste(outcomes, collapse = ", "),
                "]: C_product != T_product.")
      }
      
      dt_sub <- dt_sub %>%
        filter(is.na(C_product) | is.na(T_product) | C_product == T_product)
    }
    
    if (nrow(dt_sub) == 0) return(dt_sub)
    
    # ================================================================
    # Impute missing sample sizes (n) BEFORE T_n/C_n are set below.
    # Uses the union of both sides' grouping vars as predictors, so it
    # stays consistent with whichever grouping applies to either side.
    # ================================================================
    imp_vars <- dt_sub %>%
      select(T_out_sample_size, C_out_sample_size,
             T_out_mean, C_out_mean,
             all_of(union(grouping_vars_t, grouping_vars_c)))
    
    imp <- mice(imp_vars, method = "pmm", m = 20, seed = 123, printFlag = FALSE)
    completed_list <- lapply(1:20, function(i) complete(imp, i))
    
    dt_sub <- dt_sub %>%
      mutate(
        T_out_sample_size_imputed = round(rowMeans(sapply(completed_list, `[[`, "T_out_sample_size"))),
        C_out_sample_size_imputed = round(rowMeans(sapply(completed_list, `[[`, "C_out_sample_size")))
      )
    
    # ================================================================
    # Recover SD for rows that reported a variance metric needing n
    # (SE, SEM, SED, 95% CI, IQR) but had no reported n, so
    # calculate_mean_sd() left their SD as NA. Uses the imputed n.
    # Must run BEFORE Step 1 so these rows use their own CV.
    # Helper functions come from fun_mean_sd_calculation.R.
    # ================================================================
    recover_sd <- function(sd, metric, var_value, l, u, n) {
      case_when(
        !is.na(sd)                    ~ sd,
        metric %in% metrics.se_sd     ~ se_sd(var_value, n),
        metric %in% metrics.sed_sd    ~ sed_sd(var_value, n),
        metric %in% metrics.ci95_sd   ~ ci95_sd(l, u, n),
        metric %in% metrics.iqr_sd    ~ iqr_sd(l, u, n),
        TRUE                          ~ NA_real_
      )
    }
    
    dt_sub <- dt_sub %>%
      mutate(
        T_out_sd_from_imputed_n = is.na(T_out_sd),
        C_out_sd_from_imputed_n = is.na(C_out_sd),
        T_out_sd = recover_sd(T_out_sd, T_out_var_metric, T_out_var_value,
                              T_out_var_value_l, T_out_var_value_u, T_out_sample_size_imputed),
        C_out_sd = recover_sd(C_out_sd, C_out_var_metric, C_out_var_value,
                              C_out_var_value_l, C_out_var_value_u, C_out_sample_size_imputed),
        # TRUE only where an SD was actually recovered
        T_out_sd_from_imputed_n = T_out_sd_from_imputed_n & !is.na(T_out_sd),
        C_out_sd_from_imputed_n = C_out_sd_from_imputed_n & !is.na(C_out_sd)
      )
    
    
    # ================================================================
    # Step 1: calculate CV for every row where we have a real SD
    # ================================================================
    dt_sub <- dt_sub %>%
      mutate(
        T_n = coalesce(T_out_sample_size, T_out_sample_size_imputed),
        C_n = coalesce(C_out_sample_size, C_out_sample_size_imputed),
        T_out_cv_reported = if_else(is.finite(T_out_sd / T_out_mean), T_out_sd / T_out_mean, NA_real_),
        C_out_cv_reported = if_else(is.finite(C_out_sd / C_out_mean), C_out_sd / C_out_mean, NA_real_),
        sd_was_reported   = !is.na(T_out_cv_reported) & !is.na(C_out_cv_reported)
      )
    
    # ================================================================
    # Step 2: calculate the average CV within each group, using only
    # studies that have a real SD (weighted by replicate count) —
    # Treatment and Control grouped separately, since their grouping
    # variables can differ (e.g. own system_type each)
    # ================================================================
    # ================================================================
    # Step 2: average CV per group, done in two steps
    # (Nakagawa et al. 2023, p. 235; their cv_avg() function):
    #   2a. within each study: one CV, weighted by each row's n
    #   2b. across studies: weighted by each study's MEAN n
    # Only rows with a real SD are used. Treatment and Control are
    # grouped separately, each on its own grouping variables.
    # ================================================================
    average_cv_t <- dt_sub %>%
      filter(sd_was_reported, !is.na(T_n), T_out_mean > 1e-4, C_out_mean > 1e-4) %>%
      group_by(across(all_of(c(grouping_vars_t, "study_id")))) %>%
      summarise(
        T_cv_study = sum(T_n * T_out_cv_reported) / sum(T_n),
        T_n_mean   = mean(T_n),
        .groups = "drop"
      ) %>%
      group_by(across(all_of(grouping_vars_t))) %>%
      summarise(
        T_out_cv_group_avg = sum(T_n_mean * T_cv_study) / sum(T_n_mean),
        T_out_cv_n_studies = n(),   # number of studies behind this average
        .groups = "drop"
      )
    
    average_cv_c <- dt_sub %>%
      filter(sd_was_reported, !is.na(C_n), T_out_mean > 1e-4, C_out_mean > 1e-4) %>%
      group_by(across(all_of(c(grouping_vars_c, "study_id")))) %>%
      summarise(
        C_cv_study = sum(C_n * C_out_cv_reported) / sum(C_n),
        C_n_mean   = mean(C_n),
        .groups = "drop"
      ) %>%
      group_by(across(all_of(grouping_vars_c))) %>%
      summarise(
        C_out_cv_group_avg = sum(C_n_mean * C_cv_study) / sum(C_n_mean),
        C_out_cv_n_studies = n(),
        .groups = "drop"
      )
    # ================================================================
    # Step 3: attach both averages back onto the full dataset,
    # each joined on its own grouping variables
    # ================================================================
    dt_sub <- dt_sub %>%
      left_join(average_cv_t, by = grouping_vars_t) %>%
      left_join(average_cv_c, by = grouping_vars_c) %>%
      
      # ================================================================
      # Step 4: for rows with no SD, use the group average CV instead
    # ================================================================
      mutate(
        T_out_cv_final = if_else(sd_was_reported, T_out_cv_reported, T_out_cv_group_avg),
        C_out_cv_final = if_else(sd_was_reported, C_out_cv_reported, C_out_cv_group_avg),
        
        # ------------------------------------------------------------------------
        # Now compute the effect size (lnRR) and its variance, 2 different ways.
        # T_n and C_n are kept separate throughout, as required by the formula.
        # ------------------------------------------------------------------------
        lnRR_cv_group_avg = log(T_out_mean / C_out_mean) +
          0.5 * (T_out_cv_group_avg^2 / T_n - C_out_cv_group_avg^2 / C_n),
        lnRR_var_cv_group_avg = (T_out_cv_group_avg^2 / T_n) + (C_out_cv_group_avg^2 / C_n) +
          (T_out_cv_group_avg^4 / (2 * T_n^2)) + (C_out_cv_group_avg^4 / (2 * C_n^2)),
        
        lnRR_cv_final = log(T_out_mean / C_out_mean) +
          0.5 * (T_out_cv_final^2 / T_n - C_out_cv_final^2 / C_n),
        lnRR_var_cv_final = (T_out_cv_final^2 / T_n) + (C_out_cv_final^2 / C_n) +
          (T_out_cv_final^4 / (2 * T_n^2)) + (C_out_cv_final^4 / (2 * C_n^2)),
        
        # audit trail — records each side's grouping separately now
        out_cv_grouping_method = paste0(
          "T: ", paste(grouping_vars_t, collapse = " + "),
          " | C: ", paste(grouping_vars_c, collapse = " + ")
        )
      ) %>%
      select(-T_n, -C_n, -sd_was_reported)
    
    dt_sub
  })
  
  dt_processed <- bind_rows(results)
  
  # Rows whose outcome wasn't covered by ANY rule -> kept as-is (untouched)
  dt_unmatched <- dt %>% filter(!.data[[outcome_col]] %in% all_outcomes)
  
  bind_rows(dt_processed, dt_unmatched)
}