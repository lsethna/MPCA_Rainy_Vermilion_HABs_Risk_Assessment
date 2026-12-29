This readme.txt file was generated on 2022_03_25 by Gretchen Hansen


-------------------
GENERAL INFORMATION
-------------------


1. Title: Data and R code for analysis of oxythermal habitat in Midwest Glacial Lakes.

2. Author Information

  Principal Investigator Contact Information
        Name: Gretchen Hansen
           Institution: University of Minnesota
           Address: 2003 Upper Buford Circle, St. Paul, MN 55108
           Email: ghansen@umn.edu
	   ORCID: https://orcid.org/0000-0003-0241-7048

Associate or Co-investigator Contact Information
           Name: Kevin Wehrly
           Institution: Michigan Department of Natural Resources Institute for Freshwater Research
           Address: Ann Arbor, MI 48109
           Email:wehrlyk@michigan.gov
	   ORCID:
  
Associate or Co-investigator Contact Information
        Name: Peter Jacobson
           Institution: Minnesota Department of Natural Resources (retired)
           Address: 500 Lafayette Road, St. Paul, MN 55155
           Email: pejacobs58@gmail.com
	   ORCID:

  
3. Date of data collection: 1995-2018

4. Geographic location of data collection (where was data collected?): 
Glacial lakes of the Upper Midwestern United States, defined by the Midwest Glacial Lakes Partnership. https://midwestglaciallakes.org/ 

5. Information about funding sources that supported the collection of the data:

Data were assembled by the Midwest Glacial Lakes Partnership, funded by National Fish Habitat Partnership through the United States Fish and Wildlife Service. Original data were collected by state natural resource and water quality agencies of Illinois, Indiana, Iowa, Michigan, Minnesota, North Dakota, South Dakota, and Wisconsin. Research funding was provided by the Midwest Glacial Lakes Partnership. 


--------------------------
SHARING/ACCESS INFORMATION
-------------------------- 

1. Licenses/restrictions placed on the data: NONE

2. Links to publications that cite or use the data: 
Hansen, GJA, KE Wehrly, K Vitense, JR Walsh, and PC Jacobson. Quantifying the resilience of coldwater lake habitat to climate and land use change to prioritize watershed conservation. In review.

3. Recommended citation for the data: Hansen, GJA, KE Wehrly, K Vitense, JR Walsh, and PC Jacobson (2021). Data and R Code supporting Quantifying the resilience of coldwater lake habitat to climate and land use change to prioritize watershed conservation.
Retrieved from the Data Repository for the University of Minnesota, 
[enter permanent identifier]


---------------------
DATA & FILE OVERVIEW
---------------------

1. File List
   A. Filename: Data - MGLP TDOx Models2.csv       
      Short description: lake characteristics of glacial lakes in the upper Midwestern United States used for estimating coldwater habitat.

       
   B. Filename: mid_century_means_by_gcm_cisco_lakes.csv
      Short description: Projected mean July temperatures for 2040-2059 under six global circulation models that represent a range of responses to climate change (Notaro et al. 2015a, Notaro et al. 2015b). The six GCMs were ACCESS, CNRM, GFDL, IPSL, MIROC5, and MRI (described in more detail in Winslow et al. 2017), and all were driven by the representative concentration pathway 8.5 (RCP8.5), which assumes continued growth in carbon emissions through the end of the century and thus is a high-end warming scenario. Temperature projections were obtained for each lake centroid using the geoknife() package (Read et al. 2015).  

C. Filename: code_1_model_selection_cross_validation.R
	Short description: R code for fitting and selecting generalized additive models for predicting TDO3 from lake characteristics. Also includes R code for fitting a generalized additive model quantifying the relationship between the presence of the coldwater fish cisco TDO3 and in order to estimate habitat tiers.

D. Filename: code_2_estimate_resilience_and_uncertainty.R
	Short description: R code for predicting TDO3 for all lakes under current and future climate conditions, estimating uncertainty in predictions, and quantifying resilience of lakes to watershed development and climate change. 
E. Filename: manuscript_figures_uncertainty_revision.R
	Short description: R code for generating figures used in the manuscript, including supplemental files.
F. Filename: MGLP_TDO3_individual_lakes_estimates.xlsx
	Short description: Lake-specific estimates of predicted TDO3 under current and future climate conditions with prediction intervals, assigned management class, and estimated resilience to climate change and watershed disturbance.
  
2. Relationship between files:        
Lakes are indexed by mglp_id in both data files.
Code2 uses models and thresholds  identified in code1. 
manuscript_figures uses datafile and .RDS files produced in code 2 to generate figures. All R code files read in .csv data files.
MGLP_TDO3_individual_lakes_estimates.xlsx contains individual lake estimates of habitat, management classes, uncertainty, and resilience generated from Code 2, but reformatted for easier viewing as a stand alone file.


3. Additional related data collected that was not included in the current data package:
NA


4. Are there multiple versions of the dataset? no
  
--------------------------
METHODOLOGICAL INFORMATION
--------------------------

1. Description of methods used for collection/generation of data: 
Lake and watershed characteristics were collated from state agencies by the Midwest Glacial Lakes partnership. Lake area was estimated using GIS. Lake depth was obtained from state natural resource agencies. Watershed land use data was calculated from the  2001
National Land Cover Database (Homer et al. 2007). Disturbed land uses (agriculture, urban, and mining categories) within lake catchments was used to quantify catchment
disturbance. Individual catchments were delineated by the Midwest Glacial Lakes Fish
Habitat Partnership, and total lake catchment extents were calculated by accumulating all
individual catchments upstream of each lake.

Air temperature data for the current period were obtained from PRISM (Daly et al. 2000) using the geoknife package in R (Read et al. 2015) to extract lake-specific values.

Temperature at which oxygen falls below 3 mg/L (TDO3) was estimated from lake temperature and oxygen profiles collected by state natural resource and water qualityagencies in August between 1995-2018. For more details see Jacobson (2010)


Lake-specific projected air temperatures under future climate scenarios (in mid_century_means_by_gcm_cisco_lakes.csv) were downloaded from https://cida.usgs.gov/gdp/client/#!catalog/gdp/dataset/5b2d6121e4b040769c124c0c/datadetail
Using the geoknife package in R (Read et al 2015). These temperature projections are from 2040-2059 under six global circulation models that represent a range of responses to climate change (Notaro et al. 2015a, Notaro et al. 2015b). The six GCMs were ACCESS, CNRM, GFDL, IPSL, MIROC5, and MRI (described in more detail in Winslow et al. 2017), and all were driven by the representative concentration pathway 8.5 (RCP8.5), which assumes continued growth in carbon emissions through the end of the century and thus is a high-end warming scenario. We calculated annual mean July temperatures for each year, and then calculated means across all years for each GCM..Finally, we calculated the median across the six GCMs for each lake.

Daly, C., G. H. Taylor, W. P. Gibson, T. W. Parzybok, G. L. Johnson, and P. A. Pasteris. 2000. HIGH-QUALITY SPATIAL CLIMATE DATA SETS FOR THE UNITED STATES AND BEYOND. Transactions of the ASAE 43:1957-1962.
Homer, C., J. Dewitz, J. Fry, M. Coan, N. Hossain, C. Larson, N. Herold, A. McKerrow, J. N. VanDriel, and J. Wickham. 2007. Completion of the 2001 national land cover database for the counterminous United States. Photogrammetric engineering and remote sensing 73:337.
Jacobson, P. C., H. G. Stefan, and D. L. Pereira. 2010. Coldwater fish oxythermal habitat in Minnesota lakes: influence of total phosphorus, July air temperature, and relative depth. Canadian Journal of Fisheries and Aquatic Sciences 67:2002-2013.
Notaro, M., V. Bennington, and B. Lofgren. 2015a. Dynamical Downscaling–Based Projections of Great Lakes Water Levels. Journal of Climate 28:9721-9745.
Notaro, M., V. Bennington, and S. Vavrus. 2015b. Dynamically downscaled projections of lake-effect snow in the Great Lakes Basin. Journal of Climate 28:1661-1684.
Read, J. S., J. I. Walker, A. P. Appling, D. L. Blodgett, E. K. Read, and L. A. Winslow. 2015. geoknife: reproducible web-processing of large gridded datasets. Ecography 39:349-408.
Winslow, L. A., G. J. A. Hansen, J. S. Read, and M. Notaro. 2017. Large-scale modeled contemporary and future water temperature estimates for 10774 Midwestern U.S. Lakes. . Scientific Data 4:170053.


2. Methods for processing the data: 

Programs were written for Program R and all code required to replicate analysis is included. Analyses were performed using R version R version 4.1.3

3. Instrument- or software-specific information needed to interpret the data:
Program R is required to run the analysis. 

4. Standards and calibration information, if appropriate:


5. Environmental/experimental conditions:


6. Describe any quality-assurance procedures performed on the data:
7. People involved with sample collection, processing, analysis and/or submission:
Gretchen Hansen, Peter Jacobson, Joe Nohner, Kevin Wehrly, Lyn Bergquist, numerous state agency staff.
-----------------------------------------
DATA-SPECIFIC INFORMATION FOR: MGLP TDOx Models2.csv
-----------------------------------------


1. Number of variables:
17

2. Number of cases/rows: 
12450


3. Missing data codes:
        Code/symbol   " "    Definition: Data not available
        Code/symbol   NA     Definition: Not applicable or data not available

4. Variable List

    A. Name: mglp_id
       Description:   lake-specific ID generated by the Midwest Glacial Lakes Partnership
   
 B. Name: mglp_name
       Description: Lake name from which data were collected

    C. Name: state_id
       Description: State-specific lake identifier, where applicable
  
    D. Name: lat
       Description: Latitude of lake centroid
    
    E. Name: lon
       Description: longitude of lake centroid

    F. Name: cisco_status
       Description: Status of cisco populations based on state agency surveys. R=Rare, U=Uncertain, V=Viable, X=Extirpated. Blank or NA means Cisco are absent.
   
    G. Name: max_depth
       Description: Maximum lake depth in meters.

    H. Name: surface_area
       Description: Lake surface area in ha
    
    I. Name: air_temp_annual
       Description: Mean annual air temperature in degrees C, from 1995-2018, derived from PRISM
    
    J. Name: air_temp_July
       Description: Mean July air temperature in degrees C, from 1995-2018, derived from PRISM
        
  
    K. Name: air_temp_august
       Description: Mean August air temperature in degrees C, from 1995-2018, derived from PRISM

 
    L. Name: Name: air_temp_summer
       Description: Mean summer (June, July, August) air temperature in degrees C, from 1995-2018, derived from PRISM

    
    M. Name:  NA_L3CODE
Description: Level 3 EPA/Omernik Ecoregion

         
    N. Name: NLCDDEV_PC

       Description: Proportion of entire upstream watershed developed, based on NLCD 2001

    O. Name: NLCDPAST_PC

       Description: Proportion of entire upstream watershed in pasture, based on NLCD 2001
    
    P. Name: NLCDCROP_PC

       Description: Proportion of entire upstream watershed in pasture, based on NLCD 2001
    
    Q. Name: tdo3.obs
       Description: Temperature at which dissolved oxygen reaches 3 mg/L, as measured from in situ temperature and dissolved oxygen profiles collected in August between 1995 and 2018. Value represents mean across all years if multiple years of data were available for a lake.       
    
-----------------------------------------
DATA-SPECIFIC INFORMATION FOR: mid_century_means_by_gcm_cisco_lakes.csv
-----------------------------------------


1. Number of variables: 3

2. Number of cases/rows: 74701


3. Missing data codes:
        Code/symbol   " "    Definition: Data not available
        Code/symbol   NA     Definition: Not applicable or data not available

4. Variable List

    A. Name: LAKE_ID
       Description: Lake specific identifier from the Midwest Glacial Lakes Partnership
  
    B. Name: gcm
       Description: General Circulation Model from which mid-century projections of air temperature were derived.

    C. Name: mid.century.mean.july
       Description: Mean air temperature in July from 2040-2059 

-----------------------------------------
DATA-SPECIFIC INFORMATION FOR: MGLP_TDO3_individual_lakes_estimates.xlsx
-----------------------------------------


1. Number of variables:39


2. Number of cases/rows: 10393


3. Missing data codes:
        Code/symbol   " "    Definition: Data not available
        Code/symbol   NA     Definition: Not applicable or data not available

4. Variable List

    A. Name: Lake id
       Description:   lake-specific ID generated by the Midwest Glacial Lakes Partnership	

    B. Name: State
       Description: State in which lake is located
    
    C. Name: Border
       Description: If lake is on the border between two states, the second state that it borders. Otherwise, the same as State.

    D. Name: lake name
       Description: Lake name from which data were collected
  
    E. Name: Lat
       Description: Latitude of lake centroid
    
    F. Name: Lon
       Description: longitude of lake centroid

    G. Name: Management Class 
	Description: One of 7 management classes assigned based on oxythermal habitat
  
    H. Name: Geometry ratio
	Description: surface area (m2)^0.25/max depth (m) 

    I. Name: Proportion watershed disturbed
	Description: proportion of the entire upstream watershed in agricultural or urban land use in the 2001 National Landcover database 

    J. Name: Cisco status
       Description: Status of cisco populations based on state agency surveys. R=Rare, U=Uncertain, V=Viable, X=Extirpated. Blank or NA means Cisco are absent.
     
    K. Name: Mean July air temp
       Description: Mean July air temperature in degrees C, from 1995-2018, derived from PRISM
       
    L. Name: TDO3 estimate
	Description: Temperature at which dissolved oxygen falls below 3 mg/L, predicted from generalized additive models

    M. Name: TDO3 lower 95% confidence interval
	Description: lower 95% confidence interval of Temperature at which dissolved oxygen falls below 3 mg/L, predicted from generalized additive models

    N. Name: TDO3 upper 95% confidence interval
	Description: Upper 95% confidence interval of Temperature at which dissolved oxygen falls below 3 mg/L, predicted from generalized additive models

    O. Name: TDO3 lower 95% prediction interval
	Description: Lower 95% prediction interval of Temperature at which dissolved oxygen falls below 3 mg/L, predicted from generalized additive models

    P: Name: TDO3 50% prediction interval
	Description:  Median of prediction interval of Temperature at which dissolved oxygen falls below 3 mg/L, predicted from generalized additive models
  
    Q. Name: TDO3 Upper 95% prediction interval
	Description: Upper 95% prediction interval of Temperature at which dissolved oxygen falls below 3 mg/L, predicted from generalized additive models

    R. Name: Tier 1 probability
	Description: Probability of falling into Tier 1 (suitable) oxythermal habitat

    S. Name: Tier 2 probability
	Description: Probability of falling into Tier 2 (marginal) oxythermal habitat

    T. Name: Tier 3 probability
	Description: Probability of falling into Tier 3 (unsuitable) oxythermal habitat

    U. Name: Tier
	Description: Assigned habitat tier based on the tier with highest probability

    V. Name: Assigned Tier Probability
	Description: Probability of being in the tier with the highest probability

    W. Name: Midcentury mean July air temp
       Description: Predicted July air temperature in degrees C, from 2040-2059, derived from 6 global circulation models (ACCESS, CNRM, GFDL, IPSL, MIROC5, and MRI) driven by RCP 8.5. The value here is the median across GCMs. 
       
    X. Name: Midcentury TDO3 estimate
	Description: Temperature at which dissolved oxygen falls below 3 mg/L, predicted from generalized additive models based on predicted mid-century temperatures

    Y. Name: Midcentury TDO3 lower 95% confidence interval
	Description: lower 95% confidence interval of Temperature at which dissolved oxygen falls below 3 mg/L, predicted from generalized additive models based on predicted mid-century temperatures

    Z. Name: Midcentury TDO3 upper 95% confidence interval
	Description: Upper 95% confidence interval of Temperature at which dissolved oxygen falls below 3 mg/L, predicted from generalized additive models based on predicted mid-century temperatures

    AA. Name: Midcentury TDO3 lower 95% prediction interval
	Description: Lower 95% prediction interval of Temperature at which dissolved oxygen falls below 3 mg/L, predicted from generalized additive models based on predicted mid-century temperatures

    AB: Name: Midcentury TDO3 50% prediction interval
	Description:  Median of prediction interval of Temperature at which dissolved oxygen falls below 3 mg/L, predicted from generalized additive models based on predicted mid-century temperatures
  
    AC. Name: Midcentury TDO3 Upper 95% prediction interval
	Description: Upper 95% prediction interval of Temperature at which dissolved oxygen falls below 3 mg/L, predicted from generalized additive models based on predicted mid-century temperatures

    AD. Name: Midcentury Tier 1 probability
	Description: Probability of falling into Tier 1 (suitable) oxythermal habitat based on predicted mid-century temperatures

    AE. Name: Midcentury Tier 2 probability
	Description: Probability of falling into Tier 2 (marginal) oxythermal habitat based on predicted mid-century temperatures

    AF. Name: Midcentury Tier 3 probability
	Description: Probability of falling into Tier 3 (unsuitable) oxythermal habitat based on predicted mid-century temperatures

    AG. Name: Midcentury Tier
	Description: Assigned habitat tier based on the tier with highest probability based on predicted mid-century temperatures

    AH. Name: Midcentury Assigned Tier Probability
	Description: Probability of being in the tier with the highest probability based on predicted mid-century temperatures

    AI. Name: Watershed tier threshold
	Description: Hypothetical watershed disturbance value at which a lake is predicted to switch between habitat tiers, predicted from generalized additive models
 
    AJ. Name: Watershed resilience (distance to threshold)
	Description: Difference between watershed disturbance threshold and current watershed disturbance

    AK. Name: Climate Tier 1 Threshold
	Description:  Hypothetical Mean July temperature value at which a lake is predicted to switch between habitat tiers 1 and 2, predicted from generalized additive models

    AL. Name: Climate Tier 2 Threshold
	Description:  Hypothetical Mean July temperature value at which a lake is predicted to switch between habitat tiers 2 and 3, predicted from generalized additive models

    AM. Name: Climate resilience (distance to threshold)
	Description: Difference between Climate tier threshold for the next highest habitat tier and current mean July temperature