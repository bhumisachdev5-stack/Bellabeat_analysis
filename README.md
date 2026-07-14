# Bellabeat Smart Device Usage Analysis

## About this project

This is my capstone project for the Google Data Analytics Professional Certificate. The business task is to analyze smart device usage data and find insights that can help Bellabeat's marketing strategy.

**Tools:** R (ggplot2, dplyr, lubridate, tidyr)  
**Dataset:** Simulated FitBit tracker data - 30 users over 31 days

> Note: The original Kaggle dataset (Fitbit Fitness Tracker Data) had privacy limitations so I created a simulated version based on the same structure.

---

## Business question

*How can Bellabeat use smart device usage trends to inform their marketing strategy?*

---

## What the data shows

**Steps:**
- Average daily steps is around 7,100 which is below the commonly recommended 10,000 step goal
- Only a fraction of users consistently hit the 10k mark
- Two clear activity peaks in the day - around 8AM (morning commute/workout) and 6PM (evening)

**Sleep:**
- A significant portion of users sleep less than 6 hours - more than I expected
- Sleep logging is inconsistent - not all users log every night (about 78% completion)

**Sedentary time:**
- Users spend a huge chunk of their day sedentary (~13 hours)
- Even "active" users have high sedentary time when not exercising

**Steps vs Calories:**
- Strong positive correlation as expected - more steps means more calories burned
- This confirms step tracking is a useful and meaningful metric

---

## Recommendations for Bellabeat

1. **Add inactivity reminders** - if a user has been sitting for 60+ minutes, send a nudge to get up and walk
2. **Sleep coaching feature** - identify users who consistently under-sleep and suggest a bedtime
3. **Step challenges** - gamification to help users reach the 10k daily goal
4. **Time notifications better** - send motivational messages at 7:30AM and 5:30PM when users are about to hit peak activity
5. **Weekly summaries** - show users how their stats compare to the recommended benchmarks

---

## Visualizations created

- `plot1_steps_calories.png` - scatter plot showing steps vs calories burned
- `plot2_activity_breakdown.png` - pie chart of how users spend their active minutes
- `plot3_sleep_distribution.png` - how many users are getting enough sleep
- `plot4_hourly_steps.png` - step activity by hour of day
- `plot5_user_segments.png` - bubble chart grouping users by activity level

---

## How to run

```r
# make sure you have R and RStudio installed
install.packages("pacman")
library(pacman)
p_load(dplyr, ggplot2, lubridate, tidyr, scales, readr)

source("bellabeat_analysis.R")
# this will generate the CSVs and save all 5 plots
```

---

## What I learned from this project

- How to simulate a realistic dataset in R using rnorm and expand.grid
- Using dplyr for data transformation (group_by, summarise, mutate, pivot_longer)
- Custom ggplot2 themes
- Thinking through what the data means for a real business decision
