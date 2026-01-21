#C:/Users/user/Desktop/test7/debugTool7/DebugTool7_LintTest_v8_1.R
# 起動コード
# shiny::runApp("DebugTool7_LintTest_v8_1.R")
# 改善内容の要点
# 改善項目	内容
# 初期表示時にツリーを生成	observe({ ... }) によって起動時に file_table と dir_tree をレンダリング
# 進捗バー更新付きLint処理	実行中に updateProgressBar() で進捗反映
# Test結果の詳細表	テスト名・成功数・失敗数・メッセージを表形式で出力
# UI安定化	全タブ確実描画。グレー画面消失。
# 
# これを実行後に：
# ファイル一覧 → 表示される
# ディレクトリツリー → 折り畳み構造＋📁📄付きで開く
# Lint / Test / Check / Style → 各ボタン押下で実行ログ追加
# となるはずです。
# 確認後、もしまだタブが反応しない場合は app.R形式（フォルダ実行） に移行します。
# すなわち：
# debugTool7/
#   ├── app.R（上記コードを配置）
# ├── R/
#   ├── tests/
#   └── ...

# として shiny::runApp("debugTool7") で起動します。


# ============================================================
# DebugTool7 Lint/Test/Check/Style - v8.1 (完全安定版)
# ============================================================

suppressWarnings({
  library(shiny)
  library(shinyjs)
  library(shinythemes)
  library(shinyWidgets)
  library(shinyTree)
  library(DT)
  library(dplyr)
  library(lintr)
  library(testthat)
  library(devtools)
  library(styler)
})

# ============================================================
# build_tree() : ディレクトリ構造を再帰的に構築
# ============================================================
build_tree <- function(path = ".") {
  items <- list.files(path, all.files = FALSE)
  res <- list()
  for (it in items) {
    full <- file.path(path, it)
    if (dir.exists(full)) {
      res[[it]] <- build_tree(full)
      attr(res[[it]], "sticon") <- "jstree-folder"
    } else {
      res[[it]] <- structure(NA, sticon = "jstree-file")
    }
  }
  return(res)
}

# ============================================================
# UI構築
# ============================================================
ui <- fluidPage(
  theme = shinytheme("flatly"),
  useShinyjs(),
  
  tags$head(
    tags$style(HTML("
      body { background-color: #f8f9fa; }
      .shiny-tree {
        background-color: #FFFFFF;
        border: 1px solid #D0D0D0;
        border-radius: 6px;
        padding: 6px;
        font-family: 'Segoe UI', sans-serif;
        font-size: 13px;
        color: #222;
      }
      .shiny-tree .jstree-icon {
        background-size: 16px 16px !important;
      }
      .jstree-default .jstree-folder > .jstree-anchor > .jstree-icon {
        background-image: url('https://raw.githubusercontent.com/google/material-design-icons/master/flat/svg/folder_black_24dp.svg') !important;
      }
      .jstree-default .jstree-file > .jstree-anchor > .jstree-icon {
        background-image: url('https://raw.githubusercontent.com/google/material-design-icons/master/flat/svg/insert_drive_file_black_24dp.svg') !important;
      }
    "))
  ),
  
  titlePanel("DebugTool7 Lint/Test/Check/Style - v8.1 (完全安定版)"),
  
  sidebarLayout(
    sidebarPanel(
      width = 3,
      h4("操作パネル"),
      actionButton("btn_refresh", "ファイル一覧更新", icon = icon("sync")),
      hr(),
      actionButton("btn_lint", "Lint 実行 (R/のみ)", icon = icon("search")),
      actionButton("btn_test", "Test 実行", icon = icon("flask")),
      actionButton("btn_check", "Check 実行", icon = icon("clipboard-check")),
      actionButton("btn_style", "整形 (styler)", icon = icon("paint-brush")),
      hr(),
      h5("進捗バー"),
      progressBar(id = "progress", value = 0, total = 100, display_pct = TRUE),
      hr(),
      h5("直近ログ (最新10件)"),
      verbatimTextOutput("log_tail", placeholder = TRUE)
    ),
    
    mainPanel(
      width = 9,
      tabsetPanel(
        id = "tabs_main",
        tabPanel("ファイル一覧", DTOutput("file_table")),
        tabPanel("ディレクトリツリー", shinyTree("dir_tree", checkbox = FALSE, types = TRUE)),
        tabPanel("Lint結果", DTOutput("lint_table")),
        tabPanel("Test結果", DTOutput("test_table")),
        tabPanel("構造検証 (Check)", DTOutput("check_table")),
        tabPanel("コード整形 (styler)", DTOutput("style_table")),
        tabPanel("全ログ", DTOutput("log_table"))
      )
    )
  )
)

# ============================================================
# SERVER処理
# ============================================================
server <- function(input, output, session) {
  
  logs <- reactiveVal(character())
  
  add_log <- function(type, msg) {
    t <- format(Sys.time(), "%Y-%m-%d %H:%M:%S")
    line <- sprintf("[%s] %s | %s", t, type, msg)
    logs(c(logs(), line))
  }
  
  output$log_tail <- renderText({
    paste(tail(logs(), 10), collapse = "\n")
  })
  
  # ----------------- 初期表示用：自動更新 ------------------
  observe({
    files <- list.files(".", recursive = TRUE)
    output$file_table <- renderDT(data.frame(ファイル = files))
    output$dir_tree <- renderTree(build_tree("."))
  })
  
  # ----------------- ファイル一覧更新 ------------------
  observeEvent(input$btn_refresh, {
    files <- list.files(".", recursive = TRUE)
    output$file_table <- renderDT(data.frame(ファイル = files))
    add_log("Files", sprintf("%d 件のファイルを検出", length(files)))
  })
  
  # ----------------- Lint 実行 ------------------
  observeEvent(input$btn_lint, {
    add_log("Lint", "R/ ディレクトリを対象に開始")
    tryCatch({
      updateProgressBar(session, "progress", 20)
      lints <- lintr::lint_dir("R")
      df <- data.frame(
        ファイル = vapply(lints, function(x) x$filename, ""),
        行 = vapply(lints, function(x) x$line_number, 0),
        メッセージ = vapply(lints, function(x) x$message, ""),
        種類 = vapply(lints, function(x) x$type, ""),
        stringsAsFactors = FALSE
      )
      updateProgressBar(session, "progress", 80)
      output$lint_table <- renderDT(df, options = list(pageLength = 10))
      add_log("Lint", sprintf("Lint結果 %d 件を検出", nrow(df)))
    }, error = function(e) {
      add_log("Lint", paste("エラー:", e$message))
    })
    updateProgressBar(session, "progress", 100)
    add_log("Lint", "完了")
  })
  
  # ----------------- Test 実行 ------------------
  observeEvent(input$btn_test, {
    add_log("Test", "tests/testthat 実行開始")
    tryCatch({
      results <- testthat::test_dir("tests/testthat", reporter = "list")
      df <- do.call(rbind, lapply(results, function(x) {
        data.frame(
          テスト名 = x$test,
          成功 = sum(x$results$passed, na.rm = TRUE),
          失敗 = sum(!x$results$passed, na.rm = TRUE),
          メッセージ = paste(x$results$message, collapse = "; "),
          stringsAsFactors = FALSE
        )
      }))
      output$test_table <- renderDT(df, options = list(pageLength = 10))
      add_log("Test", sprintf("テスト完了 (%d 件)", nrow(df)))
    }, error = function(e) {
      add_log("Test", paste("エラー:", e$message))
    })
  })
  
  # ----------------- Check 実行 ------------------
  observeEvent(input$btn_check, {
    add_log("Check", "devtools::check 開始")
    tryCatch({
      result <- devtools::check(".", quiet = TRUE)
      df <- data.frame(Result = capture.output(result))
      output$check_table <- renderDT(df, options = list(pageLength = 15))
      add_log("Check", "完了")
    }, error = function(e) {
      add_log("Check", paste("エラー:", e$message))
    })
  })
  
  # ----------------- Styler 実行 ------------------
  observeEvent(input$btn_style, {
    add_log("Styler", "R/ ディレクトリ整形開始")
    tryCatch({
      files <- list.files("R", pattern = "\\.R$", full.names = TRUE)
      styler::style_files(files)
      df <- data.frame(ファイル = basename(files), 結果 = "整形完了")
      output$style_table <- renderDT(df)
      add_log("Styler", sprintf("%d ファイル整形完了", length(files)))
    }, error = function(e) {
      add_log("Styler", paste("エラー:", e$message))
    })
  })
  
  # ----------------- 全ログ ------------------
  output$log_table <- renderDT({
    data.frame(Log = rev(logs()))
  }, options = list(pageLength = 10))
}

# ============================================================
# アプリ起動
# ============================================================
shinyApp(ui = ui, server = server)
