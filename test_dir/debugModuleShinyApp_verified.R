# C:/Users/user/Desktop/test7/debugTool7/debugModuleShinyApp_verified.R
# 実行方法：source("debugModuleShinyApp_verified.R")
# ===============================================================
# debugModuleShinyApp_verified_v2.R
# Shiny デバッグツール：安定実行版（連続実行対応・絶対パス対応）
# ===============================================================

library(shiny)
library(shinyTree)
library(DT)
library(lintr)
library(styler)
library(devtools)
library(plyr) # rbind.fill() 用

# ---- テスト用ディレクトリを自動生成 ----
test_dir <- "test_dir"
if (!dir.exists(test_dir)) dir.create(test_dir)
if (!file.exists(file.path(test_dir, "sample1.R")))
  writeLines("x <- 1:5\nmean(x)", file.path(test_dir, "sample1.R"))
if (!file.exists(file.path(test_dir, "sample2.R")))
  writeLines("y <- rnorm(10)\nsummary(y)", file.path(test_dir, "sample2.R"))

# ===============================================================
# UI モジュール
# ===============================================================
debugModuleUI <- function(id) {
  ns <- NS(id)
  tagList(
    includeCSS("www/custom_tree.css"),
    tabsetPanel(
      id = ns("main_tabs"),
      tabPanel("ファイル一覧", DTOutput(ns("file_table"))),
      tabPanel("ディレクトリツリー",
               fluidRow(
                 column(3, actionButton(ns("run_debug"), "デバッグ実行", class = "btn-primary")),
                 column(9, shinyTree(ns("dir_tree"), checkbox = TRUE, search = TRUE))
               )),
      tabPanel("進捗状況", br(), uiOutput(ns("progress_ui")), verbatimTextOutput(ns("log_output"))),
      tabPanel("デバッグ結果", DTOutput(ns("debug_result_table")))
    )
  )
}

# ===============================================================
# Server モジュール
# ===============================================================
debugModuleServer <- function(id, target_dir = test_dir) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns
    rv <- reactiveValues(
      files = NULL, tree = NULL,
      log = character(0), progress = 0,
      debug_results = NULL
    )
    
    # ---- 安全なツリー構築 ----
    build_tree_safe <- function(path, depth = 0, max_depth = 5) {
      if (depth > max_depth) return(NULL)
      dirs <- list.dirs(path, recursive = FALSE, full.names = TRUE)
      dirs <- dirs[basename(dirs) != "." & basename(dirs) != ".."]
      files <- list.files(path, recursive = FALSE, full.names = TRUE)
      tree <- list()
      for (d in dirs) tree[[basename(d)]] <- build_tree_safe(d, depth + 1, max_depth)
      for (f in files) tree[[basename(f)]] <- ""
      tree
    }
    
    # ---- 初期ロード ----
    observe({
      all_files <- list.files(target_dir, recursive = TRUE, full.names = TRUE)
      rv$files <- data.frame(
        ファイル名 = basename(all_files),
        パス = all_files,
        サイズ = file.size(all_files),
        更新日時 = file.info(all_files)$mtime,
        stringsAsFactors = FALSE
      )
      rv$tree <- build_tree_safe(target_dir)
    })
    
    # ---- 出力: ファイル一覧 ----
    output$file_table <- renderDT({
      req(rv$files)
      datatable(rv$files, rownames = FALSE)
    })
    
    # ---- 出力: ディレクトリツリー ----
    output$dir_tree <- renderTree({
      req(rv$tree)
      rv$tree
    })
    
    # ---- 出力: 進捗・ログ ----
    output$progress_ui <- renderUI({
      tagList(
        div(style="margin-bottom:10px;", paste0("進捗: ", rv$progress, "%")),
        tags$div(style="width:100%;background-color:#ddd;",
                 tags$div(style=paste0("width:", rv$progress, "%;background-color:#4CAF50;height:20px;")))
      )
    })
    output$log_output <- renderText(paste(rv$log, collapse="\n"))
    
    # ---- デバッグ実行 ----
    observeEvent(input$run_debug, {
      rv$debug_results <- NULL  # (1) 前回の結果をクリア
      selected_files <- get_selected(input$dir_tree, format="names")
      if (length(selected_files) == 0) {
        showNotification("ファイルが選択されていません。", type="warning")
        return()
      }
      
      full_paths <- normalizePath(file.path(target_dir, selected_files), mustWork = FALSE)
      rv$log <- c(rv$log, paste0("選択ファイル数: ", length(full_paths)))
      
      results <- lapply(seq_along(full_paths), function(i) {
        f <- full_paths[i]
        res <- list(file = basename(f), lintr = NA, styler = NA, safe_source = NA)
        tryCatch({
          res$lintr <- if (length(lintr::lint(f)) == 0) "OK" else "警告"
        }, error = function(e) res$lintr <- paste0("エラー: ", e$message))
        tryCatch({ styler::style_file(f); res$styler <- "完了" },
                 error = function(e) res$styler <- paste0("エラー: ", e$message))
        tryCatch({ sys.source(f, envir = new.env()); res$safe_source <- "成功" },
                 error = function(e) res$safe_source <- paste0("エラー: ", e$message))
        rv$progress <- floor(i / length(full_paths) * 50)
        rv$log <- c(rv$log, paste0("処理: ", basename(f), " -> ", res$lintr, "/", res$styler, "/", res$safe_source))
        res
      })
      
      # ---- devtools タスク ----
      devtools_results <- list(check = NA, test = NA)
      tryCatch({
        devtools::check(path = target_dir, quiet = TRUE)
        devtools_results$check <- "成功"
      }, error = function(e) devtools_results$check <- paste0("エラー: ", e$message))
      tryCatch({
        devtools::test(path = target_dir)
        devtools_results$test <- "成功"
      }, error = function(e) devtools_results$test <- paste0("エラー: ", e$message))
      rv$progress <- 100
      
      # ---- 結果統合（列名不一致安全対応）----
      file_df <- rbind.fill(lapply(results, as.data.frame))
      devtools_df <- data.frame(
        file = "devtools_task",
        lintr = NA, styler = NA, safe_source = NA,
        check = devtools_results$check, test = devtools_results$test,
        stringsAsFactors = FALSE
      )
      file_df$check <- NA; file_df$test <- NA
      rv$debug_results <- rbind.fill(file_df, devtools_df)
    })
    
    # ---- デバッグ結果表示 ----
    output$debug_result_table <- renderDT({
      req(rv$debug_results)
      datatable(rv$debug_results, filter="top", options=list(pageLength=10, scrollX=TRUE))
    })
  })
}

# ===============================================================
# アプリ本体
# ===============================================================
ui <- fluidPage(
  titlePanel("Debug Tool Shiny - Verified v2 (Stable)"),
  debugModuleUI("debug1")
)
server <- function(input, output, session) {
  debugModuleServer("debug1", target_dir = test_dir)
}
shinyApp(ui, server)
