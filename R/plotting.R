#C:/Users/user/Desktop/test7/debugTool7/R/plotting.R

library(ggplot2)
library(plotly)

plot_candlestick <- function(df) {
  plot_ly(df, x = ~datetime, type = "candlestick",
          open = ~Open, high = ~High, low = ~Low, close = ~Close,
          increasing = list(line = list(color = 'black')),
          decreasing = list(line = list(color = 'black'))) %>%
    layout(xaxis = list(title = "Datetime"),
           yaxis = list(title = "Price"))
}

plot_line <- function(df, y_col) {
  p <- ggplot(df, aes(x=datetime, y=.data[[y_col]])) +
    geom_line(color="steelblue") +
    labs(x="Datetime", y=y_col) +
    theme_minimal()
  ggplotly(p)
}
