# 01_shared_split.R
# Create a reproducible stratified 80/20 train/test split on final_grade.
# Saves row indices so SVM and KNN use the same observations.

set.seed(42)

# Locate project root whether we run from repo root or from R/
args <- commandArgs(trailingOnly = FALSE)
file_arg <- grep("^--file=", args, value = TRUE)
script_path <- if (length(file_arg) > 0) {
  normalizePath(sub("^--file=", "", file_arg))
} else {
  normalizePath("R/01_shared_split.R")
}
project_root <- dirname(dirname(script_path))

data_path <- file.path(project_root, "Data", "clean_student_performance_dataset.csv")
dat <- read.csv(data_path, stringsAsFactors = FALSE)

n <- nrow(dat)
grades <- dat$final_grade
stopifnot(all(grades %in% c("A", "B", "C", "D", "F")))

# Stratified split: within each grade, put ~80% of rows in train
train_idx <- integer(0)
test_idx <- integer(0)

for (g in c("A", "B", "C", "D", "F")) {
  idx_g <- which(grades == g)
  n_g <- length(idx_g)
  n_train_g <- floor(0.8 * n_g)
  # Keep at least one test observation when the class has 2+ rows
  if (n_g >= 2 && n_train_g >= n_g) {
    n_train_g <- n_g - 1L
  }
  if (n_g >= 1 && n_train_g < 1L) {
    n_train_g <- 1L
  }
  shuffled <- sample(idx_g)
  train_idx <- c(train_idx, shuffled[seq_len(n_train_g)])
  test_idx <- c(test_idx, shuffled[seq(n_train_g + 1L, n_g)])
}

train_idx <- sort(train_idx)
test_idx <- sort(test_idx)

# Sanity checks
stopifnot(length(intersect(train_idx, test_idx)) == 0)
stopifnot(length(union(train_idx, test_idx)) == n)
stopifnot(all(sort(c(train_idx, test_idx)) == seq_len(n)))

cat("Total rows:", n, "\n")
cat("Train size:", length(train_idx),
    sprintf("(%.1f%%)\n", 100 * length(train_idx) / n))
cat("Test size:", length(test_idx),
    sprintf("(%.1f%%)\n", 100 * length(test_idx) / n))
cat("\nGrade counts (overall / train / test):\n")
for (g in c("A", "B", "C", "D", "F")) {
  cat(sprintf(
    "  %s: %d / %d / %d\n",
    g,
    sum(grades == g),
    sum(grades[train_idx] == g),
    sum(grades[test_idx] == g)
  ))
}

train_out <- file.path(project_root, "Data", "train_indices.csv")
test_out <- file.path(project_root, "Data", "test_indices.csv")
write.csv(data.frame(row_index = train_idx), train_out, row.names = FALSE)
write.csv(data.frame(row_index = test_idx), test_out, row.names = FALSE)

cat("\nWrote:", train_out, "\n")
cat("Wrote:", test_out, "\n")
