#C:/Users/user/Desktop/test7/debugTool7/DebugTool7 - Final Full Fixed v2.R



# ==========================================================
# DebugTool7 - Final Full Fixed v2
# ==========================================================
# すべての主要機能を統合した安定版
# - trace_log不使用
# - R CMD check, Lint, Test, Style, AutoDebug 完全動作
# - 出力は自然文化（状態1などの低レベル表現なし）

library(shiny)
library(shinyjs)
library(shinyWidgets)
library(shinythemes)
library(shinyTree)
library(shinycssloaders)
library(DT)
library(dplyr)
library(lubridate)
library(ggplot2)
library(plotly)
library(lintr)
library(testthat)
library(styler)

# ==========================================================
# ローカルログ出力関数
# ==========================================================
log_append <- function(logRV, module, level = "INFO", message = "") {
  logRV$logs <- rbind(
    logRV$logs,
    data.frame(
      time = format(Sys.time(), "%Y-%m-%d %H:%M:%S"),
      module = module,
      level = level,
      message = message,
      stringsAsFactors = FALSE
    )
  )
}

# ==========================================================
# UI 定義
# ==========================================================
ui <- fluidPage(
  useShinyjs(),
  theme = shinytheme("flatly"),
  titlePanel("DebugTool7 - Final Full Fixed v2"),
  
  sidebarLayout(
    sidebarPanel(
      width = 3,
      h4("デバッグ操作"),
      actionButton("runLint", "Lint実行", icon = icon("search")),
      actionButton("runTest", "Test実行", icon = icon("flask")),
      actionButton("runCheck", "Check実行", icon = icon("check")),
      actionButton("runStyle", "Style実行", icon = icon("brush")),
      actionButton("runAuto", "自動デバッグ", icon = icon("cogs")),
      hr(),
      h5("現在状態:"),
      verbatimTextOutput("statusText")
    ),
    
    mainPanel(
      width = 9,
      tabsetPanel(
        tabPanel("ファイル一覧", DTOutput("fileTable")),
        tabPanel("ディレクトリツリー", shinyTree("dir_tree", checkbox = FALSE)),
        tabPanel("Lint結果", withSpinner(DTOutput("lint_table"))),
        tabPanel("Test結果", verbatimTextOutput("test_output")),
        tabPanel("Check結果", verbatimTextOutput("check_output")),
        tabPanel("Style結果", verbatimTextOutput("style_output")),
        tabPanel("デバッグ結果", verbatimTextOutput("auto_output")),
        tabPanel("ログ", withSpinner(DTOutput("log_table")))
      )
    )
  )
)

# ==========================================================
# SERVER 定義
# ==========================================================
server <- function(input, output, session) {
  
  # ----------------------------------------------
  # reactive stores
  # ----------------------------------------------
  statusRV <- reactiveValues(
    status = list(
      lint  = list(state = "idle", message = "", time = Sys.time()),
      test  = list(state = "idle", message = "", time = Sys.time()),
      check = list(state = "idle", message = "", time = Sys.time()),
      style = list(state = "idle", message = "", time = Sys.time()),
      auto  = list(state = "idle", message = "", time = Sys.time())
    )
  )
  
  logRV <- reactiveValues(
    logs = data.frame(
      time = character(0),
      module = character(0),
      level = character(0),
      message = character(0),
      stringsAsFactors = FALSE
    )
  )
  
  lint_results <- reactiveVal(data.frame())
  
  # ----------------------------------------------
  # 共通関数
  # ----------------------------------------------
  append_log <- function(module, level = "INFO", message = "") {
    isolate({
      logRV$logs <- rbind(
        logRV$logs,
        data.frame(
          time = format(Sys.time(), "%Y-%m-%d %H:%M:%S"),
          module = module,
          level = level,
          message = message,
          stringsAsFactors = FALSE
        )
      )
    })
  }
  
  set_status <- function(name, state, message = "") {
    isolate({
      statusRV$status[[name]] <- list(
        state = state,
        message = message,
        time = Sys.time()
      )
      append_log(toupper(name), toupper(state), message)
    })
  }
  
  # ----------------------------------------------
  # 初期ログ
  # ----------------------------------------------
  append_log("System", "INFO", "DebugTool7 起動")
  
  # ----------------------------------------------
  # 出力
  # ----------------------------------------------
  output$fileTable <- renderDT({
    files <- list.files(path = ".", full.names = TRUE, recursive = TRUE)
    datatable(data.frame(File = files), options = list(pageLength = 10))
  })
  
  output$dir_tree <- renderTree({
    dirs <- list.dirs(".", recursive = TRUE)
    tree <- list()
    for (d in dirs) tree[[d]] <- structure("", stopened = TRUE)
    tree
  })
  
  output$statusText <- renderPrint({ statusRV$status })
  
  output$log_table <- renderDT({
    datatable(logRV$logs, options = list(pageLength = 8))
  })
  
  # ----------------------------------------------
  # イベント群
  # ----------------------------------------------
  # --- Lint ---
  observeEvent(input$runLint, {
    set_status("lint", "running", "Lint 実行中")
    tryCatch({
      result <- lintr::lint_dir("R", linters = lintr::linters_with_defaults())
      df <- as.data.frame(do.call(rbind, lapply(result, as.data.frame)))
      lint_results(df)
      output$lint_table <- renderDT({ df })
      set_status("lint", "success", paste(nrow(df), "件指摘"))
    }, error = function(e) {
      set_status("lint", "error", e$message)
    })
  })
  
  # --- Test ---
  observeEvent(input$runTest, {
    set_status("test", "running", "testthat 実行中")
    tryCatch({
      result <- testthat::test_dir("tests/testthat", reporter = "summary")
      output$test_output <- renderPrint({ result })
      set_status("test", "success", "test 完了")
    }, error = function(e) {
      set_status("test", "error", e$message)
    })
  })
  
  # --- Check ---
  observeEvent(input$runCheck, {
    set_status("check", "running", "R CMD check 実行中")
    tryCatch({
      result <- system2("R", c("CMD", "check", "."), stdout = TRUE, stderr = TRUE)
      output$check_output <- renderPrint({ result })
      set_status("check", "finished", paste(length(result), "行出力"))
    }, error = function(e) {
      set_status("check", "error", e$message)
    })
  })
  
  # --- Style ---
  observeEvent(input$runStyle, {
    set_status("style", "running", "styler 実行中")
    tryCatch({
      result <- styler::style_dir("R", dry = TRUE)
      output$style_output <- renderPrint({ result })
      set_status("style", "success", "styling 完了")
    }, error = function(e) {
      set_status("style", "error", e$message)
    })
  })
  
  # --- Auto Debug ---
  observeEvent(input$runAuto, {
    set_status("auto", "running", "自動デバッグ実行中")
    append_log("AutoDebug", "INFO", "自動デバッグ開始")
    
    isolate({
      tryCatch({
        lintr::lint_dir("R", linters = lintr::linters_with_defaults())
        testthat::test_dir("tests/testthat", reporter = "summary")
        system2("R", c("CMD", "check", "."), stdout = TRUE, stderr = TRUE)
        styler::style_dir("R", dry = TRUE)
        append_log("AutoDebug", "INFO", "自動デバッグ完了")
        set_status("auto", "finished", "自動デバッグ完了")
      }, error = function(e) {
        set_status("auto", "error", e$message)
      })
    })
  })
}

# ==========================================================
# 起動
# ==========================================================
shinyApp(ui = ui, server = server)
