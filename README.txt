MATH 4323 - Student Grade Classification
========================================

Goal: Predict final_grade (A-F) from study habits and background factors.
      final_exam_score is NOT used (prediction before the final).

Folder map
----------
Data/          Shared dataset + train/test row indices (use these for KNN too)
Data/SVM/      SVM-only results (metrics, predictions, saved model)
R/             Shared R helpers (split, preprocess, metrics)
R/SVM/         SVM-only scripts

How to reproduce the SVM pipeline
---------------------------------
From the project root (requires R + the e1071 package):

  Rscript R/01_shared_split.R
  Rscript R/SVM/03_svm_tune.R
  Rscript R/SVM/04_svm_evaluate.R

Shared files everyone should reuse
----------------------------------
- Data/train_indices.csv
- Data/test_indices.csv
- R/02_preprocess.R   (encoding + scaling helpers)
- R/utils_metrics.R   (accuracy, confusion matrix, macro F1)

Read the readme.txt inside each folder for more detail.
