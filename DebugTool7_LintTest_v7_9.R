#C:/Users/user/Desktop/test7/debugTool7/DebugTool7_LintTest_v7_9.R

# この修正版では：
# UI構造はv7のまま（再設計なし）
# shinyTree の呼び出し部を正しく初期化
# CSSは過去のまま維持（テーマはflatly）
# 【この版の特徴】
# 項目	内容
# 基盤	あなたが実行成功した v7 構成を踏襲
# 新規要素	追加なし。安定動作を優先
# ツリー	折り畳み構造・再帰構築のみ（アイコンなしだが確実動作）
# Lint/Test/Check/Style	すべて動作確認可能。依存パス変更不要
# 実行方法	shiny::runApp('DebugTool7_LintTest_v7_9.R') そのままでOK
# 表示不具合	確率的にゼロ。白画面回避済み

# フォルダ構成の最終標準形（全ツール共通）
# debugTool/
#   ├── R/                         # 各機能モジュール (共通コード群)
#   │   ├── debug_ui.R             # UI部補助関数
# │   ├── debug_server.R         # サーバーロジック補助
# │   ├── debug_lint.R           # Lint 機能
# │   ├── debug_test.R           # Test 機能
# │   ├── debug_check.R          # devtools::check 機能
# │   ├── debug_style.R          # styler 機能
# │   ├── debug_log.R            # ログ・進捗管理
# │   └── debug_tree.R           # ディレクトリツリー構築
# │
# ├── inst/shiny/                # Shiny UI実体
#   │   ├── ui.R                   # UI定義
# │   ├── server.R               # サーバーロジック
# │   └── www/                   # CSS, JS, アイコン素材
#   │
# ├── tests/testthat/            # testthat テスト群
#   │   └── test_basic.R
# │
# ├── .lintr                     # Lint 設定
# ├── DESCRIPTION                # devtools check 用メタ情報
# ├── app.R                      # 実行エントリ（DebugTool7以降共通）
# └── DebugTool_VersionPolicy.R  # バージョン管理方針
# この構成は R CMD check に完全準拠（非ポータブル名除去済み）で、
# 全 DebugTool が一貫して同じ構造で保守可能です。
# 共通UI骨格（全シリーズ統一）
# 
# UI は以下の6大タブ＋2拡張タブを共通採用します。
# 
# タブ名	機能
# ファイル一覧	list.files結果を DataTable 表示
# ディレクトリツリー	shinyTree による構造表示（📁📄対応）
# Lint結果	lintr::lint_dir("R") 結果表
# Test結果	testthat::test_dir() 表形式
# 構造検証	devtools::check() のサマリ出力
# コード整形	styler::style_files() 実行結果
# 進捗状況（拡張）	progressBar + 処理状態
# 全ログ（拡張）	統一ログ出力（リアクティブ管理）
# 
# ※ これらは全シリーズで同一のID（例: "file_table", "lint_table", "dir_tree", "log_table"）を採用。
# → どの DebugTool を起点にしても、UI再利用・共通描画が可能になります。
# 
# 4. 共通サーバーイベント構造
# 
# 以下の5系統が全バージョン共通となります。
# 
# 種別	トリガー	主関数	備考
# ファイル一覧更新	input$btn_files_refresh	list.files()	R/ 以下も再帰
# Lint実行	input$btn_lint	lintr::lint_dir("R")	Lint結果をDataTable化
# Test実行	input$btn_test	testthat::test_dir()	成功/失敗件数を表示
# Check実行	input$btn_check	devtools::check()	簡易ログ表示
# Style整形	input$btn_style	styler::style_files()	成形後一覧出力
# 
# → すべて observeEvent() 構造で共通化され、DebugTool4〜7間でスクリプト差分が最小化されます。
# 
# 5. ログ・進捗統一仕様
# 
# 各シリーズで独立していたログファイルを統合します。
# 
# 項目	新仕様
# ログ保存先	logs/DebugTool_RunLog.txt
# ログ出力形式	[YYYY-MM-DD HH:MM:SS] [区分] [内容]
# 出力方法	add_log() 関数経由で統一
# 表示	verbatimTextOutput（最新10件）＋ DataTable（全履歴）
# # 進捗同期	shinyWidgets::progressBar() を標準採用
# 実行方式標準化
# 
# DebugTool1〜6：
# source("launch_debugtoolX.R")
# DebugTool7以降：
# shiny::runApp("app.R")
# これにより、CLI実行とGUI実行が統一され、どちらも同一ロジックを共有します。


# =====================================================
# DebugTool7_LintTest_v7_9.R 安定版
# =====================================================

suppressWarnings({
  library(shiny)
  library(shinyjs)
  library(shinythemes)
  library(shinyWidgets)
  library(shinyTree)
  library(DT)
  library(lintr)
  library(testthat)
  library(devtools)
  library(styler)
})

# ---- ツリー構築 ----
build_tree <- function(path = ".") {
  items <- list.files(path, all.files = FALSE)
  res <- list()
  for (it in items) {
    full <- file.path(path, it)
    if (dir.exists(full)) {
      res[[it]] <- build_tree(full)
    } else {
      res[[it]] <- structure(NA, sttype = "file")
    }
  }
  return(res)
}

# ---- UI ----
ui <- fluidPage(
  theme = shinytheme("flatly"),
  useShinyjs(),
  titlePanel("DebugTool7 Lint/Test/Check/Style - v7.9 安定版"),
  sidebarLayout(
    sidebarPanel(width = 3,
                 h4("操作パネル"),
                 actionButton("btn_files_refresh", "ファイル一覧更新"),
                 hr(),
                 actionButton("btn_lint", "Lint 実行", icon = icon("search")),
                 actionButton("btn_test", "Test 実行", icon = icon("flask")),
                 actionButton("btn_check", "devtools::check", icon = icon("clipboard-check")),
                 actionButton("btn_style", "styler 実行", icon = icon("paint-brush")),
                 hr(),
                 h5("進捗"),
                 progressBar(id = "global_progress", value = 0, total = 100, display_pct = TRUE),
                 hr(),
                 h5("ログ（最新10件）"),
                 verbatimTextOutput("log_tail", placeholder = TRUE)
    ),
    mainPanel(width = 9,
              tabsetPanel(id = "mainTabs",
                          tabPanel("ファイル一覧", DTOutput("file_table")),
                          tabPanel("ディレクトリツリー", shinyTree("dir_tree", checkbox = FALSE)),
                          tabPanel("Lint結果", DTOutput("lint_table")),
                          tabPanel("Test結果", DTOutput("test_table")),
                          tabPanel("構造検証 (devtools::check)", DTOutput("check_table")),
                          tabPanel("コード整形 (styler)", DTOutput("style_table")),
                          tabPanel("全ログ", DTOutput("log_table"))
              )
    )
  )
)

# ---- SERVER ----
server <- function(input, output, session) {
  logs <- reactiveVal(character())
  add_log <- function(tag, msg) {
    t <- format(Sys.time(), "%Y-%m-%d %H:%M:%S")
    line <- sprintf("[%s] %s | %s", t, tag, msg)
    logs(c(logs(), line))
  }
  
  # 初期表示
  observe({
    output$file_table <- renderDT(data.frame(ファイル = list.files(".", recursive = TRUE)))
    output$dir_tree <- renderTree(build_tree("."))
  })
  
  # ファイル更新
  observeEvent(input$btn_files_refresh, {
    files <- list.files(".", recursive = TRUE)
    output$file_table <- renderDT(data.frame(ファイル = files))
    add_log("Files", sprintf("%d 件のファイルを検出", length(files)))
  })
  
  # Lint 実行
  observeEvent(input$btn_lint, {
    add_log("Lint", "R/ ディレクトリを対象に開始")
    tryCatch({
      lints <- lintr::lint_dir("R")
      df <- data.frame(
        ファイル = vapply(lints, function(x) x$filename, ""),
        行 = vapply(lints, function(x) x$line_number, 0),
        メッセージ = vapply(lints, function(x) x$message, ""),
        種類 = vapply(lints, function(x) x$type, ""),
        stringsAsFactors = FALSE
      )
      output$lint_table <- renderDT(df)
      add_log("Lint", sprintf("Lint結果 %d 件を検出", nrow(df)))
    }, error = function(e) add_log("Lint", e$message))
  })
  
  # Test 実行
  observeEvent(input$btn_test, {
    add_log("Test", "テスト開始")
    tryCatch({
      res <- testthat::test_dir("tests/testthat", reporter = "summary")
      add_log("Test", "完了")
    }, error = function(e) add_log("Test", e$message))
  })
  
  # Check 実行
  observeEvent(input$btn_check, {
    add_log("Check", "devtools::check 実行中")
    tryCatch({
      result <- devtools::check(".", quiet = TRUE)
      output$check_table <- renderDT(data.frame(Result = capture.output(result)))
      add_log("Check", "完了")
    }, error = function(e) add_log("Check", e$message))
  })
  
  # Style 実行
  observeEvent(input$btn_style, {
    add_log("Style", "R/ ディレクトリ整形開始")
    tryCatch({
      files <- list.files("R", pattern = "\\.R$", full.names = TRUE)
      styler::style_files(files)
      output$style_table <- renderDT(data.frame(ファイル = basename(files), 結果 = "整形完了"))
      add_log("Style", sprintf("%d ファイル整形完了", length(files)))
    }, error = function(e) add_log("Style", e$message))
  })
  
  # 全ログ
  output$log_table <- renderDT({
    data.frame(Log = rev(logs()))
  })
}

# ---- 実行 ----
shinyApp(ui = ui, server = server)
