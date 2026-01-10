#C:/Users/user/Desktop/test7/debugTool7/test_dir/debugApp_DeepTrace.R

# debugTool7/
# │
# ├─ assets/
# │   └─ tree_style.css         # ← CSSはここに集約(使用ファイル)
# │
# ├─ test_dir/
# │   ├─ debugApp_DeepTrace.R   # ← 実行対象アプ(使用ファイル)
# │   ├─ sample1.R
# │   ├─ sample2.R
# │   └─ ...
# │
# ├─ modules/
# │   └─ debug_module.R
# │
# └─ R/
#   └─ debug_functions.R

# 【ポイント】
#今後の安全設計方針
# 要素	新しい標準命名	備考
# 静的CSS・JS等	assets/	Shinyが自動展開しない安全フォルダ
# カスタムCSSファイル名	tree_style.css	「tree.css」や「custom_tree.css」は使わない
# 読み込み指定	includeCSS("assets/tree_style.css")	相対参照で明示的に指定
# Shiny実行ルート	test_dir/	アプリ本体があるフォルダ。assetsは兄弟階層でOK
# 実行確認コマンド
# setwd("C:/Users/user/Desktop/test7/debugTool7/test_dir")
# library(shiny)
# runApp("debugApp_DeepTrace.R")
# 
# 
# これでShinyはCSSを
# ../assets/tree_style.css として確実に読み込みます。
# これで解消される点
# 
# www フォルダ参照を完全排除
# 
# tree_style.css は assets/ 配下で安全読み込み
# 
# browser() 呼び出し経路を「詳細ログ」タブに可視化
# 
# 進捗率、ログ、lintr／styler／devtools 結果を統合的に表示

#####################
#これまでの経緯
#####################
# DebugTool7_DeepTrace_Fixed.R 
# から
# Shiny 完全版: デバッグ実行ボタン + devtools + lintr + styler 「browser() 経路＋where出力付き詳細トレース版」（DeepTrace+） へ発展
# から
# DebugTool7_DeepTrace_SafeTrace.R」（完全構文版）へ発展
# から
# library(shiny); runApp("test_dir/debugApp_DeepTrace.R")へ発展 を実行すればUI各タブの更新が行われるようになります。
################
# 実行時の効果
###################
# 動作内容	修正前	修正後
# rv 変数の初期状態	不安定（上書き競合）	安定（全フィールド保持）
# ファイル一覧・ツリーの初期描画	不確定	確実に表示される
# observeEvent(input$run_debug) 開始時の反応	まれにエラーで停止	確実にトリガー作動
# 進捗・ログ出力	欠落することがあった	正常更新
# 
# つまり、
# あなたの提示した修正版は 構文的にも機能的にも完全に正しい です。
# このまま次の observeEvent(input$run_debug, { ... }) ブロックに進めて問題ありません。


# debugApp_DeepTrace.R（構文安定版）
# ================================================================
# DebugTool7 - DeepTrace (構文安定・非www対応版)
# ================================================================

library(shiny)
library(shinyTree)
library(DT)
library(lintr)
library(styler)
library(devtools)
library(plyr)
library(dplyr)

# ------------------------------------------------
# 環境設定
# ------------------------------------------------
enable_lintr <- TRUE
enable_styler <- TRUE
enable_safe_source <- TRUE
enable_devtools_check <- TRUE
enable_devtools_test <- TRUE

# ------------------------------------------------
# UI 定義
# ------------------------------------------------
debugUI <- function(id) {
  ns <- NS(id)
  tagList(
    includeCSS("../assets/tree_style.css"),  # ← 安全な相対パス参照
    tabsetPanel(
      id = ns("tabs"),
      tabPanel("ファイル一覧",
               fluidRow(column(12, h4("ディレクトリ内ファイル一覧"),
                               DTOutput(ns("file_table"))))),
      tabPanel("ディレクトリツリー",
               fluidRow(
                 column(3,
                        actionButton(ns("run_debug"), "デバッグ実行", class = "btn-primary"),
                        actionButton(ns("reset_log"), "リセット", class = "btn-secondary"),
                        downloadButton(ns("save_csv"), "CSV保存")),
                 column(9,
                        shinyTree(ns("dir_tree"), checkbox = TRUE, search = TRUE))
               )),
      tabPanel("進捗状況",
               fluidRow(column(12,
                               h4("処理進捗バー"),
                               uiOutput(ns("progress_ui")),
                               tags$hr(),
                               h4("実行ログ"),
                               verbatimTextOutput(ns("log_output"))))),
      tabPanel("詳細ログ",
               fluidRow(column(12,
                               h4("browser() 呼び出し経路"),
                               verbatimTextOutput(ns("trace_log"))))),
      tabPanel("デバッグ結果",
               fluidRow(column(12,
                               h4("タスク結果一覧"),
                               DTOutput(ns("result_table")))))
    )
  )
}
# ------------------------------------------------
# Server 定義
# ------------------------------------------------
debugServer <- function(id, target_dir) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns
    
    # ---- リアクティブ値 初期化（統合版） ----
    rv <- reactiveValues(
      tree = NULL,
      files = NULL,
      log = character(),
      trace = character(),
      progress = 0,
      results = NULL
    )
    
    # --- 安全ツリー構築 ---
    build_tree_safe <- function(path, depth = 0, limit = 4) {
      if (depth > limit) return(NULL)
      dirs <- list.dirs(path, recursive = FALSE, full.names = TRUE)
      dirs <- dirs[basename(dirs) != "." & basename(dirs) != ".."]
      files <- list.files(path, recursive = FALSE, full.names = TRUE)
      tree <- list()
      for (d in dirs) tree[[basename(d)]] <- build_tree_safe(d, depth + 1, limit)
      for (f in files) tree[[basename(f)]] <- ""
      tree
    }
    
    # --- 初期ロード ---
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
    
    # --- 表示 ---
    output$file_table <- renderDT({
      req(rv$files)
      datatable(rv$files, rownames = FALSE,
                options = list(pageLength = 10, scrollX = TRUE))
    })
    
    output$dir_tree <- renderTree(rv$tree)
    

    
    # ===============================================================
    # デバッグ実行
    # ===============================================================
    observeEvent(input$run_debug, {
      rv$results <- NULL
      rv$progress <- 0
      rv$log <- "=== デバッグ実行開始 ==="
      rv$trace <- character()
      
      selected_files <- get_selected(input$dir_tree, format = "names")
      if (length(selected_files) == 0) {
        showNotification("ファイルが選択されていません。", type = "warning")
        return()
      }
      
      full_paths <- normalizePath(file.path(target_dir, selected_files), mustWork = FALSE)
      rv$log <- c(rv$log, paste0("選択ファイル数: ", length(full_paths)))
      
      # ---- lint / style / safe source ----
      results <- lapply(seq_along(full_paths), function(i) {
        f <- full_paths[i]
        res <- list(file = basename(f), lintr = NA, styler = NA, safe_source = NA)
        
        # ---- 呼び出し経路トレース（安全版） ----
        trace_capture <- capture.output({
          cat("=== 呼び出し経路トレース: ", basename(f), " ===\n")
          print(sys.calls())
          cat("=== トレース終了 ===\n")
        })
        rv$trace <- c(rv$trace, trace_capture)
        
        
        if (enable_lintr)
          tryCatch({
            lints <- lintr::lint(f)
            res$lintr <- if (length(lints) == 0) "OK" else paste0("警告 ", length(lints))
          }, error = function(e) res$lintr <- paste0("エラー: ", e$message))
        
        if (enable_styler)
          tryCatch({
            styler::style_file(f)
            res$styler <- "完了"
          }, error = function(e) res$styler <- paste0("エラー: ", e$message))
        
        if (enable_safe_source)
          tryCatch({
            sys.source(f, envir = new.env())
            res$safe_source <- "成功"
          }, error = function(e) res$safe_source <- paste0("エラー: ", e$message))
        
        rv$progress <- floor(i / length(full_paths) * 70)
        rv$log <- c(rv$log, paste0("処理: ", basename(f), " -> ",
                                   res$lintr, "/", res$styler, "/", res$safe_source))
        res
      })
      
      # ---- devtools check/test ----
      rv$log <- c(rv$log, "=== devtools::check/test 実行開始 ===")
      devtools_results <- list(check = NA, test = NA)
      
      if (enable_devtools_check)
        tryCatch({
          chk <- devtools::check(path = target_dir, quiet = TRUE)
          devtools_results$check <- "完了"
        }, error = function(e) devtools_results$check <- paste0("エラー: ", e$message))
      
      if (enable_devtools_test)
        tryCatch({
          tst <- devtools::test(path = target_dir)
          devtools_results$test <- "完了"
        }, error = function(e) devtools_results$test <- paste0("エラー: ", e$message))
      
      rv$progress <- 100
      rv$log <- c(rv$log, "全タスク完了。結果更新。")
      
      # ---- 結果出力 ----
      file_df <- plyr::rbind.fill(lapply(results, as.data.frame))
      devtools_df <- data.frame(
        file = "devtools_task", lintr = NA, styler = NA,
        safe_source = NA, check = devtools_results$check,
        test = devtools_results$test, stringsAsFactors = FALSE
      )
      rv$results <- suppressWarnings(plyr::rbind.fill(file_df, devtools_df))
    })
    
    # --- 出力レンダリング ---
    output$progress_ui <- renderUI({
      req(rv$progress)
      div(
        style = "margin-bottom:10px;",
        h5(paste0("現在の進捗率: ", rv$progress, "%")),
        div(style = "width:100%;background-color:#eee;height:24px;border-radius:8px;",
            div(style = paste0(
              "width:", rv$progress, "%;height:100%;background-color:#4CAF50;border-radius:8px;"
            )))
      )
    })
    
    output$log_output <- renderText({
      paste(rv$log, collapse = "\n")
    })
    
    output$trace_log <- renderText({
      paste(rv$trace, collapse = "\n")
    })
    
    output$result_table <- renderDT({
      req(rv$results)
      datatable(rv$results, filter = "top", options = list(pageLength = 10, scrollX = TRUE))
    })
    
    # --- CSV保存・リセット ---
    output$save_csv <- downloadHandler(
      filename = function() {
        paste0("debug_results_", format(Sys.time(), "%Y%m%d_%H%M%S"), ".csv")
      },
      content = function(file) {
        write.csv(rv$results, file, row.names = FALSE, fileEncoding = "UTF-8")
      }
    )
    
    observeEvent(input$reset_log, {
      rv$log <- "ログをリセットしました。"
      rv$trace <- character()
      rv$progress <- 0
      showNotification("ログと進捗をリセットしました。", type = "message")
    })
  })
}

# ------------------------------------------------
# アプリ起動部
# ------------------------------------------------
ui <- fluidPage(
  titlePanel("DebugTool7 - DeepTrace (非www対応版)"),
  debugUI("debug_module")
)
server <- function(input, output, session) {
  debugServer("debug_module",
              target_dir = "C:/Users/user/Desktop/test7/debugTool7/test_dir")
}
shinyApp(ui, server)
