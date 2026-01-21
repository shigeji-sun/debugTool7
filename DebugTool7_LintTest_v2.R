#C:/Users/user/Desktop/test7/debugTool7/DebugTool7_LintTest_v2.R

# 実行コマンド
# source("C:/Users/user/Desktop/test7/debugTool7/DebugTool7_LintTest_v2.R")
# 参考図式（階層構造マップ）
# DebugTool7 (project_root)
# ├── DebugTool7_LintTest_v2.R        ← 今回実行ファイル
# │
# ├── R/
# │   ├── *.R                         ← lintr 対象（構文・スタイルチェック）
# │   └── ...
# │
# ├── tests/
# │   └── testthat/
# │       ├── test_*.R                ← devtools::test 対象
# │       └── ...
# │
# ├── data/
# │   └── *.csv                       ← 補助データ
# │
# ├── inst/
# │   └── shiny/app.R                 ← Shiny分離運用時の代替構成
# │
# ├── .lintr                          ← 今回は無視
# └── launch_debugtool7_test.R        ← 別テスト起動用スクリプト




# ===================================================================
# DebugTool7_LintTest_Prod_ConfigIgnore_v2.R
# lintr 3.3.0 対応 / .lintr 無視 / Lint & Test 正誤判定表示
# ===================================================================

suppressPackageStartupMessages({
  library(shiny)
  library(shinydashboard)
  library(shinyWidgets)
  library(shinyTree)
  library(DT)
  library(lintr)
  library(devtools)
})

# --- 共通ログ出力関数 ---
add_log <- function(task, status, message) {
  cat(sprintf("[LOG] %s | %s | %s\n", task, status, message))
}

# --- UI ---
ui <- fluidPage(
  titlePanel("DebugTool7 : Lint/Test 正誤判定 (lintr 3.3.0対応)"),
  tabsetPanel(
    id = "mainTabs",
    type = "tabs",
    tabPanel("ファイル一覧", DTOutput("fileTable")),
    tabPanel("ディレクトリツリー", shinyTree("tree")),
    tabPanel("進捗状況",
             fluidRow(
               column(4, align = "center",
                      actionBttn("refresh", "更新", style = "fill", color = "primary")),
               column(4, align = "center",
                      actionBttn("run_lint", "Lint 実行", style = "gradient", color = "success")),
               column(4, align = "center",
                      actionBttn("run_test", "Test 実行", style = "gradient", color = "warning"))
             ),
             br(),
             fluidRow(column(12, DTOutput("lintResult"))),
             br(),
             fluidRow(column(12, DTOutput("testResult")))
    ),
    tabPanel("デバッグログ", DTOutput("debugLogTable"))
  )
)

# --- SERVER ---
server <- function(input, output, session) {
  
  project_root <- "C:/Users/user/Desktop/test7/debugTool7"
  
  # ファイル一覧
  output$fileTable <- renderDT({
    df <- data.frame(
      ファイル名 = basename(list.files(project_root, recursive = TRUE, pattern = "\\.R$")),
      パス = list.files(project_root, recursive = TRUE, pattern = "\\.R$", full.names = TRUE),
      stringsAsFactors = FALSE
    )
    datatable(df, selection = "single")
  })
  
  # ディレクトリツリー
  output$tree <- renderTree({ list("DebugTool7" = list.files(project_root)) })
  
  # デバッグログ保持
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
  
  # --- 更新ボタン ---
  observeEvent(input$refresh, {
    add_log_entry("更新", "✅ 成功", "ファイル一覧を更新しました。")
  })
  
  # --- Lint 実行 ---
  lint_data <- reactiveVal(data.frame(
    ファイル = character(), 行 = integer(), 列 = integer(),
    メッセージ = character(), 種類 = character(), stringsAsFactors = FALSE
  ))
  
  observeEvent(input$run_lint, {
    add_log_entry("Lint", "⌛ 実行中", "Lint を開始しました。")
    
    lint_list <- tryCatch({
      # lintr 3.3.0仕様：config無し
      lintr::lint_dir(
        path = project_root,
        linters = lintr::with_defaults(),
        cache = FALSE
      )
    }, error = function(e) {
      add_log_entry("Lint", "❌ エラー", paste("Lint 実行中にエラー:", e$message))
      return(list())
    })
    
    if (length(lint_list) > 0) {
      df <- data.frame(
        ファイル = vapply(lint_list, function(x) x$filename, character(1)),
        行 = vapply(lint_list, function(x) x$line_number, integer(1)),
        列 = vapply(lint_list, function(x) x$column_number, integer(1)),
        メッセージ = vapply(lint_list, function(x) x$message, character(1)),
        種類 = vapply(lint_list, function(x) x$type, character(1)),
        stringsAsFactors = FALSE
      )
    } else {
      df <- data.frame(
        ファイル = NA, 行 = NA, 列 = NA,
        メッセージ = "Lint に問題なし", 種類 = "OK",
        stringsAsFactors = FALSE
      )
    }
    
    lint_data(df)
    add_log_entry("Lint", "✅ 成功", "Lint が完了しました。")
  })
  
  output$lintResult <- renderDT({
    df <- lint_data()
    datatable(df, options = list(pageLength = 10, scrollX = TRUE)) %>%
      formatStyle(
        "種類", target = "row",
        backgroundColor = styleEqual(
          c("error","warning","style","message","OK"),
          c("#FFCCCC","#FFF5CC","#CCFFCC","#CCE5FF","#CCFFCC")
        )
      )
  })
  
  # --- Test 実行 ---
  test_data <- reactiveVal(data.frame(
    ファイル = character(), テスト名 = character(),
    結果 = character(), メッセージ = character(), stringsAsFactors = FALSE
  ))
  
  observeEvent(input$run_test, {
    add_log_entry("Test", "⌛ 実行中", "Test を開始しました。")
    
    test_out <- tryCatch({
      test_res <- devtools::test(project_root)
      data.frame(
        ファイル = sapply(test_res, function(x) x$context),
        テスト名 = sapply(test_res, function(x) x$test),
        結果 = sapply(test_res, function(x) ifelse(x$passed, "成功", "失敗")),
        メッセージ = sapply(test_res, function(x) ifelse(x$passed, "", x$message)),
        stringsAsFactors = FALSE
      )
    }, error = function(e) {
      data.frame(
        ファイル = NA, テスト名 = NA,
        結果 = "エラー", メッセージ = e$message,
        stringsAsFactors = FALSE
      )
    })
    
    test_data(test_out)
    add_log_entry("Test", "✅ 成功", "Test が完了しました。")
  })
  
  output$testResult <- renderDT({
    df <- test_data()
    datatable(df, options = list(pageLength = 10, scrollX = TRUE)) %>%
      formatStyle(
        "結果", target = "row",
        backgroundColor = styleEqual(
          c("成功","失敗","エラー"),
          c("#CCFFCC","#FFCCCC","#FFE5CC")
        )
      )
  })
}

# --- 起動 ---
cat("[INFO] Shiny アプリ起動準備完了\n")
app <- shinyApp(ui = ui, server = server)
shiny::runApp(app, launch.browser = TRUE, host = "127.0.0.1", port = 8889)
cat("[INFO] 起動完了\n")
