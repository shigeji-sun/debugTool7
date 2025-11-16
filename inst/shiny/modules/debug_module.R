#C:/Users/user/Desktop/test6/DebugTool6/DebugTool6_fileInput/modules/debug_module.R#
library(shiny)

debugModuleServer <- function(input, output, session, df_reactive, items) {
  output$debug_output <- renderTable({
    df <- df_reactive()
    req(df)
    df[, items, drop=FALSE]
  })
}
