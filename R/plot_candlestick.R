
library(plotly)

# ローソク足描画
plot_candlestick <- function(df, color_incr="black", color_decr="black") {
  plot_ly(df, x = ~DateTime, type = "candlestick",
          open = ~始値, high = ~高値, low = ~安値, close = ~終値,
          increasing = list(line = list(color = color_incr)),
          decreasing = list(line = list(color = color_decr)))
}
