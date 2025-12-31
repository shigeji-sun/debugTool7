# C:/Users/user/Desktop/test7/debugTool7/modules/plot_module.R
# ============================================================
# Shiny module: plot（ローソク足描画）moduleServer対応版
# ============================================================

library(shiny)
library(plotly)
source("R/plotting.R")

# --- UI定義 ---
plotModuleUI <- function(id) {
  ns <- NS(id)
  plotlyOutput(ns("plot_output"))
}

# --- Server定義 ---
plotModuleServer <- function(id, df_reactive) {
  moduleServer(id, function(input, output, session) {
    output$plot_output <- renderPlotly({
      df <- df_reactive()
      req(df)
      plot_ohlc(df)
    })
  })
}
