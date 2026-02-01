#C:/Users/user/Desktop/test7/debugTool7/DebugTool7_Stable.R
# 実行コード
# setwd("C:/Users/user/Desktop/test7/debugTool7")
# runApp('DebugTool7_Stable.R')

# ============================================================
# DebugTool7_Stable.R
# 安定稼働用基礎母体ファイル（8タブ構成）
# バージョン: v7.0 Base
# ============================================================

# ライブラリ読込
library(shiny)
library(DT)

#-------------------------------------------------------------
# 関数定義（簡易ダミー）
#-------------------------------------------------------------
run_lint <- function() {
  data.frame(
    file = c("app.R", "server.R", "ui.R"),
    line = c(12, 34, 56),
    type = c("warning", "error", "style"),
    message = c("未使用の変数があります", "関数定義が不完全です", "改行スタイルが不統一です")
  )
}

run_test <- function() {
  data.frame(
    test_name = c("test_ui", "test_server", "test_logic"),
    status = c("PASS", "WARN", "FAIL"),
    detail = c("UIロード成功", "警告: 出力が遅延", "エラー: 関数未定義")
  )
}

#-------------------------------------------------------------
# UI定義（8タブ構成の基本枠）
#-------------------------------------------------------------
ui <- fluidPage(
  titlePanel("DebugTool7 Stable Base"),
  tabsetPanel(id = "tabs",
              tabPanel("ファイル一覧", DTOutput("file_table")),
              tabPanel("ディレクトリツリー", textOutput("tree_output")),
              tabPanel("Lint結果", 
                       actionButton("btn_lint", "Lint実行"),
                       br(), tableOutput("lint_result"),
                       br(), textOutput("lint_summary")),
              tabPanel("Test結果", 
                       actionButton("btn_test", "Test実行"),
                       br(), tableOutput("test_result"),
                       br(), textOutput("test_summary")),
              tabPanel("進捗", textOutput("progress")),
              tabPanel("ログ", textOutput("status")),
              tabPanel("設定", textOutput("config")),
              tabPanel("ヘルプ", textOutput("help"))
  )
)

#-------------------------------------------------------------
# サーバー定義（基礎構造）
#-------------------------------------------------------------
server <- function(input, output, session) {
  
  # --- ファイル一覧 ---
  output$file_table <- renderDT({
    files <- list.files(".", recursive = TRUE)
    datatable(data.frame(File = files))
  })
  
  # --- ディレクトリツリー（簡易表示） ---
  output$tree_output <- renderText({
    paste(list.dirs(".", recursive = TRUE), collapse = "\n")
  })
  
  # --- Lint/Test ボタンの基礎動作（Step1追記前） ---
  observeEvent(input$btn_lint, {
    result <- run_lint()
    output$lint_result <- renderTable(result)
    output$status <- renderText("Lint完了：基礎実行のみ（拡張未適用）")
  })
  
  observeEvent(input$btn_test, {
    result <- run_test()
    output$test_result <- renderTable(result)
    output$status <- renderText("Test完了：基礎実行のみ（拡張未適用）")
  })
}

#-------------------------------------------------------------
# アプリ起動
#-------------------------------------------------------------
shinyApp(ui, server)
