#C:/Users/user/Desktop/test7/debugTool7/inst/shiny/app.R

# ===============================================================
# app.R : DebugTool7 Shinyエントリーポイント（安定版）
# ===============================================================

library(shiny)

# --- UIとServerを読み込み ---
source("ui.R", local = TRUE)
source("server.R", local = TRUE)

# --- アプリ起動 ---
shinyApp(ui = ui, server = server)
