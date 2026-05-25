# Extract sleep variables from FitBit Charge 5 data downloaded from Fitbit account

# Sleep data stored in 'Sleep' folder and named as 'sleep-YYYY-MM-DD.json' 

# Find all sleep files of a participant 
sleep_files <- list.files(getwd(), pattern = c("sleep-",".json"), full.names=TRUE, recursive = T)

# Time-zone (This info should be different according to study location!)
tz <- "Europe/London"

# Participant ID
id <- "S1"

# Function to process a fitbit sleep file
extract_fitbit_sleep <- function(fitbit_sleep_data, tz, id){
  
  # load libraries
  library(lubridate)
  library(data.table)
  library(rjson)
  library(dplyr)
  library(purrr)
  library(dplyr)
  
  # time-zone (This info should be different according to study location!)
  tz <- tz
  
  # file name e.g. 'sleep-2020-01-01.json'
  targetfile <- as.character(
    tail(
      strsplit(fitbit_sleep_data, "/")[[1]], 
      n=1)[1]
  )
  
  # participant ID e.g '101'
  id <- as.character(id)
  
  # report file name
  print(paste0("----------Cleaning: ", id, " - ", targetfile))
  
  # import as JSON to list
  fitbit <- fromJSON(file = fitbit_sleep_data)
  
  # keep timestamp and sleep as data table
  DT <- as.data.table(
    do.call(rbind, fitbit)
  )
  
  # sleep start and end date times
  DT$startTime <- ymd_hms(DT$startTime, 
                          tz = tz)
  
  DT$endTime <- ymd_hms(DT$endTime, 
                        tz = tz)
  
  # sleep summary data types
  DT$minutesToFallAsleep <- as.numeric(DT$minutesToFallAsleep)
  DT$minutesAsleep <- as.numeric(DT$minutesAsleep)
  DT$minutesAwake <- as.numeric(DT$minutesAwake)
  DT$minutesAfterWakeup <- as.numeric(DT$minutesAfterWakeup)
  DT$timeInBed <- as.numeric(DT$timeInBed)
  
  # total sleep time including daytime sleep/short sleep in that day
  DT$dateOfSleep <- as.character(DT$dateOfSleep)
  DT <- as.data.table(
    DT %>%
      group_by(dateOfSleep) %>%
      mutate(minutesAsleepTotal = sum(minutesAsleep)) %>%
      ungroup()
  )
  
  # keep main sleep
  DT <- DT[mainSleep==TRUE]
  DT <- DT[minutesAsleep >= 30]
  
  # keep required variables
  DT <- DT[,c("logId","dateOfSleep","duration","efficiency",
              "infoCode","logType","mainSleep","minutesToFallAsleep",
              "minutesAfterWakeup"):=NULL]
  
  # continue if data is not empty
  if (!is.null(DT$type) & length(DT$type) >= 1) {
    
    # extract sleep stages summary
    for (dayx in 1:nrow(DT)) {
      # keep if auto detect sleep stages available
      if (DT$type[dayx] == "stages") {
        DT$deepCount[dayx] <- DT$levels[[dayx]][["summary"]]$deep$count
        DT$deepMinute[dayx] <- DT$levels[[dayx]][["summary"]]$deep$minutes
        DT$remCount[dayx] <- DT$levels[[dayx]][["summary"]]$rem$count
        DT$remMinute[dayx] <- DT$levels[[dayx]][["summary"]]$rem$minutes
        rem_list <- Filter(function(x) x$level == "rem", DT$levels[[dayx]][["data"]])
        DT$remFirsttime[dayx] <- ifelse(length(rem_list) > 0, rem_list[[1]]$dateTime, NA)
        DT$lightCount[dayx] <- DT$levels[[dayx]][["summary"]]$light$count
        DT$lightMinute[dayx] <- DT$levels[[dayx]][["summary"]]$light$minutes
        DT$wakeCount[dayx] <- DT$levels[[dayx]][["summary"]]$wake$count
        DT$wakeMinute[dayx] <- DT$levels[[dayx]][["summary"]]$wake$minutes  
      } else {
        DT$deepCount[dayx] <- NA
        DT$deepMinute[dayx] <- NA
        DT$remCount[dayx] <- NA
        DT$remMinute[dayx] <- NA
        DT$lightCount[dayx] <- NA
        DT$lightMinute[dayx] <- NA
        DT$wakeCount[dayx] <- NA
        DT$wakeMinute[dayx] <- NA
        DT$remFirsttime[dayx] <- NA
      }
    }
    
    
    # sleep stage percentages (%)
    DT$deepPerc <- 100 * DT$deepMinute / DT$minutesAsleep
    DT$remPerc <- 100 * DT$remMinute / DT$minutesAsleep
    DT$lightPerc <- 100 * DT$lightMinute / DT$minutesAsleep
    
    # sleep consolidation (long minute blocks)
    DT$deepCons <- DT$deepMinute / DT$deepCount
    
    # sleep efficiency (%)
    DT$efficiency <- 100 * DT$minutesAsleep / DT$timeInBed
    
    # REM sleep latency
    DT$remFirsttime <- ymd_hms(DT$remFirsttime, tz = tz)
    DT$remLatency <- as.numeric(difftime(DT$remFirsttime, DT$startTime, units = "mins"))
    
    # extract deep ratio in first and last parts of sleep (First - Last)
    for (dayx in 1:nrow(DT)) {
      # keep if auto detect sleep stages available
      if (DT$type[dayx] == "stages") {
        # working dataframe
        data_list <- DT$levels[[dayx]]$data
        df <- map_dfr(data_list, ~tibble::tibble(
          dateTime = ymd_hms(.x$dateTime),
          level = .x$level,
          seconds = .x$seconds
        ))
        sleep_start <- min(df$dateTime)
        sleep_end <- max(df$dateTime) + 
          seconds(df$seconds[df$dateTime == max(df$dateTime)])
        total_duration <- as.numeric(difftime(sleep_end, sleep_start, units = "secs"))
        # time period of interest
        one_third <- total_duration / 3
        first_third_end <- sleep_start + seconds(one_third)
        last_third_start <- sleep_end - seconds(one_third) 
        df <- df %>%
          mutate(
            start_time = dateTime,
            end_time = dateTime + seconds(seconds)
          )
        # function to sum deep ratio in a specified period
        calculate_deep_ratio <- function(df, window_start, window_end) {
          df %>%
            filter(level == "deep") %>%
            mutate(
              overlap_start = pmax(start_time, window_start),
              overlap_end = pmin(end_time, window_end),
              overlap_duration = as.numeric(difftime(overlap_end, overlap_start, units = "secs"))
            ) %>%
            filter(overlap_duration > 0) %>%
            summarise(total_deep = sum(overlap_duration, na.rm = TRUE)) %>%
            pull(total_deep)
        }
        # Total deep duration in first and last parts of sleep
        deep_first_third <- calculate_deep_ratio(df, sleep_start, first_third_end)
        deep_last_third <- calculate_deep_ratio(df, last_third_start, sleep_end)
        duration_first_third <- as.numeric(difftime(first_third_end, sleep_start, units = "secs"))
        duration_last_third <- as.numeric(difftime(sleep_end, last_third_start, units = "secs"))
        # Deep ratio in first and last parts of sleep
        deep_ratio_first <- deep_first_third / duration_first_third
        deep_ratio_last <- deep_last_third / duration_last_third
        DT$deepRatiodiff[dayx] <- deep_ratio_first - deep_ratio_last
      } else {
        DT$deepRatiodiff[dayx] <- NA
      }
    }
    
    # extract hypnogram data for visualisation
    df0 <- data.frame()
    sleep_stage_data <- data.frame()
    for (dayx in 1:nrow(DT)) {
      # keep if auto detect sleep stages available
      if (DT$type[dayx] == "stages") {
        # Working dataframe
        data_list <- DT$levels[[dayx]]$data
        df <- map_dfr(data_list, ~tibble::tibble(
          stage_datetime = ymd_hms(.x$dateTime),
          stage = .x$level,
          seconds = .x$seconds
        ))
        df <- df %>%
          mutate(
            stage_start_time = stage_datetime,
            stage_end_time = stage_datetime + seconds(seconds)
          )
        df$subj <- id
        df$yday <- yday(df$stage_datetime[nrow(df)])
        df <- df[,c("subj","yday","stage_start_time","stage_end_time","stage")]
        df0 <- rbind(df0, df)
        sleep_stage_data <- df0[order(df0$stage_start_time),]
      }
    }
    if (!is.null(sleep_stage_data) && length(sleep_stage_data) > 0) {
      save(sleep_stage_data, file = paste0("hypnogram_",id,"_",sleep_stage_data$yday[1],".RData"))
    }
    
    # extract hypnogram short stage data for visualisation (if necessary)
    df0 <- data.frame()
    sleep_stage_data <- data.frame()
    for (dayx in 1:nrow(DT)) {
      # keep if auto detect sleep stages available
      if (DT$type[dayx] == "stages") {
        # Working dataframe
        data_list <- DT$levels[[dayx]]$shortData
        df <- map_dfr(data_list, ~tibble::tibble(
          stage_datetime = ymd_hms(.x$dateTime),
          stage = .x$level,
          seconds = .x$seconds
        ))
        df <- df %>%
          mutate(
            stage_start_time = stage_datetime,
            stage_end_time = stage_datetime + seconds(seconds)
          )
        df$subj <- id
        df$yday <- yday(df$stage_datetime[nrow(df)])
        df <- df[,c("subj","yday","stage_start_time","stage_end_time","stage")]
        df0 <- rbind(df0, df)
        sleep_stage_data <- df0[order(df0$stage_start_time),]
      }
    }
    if (!is.null(sleep_stage_data) && length(sleep_stage_data) > 0) {
      save(sleep_stage_data, file = paste0("hypnogram_short_",id,"_",sleep_stage_data$yday[1],".RData"))
    }
    
    # keep required variables
    DT <- DT[,c("remFirsttime","levels","type"):=NULL]
    
    # order date time
    DT <- DT[order(endTime)]
    DT <- DT[!is.na(endTime)]
    
    # report data size
    print(
      paste0("Total measurement (days): ", 
             nrow(DT)
      )
    )
    
    # add participant ID
    DT <- cbind(subj=id, DT)
    
    # return data table
    return(DT)
    
  }
}

# Loop for all sleep_files
n_files <- length(sleep_files)
for(file_idx in 1:n_files){
  
  fitbit_sleep_extracted <- extract_fitbit_sleep(
    sleep_files[file_idx],
    tz,
    id)
  
  # extract start date
  startdate <- paste0(
    year(fitbit_sleep_extracted$endTime[1]),
    month(fitbit_sleep_extracted$endTime[1]),
    day(fitbit_sleep_extracted$endTime[1])
  )
  
  # extract start time
  starttime <- paste0(
    hour(fitbit_sleep_extracted$endTime[1]),
    minute(fitbit_sleep_extracted$endTime[1])
  )
  
  # output file name (include start date because there may be multiple files for each participant)
  out_file <- paste0(
    fitbit_sleep_extracted$subj[1], "_",
    startdate, "_",
    starttime 
  )
  print(paste0("----------Saving: ", out_file))
  
  # save fitbit sleep extracted data
  save(fitbit_sleep_extracted, file = paste0(out_file, "_fitbit_sleep.RData"))
  
}
