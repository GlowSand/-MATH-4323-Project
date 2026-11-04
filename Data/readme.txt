MATH 4323 - Dataset Cleaning Summary

- Checked for missing values, duplicates, inconsistent categories, and implausible numbers. No issues were found.
- Removed student_id because it is an identifier.
- Removed final_exam_score to predict grades before the final exam, as we planned in Part 3 of our project.
- Kept all 1,000 rows and preserved all remaining values.
- Reduced the dataset from 12 to 10 columns: 9 predictors and the response, final_grade.
- Splitting, categorical encoding, and standardization have not been performed yet.