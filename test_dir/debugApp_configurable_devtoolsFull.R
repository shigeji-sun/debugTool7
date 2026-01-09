# C:/Users/user/Desktop/test7/debugTool7/debugApp_configurable_devtoolsFull.R

# ===============================================================
# DebugApp Configurable - Full DevTools Integration Version
# ===============================================================

library(shiny)
library(shinyTree)
library(DT)
library(lintr)
library(styler)
library(devtools)
library(plyr)
library(dplyr)

# ===============================================================
# 設定項目
# ===============================================================
enable_lintr <- TRUE
enable_styler <- TRUE
enable_safe_source <- TRUE
enable_devtools_check <- TRUE
enable_devtools_test <- TRUE

# ===============================================================
# UI
# ===============================================================
debugUI <- function(id) {
  ns <- NS(id)
  tagList(
    includeCSS("www/tree.css"),
    tabsetPanel(
      id = ns("tabs"),

      # ---- ファイル一覧 ----
      tabPanel(
        "ファイル一覧",
        fluidRow(
          column(
            12,
            h4("ディレクトリ内ファイル一覧"),
            DTOutput(ns("file_table"))
          )
        )
      ),

      # ---- ディレクトリツリー ----
      tabPanel(
        "ディレクトリツリー",
        fluidRow(
          column(
            3,
            actionButton(ns("run_debug"), "デバッグ実行", class = "btn-primary"),
            actionButton(ns("reset_log"), "リセット", class = "btn-secondary"),
            downloadButton(ns("save_csv"), "CSV保存")
          ),
          column(
            9,
            shinyTree(ns("dir_tree"), checkbox = TRUE, search = TRUE)
          )
        )
      ),

      # ---- 進捗状況 ----
      tabPanel(
        "進捗状況",
        fluidRow(
          column(
            12,
            h4("処理進捗バー"),
            uiOutput(ns("progress_ui")),
            tags$hr(),
            h4("実行ログ"),
            verbatimTextOutput(ns("log_output"))
          )
        )
      ),

      # ---- デバッグ結果 ----
      tabPanel(
        "デバッグ結果",
        fluidRow(
          column(
            12,
            h4("タスク結果一覧"),
            DTOutput(ns("result_table"))
          )
        )
      )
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

    # ---- 安全ツリー構築 ----
    build_tree_safe <- function(path, depth = 0, limit = 5) {
      if (depth > limit) {
        return(NULL)
      }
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
      if (length(all_files) == 0) {
        return()
      }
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
      rv$log <- character()

      selected_files <- get_selected(input$dir_tree, format = "names")
      if (length(selected_files) == 0) {
        showNotification("ファイルが選択されていません。", type = "warning")
        return()
      }

      full_paths <- normalizePath(file.path(target_dir, selected_files), mustWork = FALSE)
      rv$log <- c(rv$log, paste0("選択ファイル数: ", length(full_paths)))

      # ---- 各ファイル lintr/styler/safe_source ----
      results <- lapply(seq_along(full_paths), function(i) {
        f <- full_paths[i]
        res <- list(file = basename(f), lintr = NA, styler = NA, safe_source = NA)
        if (enable_lintr) {
          tryCatch(
            {
              lints <- lintr::lint(f)
              res$lintr <- if (length(lints) == 0) "OK" else paste0("警告 ", length(lints))
            },
            error = function(e) res$lintr <- paste0("エラー: ", e$message)
          )
        }
        if (enable_styler) {
          tryCatch(
            {
              styler::style_file(f)
              res$styler <- "完了"
            },
            error = function(e) res$styler <- paste0("エラー: ", e$message)
          )
        }
        if (enable_safe_source) {
          tryCatch(
            {
              sys.source(f, envir = new.env())
              res$safe_source <- "成功"
            },
            error = function(e) res$safe_source <- paste0("エラー: ", e$message)
          )
        }

        rv$progress <- floor(i / length(full_paths) * 50)
        rv$log <- c(rv$log, paste0("処理: ", basename(f), " -> ", res$lintr, "/", res$styler, "/", res$safe_source))
        res
      })

      # ---- devtools check/test ----
      rv$log <- c(rv$log, "devtools チェック開始...")
      devtools_results <- list(check = NA, test = NA)

      if (enable_devtools_check) {
        tryCatch(
          {
            chk <- devtools::check(path = target_dir, quiet = TRUE)
            # check() の結果 summary 抽出
            log_lines <- readLines(chk$log_file)
            warn_count <- sum(grepl("WARNING", log_lines))
            note_count <- sum(grepl("NOTE", log_lines))
            err_count <- sum(grepl("ERROR", log_lines))
            devtools_results$check <- paste0("OK (E:", err_count, " W:", warn_count, " N:", note_count, ")")
          },
          error = function(e) devtools_results$check <- paste0("エラー: ", e$message)
        )
      }

      if (enable_devtools_test) {
        tryCatch(
          {
            test_res <- devtools::test(path = target_dir)
            devtools_results$test <- paste0("Tests: ", test_res$n, " 実行, 失敗: ", test_res$n_fail)
          },
          error = function(e) devtools_results$test <- paste0("エラー: ", e$message)
        )
      }

      rv$progress <- 100
      rv$log <- c(rv$log, "devtools チェック完了。全タスク終了。")

      # ---- 結果結合 ----
      file_df <- plyr::rbind.fill(lapply(results, as.data.frame))
      devtools_df <- data.frame(
        file = "devtools_task",
        lintr = NA, styler = NA, safe_source = NA,
        check = devtools_results$check, test = devtools_results$test,
        stringsAsFactors = FALSE
      )
      for (col in c("lintr", "styler", "safe_source", "check", "test")) {
        if (!col %in% names(file_df)) file_df[[col]] <- NA
        if (!col %in% names(devtools_df)) devtools_df[[col]] <- NA
      }
      file_df[] <- lapply(file_df, as.character)
      devtools_df[] <- lapply(devtools_df, as.character)
      rv$results <- suppressWarnings(plyr::rbind.fill(file_df, devtools_df))
    })

    # ===============================================================
    # 出力レンダリング
    # ===============================================================
    output$progress_ui <- renderUI({
      req(rv$progress)
      div(
        style = "margin-bottom:10px;",
        h5(paste0("現在の進捗率: ", rv$progress, "%")),
        div(
          style = "width: 100%; background-color: #e0e0e0; height: 24px; border-radius: 8px;",
          div(style = paste0(
            "width:", rv$progress, "%; height:100%; background-color:#4CAF50; border-radius:8px;"
          ))
        )
      )
    })

    output$log_output <- renderText({
      req(rv$log)
      paste(rv$log, collapse = "\n")
    })

    output$result_table <- renderDT({
      req(rv$results)
      datatable(rv$results,
        filter = "top",
        options = list(pageLength = 10, scrollX = TRUE)
      )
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
# APP 起動
# ===============================================================
ui <- fluidPage(
  titlePanel("Debug Tool - Full DevTools Integration"),
  debugUI("debug_module")
)

server <- function(input, output, session) {
  debugServer("debug_module", target_dir = "C:/Users/user/Desktop/test7/debugTool7/test_dir")
}

shinyApp(ui, server)
