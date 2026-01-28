# Create empty dataset to record information ---

cohortflow <- data.frame(criteria = character(),
                         samplesize = numeric())

# Load spine data ----

df <- vroom::vroom("data/spine.csv.gz")
cohortflow[nrow(cohortflow)+1,] <- c("Raw data", nrow(df))

# Question 1: How many individuals are in the raw data?
# Answer:1,299,905

# Apply criterion: Individuals are male or female ----

unique(df$cov_cat_sex)

# Question 2: What are the categories for sex? Hint - check the HES data dictionary: https://digital.nhs.uk/data-and-information/data-tools-and-services/data-services/hospital-episode-statistics/hospital-episode-statistics-data-dictionary
# Answer:2 = female, 1 = male, 9 = no specified, 0 = not known 

df <- df[df$cov_cat_sex %in% c(1,2),]
cohortflow[nrow(cohortflow)+1,] <- c("Individuals are male or female", nrow(df))

# Question 3: How many individuals are recorded as male or female?
table(df$cov_cat_sex)

# Answer:1,297,410 are either male or female. 573548 are male, 723,862 are female

# Apply criterion: Individuals are alive on index date ----

df <- df[df$pat_date_start<=df$pat_date_death | is.na(df$pat_date_death),]
cohortflow[nrow(cohortflow)+1,] <- c("Individuals are alive on index date", nrow(df))

# Question 4: How many individuals are alive on index date?
# Answer: 1293768

# Apply criterion: Individuals have a known age between 18 and 110 inclusive on index date ----

summary(df$cov_num_age)

# Question 5: What is the age range in this data set?
# Answer: -2 to 221 

df <- df[df$cov_num_age>=18 & df$cov_num_age<=110,]
cohortflow[nrow(cohortflow)+1,] <- c("Individuals have a known age between 18 and 110 inclusive on index date", nrow(df))

# Question 6: How many individuals have a known age between 18 and 110 inclusive on index date?
# Answer:1,089,665 

# Question 7: Why have we chosen a known age between 18 and 110 inclusive on index date?
# Answer: (Assume) interested in adult population - ages 18+ are adult in UK, age 110 is a plausible age 
# >110 is rare, so more likely to incorrect 

# Apply criterion: Individuals are registered with a GP at least 6 months prior to index date ----

df <- df[(df$pat_date_start - df$pat_date_registered)>=168,]
cohortflow[nrow(cohortflow)+1,] <- c("Individuals are registered with a GP at least 6 months prior to index date", nrow(df))

# Question 8: How many individuals are registered with a GP at least 6 months prior to index date?
# Answer: 847,044

# Question 9: Why do we want individuals who at registered with a GP for some time before index date?
# Answer: So we can accurately identify if the patient has had a prior MI, or to measure baseline variables accurately 

# Apply criterion: Individuals do not have a diagnosis of myocardial infarction prior to index date ----

df <- df[df$cov_bin_mi_hist==0,]
cohortflow[nrow(cohortflow)+1,] <- c("Individuals do not have a diagnosis of myocardial infarction prior to index date", nrow(df))

# Question 10: How many individuals do not have a diagnosis of myocardial infarction prior to index date?
# Answer: 829,974

# Question 11: Why do we want individuals who do not have a diagnosis of myocardial infarction prior to index date?
# Answer: Patients that have had an MI prior to the index date will be more likely to have another event. 
cohortflow$samplesize <- as.numeric(cohortflow$samplesize)
cohortflow$removed <- dplyr::lag(cohortflow$samplesize, default = dplyr::first(cohortflow$samplesize)) - cohortflow$samplesize
as_fc(
  .data = cohortflow$samplesize,
  label = "Cohort flow diagram",
  text_pattern = "{label}\n{N}",
  just = "center",
  text_color = "black",
  text_fs = 8,
  text_fface = 1,
  text_ffamily = NA,
  text_padding = 1,
  bg_fill = "white",
  border_color = "black",
  hide = FALSE
)
# 