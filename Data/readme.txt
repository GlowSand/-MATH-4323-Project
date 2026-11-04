MATH 4323 - Shared Data Folder
==============================

Dataset cleaning summary
------------------------
- Checked for missing values, duplicates, inconsistent categories, and
  implausible numbers. No issues were found.
- Removed student_id (identifier only).
- Removed final_exam_score so we predict grades before the final exam.
- Kept all 1,000 rows. Dataset went from 12 columns to 10:
  9 predictors + final_grade.

Files in this folder (shared)
-----------------------------
raw_student_performance_dataset.csv     Original Kaggle-style data
clean_student_performance_dataset.csv   Cleaned modeling data (use this)
train_indices.csv                       Training row numbers (seed 42, ~80%)
test_indices.csv                        Test row numbers (~20%)

train_indices.csv / test_indices.csv
------------------------------------
- Created by R/01_shared_split.R
- Contain row_index values pointing into clean_student_performance_dataset.csv
- SVM and KNN should both use these so comparisons are fair

SVM-only results
----------------
See Data/SVM/ (metrics, predictions, saved model).
