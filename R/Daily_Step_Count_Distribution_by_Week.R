library(ggplot2)
library(dplyr)
library(lubridate)

# Import datasets
Weekly_Steps_and_Distance_Summary <- read.csv("../sql_outputs/Weekly_Steps_and_Distance_Summary.csv")
Daily_Step_Count_and_Activity_Tiers <- read.csv("../sql_outputs/Daily_Step_Count_and_Activity_Tiers.csv")

# short names for datasets
wsc <- Weekly_Steps_and_Distance_Summary
dsc <- Daily_Step_Count_and_Activity_Tiers

weekly_clean <- wsc |>
  mutate(
    week_start_date = as.Date(week_start_date),
    week_end_date = as.Date(week_end_date)
  )

daily_clean <- dsc |>
  mutate(
    cal_date = as.Date(cal_date)
  )

days_in_week <- daily_clean |>
  inner_join(
    weekly_clean,
    by = join_by(between(cal_date, week_start_date, week_end_date)),
    suffix = c("_day", "_week")
  ) |>
  
  # Sort joined rows chronologically, first by year_week, then by cal_date inside each week
  arrange(year_week, cal_date) |>
  
  group_by(year_week) |>
  mutate(
    day_index = row_number(),
    n_days_in_week = n()
  ) |>
  ungroup()

# Set each day's block height based on its daily step count
tier_levels <- c(
  "Light (<5k)",
  "Moderate (5k-10k)",
  "Active Goal (10k-15k)",
  "Trek / High Output (15k+)"
)

# Monday = 1 ... Sunday = 7 (ISO weekday via lubridate::wday(..., week_start = 1))
plot_df <- days_in_week |>
  mutate(
    activity_tier = factor(activity_tier, levels = tier_levels),
    #square_height = total_steps_week / n_days_in_week,
    square_height = ifelse(is.na(total_steps_day) | total_steps_day <= 500, 0, total_steps_day),
    mon_to_sun_order = wday(cal_date, week_start = 1)
  ) |>
  
  group_by(year_week) |>
  arrange(desc(mon_to_sun_order), cal_date, .by_group = TRUE) |>
  mutate(
    y_top = cumsum(square_height),
    y_bottom = lag(y_top, default = 0)
  ) |>
  ungroup() |>
  
  mutate(
    week_x = dense_rank(year_week)
  )

week_labels_df <- plot_df |>
  distinct(week_x, year_week)

low_df <- plot_df |>
  filter(!is.na(total_steps_day) & total_steps_day > 0 & total_steps_day <= 500) |>
  add_count(year_week, y_bottom, name = "n_stack") |>
  mutate(
    seg_width = case_when(
      n_stack == 1 ~ 0.25,
      n_stack == 2 ~ 0.4,
      n_stack > 2 ~ 0.48
    )
  ) |>
  arrange(n_stack)

#Drawing the stacked blocks
p <- ggplot(plot_df) +
  #Draw rectangle only for days > 500 steps
  geom_rect(
    aes(
      xmin = week_x - 0.4,
      xmax = week_x + 0.4,
      ymin = y_bottom,
      ymax = y_top,
      fill = activity_tier
    ),
    color = "white",
    linewidth = 0.25
  )+
  
  #Represent days with 1-500 steps using a blue horizontal line
  geom_segment(
    data = low_df,
    aes(
      x = week_x - seg_width,
      xend = week_x + seg_width,
      y = y_bottom,
      yend = y_bottom
    ),
    color = "#0077b6",
    linewidth = 0.5,
    lineend = "butt"
  )+
  
  #Represent days with 0 or NA steps using a grey horizontal line
  geom_segment(
    data = filter(plot_df, is.na(total_steps_day) | total_steps_day == 0),
    aes(
      x = week_x - 0.4,
      xend = week_x + 0.4,
      y = y_bottom,
      yend = y_bottom
    ),
    color = "grey45",
    linetype = "solid",
    linewidth = 0.5,
    lineend = "butt"
  )+
  
  geom_text(
    data = week_labels_df,
    aes(
      x = week_x,
      y = 0,
      label = year_week
    ),
    angle = 90,
    hjust = 1.15,
    vjust = 0.5,
    size = 1.2,
    color = "grey25"
  )+
  
  scale_y_continuous(
    limits = c(0, 130000),
    breaks = seq(0, 130000, by = 10000),
    labels = scales::label_number(scale_cut = scales::cut_short_scale())
  )+
  coord_cartesian(clip = "off") +
  
  labs(
    x = "Week (Top = Monday, Bottom = Sunday)",
    y = "Weekly Total Steps",
    fill = "Activity Tier"
  )+
  
  theme_minimal() +
  theme(
    panel.grid = element_blank(),
    axis.ticks.y = element_line(),
    axis.text.x = element_blank(),
    axis.ticks.x = element_blank(),
    plot.margin = margin(t = 10, r = 10, b = 35, l = 10)
  ) +
  
  guides(fill = guide_legend(reverse = TRUE))

print(p)

ggsave(
  filename = "Daily_Step_Count_Distribution_by_Week.svg",
  plot = p,
  path = "../visualizations",
  width = 17,
  height = 11,
  units = "in",
  device = "svg"
)