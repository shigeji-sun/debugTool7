#C:/Users/user/Desktop/test7/debugTool7/DebugTool7_Final_Full.R
# 設計上のポイント（短く）
# 8タブを維持（ファイル一覧 / ディレクトリツリー / Lint / Test / Check / Style / 進捗 / ログ）
# lintr 呼び出しは v3 系と v2 系へ柔軟対応（linters_with_defaults() → フォールバックで with_defaults()）
# styler は「安全モード（dry=TRUE）」→ エラーでも停止しない tryCatch 実装。成功すれば差分を提示。
# shinyTree は UI 側で types = TRUE を指定、サーバーで renderTree() にツリーデータを返す（フォルダ／ファイルのアイコン属性付き）
# 実行状態は statusRV に格納、UI に即時反映（進行中 / 成功 / エラー が明確）
# すべてのログは logRV に蓄積され、ログタブで DataTable 表示
# 「自動デバッグ」ボタンで Lint → Test → Check → Style を順次実行（各ステップが完了／失敗をログ＆ステータスで表示）
# UTF-8（BOMなし）で保存してください
# 以下を丸ごとコピペしてファイル名 DebugTool7_Final_Full.R として保存、setwd() を作業フォルダに合わせてから runApp("DebugTool7_Final_Full.R") で実行してください。


###################################################
# File: DebugTool7_Final_Full.R
# Save as UTF-8 (BOMなし)
#shinyモード確認：Run App
# Usage:
# setwd("C:/Users/user/Desktop/test7/debugTool7")
# shiny::runApp("DebugTool7_Final_Full.R")
###################################################
library(shiny)
library(shinyjs)
library(shinyWidgets)
library(DT)
library(dplyr)
library(lubridate)
library(ggplot2)
library(plotly)
library(lintr)
library(testthat)
library(styler)
# devtools/check will be invoked via R CMD check (system2)

# -------------------------
# Helper: logging & status
# -------------------------
log_append <- function(rv, module, level = "INFO", message = "") {
  now <- format(Sys.time(), "%Y-%m-%d %H:%M:%S")
  newrow <- data.frame(time = now, module = module, level = level, message = as.character(message), stringsAsFactors = FALSE)
  rv$logs <- rbind(newrow, rv$logs)
}

status_set <- function(rv, name, state, message = "") {
  # state: "idle", "running", "success", "error"
  rv$status[[name]] <- list(state = state, message = message, time = Sys.time())
}

# -------------------------
# Helper: build directory tree for shinyTree
# -------------------------
build_tree <- function(path = ".") {
  # returns a nested named list with attributes for shinyTree
  items <- list.files(path = path, all.files = FALSE, full.names = FALSE, no.. = TRUE)
  res <- list()
  for (it in sort(items)) {
    full <- file.path(path, it)
    if (dir.exists(full)) {
      subtree <- build_tree(full)
      attr(subtree, "sticon") <- "jstree-folder"
      # give a label and children
      res[[it]] <- subtree
    } else {
      node <- NA
      attr(node, "sttype") <- "file"
      attr(node, "sticon") <- "jstree-file"
      res[[it]] <- node
    }
  }
  res
}

# -------------------------
# UI
# -------------------------
ui <- fluidPage(
  useShinyjs(),
  shiny::tags$head(
    # Windows-like tree CSS and small tweaks
    tags$style(HTML("
      .shiny-tree { background-color: #FFFFFF; border: 1px solid #D0D0D0; border-radius: 6px; padding: 6px; font-family: 'Segoe UI', sans-serif; font-size: 13px; color: #222; max-height: 600px; overflow:auto; }
      .shiny-tree .jstree-anchor { padding-left: 4px; }
      .shiny-tree .jstree-icon { background-size: 16px 16px !important; }
      .jstree-default .jstree-folder > .jstree-anchor > .jstree-icon { background-image: url('https://raw.githubusercontent.com/google/material-design-icons/master/flat/svg/folder_black_24dp.svg') !important; }
      .jstree-default .jstree-file > .jstree-anchor > .jstree-icon { background-image: url('https://raw.githubusercontent.com/google/material-design-icons/master/flat/svg/insert_drive_file_black_24dp.svg') !important; }
      .status-box { padding: 6px; border-radius:6px; margin-bottom:6px; }
      .status-idle { background:#f1f1f1; color:#333; }
      .status-running { background:#fff3cd; color:#856404; }
      .status-success { background:#d4edda; color:#155724; }
      .status-error { background:#f8d7da; color:#721c24; }
    "))
  ),
  titlePanel("DebugTool7 — Final Full (Lint/Test/Check/Style/Auto)"),
  sidebarLayout(
    sidebarPanel(width = 3,
                 h4("操作パネル"),
                 actionButton("btn_files_refresh", "ファイル一覧更新"),
                 hr(),
                 actionButton("btn_lint", "Lint 実行", icon = icon("search")),
                 actionButton("btn_test", "Test 実行", icon = icon("flask")),
                 actionButton("btn_check", "devtools::check (R CMD check)", icon = icon("clipboard-check")),
                 actionButton("btn_style", "styler 実行", icon = icon("paint-brush")),
                 hr(),
                 actionButton("btn_autodebug", "自動デバッグ (Lint→Test→Check→Style)", icon = icon("robot")),
                 hr(),
                 h5("進捗"),
                 uiOutput("status_ui"),
                 hr(),
                 h5("最近のログ（最新20件）"),
                 DTOutput("log_tail")
    ),
    mainPanel(width = 9,
              tabsetPanel(id = "mainTabs",
                          tabPanel("ファイル一覧",
                                   DTOutput("file_table")
                          ),
                          tabPanel("ディレクトリツリー",
                                   shinyTree("dir_tree", checkbox = FALSE, types = TRUE)
                          ),
                          tabPanel("Lint結果",
                                   h5("Lint 結果 (R/ 配下)"),
                                   DTOutput("lint_table")
                          ),
                          tabPanel("Test結果",
                                   h5("Test 結果（testthat）"),
                                   verbatimTextOutput("test_output")
                          ),
                          tabPanel("構造検証 (R CMD check)",
                                   h5("Check 出力（R CMD check の stdout/stderr）"),
                                   verbatimTextOutput("check_output")
                          ),
                          tabPanel("コード整形 (styler)",
                                   h5("整形結果（dry-run / 実行結果）"),
                                   verbatimTextOutput("style_output")
                          ),
                          tabPanel("進捗状況",
                                   h5("処理進捗"),
                                   tableOutput("progress_table")
                          ),
                          tabPanel("デバッグログ",
                                   h5("全ログ（最新 500 件）"),
                                   DTOutput("log_table")
                          )
              )
    )
  )
)

# -------------------------
# Server
# -------------------------
server <- function(input, output, session) {
  
  # reactive stores
  statusRV <- reactiveValues(
    status = list(
      lint = list(state = "idle", message = "", time = Sys.time()),
      test = list(state = "idle", message = "", time = Sys.time()),
      check = list(state = "idle", message = "", time = Sys.time()),
      style = list(state = "idle", message = "", time = Sys.time()),
      auto = list(state = "idle", message = "", time = Sys.time())
    )
  )
  
  logRV <- reactiveValues(logs = data.frame(time = character(0), module = character(0), level = character(0), message = character(0), stringsAsFactors = FALSE))
  lint_results <- reactiveVal(data.frame())
  # initialize file list cache
  files_cache <- reactiveVal(list.files(path = ".", recursive = FALSE))
  
  # helper wrappers bound to reactiveValues
  rv_list <- reactiveValues()
  rv_list$logs <- logRV$logs
  rv_list$status <- statusRV$status
  
  # Local helper to append to logs (uses logRV reactive values)
  append_log <- function(module, level = "INFO", message = "") {
    isolate({
      log_append(logRV, module, level, message)
      # keep rv_list in sync
      rv_list$logs <- logRV$logs
    })
  }
  
  # Local helper to set status
  set_status <- function(name, state, message = "") {
    isolate({
      statusRV$status[[name]] <- list(state = state, message = message, time = Sys.time())
      rv_list$status <- statusRV$status
      # also append short message to logs
      log_append(logRV, toupper(name), toupper(state), message)
    })
  }
  
  # Files table
  observeEvent(input$btn_files_refresh, {
    files_cache(list.files(path = ".", recursive = FALSE))
    append_log("Files", "INFO", "ファイル一覧を更新しました")
  })
  
  output$file_table <- renderDT({
    files <- list.files(path = ".", recursive = FALSE)
    df <- data.frame(File = files, stringsAsFactors = FALSE)
    datatable(df, options = list(pageLength = 20, autoWidth = TRUE))
  })
  
  # Directory tree
  output$dir_tree <- renderTree({
    build_tree(".")
  })
  
  # Lint action
  run_lint <- function() {
    set_status("lint", "running", "lintr::lint_dir('R') を実行中")
    append_log("Lint", "INFO", "開始: lintr::lint_dir('R')")
    # determine linters set (v3 vs v2 compatibility)
    linters_set <- tryCatch(
      lintr::linters_with_defaults(),
      error = function(e) {
        # fallback for older lintr
        tryCatch(lintr::with_defaults(), error = function(e2) NULL)
      }
    )
    res_df <- data.frame()
    tryCatch({
      # focus on R/ only
      if (!dir.exists("R")) {
        append_log("Lint", "WARN", "R/ ディレクトリが存在しません")
        set_status("lint", "error", "R/ が見つからない")
        return(invisible(NULL))
      }
      lints <- lintr::lint_dir("R", linters = linters_set)
      if (length(lints) > 0) {
        res_df <- data.frame(
          file = vapply(lints, function(x) x$filename, ""),
          line = vapply(lints, function(x) x$line_number, NA_integer_),
          message = vapply(lints, function(x) x$message, ""),
          type = vapply(lints, function(x) x$type, ""),
          stringsAsFactors = FALSE
        )
      } else {
        res_df <- data.frame()
      }
      lint_results(res_df)
      append_log("Lint", "INFO", paste0(nrow(res_df), " 件指摘"))
      set_status("lint", "success", paste0(nrow(res_df), " 件"))
    }, error = function(e) {
      append_log("Lint", "ERROR", e$message)
      set_status("lint", "error", e$message)
    })
    invisible(NULL)
  }
  
  observeEvent(input$btn_lint, {
    # run asynchronously in background reactive to keep UI responsive
    set_status("lint", "running", "開始（手動）")
    # run in a future to avoid blocking? We'll run directly but reactive so UI updates.
    run_lint()
  })
  
  output$lint_table <- renderDT({
    df <- lint_results()
    if (nrow(df) == 0) {
      datatable(data.frame(Info = "指摘なし"), options = list(dom = 't'))
    } else {
      datatable(df, options = list(pageLength = 25, autoWidth = TRUE))
    }
  })
  
  # Test action
  run_test <- function() {
    set_status("test", "running", "testthat を実行中")
    append_log("Test", "INFO", "開始: testthat::test_dir('tests/testthat')")
    
    # avoid running testthat::testthat() top-level files; use test_dir
    tryCatch({
      if (!dir.exists("tests/testthat")) {
        append_log("Test", "WARN", "tests/testthat が見つかりません")
        set_status("test", "error", "tests/testthat が見つからない")
        return(invisible(NULL))
      }
      # capture output from testthat
      out <- capture.output({
        testthat::test_dir("tests/testthat", reporter = "summary")
      }, type = "output")
      append_log("Test", "INFO", paste(out, collapse = "\n"))
      set_status("test", "success", paste0(length(out), " 行出力"))
      # store for UI
      output$test_output <- renderText({ paste(out, collapse = "\n") })
    }, error = function(e) {
      append_log("Test", "ERROR", e$message)
      set_status("test", "error", e$message)
      output$test_output <- renderText({ paste("ERROR:", e$message) })
    })
    invisible(NULL)
  }
  
  observeEvent(input$btn_test, {
    set_status("test", "running", "開始（手動）")
    run_test()
  })
  
  # Check action (R CMD check via system2)
  run_check <- function() {
    set_status("check", "running", "R CMD check を実行中")
    append_log("Check", "INFO", "開始: R CMD check . (system2)")
    
    # run R CMD check in a temporary working environment capturing stdout+stderr
    out <- NULL
    tryCatch({
      cmd_out <- tryCatch(
        system2("R", c("CMD", "check", "."), stdout = TRUE, stderr = TRUE),
        warning = function(w) w$message,
        error = function(e) e$message
      )
      out <- paste(cmd_out, collapse = "\n")
      append_log("Check", "INFO", paste0("完了: 出力行数=", length(cmd_out)))
      set_status("check", "success", paste0(length(cmd_out), " 行出力"))
      output$check_output <- renderText({ out })
    }, error = function(e) {
      append_log("Check", "ERROR", e$message)
      set_status("check", "error", e$message)
      output$check_output <- renderText({ paste("ERROR:", e$message) })
    })
    invisible(NULL)
  }
  
  observeEvent(input$btn_check, {
    set_status("check", "running", "開始（手動）")
    run_check()
  })
  
  # Style action (styler) — safe mode with tryCatch
  run_style <- function() {
    set_status("style", "running", "styler を実行中")
    append_log("Style", "INFO", "開始: styler::style_dir('R') (dry-run→実行)")
    tryCatch({
      # dry-run first to see candidate files
      dry_out <- tryCatch({
        styler::style_dir("R", dry = TRUE)
      }, error = function(e) {
        # log but continue
        append_log("Style", "WARN", paste("dry-run failed:", e$message))
        NULL
      })
      # attempt actual styling in tryCatch (non-fatal)
      styled <- tryCatch({
        styler::style_dir("R")
        "styled"
      }, error = function(e) {
        append_log("Style", "ERROR", paste("styler failed:", e$message))
        NULL
      })
      if (!is.null(styled)) {
        append_log("Style", "INFO", "styler 完了")
        set_status("style", "success", "整形完了")
        output$style_output <- renderText({
          paste0("dry-run: ", ifelse(is.null(dry_out), "no info", "done"), "\n",
                 "styler: completed")
        })
      } else {
        set_status("style", "error", "styler 実行で問題")
        output$style_output <- renderText({ "styler 実行で問題が発生しました。ログを確認してください。" })
      }
    }, error = function(e) {
      append_log("Style", "ERROR", e$message)
      set_status("style", "error", e$message)
      output$style_output <- renderText({ paste("ERROR:", e$message) })
    })
    invisible(NULL)
  }
  
  observeEvent(input$btn_style, {
    set_status("style", "running", "開始（手動）")
    run_style()
  })
  
  # AutoDebug: sequence Lint -> Test -> Check -> Style
  run_autodebug <- function() {
    set_status("auto", "running", "自動デバッグ開始")
    append_log("AutoDebug", "INFO", "自動デバッグ開始")
    # run sequentially
    run_lint()
    run_test()
    run_check()
    run_style()
    set_status("auto", "success", "自動デバッグ完了")
    append_log("AutoDebug", "INFO", "自動デバッグ完了")
  }
  
  observeEvent(input$btn_autodebug, {
    set_status("auto", "running", "開始（手動）")
    # run_autodebug may be lengthy; run directly but status updates will show
    run_autodebug()
  })
  
  # Progress / Status UI
  output$status_ui <- renderUI({
    s <- statusRV$status
    # convert to table for display
    rows <- lapply(names(s), function(nm) {
      st <- s[[nm]]$state
      msg <- s[[nm]]$message
      tme <- format(s[[nm]]$time, "%Y-%m-%d %H:%M:%S")
      cls <- switch(st,
                    idle = "status-idle",
                    running = "status-running",
                    success = "status-success",
                    error = "status-error",
                    "status-idle")
      div(class = paste0("status-box ", cls),
          strong(toupper(nm)), ": ", st, " — ", msg, span(style="float:right; font-size:11px;", tme)
      )
    })
    tagList(rows)
  })
  
  # Progress table (detail)
  output$progress_table <- renderTable({
    s <- statusRV$status
    df <- data.frame(
      task = character(0),
      state = character(0),
      message = character(0),
      updated = character(0),
      stringsAsFactors = FALSE
    )
    for (nm in names(s)) {
      df <- rbind(df, data.frame(task = nm, state = s[[nm]]$state, message = s[[nm]]$message, updated = format(s[[nm]]$time, "%Y-%m-%d %H:%M:%S"), stringsAsFactors = FALSE))
    }
    df
  }, striped = TRUE, hover = TRUE)
  
  # Logs: DataTable (latest first)
  output$log_table <- renderDT({
    df <- logRV$logs
    if (nrow(df) == 0) df <- data.frame(time = character(0), module = character(0), level = character(0), message = character(0), stringsAsFactors = FALSE)
    datatable(df, options = list(pageLength = 25, order = list(list(0, 'desc'))))
  })
  
  # Tail logs (sidebar)
  output$log_tail <- renderDT({
    df <- head(logRV$logs, 20)
    datatable(df, options = list(dom = 't', pageLength = 20))
  })
  
  # Initialize UI status on app start (inside reactive context)
  observe({
    # ensure initial statuses are shown after session is ready
    # this is intentionally in observe to avoid non-reactive context errors
    set_status("lint", "idle", "")
    set_status("test", "idle", "")
    set_status("check", "idle", "")
    set_status("style", "idle", "")
    set_status("auto", "idle", "")
    append_log("System", "INFO", "DebugTool7 初期化完了")
  })
  
} # end server

# Run the app
shinyApp(ui = ui, server = server)
