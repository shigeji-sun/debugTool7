#C:/Users/user/Desktop/test7/debugTool7/DebugTool7_Full8Tabs_Final.R

# 実行：
# shiny::runApp("DebugTool7_Full8Tabs_Final.R")


# ============================================================
# DebugTool7_Full8Tabs_Final.R
# 保存場所: C:/Users/user/Desktop/test7/debugTool7/
# ============================================================
# ※ UTF-8 (BOMなし) で保存してください

library(shiny)
library(shinyjs)
library(shinyWidgets)
library(DT)
library(dplyr)
library(lubridate)
library(lintr)
library(testthat)
library(devtools)
library(styler)

# ------------------------------------------------------------
# 共通ログ機能
# ------------------------------------------------------------
log_data <- reactiveVal(data.frame(
  時刻 = character(), 処理 = character(), 状態 = character(),
  詳細 = character(), stringsAsFactors = FALSE
))

add_log <- function(process, status, detail = "") {
  logs <- log_data()
  new_row <- data.frame(
    時刻 = format(Sys.time(), "%Y-%m-%d %H:%M:%S"),
    処理 = process, 状態 = status, 詳細 = detail
  )
  log_data(rbind(tail(logs, 999), new_row))
}

# ------------------------------------------------------------
# UI
# ------------------------------------------------------------
ui <- fluidPage(
  theme = shinytheme("flatly"),
  useShinyjs(),
  titlePanel("DebugTool7 - Final 8 Tabs 統合版"),
  sidebarLayout(
    sidebarPanel(
      width = 3,
      h4("操作パネル"),
      actionButton("btn_refresh", "ファイル一覧更新", icon = icon("sync")),
      hr(),
      actionButton("btn_lint", "Lint実行", icon = icon("search")),
      actionButton("btn_test", "Test実行", icon = icon("flask")),
      actionButton("btn_check", "Check実行", icon = icon("clipboard-check")),
      actionButton("btn_style", "Style整形", icon = icon("paint-brush")),
      hr(),
      progressBar("progress_global", value = 0, total = 100, display_pct = TRUE),
      hr(),
      h5("ログ（最新10件）"),
      verbatimTextOutput("log_tail", placeholder = TRUE)
    ),
    mainPanel(
      width = 9,
      tabsetPanel(id = "mainTabs",
                  tabPanel("ファイル一覧", DTOutput("file_table")),
                  tabPanel("ディレクトリツリー", verbatimTextOutput("dir_tree")),
                  tabPanel("Lint結果", DTOutput("lint_table")),
                  tabPanel("Test結果", verbatimTextOutput("test_result")),
                  tabPanel("Check結果", verbatimTextOutput("check_result")),
                  tabPanel("Style結果", verbatimTextOutput("style_result")),
                  tabPanel("進捗状況", verbatimTextOutput("progress_detail")),
                  tabPanel("デバッグログ", DTOutput("log_table"))
      )
    )
  )
)

# ------------------------------------------------------------
# SERVER
# ------------------------------------------------------------
server <- function(input, output, session) {
  progress_global <- reactiveVal(0)
  
  observe({
    inc <- progress_global()
    updateProgressBar(session, "progress_global", value = inc, total = 100)
  })
  
  # ファイル一覧更新
  observeEvent(input$btn_refresh, {
    add_log("Files", "実行", "ファイル一覧を更新中")
    files <- list.files(".", recursive = TRUE)
    output$file_table <- renderDT({
      datatable(data.frame(ファイル = files), options = list(pageLength = 12))
    })
    output$dir_tree <- renderPrint({ list.files(".", recursive = TRUE) })
    add_log("Files", "完了", paste(length(files), "件のファイルを検出"))
  })
  
  # Lint実行
  observeEvent(input$btn_lint, {
    add_log("Lint", "実行", "R/配下をチェック開始")
    tryCatch({
      lints <- lintr::lint_dir("R")
      if (length(lints) == 0) {
        output$lint_table <- renderDT(data.frame(結果 = "Lintエラーなし"))
        add_log("Lint", "完了", "問題なし")
      } else {
        lint_df <- data.frame(
          ファイル = vapply(lints, function(x) x$filename, ""),
          行 = vapply(lints, function(x) x$line_number, 0),
          メッセージ = vapply(lints, function(x) x$message, ""),
          種類 = vapply(lints, function(x) x$type, "")
        )
        output$lint_table <- renderDT(lint_df)
        add_log("Lint", "完了", paste(nrow(lint_df), "件のLint指摘"))
      }
      progress_global(25)
    }, error = function(e) add_log("Lint", "エラー", e$message))
  })
  
  # Test実行
  observeEvent(input$btn_test, {
    add_log("Test", "実行", "tests配下を実行中")
    tryCatch({
      res <- testthat::test_dir("tests", reporter = "summary")
      output$test_result <- renderPrint(res)
      add_log("Test", "完了", "Test完了")
      progress_global(50)
    }, error = function(e) add_log("Test", "エラー", e$message))
  })
  
  # Check実行
  observeEvent(input$btn_check, {
    add_log("Check", "実行", "構造検証中")
    tryCatch({
      res <- devtools::check(".", quiet = TRUE)
      output$check_result <- renderPrint({ res })
      add_log("Check", "完了", "devtools::check終了")
      progress_global(75)
    }, error = function(e) add_log("Check", "エラー", e$message))
  })
  
  # Style整形
  observeEvent(input$btn_style, {
    add_log("Style", "実行", "R/配下コードを整形中")
    tryCatch({
      res <- styler::style_dir("R")
      output$style_result <- renderPrint({ res })
      add_log("Style", "完了", "整形完了")
      progress_global(100)
    }, error = function(e) add_log("Style", "エラー", e$message))
  })
  
  # 進捗・ログ出力
  output$log_tail <- renderPrint({
    tail(log_data(), 10)
  })
  
  output$log_table <- renderDT({
    datatable(log_data(), options = list(pageLength = 10))
  })
  
  output$progress_detail <- renderPrint({
    paste("進捗率:", progress_global(), "%")
  })
}

# ------------------------------------------------------------
# 起動
# ------------------------------------------------------------
shinyApp(ui, server)
