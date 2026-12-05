library(ggplot2)
library(ggrepel)

# Import Dataset
Daily_Step_Count_and_Activity_Tiers <- read.csv("../sql_outputs/Daily_Step_Count_and_Activity_Tiers.csv")

# Short name for Dataset
dsc<- Daily_Step_Count_and_Activity_Tiers

# Check type of cal_date column
class(dsc$cal_date)

# Displays the first 6 values of cal_date column
head(dsc$cal_date)

# Convert cal_date type from "character" to "date"
dsc$cal_date<- as.Date(dsc$cal_date, format = "%Y-%m-%d")

# Add circle label to top 10 values in the total_steps column
# Select the top10 rows with the highest total_steps from dataset dsc in descending order
top10_total_steps<- dsc[order(-dsc$total_steps), ][1:10, ]

# label positioning
# In top10_total_steps, labels shifted: rows 1,9 -> right(+x_shift); rows 7,8 -> left(-x_shift); others -> no shift
top10_total_steps$custom_x<- c(18,0,0,0,0,0,-18,-18,18,0)

# In top10_total_steps, labels shifted: rows 2-6 and 10 -> up(+y_shift); others -> no shift
top10_total_steps$custom_y<- c(0,3800,3800,3800,3800,3800,0,0,0,3800)

# custom horizontal alignment of top10 circle labels
top10_total_steps$custom_hjust<- c(0,0.5,0.5,0.5,0.5,1,1,1,0,0.5)

# Avg of total_steps column, excluding days with 0 steps (and any NAs)
avg_steps<- mean(dsc$total_steps[dsc$total_steps > 0], na.rm = TRUE)

# Create line graph
p<- ggplot(dsc, aes(x=cal_date, y=total_steps))+
  geom_line(colour="#205777", linewidth = 0.5, alpha=0.8, linetype=1)+
  
  # Horizontal dashed average line
  geom_hline(
    yintercept = avg_steps,
    linetype = 2,
    color = "#205777",
    linewidth = 0.7
  )+
  
  #Label for the average line
  annotate(
    "label",
    x = as.Date("2024-05-14"),
    y = avg_steps,
    label = paste0("Avg: ", scales::comma(round(avg_steps))),
    hjust = -0.1,
    vjust = -0.5,
    size = 3.2,
    fill = "white",
    color = "black",
    label.padding = unit(0.25, "lines")
  )+
  
  geom_point(
    data = top10_total_steps,
    shape = 1,
    size = 2,
    stroke = 1.2,
    color = "#205777")+
  
  geom_text_repel(
    data = top10_total_steps,
    aes(
      label = paste0(cal_date, "\n", scales::comma(total_steps)),
      hjust = custom_hjust
    ),
    nudge_x = top10_total_steps$custom_x,
    nudge_y = top10_total_steps$custom_y,
    size = 3,
    point.padding = 0.5, #keeps space around the circle markers
    box.padding = 0.5, #pushes text away from the line and other labels
    force = 0, #strength of separation between overlapping labels
    max.overlaps = Inf, #guarantees all 10 labels are drawn
    min.segment.length = 0 #draws connector lines from labels to circle markers
  )+
  
  scale_x_date(
    limits = as.Date(c("2024-05-14", "2026-11-15")),
    breaks = seq(as.Date("2024-05-01"), as.Date("2026-11-01"), by = "3 months"),
    date_labels = "%Y-%m"
  )+
  
  scale_y_continuous(
    limits = c(0, 50000),
    breaks = scales::breaks_width(5000)
  )+
  
  labs(
    title = "Daily Step Count Trends",
    subtitle = "May 2024 - November 2026 . Apple Health",
    x="Year-Month",
    y="Daily Step Count")+
  theme_classic()+
  theme(
    text = element_text(family = "serif"),
    plot.margin = margin(t=20, r=10, b=10, l=10)
  )

print(p)

ggsave(
  filename = "Daily_Step_Count_Line_Graph.svg",
  plot = p,
  path = "../visualizations",
  width = 11.69,
  height = 8.27,
  units = "in",
  device = "svg"
)