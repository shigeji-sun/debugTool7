#C:/Users/user/Desktop/test7/debugTool7/DebugTool7_LintTest_Trial.R
# 保存後、R コンソールで
# source("C:/Users/user/Desktop/test7/debugTool7/DebugTool7_LintTest_Trial.R")
# ===============================================================
# DebugTool7 試作版：Lint/Test 結果絞り込み + 既存タブ維持
# ===============================================================
library(shiny)
library(shinydashboard)
library(shinyWidgets)
library(shinyTree)
library(DT)

project_root <- "C:/Users/user/Desktop/test7/debugTool7"

# --- ダミー add_log ---
add_log <- function(task, status, message) {
  cat(sprintf("[LOG] %s | %s | %s\n", task, status, message))
}

# --- 仮データ（Lint/Test 出力） ---
dummy_lint <- data.frame(
  ファイル = c("file1.R","file2.R","file1.R"),
  行 = c(12, 8, 45),
  種類 = c("warning","error","style"),
  メッセージ = c("不要なスペース","関数名が小文字","インデント不一致"),
  stringsAsFactors = FALSE
)

dummy_test <- data.frame(
  行番号 = 1:5,
  出力 = c(
    "Test test_add ... OK",
    "Test test_subtract ... FAILED",
    "Test test_multiply ... OK",
    "Test test_divide ... WARNING",
    "Test test_mod ... OK"
  ),
  stringsAsFactors = FALSE
)

# --- UI ---
ui <- fluidPage(
  titlePanel("DebugTool7 試作版 (Lint/Test 絞り込み)"),
  tabsetPanel(
    id = "mainTabs",
    type = "tabs",
    tabPanel("ファイル一覧", DTOutput("fileTable")),
    tabPanel("ディレクトリツリー", shinyTree("tree")),
    tabPanel("進捗状況",
             fluidRow(
               column(6, actionBttn("run_lint", "Lint 実行", style="unite", color="default")),
               column(6, actionBttn("run_test", "Test 実行", style="unite", color="default"))
             )
    ),
    tabPanel("デバッグログ", DTOutput("debugLogTable")),
    tabPanel("Lint 結果", DTOutput("lintTable")),
    tabPanel("Test 結果", DTOutput("testTable"))
  )
)

# --- server ---
server <- function(input, output, session) {
  
  # ファイル一覧
  output$fileTable <- renderDT({
    df <- data.frame(
      ファイル名 = basename(list.files(project_root)),
      パス = list.files(project_root, full.names = TRUE),
      stringsAsFactors = FALSE
    )
    datatable(df)
  })
  
  # ディレクトリツリー
  output$tree <- renderTree({
    list("DebugTool7" = list.files(project_root))
  })
  
  # デバッグログ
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
    datatable(log_data(), options = list(pageLength=5))
  })
  
  # --- Lint 実行（仮データ） ---
  lint_result <- reactiveVal(data.frame())
  observeEvent(input$run_lint, {
    add_log_entry("Lint", "⌛ 実行中", "Lint を開始しました")
    Sys.sleep(0.5) # 仮実行時間
    lint_result(dummy_lint)
    add_log_entry("Lint", "✅ 成功", "Lint が完了しました")
  })
  output$lintTable <- renderDT({
    df <- lint_result()
    if(nrow(df)==0) df <- data.frame(メッセージ="結果なし")
    datatable(df, filter="top", options=list(pageLength=10, scrollX=TRUE))
  })
  
  # --- Test 実行（仮データ） ---
  test_result <- reactiveVal(data.frame())
  observeEvent(input$run_test, {
    add_log_entry("Test", "⌛ 実行中", "Test を開始しました")
    Sys.sleep(0.5) # 仮実行時間
    test_result(dummy_test)
    add_log_entry("Test", "✅ 成功", "Test が完了しました")
  })
  output$testTable <- renderDT({
    df <- test_result()
    if(nrow(df)==0) df <- data.frame(出力="結果なし")
    datatable(df, filter="top", options=list(pageLength=10, scrollX=TRUE))
  })
}

# --- 起動 ---
cat("[INFO] Shiny アプリ起動準備完了\n")

app <- shinyApp(ui = ui, server = server)

# 明示的にブラウザで開くよう指定
shiny::runApp(app, host = "127.0.0.1", port = 8890, launch.browser = TRUE)

cat("[INFO] 起動完了\n")