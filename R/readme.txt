R/ - Shared scripts (for SVM and KNN)
=====================================

These files are NOT SVM-only. KNN should reuse them so both models
use the same students and the same preprocessing ideas.

01_shared_split.R
-----------------
- Makes a reproducible stratified 80/20 train/test split on final_grade
- Seed = 42
- Writes Data/train_indices.csv and Data/test_indices.csv
- Indices are row numbers into Data/clean_student_performance_dataset.csv

02_preprocess.R
---------------
- Turns categorical predictors into numbers
- Standardizes numeric predictors using training-set mean/SD only
- Main helpers: encode_features(), fit_preprocessor(), transform_data(),
  prepare_train_test()
- Important: fit scaling on train only, then apply to validation/test
  (avoids data leakage)

utils_metrics.R
---------------
- Shared scoring helpers: confusion matrix, accuracy, macro F1
- Macro F1 averages F1 across A,B,C,D,F equally (helpful with rare F's)

SVM-specific scripts live in R/SVM/
