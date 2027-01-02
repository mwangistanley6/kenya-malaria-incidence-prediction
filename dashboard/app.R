# Kenya county malaria dashboard. 
# It compares 2025 malaria incidence predictions across 47 counties.
# Run from the repository root: shiny::runApp("dashboard")

library(shiny)
library(readxl)
library(dplyr)
library(ggplot2)
library(ranger)

blue <- "#14606e"
orange <- "#c4521b"

# ---- 1. Data Preparation ---------------------------------------------------------
paths <- c("../data/malaria_kenya.xlsx", "data/malaria_kenya.xlsx")
path <- paths[file.exists(paths)][1]

if (is.na(path)) stop("Save the Zenodo dataset (zenodo.org/records/20051237) as data/malaria_kenya.xlsx")

climate <- c("temperature", "precipitation", "NDVI", "ITN_coverage")

data <- read_excel(path) %>%
  mutate(date = as.Date(date), county = as.character(county)) %>%
  arrange(county, date) %>%
  group_by(county) %>%
  mutate(incidence_lag1 = lag(incidence_per_1000, 1),
         incidence_lag2 = lag(incidence_per_1000, 2),
         across(all_of(climate), ~ lag(.x, 1), .names = "{.col}_lag1")) %>%
  ungroup()

d <- data %>% filter(!is.na(incidence_lag1), !is.na(incidence_lag2))
train <- d$date < as.Date("2025-01-01")
test <- d[!train, ]

# 2. Model Training and 2025 evaluation
dummies <- cbind(
  model.matrix(~ factor(d$county) - 1), 
  model.matrix(~ factor(d$month) - 1)
  )
colnames(dummies) <- c(
  paste0("county_", sort(unique(d$county))),
  paste0("month_", sort(unique(d$month)))
  )

forest <- function(climate_cols) {
  x <- cbind(as.matrix(d[c("incidence_lag1", "incidence_lag2", climate_cols,
                           "elevation", "population_density")]), dummies)
  # All features are considered at each split
  fit <- ranger(x = x[train, ], y = d$incidence_per_1000[train], num.trees = 200,
                mtry = ncol(x), min.node.size = 1, seed = 42)
  predict(fit, data = x[!train, ])$predictions
}

linear <- lm(reformulate(c("incidence_lag1", "incidence_lag2", climate, "elevation",
                           "population_density", "factor(month)", "county"),
                         "incidence_per_1000"), data = d[train, ])

clim <- d[train, ] %>%
  group_by(county, month) %>%
  summarise(Climatology = mean(incidence_per_1000), .groups = "drop")

test$Persistence <- test$incidence_lag1
test$Linear <- unname(predict(linear, test))
test$RF <- forest(climate)
test$RF_advance <- forest(paste0(climate, "_lag1"))
test <- left_join(test, clim, by = c("county", "month"))

models <- c("Persistence (last month)" = "Persistence",
            "County-month average" = "Climatology",
            "Linear regression" = "Linear",
            "Random forest" = "RF",
            "Random forest, one month ahead" = "RF_advance")

scores <- bind_rows(lapply(names(models), function(n) {
  e <- test$incidence_per_1000 - test[[models[[n]]]]
  data.frame(Model = n, MAE = mean(abs(e)), RMSE = sqrt(mean(e^2)))
}))

# ----3. User Interface ---------------------------------------------------------------
card <- function(label, id) div(class = "card", div(label), strong(textOutput(id)))

ui <- fluidPage(
  tags$head(
    tags$meta(name = "viewport", content = "width=device-width, initial-scale=1"),
    tags$style(HTML(sprintf("
      body{background:#f3f6f6;color:#172b2f}
      h2{color:%s;font-weight:700}
      .cards{display:flex;flex-wrap:wrap;gap:12px;margin:16px 0}
      .card{flex:1 1 180px;background:#fff;border-top:4px solid %s;padding:12px 16px}
      .card strong{font-size:28px}
      .well,.tab-content{background:#fff}
      .tab-content{padding:16px;overflow-x:auto}", blue, blue)))),
  titlePanel("Malaria incidence in Kenya's 47 counties", "Kenya malaria dashboard"),
  p("Monthly cases per 1,000 population, tested on 2025."),
  sidebarLayout(
    sidebarPanel(width = 3,
                 selectInput("county", "County", sort(unique(data$county)), "Homa Bay"),
                 radioButtons("model", "2025 prediction",
                              c("Same-month climate" = "RF", "One month ahead" = "RF_advance"))),
    mainPanel(width = 9,
              div(class = "cards",
                  card("County average, 2025", "actual"),
                  card("Prediction error (MAE)", "mae"),
                  card("Bias (actual minus predicted)", "bias")),
              tabsetPanel(
                tabPanel("County", plotOutput("test_plot"), plotOutput("history_plot")),
                tabPanel("All counties", plotOutput("bias_plot", height = "800px"), tableOutput("errors")),
                tabPanel("Models", p("National scores on 2025. Lower is better."),
                         tableOutput("scores"))))))

# ----4. Server Logic------------------------------------------------------------------
server <- function(input, output, session) {
  scored <- reactive(mutate(test, Predicted = .data[[input$model]],
                            Error = incidence_per_1000 - Predicted))
  one <- reactive(filter(scored(), county == input$county))
  by_county <- reactive(scored() %>% group_by(County = county) %>%
                          summarise(Actual = mean(incidence_per_1000), Predicted = mean(Predicted),
                                    Bias = mean(Error), MAE = mean(abs(Error)), .groups = "drop"))
  
  output$actual <- renderText(sprintf("%.2f", mean(one()$incidence_per_1000)))
  output$mae <- renderText(sprintf("%.2f", mean(abs(one()$Error))))
  output$bias <- renderText(sprintf("%+.2f", mean(one()$Error)))
  
  output$test_plot <- renderPlot({
    ggplot(one(), aes(date)) +
      geom_line(aes(y = incidence_per_1000, colour = "Actual"), linewidth = 1) +
      geom_line(aes(y = Predicted, colour = "Predicted"), linewidth = 1, linetype = "dashed") +
      scale_colour_manual(values = c(Actual = blue, Predicted = orange)) +
      scale_x_date(date_breaks = "2 months", date_labels = "%b") +
      labs(title = paste(input$county, "in 2025"), x = NULL, y = "Per 1,000", colour = NULL) +
      theme_minimal(base_size = 14) + theme(legend.position = "top")
  })
  
  output$history_plot <- renderPlot({
    ggplot(filter(data, county == input$county), aes(date, incidence_per_1000)) +
      geom_line(colour = blue) +
      labs(title = "Full history", x = NULL, y = "Per 1,000") +
      theme_minimal(base_size = 14)
  })
  
  output$bias_plot <- renderPlot({
    ggplot(by_county(), aes(Bias, reorder(County, Bias), fill = Bias > 0)) +
      geom_col(show.legend = FALSE) +
      scale_fill_manual(values = c("FALSE" = blue, "TRUE" = orange)) +
      labs(title = "Average bias, 2025 (positive means underprediction)", x = NULL, y = NULL) +
      theme_minimal(base_size = 13)
  })
  
  output$errors <- renderTable(arrange(by_county(), desc(MAE)), digits = 2)
  output$scores <- renderTable(scores, digits = 3)
}

shinyApp(ui, server)
