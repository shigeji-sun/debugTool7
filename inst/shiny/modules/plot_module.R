#C:/Users/user/Desktop/test6/DebugTool6/DebugTool6_fileInput/modules/plot_module.R
library(shiny)
library(plotly)

plotModuleServer <- function(input, output, session, df_reactive, y_col, round_unit) {
  output$plot_output <- renderPlotly({
    df <- df_reactive()
    req(df)
    unit <- if (round_unit=="なし") NULL else round_unit
    if (!is.null(unit)) df <- load_data(df, round_unit = unit)
    plot_data(df, y_col)
  })
}
