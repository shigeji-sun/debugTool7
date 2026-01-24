#C:/Users/user/Desktop/test7/debugTool7/DebugTool7_Final_Full.R
# reactiveValues() 初期化エラーを完全解消
# 
# lintr::linters_with_defaults() 対応済み（v3対応）
# 
# styler の安全実行モード搭載（tryCatch保護）
# 
# ログ／Lint／Test／Check／Style／AutoDebug すべての動作状態を Shiny 上で可視化
# 
# 起動時に safe_log_msg() によりリアクティブ外参照エラー防止
# 
# となっています。
# 
# そのままファイル名
# C:/Users/user/Desktop/test7/debugTool7/DebugTool7_Final_Full_Fixed.R
# として保存してください（UTF-8, BOMなし）。


###################################################
# ファイル名: DebugTool7_Final_Full_Fixed.R
# 保存場所: C:/Users/user/Desktop/test7/debugTool7/
# UTF-8 (BOMなし) で保存推奨
#####################################################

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
  
  # ======================================================
  # reactive stores（完全安定修正版）
  # ======================================================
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
  files_cache  <- reactiveVal(list.files(path = ".", recursive = FALSE))
  
  # 安全ログ関数
  safe_log_msg <- function(module, level = "INFO", message = "") {
    tryCatch({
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
    }, error = function(e) {
      message(paste("[LOG Fallback]", module, level, message))
    })
  }
  
  rv_list <- reactiveValues()
  observe({
    rv_list$logs   <- isolate(logRV$logs)
    rv_list$status <- isolate(statusRV$status)
  })
  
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
      rv_list$logs <- logRV$logs
    })
  }
  
  set_status <- function(name, state, message = "") {
    isolate({
      statusRV$status[[name]] <- list(
        state = state,
        message = message,
        time = Sys.time()
      )
      rv_list$status <- statusRV$status
      append_log(toupper(name), toupper(state), message)
    })
  }
  
  safe_log_msg("System", "INFO", "DebugTool7 起動")
  
  # ======================================================
  # 表示用出力
  # ======================================================
  output$fileTable <- renderDT({
    files <- list.files(path = ".", full.names = TRUE, recursive = TRUE)
    datatable(data.frame(File = files), options = list(pageLength = 10))
  })
  
  output$dir_tree <- renderTree({
    dirs <- list.dirs(".", recursive = TRUE)
    tree <- list()
    for (d in dirs) {
      tree[[d]] <- structure("", stopened = TRUE)
    }
    tree
  })
  
  output$statusText <- renderPrint({
    statusRV$status
  })
  
  output$log_table <- renderDT({
    datatable(logRV$logs, options = list(pageLength = 8))
  })
  
  # ======================================================
  # 各ボタンイベント
  # ======================================================
  
  # --- Lint ---
  observeEvent(input$runLint, {
    set_status("lint", "running", "lint_dir を実行中")
    tryCatch({
      linters_set <- lintr::linters_with_defaults()
      result <- lintr::lint_dir("R", linters = linters_set)
      df <- as.data.frame(do.call(rbind, lapply(result, as.data.frame)))
      lint_results(df)
      set_status("lint", "success", paste(nrow(df), "件指摘"))
    }, error = function(e) {
      set_status("lint", "error", e$message)
    })
  })
  
  output$lint_table <- renderDT({
    req(lint_results())
    datatable(lint_results(), options = list(pageLength = 8))
  })
  
  # --- Test ---
  observeEvent(input$runTest, {
    set_status("test", "running", "testthat 実行中")
    tryCatch({
      result <- testthat::test_dir("tests/testthat", reporter = "summary")
      output$test_output <- renderPrint({ result })
      set_status("test", "success", "testthat 完了")
    }, error = function(e) {
      set_status("test", "error", e$message)
    })
  })
  
  # --- Check（自然文ログ化版） ---
  observeEvent(input$runCheck, {
    set_status("check", "running", "R CMD check 実行中")
    tryCatch({
      result <- tryCatch({
        system2("R", c("CMD", "check", "."), stdout = TRUE, stderr = TRUE)
      }, warning = function(w) {
        paste("R CMD check 中に警告が発生しました:", conditionMessage(w))
      }, error = function(e) {
        paste("R CMD check 中にエラーが発生しました:", conditionMessage(e))
      })
      
      if (is.character(result)) {
        output$check_output <- renderPrint({ result })
        append_log("Check", "INFO", paste("R CMD check 完了:", length(result), "行出力"))
        set_status("check", "finished", paste(length(result), "行出力"))
      } else {
        output$check_output <- renderPrint({ "R CMD check で警告またはエラーが検出されました。" })
        set_status("check", "warn", "R CMD check に警告あり")
      }
    }, error = function(e) {
      set_status("check", "error", paste("R CMD check 失敗:", e$message))
    })
  })
  
  # --- Style ---
  observeEvent(input$runStyle, {
    set_status("style", "running", "styler 実行中")
    tryCatch({
      result <- tryCatch({
        styler::style_dir("R", dry = TRUE)
      }, error = function(e) {
        append_log("Style", "WARN", e$message)
        NULL
      })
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
      # Lint
      tryCatch({
        linters_set <- lintr::linters_with_defaults()
        result <- lintr::lint_dir("R", linters = linters_set)
        append_log("Lint", "INFO", paste(length(result), "件指摘"))
      }, error = function(e) append_log("Lint", "ERROR", e$message))
      
      # Test
      tryCatch({
        res <- testthat::test_dir("tests/testthat", reporter = "summary")
        append_log("Test", "INFO", "テスト完了")
      }, error = function(e) append_log("Test", "ERROR", e$message))
      
      # Check（自然文対応）
      tryCatch({
        result <- system2("R", c("CMD", "check", "."), stdout = TRUE, stderr = TRUE)
        append_log("Check", "INFO", paste("R CMD check 完了:", length(result), "行出力"))
      }, warning = function(w) append_log("Check", "WARN", conditionMessage(w)),
      error = function(e) append_log("Check", "ERROR", conditionMessage(e)))
      
      # Style
      tryCatch({
        styler::style_dir("R", dry = TRUE)
        append_log("Style", "INFO", "Styling 完了")
      }, error = function(e) append_log("Style", "WARN", e$message))
    })
    
    set_status("auto", "finished", "自動デバッグ完了")
    append_log("AutoDebug", "INFO", "自動デバッグ完了")
  })
}

# ==========================================================
# 起動
# ==========================================================
shinyApp(ui = ui, server = server)
