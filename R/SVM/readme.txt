R/SVM/ - Zaid's SVM section
===========================

Predicts final_grade with Support Vector Machines (e1071 package).
Uses the shared split/preprocess/metrics in the parent R/ folder.

Scripts
-------
03_svm_tune.R
- Uses ONLY the training students from Data/train_indices.csv
- Stratified 5-fold cross-validation inside the training set
- Tries linear and radial kernels over a small cost/gamma grid
- Chooses the best setting by mean CV macro F1
- Writes Data/SVM/svm_cv_results.csv and Data/SVM/svm_best_config.csv

04_svm_evaluate.R
- Refits the chosen SVM on the full training set
- Evaluates once on the held-out test set (Data/test_indices.csv)
- Writes metrics, confusion matrix, predictions, and the saved model
  into Data/SVM/

Run order (from project root)
-----------------------------
  Rscript R/01_shared_split.R      # if indices are missing/outdated
  Rscript R/SVM/03_svm_tune.R
  Rscript R/SVM/04_svm_evaluate.R

Selected model (from our run)
-----------------------------
- Linear SVM, cost = 100
- Approx. test accuracy ~0.55, test macro F1 ~0.40
- Class F is very rare; F metrics are unstable
