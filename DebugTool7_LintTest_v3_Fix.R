#C:/Users/user/Desktop/test7/debugTool7/DebugTool7_LintTest_v3_Fix.R
# コマンドで実行
source("C:/Users/user/Desktop/test7/debugTool7/DebugTool7_LintTest_v3_Fix.R")

# DebugTool7_LintTest_v3_Fix.R
# ===============================================================
# 階層別 Lint/Test 結果可視化版（lintr 3.3.0-1対応・耐性強化）
# ===============================================================

suppressPackageStartupMessages({
  library(shiny)
  library(shinydashboard)
  library(shinyWidgets)
  library(shinyTree)
  library(DT)
  library(lintr)
  library(devtools)
})
trace_log

project_root <- "C:/Users/user/Desktop/test7/debugTool7"

# --- ログ ---
add_log <- function(task, status, message) {
  cat(sprintf("[LOG] %s | %s | %s\n", task, status, message))
}

# --- UI ---
ui <- fluidPage(
  titlePanel("DebugTool7 : Lint/Test 階層別結果表示（Fix版）"),
  tabsetPanel(
    type = "tabs",
    tabPanel("ファイル一覧", DTOutput("fileTable")),
    tabPanel("ディレクトリツリー", shinyTree("tree")),
    tabPanel("Rスクリプト Lint",
             actionBttn("run_lint_r", "R/ フォルダLint", style="gradient", color="success"),
             DTOutput("lintR")),
    tabPanel("テスト Lint",
             actionBttn("run_lint_tests", "tests/ フォルダLint", style="gradient", color="success"),
             DTOutput("lintTests")),
    tabPanel("Shiny Lint",
             actionBttn("run_lint_shiny", "inst/shiny/ Lint", style="gradient", color="success"),
             DTOutput("lintShiny")),
    tabPanel("総合 Test 結果",
             actionBttn("run_test", "Test 実行", style="gradient", color="warning"),
             DTOutput("testResult")),
    tabPanel("デバッグログ", DTOutput("debugLogTable"))
  )
)

# --- SERVER ---
server <- function(input, output, session) {
  
  # --- ファイル一覧とツリー ---
  output$fileTable <- renderDT({
    datatable(data.frame(
      ファイル名 = basename(list.files(project_root, recursive=TRUE, pattern="\\.R$")),
      パス = list.files(project_root, recursive=TRUE, pattern="\\.R$", full.names=TRUE),
      stringsAsFactors=FALSE))
  })
  output$tree <- renderTree({ list("DebugTool7" = list.files(project_root)) })
  
  # --- ログ管理 ---
  log_data <- reactiveVal(data.frame(
    時刻=character(),タスク=character(),ステータス=character(),メッセージ=character(),
    stringsAsFactors=FALSE))
  add_log_entry <- function(task, status, message) {
    df <- log_data()
    df <- rbind(df, data.frame(
      時刻=format(Sys.time(), "%H:%M:%S"),
      タスク=task,ステータス=status,メッセージ=message,
      stringsAsFactors=FALSE))
    log_data(df)
    add_log(task, status, message)
  }
  output$debugLogTable <- renderDT({
    datatable(log_data(), options=list(pageLength=5))
  })
  
  # --- 共通Lint関数 ---
  run_lint_dir <- function(subdir) {
    dir_path <- file.path(project_root, subdir)
    tryCatch({
      lintr::lint_dir(path=dir_path, linters=lintr::with_defaults(), cache=FALSE)
    }, error=function(e) {
      add_log_entry(paste0("Lint(", subdir, ")"), "❌ エラー", e$message)
      return(list())
    })
  }
  
  # --- Lint結果保持 ---
  lintR <- reactiveVal(data.frame())
  lintTests <- reactiveVal(data.frame())
  lintShiny <- reactiveVal(data.frame())
  
  # --- 各Lintイベント ---
  observeEvent(input$run_lint_r, {
    add_log_entry("Lint(R/)", "⌛ 実行中", "RフォルダのLint開始")
    lint_list <- run_lint_dir("R")
    if (length(lint_list) == 0) {
      df <- data.frame(メッセージ="Lint 実行結果なし（lintrが結果を返さず）", stringsAsFactors=FALSE)
    } else {
      df <- data.frame(
        ファイル=sapply(lint_list, `[[`, "filename"),
        行=sapply(lint_list, `[[`, "line_number"),
        列=sapply(lint_list, `[[`, "column_number"),
        メッセージ=sapply(lint_list, `[[`, "message"),
        種類=sapply(lint_list, `[[`, "type"), stringsAsFactors=FALSE)
    }
    lintR(df)
    add_log_entry("Lint(R/)", "✅ 成功", "完了")
  })
  
  observeEvent(input$run_lint_tests, {
    add_log_entry("Lint(tests/)", "⌛ 実行中", "testsフォルダのLint開始")
    lint_list <- run_lint_dir("tests")
    if (length(lint_list) == 0) {
      df <- data.frame(メッセージ="Lint 実行結果なし", stringsAsFactors=FALSE)
    } else {
      df <- data.frame(
        ファイル=sapply(lint_list, `[[`, "filename"),
        行=sapply(lint_list, `[[`, "line_number"),
        列=sapply(lint_list, `[[`, "column_number"),
        メッセージ=sapply(lint_list, `[[`, "message"),
        種類=sapply(lint_list, `[[`, "type"), stringsAsFactors=FALSE)
    }
    lintTests(df)
    add_log_entry("Lint(tests/)", "✅ 成功", "完了")
  })
  
  observeEvent(input$run_lint_shiny, {
    add_log_entry("Lint(inst/shiny/)", "⌛ 実行中", "ShinyフォルダのLint開始")
    lint_list <- run_lint_dir("inst/shiny")
    if (length(lint_list) == 0) {
      df <- data.frame(メッセージ="Lint 実行結果なし", stringsAsFactors=FALSE)
    } else {
      df <- data.frame(
        ファイル=sapply(lint_list, `[[`, "filename"),
        行=sapply(lint_list, `[[`, "line_number"),
        列=sapply(lint_list, `[[`, "column_number"),
        メッセージ=sapply(lint_list, `[[`, "message"),
        種類=sapply(lint_list, `[[`, "type"), stringsAsFactors=FALSE)
    }
    lintShiny(df)
    add_log_entry("Lint(inst/shiny/)", "✅ 成功", "完了")
  })
  
  # --- Lint結果描画 ---
  safeRenderDT <- function(df, color_col=NULL, color_map=NULL) {
    if (nrow(df) == 0) {
      return(datatable(data.frame(メッセージ="結果なし"), options=list(pageLength=5)))
    }
    if (!is.null(color_col) && color_col %in% names(df)) {
      datatable(df, options=list(pageLength=10, scrollX=TRUE)) %>%
        formatStyle(color_col, target="row", backgroundColor=styleEqual(names(color_map), unname(color_map)))
    } else {
      datatable(df, options=list(pageLength=10, scrollX=TRUE))
    }
  }
  
  output$lintR <- renderDT({
    safeRenderDT(lintR(), "種類", c(error="#FFCCCC", warning="#FFF5CC", style="#CCFFCC", message="#CCE5FF"))
  })
  output$lintTests <- renderDT({
    safeRenderDT(lintTests(), "種類", c(error="#FFCCCC", warning="#FFF5CC", style="#CCFFCC", message="#CCE5FF"))
  })
  output$lintShiny <- renderDT({
    safeRenderDT(lintShiny(), "種類", c(error="#FFCCCC", warning="#FFF5CC", style="#CCFFCC", message="#CCE5FF"))
  })
  
  # --- Test処理 ---
  test_data <- reactiveVal(data.frame())
  observeEvent(input$run_test, {
    add_log_entry("Test", "⌛ 実行中", "devtools::test開始")
    test_out <- tryCatch({
      test_res <- devtools::test(project_root)
      data.frame(
        ファイル=sapply(test_res, function(x) x$context),
        テスト名=sapply(test_res, function(x) x$test),
        結果=sapply(test_res, function(x) ifelse(x$passed,"成功","失敗")),
        メッセージ=sapply(test_res, function(x) ifelse(x$passed,"",x$message)),
        stringsAsFactors=FALSE)
    }, error=function(e){
      data.frame(ファイル=NA,テスト名=NA,結果="エラー",メッセージ=e$message,stringsAsFactors=FALSE)
    })
    test_data(test_out)
    add_log_entry("Test", "✅ 成功", "Test 完了")
  })
  output$testResult <- renderDT({
    safeRenderDT(test_data(), "結果", c(成功="#CCFFCC", 失敗="#FFCCCC", エラー="#FFE5CC"))
  })
}

# --- 起動 ---
cat("[INFO] Shiny アプリ起動準備完了\n")
app <- shinyApp(ui=ui, server=server)
shiny::runApp(app, launch.browser=TRUE, host="127.0.0.1", port=8890)
cat("[INFO] 起動完了\n")
