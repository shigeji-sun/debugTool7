#C:/Users/user/Desktop/test7/debugTool7/debugApp_configurable_devtoolsFull.R
# ディレクトリ構造を次のように整理してください：
#
#【推奨ディレクトリ構造】
# debugTool7/
#   │
# ├─ debugApp_configurable_devtoolsFull.R    ← ★本体（今回の改修版 Shinyアプリ）
# │
# ├─ test_dir/                               ← ★デバッグ対象ファイル格納用
# │   ├─ sample1.R                           ← lintr / check / test 対象
# │   ├─ sample2.R
# │   ├─ example_error.R                     ← 故意に文法ミスを含めてもOK
# │   └─ （その他 *.R ファイルを自由に配置）
# │
# ├─ logs/                                   ← ★動作・解析ログ出力（自動生成可）
# │   ├─ browser_log_YYYYMMDD.txt
# │   └─ analysis_log_YYYYMMDD.txt
# │
# ├─ config/                                 ← 設定・スイッチ管理用
# │   └─ debug_targets.csv                   ← デバッグ対象定義（オプション）
# │
# ├─ R/                                      ← 関数定義群（オプション）
# │   ├─ debug_functions.R
# │   ├─ utils.R
# │   └─ preprocess_data.R
# │
# ├─ www/                                    ← Shiny用CSS・JS
# │   ├─ custom_tree.css
# │   └─ tree.css
# │
# └─ data_cache/                             ← 一時キャッシュ保存
# └─ cache_*.rds
# 【各フォルダの役割】
# フォルダ名	目的	内容例
# test_dir/	デバッグ対象のRスクリプトを入れる	sample1.R, sample2.R
# logs/	自動生成されるブラウザ停止・解析ログ	browser_log_20260107.txt
# config/	対象指定や実行フラグの保存	debug_targets.csv
# R/	関数群（独立モジュール）	utils.R など
# www/	UI カスタム用CSS	tree.css 等
# data_cache/	中間データ・進捗キャッシュ	cache_20260107_1010.rds
# 【ファイル間の関係】
# debugApp_configurable_devtoolsFull.R
# │
# ├── uses → test_dir/*.R
# │        （Styler, lintr, devtools::check/test の対象）
# │
# ├── logs/browser_log_*.txt
# │        （browser() 停止時に自動追記）
# │
# ├── config/debug_targets.csv
# │        （UI上で選択しない場合の対象指定リスト）
# │
# └── www/tree.css
# （UIの視覚カスタマイズ）
#
# 【動作フロー】
#setwd("C:/Users/user/Desktop/test7/debugTool7")
# setwd("C:/Users/user/Desktop/test7/debugTool7")
# library(shiny)
# runApp("test_dir/debugApp_configurable_devtoolsFull.R")
# ===============================================================
# DebugTool7 - devtools Full Mode（構文安定版）
# ===============================================================
library(shiny)
library(shinyTree)
library(DT)
library(lintr)
library(styler)
library(devtools)
library(plyr)
library(dplyr)

# ---------------------------------------------------------------
# 設定
# ---------------------------------------------------------------
enable_lintr <- TRUE
enable_styler <- TRUE
enable_safe_source <- TRUE
enable_devtools_check <- TRUE
enable_devtools_test <- TRUE

# ===============================================================
# UI定義
# ===============================================================
debugUI <- function(id) {
  ns <- NS(id)
  tagList(
    includeCSS("www/tree.css"),
    tabsetPanel(
      id = ns("tabs"),
      tabPanel("ファイル一覧",
               fluidRow(
                 column(12,
                        h4("ディレクトリ内ファイル一覧"),
                        DTOutput(ns("file_table"))
                 )
               )),
      tabPanel("ディレクトリツリー",
               fluidRow(
                 column(3,
                        actionButton(ns("run_debug"), "デバッグ実行", class = "btn-primary"),
                        actionButton(ns("reset_log"), "リセット", class = "btn-secondary"),
                        downloadButton(ns("save_csv"), "CSV保存")
                 ),
                 column(9,
                        shinyTree(ns("dir_tree"), checkbox = TRUE, search = TRUE)
                 )
               )),
      tabPanel("進捗状況",
               fluidRow(
                 column(12,
                        h4("処理進捗バー"),
                        uiOutput(ns("progress_ui")),
                        tags$hr(),
                        h4("実行ログ"),
                        verbatimTextOutput(ns("log_output"))
                 )
               )),
      tabPanel("デバッグ結果",
               fluidRow(
                 column(12,
                        h4("タスク結果一覧"),
                        DTOutput(ns("result_table"))
                 )
               ))
    )
  )
}

# ===============================================================
# SERVER定義
# ===============================================================
debugServer <- function(id, target_dir) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns
    rv <- reactiveValues(tree = NULL, files = NULL, log = character(), progress = 0, results = NULL)
    
    # ---- 安全ツリー構築 ----
    build_tree_safe <- function(path, depth = 0, limit = 5) {
      if (depth > limit) return(NULL)
      dirs <- list.dirs(path, recursive = FALSE, full.names = TRUE)
      dirs <- dirs[basename(dirs) != "." & basename(dirs) != ".."]
      files <- list.files(path, recursive = FALSE, full.names = TRUE)
      tree <- list()
      for (d in dirs) tree[[basename(d)]] <- build_tree_safe(d, depth + 1, limit)
      for (f in files) tree[[basename(f)]] <- ""
      tree
    }
    
    # ---- 初期ロード ----
    observe({
      all_files <- list.files(target_dir, recursive = TRUE, full.names = TRUE)
      if (length(all_files) == 0) return()
      rv$files <- data.frame(
        ファイル名 = basename(all_files),
        パス = all_files,
        サイズ = file.size(all_files),
        更新日時 = file.info(all_files)$mtime,
        stringsAsFactors = FALSE
      )
      rv$tree <- build_tree_safe(target_dir)
    })
    
    # ---- 表示出力 ----
    output$file_table <- renderDT({
      req(rv$files)
      datatable(rv$files, rownames = FALSE, options = list(pageLength = 10, scrollX = TRUE))
    })
    output$dir_tree <- renderTree(rv$tree)
    
    # ===============================================================
    # デバッグ実行
    # ===============================================================
    observeEvent(input$run_debug, {
      rv$results <- NULL
      rv$progress <- 0
      rv$log <- c("=== デバッグ実行開始 ===")
      
      selected_files <- get_selected(input$dir_tree, format = "names")
      if (length(selected_files) == 0) {
        showNotification("ファイルが選択されていません。", type = "warning")
        return()
      }
      
      full_paths <- normalizePath(file.path(target_dir, selected_files), mustWork = FALSE)
      rv$log <- c(rv$log, paste0("選択ファイル数: ", length(full_paths)))
      
      # ---- Styler / lintr / safe_source / devtools check/test ----
      results_list <- lapply(full_paths, function(f) {
        res <- list(file = basename(f), lintr = NA, styler = NA, safe_source = NA)
        
        # ---- lintr ----
        tryCatch({
          lints <- lintr::lint(f)
          if (length(lints) > 0) {
            lint_msgs <- sapply(lints, function(x) paste0("行", x$line_number, ": ", x$message))
            rv$log <- c(rv$log, paste0("【Lint警告】", basename(f), "\n", paste(lint_msgs, collapse = "\n")))
            res$lintr <- paste0("警告 ", length(lints))
          } else {
            res$lintr <- "OK"
          }
        }, error = function(e) {
          msg <- conditionMessage(e)
          rv$log <- c(rv$log, paste0("【Lintエラー】", basename(f), " → ", msg))
          res$lintr <- paste0("エラー: ", msg)
        })
        
        # ---- styler ----
        tryCatch({
          styler::style_file(f)
          res$styler <- "完了"
        }, error = function(e) {
          msg <- conditionMessage(e)
          line_hint <- regmatches(msg, regexpr(":[0-9]+:", msg))
          rv$log <- c(rv$log, paste0("【Styler失敗】", basename(f), " 行付近", line_hint, " → ", msg))
          res$styler <- paste0("エラー: ", msg)
        })
        
        # ---- safe_source ----
        tryCatch({
          sys.source(f, envir = new.env())
          res$safe_source <- "成功"
        }, error = function(e) {
          msg <- conditionMessage(e)
          rv$log <- c(rv$log, paste0("【実行エラー】", basename(f), " → ", msg))
          res$safe_source <- paste0("エラー: ", msg)
        })
        
        res
      })
      
      # ---- devtools check/test ----
      rv$log <- c(rv$log, "=== devtools::check/test 実行開始 ===")
      
      check_msg <- capture.output({
        tryCatch(devtools::check(target_dir, quiet = TRUE),
                 error = function(e) e$message)
      })
      test_msg <- capture.output({
        tryCatch(devtools::test(target_dir),
                 error = function(e) e$message)
      })
      
      rv$progress <- 100
      rv$log <- c(rv$log, "devtools チェック完了。全タスク終了。")
      
      # ---- 結果結合 ----
      file_df <- suppressWarnings(plyr::rbind.fill(lapply(results_list, as.data.frame)))
      devtools_df <- data.frame(
        file = "devtools_task",
        lintr = NA, styler = NA, safe_source = NA,
        check = ifelse(any(grepl("ERROR", check_msg)), "失敗", "成功"),
        test = ifelse(any(grepl("FAILED", test_msg)), "失敗", "成功"),
        stringsAsFactors = FALSE
      )
      rv$results <- suppressWarnings(plyr::rbind.fill(file_df, devtools_df))
      
      rv$log <- c(
        rv$log,
        "=== devtools::check 出力 ===",
        paste(check_msg, collapse = "\n"),
        "",
        "=== devtools::test 出力 ===",
        paste(test_msg, collapse = "\n"),
        "",
        "全ファイル解析完了"
      )
    })
    
    # ===============================================================
    # 出力レンダリング
    # ===============================================================
    output$progress_ui <- renderUI({
      req(rv$progress)
      div(
        style = "margin-bottom:10px;",
        h5(paste0("現在の進捗率: ", rv$progress, "%")),
        div(style = "width: 100%; background-color: #e0e0e0; height: 24px; border-radius: 8px;",
            div(style = paste0(
              "width:", rv$progress, "%; height:100%; background-color:#4CAF50; border-radius:8px;"
            )))
      )
    })
    
    output$log_output <- renderText({
      req(rv$log)
      paste(rv$log, collapse = "\n")
    })
    
    output$result_table <- renderDT({
      req(rv$results)
      datatable(rv$results, filter = "top", options = list(pageLength = 10, scrollX = TRUE))
    })
    
    # ===============================================================
    # CSV保存・ログリセット
    # ===============================================================
    output$save_csv <- downloadHandler(
      filename = function() {
        paste0("debug_results_", format(Sys.time(), "%Y%m%d_%H%M%S"), ".csv")
      },
      content = function(file) {
        write.csv(rv$results, file, row.names = FALSE, fileEncoding = "UTF-8")
      }
    )
    
    observeEvent(input$reset_log, {
      rv$log <- character()
      rv$progress <- 0
      showNotification("ログと進捗をリセットしました。", type = "message")
    })
  })
}

# ===============================================================
# アプリ起動
# ===============================================================
ui <- fluidPage(
  titlePanel("DebugTool7 - devtools Full Mode (構文安定版)"),
  debugUI("debug_module")
)

server <- function(input, output, session) {
  debugServer("debug_module", target_dir = "C:/Users/user/Desktop/test7/debugTool7/test_dir")
}

shinyApp(ui, server)


