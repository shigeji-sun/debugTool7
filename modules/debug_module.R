#C:/Users/user/Desktop/test7/debugTool7/inst/shiny/modules/debug_module.R
library(shiny)

debugModuleServer <- function(input, output, session, df_reactive, items) {
  output$debug_output <- renderTable({
    df <- df_reactive()
    req(df)
    df[, items, drop=FALSE]
  })
}
