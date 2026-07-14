# Attrition Analysis: Cost & Operational Turnover Drivers

> Identifying the operational, role-specific, and cultural drivers behind a **16.1% attrition rate** and **$20.4M** in annual turnover loss.

**Tools:** R · Tableau
**Live dashboard:** [Talent Retention Strategy on Tableau Public](https://public.tableau.com/app/profile/brian.ketchens/viz/TalentRetentionStrategy/Dashboard1)

![Talent Retention Strategy dashboard: KPI headline bar, attrition cost by job role, overtime multiplier, and the job-satisfaction vs. work-life-balance risk matrix](assets/dashboard-overview.png)

---

## Executive Summary

**Problem.** The organization is losing employees at an overall rate of **16.1%** across a workforce of **1,470**, translating to an estimated **$20.4M** in turnover cost. Structural workflow constraints — mandatory overtime chief among them — are compounding workforce instability in high-volume areas.

**Objective.** Isolate the primary operational, role-specific, and cultural bottlenecks driving flight risk, and establish a data-driven framework for targeted HR and operational retention interventions that recover lost financial capital.

---

## Tech Stack & Methodology

| Layer | Tooling | What it did |
|---|---|---|
| Analysis & feature prep | **R** (`tidyverse`) | Profiled the workforce matrix, engineered the numeric attrition target, and binned continuous metrics into discrete risk categories |
| Business intelligence | **Tableau** | Built and deployed a high-contrast executive dashboard optimized for stakeholder scannability |

---

## Exploratory Data Analysis

Before any dashboard work, a structured EDA phase in R profiled the workforce matrix and screened variables down to the handful that actually move attrition.

- **Univariate profiling** — established baseline population boundaries across all **1,470** records.
- **Bivariate screening** — aggregated attrition rates against operational structures, which flagged **Job Role** and **Overtime** as the dominant signals.
- **Multivariate cross-tabulation** — crossed the survey scores to isolate the compound cultural effect, showing that critical environmental burnout (Work-Life Balance = 1) overrides otherwise positive job-satisfaction scores.

### EDA Script

```r
# ==============================================================================
# EXPLORATORY DATA ANALYSIS (EDA) OVERVIEW
# Language: R
# Objective: Target specific operational and cultural friction points for dashboarding.
# ==============================================================================

library(tidyverse)

# 1. Load Workforce Data
IBM_HR_Analytics <- read_csv("data/IBM_HR_Analytics.csv")

# 2. Compute Numeric Target Metric for Aggregations
IBM_HR_Analytics <- IBM_HR_Analytics %>%
  mutate(AttritionNumeric = ifelse(Attrition == "Yes", 1, 0))

# 3. Target Variable Profiling (Categorical Screening)
Job_Role_Screening <- IBM_HR_Analytics %>%
  group_by(JobRole) %>%
  summarise(
    Total_Employees = n(),
    Attrition_Count = sum(AttritionNumeric),
    Attrition_Rate  = mean(AttritionNumeric)
  ) %>%
  arrange(desc(Attrition_Rate))

# 4. Feature Isolation (The Overtime Catalyst Matrix)
Overtime_Analysis <- IBM_HR_Analytics %>%
  group_by(OverTime) %>%
  summarise(Avg_Attrition = mean(AttritionNumeric))

# 5. Multivariate Cross-Tabulation (Satisfaction & Work-Life Balance)
Satisfaction_Matrix <- IBM_HR_Analytics %>%
  group_by(JobSatisfaction, WorkLifeBalance) %>%
  summarise(Avg_Attrition = mean(AttritionNumeric), .groups = "drop") %>%
  pivot_wider(names_from = WorkLifeBalance, values_from = Avg_Attrition)
```

---

## Key Diagnostic Insights

### 1. Financial Impact by Job Role

Loss is heavily concentrated in three talent bottlenecks:

| Job Role | Attrition Cost | Share of Total Loss |
|---|---:|---:|
| Sales Executive | **$7.68M** | ~38% |
| Laboratory Technician | **$3.26M** | ~16% |
| Research Scientist | **$2.35M** | ~12% |
| *All other roles combined* | *$7.12M* | *~35%* |

These three roles carry roughly **two-thirds of total financial exposure**.

#### Exposure is not the same as risk

Ranking by *cost* and ranking by *attrition rate* produce two different lists, and conflating them leads to the wrong intervention.

| Ranked by cost (exposure) | Ranked by rate (individual risk) |
|---|---|
| 1. Sales Executive | 1. Sales Representative |
| 2. Laboratory Technician | 2. Laboratory Technician |
| 3. Research Scientist | 3. Human Resources |

Sales Executives top the cost chart in large part because there are a lot of them — the role is high-headcount, so even a moderate exit rate compounds into the single largest dollar figure. Sales *Representatives*, by contrast, are a smaller population leaving at a far higher rate: a severe individual-risk problem that barely registers on the cost chart.

> **Strategic takeaway:** These two views answer different questions, and the decision-maker has to pick one.
> - **Optimizing for financial recovery** → fund retention in Sales Executives and Laboratory Technicians, where each percentage point of improvement moves the most dollars.
> - **Optimizing for workforce stability** → fund Sales Representatives, where the underlying job design is failing the people in it, regardless of what it costs the P&L.
>
> **Laboratory Technicians are the only role that ranks top-three on both.** They are the unambiguous first move — high individual risk *and* high financial exposure, with no tradeoff to argue about.

### 2. The Overtime Catalyst

| Cohort | Attrition Rate |
|---|---:|
| Overtime | **30.5%** |
| No overtime | **10.4%** |

Employees working mandatory overtime exit at **nearly 3× the rate** of non-overtime staff.

> **Strategic takeaway:** Squeezing additional hours out of the current workforce yields diminishing returns — the marginal capacity gained is offset by the replacement cost it triggers.

### 3. Cultural Danger Zones (Satisfaction Matrix)

Crossing the two discrete survey metrics (each scored 1–4) reveals a clear flight-risk ceiling:

- **47.1% attrition** where Job Satisfaction = 1 **and** Work-Life Balance = 1 — the highest-risk cell in the matrix *(n = 17)*.
- **38.1% attrition** where Job Satisfaction = 3 (moderate) but Work-Life Balance = 1 (rock bottom) *(n = 21)*.

**A note on cell sizes.** The extreme corners of this matrix are thinly populated — the 47.1% figure represents 8 departures out of 17 employees, and one additional exit would move it roughly six points. These cells are **directional, not precise**. What makes the finding credible is not any single cell but the *consistency of the pattern across the WLB = 1 column*, where attrition stays elevated at every level of job satisfaction. The column is the evidence; the individual cells are illustrations of it.

> **Strategic takeaway:** A severe drop in Work-Life Balance acts as an **independent** driver of attrition. Moderate-to-high job satisfaction does not offset severe environmental burnout — an employee who likes the work still leaves when the schedule is untenable. Interventions aimed at satisfaction (recognition, role design, engagement programs) will not reach this population; only interventions that change the hours will.

---

## Dashboard Architecture & Design Philosophy

This project deliberately moves away from generic, cluttered dashboards in favor of a minimalist executive design language.

**Intentional color coding.** A strict two-tone semantic palette. Neutral slate gray (`#EFEFEF` baseline) marks stable operations; a single signature coral accent is reserved exclusively for operational friction and danger zones — so executive attention lands where it should within seconds.

**Visual slicing.** Oversized row-header margins and cluttered layout containers were stripped out to maximize horizontal real estate, preserving full text readability and a natural left-to-right analytical flow.

---

## Repository Structure

```text
.
├── assets/        # Dashboard screenshots and design assets
├── data/          # Raw workforce table
├── scripts/       # EDA and feature-binning scripts in R
└── tableau/       # Tableau workbook
```

---

## Data Source

IBM HR Analytics Employee Attrition & Performance — a synthetic dataset of 1,470 employee records created by IBM data scientists to model attrition drivers.
