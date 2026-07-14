# Bellabeat Smart Device Usage Analysis
# Author: Bhumi Sachdev
# Tool: R
# Dataset: FitBit tracker data (Kaggle) - simulated version

# install packages if not already installed
if (!require("pacman")) install.packages("pacman")
pacman::p_load(dplyr, ggplot2, lubridate, tidyr, scales, readr)

set.seed(42)

# ---- SECTION 1: Create the dataset ----
# Note: the actual Kaggle dataset has more users and columns
# I simulated a version with 30 users and 31 days for this project

n_users <- 30
n_days  <- 31
start_date <- as.Date("2016-04-12")

user_ids <- paste0("U", formatC(1:n_users, width = 3, flag = "0"))

# daily activity data
daily_activity <- expand.grid(
  Id           = user_ids,
  ActivityDate = seq(start_date, by = "day", length.out = n_days),
  stringsAsFactors = FALSE
) %>%
  mutate(
    # assign user types - mostly moderate users
    user_type = sample(c("Active", "Moderate", "Sedentary"), n(),
                       replace = TRUE, prob = c(0.3, 0.45, 0.25)),
    TotalSteps = case_when(
      user_type == "Active"    ~ as.integer(rnorm(n(), 11000, 2000)),
      user_type == "Moderate"  ~ as.integer(rnorm(n(), 7500, 1500)),
      TRUE                     ~ as.integer(rnorm(n(), 3500, 1200))
    ),
    TotalSteps           = pmax(TotalSteps, 500L),
    TotalDistance        = round(TotalSteps * 0.000762, 2),
    VeryActiveMinutes = case_when(
      user_type == "Active"   ~ as.integer(rnorm(n(), 40, 12)),
      user_type == "Moderate" ~ as.integer(rnorm(n(), 18, 8)),
      TRUE                    ~ as.integer(rnorm(n(), 5, 4))
    ),
    FairlyActiveMinutes  = as.integer(rnorm(n(), 20, 8)),
    LightlyActiveMinutes = as.integer(rnorm(n(), 180, 40)),
    SedentaryMinutes     = as.integer(rnorm(n(), 800, 120)),
    Calories = as.integer(1500 + TotalSteps * 0.04 + VeryActiveMinutes * 5 + rnorm(n(), 0, 80))
  ) %>%
  mutate(across(where(is.integer), ~ pmax(.x, 0L)))

# sleep data - not everyone logs sleep every night (0.78 sample)
sleep_data <- expand.grid(
  Id       = user_ids,
  SleepDay = seq(start_date, by = "day", length.out = n_days),
  stringsAsFactors = FALSE
) %>%
  sample_frac(0.78) %>%
  mutate(
    TotalMinutesAsleep = as.integer(rnorm(n(), 420, 60)),
    TotalTimeInBed     = TotalMinutesAsleep + as.integer(rnorm(n(), 30, 15))
  ) %>%
  mutate(across(where(is.integer), ~ pmax(.x, 180L)))

# hourly steps - to see when people are most active during the day
hourly_steps <- expand.grid(
  Id   = user_ids,
  hour = 0:23,
  stringsAsFactors = FALSE
) %>%
  mutate(
    StepTotal = case_when(
      hour %in% 0:5   ~ as.integer(rnorm(n(), 20, 15)),
      hour %in% 6:8   ~ as.integer(rnorm(n(), 500, 200)),
      hour %in% 9:11  ~ as.integer(rnorm(n(), 400, 150)),
      hour %in% 12:13 ~ as.integer(rnorm(n(), 350, 130)),
      hour %in% 14:16 ~ as.integer(rnorm(n(), 430, 160)),
      hour %in% 17:19 ~ as.integer(rnorm(n(), 550, 200)),
      hour %in% 20:21 ~ as.integer(rnorm(n(), 300, 120)),
      TRUE             ~ as.integer(rnorm(n(), 100, 60))
    ),
    StepTotal = pmax(StepTotal, 0L)
  )

# save CSVs so I can load them in Tableau later
write_csv(daily_activity, "daily_activity.csv")
write_csv(sleep_data, "sleep_data.csv")
write_csv(hourly_steps, "hourly_steps.csv")
cat("Datasets saved\n")


# ---- SECTION 2: Visualizations ----

# custom theme - trying to match Bellabeat's brand (pink and teal)
theme_bellabeat <- theme_minimal(base_size = 12) +
  theme(
    plot.title    = element_text(face = "bold", size = 13),
    plot.subtitle = element_text(colour = "grey50", size = 10),
    legend.position = "bottom"
  )

PINK  <- "#E91E8C"
TEAL  <- "#1EC9B4"
GOLD  <- "#F5A623"
SLATE <- "#445566"


# Plot 1: Steps vs Calories
# expected a strong positive relationship here
p1 <- ggplot(daily_activity, aes(x = TotalSteps, y = Calories)) +
  geom_point(alpha = 0.35, colour = TEAL, size = 1.8) +
  geom_smooth(method = "lm", se = TRUE, colour = PINK, linewidth = 1.2) +
  scale_x_continuous(labels = comma) +
  scale_y_continuous(labels = comma) +
  labs(
    title    = "Steps vs. Calories Burned",
    subtitle = "More steps = more calories burned (as expected)",
    x = "Total Daily Steps",
    y = "Calories Burned"
  ) +
  theme_bellabeat

ggsave("plot1_steps_calories.png", p1, width = 8, height = 5, dpi = 150)
cat("Plot 1 saved\n")


# Plot 2: How users spend their active minutes
# the sedentary number is really high which is interesting
activity_summary <- daily_activity %>%
  summarise(
    `Very Active`    = mean(VeryActiveMinutes),
    `Fairly Active`  = mean(FairlyActiveMinutes),
    `Lightly Active` = mean(LightlyActiveMinutes),
    `Sedentary`      = mean(SedentaryMinutes)
  ) %>%
  pivot_longer(everything(), names_to = "Type", values_to = "Minutes") %>%
  mutate(
    pct  = Minutes / sum(Minutes) * 100,
    Type = factor(Type, levels = c("Very Active", "Fairly Active",
                                    "Lightly Active", "Sedentary"))
  )

p2 <- ggplot(activity_summary, aes(x = "", y = pct, fill = Type)) +
  geom_col(width = 1, colour = "white") +
  coord_polar("y") +
  scale_fill_manual(values = c(PINK, GOLD, TEAL, SLATE)) +
  geom_text(aes(label = paste0(round(pct, 1), "%")),
            position = position_stack(vjust = 0.5),
            colour = "white", fontface = "bold", size = 3.8) +
  labs(
    title    = "Daily Activity Minutes Breakdown",
    subtitle = "Average across all users",
    fill     = NULL, x = NULL, y = NULL
  ) +
  theme_bellabeat +
  theme(axis.text = element_blank(),
        axis.ticks = element_blank(),
        panel.grid = element_blank())

ggsave("plot2_activity_breakdown.png", p2, width = 7, height = 6, dpi = 150)
cat("Plot 2 saved\n")


# Plot 3: Sleep duration
# how many users are getting recommended 7-9 hours?
sleep_data <- sleep_data %>%
  mutate(
    HoursAsleep = TotalMinutesAsleep / 60,
    sleep_cat   = case_when(
      HoursAsleep < 6  ~ "Under-slept (<6h)",
      HoursAsleep <= 8 ~ "Recommended (6-8h)",
      TRUE             ~ "Over-slept (>8h)"
    )
  )

sleep_summary <- sleep_data %>%
  count(sleep_cat) %>%
  mutate(
    pct       = n / sum(n) * 100,
    sleep_cat = factor(sleep_cat,
                       levels = c("Under-slept (<6h)", "Recommended (6-8h)", "Over-slept (>8h)"))
  )

p3 <- ggplot(sleep_summary, aes(x = sleep_cat, y = pct, fill = sleep_cat)) +
  geom_col(show.legend = FALSE, width = 0.6) +
  scale_fill_manual(values = c("#E84040", TEAL, GOLD)) +
  geom_text(aes(label = paste0(round(pct, 1), "%")),
            vjust = -0.4, fontface = "bold", size = 4.5) +
  ylim(0, 70) +
  labs(
    title    = "Sleep Duration Distribution",
    subtitle = "A lot of users aren't getting enough sleep",
    x = "Sleep Category",
    y = "% of Nights"
  ) +
  theme_bellabeat

ggsave("plot3_sleep_distribution.png", p3, width = 8, height = 5, dpi = 150)
cat("Plot 3 saved\n")


# Plot 4: Steps by hour of the day
# when are people most active?
hourly_avg <- hourly_steps %>%
  group_by(hour) %>%
  summarise(avg_steps = mean(StepTotal))

p4 <- ggplot(hourly_avg, aes(x = hour, y = avg_steps)) +
  geom_area(fill = TEAL, alpha = 0.25) +
  geom_line(colour = TEAL, linewidth = 1.2) +
  geom_point(colour = PINK, size = 2.2) +
  scale_x_continuous(
    breaks = seq(0, 23, 3),
    labels = c("12AM", "3AM", "6AM", "9AM", "12PM", "3PM", "6PM", "9PM")
  ) +
  labs(
    title    = "Average Steps by Hour of Day",
    subtitle = "Two peaks - morning around 8AM and evening around 6PM",
    x = "Hour",
    y = "Avg Steps"
  ) +
  theme_bellabeat

ggsave("plot4_hourly_steps.png", p4, width = 9, height = 5, dpi = 150)
cat("Plot 4 saved\n")


# Plot 5: User segmentation
# grouping users into activity levels based on avg steps
user_segments <- daily_activity %>%
  group_by(Id) %>%
  summarise(
    avg_steps    = mean(TotalSteps),
    avg_calories = mean(Calories),
    avg_active   = mean(VeryActiveMinutes + FairlyActiveMinutes)
  ) %>%
  mutate(segment = case_when(
    avg_steps >= 10000 ~ "Active (10k+ steps)",
    avg_steps >= 7500  ~ "Moderate (7.5k-10k)",
    avg_steps >= 5000  ~ "Low Active (5k-7.5k)",
    TRUE               ~ "Sedentary (<5k)"
  ))

p5 <- ggplot(user_segments, aes(x = avg_steps, y = avg_calories,
                                  colour = segment, size = avg_active)) +
  geom_point(alpha = 0.8) +
  scale_colour_manual(values = c(PINK, GOLD, TEAL, SLATE)) +
  scale_x_continuous(labels = comma) +
  labs(
    title    = "User Segmentation by Activity Level",
    subtitle = "Bubble size = avg active minutes per day",
    x = "Avg Daily Steps",
    y = "Avg Daily Calories",
    colour = "Activity Segment",
    size   = "Active Mins"
  ) +
  theme_bellabeat

ggsave("plot5_user_segments.png", p5, width = 9, height = 6, dpi = 150)
cat("Plot 5 saved\n")


# ---- SECTION 3: Summary stats ----
cat("\n--- KEY NUMBERS ---\n")
cat(sprintf("Unique users: %d\n", n_distinct(daily_activity$Id)))
cat(sprintf("Avg daily steps: %.0f\n", mean(daily_activity$TotalSteps)))
cat(sprintf("Avg calories/day: %.0f\n", mean(daily_activity$Calories)))
cat(sprintf("Avg sedentary minutes: %.0f (%.1f hours)\n",
            mean(daily_activity$SedentaryMinutes),
            mean(daily_activity$SedentaryMinutes) / 60))
cat(sprintf("Avg sleep: %.1f hrs\n", mean(sleep_data$HoursAsleep)))
cat(sprintf("Users hitting 10k steps goal: %.0f%%\n",
            mean(daily_activity$TotalSteps >= 10000) * 100))
