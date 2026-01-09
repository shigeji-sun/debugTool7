# C:/Users/user/Desktop/test7/debugTool7/debugModuleShinyApp_withDevtools.R
# ===============================================================
# debugModuleShinyApp_withDevtools.R
# Shiny 完全版サンプル: 4タブ統合 debug モジュール + devtools
# ===============================================================
# install.packages(c("shiny", "shinyTree", "DT", "lintr", "styler", "devtools"))
# Shiny アプリの起動
# source("debugModuleShinyApp_withDevtools.R")
# または RStudio の「Run App」ボタンで直接起動可能
library(shiny)
library(shinyTree)
library(DT)
library(lintr)
library(styler)
library(tools)
library(devtools)

# ===============================================================
# UI モジュール
# ===============================================================
debugModuleUI <- function(id) {
  ns <- NS(id)

  tagList(
    includeCSS("../assets/tree_style.css"), # カスタムツリー用CSS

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

    # ---------- ディレクトリ・ファイル取得 ----------
    observe({
      all_files <- list.files(path = target_dir, recursive = TRUE, full.names = TRUE)
      rv$files <- data.frame(
        ファイル名 = basename(all_files),
        パス = all_files,
        サイズ = file.size(all_files),
        更新日時 = file.info(all_files)$mtime,
        stringsAsFactors = FALSE
      )

      build_tree <- function(path) {
        dirs <- list.dirs(path, recursive = FALSE, full.names = TRUE)
        files <- list.files(path, recursive = FALSE, full.names = TRUE)
        tree <- list()
        for (d in dirs) tree[[basename(d)]] <- build_tree(d)
        for (f in files) tree[[basename(f)]] <- basename(f)
        tree
      }
      rv$tree <- build_tree(target_dir)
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
        tags$div(
          style = "width: 100%; background-color: #ddd;",
          tags$div(style = paste0("width:", rv$progress, "%; background-color: #4CAF50; height: 20px;"))
        )
      )
    })

    output$log_output <- renderText({
      paste(rv$log, collapse = "\n")
    })

    # ---------- デバッグタスク実行 ----------
    observeEvent(input$dir_tree, {
      selected_files <- get_selected(input$dir_tree, format = "names")
      rv$log <- c(rv$log, paste0("選択ファイル数: ", length(selected_files)))

      # 個別ファイルタスク
      file_results <- lapply(selected_files, function(f) {
        res <- list(file = f, lintr = NA, styler = NA, safe_source = NA)

        tryCatch(
          {
            res$lintr <- if (length(lintr::lint(f)) == 0) "OK" else "警告"
          },
          error = function(e) res$lintr <- paste0("エラー: ", e$message)
        )

        tryCatch(
          {
            styler::style_file(f)
            res$styler <- "完了"
          },
          error = function(e) res$styler <- paste0("エラー: ", e$message)
        )

        tryCatch(
          {
            sys.source(f, envir = new.env())
            res$safe_source <- "成功"
          },
          error = function(e) res$safe_source <- paste0("エラー: ", e$message)
        )

        rv$log <- c(rv$log, paste0("処理: ", f, " -> lintr=", res$lintr, ", styler=", res$styler, ", safe_source=", res$safe_source))
        rv$progress <- floor((which(selected_files == f) / length(selected_files)) * 50)
        res
      })

      # devtools タスク（ディレクトリ単位）
      devtools_results <- list(check = NA, test = NA)
      tryCatch(
        {
          rv$log <- c(rv$log, "devtools::check() 実行中...")
          check_res <- devtools::check(path = target_dir, quiet = TRUE)
          devtools_results$check <- "成功"
        },
        error = function(e) {
          devtools_results$check <- paste0("エラー: ", e$message)
        }
      )

      tryCatch(
        {
          rv$log <- c(rv$log, "devtools::test() 実行中...")
          test_res <- devtools::test(path = target_dir)
          devtools_results$test <- "成功"
        },
        error = function(e) {
          devtools_results$test <- paste0("エラー: ", e$message)
        }
      )

      rv$progress <- 100
      rv$log <- c(rv$log, paste0("devtools::check -> ", devtools_results$check))
      rv$log <- c(rv$log, paste0("devtools::test -> ", devtools_results$test))

      # 結果統合
      file_df <- if (length(file_results) > 0) do.call(rbind, lapply(file_results, as.data.frame)) else NULL
      devtools_df <- data.frame(
        file = "devtools_task",
        lintr = NA,
        styler = NA,
        safe_source = NA,
        check = devtools_results$check,
        test = devtools_results$test,
        stringsAsFactors = FALSE
      )

      rv$debug_results <- if (!is.null(file_df)) {
        cbind(file_df, check = NA, test = NA) %>% rbind(devtools_df)
      } else {
        devtools_df
      }
    })

    # ---------- デバッグ結果表示 ----------
    output$debug_result_table <- renderDT({
      req(rv$debug_results)
      datatable(rv$debug_results, rownames = FALSE)
    })
  })
}

# ===============================================================
# Shiny アプリ本体
# ===============================================================
ui <- fluidPage(
  titlePanel("Debug Tool Shiny Sample with devtools"),
  debugModuleUI("debug1")
)

server <- function(input, output, session) {
  debugModuleServer("debug1", target_dir = ".")
}

shinyApp(ui, server)
