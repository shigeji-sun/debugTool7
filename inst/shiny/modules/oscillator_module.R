#C:/Users/user/Desktop/test7/debugTool7/inst/shiny/modules/oscillator_module.R
#oscillator_module.R（サンプル: SMA, RSI）

library(TTR)

computeOscillators <- function(df) {
  df$SMA20 <- SMA(df$Close, n=20)
  df$RSI14 <- RSI(df$Close, n=14)
  df
}

oscillatorPlot <- function(df) {
  library(ggplot2)
  p1 <- ggplot(df, aes(x=datetime, y=Close)) + geom_line() + theme_minimal() + ggtitle("Close Price")
  p2 <- ggplot(df, aes(x=datetime, y=SMA20)) + geom_line(color="blue") + theme_minimal() + ggtitle("SMA20")
  p3 <- ggplot(df, aes(x=datetime, y=RSI14)) + geom_line(color="red") + theme_minimal() + ggtitle("RSI14")
  list(price=p1, sma=p2, rsi=p3)
}
