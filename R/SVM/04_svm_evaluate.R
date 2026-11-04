# 04_svm_evaluate.R
# Refit the selected SVM on the full training set and evaluate on the held-out test set.
# Does not use test results to choose hyperparameters.

suppressPackageStartupMessages(library(e1071))

# Resolve project root (this file lives in R/SVM/)
args <- commandArgs(trailingOnly = FALSE)
file_arg <- grep("^--file=", args, value = TRUE)
script_path <- if (length(file_arg) > 0) {
  normalizePath(sub("^--file=", "", file_arg))
} else {
  normalizePath("R/SVM/04_svm_evaluate.R")
}
project_root <- dirname(dirname(dirname(script_path)))
r_dir <- file.path(project_root, "R")
svm_data_dir <- file.path(project_root, "Data", "SVM")
dir.create(svm_data_dir, recursive = TRUE, showWarnings = FALSE)

source(file.path(r_dir, "02_preprocess.R"))
source(file.path(r_dir, "utils_metrics.R"))

set.seed(42)

# ---- Load data, shared split, and best CV config ----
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
best <- read.csv(
  file.path(svm_data_dir, "svm_best_config.csv"),
  stringsAsFactors = FALSE
)

train_df <- dat[train_idx, , drop = FALSE]
test_df <- dat[test_idx, , drop = FALSE]

prepared <- prepare_train_test(train_df, test_df)

train_frame <- cbind(final_grade = prepared$y_train, prepared$x_train)
train_frame$final_grade <- factor(
  as.character(train_frame$final_grade),
  levels = GRADE_LEVELS
)

kernel <- best$kernel[1]
cost <- best$cost[1]
gamma <- best$gamma[1]

cat("Refitting selected SVM on full training set:\n")
cat(sprintf("  kernel = %s, cost = %s", kernel, cost))
if (kernel == "radial" && !is.na(gamma)) {
  cat(sprintf(", gamma = %s", gamma))
}
cat(sprintf("\n  CV macro F1 = %.4f\n\n", best$mean_cv_macro_f1[1]))

svm_args <- list(
  formula = final_grade ~ .,
  data = train_frame,
  kernel = kernel,
  cost = cost,
  scale = FALSE
)
if (kernel == "radial" && !is.na(gamma)) {
  svm_args$gamma <- gamma
}

fit <- do.call(svm, svm_args)

# ---- Test evaluation ----
pred_test <- predict(fit, prepared$x_test)
truth_test <- prepared$y_test

cm <- confusion_matrix(truth_test, pred_test)
acc <- accuracy_from_cm(cm)
f1_table <- per_class_f1(cm)
macro <- mean(f1_table$f1)

cat("=== Test set performance ===\n")
cat(sprintf("Accuracy:  %.4f\n", acc))
cat(sprintf("Macro F1:  %.4f\n\n", macro))
cat("Confusion matrix (rows = true, cols = predicted):\n")
print(cm)
cat("\nPer-class metrics:\n")
print(f1_table, row.names = FALSE)
cat("\nNote: class F has very few test cases (n =",
    sum(as.character(truth_test) == "F"),
    "); F-class metrics are unstable.\n")

# Save artifacts for the group comparison write-up (SVM-only outputs)
write.csv(
  as.data.frame.matrix(cm),
  file.path(svm_data_dir, "svm_test_confusion.csv")
)
metrics_out <- data.frame(
  accuracy = acc,
  macro_f1 = macro,
  kernel = kernel,
  cost = cost,
  gamma = gamma,
  cv_macro_f1 = best$mean_cv_macro_f1[1],
  stringsAsFactors = FALSE
)
write.csv(
  metrics_out,
  file.path(svm_data_dir, "svm_test_metrics.csv"),
  row.names = FALSE
)
write.csv(
  f1_table,
  file.path(svm_data_dir, "svm_test_per_class.csv"),
  row.names = FALSE
)

# Save predictions for Richard's comparison work
pred_df <- data.frame(
  row_index = test_idx,
  true_grade = as.character(truth_test),
  pred_grade = as.character(pred_test),
  stringsAsFactors = FALSE
)
write.csv(
  pred_df,
  file.path(svm_data_dir, "svm_test_predictions.csv"),
  row.names = FALSE
)

# Save the fitted model
saveRDS(fit, file.path(svm_data_dir, "svm_final_model.rds"))
saveRDS(prepared$prep, file.path(svm_data_dir, "svm_preprocessor.rds"))

cat("\nWrote Data/SVM/svm_test_confusion.csv\n")
cat("Wrote Data/SVM/svm_test_metrics.csv\n")
cat("Wrote Data/SVM/svm_test_per_class.csv\n")
cat("Wrote Data/SVM/svm_test_predictions.csv\n")
cat("Wrote Data/SVM/svm_final_model.rds\n")
cat("Wrote Data/SVM/svm_preprocessor.rds\n")
