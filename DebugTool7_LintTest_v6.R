#C:/Users/user/Desktop/test7/debugTool7/DebugTool7_LintTest_v6.R
#実行コード
# setwd("C:/Users/user/Desktop/test7/debugTool7")
# source("DebugTool7_LintTest_v6.R")

# =============================================================
# DebugTool7 Lint/Test 統合正式版（DESCRIPTION 対応・安定構成）
# =============================================================
cat("\n=== DebugTool7 総合Lint/Test 起動 ===\n")

suppressPackageStartupMessages({
  library(shiny)
  library(DT)
  library(lintr)
  library(devtools)
})

project_root <- "C:/Users/user/Desktop/test7/debugTool7"

# --- ログ出力関数 ---
add_log <- function(task, status, message) {
  cat(sprintf("[LOG] %s | %s | %s\n", task, status, message))
}

# --- Lint 実行関数 ---
run_lint <- function() {
  tryCatch({
    res <- lintr::lint_dir(project_root, linters = lintr::default_linters)
    if (length(res) == 0) {
      data.frame(ファイル = "全ファイル", 行 = "", 内容 = "Lintエラーなし", ステータス = "✅ OK")
    } else {
      data.frame(
        ファイル = vapply(res, function(x) basename(x$filename), ""),
        行 = vapply(res, function(x) x$line_number, ""),
        内容 = vapply(res, function(x) x$message, ""),
        ステータス = "⚠ Lint警告",
        stringsAsFactors = FALSE
      )
    }
  }, error = function(e) {
    data.frame(ファイル = NA, 行 = NA, 内容 = e$message, ステータス = "❌ エラー")
  })
}

# --- Test 実行関数 ---
run_test <- function() {
  tryCatch({
    res <- devtools::test(project_root, stop_on_failure = FALSE)
    if (!is.null(res$results)) {
      data.frame(
        ファイル = res$results$file,
        テスト名 = res$results$test,
        結果 = ifelse(res$results$failed == 0, "✅ OK", "❌ NG"),
        stringsAsFactors = FALSE
      )
    } else {
      data.frame(ファイル = NA, テスト名 = NA, 結果 = "No tests found.")
    }
  }, error = function(e) {
    data.frame(ファイル = NA, テスト名 = NA, 結果 = e$message)
  })
}

# --- UI定義 ---
ui <- fluidPage(
  titlePanel("DebugTool7 : Lint / Test 統合ビュー（正式版）"),
  tabsetPanel(
    tabPanel("Lint結果",
             actionButton("run_lint", "Lint 実行", class = "btn-primary"),
             br(), DTOutput("lintTable")),
    tabPanel("Test結果",
             actionButton("run_test", "Test 実行", class = "btn-success"),
             br(), DTOutput("testTable"))
  )
)

# --- server定義 ---
server <- function(input, output, session) {
  lint_data <- reactiveVal(data.frame())
  test_data <- reactiveVal(data.frame())
  
  observeEvent(input$run_lint, {
    add_log("Lint", "⌛ 実行中", "Lintを開始します")
    res <- run_lint()
    lint_data(res)
    add_log("Lint", "✅ 完了", "Lintが完了しました")
  })
  
  observeEvent(input$run_test, {
    add_log("Test", "⌛ 実行中", "Testを開始します")
    res <- run_test()
    test_data(res)
    add_log("Test", "✅ 完了", "Testが完了しました")
  })
  
  output$lintTable <- renderDT({datatable(lint_data(), options = list(pageLength = 10))})
  output$testTable <- renderDT({datatable(test_data(), options = list(pageLength = 10))})
}

# --- 起動 ---
cat("[INFO] Shiny アプリ起動準備完了\n")
app <- shinyApp(ui, server)
shiny::runApp(app, host = "127.0.0.1", port = 8890, launch.browser = TRUE)
