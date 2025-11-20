#C:/Users/user/Desktop/test7/debugTool7/modules/oscillator_module.R

library(shiny)
library(plotly)
library(TTR)

oscillatorModuleServer <- function(input, output, session, df_reactive, osc_name) {
  output$osc_output <- renderPlotly({
    df <- df_reactive()
    req(df)
    
    y <- df$Close
    dt <- df$datetime
    
    df_osc <- switch(osc_name,
                     "RSI" = data.frame(datetime=dt, value=RSI(y)),
                     "MACD" = {macd_val <- MACD(y); data.frame(datetime=dt, value=macd_val[,1])},
                     "Stochastic" = {stoch_val <- stoch(HLC=df[,c("High","Low","Close")]); data.frame(datetime=dt, value=stoch_val[,1])},
                     "CCI" = data.frame(datetime=dt, value=CCI(HLC=df[,c("High","Low","Close")])),
                     "Williams %R" = data.frame(datetime=dt, value=WPR(HLC=df[,c("High","Low","Close")])),
                     stop("Unknown oscillator")
    )
    
    # 細線・透明度高で描画
    plot_ly(df_osc, x=~datetime, y=~value, type='scatter', mode='lines',
            line=list(color='rgba(255,165,0,0.6)', width=1))
  })
}
