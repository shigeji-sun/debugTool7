#C:/Users/user/Desktop/test7/debugTool7/modules/plot_module.R

library(shiny)
library(plotly)

plotModuleServer <- function(input, output, session, df_reactive, y_col=NULL, round_unit) {
  output$plot_output <- renderPlotly({
    df <- df_reactive()
    req(df)
    
    # 丸め単位
    unit <- ifelse(round_unit=="なし", NULL, round_unit)
    if (!is.null(unit)) df <- load_data(df, round_unit = unit)
    
    # ローソク足描画（単色黒）
    p <- plot_ly(df, x=~datetime, type="candlestick",
                 open=~Open, high=~High, low=~Low, close=~Close,
                 increasing=list(line=list(color='black')),
                 decreasing=list(line=list(color='black')))
    p
  })
}
