#C:/Users/user/Desktop/test7/debugTool7/modules/debug_module.R
library(shiny)

debugModuleServer <- function(input, output, session, df_reactive) {
  output$debug_output <- renderTable({
    df <- df_reactive()
    req(df)
    head(df, 30)
  })
}




