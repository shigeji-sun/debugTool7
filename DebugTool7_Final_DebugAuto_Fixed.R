#C:/Users/user/Desktop/test7/debugTool7/DebugTool7_Final_DebugAuto_Fixed.R
# RStudioで以下を実行：
# setwd("C:/Users/user/Desktop/test7/debugTool7")
# library(shiny)
# runApp("DebugTool7_Final_DebugAuto_Fixed.R")


# ============================================================
# DebugTool7_Final_DebugAuto_Fixed.R
# 2026-01-22 最終安定版（lintr v3.x対応）
# ============================================================
#install.packages("shinycssloaders")
# ---- 必要パッケージ ----
library(shiny)
library(shinyjs)
library(shinyWidgets)
library(shinythemes)
library(DT)
library(shinycssloaders)  # ★ これを追加
library(lintr)
library(testthat)
library(styler)
library(lubridate)
library(dplyr)
library(plotly)

# ---- 作業ディレクトリ設定 ----
setwd("C:/Users/user/Desktop/test7/debugTool7")

# ---- ログ出力ユーティリティ ----
log_msg <- function(type, msg) {
  cat(sprintf("[%s] %s | %s\n", format(Sys.time(), "%Y-%m-%d %H:%M:%S"), type, msg))
}

# ---- ステータス管理用 ----
statusRV <- reactiveValues(
  lint = "idle",
  test = "idle",
  check = "idle",
  style = "idle",
  auto = "idle"
)

updateStatus <- function(target, state, msg = "") {
  isolate({
    statusRV[[target]] <- state
    log_msg(toupper(target), paste(state, "|", msg))
  })
}

# ---- lint 実行関数 ----
run_lint <- function(path = "R", custom_list = NULL) {
  updateStatus("lint", "running", "lint_dir を実行中")
  log_msg("Lint", "INFO | 開始: lintr::lint_dir()")
  
  linters_set <- NULL
  try({
    if (is.null(custom_list)) {
      linters_set <- tryCatch(
        lintr::linters_with_defaults(),
        error = function(e) lintr::linters_with_defaults()
      )
    } else {
      linters_set <- utils::modifyList(
        lintr::linters_with_defaults(),
        custom_list
      )
    }
    
    result <- lintr::lint_dir(path, linters = linters_set)
    log_msg("Lint", paste("完了 |", length(result), "件指摘"))
    updateStatus("lint", "success", paste(length(result), "件指摘"))
    return(result)
  }, silent = TRUE)
}

# ---- test 実行関数 ----
run_test <- function() {
  updateStatus("test", "running", "testthat を実行中")
  log_msg("Test", "INFO | 開始: testthat::test_dir('tests/testthat')")
  tryCatch({
    out <- capture.output(testthat::test_dir("tests/testthat"))
    updateStatus("test", "success", paste(length(out), "行出力"))
    log_msg("Test", "INFO | 完了")
    return(out)
  }, error = function(e) {
    updateStatus("test", "error", e$message)
    log_msg("Test", paste("ERROR |", e$message))
    NULL
  })
}

# ---- check 実行関数 ----
run_check <- function() {
  updateStatus("check", "running", "R CMD check を実行中")
  log_msg("Check", "INFO | 開始: R CMD check . (system2)")
  tryCatch({
    out <- system2("R", c("CMD", "check", "."), stdout = TRUE, stderr = TRUE)
    updateStatus("check", "finished", paste(length(out), "行出力"))
    log_msg("Check", "INFO | 完了")
    return(out)
  }, error = function(e) {
    updateStatus("check", "error", e$message)
    log_msg("Check", paste("ERROR |", e$message))
    NULL
  })
}

# ---- style 実行関数 ----
run_style <- function() {
  updateStatus("style", "running", "styler::style_dir を実行中")
  log_msg("Style", "INFO | 開始: styler::style_dir('R')")
  tryCatch({
    result <- styler::style_dir("R", dry = TRUE)
    updateStatus("style", "success", "styling 完了")
    log_msg("Style", "INFO | 完了")
    return(result)
  }, error = function(e) {
    updateStatus("style", "error", paste("Styler解析エラー:", e$message))
    log_msg("Style", paste("WARN | Styler解析エラー:", e$message))
    NULL
  })
}


# ---- 自動実行関数 ----
run_auto_debug <- function() {
  updateStatus("auto", "running", "自動デバッグ 実行中")
  log_msg("AutoDebug", "INFO | 自動デバッグ開始")
  
  lint_result <- run_lint()
  test_result <- run_test()
  check_result <- run_check()
  style_result <- run_style()
  
  updateStatus("auto", "finished", "自動デバッグ完了")
  log_msg("AutoDebug", "INFO | 自動デバッグ完了")
  list(
    lint = lint_result,
    test = test_result,
    check = check_result,
    style = style_result
  )
}

# ---- UI ----
ui <- fluidPage(
  theme = shinytheme("flatly"),
  useShinyjs(),
  titlePanel("DebugTool7 Final DebugAuto Fixed (lintr v3対応)"),
  tabsetPanel(
    id = "tabs",
    tabPanel("Lint結果", withSpinner(DTOutput("lint_table"))),
    tabPanel("Test結果", verbatimTextOutput("test_output")),
    tabPanel("Check結果", verbatimTextOutput("check_output")),
    tabPanel("Style結果", verbatimTextOutput("style_output")),
    tabPanel("デバッグ結果", verbatimTextOutput("auto_output"))
  ),
  hr(),
  fluidRow(
    column(2, actionButton("lint_btn", "Lint 実行", class = "btn-primary")),
    column(2, actionButton("test_btn", "Test 実行", class = "btn-success")),
    column(2, actionButton("check_btn", "Check 実行", class = "btn-warning")),
    column(2, actionButton("style_btn", "Style 実行", class = "btn-info")),
    column(2, actionButton("auto_btn", "自動デバッグ", class = "btn-danger"))
  )
)

# ---- サーバ ----
server <- function(input, output, session) {
  lint_data <- reactiveVal(NULL)
  test_data <- reactiveVal(NULL)
  check_data <- reactiveVal(NULL)
  style_data <- reactiveVal(NULL)
  auto_data <- reactiveVal(NULL)
  
  # ---- Lint ----
  observeEvent(input$lint_btn, {
    updateStatus("lint", "running", "手動Lint開始")
    lint_data(run_lint())
  })
  
  output$lint_table <- renderDT({
    req(lint_data())
    as.data.frame(lint_data())
  })
  
  # ---- Test ----
  observeEvent(input$test_btn, {
    test_data(run_test())
  })
  output$test_output <- renderText({
    paste(test_data(), collapse = "\n")
  })
  
  # ---- Check ----
  observeEvent(input$check_btn, {
    check_data(run_check())
  })
  output$check_output <- renderText({
    paste(check_data(), collapse = "\n")
  })
  
  # ---- Style ----
  observeEvent(input$style_btn, {
    style_data(run_style())
  })
  output$style_output <- renderText({
    paste(capture.output(print(style_data())), collapse = "\n")
  })
  
  # ---- AutoDebug ----
  observeEvent(input$auto_btn, {
    updateStatus("auto", "running", "自動デバッグ実行中")
    auto_data(run_auto_debug())
  })
  output$auto_output <- renderText({
    paste(capture.output(str(auto_data())), collapse = "\n")
  })
  
  # ---- 初期状態設定 ----
  observe({
    updateStatus("lint", "idle", "")
    updateStatus("test", "idle", "")
    updateStatus("check", "idle", "")
    updateStatus("style", "idle", "")
    updateStatus("auto", "idle", "")
  })
}

# ---- 実行 ----
log_msg("System", "INFO | DebugTool7 起動")
shinyApp(ui = ui, server = server)
