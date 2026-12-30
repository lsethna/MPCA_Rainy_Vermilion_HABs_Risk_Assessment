## Create Rainy-Vermilion Shiny app for data exploration and risk assessment visualizations ##
## script author : Lienne Sethna ##

#housekeeping
rm(list=ls())

setwd("/Users/lsethna/Documents/GitHub/MPCA_Rainy_Vermilion_HABs_Risk_Assessment")

#install librarian package first if not installed
librarian::shelf(shiny,tidyverse,sf,janitor,lubridate,leaflet,plotly,DT,bslib)

# ==============================================================================
# 1. LOAD & PREPARE DATA
# ==============================================================================

features <- read_csv("summarized datasets/vermilion_rainy_features.csv", show_col_types = FALSE) %>%
  select(-any_of(c("Unnamed: 0", "...1"))) %>%
  mutate(
    dow_prefix = str_pad(as.character(dowlknum), width = 8, pad = "0") %>% str_sub(1, 6),
    in_equis_lake_browser = replace_na(in_equis_lake_browser, "Features Only")
  )

huc8_sf <- st_read("summarized datasets/vermilion_rainy_huc8.shp", quiet = TRUE) %>%
  st_transform(crs = 4326) %>%      # Required for Leaflet
  st_zm(drop = TRUE, what = "ZM") %>%  # Drops Z/M dimensions if present
  janitor::clean_names() #changes all columns to lowercase

nlcd <- read_csv("summarized datasets/NLCD_simplified_2016-2024_rainy_vermilion.csv", show_col_types = FALSE) %>%
  select(-any_of(c("Unnamed: 0", "...1")))

nlcd_latest <- nlcd %>%
  filter(year == max(year, na.rm = TRUE)) %>%
  select(wid, total_acres, ends_with("_pct"))

dnr_chem <- read_csv("summarized datasets/compiled_DNR_chemistry_1964_2025.csv", show_col_types = FALSE) %>%
  select(-any_of(c("Unnamed: 0", "...1"))) %>%
  mutate(dow_prefix = str_pad(as.character(dowid), width = 6, pad = "0"))

dnr_wide <- dnr_chem %>%
  group_by(dow_prefix, analyte) %>%
  summarise(median_val = median(result, na.rm = TRUE), .groups = "drop") %>%
  pivot_wider(names_from = analyte, values_from = median_val, names_prefix = "dnr_")

# Static base table (updated features + latest NLCD + DNR chemistry)
base_master <- features %>%
  left_join(nlcd_latest, by = "wid") %>%
  left_join(dnr_wide, by = "dow_prefix")

# Raw time-series table from LakeBrowser / EQuIS
raw_wq <- read_csv("summarized datasets/lakebrowser_equisnutrients_data.csv", show_col_types = FALSE) %>%
  select(-any_of(c("Unnamed: 0", "...1"))) %>%
  filter(!is.na(wid)) %>%
  mutate(
    date = as.Date(date),
    month = month(date),
    year = year(date),
    is_summer = month %in% 6:9
  )

# Automatically detect numeric morphometric columns from vermilion_rainy_features.csv
exclude_feature_cols <- c(
  "dowlknum", "huc8", "latitude", "longitude", "n_stations",
  "equis_n_years", "equis_n_analytes", "equis_n_obs",
  "lakebrowser_n_years", "lakebrowser_n_analytes", "lakebrowser_n_obs",
  "mpca_n_sampling_years"
)

morph_cols <- features %>%
  select(where(is.numeric)) %>%
  select(-any_of(exclude_feature_cols)) %>%
  names()

wq_summary_cols <- c(
  "chla_median", "chla_p90", "cdom_median", "clarity_median",
  "tp_median", "temp_median", "tkn_median", "no3_median", "doc_median"
)

nlcd_dnr_cols <- base_master %>%
  select(total_acres, ends_with("_pct"), starts_with("dnr_")) %>%
  names()

# Grouped choices make the dropdowns easier to navigate
all_axis_choices <- list(
  "Water Quality (EQuIS / LakeBrowser)" = wq_summary_cols,
  "Lake Morphometry"                    = morph_cols,
  "Land cover & DNR Chemistry"          = nlcd_dnr_cols
)

##save datasets as .rds files to improve app performance online
saveRDS(features, "summarized datasets/features.rds")
saveRDS(huc8_sf, "summarized datasets/huc8_sf.rds")
saveRDS(base_master, "summarized datasets/base_master.rds")
saveRDS(raw_wq, "summarized datasets/raw_wq.rds")

#simplify HUC8 polygons for easier loading
huc8_sf_simple <- huc8_sf %>% st_simplify(dTolerance = 100)  # 100m tolerance; visually identical at watershed scale
saveRDS(huc8_sf_simple, "summarized datasets/huc8_sf_simple.rds")

#then load them for the app:
readRDS(features, "summarized datasets/features.rds")
readRDS(base_master, "summarized datasets/base_master.rds")
readRDS(raw_wq, "summarized datasets/raw_wq.rds")
readRDS(huc8_sf_simple, "summarized datasets/huc8_sf_simple.rds")

# ==============================================================================
# 2. UI
# ==============================================================================
ui <- page_navbar(
  title = "Rainy–Vermilion Lake & Watershed Explorer",
  theme = bs_theme(bootswatch = "flatly"),
  
  # --- TAB 1: INTERACTIVE MAP ---
  nav_panel(
    "WID Map Explorer",
    layout_sidebar(
      sidebar = sidebar(
        title = "Map Filters",
        checkboxGroupInput(
          "dataset_filter", "Dataset Source:",
          choices = sort(unique(features$in_equis_lake_browser)),
          selected = sort(unique(features$in_equis_lake_browser))
        ),
        selectizeInput(
          "huc8_filter", "Filter by HUC8:",
          choices = c("All", sort(unique(na.omit(features$huc8)))),
          selected = "All"
        ),
        helpText("Note: Only lakes with valid latitude/longitude appear on the map.")
      ),
      # Side-by-side columns (7/12 map, 5/12 summary table; use c(6, 6) for 50/50)
      layout_columns(
        col_widths = c(7, 5),
        card(
          full_screen = TRUE,
          card_header("Watershed locations by dataset availability"),
          leafletOutput("wid_map", height = "600px")
        ),
        card(
          full_screen = TRUE,
          card_header("Selected dataset summary"),
          DTOutput("summary_table")
        )
      )
    )
  ),
  
  # --- TAB 2: RISK FRAMEWORK & DRILL-DOWN ---
  nav_panel(
    "Risk Framework",
    layout_sidebar(
      sidebar = sidebar(
        title = "Plot Controls",
        radioButtons(
          "season_filter", "Summary window:",
          choices = c("All seasons" = "all", "Summer (Jun–Sep)" = "summer"),
          selected = "summer"
        ),
        selectInput(
          "x_var", "X-axis variable:",
          choices = all_axis_choices,
          selected = "tp_median"
        ),
        selectInput(
          "y_var", "Y-axis variable:",
          choices = all_axis_choices,
          selected = "temp_median"
        ),
        selectInput(
          "color_var", "Color by:",
          choices = all_axis_choices,
          selected = "chla_median"
        ),
        checkboxInput("log_x", "Log10 scale X-axis", value = TRUE),
        checkboxInput("log_y", "Log10 scale Y-axis", value = FALSE),
        checkboxInput("log_color", "Log10 scale Color", value = TRUE),
        hr(),
        helpText("Click any lake point on the scatter plot to view its raw time series on the right.")
      ),
      # Side-by-side columns (6/12 risk scatter, 6/12 time series drill-down)
      layout_columns(
        col_widths = c(6, 6),
        card(
          full_screen = TRUE,
          card_header("Interactive risk scatter plot (each point is 1 unique lake)"),
          plotlyOutput("risk_plot", height = "580px")
        ),
        card(
          full_screen = TRUE,
          card_header(textOutput("ts_header")),
          plotlyOutput("lake_timeseries", height = "580px")
        )
      )
    )
  )
)

# ==============================================================================
# 3. SERVER
# ==============================================================================
server <- function(input, output, session) {
  
  # --- TAB 1: MAP ---
  filtered_map_data <- reactive({
    d <- features %>%
      filter(!is.na(latitude), !is.na(longitude)) %>%
      filter(in_equis_lake_browser %in% input$dataset_filter)
    
    if (input$huc8_filter != "All") {
      d <- d %>% filter(huc8 == input$huc8_filter)
    }
    d
  })
  
  output$wid_map <- renderLeaflet({
    d <- filtered_map_data()
    pal <- colorFactor(palette = "Set1", domain = unique(features$in_equis_lake_browser))
    
    # Filter HUC8 polygons if the user selected a specific HUC8
    huc_plot <- huc8_sf
    if (input$huc8_filter != "All") {
      # Note: change 'huc8' below to match your shapefile's HUC8 column name
      huc_plot <- huc8_sf %>% filter(huc8 == input$huc8_filter)
    }
    
    leaflet(d) %>%
      # Option A: Free Esri muted gray basemap (no API key required)
      addProviderTiles(providers$Esri.WorldGrayCanvas) %>%
      # Option B: CARTO Positron with your API key (uncomment to use instead)
      # addTiles(
      #   urlTemplate = paste0(
      #     "https://basemaps.cartocdn.com/rastertiles/light_all/{z}/{x}/{y}.png?key=",
      #     Sys.getenv("CARTO_MAPS_API_KEY")
      #   ),
      #   attribution = "&copy; OpenStreetMap contributors &copy; CARTO"
      # ) %>%
      addPolygons(
        data = huc_plot,
        fillColor = "transparent",
        color = "#2c3e50",
        weight = 2,
        opacity = 0.8,
        label = ~paste("HUC8:", huc8) # adjust column name if needed
      ) %>%
      addCircleMarkers(
        lng = ~longitude,
        lat = ~latitude,
        radius = 5,
        color = ~pal(in_equis_lake_browser),
        fillOpacity = 0.85,
        stroke = FALSE,
        popup = ~paste0(
          "<b>", coalesce(lake_name, "Unnamed Lake"), "</b><br/>",
          "<b>WID:</b> ", wid, "<br/>",
          "<b>DOW:</b> ", dowlknum, "<br/>",
          "<b>HUC8:</b> ", huc8, "<br/>",
          "<b>Dataset:</b> ", in_equis_lake_browser, "<br/>",
          "<b>EQuIS Years:</b> ", coalesce(equis_year_range, "None"), " (", coalesce(as.character(equis_n_obs), "0"), " obs)<br/>",
          "<b>LakeBrowser Years:</b> ", coalesce(lakebrowser_year_range, "None"), " (", coalesce(as.character(lakebrowser_n_obs), "0"), " obs)"
        )
      ) %>%
      addLegend("bottomright", pal = pal, values = ~in_equis_lake_browser, title = "Dataset")
  })
  
  output$summary_table <- renderDT({
    filtered_map_data() %>%
      select(any_of(c(
        "wid", "lake_name", "dowlknum", "huc8", "in_equis_lake_browser",
        morph_cols,
        "equis_year_range", "equis_n_obs", "lakebrowser_year_range", "lakebrowser_n_obs"
      ))) %>%
      datatable(options = list(pageLength = 5, scrollX = TRUE), rownames = FALSE)
  })
  
  # --- TAB 2: REACTIVE LAKE SUMMARY ---
  master_df <- reactive({
    wq_filtered <- if (input$season_filter == "summer") {
      raw_wq %>% filter(is_summer)
    } else {
      raw_wq
    }
    
    wq_summary <- wq_filtered %>%
      group_by(wid) %>%
      summarise(
        chla_median    = median(chla, na.rm = TRUE),
        chla_p90       = quantile(chla, 0.90, na.rm = TRUE),
        cdom_median    = median(cdom, na.rm = TRUE),
        clarity_median = median(clarity, na.rm = TRUE),
        phos_median    = median(phosphorus, na.rm = TRUE),
        temp_median    = median(temperature_water, na.rm = TRUE),
        tkn_median     = median(kjeldahl_nitrogen, na.rm = TRUE),
        no3_median     = median(inorganic_nitrogen_nitrate_and_nitrite, na.rm = TRUE),
        doc_median     = median(organic_carbon, na.rm = TRUE),
        .groups = "drop"
      ) %>%
      mutate(across(where(is.numeric), ~ ifelse(is.nan(.), NA_real_, .)))
    
    base_master %>%
      left_join(wq_summary, by = "wid")
  })
  
  # --- RISK SCATTER PLOT ---
  output$risk_plot <- renderPlotly({
    req(input$x_var, input$y_var, input$color_var)
    
    plot_df <- master_df() %>%
      filter(!is.na(.data[[input$x_var]]), !is.na(.data[[input$y_var]]))
    
    p <- ggplot(
      plot_df,
      aes(
        x = .data[[input$x_var]],
        y = .data[[input$y_var]],
        color = .data[[input$color_var]],
        key = wid,
        text = paste0(
          "Lake: ", coalesce(lake_name, "Unnamed"), "\n",
          "WID: ", wid, "\n",
          input$x_var, ": ", round(.data[[input$x_var]], 3), "\n",
          input$y_var, ": ", round(.data[[input$y_var]], 3), "\n",
          input$color_var, ": ", round(.data[[input$color_var]], 3)
        )
      )
    ) +
      geom_point(size = 2.8, alpha = 0.85) +
      labs(
        x = input$x_var,
        y = input$y_var,
        color = input$color_var
      ) +
      theme_minimal(base_size = 12)
    
    if (input$log_x) p <- p + scale_x_log10()
    if (input$log_y) p <- p + scale_y_log10()
    
    # Use light-to-dark green for Chl-a; plasma viridis for other variables
    is_chla <- grepl("chla", input$color_var, ignore.case = TRUE)
    trans_type <- if (input$log_color) "log10" else "identity"
    
    if (is_chla) {
      p <- p + scale_color_gradient(
        low = "#c7e9c0",
        high = "#00441b",
        trans = trans_type,
        na.value = "grey75"
      )
    } else {
      p <- p + scale_color_viridis_c(
        option = "plasma",
        trans = trans_type,
        na.value = "grey75"
      )
    }
    
    ggplotly(p, tooltip = "text", source = "risk_scatter") %>%
      event_register("plotly_click")
  })
  
  # --- CLICK-TO-DRILL-DOWN TIME SERIES ---
  selected_wid <- reactive({
    click_data <- event_data("plotly_click", source = "risk_scatter")
    if (is.null(click_data)) return(NULL)
    click_data$key
  })
  
  output$ts_header <- renderText({
    wid_sel <- selected_wid()
    if (is.null(wid_sel)) {
      "Lake Time Series"
    } else {
      nm <- base_master %>% filter(wid == wid_sel) %>% pull(lake_name) %>% first()
      paste0("Time Series: ", coalesce(nm, "Unnamed Lake"), " (", wid_sel, ")")
    }
  })
  
  output$lake_timeseries <- renderPlotly({
    wid_sel <- selected_wid()
    validate(need(!is.null(wid_sel), "Click any lake dot in the Risk Scatter Plot to load its time series."))
    
    ts_df <- raw_wq %>%
      filter(wid == wid_sel) %>%
      select(date, chla, temperature_water, phosphorus, clarity) %>%
      pivot_longer(cols = -date, names_to = "variable", values_to = "value") %>%
      filter(!is.na(value)) %>%
      mutate(
        variable = recode(
          variable,
          chla = "Chl-a",
          temperature_water = "Water Temp",
          phosphorus = "Phosphorus",
          clarity = "Clarity"
        )
      )
    
    validate(need(nrow(ts_df) > 0, "No raw time-series records found for this lake."))
    
    p_ts <- ggplot(ts_df, aes(x = date, y = value, color = variable)) +
      geom_line(alpha = 0.6, linewidth = 0.6) +
      geom_point(size = 1.6, alpha = 0.85) +
      facet_wrap(~ variable, scales = "free_y", ncol = 2) +
      labs(x = NULL, y = NULL) +
      theme_minimal(base_size = 11) +
      theme(legend.position = "none")
    
    ggplotly(p_ts)
  })
}

shinyApp(ui, server)


