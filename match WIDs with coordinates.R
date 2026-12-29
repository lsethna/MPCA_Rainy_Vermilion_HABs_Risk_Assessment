## Get lat/lons by WID from MPCA surface water stations ##
## script author : Lienne Sethna ##

## 1. housekeeping

rm(list=ls())
#install librarian package first if not installed
librarian::shelf(readxl,tidyverse,supportR,janitor,sf,ggmap,ggspatial)

getwd()
setwd("/Users/lsethna/Documents/GitHub/MPCA_Rainy_Vermilion_HABs_Risk_Assessment")

## 2. Read in data

wids <- readxl::read_excel("raw_data/Vermillion_RainyHW_lake WIDS.xlsx") %>%
  select(wid,lake_name,dowknum...5) %>%
  rename(dowlknum = dowknum...5)
dplyr::glimpse(wids)

data <- read.csv("summarized datasets/equis_lakebrowser_summary.csv") %>% select(!X) 
dplyr::glimpse(data)

#which wids are in data?
supportR::diff_check(data$wid,wids$wid)

#get hucs for Rainy+Vermilion
vermilion_rainy_huc_list <- data %>% filter(!is.na(huc8)) %>% select(huc8) %>% 
  #add zeros to make HUC8 8 digits
  mutate(huc8 = str_pad(huc8,width=8,side="left",pad="0")) %>%
  distinct() %>% pull()

# read in MPCA surface water stations
mpca_stations <- read.csv("raw_data/MPCA_Surfacewater_Stations.csv") %>%
  #filter to HUC-8s
  filter(huc8 %in% as.integer(vermilion_rainy_huc_list),
  #filter to just lake sites
         wu_type=="Lake"
         ) 
length(unique(mpca_stations$wid)) #680 unique WIDs
#which WIDs have multiple lat/lons?
dup_mpca_stations <- mpca_stations %>% 
  group_by(wid) %>%
  filter(n() > 1) %>%
  summarise(
    across(everything(), \(col) n_distinct(col, na.rm = TRUE))
  )

mpca_stations_by_wid <- mpca_stations %>%
  select(wid, huc8, longitude, latitude, first_sampling_year, latest_sampling_year) %>%
  group_by(wid) %>%
  summarize(
    huc8 = first(huc8),
    n_mpca_stations = n(),
    latitude = median(latitude, na.rm = TRUE),
    longitude = median(longitude, na.rm = TRUE),
    first_yr = if (all(is.na(first_sampling_year))) NA_integer_ else min(first_sampling_year, na.rm = TRUE),
    last_yr  = if (all(is.na(latest_sampling_year))) NA_integer_ else max(latest_sampling_year, na.rm = TRUE),
    mpca_sampling_years = if_else(
      is.na(first_yr) | is.na(last_yr),
      NA_character_,
      paste(first_yr, last_yr, sep = "-")
    ),
    # Note: this is the year span, not necessarily distinct years sampled
    mpca_n_sampling_years = if_else(
      is.na(first_yr) | is.na(last_yr),
      NA_integer_,
      (last_yr - first_yr) + 1L
    ),
    .groups = "drop"
  ) %>%
  select(-first_yr, -last_yr)

glimpse(mpca_stations_by_wid)
#check to make sure no WIDs were dropped
length(unique(mpca_stations_by_wid$wid)) 

## 3. Filter hydro features to wids
vermilion_rainy_features <- data %>% left_join(wids) %>% left_join(mpca_stations_by_wid) %>%
  select(dowlknum,lake_name,everything())
dplyr::glimpse(vermilion_rainy_features)
unique(vermilion_rainy_features$huc8)
length(unique(vermilion_rainy_features$wid)) #1333 unique WIDs

# read in and filter HUC-8s
huc8 <- sf::read_sf("Geospatial_commons/HUC8_CONUS/HUC8_US.shp") %>% 
  sf::st_transform("epsg:4326")
dplyr::glimpse(huc8)
length(unique(huc8$HUC8))

vermilion_rainy_huc8 <- huc8 %>% filter(HUC8 %in% vermilion_rainy_huc_list)
sf::write_sf(vermilion_rainy_huc8,"summarized datasets/vermilion_rainy_huc8.shp")

#read in and filter lake depth, area, watershed area
lake_geom <- read.csv("Geospatial_commons/Lake_Basin_Morphology/Lake_Basin_Morphology.csv") %>%
  select(dowlknum,lake_name,lk_area,lk_perim,lk_maxdept,lk_avdepth,lk_fetch,lk_maxleng,lk_maxwidt,lk_volume) %>%
  distinct()

dplyr::glimpse(lake_geom)
length(unique(lake_geom$dowlknum))

#how many are in the vermilion/rainy basin?
length(which(lake_geom$dowlknum %in% vermilion_rainy_features$dowlknum))
#only 87 :(

#merge with features
vermilion_rainy_features <- vermilion_rainy_features %>% left_join(lake_geom)
dplyr::glimpse(vermilion_rainy_features)
#how many lakes have depth+area
length(which(!is.na(vermilion_rainy_features$lk_maxdept)))
#plot depth v. area
ggplot(vermilion_rainy_features,aes(x=lk_area,y=lk_maxdept))+
  geom_point()

#export
write.csv(vermilion_rainy_features,"summarized datasets/vermilion_rainy_features.csv")

# plot as points (use 'color' instead of 'fill' for standard point # plot as points (use 'color' instead of 'fill' for standard point # plot as points (use 'color' instead of 'fill' for standard point shapes)
ggplot() +
  geom_point(data=vermilion_rainy_features,aes(y=latitude,x=longitude,color=in_equis_lake_browser)) +
  geom_sf(data = vermilion_rainy_huc8, fill = NA, color = "gray40", linewidth = 0.4) +
  geom_sf_label(
    data = vermilion_rainy_huc8,
    aes(label = HUC8),
    size = 3.5,
    fontface = "bold",
    label.size = 0.25) +
  scale_x_continuous(limits=c(-94,-90))+
  scale_y_continuous(limits=c(47.5,49.5))+
  theme_classic() +
  theme(
    axis.line = element_blank(),
    axis.title = element_blank(),
    axis.text = element_text(size = 11)
  )
