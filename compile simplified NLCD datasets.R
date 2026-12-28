## compile simplified land use attributes for rainy/vermilion watersheds ##
## script author : Lienne Sethna ##

## 1. housekeeping

rm(list=ls())
#install librarian package first if not installed
librarian::shelf(readxl,tidyverse,supportR,janitor)

getwd()
setwd("/Users/lsethna/Documents/GitHub/MPCA_Rainy_Vermilion_HABs_Risk_Assessment")

## 2. Read in data
# get all simplified land use files from your working directory
file_paths <- list.files(pattern = "simplified", recursive = TRUE)

# create an empty list to store each file's data
land_cover_data <- list()

# loop through each file one by one
for (i in 1:length(file_paths)) {
  
  # Grab the current file path
  current_file <- file_paths[i]
  
  # Read the file
  d <- fread(current_file)
  
  #add year column
  d$year <- str_split(file_paths[i],"_")[[1]][4]
  
  # Save into the list
  land_cover_data[[i]] <- d
}

# concatenate all individual tables into one all_data
all_data <- rbindlist(land_cover_data, fill = TRUE) %>% janitor::clean_names()
glimpse(all_data)
# check sites
length(unique(all_data$wid))
unique(all_data$year)
#1596 WIDs

## 3. export merged dataset
write.csv(all_data,file="summarized datasets/NLCD_simplified_2016-2024_rainy_vermilion.csv")

## 4. Visualizations

#aggregate total acres across all watersheds by year
regional_acres <- all_data %>%
  mutate(year = as.numeric(year)) %>%
  select(year, ends_with("_acres"), -total_acres) %>%
  pivot_longer(
    cols = -year,
    names_to = "land_cover",
    values_to = "acres"
  ) %>%
  mutate(
    land_cover = land_cover %>%
      str_remove("_acres$") %>%
      str_replace_all("_", " ") %>%
      str_to_title()
  ) %>%
  group_by(year, land_cover) %>%
  summarise(total_acres = sum(acres, na.rm = TRUE), .groups = "drop") %>%
  # order stacks from largest to smallest
  mutate(land_cover = fct_reorder(land_cover, total_acres, .fun = mean))

# plot as a 100% stacked area chart (change position = "stack" for raw acres)
ggplot(regional_acres, aes(x = year, y = total_acres, fill = land_cover)) +
  geom_area(position = "fill", color = "white", linewidth = 0.2, alpha = 0.9) +
  scale_x_continuous(breaks = c(2016, 2018, 2020, 2022, 2024)) +
  scale_y_continuous(labels = scales::percent_format()) +
  scale_fill_brewer(palette = "Set2") +
  labs(
    title = "Total Regional Land Cover Composition (2016–2024)",
    subtitle = "Weighted by total acres across all watersheds",
    x = NULL,
    y = "Share of Total Area",
    fill = "Land Cover"
  ) +
  theme_minimal(base_size = 12) +
  theme(panel.grid.minor = element_blank())

# reshape percentages to long format and summarize by year
ws_trends <- all_data %>%
  mutate(year = as.numeric(year)) %>%
  select(wid, year, ends_with("_pct")) %>%
  pivot_longer(
    cols = ends_with("_pct"),
    names_to = "land_cover",
    values_to = "pct"
  ) %>%
  mutate(
    land_cover = land_cover %>%
      str_remove("_pct$") %>%
      str_replace_all("_", " ") %>%
      str_to_title()
  ) %>%
  group_by(year, land_cover) %>%
  summarise(
    median_pct = median(pct, na.rm = TRUE),
    q25 = quantile(pct, 0.25, na.rm = TRUE),
    q75 = quantile(pct, 0.75, na.rm = TRUE),
    .groups = "drop"
  )

# plot faceted trajectories (scales = "free_y" lets you see small shifts clearly)
ggplot(ws_trends, aes(x = year, y = median_pct)) +
  geom_ribbon(aes(ymin = q25, ymax = q75), fill = "#2c7fb8", alpha = 0.2) +
  geom_line(color = "#2c7fb8", linewidth = 1) +
  geom_point(color = "#2c7fb8", size = 2.2) +
  facet_wrap(~ land_cover, scales = "free_y", ncol = 2) +
  scale_x_continuous(breaks = c(2016, 2018, 2020, 2022, 2024)) +
  labs(
    title = "Watershed Land Cover Trajectories (2016–2024)",
    subtitle = "Line shows median % across watersheds; shaded ribbon shows 25th–75th percentile",
    x = NULL,
    y = "Watershed Area (%)"
  ) +
  theme_minimal(base_size = 11) +
  theme(
    panel.grid.minor = element_blank(),
    strip.text = element_text(face = "bold")
  )
