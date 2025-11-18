#C:/Users/user/Desktop/test7/debugTool7/inst/shiny/modules/plot_module.R

library(shiny)
library(plotly)
source("R/plotting.R")

plotModuleServer <- function(input, output, session, df_reactive, y_col, round_unit) {
  output$plot_output <- renderPlotly({
    df <- df_reactive()
    req(df)
    unit <- if(round_unit=="なし") NULL else round_unit
    df <- load_data(df, round_unit = unit)
    plot_data(df, y_col)
  })
}
