# Load packages

library(magrittr)

# Load code list ----
# Source: https://doi.org/10.1038/s41591-019-0492-5

codelist <- read.csv("data/codelist-icd10-mi.csv")
length(unique(codelist$code))

# Question 1: How many codes are there for myocardial infarction?
# Answer:22 

head(codelist$code)

# Question 2: How are the ICD10 codes formatted in the code list?
# Answer: Character variable - 3 characters (alpha numeric) with decimal identifiers 

# Load a sample of the HES APC data ----
# HES APC data dictionary: https://digital.nhs.uk/data-and-information/data-tools-and-services/data-services/hospital-episode-statistics

tmp <- vroom::vroom("data/artificial_hes_apc_2122.csv", 
                    col_select = c("PSEUDO_HESID","ADMIDATE",
                                   paste0("DIAG_3_",sprintf("%02d",c(1:20))),
                                   paste0("DIAG_4_",sprintf("%02d",c(1:20)))),
                    col_types = c("c","D",rep("c",40)))

nrow(tmp)

# Question 3: How many records are there in this sample of the HES APC data?
# Answer:1000000

length(unique(tmp$PSEUDO_HESID))

# Question 4: How many patients are there in this sample of the HES APC data?
# Answer:559889 patients 

summary(tmp$ADMIDATE)

# Question 5: What are the earliest and latest dates in this sample of the HES APC data?
# Answer: earliest = 01/01/1800, latest = 29/06/2021  

head(tmp$DIAG_3_01)
head(tmp$DIAG_4_01)

# Question 6: What is the relationship between the DIAG_3_* and DIAG_4_* variables?
# Answer: Both ICD-10 codes. DIAG_3 is the 3 character ICD, DIAG4 includes the decimal identifier
# but provided as a 4 chatacter code without the decimal 

# Question 7: How are the ICD10 codes formatted in the HES APC data?
# Answer:Continuous character without decimal 

# Format codelist to be compatabile with HES APC data ----

codelist$code <- gsub("\\.", "", codelist$code)
codelist_clean <- codelist[nchar(codelist$code)==3 | nchar(codelist$code)==4,]

nrow(codelist_clean)

# Question 8: How many codes are there for myocardial infarction once we clean the codelist?
# Answer: 11 

# Remove unnecessary objects to free memory ----

rm(codelist, tmp)
gc()

# List available HES APC datasets ----

hes_files <- list.files(path = "data", pattern = "artificial_hes_apc_", full.names = TRUE)

# Make a list of all myocardial infarction events in the HES APC data ----

# Create empty dataframe to add events too
eventlist <- NULL

for (file in hes_files) {
  
  # Load HES APC files
  tmp <- vroom::vroom(file, 
                      col_select = c("PSEUDO_HESID","ADMIDATE",
                                     paste0("DIAG_3_",sprintf("%02d",c(1:20))),
                                     paste0("DIAG_4_",sprintf("%02d",c(1:20)))),
                      col_types = c("c","D",rep("c",40)))
  
  # Pivot to long format
  tmp <- tidyr::pivot_longer(tmp, 
                             cols = tidyr::starts_with("DIAG_"), 
                             names_prefix = "DIAG_", 
                             names_to = "DIAG_position",
                             values_to = "DIAG",
                             values_drop_na = TRUE)
  
  # Restrict HES APC to relevant codes
  tmp <- tmp[tmp$DIAG %in% codelist_clean$code,]
  
  # Clean up
  tmp <- unique(tmp[,c("PSEUDO_HESID","ADMIDATE","DIAG")])
  
  # Append to eventlist
  eventlist <- rbind(eventlist, tmp)
  
  # Remove unnecessary objects to free memory
  
  rm(tmp)
  gc()
  
}

nrow(eventlist)

# Question 9: How many records of myocardial infarction are there?
# Answer:486,821 MI events 

length(unique(eventlist$PSEUDO_HESID))

# Question 10: How many patients have a myocardial infarction?
# Answer:358,827 patients 

summary(eventlist$ADMIDATE)

# Question 11: What are the earliest and latest dates for myocardial infarction?
# Answer: earliest = 01/01/1800, max = 27/06/2021 

# Apply start and end dates for data extraction ----

df <- vroom::vroom("data/spine.csv.gz", 
                   col_select = c("pat_id","pat_date_start","pat_date_stop"))

eventlist <- merge(eventlist, df, by.x = "PSEUDO_HESID", by.y = "pat_id")

eventlist <- eventlist[eventlist$ADMIDATE>=eventlist$pat_date_start & 
                         eventlist$ADMIDATE<=eventlist$pat_date_stop,]

eventlist <- eventlist[,c("PSEUDO_HESID","ADMIDATE","DIAG")]

summary(eventlist$ADMIDATE)

# Question 12: After cleaning, what are the earliest and latest dates for myocardial infarction?
# Answer: earliest 02/01/2019, latest 27/06/2021 

# Make list of patients with date of first record ----

patlist <- eventlist %>%
  dplyr::group_by(PSEUDO_HESID) %>%
  dplyr::slice(which.min(ADMIDATE)) %>%
  dplyr::ungroup() %>%
  dplyr::select(PSEUDO_HESID,ADMIDATE)

patlist <- dplyr::rename(patlist, 
                         "pat_id" = "PSEUDO_HESID", 
                         "out_date_mi" = "ADMIDATE")

# Load spine data ----

df <- vroom::vroom("data/spine.csv.gz")

length(unique(df$pat_id))

# Question 13: How many patients are in the spine dataset?
# Answer:1,300,600 patients 

# Add outcome variable to spine data ----

df <- merge(df, patlist, by = "pat_id", all.x = TRUE)

# Convert out_date_mi to binary variable ----

df$out_bin_mi <- !is.na(df$out_date_mi)
df$out_date_mi <- NULL

table(df$out_bin_mi)

# Question 14: How many patients have the outcome 'myocardial infarction' in this study?
# Answer:319,522 patients in the spine had an MI event. 