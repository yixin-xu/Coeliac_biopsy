library(archive)
library(vroom)
library(purrr)
library(dplyr)
library(lubridate) 

########Observation########
###########################

# find paths of zip folders
data_directory <- "C:/Users/yx18392/Desktop/Aurum cohort"

zip_files <- list.files(data_directory, pattern = "\\.zip$", recursive = TRUE, full.names = TRUE)
length(zip_files)  

# unzip
lapply(zip_files, function(zip_path) {
  unzip(zip_path, exdir = "unzipped_observation")
})

# find all txt files
txt_files <- list.files("unzipped_observation", pattern = "\\.txt$", full.names = TRUE)

# combine all .txt files to one data frame
observation <- purrr::map_dfr(txt_files, ~vroom::vroom(.x, col_types = vroom::cols(.default = "c")))

# Replace empty string with NA
observation[observation == ""] <- NA

# Date conversion: dd/mm/yyyyy -> Date
observation <- observation %>%
  mutate(
    obsdate = dmy(obsdate),
    enterdate = dmy(enterdate)
  )

# Numeric conversion
observation <- observation %>%
  mutate(
    value = as.numeric(value),
    numrangelow = as.numeric(numrangelow),
    numrangehigh = as.numeric(numrangehigh)
  )

