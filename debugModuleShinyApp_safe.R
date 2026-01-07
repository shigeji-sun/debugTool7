#C:/Users/user/Desktop/test7/debugTool7/debugModuleShinyApp_safe.R
# 保存先
# C:/Users/user/Desktop/debugTool7/
#   ├─ debugModuleShinyApp_safe.R   ← 上記コードを保存
# ├─ www/
#   │   └─ custom_tree.css          ← フォルダ・ファイルアイコン用CSS
# 実行コード
# source("debugModuleShinyApp_safe.R", local = TRUE)

# ===============================================================
# debugModuleShinyApp_safe.R
# 安全版 Shiny サンプル（折り畳みツリー + デバッグ結果検索 + 再帰安全）
# ===============================================================

library(shiny)
library(shinyTree)
library(DT)
library(lintr)
library(styler)
library(devtools)

# ===============================================================
# UI モジュール
# ===============================================================
debugModuleUI <- function(id) {
  ns <- NS(id)
  
  tagList(
    includeCSS("www/custom_tree.css"),  # カスタムツリー用CSS
    
    tabsetPanel(
      id = ns("main_tabs"),
      tabPanel("ファイル一覧", DTOutput(ns("file_table"))),
      tabPanel("ディレクトリツリー", shinyTree(ns("dir_tree"), checkbox = TRUE, search = TRUE)),
      tabPanel("進捗状況", br(), uiOutput(ns("progress_ui")), verbatimTextOutput(ns("log_output"))),
      tabPanel("デバッグ結果", DTOutput(ns("debug_result_table")))
    )
  )
}

# ===============================================================
# Server モジュール
# ===============================================================
debugModuleServer <- function(id, target_dir = ".") {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns
    
    rv <- reactiveValues(
      files = NULL,
      tree = NULL,
      log = character(0),
      progress = 0,
      debug_results = NULL
    )
    
    # ---------- 安全なディレクトリツリー構築 ----------
    build_tree_safe <- function(path, depth = 0, max_depth = 20) {
      if (depth > max_depth) return(NULL)
      
      dirs <- list.dirs(path, recursive = FALSE, full.names = TRUE)
      dirs <- dirs[basename(dirs) != "." & basename(dirs) != ".."]
      files <- list.files(path, recursive = FALSE, full.names = TRUE)
      
      tree <- list()
      for (d in dirs) {
        if (file.exists(d)) tree[[basename(d)]] <- build_tree_safe(d, depth + 1, max_depth)
      }
      for (f in files) {
        if (file.exists(f)) tree[[basename(f)]] <- ""
      }
      tree
    }
    
    observe({
      # ---------- ファイル一覧 ----------
      all_files <- list.files(path = target_dir, recursive = TRUE, full.names = TRUE)
      rv$files <- data.frame(
        ファイル名 = basename(all_files),
        パス = all_files,
        サイズ = file.size(all_files),
        更新日時 = file.info(all_files)$mtime,
        stringsAsFactors = FALSE
      )
      
      # ---------- ディレクトリツリー ----------
      rv$tree <- build_tree_safe(target_dir)
    })
    
    # ---------- 出力: ファイル一覧 ----------
    output$file_table <- renderDT({
      req(rv$files)
      datatable(rv$files, selection = "multiple", rownames = FALSE)
    })
    
    # ---------- 出力: ディレクトリツリー ----------
    output$dir_tree <- renderTree({
      req(rv$tree)
      rv$tree
    })
    
    # ---------- 出力: 進捗状況 ----------
    output$progress_ui <- renderUI({
      tagList(
        div(style = "margin-bottom: 10px;", paste0("進捗: ", rv$progress, "%")),
        tags$div(style = "width: 100%; background-color: #ddd;",
                 tags$div(style = paste0("width:", rv$progress, "%; background-color: #4CAF50; height: 20px;")))
      )
    })
    
    output$log_output <- renderText({
      paste(rv$log, collapse = "\n")
    })
    
    # ---------- デバッグタスク（簡易版：選択ファイルのみ lintr/styler/safe_source + devtools） ----------
    observeEvent(input$dir_tree, {
      selected_files <- get_selected(input$dir_tree, format = "names")
      rv$log <- c(rv$log, paste0("選択ファイル数: ", length(selected_files)))
      
      file_results <- lapply(selected_files, function(f) {
        res <- list(file = f, lintr = NA, styler = NA, safe_source = NA)
        tryCatch({ res$lintr <- if(length(lintr::lint(f)) == 0) "OK" else "警告" },
                 error = function(e) res$lintr <- paste0("エラー: ", e$message))
        tryCatch({ styler::style_file(f); res$styler <- "完了" },
                 error = function(e) res$styler <- paste0("エラー: ", e$message))
        tryCatch({ sys.source(f, envir = new.env()); res$safe_source <- "成功" },
                 error = function(e) res$safe_source <- paste0("エラー: ", e$message))
        rv$progress <- floor((which(selected_files == f) / max(length(selected_files),1)) * 50)
        rv$log <- c(rv$log, paste0("処理: ", f, " -> lintr=", res$lintr, ", styler=", res$styler, ", safe_source=", res$safe_source))
        res
      })
      
      # devtools タスク（ディレクトリ単位）
      devtools_results <- list(check = NA, test = NA)
      tryCatch({
        rv$log <- c(rv$log, "devtools::check() 実行中...")
        devtools::check(path = target_dir, quiet = TRUE)
        devtools_results$check <- "成功"
      }, error = function(e) devtools_results$check <- paste0("エラー: ", e$message))
      
      tryCatch({
        rv$log <- c(rv$log, "devtools::test() 実行中...")
        devtools::test(path = target_dir)
        devtools_results$test <- "成功"
      }, error = function(e) devtools_results$test <- paste0("エラー: ", e$message))
      
      rv$progress <- 100
      rv$log <- c(rv$log, paste0("devtools::check -> ", devtools_results$check))
      rv$log <- c(rv$log, paste0("devtools::test -> ", devtools_results$test))
      
      # 結果統合
      file_df <- if(length(file_results) > 0) do.call(rbind, lapply(file_results, as.data.frame)) else NULL
      devtools_df <- data.frame(
        file = "devtools_task",
        lintr = NA,
        styler = NA,
        safe_source = NA,
        check = devtools_results$check,
        test = devtools_results$test,
        stringsAsFactors = FALSE
      )
      
      if(!is.null(file_df)) {
        file_df$check <- NA
        file_df$test <- NA
        rv$debug_results <- rbind(file_df, devtools_df)
      } else {
        rv$debug_results <- devtools_df
      }
    })
    
    # ---------- デバッグ結果表示（検索・フィルタ対応） ----------
    output$debug_result_table <- renderDT({
      req(rv$debug_results)
      datatable(
        rv$debug_results,
        rownames = FALSE,
        filter = "top",       # 列ごとの検索バー
        options = list(pageLength = 10, scrollX = TRUE)
      )
    })
  })
}

# ===============================================================
# Shiny アプリ本体
# ===============================================================
ui <- fluidPage(
  titlePanel("Debug Tool Shiny Sample - Safe Tree & Search"),
  debugModuleUI("debug1")
)

server <- function(input, output, session) {
  debugModuleServer("debug1", target_dir = ".")
}

# Shiny アプリ起動
shinyApp(ui, server)
