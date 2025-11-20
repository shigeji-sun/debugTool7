#C:/Users/user/Desktop/test7/debugTool7/modules/debug_module.R

library(shiny)

debugModuleServer <- function(input, output, session, df_reactive, items=NULL) {
  output$debug_output <- renderTable({
    df <- df_reactive()
    req(df)
    
    if (is.null(items)) {
      df  # 全項目表示
    } else {
      df[, items, drop=FALSE]
    }
  })
}


