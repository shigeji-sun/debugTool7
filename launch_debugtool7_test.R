#C:/Users/user/Desktop/test7/debugTool7/launch_debugtool7_test.R
# 実行手順
# .rs.restartR()
# setwd("C:/Users/user/Desktop/test7/debugTool7")
# source("launch_debugtool7_test.R")

# ===============================================================
# DebugTool7 : Shiny起動総合テスト版（2026-01-17 完全統合）
# ===============================================================

cat("\n=== DebugTool7 総合テスト開始 ===\n")

suppressPackageStartupMessages({
  library(shiny)
  library(shinydashboard)
  library(shinyWidgets)
  library(shinyTree)
  library(DT)
})

# --- ダミー add_log 定義 ---
add_log <- function(task, status, message) {
  cat(sprintf("[LOG] %s | %s | %s\n", task, status, message))
}

# --- UI定義（4タブ構成） ---
ui <- fluidPage(
  titlePanel("DebugTool7 総合テスト版"),
  tabsetPanel(
    id = "mainTabs",
    type = "tabs",
    tabPanel("ファイル一覧", DTOutput("fileTable")),
    tabPanel("ディレクトリツリー", shinyTree("tree")),
    tabPanel("進捗状況",
             fluidRow(
               column(6, align = "center",
                      actionBttn("refresh", "更新", style = "fill", color = "primary")),
               column(6, align = "center",
                      actionBttn("analyze", "解析実行", style = "gradient", color = "success"))
             ),
             br(),
             fluidRow(
               column(12, align = "center",
                      actionBttn("run_tasks", "タスク診断実行",
                                 style = "bordered", color = "warning"))
             )),
    tabPanel("デバッグログ", DTOutput("debugLogTable"))
  )
)

# --- server定義 ---
server <- function(input, output, session) {
  project_root <- "C:/Users/user/Desktop/test7/debugTool7"
  output$fileTable <- renderDT({
    df <- data.frame(
      ファイル名 = basename(list.files(project_root)),
      パス = list.files(project_root, full.names = TRUE),
      stringsAsFactors = FALSE
    )
    datatable(df)
  })
  output$tree <- renderTree({
    list("DebugTool7" = list.files(project_root))
  })
  log_data <- reactiveVal(data.frame(
    時刻 = character(), タスク = character(),
    ステータス = character(), メッセージ = character(),
    stringsAsFactors = FALSE
  ))
  add_log_entry <- function(task, status, message) {
    add_log(task, status, message)
    df <- log_data()
    df <- rbind(df, data.frame(
      時刻 = format(Sys.time(), "%H:%M:%S"),
      タスク = task, ステータス = status, メッセージ = message,
      stringsAsFactors = FALSE
    ))
    log_data(df)
  }
  output$debugLogTable <- renderDT({
    datatable(log_data(), options = list(pageLength = 5))
  })
  observeEvent(input$refresh, {
    add_log_entry("更新", "✅ 成功", "ファイル一覧を更新しました。")
  })
  observeEvent(input$analyze, {
    add_log_entry("解析実行", "⌛ 実行中", "解析を開始しました。")
    Sys.sleep(1)
    add_log_entry("解析実行", "✅ 成功", "解析が完了しました。")
  })
  observeEvent(input$run_tasks, {
    add_log_entry("タスク診断", "✅ 成功", "すべてのタスクを仮実行しました。")
  })
}
# --- 起動 ---
cat("[INFO] Shiny アプリ起動準備完了\n")
app <- shinyApp(ui = ui, server = server)
shiny::runApp(app, launch.browser = TRUE, port = 8787, host = "127.0.0.1")
cat("[INFO] 起動完了\n")

