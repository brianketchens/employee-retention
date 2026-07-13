install.packages('tidyverse')

# Load the tidyverse package (handles ggplot2, dplyr, readr, etc.)
library(tidyverse)

# ==========================================
# 1. LOAD THE DATA 
# ==========================================
IBM_HR_Analytics <- read_csv("IBM_HR_Analytics.csv")

# ==========================================
# 2. DATA ENGINEERING: Create AttritionNumeric
# ==========================================
# Convert Attrition to numeric
IBM_HR_Analytics <- IBM_HR_Analytics %>% 
  mutate(AttritionNumeric = ifelse(Attrition == "Yes", 1, 0))

# ==========================================
# 3. PHASE 1: HIGH-LEVEL BASELINE PROFILING
# ==========================================
# Baseline Metrics
table(IBM_HR_Analytics$Attrition)

# Summary stats saved to environment
Workforce_Summary <- IBM_HR_Analytics %>% 
  select(Age, TotalWorkingYears, YearsAtCompany) %>% 
  summary()

# ==========================================
# 4.CATEGORICAL SCREENING (JOB ROLE)
# ==========================================
# Attrition rates grouped by job role
Job_Role_Screening <- IBM_HR_Analytics %>%
  group_by(JobRole) %>%
  summarise(
    Total_Employees = n(),
    Attrition_Count = sum(AttritionNumeric),
    Attrition_Rate = mean(AttritionNumeric)
  ) %>%
  arrange(desc(Attrition_Rate))


# ==========================================
# Overtime as catalyst
# ==========================================
# Note the capital 'T' in OverTime
Overtime_Plot <- ggplot(IBM_HR_Analytics, aes(x = OverTime, fill = Attrition)) +
  geom_bar(position = "fill") +
  scale_y_continuous(labels = scales::percent) +
  theme_minimal() +
  labs(title = "Attrition Distribution by Overtime Requirement Status",
       y = "Percentage of Workforce", 
       x = "Mandatory Overtime")

# Viz
Overtime_Plot

# ==========================================
# 6. Cross-tab matrix
# ==========================================

Satisfaction_Matrix <- IBM_HR_Analytics %>%
  group_by(JobSatisfaction, WorkLifeBalance) %>%
  summarise(Avg_Attrition = mean(AttritionNumeric), .groups = 'drop') %>%
  spread(key = WorkLifeBalance, value = Avg_Attrition)




