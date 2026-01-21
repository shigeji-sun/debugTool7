#C:/Users/user/Desktop/test7/debugTool7/DebugTool7_Final.R
# 実行コード
# 
# setwd("C:/Users/user/Desktop/test7/debugTool7")
# library(shiny)
# runApp("DebugTool7_Final.R")

# DebugTool7_Final.R
# 統合版（8タブ + Lint/Test/Check/Style/Progress/Log 対応）
# UTF-8（BOMなし）で保存してください

library(shiny)
library(shinyjs)
library(shinyWidgets)
library(shinyTree)
library(shinythemes)
library(DT)
library(dplyr)
library(lubridate)
library(lintr)
library(testthat)
library(devtools)
library(styler)
library(tools)

# -------------------------------------------------------------
# ログ管理
# -------------------------------------------------------------
log_data <- reactiveVal(
  data.frame(time = character(), process = character(), status = character(), detail = character(), stringsAsFactors = FALSE)
)

add_log <- function(proc, status, detail = "") {
  logs <- log_data()
  new <- data.frame(
    time = format(Sys.time(), "%Y-%m-%d %H:%M:%S"),
    process = proc,
    status = status,
    detail = detail,
    stringsAsFactors = FALSE
  )
  logs2 <- rbind(tail(logs, 999), new)
  log_data(logs2)
  message(sprintf("[%s] %s | %s | %s", new$time, proc, status, detail))
}

# -------------------------------------------------------------
# ディレクトリーツリー生成関数
# -------------------------------------------------------------
build_shiny_tree <- function(path = ".") {
  items <- list.files(path, all.files = FALSE, full.names = TRUE)
  res <- list()
  for (full in items) {
    name <- basename(full)
    if (dir.exists(full)) {
      res[[name]] <- build_shiny_tree(full)
      attr(res[[name]], "sticon") <- "jstree-folder"
    } else {
      res[[name]] <- structure("", sttype = "file")
      attr(res[[name]], "sticon") <- "jstree-file"
    }
  }
  if (length(res) == 0) return(list())
  res
}

# -------------------------------------------------------------
# UI
# -------------------------------------------------------------
ui <- fluidPage(
  theme = shinytheme("flatly"),
  useShinyjs(),
  tags$head(
    tags$style(HTML("
      .shiny-tree { background-color:#fff; border:1px solid #D0D0D0; border-radius:6px; padding:6px;
                   font-family:'Segoe UI',sans-serif; font-size:13px; color:#222; }
      .jstree-default .jstree-folder>.jstree-anchor>.jstree-icon {
        background-image:url('https://raw.githubusercontent.com/google/material-design-icons/master/flat/svg/folder_black_24dp.svg')!important;
        background-size:16px 16px!important;
      }
      .jstree-default .jstree-file>.jstree-anchor>.jstree-icon {
        background-image:url('https://raw.githubusercontent.com/google/material-design-icons/master/flat/svg/insert_drive_file_black_24dp.svg')!important;
        background-size:16px 16px!important;
      }
    "))
  ),
  
  titlePanel("DebugTool7 Final"),
  sidebarLayout(
    sidebarPanel(
      width = 3,
      h4("操作パネル"),
      actionButton("btn_refresh", "ファイル一覧更新", icon = icon("sync")),
      hr(),
      actionButton("btn_lint", "Lint 実行", icon = icon("search")),
      actionButton("btn_test", "Test 実行", icon = icon("flask")),
      actionButton("btn_check", "Check 実行", icon = icon("clipboard-check")),
      actionButton("btn_style", "Style 実行", icon = icon("paint-brush")),
      hr(),
      h5("進捗"),
      progressBar(id = "global_progress", value = 0, total = 100, display_pct = TRUE),
      hr(),
      h5("ログ（最新10件）"),
      verbatimTextOutput("log_tail", placeholder = TRUE)
    ),
    mainPanel(
      width = 9,
      tabsetPanel(id = "mainTabs",
                  tabPanel("ファイル一覧", DTOutput("file_table")),
                  tabPanel("ディレクトリツリー", shinyTree("dir_tree", checkbox = FALSE, types = TRUE, search = TRUE)),
                  tabPanel("Lint結果", DTOutput("lint_table")),
                  tabPanel("Test結果", verbatimTextOutput("test_result")),
                  tabPanel("Check結果", verbatimTextOutput("check_result")),
                  tabPanel("Style結果", DTOutput("style_table")),
                  tabPanel("進捗状況", verbatimTextOutput("progress_detail")),
                  tabPanel("デバッグログ", DTOutput("log_table"))
      )
    )
  )
)

# -------------------------------------------------------------
# SERVER
# -------------------------------------------------------------
server <- function(input, output, session) {
  progress_val <- reactiveVal(0)
  observe({ updateProgressBar(session, "global_progress", value = progress_val(), total = 100) })
  
  refresh_files <- function() {
    files <- list.files(".", recursive = TRUE, all.files = FALSE)
    output$file_table <- renderDT({ datatable(data.frame(File = files), options = list(pageLength = 15)) })
    output$dir_tree <- renderTree({ build_shiny_tree(".") })
  }
  
  refresh_files()
  output$log_tail <- renderPrint({ tail(log_data(), 10) })
  output$log_table <- renderDT({ datatable(log_data(), options = list(pageLength = 10, scrollX = TRUE)) })
  output$progress_detail <- renderPrint({ paste0("進捗: ", progress_val(), " %") })
  
  # ---- ファイル更新 ----
  observeEvent(input$btn_refresh, {
    add_log("Files", "開始", "ファイル一覧更新")
    refresh_files()
    add_log("Files", "完了", "更新終了")
  })
  
  # ---- Lint ----
  observeEvent(input$btn_lint, {
    add_log("Lint", "開始", "R/ 配下を lint_dir")
    progress_val(10)
    tryCatch({
      if (!dir.exists("R")) stop("R/ ディレクトリが存在しません")
      lints <- lintr::lint_dir("R")
      progress_val(40)
      if (length(lints) == 0) {
        output$lint_table <- renderDT({ datatable(data.frame(Result = "Lintエラーなし")) })
        add_log("Lint", "完了", "指摘なし")
      } else {
        lint_df <- data.frame(
          ファイル = vapply(lints, \(x) x$filename, ""),
          行 = vapply(lints, \(x) x$line_number, 0),
          メッセージ = vapply(lints, \(x) x$message, ""),
          種類 = vapply(lints, \(x) x$type, ""),
          stringsAsFactors = FALSE
        )
        output$lint_table <- renderDT({ datatable(lint_df, options = list(pageLength = 15, scrollX = TRUE)) })
        add_log("Lint", "完了", paste0(nrow(lint_df), "件指摘"))
      }
      progress_val(50)
    }, error = \(e){
      add_log("Lint", "エラー", e$message)
      output$lint_table <- renderDT({ datatable(data.frame(Error = e$message)) })
      progress_val(0)
    })
  })
  
  # ---- Test ----
  observeEvent(input$btn_test, {
    add_log("Test", "開始", "tests/testthat 実行")
    progress_val(55)
    tryCatch({
      td <- "tests/testthat"
      if (!dir.exists(td)) stop("tests/testthat が存在しません")
      test_files <- setdiff(list.files(td, "\\.R$", full.names = TRUE), file.path(td, "testthat.R"))
      if (length(test_files) == 0) stop("実行可能なテストなし")
      
      out_lines <- character()
      for (tf in test_files) {
        add_log("Test", "実行", basename(tf))
        txt <- readLines(tf, warn = FALSE)
        txt2 <- gsub("^\\s*library\\(\\s*debugTool7\\s*\\)\\s*$", "# library(debugTool7)", txt)
        tmpf <- tempfile(fileext = ".R"); writeLines(txt2, tmpf, useBytes = TRUE)
        res <- tryCatch(capture.output(testthat::test_file(tmpf, reporter = "summary")),
                        error = \(e) paste("ERROR:", e$message))
        out_lines <- c(out_lines, paste0("=== ", basename(tf), " ==="), res, "")
      }
      output$test_result <- renderPrint({ cat(out_lines, sep = "\n") })
      add_log("Test", "完了", paste0(length(test_files), "ファイル実行"))
      progress_val(65)
    }, error = \(e){
      add_log("Test", "エラー", e$message)
      output$test_result <- renderPrint(e$message)
      progress_val(50)
    })
  })
  
  # ---- Check ----
  observeEvent(input$btn_check, {
    add_log("Check", "開始", "devtools::check 実行")
    progress_val(70)
    tryCatch({
      devtools::check(path = ".", quiet = TRUE)
      output$check_result <- renderPrint("check 完了（詳細はコンソール参照）")
      add_log("Check", "完了", "check終了")
      progress_val(85)
    }, error = \(e){
      add_log("Check", "エラー", e$message)
      output$check_result <- renderPrint(paste("Error:", e$message))
      progress_val(70)
    })
  })
  
  # ---- Style ----
  observeEvent(input$btn_style, {
    add_log("Style", "開始", "styler::style_dir 実行")
    progress_val(85)
    tryCatch({
      if (!dir.exists("R")) stop("R/ が存在しません")
      r_files <- list.files("R", "\\.R$", full.names = TRUE)
      md5_before <- if (length(r_files)) md5sum(r_files) else character()
      styler::style_dir("R")
      md5_after <- if (length(r_files)) md5sum(r_files) else character()
      changed <- names(md5_after)[md5_after != md5_before]
      if (length(changed) == 0) {
        output$style_table <- renderDT({ datatable(data.frame(結果 = "変更なし")) })
        add_log("Style", "完了", "変更なし")
      } else {
        output$style_table <- renderDT({ datatable(data.frame(File = changed), options = list(pageLength = 20, scrollX = TRUE)) })
        add_log("Style", "完了", paste0(length(changed), "件変更"))
      }
      progress_val(100)
    }, error = \(e){
      add_log("Style", "エラー", e$message)
      output$style_table <- renderDT({ datatable(data.frame(Error = e$message)) })
      progress_val(80)
    })
  })
}

# -------------------------------------------------------------
# 起動
# -------------------------------------------------------------
shinyApp(ui = ui, server = server)
