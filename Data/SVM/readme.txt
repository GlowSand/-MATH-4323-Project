Data/SVM/ - SVM output files (Zaid)
===================================

Created by R/SVM/03_svm_tune.R and R/SVM/04_svm_evaluate.R.
Safe for Richard to use when comparing models.

Tuning outputs
--------------
svm_cv_results.csv     All kernel/cost/gamma settings and CV macro F1
svm_best_config.csv    Winning setting chosen by CV (used for final model)

Test evaluation outputs
-----------------------
svm_test_metrics.csv      Overall accuracy + macro F1 on the test set
svm_test_confusion.csv    Confusion matrix (rows = true, cols = predicted)
svm_test_per_class.csv    Precision / recall / F1 for A,B,C,D,F
svm_test_predictions.csv  Per-test-student true grade vs SVM prediction
                          (includes original row_index for joining)

Saved model objects
-------------------
svm_final_model.rds       Fitted e1071 SVM (R readRDS)
svm_preprocessor.rds      Train-set means/SDs used for scaling

Note: shared train/test indices are NOT here; they are in Data/
(train_indices.csv, test_indices.csv) so KNN can use the same split.
