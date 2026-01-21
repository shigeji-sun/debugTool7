#C:/Users/user/Desktop/test7/debugTool7/DebugTool7_Final_HTML.R
# 保存形式
# UTF-8（BOMなし）
# 
# 実行方法
# setwd("C:/Users/user/Desktop/test7/debugTool7")
# library(shiny)
# runApp("DebugTool7_Final_HTML.R")
# 改善方針：出力を「スクロール付きHTMLフレーム」で表示する

# 対象タブ:

# Test結果
# Check結果
# Style結果
# デバッグログ

# これらの出力は通常の verbatimTextOutput() よりも長くなるため、
# htmlOutput() + renderUI() でHTMLタグに埋め込み、
# <pre> 形式で自動スクロールできるようにします。

################################################################
# DebugTool7_Final_HTML.R
# 全タブHTMLフレーム表示＋ログ自動更新＋Check互換対応 完全版
# Save as UTF-8 (BOMなし)
################################################################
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
library(tools)

# ---- ログ管理 ----
log_data <- reactiveVal(data.frame(
  time=character(), process=character(), status=character(), detail=character(),
  stringsAsFactors=FALSE
))

add_log <- function(proc, status, detail="") {
  logs <- log_data()
  newrow <- data.frame(
    time = format(Sys.time(), "%Y-%m-%d %H:%M:%S"),
    process = proc,
    status = status,
    detail = detail,
    stringsAsFactors = FALSE
  )
  log_data(rbind(tail(logs, 999), newrow))
  message(sprintf("[%s] %s | %s | %s", newrow$time, proc, status, detail))
}

# ---- ディレクトリツリー作成 ----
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
      .output-frame { height:400px; overflow:auto; border:1px solid #ccc;
                      background:#f9f9f9; padding:5px; font-family:Consolas,monospace; font-size:13px; }
      table.logtable td { border-bottom:1px solid #ddd; padding:3px; font-size:12px; }
      table.logtable tr:nth-child(even) { background:#fafafa; }
    "))
  ),
  titlePanel("DebugTool7 - Final (HTML版)"),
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
                  tabPanel("Test結果", htmlOutput("test_result_html")),
                  tabPanel("Check結果", htmlOutput("check_result_html")),
                  tabPanel("Style結果", htmlOutput("style_result_html")),
                  tabPanel("進捗状況", verbatimTextOutput("progress_detail")),
                  tabPanel("デバッグログ", htmlOutput("log_html"))
      )
    )
  )
)

# ---- SERVER ----
server <- function(input, output, session) {
  
  progress_val <- reactiveVal(0)
  observe({ updateProgressBar(session, "global_progress", value = progress_val(), total = 100) })
  
  # 初期化
  refresh_files <- function() {
    files <- list.files(".", recursive = TRUE, all.files = FALSE)
    output$file_table <- renderDT({ datatable(data.frame(File = files), options = list(pageLength = 15, scrollX = TRUE)) })
    output$dir_tree <- renderTree({ build_shiny_tree(".") })
    outputOptions(output, "dir_tree", suspendWhenHidden = FALSE)
  }
  refresh_files()
  
  # タブ切り替え時の再描画（Tree）
  observeEvent(input$mainTabs, {
    if (input$mainTabs == "ディレクトリツリー") {
      output$dir_tree <- renderTree({ build_shiny_tree(".") })
      outputOptions(output, "dir_tree", suspendWhenHidden = FALSE)
      add_log("Files", "Info", "dir_tree 再描画 (tab switch)")
    }
  })
  
  # ログ更新
  observe({
    invalidateLater(1000, session)
    output$log_tail <- renderPrint({ tail(log_data(), 10) })
    output$log_html <- renderUI({
      logs <- tail(log_data(), 50)
      tags$div(class="output-frame",
               tags$table(class="logtable", width="100%",
                          lapply(1:nrow(logs), function(i){
                            tags$tr(
                              tags$td(style="width:20%;color:#666;", logs$time[i]),
                              tags$td(style="width:15%;font-weight:bold;", logs$process[i]),
                              tags$td(style="width:15%;color:#333;", logs$status[i]),
                              tags$td(style="width:50%;color:#000;", logs$detail[i])
                            )
                          })
               )
      )
    })
    output$progress_detail <- renderPrint({ paste0("進捗: ", progress_val(), " %") })
  })
  
  observeEvent(input$btn_refresh, {
    add_log("Files", "開始", "更新ボタン押下")
    progress_val(5)
    refresh_files()
    add_log("Files", "完了", "ファイル一覧・ツリー更新")
    progress_val(10)
  })
  
  # ---- Lint ----
  observeEvent(input$btn_lint, {
    add_log("Lint", "開始", "lintr::lint_dir('R') 実行")
    progress_val(20)
    tryCatch({
      if (!dir.exists("R")) stop("R/ ディレクトリが存在しません")
      lints <- lintr::lint_dir("R")
      progress_val(40)
      if (length(lints) == 0) {
        output$lint_table <- renderDT({ datatable(data.frame(Result="Lint: 指摘なし")) })
        add_log("Lint", "完了", "指摘なし")
      } else {
        lint_df <- data.frame(
          File = vapply(lints, function(x) x$filename, ""),
          Line = vapply(lints, function(x) x$line_number, integer(1)),
          Message = vapply(lints, function(x) x$message, ""),
          Type = vapply(lints, function(x) x$type, ""),
          stringsAsFactors = FALSE
        )
        output$lint_table <- renderDT({ datatable(lint_df, options = list(pageLength = 20, scrollX = TRUE)) })
        add_log("Lint", "完了", paste0(nrow(lint_df), "件指摘"))
      }
      progress_val(50)
    }, error = function(e) {
      add_log("Lint", "エラー", e$message)
      progress_val(10)
    })
  })
  
  # ---- Test ----
  observeEvent(input$btn_test, {
    add_log("Test", "開始", "tests/testthat 実行（testthat.R除外）")
    progress_val(55)
    tryCatch({
      td <- "tests/testthat"
      if (!dir.exists(td)) stop("tests/testthat が存在しません")
      files <- setdiff(list.files(td, pattern="\\.R$", full.names=TRUE), file.path(td,"testthat.R"))
      out_lines <- character()
      for (f in files) {
        txt <- readLines(f, warn=FALSE)
        txt2 <- gsub("^\\s*library\\(\\s*debugTool7\\s*\\)", "# library(debugTool7) -- disabled", txt)
        tmpf <- tempfile(fileext=".R"); writeLines(txt2, tmpf, useBytes=TRUE)
        res <- tryCatch(capture.output(testthat::test_file(tmpf, reporter="check")), error=function(e) paste("Error:",e$message))
        out_lines <- c(out_lines, paste0("=== ",basename(f)," ==="), res, "")
      }
      output$test_result_html <- renderUI({
        tags$div(class="output-frame", tags$pre(paste(out_lines, collapse="\n")))
      })
      add_log("Test", "完了", paste0(length(files),"件実行"))
      progress_val(65)
    }, error=function(e){
      add_log("Test","エラー",e$message)
      progress_val(40)
    })
  })
  
  # ---- Check ----
  observeEvent(input$btn_check, {
    add_log("Check","開始","R CMD check 実行")
    progress_val(70)
    tryCatch({
      out <- system2("R", c("CMD","check","."), stdout=TRUE, stderr=TRUE)
      n <- min(length(out), 500)
      writeLines(out, "R_CMD_check_full_output.txt")
      output$check_result_html <- renderUI({
        tags$div(class="output-frame", tags$pre(paste(out[1:n], collapse="\n")))
      })
      add_log("Check","完了",paste0("出力 ",length(out),"行 (詳細は R_CMD_check_full_output.txt)"))
      progress_val(90)
    }, error=function(e){
      add_log("Check","エラー",e$message)
      progress_val(60)
    })
  })
  
  # ---- Style ----
  observeEvent(input$btn_style, {
    add_log("Style","開始","styler::style_dir('R')")
    progress_val(85)
    tryCatch({
      if (!dir.exists("R")) stop("R/ が存在しません")
      r_files <- list.files("R", pattern="\\.R$", full.names=TRUE)
      md5_before <- if(length(r_files)) tools::md5sum(r_files) else character()
      styler::style_dir("R")
      md5_after <- if(length(r_files)) tools::md5sum(r_files) else character()
      changed <- if(length(r_files)) names(md5_after)[md5_after!=md5_before] else character()
      output$style_result_html <- renderUI({
        msg <- if(length(changed)==0) "変更なし" else paste(changed, collapse="\n")
        tags$div(class="output-frame", tags$pre(msg))
      })
      add_log("Style","完了",ifelse(length(changed)==0,"変更なし",paste(length(changed),"件")))
      progress_val(100)
    }, error=function(e){
      add_log("Style","エラー",e$message)
      progress_val(80)
    })
  })
}

# ---- 起動 ----
shinyApp(ui=ui, server=server)
