#C:/Users/user/Desktop/test7/debugTool7/inst/shiny/modules/oscillator_module.R
#oscillator_module.R（サンプル: MACD, RSI,Stochastic,CCI）
library(TTR)
library(ggplot2)
library(plotly)
library(shiny)

oscillatorModuleServer <- function(input, output, session, df_reactive, osc_name) {
  output$osc_output <- renderPlotly({
    df <- df_reactive()
    req(df)
    y <- df$Close
    dt <- df$datetime
    
    df_osc <- switch(osc_name,
                     "RSI" = { if(length(y) >= 14) data.frame(datetime=dt, value=RSI(y)) else data.frame(datetime=dt, value=NA) },
                     "MACD" = { macd_val <- MACD(y); data.frame(datetime=dt, value=macd_val[,1]) },
                     "Stochastic" = { stoch_val <- stoch(HLC=df[,c("High","Low","Close")]); data.frame(datetime=dt, value=stoch_val[,1]) },
                     "CCI" = { data.frame(datetime=dt, value=CCI(HLC=df[,c("High","Low","Close")])) },
                     "Williams %R" = { data.frame(datetime=dt, value=WPR(HLC=df[,c("High","Low","Close")])) },
                     stop("Unknown oscillator")
    )
    
    p <- ggplot(df_osc, aes(x=datetime, y=value)) +
      geom_line(color="darkorange") +
      labs(y=osc_name) +
      theme_minimal()
    ggplotly(p)
  })
}
