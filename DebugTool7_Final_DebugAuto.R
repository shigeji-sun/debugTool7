#C:/Users/user/Desktop/test7/debugTool7/DebugTool7_Final_DebugAuto.R



# 全コード（上書き可）
# ステータスバー＋プログレスバー付き
# 8タブ構成維持
# lintrルール動的選択機能付き
# 各処理の実行完了を一目で把握可能

# 各工程に「実行中／完了／エラー」ステータスを明示
# 全体の進行率が上部バーでリアルタイム表示
# 完了時には通知ポップアップ＋ログ記録
# 各タブは独立して確認可能

##############################################################################
# DebugTool7_Final_DebugAuto.R
# Save as UTF-8 (BOMなし)
# Usage: setwd(".../debugTool7"); shiny::runApp("DebugTool7_Final_DebugAuto.R")
##############################################################################
library(shiny)
library(shinyjs)
library(shinyWidgets)
library(shinyTree)
library(DT)
library(dplyr)
library(lubridate)
library(ggplot2)
library(plotly)
library(lintr)
library(styler)
library(testthat)

# ---------------------------
# Utility / Logging / Status
# ---------------------------
log_store <- new.env()
log_store$lines <- character(0)

add_log <- function(type, level = "INFO", message) {
  ts <- format(Sys.time(), "%Y-%m-%d %H:%M:%S")
  line <- paste0("[", ts, "] ", type, " | ", level, " | ", message)
  log_store$lines <- c(log_store$lines, line)
  # Keep recent 1000
  if (length(log_store$lines) > 1000) log_store$lines <- tail(log_store$lines, 1000)
  message(line)
}

# 简易ステータス更新（UI 用 reactiveValues を使う）
statusRV <- reactiveVal(list(
  lint = list(state = "idle", msg = ""),
  test = list(state = "idle", msg = ""),
  check = list(state = "idle", msg = ""),
  style = list(state = "idle", msg = ""),
  auto = list(state = "idle", msg = "")
))

updateStatus <- function(key, state, msg = "") {
  current <- statusRV()
  current[[key]] <- list(state = state, msg = msg)
  statusRV(current)
  add_log(toupper(key), state, msg)
}

# ---------------------------
# Helper: build directory tree for shinyTree
# ---------------------------
build_tree <- function(path = ".") {
  items <- list.files(path, all.files = FALSE, no.. = TRUE)
  items <- items[order(tolower(items))]
  res <- list()
  for (it in items) {
    full <- file.path(path, it)
    # Skip node modules / big caches if needed (optional)
    if (grepl("^\\.git$", it)) next
    if (dir.exists(full)) {
      # Recursively build subtree
      subtree <- tryCatch(build_tree(full), error = function(e) list())
      res[[it]] <- subtree
      # Mark as folder icon
      attr(res[[it]], "sticon") <- "jstree-folder"
    } else {
      # File node (value NA)
      res[[it]] <- structure(NA, sttype = "file")
      attr(res[[it]], "sticon") <- "jstree-file"
    }
  }
  res
}

# ---------------------------
# Lint / Test / Check / Style operations
# ---------------------------
# Lint: target 'R/' only, with safe handling of .lintr
run_lint <- function(input) {
  updateStatus("lint", "running", "lint_dir('R') を実行中")
  add_log("Lint", "INFO", "開始: lintr::lint_dir('R')")
  tryCatch({
    # Compose linters based on UI options (input may be NULL when called programmatically)
    # Default: lintr::linters_with_defaults()
    linters_set <- tryCatch(lintr::linters_with_defaults(), error = function(e) lintr::linters_with_defaults())
    # If UI provided custom selection (safe guard)
    if (!is.null(input) && !is.null(input$lint_mode)) {
      mode <- input$lint_mode
      if (mode == "strict") {
        linters_set <- lintr::linters_with_defaults(line_length_linter = lintr::line_length_linter(80))
      } else if (mode == "relaxed") {
        linters_set <- lintr::linters_with_defaults(line_length_linter = lintr::line_length_linter(140))
      } else if (mode == "custom" && !is.null(input$custom_linters)) {
        selected <- input$custom_linters
        maxlen <- ifelse(!is.null(input$custom_max_length), as.integer(input$custom_max_length), 120)
        custom_list <- list()
        if ("line_length" %in% selected) custom_list$line_length_linter <- lintr::line_length_linter(maxlen)
        if ("assignment" %in% selected) custom_list$assignment_linter <- lintr::assignment_linter()
        if ("object_name" %in% selected) custom_list$object_name_linter <- lintr::object_name_linter()
        linters_set <- utils::modifyList(lintr::linters_with_defaults(), custom_list)
      }
    }
    
    # Run lint_dir on R/ only; if no R/ exists, run on project files pattern as fallback
    target <- if (dir.exists("R")) "R" else "."
    # Use parse_settings = FALSE to avoid stopping on malformed .lintr
    lints <- lintr::lint_dir(target, linters = linters_set, parse_settings = FALSE)
    
    # Build a data.frame for DT if possible
    if (length(lints) == 0) {
      lint_df <- data.frame(File = character(0), Line = integer(0), Type = character(0), Message = character(0), stringsAsFactors = FALSE)
    } else {
      lint_df <- data.frame(
        File = vapply(lints, function(x) x$filename, FUN.VALUE = ""),
        Line = vapply(lints, function(x) ifelse(is.null(x$line_number), NA_integer_, x$line_number), FUN.VALUE = integer(1)),
        Type = vapply(lints, function(x) x$type, FUN.VALUE = ""),
        Message = vapply(lints, function(x) x$message, FUN.VALUE = ""),
        stringsAsFactors = FALSE
      )
    }
    
    updateStatus("lint", "success", paste0(nrow(lint_df), " 指摘"))
    add_log("Lint", "INFO", paste0("完了: ", nrow(lint_df), " 指摘"))
    list(result = lint_df, raw = lints)
  }, error = function(e) {
    updateStatus("lint", "error", conditionMessage(e))
    add_log("Lint", "ERROR", conditionMessage(e))
    list(error = conditionMessage(e))
  })
}

# Test: run tests in tests/testthat (avoid loading package namespace)
run_tests <- function() {
  updateStatus("test", "running", "testthat を実行中")
  add_log("Test", "INFO", "開始: testthat::test_dir('tests/testthat')")
  tryCatch({
    target <- if (dir.exists("tests/testthat")) "tests/testthat" else if (dir.exists("tests")) "tests" else NULL
    if (is.null(target)) {
      updateStatus("test", "error", "テストディレクトリが見つかりません")
      add_log("Test", "ERROR", "テストディレクトリが見つかりません")
      return(list(error = "No tests dir"))
    }
    # Capture output of summary reporter
    out <- capture.output(testthat::test_dir(target, reporter = "summary"))
    updateStatus("test", "success", paste0(length(out), " 行出力"))
    add_log("Test", "INFO", "完了")
    list(output = out)
  }, error = function(e) {
    updateStatus("test", "error", conditionMessage(e))
    add_log("Test", "ERROR", conditionMessage(e))
    list(error = conditionMessage(e))
  })
}

# Check: run 'R CMD check .' and capture stdout/stderr
run_check <- function() {
  updateStatus("check", "running", "R CMD check を実行中")
  add_log("Check", "INFO", "開始: R CMD check . (system2)")
  tryCatch({
    # Run in tempdir? Run in project root to inspect package structure. We will run in current working dir.
    cmd <- "R"
    args <- c("CMD", "check", ".")
    out <- tryCatch({
      system2(cmd, args, stdout = TRUE, stderr = TRUE)
    }, warning = function(w) {
      # capture warnings as output
      paste0("WARNING: ", conditionMessage(w))
    }, error = function(e) {
      paste0("ERROR: ", conditionMessage(e))
    })
    updateStatus("check", "finished", paste0(length(out), " 行出力"))
    add_log("Check", "INFO", "完了")
    list(output = out)
  }, error = function(e) {
    updateStatus("check", "error", conditionMessage(e))
    add_log("Check", "ERROR", conditionMessage(e))
    list(error = conditionMessage(e))
  })
}

# Style: run styler::style_dir on R/ (safe)
run_style <- function() {
  updateStatus("style", "running", "styler::style_dir('R') を実行中")
  add_log("Style", "INFO", "開始: styler::style_dir('R')")
  tryCatch({
    target <- if (dir.exists("R")) "R" else NULL
    if (is.null(target)) {
      updateStatus("style", "error", "R/ ディレクトリが見つかりません")
      add_log("Style", "ERROR", "R/ ディレクトリが見つかりません")
      return(list(error = "No R dir"))
    }
    styled <- styler::style_dir(target, strict = FALSE)
    updateStatus("style", "success", "styling 完了")
    add_log("Style", "INFO", "完了")
    list(result = styled)
  }, error = function(e) {
    updateStatus("style", "error", conditionMessage(e))
    add_log("Style", "ERROR", conditionMessage(e))
    list(error = conditionMessage(e))
  })
}

# Auto Debug: sequentially run Lint -> Test -> Check -> Style
run_auto_debug <- function(input) {
  updateStatus("auto", "running", "自動デバッグ開始")
  add_log("AutoDebug", "INFO", "自動デバッグ開始")
  # Lint
  lint_res <- run_lint(input)
  # Test
  test_res <- run_tests()
  # Check
  check_res <- run_check()
  # Style
  style_res <- run_style()
  updateStatus("auto", "finished", "自動デバッグ完了")
  add_log("AutoDebug", "INFO", "自動デバッグ完了")
  list(lint = lint_res, test = test_res, check = check_res, style = style_res)
}

# ---------------------------
# UI
# ---------------------------
ui <- fluidPage(
  useShinyjs(),
  shiny::tags$head(
    # CSS for tree to look Windows-like and use material icons from raw github
    tags$style(HTML("
      .shiny-tree { background-color: #FFFFFF; border: 1px solid #D0D0D0; border-radius: 6px; padding: 6px; font-family: 'Segoe UI', sans-serif; font-size: 13px; color: #222; }
      .shiny-tree .jstree-anchor { padding-left: 4px; }
      .shiny-tree .jstree-icon { background-size: 16px 16px !important; }
      .jstree-default .jstree-folder > .jstree-anchor > .jstree-icon { background-image: url('https://raw.githubusercontent.com/google/material-design-icons/master/flat/svg/folder_black_24dp.svg') !important; }
      .jstree-default .jstree-file > .jstree-anchor > .jstree-icon { background-image: url('https://raw.githubusercontent.com/google/material-design-icons/master/flat/svg/insert_drive_file_black_24dp.svg') !important; }
      .small-mono { font-family: monospace; font-size:12px; }
    "))
  ),
  titlePanel("DebugTool7 — Final (AutoDebug)"),
  sidebarLayout(
    sidebarPanel(width = 3,
                 h4("操作パネル"),
                 actionButton("btn_refresh_files", "ファイル一覧更新"),
                 hr(),
                 actionButton("btn_run_lint", "Lint 実行", icon = icon("search")),
                 selectInput("lint_mode", "Lint モード", choices = c("standard" = "standard", "strict" = "strict", "relaxed" = "relaxed", "custom" = "custom"), selected = "standard"),
                 conditionalPanel("input.lint_mode == 'custom'",
                                  checkboxGroupInput("custom_linters", "カスタム lintr ルール", choices = c("line_length" = "line_length", "assignment" = "assignment", "object_name" = "object_name", "trailing_whitespace" = "trailing_whitespace")),
                                  numericInput("custom_max_length", "max line length", value = 120, min = 40, max = 1000)
                 ),
                 hr(),
                 actionButton("btn_run_test", "Test 実行", icon = icon("flask")),
                 actionButton("btn_run_check", "devtools::check 実行", icon = icon("clipboard-check")),
                 actionButton("btn_run_style", "styler 実行", icon = icon("paint-brush")),
                 hr(),
                 actionButton("btn_auto_debug", "自動デバッグ (Lint→Test→Check→Style)", icon = icon("bolt"), class = "btn-primary"),
                 hr(),
                 h5("進捗"),
                 uiOutput("global_progress_ui"),
                 hr(),
                 h5("ログ（最新 50件）"),
                 verbatimTextOutput("log_tail", placeholder = TRUE)
    ),
    mainPanel(width = 9,
              tabsetPanel(id = "mainTabs",
                          tabPanel("ファイル一覧", DTOutput("file_table")),
                          tabPanel("ディレクトリツリー", shinyTree("dir_tree", checkbox = FALSE, types = TRUE)),
                          tabPanel("Lint結果", 
                                   tagList(
                                     h5("Lint 結果 (R/ 配下)"),
                                     uiOutput("lint_frame_ui"),
                                     hr(),
                                     DTOutput("lint_table")
                                   )
                          ),
                          tabPanel("Test結果",
                                   h5("Test 結果"),
                                   uiOutput("test_frame_ui")
                          ),
                          tabPanel("Check結果",
                                   h5("R CMD check 出力"),
                                   uiOutput("check_frame_ui")
                          ),
                          tabPanel("Style結果",
                                   h5("styler 出力（差分/結果）"),
                                   uiOutput("style_frame_ui")
                          ),
                          tabPanel("進捗状況",
                                   h5("処理進捗"),
                                   uiOutput("progress_detail")
                          ),
                          tabPanel("デバッグログ",
                                   h5("全ログ（最新 1000 件）"),
                                   verbatimTextOutput("log_full")
                          )
              ) # tabsetPanel
    ) # mainPanel
  ) # sidebarLayout
) # fluidPage

# ---------------------------
# SERVER
# ---------------------------
server <- function(input, output, session) {
  
  # Initialize statuses
  statusRV(list(
    lint = list(state = "idle", msg = ""),
    test = list(state = "idle", msg = ""),
    check = list(state = "idle", msg = ""),
    style = list(state = "idle", msg = ""),
    auto = list(state = "idle", msg = "")
  ))
  
  # File table
  output$file_table <- renderDT({
    files <- list.files(path = ".", all.files = FALSE, recursive = FALSE)
    df <- data.frame(File = files, Modified = file.info(files)$mtime, stringsAsFactors = FALSE)
    datatable(df, options = list(pageLength = 25))
  })
  
  # Directory tree (renderTree in server, types = TRUE in UI)
  output$dir_tree <- renderTree({
    build_tree(".")
  })
  
  # Lint UI placeholders
  output$lint_frame_ui <- renderUI({
    tags$div(id = "lint_frame", style = "height:320px; overflow:auto; border:1px solid #ddd; padding:8px; background:#fff;", 
             div(class = "small-mono", "Lint を実行してください。結果は下のテーブルと上部に表示されます。"))
  })
  
  output$lint_table <- renderDT({
    # initial empty
    datatable(data.frame(File = character(0), Line = integer(0), Type = character(0), Message = character(0)), options = list(pageLength = 10))
  })
  
  # Test UI
  output$test_frame_ui <- renderUI({
    tags$div(id = "test_frame", style = "height:320px; overflow:auto; border:1px solid #ddd; padding:8px; background:#fff;", 
             div(class = "small-mono", "Test 実行ボタンを押すと tests/testthat の結果がここに表示されます。"))
  })
  
  # Check UI
  output$check_frame_ui <- renderUI({
    tags$div(id = "check_frame", style = "height:480px; overflow:auto; border:1px solid #ddd; padding:8px; background:#fff;",
             div(class = "small-mono", "devtools::check の出力はここに表示されます。"))
  })
  
  # Style UI
  output$style_frame_ui <- renderUI({
    tags$div(id = "style_frame", style = "height:240px; overflow:auto; border:1px solid #ddd; padding:8px; background:#fff;",
             div(class = "small-mono", "styler の結果（差分等）がここに表示されます。"))
  })
  
  # Progress UI
  output$global_progress_ui <- renderUI({
    st <- statusRV()
    tags$div(
      tags$div(paste0("Lint: ", st$lint$state, " ", st$lint$msg)),
      tags$div(paste0("Test: ", st$test$state, " ", st$test$msg)),
      tags$div(paste0("Check: ", st$check$state, " ", st$check$msg)),
      tags$div(paste0("Style: ", st$style$state, " ", st$style$msg)),
      tags$div(paste0("Auto: ", st$auto$state, " ", st$auto$msg))
    )
  })
  
  output$progress_detail <- renderUI({
    tags$div("処理の詳細は各タブをご覧ください。")
  })
  
  # Logs
  output$log_tail <- renderText({
    n <- length(log_store$lines)
    tail(log_store$lines, 50) %>% paste(collapse = "\n")
  })
  output$log_full <- renderText({
    paste(log_store$lines, collapse = "\n")
  })
  
  # Reactive holders for results
  rv <- reactiveValues(lint_df = NULL, lint_raw = NULL, test_out = NULL, check_out = NULL, style_out = NULL)
  
  # Buttons: refresh file list
  observeEvent(input$btn_refresh_files, {
    add_log("Files", "INFO", "ファイル一覧を更新")
    output$file_table <- renderDT({
      files <- list.files(path = ".", all.files = FALSE, recursive = FALSE)
      df <- data.frame(File = files, Modified = file.info(files)$mtime, stringsAsFactors = FALSE)
      datatable(df, options = list(pageLength = 25))
    })
    # rebuild tree
    output$dir_tree <- renderTree({ build_tree(".") })
  })
  
  # Lint button
  observeEvent(input$btn_run_lint, {
    add_log("Action", "INFO", "Lint ボタン押下")
    res <- run_lint(input)
    if (!is.null(res$result)) {
      rv$lint_df <- res$result
      rv$lint_raw <- res$raw
      output$lint_table <- renderDT({
        datatable(rv$lint_df, options = list(pageLength = 20), rownames = FALSE)
      })
      # Also render raw text in lint_frame_ui
      lint_txt <- capture.output(if (!is.null(rv$lint_raw)) print(rv$lint_raw) else print("No lints"))
      lint_html <- paste(htmltools::htmlEscape(lint_txt), collapse = "<br/>")
      output$lint_frame_ui <- renderUI({
        tags$div(style = "height:320px; overflow:auto; border:1px solid #ddd; padding:8px; background:#fff;", HTML(lint_html))
      })
    } else if (!is.null(res$error)) {
      showNotification(paste("Lint エラー:", res$error), type = "error")
    }
  })
  
  # Test button
  observeEvent(input$btn_run_test, {
    add_log("Action", "INFO", "Test ボタン押下")
    res <- run_tests()
    if (!is.null(res$output)) {
      rv$test_out <- res$output
      out_html <- paste(htmltools::htmlEscape(rv$test_out), collapse = "<br/>")
      output$test_frame_ui <- renderUI({
        tags$div(style = "height:320px; overflow:auto; border:1px solid #ddd; padding:8px; background:#fff;", HTML(out_html))
      })
    } else {
      showNotification("Test 実行中にエラーが発生しました。ログ参照。", type = "error")
    }
  })
  
  # Check button
  observeEvent(input$btn_run_check, {
    add_log("Action", "INFO", "Check ボタン押下")
    res <- run_check()
    if (!is.null(res$output)) {
      rv$check_out <- res$output
      out_html <- paste(htmltools::htmlEscape(rv$check_out), collapse = "<br/>")
      output$check_frame_ui <- renderUI({
        tags$div(style = "height:480px; overflow:auto; border:1px solid #ddd; padding:8px; background:#fff;", HTML(out_html))
      })
    } else {
      showNotification("Check 実行中にエラーが発生しました。ログ参照。", type = "error")
    }
  })
  
  # Style button
  observeEvent(input$btn_run_style, {
    add_log("Action", "INFO", "Style ボタン押下")
    res <- run_style()
    if (!is.null(res$result)) {
      rv$style_out <- res$result
      out_html <- paste(htmltools::htmlEscape(c("styler 実行完了")), collapse = "<br/>")
      output$style_frame_ui <- renderUI({
        tags$div(style = "height:240px; overflow:auto; border:1px solid #ddd; padding:8px; background:#fff;", HTML(out_html))
      })
    } else {
      showNotification("Style 実行中にエラーが発生しました。ログ参照。", type = "error")
    }
  })
  
  # Auto debug: sequential
  observeEvent(input$btn_auto_debug, {
    add_log("Action", "INFO", "AutoDebug ボタン押下")
    # Disable the button while running
    disable("btn_auto_debug")
    updateStatus("auto", "running", "自動デバッグ 実行中")
    Sys.sleep(0.1)
    res_all <- run_auto_debug(input)
    # Present aggregated outputs
    if (!is.null(res_all$lint$result)) {
      rv$lint_df <- res_all$lint$result
      output$lint_table <- renderDT({ datatable(rv$lint_df, options = list(pageLength = 20)) })
      lint_txt <- capture.output(if (!is.null(res_all$lint$raw)) print(res_all$lint$raw) else print("No lints"))
      output$lint_frame_ui <- renderUI({ tags$div(style = "height:320px; overflow:auto; border:1px solid #ddd; padding:8px; background:#fff;", HTML(paste(htmltools::htmlEscape(lint_txt), collapse = "<br/>"))) })
    }
    if (!is.null(res_all$test$output)) {
      output$test_frame_ui <- renderUI({ tags$div(style = "height:320px; overflow:auto; border:1px solid #ddd; padding:8px; background:#fff;", HTML(paste(htmltools::htmlEscape(res_all$test$output), collapse = "<br/>"))) })
    }
    if (!is.null(res_all$check$output)) {
      output$check_frame_ui <- renderUI({ tags$div(style = "height:480px; overflow:auto; border:1px solid #ddd; padding:8px; background:#fff;", HTML(paste(htmltools::htmlEscape(res_all$check$output), collapse = "<br/>"))) })
    }
    if (!is.null(res_all$style$result)) {
      output$style_frame_ui <- renderUI({ tags$div(style = "height:240px; overflow:auto; border:1px solid #ddd; padding:8px; background:#fff;", HTML("styler 実行完了")) })
    }
    updateStatus("auto", "finished", "自動デバッグ 終了")
    enable("btn_auto_debug")
    showNotification("自動デバッグが完了しました。各タブを確認してください。", type = "message")
  })
  
  # Expose log updates periodically (so UI refreshes)
  autoInvalidate <- reactiveTimer(1000)
  observe({
    autoInvalidate()
    output$log_tail <- renderText({
      tail(log_store$lines, 50) %>% paste(collapse = "\n")
    })
    # update status UI
    output$global_progress_ui <- renderUI({
      st <- statusRV()
      tags$div(
        tags$div(style = "padding:4px;", paste0("Lint: ", st$lint$state, " ", st$lint$msg)),
        tags$div(style = "padding:4px;", paste0("Test: ", st$test$state, " ", st$test$msg)),
        tags$div(style = "padding:4px;", paste0("Check: ", st$check$state, " ", st$check$msg)),
        tags$div(style = "padding:4px;", paste0("Style: ", st$style$state, " ", st$style$msg)),
        tags$div(style = "padding:4px;", paste0("Auto: ", st$auto$state, " ", st$auto$msg))
      )
    })
  })
  
  # Initial log
  add_log("System", "INFO", "DebugTool7 起動")
  
  # --- 修正版：反応環境の中で初期化 ---
  observe({
    updateStatus("lint", "idle", "")
    updateStatus("test", "idle", "")
    updateStatus("check", "idle", "")
    updateStatus("style", "idle", "")
    updateStatus("auto", "idle", "")
  })
}  # ← これが server 関数を閉じる重要な括弧です！  

# Run app
shinyApp(ui = ui, server = server)
