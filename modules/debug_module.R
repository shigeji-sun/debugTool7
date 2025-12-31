# C:/Users/user/Desktop/test7/debugTool7/modules/debug_module.R
# ============================================================
# Shiny module: debug（データテーブル出力）moduleServer対応版
# ============================================================

library(shiny)

# --- UI定義 ---
debugModuleUI <- function(id) {
  ns <- NS(id)
  tableOutput(ns("debug_output"))
}

# --- Server定義 ---
debugModuleServer <- function(id, df_reactive) {
  moduleServer(id, function(input, output, session) {
    output$debug_output <- renderTable({
      df <- df_reactive()
      req(df)
      head(df, 30)
    })
  })
}





