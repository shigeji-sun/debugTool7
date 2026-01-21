# C:/Users/user/Desktop/test7/debugTool7/R/plotting.R

library(plotly)

plot_candlestick <- function(df) {
  plot_ly(df,
    x = ~datetime, type = "candlestick",
    open = ~Open, high = ~High, low = ~Low, close = ~Close,
    increasing = list(line = list(color = "black")),
    decreasing = list(line = list(color = "black"))
  )
}
