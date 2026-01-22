#C:/Users/user/Desktop/test7/debugTool7/DebugTool7_Final_DebugAuto.R



# 全コード（上書き可）
# ステータスバー＋プログレスバー付き
# 8タブ構成維持
# lintrルール動的選択機能付き
# 各処理の実行完了を一目で把握可能

# 各工程に「実行中／完了／エラー」ステータスを明示
# 全体の進行率が上部バーでリアルタイム表示
# 完了時には通知ポップアップ＋ログ記録
# 各タブは独立して確認可能

# ===============================================================
# DebugTool7_Final_DebugAuto.R
# 完全統合版：Lint / Test / Check / Style / 自動デバッグ
# 進捗・状態が一目でわかるステータス／プログレス付き
# ===============================================================

library(shiny)
library(shinyjs)
library(shinyWidgets)
library(shinythemes)
library(shinycssloaders)
library(shinyTree)
library(DT)
library(dplyr)
library(lubridate)
library(ggplot2)
library(plotly)
library(lintr)
library(testthat)
library(styler)

# ===============================================================
# 共通ログ関数
# ===============================================================
add_log <- function(type, msg) {
  ts <- format(Sys.time(), "%Y-%m-%d %H:%M:%S")
  line <- paste0("[", ts, "] ", type, " | ", msg)
  cat(line, "\n")
  log_path <- "DebugTool7_RunLog.txt"
  write(line, file = log_path, append = TRUE)
}

# ===============================================================
# ステータス更新関数
# ===============================================================
updateStatus <- function(output, id, state, msg = "") {
  color <- switch(state,
                  "idle" = "gray",
                  "running" = "orange",
                  "success" = "green",
                  "error" = "red",
                  "black"
  )
  time <- format(Sys.time(), "%H:%M:%S")
  output[[paste0("status_", id)]] <- renderUI({
    tags$div(style = paste0("color:", color, "; font-weight:bold;"),
             paste0("[", time, "] ", msg)
    )
  })
}

# ===============================================================
# UIセクション
# ===============================================================
ui <- fluidPage(
  theme = shinytheme("flatly"),
  useShinyjs(),
  titlePanel("DebugTool7 Final Debug Auto"),
  
  sidebarLayout(
    sidebarPanel(
      width = 3,
      h4("操作パネル"),
      actionButton("autoDebug", "自動デバッグ", icon = icon("cogs"), class = "btn-primary"),
      tags$hr(),
      h4("個別実行"),
      actionButton("runLint", "Lint実行", icon = icon("code")),
      actionButton("runTest", "Test実行", icon = icon("vial")),
      actionButton("runCheck", "Check実行", icon = icon("clipboard-check")),
      actionButton("runStyle", "Style実行", icon = icon("paint-brush")),
      tags$hr(),
      h4("Lint設定（検査強度）"),
      selectInput("lint_level", "検査モード", choices = c("標準", "厳格", "軽微", "カスタム")),
      conditionalPanel(
        "input.lint_level == 'カスタム'",
        numericInput("max_length", "1行の最大文字数", 100, min = 40, max = 200, step = 5),
        checkboxGroupInput("enabled_linters", "有効にするLinter:", 
                           choices = c("assignment_linter", "line_length_linter", 
                                       "object_name_linter", "trailing_whitespace_linter", 
                                       "spaces_left_parentheses_linter"),
                           selected = c("assignment_linter", "line_length_linter"))
      )
    ),
    
    mainPanel(
      width = 9,
      uiOutput("progressBar"),
      tabsetPanel(
        tabPanel("ファイル一覧", uiOutput("status_files"), withSpinner(DTOutput("fileTable"), type = 6)),
        tabPanel("ディレクトリツリー", uiOutput("status_tree"), withSpinner(shinyTree("dirTree", checkbox = FALSE), type = 6)),
        tabPanel("Lint結果", uiOutput("status_lint"), withSpinner(uiOutput("lintFrame"), type = 6)),
        tabPanel("Test結果", uiOutput("status_test"), withSpinner(uiOutput("testFrame"), type = 6)),
        tabPanel("Check結果", uiOutput("status_check"), withSpinner(uiOutput("checkFrame"), type = 6)),
        tabPanel("Style結果", uiOutput("status_style"), withSpinner(uiOutput("styleFrame"), type = 6)),
        tabPanel("進捗／ログ", withSpinner(verbatimTextOutput("logOutput"), type = 6)),
        tabPanel("デバッグ結果", uiOutput("status_autoDebug"), withSpinner(uiOutput("debugSummaryFrame"), type = 6))
      )
    )
  )
)

# ===============================================================
# SERVERセクション
# ===============================================================
server <- function(input, output, session) {
  
  # 進捗率
  progressVal <- reactiveVal(0)
  output$progressBar <- renderUI({
    val <- progressVal()
    tags$div(style = "width:100%; background:#eee; border-radius:8px;",
             tags$div(style = paste0("width:", val, "%; background:#4CAF50; height:18px; border-radius:8px;"),
                      paste0("進行率: ", val, "%"))
    )
  })
  
  # ファイル一覧
  output$fileTable <- renderDT({
    df <- data.frame(File = list.files(path = ".", recursive = TRUE))
    datatable(df, options = list(pageLength = 10))
  })
  updateStatus(output, "files", "success", "ファイル一覧ロード完了")
  
  # ディレクトリツリー
  output$dirTree <- renderTree({
    build_tree <- function(path) {
      dirs <- list.dirs(path, recursive = FALSE)
      files <- list.files(path, full.names = TRUE)
      c(basename(dirs), basename(files))
    }
    list("." = build_tree("."))
  })
  updateStatus(output, "tree", "success", "ディレクトリツリー表示準備完了")
  
  # =============================================================
  # Lint 実行
  # =============================================================
  run_lint <- function() {
    updateStatus(output, "lint", "running", "Lint検査を開始しました")
    add_log("Lint", "開始")
    tryCatch({
      mode <- input$lint_level
      linters <- with_defaults()
      if (mode == "厳格") linters <- with_defaults(line_length_linter(80))
      if (mode == "軽微") linters <- with_defaults(line_length_linter(140))
      if (mode == "カスタム") {
        linters <- linters_with_defaults(enabled = input$enabled_linters)
      }
      lints <- lint_dir("R", linters = linters)
      lint_html <- paste(capture.output(print(lints)), collapse = "<br>")
      output$lintFrame <- renderUI({
        tags$div(style = "height:400px; overflow:auto; white-space:pre-wrap;", HTML(lint_html))
      })
      updateStatus(output, "lint", "success", paste(length(lints), "件指摘"))
      progressVal(25)
      add_log("Lint", "完了")
    }, error = function(e) {
      updateStatus(output, "lint", "error", e$message)
      add_log("Lint", paste("エラー:", e$message))
    })
  }
  
  # =============================================================
  # Test 実行
  # =============================================================
  run_test <- function() {
    updateStatus(output, "test", "running", "テストを実行中...")
    add_log("Test", "開始")
    tryCatch({
      res <- test_dir("tests/testthat", reporter = "summary")
      res_html <- paste(capture.output(print(res)), collapse = "<br>")
      output$testFrame <- renderUI({
        tags$div(style = "height:400px; overflow:auto; white-space:pre-wrap;", HTML(res_html))
      })
      updateStatus(output, "test", "success", "テスト完了")
      progressVal(50)
      add_log("Test", "完了")
    }, error = function(e) {
      updateStatus(output, "test", "error", e$message)
      add_log("Test", paste("エラー:", e$message))
    })
  }
  
  # =============================================================
  # Check 実行
  # =============================================================
  run_check <- function() {
    updateStatus(output, "check", "running", "Check実行中...")
    add_log("Check", "開始")
    tryCatch({
      res <- system2("R", c("CMD", "check", "."), stdout = TRUE, stderr = TRUE)
      html <- gsub("ERROR", "<span style='color:red;'>ERROR</span>", res)
      html <- gsub("WARNING", "<span style='color:orange;'>WARNING</span>", html)
      html <- gsub("NOTE", "<span style='color:blue;'>NOTE</span>", html)
      output$checkFrame <- renderUI({
        tags$div(style = "height:400px; overflow:auto; font-family:monospace;", HTML(paste(html, collapse = "<br>")))
      })
      updateStatus(output, "check", "success", paste("出力行数=", length(res)))
      progressVal(75)
      add_log("Check", "完了")
    }, error = function(e) {
      updateStatus(output, "check", "error", e$message)
      add_log("Check", paste("エラー:", e$message))
    })
  }
  
  # =============================================================
  # Style 実行
  # =============================================================
  run_style <- function() {
    updateStatus(output, "style", "running", "Style整形を実行中...")
    add_log("Style", "開始")
    tryCatch({
      res <- style_dir("R")
      res_html <- paste(capture.output(print(res)), collapse = "<br>")
      output$styleFrame <- renderUI({
        tags$div(style = "height:400px; overflow:auto; white-space:pre-wrap;", HTML(res_html))
      })
      updateStatus(output, "style", "success", "整形完了")
      progressVal(100)
      add_log("Style", "完了")
    }, error = function(e) {
      updateStatus(output, "style", "error", e$message)
      add_log("Style", paste("エラー:", e$message))
    })
  }
  
  # =============================================================
  # 自動デバッグ
  # =============================================================
  observeEvent(input$autoDebug, {
    updateStatus(output, "autoDebug", "running", "自動デバッグ開始")
    add_log("AutoDebug", "開始")
    run_lint()
    run_test()
    run_check()
    run_style()
    updateStatus(output, "autoDebug", "success", "全工程完了")
    add_log("AutoDebug", "完了")
    showNotification("自動デバッグが完了しました。", type = "message")
  })
  
  # =============================================================
  # ログ出力
  # =============================================================
  output$logOutput <- renderPrint({
    if (file.exists("DebugTool7_RunLog.txt")) {
      readLines("DebugTool7_RunLog.txt")
    } else {
      "ログファイルはまだ作成されていません。"
    }
  })
}

# ===============================================================
# 実行
# ===============================================================
shinyApp(ui, server)
