# 03_svm_tune.R
# Tune linear and radial SVMs with stratified 5-fold CV on the training set.
# Primary metric: macro F1. Preprocessing is fit inside each fold only.

suppressPackageStartupMessages(library(e1071))

# Resolve project root (this file lives in R/SVM/)
args <- commandArgs(trailingOnly = FALSE)
file_arg <- grep("^--file=", args, value = TRUE)
script_path <- if (length(file_arg) > 0) {
  normalizePath(sub("^--file=", "", file_arg))
} else {
  normalizePath("R/SVM/03_svm_tune.R")
}
project_root <- dirname(dirname(dirname(script_path)))
r_dir <- file.path(project_root, "R")
svm_data_dir <- file.path(project_root, "Data", "SVM")
dir.create(svm_data_dir, recursive = TRUE, showWarnings = FALSE)

source(file.path(r_dir, "02_preprocess.R"))
source(file.path(r_dir, "utils_metrics.R"))

set.seed(42)

# ---- Load shared split ----
dat <- read.csv(
  file.path(project_root, "Data", "clean_student_performance_dataset.csv"),
  stringsAsFactors = FALSE
)
train_idx <- read.csv(
  file.path(project_root, "Data", "train_indices.csv")
)$row_index
train_df <- dat[train_idx, , drop = FALSE]
y_train_raw <- factor(train_df$final_grade, levels = GRADE_LEVELS, ordered = TRUE)

# ---- Stratified 5-fold assignment on training rows ----
make_stratified_folds <- function(y, k = 5L) {
  y <- as.character(y)
  fold_id <- integer(length(y))
  for (g in GRADE_LEVELS) {
    idx_g <- which(y == g)
    # Assign folds as evenly as possible within each class
    folds_g <- rep(seq_len(k), length.out = length(idx_g))
    folds_g <- sample(folds_g)
    fold_id[idx_g] <- folds_g
  }
  fold_id
}

fold_id <- make_stratified_folds(y_train_raw, k = 5L)
cat("Stratified fold counts by grade:\n")
print(table(grade = y_train_raw, fold = fold_id))

# ---- Parameter grids ----
linear_grid <- data.frame(
  kernel = "linear",
  cost = c(0.01, 0.1, 1, 10, 100),
  gamma = NA_real_,
  stringsAsFactors = FALSE
)

radial_grid <- expand.grid(
  kernel = "radial",
  cost = c(0.1, 1, 10, 100),
  gamma = c(0.01, 0.1, 1, 10),
  stringsAsFactors = FALSE
)
radial_grid <- radial_grid[, c("kernel", "cost", "gamma")]

param_grid <- rbind(linear_grid, radial_grid)

# ---- CV evaluation for one hyperparameter setting ----
cv_macro_f1 <- function(kernel, cost, gamma, train_df, fold_id) {
  k <- max(fold_id)
  scores <- numeric(k)

  for (f in seq_len(k)) {
    tr_rows <- which(fold_id != f)
    va_rows <- which(fold_id == f)

    prepared <- prepare_train_test(
      train_df[tr_rows, , drop = FALSE],
      train_df[va_rows, , drop = FALSE]
    )

    # Build formula: y ~ all predictors. scale=FALSE because we already standardized.
    train_frame <- cbind(final_grade = prepared$y_train, prepared$x_train)
    # Drop ordered attribute for e1071 compatibility; keep factor levels
    train_frame$final_grade <- factor(
      as.character(train_frame$final_grade),
      levels = GRADE_LEVELS
    )

    svm_args <- list(
      formula = final_grade ~ .,
      data = train_frame,
      kernel = kernel,
      cost = cost,
      scale = FALSE
    )
    if (kernel == "radial") {
      svm_args$gamma <- gamma
    }

    fit <- do.call(svm, svm_args)

    pred <- predict(fit, prepared$x_test)
    scores[f] <- macro_f1(prepared$y_test, pred)
  }

  mean(scores)
}

# ---- Grid search ----
cat("\nTuning SVM (", nrow(param_grid), " settings x 5 folds)...\n", sep = "")
results <- param_grid
results$mean_cv_macro_f1 <- NA_real_

for (i in seq_len(nrow(param_grid))) {
  ker <- param_grid$kernel[i]
  cst <- param_grid$cost[i]
  gam <- param_grid$gamma[i]
  results$mean_cv_macro_f1[i] <- cv_macro_f1(ker, cst, gam, train_df, fold_id)
  label <- if (ker == "linear") {
    sprintf("linear cost=%.3g", cst)
  } else {
    sprintf("radial cost=%.3g gamma=%.3g", cst, gam)
  }
  cat(sprintf("  [%2d/%2d] %s -> macro F1 = %.4f\n",
              i, nrow(param_grid), label, results$mean_cv_macro_f1[i]))
}

# Prefer higher macro F1; ties -> linear over radial; then smaller cost; then smaller gamma
results$kernel_rank <- ifelse(results$kernel == "linear", 0L, 1L)
results$gamma_sort <- ifelse(is.na(results$gamma), -Inf, results$gamma)
ord <- order(
  -results$mean_cv_macro_f1,
  results$kernel_rank,
  results$cost,
  results$gamma_sort
)
results <- results[ord, ]
rownames(results) <- NULL

best <- results[1, , drop = FALSE]

cat("\n=== Top 5 configurations by CV macro F1 ===\n")
print(results[seq_len(min(5L, nrow(results))),
              c("kernel", "cost", "gamma", "mean_cv_macro_f1")],
      row.names = FALSE)

cat("\n=== Selected best ===\n")
print(best[, c("kernel", "cost", "gamma", "mean_cv_macro_f1")], row.names = FALSE)

# Save full results and best config (SVM-only outputs)
results_out <- results[, c("kernel", "cost", "gamma", "mean_cv_macro_f1")]
write.csv(
  results_out,
  file.path(svm_data_dir, "svm_cv_results.csv"),
  row.names = FALSE
)
write.csv(
  best[, c("kernel", "cost", "gamma", "mean_cv_macro_f1")],
  file.path(svm_data_dir, "svm_best_config.csv"),
  row.names = FALSE
)

cat("\nWrote Data/SVM/svm_cv_results.csv\n")
cat("Wrote Data/SVM/svm_best_config.csv\n")
