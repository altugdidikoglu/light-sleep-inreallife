
<!-- README.md is generated from README.Rmd. Please edit that file -->

# Investigation of the effects of light exposure and sleep architecture in real-world settings in Manchester, UK

------------------------------------------------------------------------

## About the Repository

This repository contains the R scripts, data files, and documentation
used for the analysis of light exposure and sleep architecture. It aims
to support reproducibility and transparency of the analyses conducted as
part of this study.

------------------------------------------------------------------------

### Dataset Overview

The dataset comprises two main parts:

**1. First part — Spectrawear data**

This dataset includes personal light exposure data collected in
Manchester, UK, by the [University of
Manchester](https://www.manchester.ac.uk/) using the
[Spectrawear](https://ieeexplore.ieee.org/document/10401974) wrist-worn
light sensor device, which measures *melanopic lux* exposure. Data
collection followed a protocol published on Protocols.io (DOI:
[10.17504/protocols.io.n92ldrjjxg5b](https://dx.doi.org/10.17504/protocols.io.n92ldrjjxg5b/v1)).
The corresponding dataset can be accessed via Figshare (DOI:
[10.48420/28911977](https://doi.org/10.48420/28911977)). Alongside this
protocol, participants also wore **Fitbit Charge 5** devices.

**2. Second part — ActLumus data**

The second part of the dataset includes new data collected by the
[University of Manchester](https://www.manchester.ac.uk/) (Nina
Milosavljevic, Beatriz Bano Otalora, and Chloe Roddis) using a similar
protocol but with **Condor ActLumus** wrist-worn monitors, which also
measure *melanopic lux* exposure.

**Fitbit data cleaning:**

Fitbit sleep records were cleaned by excluding entries with:  
- Sleep onset before **19:00** or after **04:00**  
- Wake time before **04:00** or after **13:00**  
- Sleep duration **\< 4 hours**

**Light exposure data:**

Only **complete days**, defined as those with **no more than 30 minutes
of missing light data**, were included in the analysis.

> Light exposure records and sleep measures of less than two days in
> duration were excluded from the dataset. Participants were included
> only when both valid light exposure and sleep data were available.
> After cleaning and merging, the total number of participants was **N =
> 89**.

------------------------------------------------------------------------

## Analysis Workflow

All analyses were conducted in **R** using reproducible scripts.

------------------------------------------------------------------------

### Main Steps

1.  Use the R Project file: `light-sleep-inreallife.Rproj`
2.  The main analysis script, `light-sleep-inreallife.Rmd`, imports,
    merges, and analyses the data, generating the output file
    `light-sleep-inreallife.html`.
3.  The following raw data files are used:
    - `sleep_fitbit.RData`
    - `sleep_diary.RData`
    - `baseline_data.RData`
    - `light_data.RData`
4.  The following processed datasets are generated for analysis. These
    files contain the derived variables used in subsequent statistical
    analyses:
    - `sleep_perception_data.RData`
    - `light_daily_data.RData`
    - `light_weekly_data.RData`
5.  Data used for figure generation were structured using the script
    `data-processing-for-figures.R`.  
    The file `hypnogram_example_data.RData` was retained from the raw
    data solely for visualization purposes. Final figures were generated
    using **GraphPad Prism**.
6.  Results from supplementary experiments are shared as raw data in:
    - `figureS1.xlsx`
    - `figureS2.xlsx`

------------------------------------------------------------------------

### Repository Structure

The following files and directories are included in this repository:

        README.md
        light-sleep-inreallife.Rpoj
        light-sleep-inreallife.Rmd
        light-sleep-inreallife.html
        data/
            sleep_fitbit.RData
            sleep_diary.RData
            baseline_data.RData
            light_data.RData
            light_daily_data.RData
            light_weekly_data.RData
            sleep_perception_data.RData
        figures/
            figure1a.csv ... figure3c.csv
            figureS1.xlsx
            figureS2.xlsx
            hypnogram_example_data.RData
            model_results_tables.RData
        data-processing-for-figures.R
        extract-fitbit-sleep-variables.R

------------------------------------------------------------------------

## About the Data

The dataset includes measures of light exposure and sleep parameters
collected from participants in Manchester, UK. Data were gathered in
real-world settings using wearable devices and standardized sleep
analysis protocols.

| File name | Content | Notes |
|----|----|----|
| **light_data.RData** | **MEDI**: Melanopic Equivalent Daylight Illuminance (lux), recorded every 30 seconds. **Datetime**: Measurement timestamps are in local time (“Europe/London” timezone). **yday4**: Day of year considering day start at 4am of Datetime variable. **device_type**: Condor or Spectrawear. | Light monitoring devices were worn on the non-dominant wrist throughout the waking period. Participants were instructed to wear the light logger during daytime and remove it during sleep, placing it on the bedside table near eye level. Cohort 1: Spectrawear device recorded light every 30 seconds. Cohort 2: ActLumus Condor light sensor sampled environmental light every minute. |
| **sleep_diary.RData** | **Datetime**: Survey completion timestamps in local time (“Europe/London” timezone). **sleepDuration**: Subjectively reported total sleep duration (minutes). **sleepEfficiency**: % sleep duration / time in bed. **sleepTime**: Sleep time in numeric (hour) format; previous day recorded as minus values distance to 24. **wakeTime**: Wake time in numeric (hour) format. | \- |
| **sleep_fitbit.RData** | **yday4**: Day of year considering day start at 4am of sleep start time. **sleepDuration**: Subjectively reported total sleep duration (minutes). **sleepEfficiency**: % sleep duration / time in bed. **sleepTime**: Sleep time in numeric (hour) format previous day recorded as minus values distance to 24 of **startTime**. **wakeTime**: Wake time in numeric (hour) format of **endTime**. **wakeCount**: Number of night awakenings. **wakeMinute**: Duration of night awakenings (minutes). **deepPerc**: % deep sleep of total sleep time. **remPerc**: % REM sleep of total sleep time. **lightPerc**: % light sleep of total sleep time. **deepCons**: Total deep sleep duration / number of deep sleep stages. **deepRatiodiff**: Difference in ratio of deep sleep in first 1/3 vs last 1/3 of sleep. **remLatency**: Minutes to first REM sleep. | Participants wore a Fitbit Charge 5 (Fitbit Inc.) on the dominant wrist. The `extract-fitbit-sleep-variables.R` function was used to extract these variables from downloaded raw Fitbit data. |
| **baseline_data** | Demographic information including age, sex, employment status, general health, and diagnosed self-reported disorders. Sleep midpoint time (MSFsc) measured using the Munich Chronotype Questionnaire. Sleep quality measured with the Pittsburgh Sleep Quality Index, PROMIS sleep impairments, and PROMIS sleep distributions. | \- |
