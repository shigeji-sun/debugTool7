#C:/Users/user/Desktop/test7/debugTool7/DebugTool7_LintTest_v5.R
# 実行方法
# setwd("C:/Users/user/Desktop/test7/debugTool7")
# source("DebugTool7_LintTest_v5.R")
# 【修正版コード全文】
# ===============================================================
# DebugTool7_LintTest_v5.R
# Shiny: Lint/Test 総合デバッグ安定版（log_data作用域修正版）
# ===============================================================

trace_log <- list()

suppressPackageStartupMessages({
  library(shiny)
  library(shinydashboard)
  library(shinyWidgets)
  library(shinyTree)
  library(DT)
  library(lintr)
  library(devtools)
})

cat("\n=== DebugTool7 総合Lint/Test 起動 ===\n")

# --- UI定義 ---
ui <- fluidPage(
  titlePanel("DebugTool7 Lint/Test 総合デバッグ v5"),
  tabsetPanel(
    id = "mainTabs",
    type = "tabs",
    tabPanel("ファイル一覧", DTOutput("fileTable")),
    tabPanel("ディレクトリツリー", shinyTree("tree")),
    tabPanel("進捗状況",
             fluidRow(
               column(6, align = "center",
                      actionBttn("run_lint", "Lint 実行", style = "fill", color = "primary")),
               column(6, align = "center",
                      actionBttn("run_test", "Test 実行", style = "gradient", color = "success"))
             ),
             br(),
             fluidRow(
               column(12, align = "center",
                      actionBttn("refresh", "更新", style = "bordered", color = "warning"))
             )),
    tabPanel("Lint結果", DTOutput("lintResult")),
    tabPanel("Test結果", DTOutput("testResult")),
    tabPanel("デバッグログ", DTOutput("debugLogTable"))
  )
)

# --- server定義 ---
server <- function(input, output, session) {
  
  project_root <- "C:/Users/user/Desktop/test7/debugTool7"
  
  # --- reactive データ定義 ---
  log_data <- reactiveVal(data.frame(
    時刻 = character(),
    タスク = character(),
    ステータス = character(),
    メッセージ = character(),
    stringsAsFactors = FALSE
  ))
  
  lint_result <- reactiveVal(data.frame(
    ファイル = character(),
    行 = integer(),
    列 = integer(),
    種類 = character(),
    メッセージ = character(),
    stringsAsFactors = FALSE
  ))
  
  test_result <- reactiveVal(data.frame(
    テスト名 = character(),
    結果 = character(),
    詳細 = character(),
    stringsAsFactors = FALSE
  ))
  
  # --- ログ追加関数（サーバー作用域内に配置） ---
  add_log_entry <- function(task, status, message) {
    isolate({
      df <- log_data()
      new_entry <- data.frame(
        時刻 = format(Sys.time(), "%H:%M:%S"),
        タスク = task,
        ステータス = status,
        メッセージ = message,
        stringsAsFactors = FALSE
      )
      log_data(rbind(df, new_entry))
    })
    cat(sprintf("[LOG] %s | %s | %s\n", task, status, message))
  }
  
  # --- 初期表示 ---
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
  
  # --- Lint実行 ---
  observeEvent(input$run_lint, {
    add_log_entry("Lint", "⌛ 実行中", "Lint を開始しました。")
    tryCatch({
      res <- lintr::lint_dir(project_root, config = lintr::default_linters)
      if (length(res) == 0) {
        lint_result(data.frame(ファイル="なし", 行=NA, 列=NA, 種類="OK", メッセージ="Lint エラーなし"))
        add_log_entry("Lint", "✅ 成功", "Lint エラーなし。")
      } else {
        df <- as.data.frame(do.call(rbind, lapply(res, as.data.frame)))
        names(df) <- c("ファイル", "行", "列", "種類", "メッセージ")
        lint_result(df)
        add_log_entry("Lint", "⚠ 警告", sprintf("Lint で %d 件検出。", nrow(df)))
      }
    }, error = function(e) {
      add_log_entry("Lint", "❌ エラー", paste("Lint 実行中にエラー:", e$message))
    })
  })
  
  # --- Test実行 ---
  observeEvent(input$run_test, {
    add_log_entry("Test", "⌛ 実行中", "Test を開始しました。")
    tryCatch({
      res <- devtools::test(project_root, reporter = "summary")
      df <- data.frame(
        テスト名 = res$results[[1]]$test,
        結果 = res$results[[1]]$outcome,
        詳細 = res$results[[1]]$message %||% "",
        stringsAsFactors = FALSE
      )
      test_result(df)
      add_log_entry("Test", "✅ 成功", "Test が完了しました。")
    }, error = function(e) {
      add_log_entry("Test", "❌ エラー", paste("Test 実行中にエラー:", e$message))
    })
  })
  
  # --- 更新 ---
  observeEvent(input$refresh, {
    add_log_entry("更新", "✅ 成功", "ファイル一覧を更新しました。")
    output$fileTable <- renderDT({
      df <- data.frame(
        ファイル名 = basename(list.files(project_root)),
        パス = list.files(project_root, full.names = TRUE),
        stringsAsFactors = FALSE
      )
      datatable(df)
    })
  })
  
  # --- 出力 ---
  output$lintResult <- renderDT({
    datatable(lint_result(), options = list(pageLength = 5))
  })
  output$testResult <- renderDT({
    datatable(test_result(), options = list(pageLength = 5))
  })
  output$debugLogTable <- renderDT({
    datatable(log_data(), options = list(pageLength = 5))
  })
}

# --- 起動 ---
cat("[INFO] Shiny アプリ起動準備完了\n")
app <- shinyApp(ui = ui, server = server)
shiny::runApp(app, host = "127.0.0.1", port = 8890, launch.browser = TRUE)
cat("[INFO] 起動完了\n")
