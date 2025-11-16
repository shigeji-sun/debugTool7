#C:/Users/user/Desktop/test6/DebugTool6/DebugTool6_fileInput/R/plotting.R
library(ggplot2)
library(plotly)

plot_data <- function(df, y_col) {
  p <- ggplot(df, aes(x=datetime, y=.data[[y_col]])) +
    geom_line(color="steelblue") +
    labs(x="Datetime", y=y_col) +
    theme_minimal()
  ggplotly(p)
}
