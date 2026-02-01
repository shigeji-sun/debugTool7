#C:/Users/user/Desktop/test7/debugTool7/DebugTool7.9_Step2.R

# 実行コード
# setwd("C:/Users/user/Desktop/test7/debugTool7")
# source("DebugTool7.9_Step2.R")



# ============================================================
# DebugTool7.9_Step2.R
# Debug4〜7統合型 + ConditionMap制約管理連携版
# ------------------------------------------------------------
# 機能:
#   - 8タブ構成維持
#   - Lint/Test詳細レポート拡張（Step1）
#   - ConditionMap.R に基づくタブ・ボタン制御（Step2）
# ------------------------------------------------------------
# 作成日: 2026-01-27
# ============================================================

# ライブラリ読込 -----------------------------------------------------------
library(shiny)
library(DT)
library(shinyjs)   # 状態制御に必要

# 条件マップ読込 ----------------------------------------------------------
source("R/ConditionMap.R", local = TRUE)

# 状態管理オブジェクト ----------------------------------------------------
app_state <- reactiveVal("init")   # 状態: init → lint_done → test_done

# -------------------------------------------------------------
# 関数定義（簡易ダミー／Step1継承）
# -------------------------------------------------------------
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

# ============================================================
# UI定義
# ============================================================
ui <- fluidPage(
  useShinyjs(),
  titlePanel("DebugTool7.9 Step2 - ConditionMap制約管理版"),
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

# ============================================================
# サーバー定義
# ============================================================
server <- function(input, output, session) {
  
  # --- ファイル一覧 ---
  output$file_table <- renderDT({
    files <- list.files(".", recursive = TRUE)
    datatable(data.frame(File = files))
  })
  
  # --- ディレクトリツリー ---
  output$tree_output <- renderText({
    paste(list.dirs(".", recursive = TRUE), collapse = "\n")
  })
  
  # ============================================================
  # Step1: Lint / Test 詳細レポート拡張
  # ============================================================
  
  # --- Lint実行 ---
  observeEvent(input$btn_lint, {
    cat("[INFO] Lintチェック開始\n")
    result <- run_lint()
    output$lint_result <- renderTable(result)
    
    # 詳細サマリー
    output$lint_summary <- renderText({
      paste0("エラー: ", nrow(result[result$type == 'error', ]),
             "件 / 警告: ", nrow(result[result$type == 'warning', ]),
             "件 / 情報: ", nrow(result[result$type == 'style', ]))
    })
    
    # logsフォルダ保存
    if (!dir.exists("logs")) dir.create("logs")
    fname <- paste0("logs/lint_", format(Sys.time(), "%Y%m%d_%H%M%S"), ".csv")
    write.csv(result, fname, row.names = FALSE)
    cat("[INFO] Lint結果を保存: ", fname, "\n")
    
    # 状態更新
    app_state("lint_done")
    output$status <- renderText("Lint完了：詳細レポートと履歴が作成されました。")
  })
  
  # --- Test実行 ---
  observeEvent(input$btn_test, {
    cat("[INFO] Test開始\n")
    test_result <- run_test()
    output$test_result <- renderTable(test_result)
    
    passed <- sum(test_result$status == "PASS")
    failed <- sum(test_result$status == "FAIL")
    warn   <- sum(test_result$status == "WARN")
    
    output$test_summary <- renderText({
      paste0("成功: ", passed, "件 / 警告: ", warn, "件 / 失敗: ", failed, "件")
    })
    
    if (!dir.exists("logs")) dir.create("logs")
    fname <- paste0("logs/test_", format(Sys.time(), "%Y%m%d_%H%M%S"), ".csv")
    write.csv(test_result, fname, row.names = FALSE)
    cat("[INFO] Test結果を保存: ", fname, "\n")
    
    # 状態更新
    app_state("test_done")
    output$status <- renderText("Test完了：詳細レポートと履歴が作成されました。")
  })
  
  # ============================================================
  # Step2: ConditionMap制約制御（Tab / Button有効化）
  # ============================================================
  
  # --- 初期状態: Testボタン無効化 ---
  shinyjs::disable("btn_test")
  
  # --- 状態変化に応じてボタン制御 ---
  observe({
    state <- app_state()
    if (state == "lint_done" || state == "test_done") {
      shinyjs::enable("btn_test")
    } else {
      shinyjs::disable("btn_test")
    }
  })
  
  # --- タブ制約（参考：将来Step3で動的制御予定） ---
  observe({
    # 現在の状態に応じて無効化リストを取得
    state <- app_state()
    inactive_tabs <- TabConditions$tab_name[TabConditions$required_state != "always" &
                                              TabConditions$required_state != state]
    # UIタブ制御（暫定表示メッセージ）
    if (length(inactive_tabs) > 0) {
      cat("[INFO] 次のタブは現在非アクティブ:", paste(inactive_tabs, collapse = ", "), "\n")
    }
  })
}

# ============================================================
# アプリ起動
# ============================================================
shinyApp(ui, server)
