#C:/Users/user/Desktop/test7/debugTool7/DebugTool7_LintTest_v7_Working.R
# 修正版（DebugTool7_LintTest_v7_Working.R）です。
# v7_Alphaに実働ロジックを統合したものとなります。


# ============================================================
# DebugTool7_LintTest_v7_Working.R
# 6タブ統合UI + Lint/Test実働版
# ============================================================

library(shiny)
library(DT)
library(shinyWidgets)
library(shinyjs)
library(shinythemes)
library(lintr)
library(testthat)

# グローバル ------------------------------------------------------------
log_data <- reactiveVal(character())
lint_results <- reactiveVal(data.frame())
test_results <- reactiveVal(data.frame())

add_log_entry <- function(type, message, status = "info") {
  time <- format(Sys.time(), "%H:%M:%S")
  prefix <- switch(status,
                   "success" = "✅",
                   "error"   = "❌",
                   "warn"    = "⚠️",
                   "info"    = "ℹ️")
  entry <- sprintf("[%s] %s | %s | %s", time, type, prefix, message)
  cat("[LOG]", entry, "\n")
  isolate({
    log_data(c(log_data(), entry))
  })
}

# UI --------------------------------------------------------------------
ui <- fluidPage(
  theme = shinytheme("flatly"),
  useShinyjs(),
  titlePanel("DebugTool7 LintTest v7 (Working)"),
  tabsetPanel(
    id = "mainTabs",
    tabPanel("ファイル一覧",
             DTOutput("fileTable")
    ),
    tabPanel("ディレクトリツリー",
             h4("ディレクトリツリー（開発中）")
    ),
    tabPanel("Lint結果",
             actionButton("lintBtn", "Lint実行", icon = icon("search")),
             br(), br(),
             DTOutput("lintTable")
    ),
    tabPanel("Test結果",
             actionButton("testBtn", "Test実行", icon = icon("flask")),
             br(), br(),
             DTOutput("testTable")
    ),
    tabPanel("進捗状況",
             h4("進捗（後続追加予定）"),
             progressBar(id = "progress_bar", value = 0, display_pct = TRUE)
    ),
    tabPanel("デバッグログ",
             h4("実行ログ"),
             verbatimTextOutput("logOutput")
    )
  )
)

# SERVER ----------------------------------------------------------------
server <- function(input, output, session) {
  
  # ファイル一覧 --------------------------------------------------------
  output$fileTable <- renderDT({
    data.frame(
      ファイル名 = list.files(".", pattern = "\\.R$", full.names = FALSE),
      更新日 = format(file.info(list.files(".", pattern = "\\.R$"))$mtime, "%Y-%m-%d %H:%M"),
      stringsAsFactors = FALSE
    )
  })
  
  # Lint実行 -------------------------------------------------------------
  observeEvent(input$lintBtn, {
    add_log_entry("Lint", "Lintを開始しました", "info")
    tryCatch({
      res <- lintr::lint_dir(getwd())
      if (length(res) == 0) {
        df <- data.frame(ファイル="", 行="", 列="", メッセージ="Lint結果なし", stringsAsFactors = FALSE)
        add_log_entry("Lint", "Lintに問題は検出されませんでした", "success")
      } else {
        df <- data.frame(
          ファイル = vapply(res, function(x) x$filename, ""),
          行 = vapply(res, function(x) x$line_number, 0),
          列 = vapply(res, function(x) x$column_number, 0),
          メッセージ = vapply(res, function(x) x$message, ""),
          stringsAsFactors = FALSE
        )
        add_log_entry("Lint", sprintf("Lint結果 %d 件", nrow(df)), "warn")
      }
      lint_results(df)
      add_log_entry("Lint", "Lintが完了しました", "success")
    }, error = function(e) {
      add_log_entry("Lint", paste("エラー:", e$message), "error")
    })
  })
  
  output$lintTable <- renderDT({
    datatable(lint_results(), options = list(pageLength = 10))
  })
  
  # Test実行 -------------------------------------------------------------
  observeEvent(input$testBtn, {
    add_log_entry("Test", "Testを開始しました", "info")
    tryCatch({
      res <- testthat::test_dir("tests/testthat", reporter = "summary")
      results_df <- data.frame(
        ファイル = vapply(res, function(x) x$file, ""),
        成功 = vapply(res, function(x) sum(x$passed), 0),
        失敗 = vapply(res, function(x) sum(x$failed), 0),
        警告 = vapply(res, function(x) sum(x$warning), 0),
        stringsAsFactors = FALSE
      )
      test_results(results_df)
      add_log_entry("Test", "Testが完了しました", "success")
    }, error = function(e) {
      add_log_entry("Test", paste("エラー:", e$message), "error")
    })
  })
  
  output$testTable <- renderDT({
    datatable(test_results(), options = list(pageLength = 10))
  })
  
  # ログ出力 ------------------------------------------------------------
  output$logOutput <- renderText({
    paste(log_data(), collapse = "\n")
  })
}

# 起動 ------------------------------------------------------------------
shinyApp(ui, server)
