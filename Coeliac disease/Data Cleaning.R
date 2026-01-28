setwd("//ads.bris.ac.uk/filestore/HealthSci SafeHaven/CPRD Projects UOB/Projects/25_004978/Data/Patient ID List")
library(data.table)
library(lubridate)

patient <- fread("25_004978_patid.txt")
patient$indexdate <- dmy(patient$indexdate)
summary(patient$indexdate)

setwd("//ads.bris.ac.uk/filestore/HealthSci SafeHaven/CPRD Projects UOB/Projects/25_004978/Data")

setwd("//ads.bris.ac.uk/filestore/HealthSci SafeHaven/CPRD Projects UOB/Projects/24_004369/Linkage request form")
pt <-fread("24_004369_IDs_for_linkage_cohort1.txt")

patient <- fread("Raw Data/Patient/25_004978_Extract_Patient_001.txt")
## Read in consultation files
name <- "Raw Data/Consultation/25_004978_Extract_Consultation"  # Change this
file <- ".txt"
suffixes <- sprintf("_%03d", 1:6)  # Creates "_01" to "_06"
file_list <- lapply(suffixes, function(suffix) fread(paste0(name, suffix, file)))
consultation <- rbindlist(file_list, use.names = TRUE, fill = TRUE)
consultation$patid <- as.numeric(consultation$patid)
consultation$consid <- as.numeric(consultation$consid)
rm(file_list, name, suffixes)

## Read in observation files 
name <- "Raw Data/Observation/25_004978_Extract_Observation"  # Change this
suffixes <- sprintf("_%03d", 1:20)
file_list <- lapply(suffixes, function(suffix) fread(paste0(name, suffix, file)))
observation <- rbindlist(file_list, use.names = TRUE, fill = TRUE)
rm(file_list, name, suffixes)

## Read in problem files 
name <- "Raw Data/Problem/25_004978_Extract_Problem"  # Change this
suffixes <- sprintf("_%03d", 1:1)
file_list <- lapply(suffixes, function(suffix) fread(paste0(name, suffix, file)))
problem <- rbindlist(file_list, use.names = TRUE, fill = TRUE)
rm(file_list, name, suffixes)

## Read in referral files 
name <- "Raw Data/Referral/25_004978_Extract_Referral"  # Change this
suffixes <- sprintf("_%03d", 1:1)
file_list <- lapply(suffixes, function(suffix) fread(paste0(name, suffix, file)))
referral <- rbindlist(file_list, use.names = TRUE, fill = TRUE)
rm(file_list, name, suffixes)

## Read in staff files 
name <- "Raw Data/Staff/25_004978_Extract_Staff"  # Change this
suffixes <- sprintf("_%03d", 1:1)
file_list <- lapply(suffixes, function(suffix) fread(paste0(name, suffix, file)))
staff <- rbindlist(file_list, use.names = TRUE, fill = TRUE)
rm(file_list, name, suffixes)

## Read in practice files 
name <- "Raw Data/Practice/25_004978_Extract_Practice"  # Change this
suffixes <- sprintf("_%03d", 1:1)
file_list <- lapply(suffixes, function(suffix) fread(paste0(name, suffix, file)))
practice <- rbindlist(file_list, use.names = TRUE, fill = TRUE)
rm(file_list, name, suffixes)

## Read in Drug Issue files 
name <- "Raw Data/DrugIssue/25_004978_Extract_DrugIssue"  # Change this
suffixes <- sprintf("_%03d", 1:12)
file_list <- lapply(suffixes, function(suffix) fread(paste0(name, suffix, file)))
drugissue <- rbindlist(file_list, use.names = TRUE, fill = TRUE)
rm(file_list, name, suffixes)






