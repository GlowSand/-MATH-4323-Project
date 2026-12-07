
# MATH 4323 - Student Grade Classification
# Data Cleaning and Validation
# Author: Ali Shaikh

raw_data <- read.csv(
  "Data/raw_student_performance_dataset.csv",
  stringsAsFactors = FALSE
)

cat("===== DATA CLEANING REPORT =====\n")

# 1. Original dataset dimensions
cat("\nOriginal rows:", nrow(raw_data))
cat("\nOriginal columns:", ncol(raw_data))

# 2. Check missing values
cat("\n\nMissing values by column:\n")
print(colSums(is.na(raw_data)))

# 3. Check duplicate records
cat("\nDuplicate rows:", sum(duplicated(raw_data)))
cat("\nDuplicate student IDs:",
    sum(duplicated(raw_data$student_id)))

# 4. Check categorical values
categorical_cols <- c(
  "gender",
  "parental_education",
  "internet_access",
  "extracurricular_activities",
  "part_time_job",
  "final_grade"
)

cat("\n\nCategorical values:\n")

for (col in categorical_cols) {
  cat("\n", col, ":\n")
  print(table(raw_data[[col]], useNA = "ifany"))
}

# 5. Check numerical ranges
numeric_cols <- c(
  "study_time_hours",
  "attendance_percent",
  "sleep_hours",
  "previous_grade",
  "final_exam_score"
)

cat("\nNumerical summaries:\n")
print(summary(raw_data[numeric_cols]))

# 6. Validate data
stopifnot(
  !anyNA(raw_data),
  !anyDuplicated(raw_data),
  !anyDuplicated(raw_data$student_id),
  all(raw_data$attendance_percent >= 0 &
      raw_data$attendance_percent <= 100),
  all(raw_data$sleep_hours >= 0 &
      raw_data$sleep_hours <= 24),
  all(raw_data$study_time_hours >= 0 &
      raw_data$study_time_hours <= 24),
  all(raw_data$previous_grade >= 0 &
      raw_data$previous_grade <= 100),
  all(raw_data$final_exam_score >= 0 &
      raw_data$final_exam_score <= 100),
  all(raw_data$final_grade %in% c("A", "B", "C", "D", "F"))
)

# 7. Remove unnecessary columns
clean_data <- raw_data[
  , !(names(raw_data) %in%
      c("student_id", "final_exam_score"))
]

# 8. Final dataset dimensions
cat("\nCleaned rows:", nrow(clean_data))
cat("\nCleaned columns:", ncol(clean_data))

# 9. Compare against team's existing cleaned dataset
existing_data <- read.csv(
  "Data/clean_student_performance_dataset.csv",
  stringsAsFactors = FALSE
)

cat("\nMatches existing cleaned dataset:",
    isTRUE(all.equal(clean_data, existing_data)))

# 10. Final grade distribution
cat("\n\nFinal grade distribution:\n")
print(table(clean_data$final_grade))

cat("\nData validation completed successfully.\n")
