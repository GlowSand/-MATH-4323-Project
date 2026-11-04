# 02_preprocess.R
# Encode categoricals numerically and standardize predictors.
# Fit parameters on a training set only; apply those same parameters to new data.
# This prevents data leakage (test/validation means must not enter the transform).

GRADE_LEVELS <- c("A", "B", "C", "D", "F")

PARENTAL_ED_LEVELS <- c("None", "High School", "Bachelors", "Masters", "PhD")

NUMERIC_RAW <- c(
  "study_time_hours",
  "attendance_percent",
  "sleep_hours",
  "previous_grade"
)

# Columns that will be standardized after encoding
SCALE_COLS <- c(
  NUMERIC_RAW,
  "parental_education"
)

# Encode raw columns to a numeric predictor matrix + factor response.
# Does NOT standardize; call fit_preprocessor / transform_data for that.
encode_features <- function(df) {
  stopifnot(all(c(
    "gender", "study_time_hours", "attendance_percent", "sleep_hours",
    "parental_education", "internet_access", "extracurricular_activities",
    "part_time_job", "previous_grade", "final_grade"
  ) %in% names(df)))

  # Binary categoricals -> 0/1
  gender_male <- as.integer(df$gender == "Male")
  internet_yes <- as.integer(df$internet_access == "Yes")
  extracurricular_yes <- as.integer(df$extracurricular_activities == "Yes")
  part_time_job_yes <- as.integer(df$part_time_job == "Yes")

  # Ordered parental education -> 0..4
  pe <- match(df$parental_education, PARENTAL_ED_LEVELS)
  if (anyNA(pe)) {
    bad <- unique(df$parental_education[is.na(pe)])
    stop("Unknown parental_education values: ", paste(bad, collapse = ", "))
  }
  parental_education <- as.numeric(pe - 1L)

  x <- data.frame(
    study_time_hours = as.numeric(df$study_time_hours),
    attendance_percent = as.numeric(df$attendance_percent),
    sleep_hours = as.numeric(df$sleep_hours),
    previous_grade = as.numeric(df$previous_grade),
    parental_education = parental_education,
    gender_male = gender_male,
    internet_yes = internet_yes,
    extracurricular_yes = extracurricular_yes,
    part_time_job_yes = part_time_job_yes,
    stringsAsFactors = FALSE
  )

  y <- factor(df$final_grade, levels = GRADE_LEVELS, ordered = TRUE)

  list(x = x, y = y)
}

# Learn means and SDs for SCALE_COLS from a training feature data frame.
fit_preprocessor <- function(x_train) {
  stopifnot(all(SCALE_COLS %in% names(x_train)))
  means <- sapply(SCALE_COLS, function(col) mean(x_train[[col]]))
  sds <- sapply(SCALE_COLS, function(col) sd(x_train[[col]]))
  # Guard against zero SD (constant column)
  sds[sds == 0 | is.na(sds)] <- 1
  list(means = means, sds = sds, scale_cols = SCALE_COLS)
}

# Apply a fitted preprocessor: (x - mean) / sd on scale_cols; leave binaries as-is.
transform_data <- function(x, prep) {
  out <- x
  for (col in prep$scale_cols) {
    out[[col]] <- (x[[col]] - prep$means[[col]]) / prep$sds[[col]]
  }
  out
}

# Convenience: encode + fit prep on train, transform train (and optionally test).
prepare_train_test <- function(df_train, df_test = NULL) {
  enc_train <- encode_features(df_train)
  prep <- fit_preprocessor(enc_train$x)
  x_train <- transform_data(enc_train$x, prep)
  result <- list(
    x_train = x_train,
    y_train = enc_train$y,
    prep = prep
  )
  if (!is.null(df_test)) {
    enc_test <- encode_features(df_test)
    result$x_test <- transform_data(enc_test$x, prep)
    result$y_test <- enc_test$y
  }
  result
}

# ---------------------------------------------------------------------------
# Demo / self-check when run as a script
# ---------------------------------------------------------------------------
if (sys.nframe() == 0L) {
  args <- commandArgs(trailingOnly = FALSE)
  file_arg <- grep("^--file=", args, value = TRUE)
  script_path <- if (length(file_arg) > 0) {
    normalizePath(sub("^--file=", "", file_arg))
  } else {
    normalizePath("R/02_preprocess.R")
  }
  project_root <- dirname(dirname(script_path))

  dat <- read.csv(
    file.path(project_root, "Data", "clean_student_performance_dataset.csv"),
    stringsAsFactors = FALSE
  )
  train_idx <- read.csv(
    file.path(project_root, "Data", "train_indices.csv")
  )$row_index
  test_idx <- read.csv(
    file.path(project_root, "Data", "test_indices.csv")
  )$row_index

  prepared <- prepare_train_test(dat[train_idx, ], dat[test_idx, ])

  cat("Encoded + standardized predictor columns:\n")
  print(names(prepared$x_train))
  cat("\nTraining means of scaled columns (should be ~0):\n")
  print(round(colMeans(prepared$x_train[SCALE_COLS]), 8))
  cat("\nTraining SDs of scaled columns (should be ~1):\n")
  print(round(apply(prepared$x_train[SCALE_COLS], 2, sd), 8))
  cat("\nBinary columns left unscaled (train means):\n")
  bin_cols <- c("gender_male", "internet_yes", "extracurricular_yes", "part_time_job_yes")
  print(round(colMeans(prepared$x_train[bin_cols]), 4))
  cat("\nResponse levels:", paste(levels(prepared$y_train), collapse = ", "), "\n")
  cat("Train / test rows:", nrow(prepared$x_train), "/", nrow(prepared$x_test), "\n")
}
