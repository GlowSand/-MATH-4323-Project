# utils_metrics.R
# Confusion-matrix helpers and macro F1 for multi-class classification.

# Build a confusion matrix with fixed class order (rows = true, cols = predicted).
confusion_matrix <- function(truth, pred, classes = c("A", "B", "C", "D", "F")) {
  truth <- factor(truth, levels = classes)
  pred <- factor(pred, levels = classes)
  table(truth = truth, pred = pred)
}

# Overall accuracy from a confusion matrix.
accuracy_from_cm <- function(cm) {
  sum(diag(cm)) / sum(cm)
}

# Per-class precision, recall, F1; then unweighted (macro) averages.
# Macro F1 treats each grade equally, which matters when F is rare.
per_class_f1 <- function(cm) {
  classes <- rownames(cm)
  out <- data.frame(
    class = classes,
    precision = NA_real_,
    recall = NA_real_,
    f1 = NA_real_,
    support = as.integer(rowSums(cm)),
    stringsAsFactors = FALSE
  )

  for (i in seq_along(classes)) {
    tp <- cm[i, i]
    fp <- sum(cm[, i]) - tp
    fn <- sum(cm[i, ]) - tp
    precision <- if ((tp + fp) == 0) 0 else tp / (tp + fp)
    recall <- if ((tp + fn) == 0) 0 else tp / (tp + fn)
    f1 <- if ((precision + recall) == 0) 0 else 2 * precision * recall / (precision + recall)
    out$precision[i] <- precision
    out$recall[i] <- recall
    out$f1[i] <- f1
  }
  out
}

macro_f1 <- function(truth, pred, classes = c("A", "B", "C", "D", "F")) {
  cm <- confusion_matrix(truth, pred, classes = classes)
  mean(per_class_f1(cm)$f1)
}

accuracy <- function(truth, pred) {
  mean(as.character(truth) == as.character(pred))
}
