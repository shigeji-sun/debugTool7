#C:/Users/user/Desktop/test7/debugTool7/DebugTool7_LintTest_v7.R

# スクリプトを実行：
# library(shiny)
# runApp("DebugTool7_LintTest_v7.R")
# または
# source("DebugTool7_LintTest_v7.R")
# Lint を R/ ディレクトリのみ対象（lintr::lint_dir("R")）
# Test の詳細レポート（成功/失敗件数）を DataTable 表示
# ディレクトリツリーを折り畳み可能＋アイコン付きで表示
# 
# 
# RStudio コンソールで以下を実行
# 
# shiny::runApp("DebugTool7_LintTest_v7.R")

###############    DebugTool7_LintTest_v7.R    ###############
# ============================================================
# DebugTool7 Lint/Test/Check/Style - v7 (正式統合版)
# ============================================================

library(shiny)
library(shinyjs)
library(shinythemes)
library(shinyWidgets)
library(shinyTree)
library(DT)
library(dplyr)
library(lubridate)
library(plotly)
library(lintr)
library(testthat)
library(devtools)
library(styler)

# ============================================================
# build_tree() : 再帰的にディレクトリ構造を構築
# ============================================================
build_tree <- function(path = ".") {
  items <- list.files(path, all.files = FALSE)
  res <- list()
  
  for (it in items) {
    full <- file.path(path, it)
    if (dir.exists(full)) {
      res[[it]] <- build_tree(full)
      attr(res[[it]], "sticon") <- "jstree-folder"  # フォルダアイコン
    } else {
      res[[it]] <- structure(NA, sticon = "jstree-file")  # ファイルアイコン
    }
  }
  return(res)
}



# ============================================================
# UI
# ============================================================
ui <- fluidPage(
  theme = shinytheme("flatly"),
  useShinyjs(),
  
  # ▼ CSS テーマ
  tags$head(
    tags$style(HTML("
      .shiny-tree {
        background-color: #FFFFFF;
        border: 1px solid #D0D0D0;
        border-radius: 6px;
        padding: 6px;
        font-family: 'Segoe UI', sans-serif;
        font-size: 13px;
        color: #222;
      }
      .shiny-tree .jstree-anchor {
        padding-left: 4px;
      }
      .shiny-tree .jstree-icon {
        background-size: 16px 16px !important;
      }
      .jstree-default .jstree-folder > .jstree-anchor > .jstree-icon {
        background-image: url('https://raw.githubusercontent.com/google/material-design-icons/master/flat/svg/folder_black_24dp.svg') !important;
      }
      .jstree-default .jstree-file > .jstree-anchor > .jstree-icon {
        background-image: url('https://raw.githubusercontent.com/google/material-design-icons/master/flat/svg/insert_drive_file_black_24dp.svg') !important;
      }
    "))
  ),
  
  titlePanel("DebugTool7 Lint/Test/Check/Style - v7 (正式統合版)"),
  
  sidebarLayout(
    sidebarPanel(
      width = 3,
      h4("操作パネル"),
      actionButton("btn_files_refresh", "ファイル一覧更新"),
      hr(),
      actionButton("btn_lint", "Lint 実行", icon = icon("search")),
      actionButton("btn_test", "Test 実行", icon = icon("flask")),
      actionButton("btn_check", "devtools::check", icon = icon("clipboard-check")),
      actionButton("btn_style", "styler 実行", icon = icon("paint-brush")),
      hr(),
      h5("進捗"),
      progressBar(id = "global_progress", value = 0, total = 100, display_pct = TRUE),
      hr(),
      h5("ログ（最新10件）"),
      verbatimTextOutput("log_tail", placeholder = TRUE)
    ),
    
    mainPanel(
      width = 9,
      tabsetPanel(
        id = "mainTabs",
        tabPanel("ファイル一覧", DTOutput("file_table")),
        tabPanel("ディレクトリツリー", shinyTree("dir_tree", checkbox = FALSE, types = TRUE)),
        tabPanel("Lint結果", h5("Lint 結果 (R/ ディレクトリのみ)"), DTOutput("lint_table")),
        tabPanel("Test結果", h5("Test 結果 詳細"), DTOutput("test_table")),
        tabPanel("構造検証 (devtools::check)", h5("Check 出力（概要）"), DTOutput("check_table")),
        tabPanel("コード整形 (styler)", h5("整形結果（差分サマリ）"), DTOutput("style_table")),
        tabPanel("進捗状況", h5("処理進捗"), uiOutput("progress_detail")),
        tabPanel("デバッグログ", h5("全ログ（最新 1,000 件）"), DTOutput("log_table"))
      )
    )
  )
)

# ============================================================
# SERVER
# ============================================================
server <- function(input, output, session) {
  
  logs <- reactiveVal(character())
  
  add_log <- function(msg) {
    time <- format(Sys.time(), "%Y-%m-%d %H:%M:%S")
    new <- paste0("[", time, "] ", msg)
    logs(c(logs(), new))
  }
  
  output$log_tail <- renderText({
    tail(logs(), 10)
  })
  
  # ----------------------------------------------------------
  # ファイル一覧更新
  # ----------------------------------------------------------
  observeEvent(input$btn_files_refresh, {
    files <- list.files(".", recursive = TRUE)
    df <- data.frame(File = files, stringsAsFactors = FALSE)
    output$file_table <- renderDT(df, options = list(pageLength = 10))
    add_log(paste("Files | ℹ️ |", nrow(df), "件のファイルを検出"))
  }, ignoreNULL = FALSE)
  
  # ----------------------------------------------------------
  # ディレクトリツリー
  # ----------------------------------------------------------
  output$dir_tree <- renderTree({
    build_tree(".")
  })
  
  # ----------------------------------------------------------
  # Lint 実行（R/ のみ）
  # ----------------------------------------------------------
  observeEvent(input$btn_lint, {
    add_log("Lint | ℹ️ | Lint を開始しました")
    tryCatch({
      result <- lintr::lint_dir("R")
      df <- data.frame(
        ファイル = vapply(result, function(x) x$filename, ""),
        行 = vapply(result, function(x) x$line_number, 0),
        内容 = vapply(result, function(x) x$message, ""),
        レベル = vapply(result, function(x) x$type, ""),
        stringsAsFactors = FALSE
      )
      output$lint_table <- renderDT(df)
      add_log(paste("Lint | ⚠️ | Lint 結果", nrow(df), "件を検出"))
    }, error = function(e) {
      add_log(paste("Lint | ❌ | エラー:", e$message))
    })
    add_log("Lint | ✅ | Lint が完了しました")
  })
  
  # ----------------------------------------------------------
  # Test 実行（詳細結果）
  # ----------------------------------------------------------
  observeEvent(input$btn_test, {
    add_log("Test | ℹ️ | Test を開始しました")
    tryCatch({
      results <- testthat::test_dir("tests/testthat", reporter = "list")
      
      df <- do.call(rbind, lapply(results, function(x) {
        data.frame(
          テスト名 = x$test,
          成功 = sum(x$results$passed, na.rm = TRUE),
          失敗 = sum(!x$results$passed, na.rm = TRUE),
          文字列 = paste(x$results$message, collapse = "; "),
          stringsAsFactors = FALSE
        )
      }))
      output$test_table <- renderDT(df, options = list(pageLength = 10))
      add_log(paste("Test | ✅ | Test が完了しました -", nrow(df), "件"))
    }, error = function(e) {
      add_log(paste("Test | ❌ | エラー:", e$message))
    })
  })
  
  
  # ----------------------------------------------------------
  # devtools::check 実行
  # ----------------------------------------------------------
  observeEvent(input$btn_check, {
    add_log("Check | ℹ️ | devtools::check を開始しました")
    tryCatch({
      tmp <- devtools::check(".", quiet = TRUE)
      df <- data.frame(Result = capture.output(tmp))
      output$check_table <- renderDT(df)
    }, error = function(e) {
      add_log(paste("Check | ❌ | エラー:", e$message))
    })
    add_log("Check | ✅ | devtools::check が完了しました")
  })
  
  # ----------------------------------------------------------
  # styler 実行
  # ----------------------------------------------------------
  observeEvent(input$btn_style, {
    add_log("Style | ℹ️ | styler を開始しました")
    tryCatch({
      files <- list.files("R", pattern = "\\.R$", full.names = TRUE)
      styler::style_files(files)
      df <- data.frame(処理対象 = basename(files), 結果 = "整形完了")
      output$style_table <- renderDT(df)
    }, error = function(e) {
      add_log(paste("Style | ❌ | エラー:", e$message))
    })
    add_log("Style | ✅ | styler が完了しました")
  })
}

# ============================================================
# アプリ起動
# ============================================================
shinyApp(ui = ui, server = server)
