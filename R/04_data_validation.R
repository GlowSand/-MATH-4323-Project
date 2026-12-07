
# MATH 4323 - Preprocessing and Split Validation
# Author: Ali Shaikh

source("R/02_preprocess.R")

data <- read.csv(
  "Data/clean_student_performance_dataset.csv"
)

train_idx <- read.csv(
  "Data/train_indices.csv"
)$row_index

test_idx <- read.csv(
  "Data/test_indices.csv"
)$row_index

cat("===== DATA VALIDATION REPORT =====\n")

# 1. Validate train-test split
cat("\nTotal records:", nrow(data))
cat("\nTraining records:", length(train_idx))
cat("\nTesting records:", length(test_idx))

cat("\nTraining percentage:",
    length(train_idx) / nrow(data) * 100)

cat("\nTesting percentage:",
    length(test_idx) / nrow(data) * 100)

# 2. Check for overlapping or missing observations
stopifnot(
  length(intersect(train_idx, test_idx)) == 0,
  !anyDuplicated(train_idx),
  !anyDuplicated(test_idx),
  identical(
    sort(c(train_idx, test_idx)),
    seq_len(nrow(data))
  )
)

cat("\n\nTrain-test overlap: 0")
cat("\nAll observations accounted for: TRUE\n")

# 3. Create training and testing datasets
train_data <- data[train_idx, ]
test_data <- data[test_idx, ]

# 4. Check class distributions
grades <- c("A", "B", "C", "D", "F")

distribution <- data.frame(
  Grade = grades,
  Overall = as.numeric(table(
    factor(data$final_grade, levels = grades)
  )),
  Training = as.numeric(table(
    factor(train_data$final_grade, levels = grades)
  )),
  Testing = as.numeric(table(
    factor(test_data$final_grade, levels = grades)
  ))
)

distribution$Training_Percent <- round(
  distribution$Training / nrow(train_data) * 100, 2
)

distribution$Testing_Percent <- round(
  distribution$Testing / nrow(test_data) * 100, 2
)

cat("\nClass Distribution:\n")
print(distribution)

# 5. Apply existing shared preprocessing
prepared <- prepare_train_test(
  train_data, test_data
)

# 6. Validate encoded features
stopifnot(
  ncol(prepared$x_train) == 9,
  ncol(prepared$x_test) == 9,
  !anyNA(prepared$x_train),
  !anyNA(prepared$x_test),
  !anyNA(prepared$y_train),
  !anyNA(prepared$y_test),
  all(is.finite(as.matrix(prepared$x_train))),
  all(is.finite(as.matrix(prepared$x_test))),
  !any(c("student_id", "final_exam_score",
         "final_grade") %in% names(prepared$x_train))
)

# 7. Verify standardization
means <- colMeans(
  prepared$x_train[SCALE_COLS]
)

sds <- apply(
  prepared$x_train[SCALE_COLS], 2, sd
)

cat("\nStandardized Training Means:\n")
print(round(means, 6))

cat("\nStandardized Training SDs:\n")
print(round(sds, 6))

stopifnot(
  all(abs(means) < 1e-6),
  all(abs(sds - 1) < 1e-6)
)

# 8. Save class distribution
dir.create("Data/EDA", showWarnings = FALSE)

write.csv(
  distribution,
  "Data/EDA/train_test_distribution.csv",
  row.names = FALSE
)

# 9. Visualize class proportions
png(
  "Data/EDA/train_test_distribution.png",
  width = 1000,
  height = 700
)

barplot(
  rbind(
    distribution$Training_Percent,
    distribution$Testing_Percent
  ),
  beside = TRUE,
  names.arg = grades,
  col = c("steelblue", "orange"),
  main = "Training vs Testing Grade Distribution",
  xlab = "Final Grade",
  ylab = "Percentage of Students",
  legend.text = c("Training", "Testing"),
  ylim = c(0, 45)
)

dev.off()

cat("\nAll validation checks passed successfully.\n")
