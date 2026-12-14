## Get lat/lons by WID from geospatial commons ##
## script author : Lienne Sethna ##

## 1. housekeeping

rm(list=ls())
#install librarian package first if not installed
librarian::shelf(readxl,tidyverse,supportR,janitor,sf,ggmap,ggspatial)

getwd()
setwd("/Users/lsethna/Documents/GitHub/MPCA_Rainy_Vermilion_HABs_Risk_Assessment")

## 2. Read in data

wids <- read_excel("raw_data/Vermillion_RainyHW_lake WIDS.xlsx") %>%
  select(wid,lake_name,dowknum...5) %>%
  rename(dowlknum = dowknum...5)
dplyr::glimpse(wids)

data <- read.csv("summarized datasets/equis_lakebrowser_summary.csv") %>% select(!X) 
glimpse(data)

#get hucs for Rainy+Vermilion
vermilion_rainy_huc_list <- data %>% filter(!is.na(huc8)) %>% select(huc8) %>% 
  #add zeros to make HUC8 8 digits
  mutate(huc8 = str_pad(huc8,width=8,side="left",pad="0")) %>%
  distinct() %>% pull()

# read in MPCA surface water stations
mpca_stations <- read.csv("raw_data/MPCA_Surfacewater_Stations.csv") %>%
  #filter to HUC-8s
  filter(huc8 %in% as.integer(vermilion_rainy_huc_list)) %>%
  select(station_id, wu_type, first_sampling_year,latest_sampling_year, wid, huc8, longitude, latitude) %>%
  mutate(mpca_sampling_years = paste(first_sampling_year,latest_sampling_year,sep="-"),
         mpca_n_sampling_years = (latest_sampling_year - first_sampling_year)+1) %>%
  select(-c(first_sampling_year,latest_sampling_year))
glimpse(mpca_stations)
length(unique(mpca_stations$wid)) #886 unique WIDs
length(unique(mpca_stations$wid[which(mpca_stations$wu_type=="Lake")])) #680 unique lake WIDs

## 3. Filter hydro features to wids
vermilion_rainy_features <- wids %>% left_join(data) %>% left_join(mpca_stations)
glimpse(vermilion_rainy_features)
unique(vermilion_rainy_features$huc8)
length(unique(vermilion_rainy_features$wid))
#export
write.csv(vermilion_rainy_features,"summarized datasets/vermilion_rainy_features.csv")

#which WIDs don't match dows?
wid_dow_match <- vermilion_rainy_features %>%
  mutate(wid = gsub("-","",wid),
         wid_dow_match = wid==dowlknum) %>%
  filter(wid_dow_match==F)

# read in and filter HUC-8s
huc8 <- sf::read_sf("Geospatial_commons/HUC8_CONUS/HUC8_US.shp") %>% 
  sf::st_transform("epsg:4326")
dplyr::glimpse(huc8)
length(unique(huc8$HUC8))

vermilion_rainy_huc8 <- huc8 %>% filter(HUC8 %in% vermilion_rainy_huc_list)

# plot as points (use 'color' instead of 'fill' for standard point shapes)
ggplot() +
  geom_sf(data = vermilion_rainy_huc8, fill = "gray96", color = "gray40", linewidth = 0.4) +
  geom_sf_label(
    data = vermilion_rainy_huc8,
    aes(label = HUC8),
    size = 3.5,
    fontface = "bold",
    fill = alpha("white", 0.85),
    label.size = 0.25
  ) +
  geom_point(data=vermilion_rainy_features,aes(y=latitude,x=longitude,color=in_equis_lake_browser)) +
  theme_classic() +
  theme(
    axis.line = element_blank(),
    axis.title = element_blank(),
    axis.text = element_text(size = 11)
  )
