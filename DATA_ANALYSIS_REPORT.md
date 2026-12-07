# MATH 4323 – Data Preparation and Exploratory Analysis

**Contributor: Ali Shaikh**

## Data Cleaning

The original dataset contained 1,000 observations and 12 columns. Data validation confirmed that there were no missing values, duplicate records, or duplicate student IDs. Numerical ranges and categorical values were also examined.

The student_id and final_exam_score columns were excluded, leaving nine predictors and one categorical response variable. The resulting dataset matched the team's existing cleaned dataset.

## Exploratory Data Analysis

The analysis showed that students with higher final grades generally studied longer, attended more classes, slept longer, and had higher previous grades.

Students receiving an A studied an average of 4.65 hours, compared to 1.98 hours for students receiving an F.

The correlation matrix showed very weak linear correlations between the four original numerical predictors.

Class imbalance was identified, with F-grade students representing only 1.2% of the dataset. This supports using macro F1-score alongside classification accuracy.

## Preprocessing and Validation

The shared stratified split contained 798 training observations and 202 testing observations, with no overlapping records.

The existing categorical encoding and standardization procedures were independently validated. Standardized training features had means of approximately zero and standard deviations of one.

All implemented validation checks passed successfully.

## Implemented Files

- R/00_data_cleaning.R
- R/03_exploratory_analysis.R
- R/04_data_validation.R
- Data/EDA/ — Generated visualizations and statistical summaries

These contributions support reproducible data preparation, exploratory analysis, and consistent evaluation of the KNN and SVM classification models.