
# MATH 4323 - Exploratory Data Analysis
# Author: Ali Shaikh

data <- read.csv(
  "Data/clean_student_performance_dataset.csv"
)

data$final_grade <- factor(
  data$final_grade,
  levels = c("A", "B", "C", "D", "F")
)

# Create output folder
dir.create("Data/EDA", showWarnings = FALSE)

# 1. Grade distribution
png("Data/EDA/grade_distribution.png",
    width = 1000, height = 700)

barplot(
  table(data$final_grade),
  col = "steelblue",
  main = "Final Grade Distribution",
  xlab = "Final Grade",
  ylab = "Number of Students"
)

dev.off()

# 2. Numerical predictors by grade
features <- c(
  "study_time_hours",
  "attendance_percent",
  "sleep_hours",
  "previous_grade"
)

labels <- c(
  "Study Hours",
  "Attendance Percentage",
  "Sleep Hours",
  "Previous Grade"
)

for (i in seq_along(features)) {

  png(
    paste0("Data/EDA/", features[i], ".png"),
    width = 1000,
    height = 700
  )

  boxplot(
    data[[features[i]]] ~ data$final_grade,
    col = "lightblue",
    main = paste(labels[i], "by Final Grade"),
    xlab = "Final Grade",
    ylab = labels[i]
  )

  dev.off()
}

# 3. Correlation matrix
cor_matrix <- cor(data[features])

cat("\nCorrelation Matrix:\n")
print(round(cor_matrix, 3))

write.csv(
  cor_matrix,
  "Data/EDA/correlation_matrix.csv"
)

png("Data/EDA/correlation_matrix.png",
    width = 1000, height = 800)

heatmap(
  cor_matrix,
  Rowv = NA,
  Colv = NA,
  scale = "none",
  margins = c(12, 12),
  col = colorRampPalette(
    c("blue", "white", "red")
  )(100),
  breaks = seq(-1, 1, length.out = 101),
  main = "Numerical Feature Correlations"
)

dev.off()

# 4. Average predictor values by grade
grade_summary <- aggregate(
  data[features],
  by = list(Final_Grade = data$final_grade),
  FUN = mean
)

grade_summary[features] <- round(
  grade_summary[features], 2
)

cat("\nAverage Student Characteristics by Grade:\n")
print(grade_summary)

write.csv(
  grade_summary,
  "Data/EDA/grade_summary.csv",
  row.names = FALSE
)

# 5. Grade percentages
cat("\nGrade Percentages:\n")
print(round(prop.table(table(data$final_grade)) * 100, 2))

cat("\nExploratory data analysis completed successfully.\n")
cat("Results saved in Data/EDA/\n")
