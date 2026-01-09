#C:/Users/user/Desktop/test7/debugTool7/debugApp_configurable.R
# フォルダ構成の最終確認

# ディレクトリ構造を次のように整理してください：
# C:/Users/user/Desktop/test7/debugTool7/
#   │
# ├─ debugApp_configurable_devtoolsFull.R      ←（今回の新ファイル：メインアプリ）
# │
# ├─ test_dir/                                 ← デバッグ対象ディレクトリ
# │   ├─ sample1.R
# │   ├─ sample2.R
# │   └─ ...（任意のRファイル）
# │
# └─ www/
#   └─ tree.css                              ← jsTree 表示用スタイル
# 必要パッケージの確認・再インストール（推奨）
# 
# このアプリでは複数の開発支援系パッケージを同時に使用します。
# 以下のパッケージを最新版にそろえておくことで、実行時エラーを防ぎます。
# 
# install.packages(c("shiny", "shinyTree", "DT", "lintr", "styler", "devtools", "plyr", "dplyr", "lubridate"))

#実行方法：source("debugApp_configurable.R", local = TRUE)
# ===============================================================
# debugApp_configurable.R
# Shiny デバッグツール（外部設定対応・短縮名最終版）
# ===============================================================
library(plyr)
library(shiny)
library(shinyTree)
library(DT)
library(lintr)
library(styler)
library(devtools)


# ---- 設定ファイル読み込み ----
config_path <- "config/config.csv"
if (!file.exists(config_path)) stop("設定ファイルが見つかりません: ", config_path)

config_data <- read.csv(config_path, comment.char = "#", stringsAsFactors = FALSE)
cfg <- setNames(as.list(config_data$値), config_data$項目)

# ---- 設定パラメータを変数化 ----
target_dir <- cfg$target_dir
max_depth <- as.numeric(cfg$max_depth)
enable_lintr <- as.logical(cfg$enable_lintr)
enable_styler <- as.logical(cfg$enable_styler)
enable_safe_source <- as.logical(cfg$enable_safe_source)
enable_devtools_check <- as.logical(cfg$enable_devtools_check)
enable_devtools_test <- as.logical(cfg$enable_devtools_test)

# ---- テスト用フォルダ・サンプル作成 ----
if (!dir.exists(target_dir)) dir.create(target_dir)
if (!file.exists(file.path(target_dir, "sample1.R")))
  writeLines("x <- 1:5\nmean(x)", file.path(target_dir, "sample1.R"))
if (!file.exists(file.path(target_dir, "sample2.R")))
  writeLines("y <- rnorm(10)\nsummary(y)", file.path(target_dir, "sample2.R"))

# ===============================================================
# UI（進捗・ログ・結果表示対応版）
# ===============================================================
debugUI <- function(id) {
  ns <- NS(id)
  tagList(
    includeCSS("www/tree.css"),
    tabsetPanel(
      id = ns("tabs"),
      
      # ---- タブ1: ファイル一覧 ----
      tabPanel("ファイル一覧",
               fluidRow(
                 column(12,
                        h4("ディレクトリ内ファイル一覧"),
                        DTOutput(ns("file_table"))
                 )
               )),
      
      # ---- タブ2: ディレクトリツリー ----
      tabPanel("ディレクトリツリー",
               fluidRow(
                 column(3,
                        actionButton(ns("run_debug"), "デバッグ実行", class = "btn-primary")
                 ),
                 column(9,
                        shinyTree(ns("dir_tree"), checkbox = TRUE, search = TRUE)
                 )
               )),
      
      # ---- タブ3: 進捗状況 ----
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
      
      # ---- タブ4: デバッグ結果 ----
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
# SERVER
# ===============================================================
debugServer <- function(id, target_dir) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns
    rv <- reactiveValues(tree = NULL, files = NULL, log = character(), progress = 0, results = NULL)
    
    # ---- 再帰安全なツリー構築（安全深度付き） ----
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
    
    # ---- ファイル一覧・ディレクトリツリー ----
    output$file_table <- renderDT({
      req(rv$files)
      datatable(rv$files, rownames = FALSE, options = list(pageLength = 10, scrollX = TRUE))
    })
    output$dir_tree <- renderTree(rv$tree)
    
    # ===============================================================
    # デバッグ実行処理
    # ===============================================================
    observeEvent(input$run_debug, {
      rv$results <- NULL
      rv$progress <- 0
      rv$log <- character()
      
      selected_files <- get_selected(input$dir_tree, format = "names")
      if (length(selected_files) == 0) {
        showNotification("ファイルが選択されていません。", type = "warning")
        return()
      }
      
      full_paths <- normalizePath(file.path(target_dir, selected_files), mustWork = FALSE)
      rv$log <- c(rv$log, paste0("選択ファイル数: ", length(full_paths)))
      
      # ---- 各ファイルに対して lintr, styler, safe_source ----
      results <- lapply(seq_along(full_paths), function(i) {
        f <- full_paths[i]
        res <- list(file = basename(f), lintr = NA, styler = NA, safe_source = NA)
        
        if (enable_lintr)
          tryCatch({ res$lintr <- if (length(lintr::lint(f)) == 0) "OK" else "警告" },
                   error = function(e) res$lintr <- paste0("エラー: ", e$message))
        
        if (enable_styler)
          tryCatch({ styler::style_file(f); res$styler <- "完了" },
                   error = function(e) res$styler <- paste0("エラー: ", e$message))
        
        if (enable_safe_source)
          tryCatch({ sys.source(f, envir = new.env()); res$safe_source <- "成功" },
                   error = function(e) res$safe_source <- paste0("エラー: ", e$message))
        
        rv$progress <- floor(i / length(full_paths) * 50)
        rv$log <- c(rv$log, paste0("処理: ", basename(f), " -> ", res$lintr, "/", res$styler, "/", res$safe_source))
        res
      })
      
      # ---- devtools check/test ----
      devtools_results <- list(check = NA, test = NA)
      if (enable_devtools_check)
        tryCatch({
          devtools::check(path = target_dir, quiet = TRUE)
          devtools_results$check <- "成功"
        }, error = function(e) devtools_results$check <- paste0("エラー: ", e$message))
      if (enable_devtools_test)
        tryCatch({
          devtools::test(path = target_dir)
          devtools_results$test <- "成功"
        }, error = function(e) devtools_results$test <- paste0("エラー: ", e$message))
      
      rv$progress <- 100
      
      # ---- 結果統合 ----
      file_df <- plyr::rbind.fill(lapply(results, as.data.frame))
      devtools_df <- data.frame(
        file = "devtools_task",
        lintr = NA, styler = NA, safe_source = NA,
        check = devtools_results$check, test = devtools_results$test,
        stringsAsFactors = FALSE
      )
      
      # 列そろえ
      for (col in c("lintr", "styler", "safe_source", "check", "test")) {
        if (!col %in% names(file_df)) file_df[[col]] <- NA
        if (!col %in% names(devtools_df)) devtools_df[[col]] <- NA
      }
      
      file_df[] <- lapply(file_df, as.character)
      devtools_df[] <- lapply(devtools_df, as.character)
      
      rv$results <- suppressWarnings(plyr::rbind.fill(file_df, devtools_df))
      rv$log <- c(rv$log, "全タスク完了。結果が更新されました。")
    })
    
    # ===============================================================
    # 出力レンダリング部（進捗・ログ・結果）
    # ===============================================================
    
    output$progress_ui <- renderUI({
      req(rv$progress)
      div(
        style = "margin-bottom:10px;",
        h5(paste0("現在の進捗率: ", rv$progress, "%")),
        div(
          style = "width: 100%; background-color: #e0e0e0; height: 24px; border-radius: 8px;",
          div(
            style = paste0(
              "width:", rv$progress, "%; height:100%; background-color:#4CAF50; border-radius:8px;"
            )
          )
        )
      )
    })
    
    output$log_output <- renderText({
      req(rv$log)
      paste(rv$log, collapse = "\n")
    })
    
    output$result_table <- DT::renderDT({
      req(rv$results)
      datatable(
        rv$results,
        filter = "top",
        options = list(pageLength = 10, scrollX = TRUE)
      )
    })
  })
}

# ===============================================================
# APP 本体
# ===============================================================
ui <- fluidPage(
  titlePanel("Debug Tool App - Configurable Final Version"),
  debugUI("debug1")
)
server <- function(input, output, session) {
  debugServer("debug1", target_dir = target_dir)
}
shinyApp(ui, server)
