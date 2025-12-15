# C:/Users/user/Desktop/test7/debugTool7/modules/plot_module.R

library(shiny)
library(plotly)
source("R/plotting.R")

plotModuleServer <- function(input, output, session, df_reactive) {
  output$plot_output <- renderPlotly({
    df <- df_reactive()
    req(df)
    plot_candlestick(df)
  })
}
