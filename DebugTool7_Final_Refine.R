#C:/Users/user/Desktop/test7/debugTool7/DebugTool7_Final_Refine.R
# 実行方法
# setwd("C:/Users/user/Desktop/test7/debugTool7")
# library(shiny)
# runApp("DebugTool7_Final_Refine.R")

###############################################################################
# DebugTool7_Final_Refine.R
# 完全修正版（UI改善 / tree折りたたみ / test詳細 / check互換化 / log自動更新）
# Save as UTF-8 (BOMなし)
##############################################################################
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
library(styler)
library(tools)   # md5sum
# devtools を直接呼ばないで R CMD check を system2 で行う

# ---- ログ保持（reactiveVal） ----
log_data <- reactiveVal(data.frame(time=character(), process=character(), status=character(), detail=character(), stringsAsFactors=FALSE))

add_log <- function(proc, status, detail="") {
  logs <- log_data()
  newrow <- data.frame(
    time = format(Sys.time(), "%Y-%m-%d %H:%M:%S"),
    process = proc,
    status = status,
    detail = detail,
    stringsAsFactors = FALSE
  )
  logs2 <- rbind(tail(logs, 999), newrow)
  log_data(logs2)
  message(sprintf("[%s] %s | %s | %s", newrow$time, proc, status, detail))
}

# ---- ツリー生成関数（shinyTree 用） ----
build_shiny_tree <- function(path = ".") {
  items <- list.files(path, all.files = FALSE, full.names = TRUE)
  res <- list()
  for (full in items) {
    name <- basename(full)
    if (dir.exists(full)) {
      child <- tryCatch(build_shiny_tree(full), error = function(e) list(error = e$message))
      res[[name]] <- child
      attr(res[[name]], "sticon") <- "jstree-folder"
    } else {
      res[[name]] <- structure("", sttype = "file")
      attr(res[[name]], "sticon") <- "jstree-file"
    }
  }
  if (length(res) == 0) return(list())
  res
}

# ---- UI ----
ui <- fluidPage(
  theme = shinytheme("flatly"),
  useShinyjs(),
  tags$head(
    tags$style(HTML("
      .shiny-tree { background-color:#fff; border:1px solid #D0D0D0; border-radius:6px; padding:6px;
                     font-family:'Segoe UI',sans-serif; font-size:13px; color:#222; }
      .jstree-default .jstree-folder > .jstree-anchor > .jstree-icon {
        background-image: url('https://raw.githubusercontent.com/google/material-design-icons/master/flat/svg/folder_black_24dp.svg') !important;
        background-size: 16px 16px !important;
      }
      .jstree-default .jstree-file > .jstree-anchor > .jstree-icon {
        background-image: url('https://raw.githubusercontent.com/google/material-design-icons/master/flat/svg/insert_drive_file_black_24dp.svg') !important;
        background-size: 16px 16px !important;
      }
      .panel-title { font-weight: bold; }
    "))
  ),
  titlePanel("DebugTool7 - Final (Refine)"),
  sidebarLayout(
    sidebarPanel(
      width = 3,
      h4("操作パネル"),
      actionButton("btn_refresh", "ファイル一覧更新", icon = icon("sync")),
      hr(),
      actionButton("btn_lint", "Lint 実行 (R/)", icon = icon("search")),
      actionButton("btn_test", "Test 実行", icon = icon("flask")),
      actionButton("btn_check", "Check 実行 (R CMD check)", icon = icon("clipboard-check")),
      actionButton("btn_style", "Style 実行 (R/)", icon = icon("paint-brush")),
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

# ---- Server ----
server <- function(input, output, session) {
  
  # reactive progress
  progress_val <- reactiveVal(0)
  observe({
    updateProgressBar(session, "global_progress", value = progress_val(), total = 100)
  })
  
  # 初期表示ファイル/ツリー
  refresh_files <- function() {
    files <- list.files(".", recursive = TRUE, all.files = FALSE)
    output$file_table <- renderDT({ datatable(data.frame(File = files), options = list(pageLength = 15, scrollX = TRUE)) })
    output$dir_tree <- renderTree({ build_shiny_tree(".") })
    # ensure tree is not suspended when tab hidden
    outputOptions(output, "dir_tree", suspendWhenHidden = FALSE)
  }
  
  refresh_files()
  
  # ログと進捗の定期描画（1秒毎）
  observe({
    invalidateLater(1000, session)
    output$log_tail <- renderPrint({ tail(log_data(), 10) })
    output$log_table <- renderDT({ datatable(log_data(), options = list(pageLength = 10, scrollX = TRUE)) })
    output$progress_detail <- renderPrint({ paste0("進捗: ", progress_val(), " %") })
  })
  
  # ファイル一覧更新ボタン
  observeEvent(input$btn_refresh, {
    add_log("Files", "開始", "更新ボタン押下")
    progress_val(5)
    refresh_files()
    add_log("Files", "完了", "ファイル一覧・ツリー更新")
    progress_val(10)
  })
  
  # ---- Lint (R/ only) ----
  observeEvent(input$btn_lint, {
    add_log("Lint", "開始", "lintr::lint_dir('R') を実行")
    progress_val(10)
    tryCatch({
      if (!dir.exists("R")) stop("R/ ディレクトリが存在しません")
      lints <- lintr::lint_dir("R")
      progress_val(40)
      if (length(lints) == 0) {
        output$lint_table <- renderDT({ datatable(data.frame(Result = "Lint: 指摘なし")) })
        add_log("Lint", "完了", "指摘なし")
      } else {
        lint_df <- data.frame(
          File = vapply(lints, function(x) x$filename, ""),
          Line = vapply(lints, function(x) ifelse(is.null(x$line_number), NA_integer_, x$line_number), integer(1)),
          Message = vapply(lints, function(x) x$message, ""),
          Type = vapply(lints, function(x) x$type, ""),
          stringsAsFactors = FALSE
        )
        output$lint_table <- renderDT({ datatable(lint_df, options = list(pageLength = 20, scrollX = TRUE)) })
        add_log("Lint", "完了", paste0(nrow(lint_df), " 件"))
      }
      progress_val(50)
    }, error = function(e) {
      add_log("Lint", "エラー", e$message)
      output$lint_table <- renderDT({ datatable(data.frame(Error=e$message)) })
      progress_val(0)
    })
  })
  
  # ---- Test (individual files, avoid loading package line) ----
  observeEvent(input$btn_test, {
    add_log("Test", "開始", "tests/testthat を実行（testthat.Rは回避）")
    progress_val(55)
    tryCatch({
      td <- "tests/testthat"
      if (!dir.exists(td)) stop("tests/testthat が存在しません")
      all_tests <- list.files(td, pattern = "\\.R$", full.names = TRUE)
      test_files <- setdiff(all_tests, file.path(td, "testthat.R"))
      if (length(test_files) == 0) {
        output$test_result <- renderPrint("実行可能なテストファイルが見つかりません")
        add_log("Test", "完了", "テストファイルなし")
        progress_val(50)
        return()
      }
      out_lines <- character()
      for (tf in test_files) {
        add_log("Test", "実行", basename(tf))
        # comment out library(debugTool7) lines to avoid package-not-found errors
        txt <- readLines(tf, warn = FALSE)
        txt2 <- gsub("^\\s*library\\(\\s*debugTool7\\s*\\)\\s*$", "# library(debugTool7) -- commented by runner", txt)
        tmpf <- tempfile(fileext = ".R"); writeLines(txt2, tmpf, useBytes = TRUE)
        # use 'check' reporter for detail similar to R CMD check
        res <- tryCatch({
          capture.output(testthat::test_file(tmpf, reporter = "check"))
        }, error = function(e) {
          paste0("ERROR running ", basename(tf), " : ", e$message)
        })
        out_lines <- c(out_lines, paste0("=== ", basename(tf), " ==="), res, "")
      }
      output$test_result <- renderPrint({ cat(out_lines, sep = "\n") })
      add_log("Test", "完了", paste0(length(test_files), " 件実行"))
      progress_val(65)
    }, error = function(e) {
      add_log("Test", "エラー", e$message)
      output$test_result <- renderPrint(e$message)
      progress_val(50)
    })
  })
  
  # ---- Check (use system2 'R CMD check' to avoid devtools quiet-arg issues) ----
  observeEvent(input$btn_check, {
    add_log("Check", "開始", "R CMD check を system2 で実行")
    progress_val(70)
    tryCatch({
      # run R CMD check in a temp output capture
      # note: this will invoke user's R command in PATH
      out <- system2("R", c("CMD", "check", "."), stdout = TRUE, stderr = TRUE)
      # present first 500 lines to UI (avoid huge dump)
      n <- min(length(out), 500)
      output$check_result <- renderPrint({ cat(out[1:n], sep = "\n") })
      add_log("Check", "完了", paste0("R CMD check 出力行数=", length(out)))
      progress_val(90)
    }, error = function(e) {
      add_log("Check", "エラー", e$message)
      output$check_result <- renderPrint(e$message)
      progress_val(70)
    })
  })
  
  # ---- Style (styler::style_dir with md5 before/after) ----
  observeEvent(input$btn_style, {
    add_log("Style", "開始", "styler::style_dir('R') を実行")
    progress_val(85)
    tryCatch({
      if (!dir.exists("R")) stop("R/ が存在しません")
      r_files <- list.files("R", pattern = "\\.R$", full.names = TRUE)
      md5_before <- if (length(r_files)) tools::md5sum(r_files) else character()
      styler::style_dir("R")
      md5_after <- if (length(r_files)) tools::md5sum(r_files) else character()
      changed <- if (length(r_files)) names(md5_after)[md5_after != md5_before] else character()
      if (length(changed) == 0) {
        output$style_table <- renderDT({ datatable(data.frame(Result="変更なし")) })
        add_log("Style", "完了", "変更なし")
      } else {
        output$style_table <- renderDT({ datatable(data.frame(File=changed), options = list(pageLength = 20, scrollX = TRUE)) })
        add_log("Style", "完了", paste0(length(changed)," 件整形"))
      }
      progress_val(100)
    }, error = function(e) {
      add_log("Style", "エラー", e$message)
      output$style_table <- renderDT({ datatable(data.frame(Error=e$message)) })
      progress_val(80)
    })
  })
  
} # server end

# ---- 起動 ----
shinyApp(ui = ui, server = server)
