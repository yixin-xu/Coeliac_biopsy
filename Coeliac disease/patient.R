#########Patients##########
###########################

library(vroom)
library(dplyr)

data_directory <- "C:/Users/yx18392/Desktop/Aurum cohort"

# Create empty dataset to record information 
cohortflow <- data.frame(criteria = character(),
                         samplesize = numeric())

# Load data ----
files <- c(
  file.path(data_directory, "cohort_1_part_0", "Patient", "24_004369_cohort_1_part_0_Extract_Patient_001.txt"),
  file.path(data_directory, "cohort_1_part_1", "Patient", "24_004369_cohort_1_part_1_Extract_Patient_001.txt"),
  file.path(data_directory, "cohort_1_part_2", "Patient", "24_004369_cohort_1_part_2_Extract_Patient_001.txt")
)

data_list <- lapply(files, vroom)
patient_data <- bind_rows(data_list)


cohortflow[nrow(cohortflow)+1,] <- c("Raw data", nrow(patient_data))

#####Individuals are male or female
unique(patient_data$gender)
patient_data <- patient_data[patient_data$gender %in% c(1,2),]
cohortflow[nrow(cohortflow)+1,] <- c("Individuals are male or female", nrow(patient_data))


#####Individuals are acceptable
patient_data <- patient_data[patient_data$acceptable %in% c(1),]
cohortflow[nrow(cohortflow)+1,] <- c("Individuals are acceptable", nrow(patient_data))



