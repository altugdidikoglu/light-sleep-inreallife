#Libraries
library(dplyr)
library(lubridate)
library(hms) 
library(forcats)
library(ggplot2)
library(purrr)
library(stringr)
library(tidyr)
library(readr)

#FIGURE1A-----

#import
load("data/light_data.Rdata")

#summarize 10-min bins
summary_light <- light_data_final %>%
  mutate(time_of_day = as_hms(Datetime),
         total_minutes = hour(time_of_day) * 60 + minute(time_of_day),
         bin10 = floor(total_minutes / 10) * 10) %>%
  mutate(bin10_label = sprintf("%02d:%02d", bin10 %/% 60, bin10 %% 60)) %>%
  group_by(bin10_label) %>%
  summarise(
    median_logMEDI   = median(logMEDI, na.rm = TRUE),
    ci50_upper     = quantile(logMEDI, probs = 0.75, na.rm = TRUE),
    ci50_lower     = quantile(logMEDI, probs = 0.25, na.rm = TRUE),
    ci95_upper     = quantile(logMEDI, probs = 0.975, na.rm = TRUE),
    ci95_lower     = quantile(logMEDI, probs = 0.025, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  arrange(bin10_label)

#export
write.csv(summary_light, file = "figures/figure1a.csv", row.names = F)

#FIGURE1B-----

#import
load("data/sleep_fitbit.Rdata")

#summarize sleep-wake time
summary(sleep_fitbit_final$wakeTime)
summary(sleep_fitbit_final$sleepTime)

#time in bed
tib = sleep_fitbit_final$deepPerc*sleep_fitbit_final$sleepDuration/100+
  sleep_fitbit_final$remPerc*sleep_fitbit_final$sleepDuration/100+
  sleep_fitbit_final$lightPerc*sleep_fitbit_final$sleepDuration/100+
  sleep_fitbit_final$wakeMinute

#summarize deep-rem-light-wake %
summary((sleep_fitbit_final$deepPerc*sleep_fitbit_final$sleepDuration/100)/tib)
summary((sleep_fitbit_final$remPerc*sleep_fitbit_final$sleepDuration/100)/tib)
summary((sleep_fitbit_final$lightPerc*sleep_fitbit_final$sleepDuration/100)/tib)
summary((sleep_fitbit_final$wakeMinute)/tib)

#export
write.csv(sleep_fitbit_final, file = "figures/figure1b.csv", row.names = F)

#FIGURE1C-----

#import
load("figures/hypnogram_example_data.RData")

#calculate sleeping period
hypnogram_data <- hypnogram_data %>%
  arrange(subj, stage_start_time) %>%
  group_by(subj) %>%
  mutate(
    stage = tolower(stage),
    stage = fct_relevel(stage, "deep","light","rem","wake"),
    stage_code = case_when(
      stage == "deep"  ~ 1,
      stage == "light" ~ 2,
      stage == "rem"   ~ 3,
      stage == "wake"  ~ 4,
      TRUE ~ NA_real_
    )
  ) %>%
  mutate(
    sleep_start = min(stage_start_time, na.rm = TRUE),
    start_sec   = as.numeric(difftime(stage_start_time, sleep_start, units = "hours")),
    end_sec     = as.numeric(difftime(stage_end_time,   sleep_start, units = "hours")),
    duration    = pmax(end_sec - start_sec, 0)
  ) %>%
  filter(duration > 0)

#example subject 1
hypnogram_data_cleaned <- hypnogram_data[hypnogram_data$subj=='x',]
min_time <- min(hypnogram_data_cleaned$start_sec, na.rm = TRUE)
max_time <- max(hypnogram_data_cleaned$end_sec, na.rm = TRUE)
time_points <- seq(min_time, max_time, by = 30/60/60)
expanded_data <- data.frame(time_sec = time_points) %>%
  rowwise() %>%
  mutate(
    stage_code = {
      match_row <- hypnogram_data_cleaned %>%
        filter(start_sec <= time_sec & end_sec > time_sec)
      if (nrow(match_row) > 0) match_row$stage_code[1] else NA_real_
    }
  ) %>%
  ungroup()
write.csv(expanded_data, file = "figures/figure1c1.csv", row.names = F)

#example subject 2
hypnogram_data_cleaned <- hypnogram_data[hypnogram_data$subj=='y',]
min_time <- min(hypnogram_data_cleaned$start_sec, na.rm = TRUE)
max_time <- max(hypnogram_data_cleaned$end_sec, na.rm = TRUE)
time_points <- seq(min_time, max_time, by = 30/60/60)
expanded_data <- data.frame(time_sec = time_points) %>%
  rowwise() %>%
  mutate(
    stage_code = {
      match_row <- hypnogram_data_cleaned %>%
        filter(start_sec <= time_sec & end_sec > time_sec)
      if (nrow(match_row) > 0) match_row$stage_code[1] else NA_real_
    }
  ) %>%
  ungroup()
write.csv(expanded_data, file = "figures/figure1c2.csv", row.names = F)

#example subject 3
hypnogram_data_cleaned <- hypnogram_data[hypnogram_data$subj=='z',]
min_time <- min(hypnogram_data_cleaned$start_sec, na.rm = TRUE)
max_time <- max(hypnogram_data_cleaned$end_sec, na.rm = TRUE)
time_points <- seq(min_time, max_time, by = 30/60/60)
expanded_data <- data.frame(time_sec = time_points) %>%
  rowwise() %>%
  mutate(
    stage_code = {
      match_row <- hypnogram_data_cleaned %>%
        filter(start_sec <= time_sec & end_sec > time_sec)
      if (nrow(match_row) > 0) match_row$stage_code[1] else NA_real_
    }
  ) %>%
  ungroup()
write.csv(expanded_data, file = "figures/figure1c3.csv", row.names = F)

#FIGURE2A-----

#import
load('figures/model_results_tables.RData')
lday_fitbit_table <- model_results_tables$lday_fitbit_adj_results

#responses
resp_vars <- c("sleepTime","wakeTime","sleepDuration","sleepEfficiency",
               "wakeCount","wakeMinute","remLatency","remPerc",
               "lightPerc","deepPerc","deepCons","deepRatiodiff")

#predictors
pred_vars <- c("time1last","time1000last","TAT250",
               "presleep3hr","sleepPeriodave")

#coef. matrix (std.estimate)
coef_matrix <- lday_fitbit_table %>%
  filter(response_variable %in% resp_vars,
         predictor_variable %in% pred_vars) %>%
  mutate(
    response_variable = factor(response_variable, levels = resp_vars),
    predictor_variable = factor(predictor_variable, levels = pred_vars)
  ) %>%
  select(response_variable, predictor_variable, std.estimate) %>%
  pivot_wider(names_from = predictor_variable, values_from = std.estimate) %>%
  arrange(response_variable) %>%               
  select(response_variable, all_of(pred_vars)) %>%  
  tibble::column_to_rownames("response_variable") %>%
  as.matrix()

#export
write.csv(coef_matrix, file = "figures/figure2a.csv", row.names = T)

#FIGURE2B-----

#import
load('figures/model_results_tables.RData')
lweek_fitbit_table <- model_results_tables$lweek_fitbit_adj_results

#responses
resp_vars <- c("sleepTime","wakeTime","sleepDuration","SRI","sleepEfficiency",
               "wakeCount","wakeMinute","remLatency","remPerc",
               "lightPerc","deepPerc","deepCons","deepRatiodiff")

#predictors
pred_vars <- c("time1lastave","time1000lastave","TAT250","M10","L5","IS","IV")

#coef. matrix (std.estimate)
coef_matrix <- lweek_fitbit_table %>%
  filter(response_variable %in% resp_vars,
         predictor_variable %in% pred_vars) %>%
  mutate(
    response_variable = factor(response_variable, levels = resp_vars),
    predictor_variable = factor(predictor_variable, levels = pred_vars)
  ) %>%
  select(response_variable, predictor_variable, std.estimate) %>%
  pivot_wider(names_from = predictor_variable, values_from = std.estimate) %>%
  arrange(response_variable) %>%               
  select(response_variable, all_of(pred_vars)) %>%  
  tibble::column_to_rownames("response_variable") %>%
  as.matrix()

#export
write.csv(coef_matrix, file = "figures/figure2b.csv", row.names = T)

#FIGURE3A-----

#import
load('figures/model_results_tables.RData')
fitbit_diary_table <- model_results_tables$fitbit_diary

#responses
resp_vars <- c("sleepTime_fitbit","wakeTime_fitbit","sleepDuration_fitbit","sleepEfficiency_fitbit",
               "wakeCount","wakeMinute","remLatency","remPerc",
               "lightPerc","deepPerc","deepCons","deepRatiodiff")

#predictors
pred_vars <- c("wakeTime_diary","sleepTime_diary","sleepDuration_diary",
               "sleepEfficiency_diary")

#coef. matrix (std.estimate)
coef_matrix <- fitbit_diary_table %>%
  filter(response_variable %in% resp_vars,
         predictor_variable %in% pred_vars) %>%
  mutate(
    response_variable = factor(response_variable, levels = resp_vars),
    predictor_variable = factor(predictor_variable, levels = pred_vars)
  ) %>%
  select(response_variable, predictor_variable, std.estimate) %>%
  pivot_wider(names_from = predictor_variable, values_from = std.estimate) %>%
  arrange(response_variable) %>%               
  select(response_variable, all_of(pred_vars)) %>%  
  tibble::column_to_rownames("response_variable") %>%
  as.matrix()

#export
write.csv(coef_matrix, file = "figures/figure3a.csv", row.names = T)

#FIGURE3B-----

#import
load('data/sleep_perception_data.RData')

#export
write.csv(sleep_perception_data[,3:4], file = "figures/figure3b.csv", row.names = F)

#FIGURE3C-----

#import
load("data/sleep_fitbit.RData")
load("data/sleep_perception_data.RData")

#take absolute value of perception differences
perception_vars <- c("sleepDuration_diff","sleepEfficiency_diff")
sleep_perception_abs_data <- sleep_perception_data %>%
  mutate(across(all_of(perception_vars), abs))

#inner join Fitbit and perception data by Id and yday4
fitbit_sperception <- inner_join(
  sleep_fitbit_final, 
  sleep_perception_abs_data, 
  by = c("Id", "yday4"))

#export
write.csv(fitbit_sperception[,c("remPerc","lightPerc","deepRatiodiff","sleepEfficiency_diff")],
          file = "figures/figure3c.csv", row.names = F)


