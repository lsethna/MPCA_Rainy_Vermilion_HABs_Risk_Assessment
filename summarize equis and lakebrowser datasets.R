## Create Rainy-Vermilion lake reference sheet to list lakes, available data, and sources ##
## script author : Lienne Sethna ##

## 1. housekeeping

rm(list=ls())
#install librarian package first if not installed
librarian::shelf(readxl,tidyverse,supportR,janitor)

getwd()
setwd("/Users/lsethna/Documents/GitHub/MPCA_Rainy_Vermilion_HABs_Risk_Assessment")

## 2. Read in data
equis <- read_excel("raw_data/rain_lake_study.xlsx")
lakebrowser <- read_excel("raw_data/UMNLakeBrowser_Daily_RainyHW_Vermillion.xlsx",sheet=2)
lakebrowser_meta <- read_excel("raw_data/UMNLakeBrowser_Daily_RainyHW_Vermillion.xlsx")

dplyr::glimpse(equis)
dplyr::glimpse(lakebrowser)

## 3. clean data
equis_v2 <- equis %>% janitor::clean_names() %>%
  mutate(dowid = paste0(stringr::str_split(equis$WID,"-")[[1]][1],stringr::str_split(equis$WID,"-")[[1]][2]),
         #change all chemical names to lower case
         chemical_name = stringr::str_to_lower(chemical_name),
         #except for pH
         chemical_name = case_when(chemical_name=="ph"~"pH",
                                   T~chemical_name)) %>%
  select(date,wid,dowid,loc_name,latitude,longitude,huc8,chemical_name,depth,result_numeric,result_unit) %>%
  rename(analyte=chemical_name,depth_m=depth,result=result_numeric,unit=result_unit)
dplyr::glimpse(equis_v2)
unique(equis_v2$analyte)
length(unique(equis_v2$wid))

lakebrowser_v2 <- lakebrowser %>% 
  mutate(Field = case_when(Field=="2m0iA4" ~ "CDOM",
                           Field=="2m0iCL" ~ "chla",
                           Field=="2m0iSD" ~ "clarity")) %>%
  mutate(Date = as.Date(as.character(Date),format="%Y%m%d"))
glimpse(lakebrowser_v2)
unique(lakebrowser_v2$Field)

## 4. Create summary table of which WIDs are in each dataset
equis_wids <- equis_v2 %>% group_by(wid,huc8) %>%
  summarize(equis_year_range = paste(year(min(date)),year(max(date)),sep="-"),
            equis_n_years = lubridate::year(max(date))-lubridate::year(min(date)) + 1,
            equis_n_analytes = length(unique(analyte)),
            equis_n_obs = n())

lakebrowser_wids <- lakebrowser_v2 %>%
  group_by(wid) %>%
  summarize(lakebrowser_year_range = paste(year(min(Date)),year(max(Date)),sep="-"),
            lakebrowser_n_years = lubridate::year(max(Date))-lubridate::year(min(Date)) + 1,
            lakebrowser_n_analytes = length(unique(Field)),
            lakebrowser_n_obs = n())

supportR::diff_check(equis_wids$wid,lakebrowser_wids$wid)
length(which(equis_wids$wid %in% lakebrowser_wids$wid))

## 5. Merge EQuIS and LakeBrowser summaries together
equis_lakebrowser_summary <- equis_wids %>% full_join(lakebrowser_wids) %>%
  mutate(in_equis_lake_browser = case_when(!is.na(equis_year_range) & is.na(lakebrowser_year_range) ~ "EQuIS",
                                           is.na(equis_year_range) & !is.na(lakebrowser_year_range) ~ "LakeBrowser",
                                           !is.na(equis_year_range) & !is.na(lakebrowser_year_range) ~ "both",
                                           T ~ NA))
glimpse(equis_lakebrowser_summary)
equis_lakebrowser_summary %>% group_by(in_equis_lake_browser) %>% summarize(n=n())
length(unique(equis_lakebrowser_summary$wid))

write.csv(equis_lakebrowser_summary,file="summarized datasets/equis_lakebrowser_summary.csv")

## 6. Filter to analytes common in EQuIS and lake browser?
#table of analytes and their count
equis_analytes <- equis_v2 %>% group_by(analyte) %>% 
  summarize(n=n()) %>%
  #keep only anaytes with more than 1 observation
  filter(n>1) %>%
  #order by nobs
  arrange(desc(n))
equis_analytes$analyte

which(equis_analytes$analyte %in% unique(lakebrowser_v2$Field))

equis_nutrients <- equis_analytes %>% 
  filter(str_detect(analyte, "temperature|ammoni|phosphorus|nitrogen|carbon|silic")) %>%
  #take top 5 nutrients + temperature
  head(6) %>%
  pull(analyte)

#get equis nutrients metadata
equis_nutrients_meta <- equis_v2 %>% filter(analyte %in% equis_nutrients) %>%
  select(analyte,unit) %>% distinct()

#distribution of depths?
hist(equis_v2$depth_m)
#most measurements are <2 m, keep those and say everything is at surface?

#get equis nutrients into dataframe
equis_nutrients_df <- equis_v2 %>% filter(analyte %in% equis_nutrients, depth_m < 2) %>%
  pivot_wider(names_from=analyte, values_from=result, values_fn=mean) %>%
  #clean names
  janitor::clean_names() %>%
  #clarify units
  mutate(inorganic_nitrogen_nitrate_and_nitrite = case_when(unit == "ug/L" ~ inorganic_nitrogen_nitrate_and_nitrite * 1000,
                                                            T ~ inorganic_nitrogen_nitrate_and_nitrite)
         ) %>%
  #keep same date range as LakeBrowser
  filter(date >= as.Date("2017-01-01")) %>% 
  #remove excess columns
  select(-c(loc_name,depth_m,unit))

## 6. Merge LakeBrowser and EQuIS nutrients together
#'v50%' is variable result
lakebrowser_equis_data <- lakebrowser_v2 %>% select(-c(unmlknum,PolyAcres)) %>%
  pivot_wider(names_from=Field,values_from=`v50%`,values_fn=mean) %>%
  janitor::clean_names() %>%
  full_join(equis_nutrients_df)
glimpse(lakebrowser_equis_data)

write.csv(lakebrowser_equis_data,file="summarized datasets/lakebrowser_equisnutrients_data.csv")


