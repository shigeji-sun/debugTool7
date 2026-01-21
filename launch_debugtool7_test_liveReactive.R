#C:/Users/user/Desktop/test7/debugTool7/launch_debugtool7_test_full.R
# このスクリプトのポイント
# 安定起動
  # ポート 8888 固定 → 競合回避
  # launch.browser = TRUE → 外部ブラウザで表示
# 内部構造可視化
  # tabPanel("内部構造可視化") で現在の input オブジェクト一覧 +       session 情報 + reactiveValues を表示
  # ボタン押下や UI が反応しない場合、ここで どの input         #が届いていないかを確認可能
# 
# 操作ログ自動記録
   # 全てのボタン操作（更新・解析・タスク診断）を log_data   とコンソールに記録
   # debugLog タブで履歴確認可能
# セッション終了追跡
#    # session$onSessionEnded で RStudio 内部またはブラウザセッション終了を確認可能
# 
# # 実行
# 
# # source("launch_debugtool7_test_full.R")
# 
# ################################################
# # --- launch_debugtool7_test_full.R ---
# ###############################################
# cat("\n=== DebugTool7 総合テスト 完全版 ===\n")
# 
# suppressPackageStartupMessages({
#   library(shiny)
#   library(shinydashboard)
#   library(shinyWidgets)
#   library(shinyTree)
#   library(DT)
# })
# 
# # --- ダミーログ関数 ---
# add_log <- function(task, status, message) {
#   cat(sprintf("[LOG] %s | %s | %s\n", task, status, message))
# }
# 
# # --- UI定義 ---
# ui <- fluidPage(
#   titlePanel("DebugTool7 総合テスト版 (完全版)"),
#   tabsetPanel(
#     id = "mainTabs",
#     type = "tabs",
#     tabPanel("ファイル一覧", DTOutput("fileTable")),
#     tabPanel("ディレクトリツリー", shinyTree("tree")),
#     tabPanel("進捗状況",
#              fluidRow(
#                column(6, align = "center",
#                       actionBttn("refresh", "更新", style = "fill", color = "primary")),
#                column(6, align = "center",
#                       actionBttn("analyze", "解析実行", style = "gradient", color = "success"))
#              ),
#              br(),
#              fluidRow(
#                column(12, align = "center",
#                       actionBttn("run_tasks", "タスク診断実行",
#                                  style = "bordered", color = "warning"))
#              )),
#     tabPanel("デバッグログ", DTOutput("debugLogTable")),
#     tabPanel("内部構造可視化", verbatimTextOutput("shinyDebug"))
#   )
# )
# 
# # --- server 定義 ---
# server <- function(input, output, session) {
#   
#   project_root <- "C:/Users/user/Desktop/test7/debugTool7"
#   
#   # --- ファイル一覧 ---
#   output$fileTable <- renderDT({
#     df <- data.frame(
#       ファイル名 = basename(list.files(project_root)),
#       パス = list.files(project_root, full.names = TRUE),
#       stringsAsFactors = FALSE
#     )
#     datatable(df)
#   })
#   
#   # --- ディレクトリツリー ---
#   output$tree <- renderTree({
#     list("DebugTool7" = list.files(project_root))
#   })
#   
#   # --- デバッグログ ---
#   log_data <- reactiveVal(data.frame(
#     時刻 = character(), タスク = character(),
#     ステータス = character(), メッセージ = character(),
#     stringsAsFactors = FALSE
#   ))
#   
#   add_log_entry <- function(task, status, message) {
#     add_log(task, status, message)
#     df <- log_data()
#     df <- rbind(df, data.frame(
#       時刻 = format(Sys.time(), "%H:%M:%S"),
#       タスク = task, ステータス = status, メッセージ = message,
#       stringsAsFactors = FALSE
#     ))
#     log_data(df)
#   }
#   
#   output$debugLogTable <- renderDT({
#     datatable(log_data(), options = list(pageLength = 10))
#   })
#   
#   # --- 操作イベント ---
#   observeEvent(input$refresh, {
#     add_log_entry("更新", "✅ 成功", "ファイル一覧を更新しました。")
#   })
#   
#   observeEvent(input$analyze, {
#     add_log_entry("解析実行", "⌛ 実行中", "解析を開始しました。")
#     Sys.sleep(1)
#     add_log_entry("解析実行", "✅ 成功", "解析が完了しました。")
#   })
#   
#   observeEvent(input$run_tasks, {
#     add_log_entry("タスク診断", "✅ 成功", "すべてのタスクを仮実行しました。")
#   })
#   
#   # --- 内部構造可視化用 ---
#   output$shinyDebug <- renderPrint({
#     inputs <- reactiveValuesToList(input)
#     cat("[INFO] 現在の Shiny 入力状態:\n")
#     print(names(inputs))
#     cat("\n[INFO] 現在のセッション情報:\n")
#     print(session$clientData)
#     cat("\n[INFO] 現在の reactiveValues:\n")
#     print(log_data())
#   })
#   
#   # --- セッション終了ログ ---
#   session$onSessionEnded(function() {
#     cat("[INFO] Shiny セッション終了\n")
#   })
#   
#   cat("[INFO] server 関数設定完了\n")
# }
# 
# # --- 起動 ---
# cat("[INFO] Shiny アプリ起動準備完了\n")
# 
# app <- shinyApp(ui = ui, server = server)
# 
# # ポート固定 + 外部ブラウザ + ブロック回避
# shiny::runApp(app,
#               host = "127.0.0.1",
#               port = 8888,
#               launch.browser = TRUE)
# 
# cat("[INFO] 起動完了\n")
# *ボタン押下や UI 操作の input がリアルタイムで画面上に表示される「ライブデバッグタブ」**を追加した完全版 Shiny スクリプトを提示します。

###################################################################
# --- launch_debugtool7_test_liveDebug.R ---
##################################################################
#C:/Users/user/Desktop/test7/debugTool7/launch_debugtool7_test_liveDebug.R
# 実行方法
# setwd("C:/Users/user/Desktop/test7/debugTool7")
# source("launch_debugtool7_test_liveDebug.R")



cat("\n=== DebugTool7 総合テスト 完全版 + ライブデバッグ ===\n")

suppressPackageStartupMessages({
  library(shiny)
  library(shinydashboard)
  library(shinyWidgets)
  library(shinyTree)
  library(DT)
})

# --- ダミーログ関数 ---
add_log <- function(task, status, message) {
  cat(sprintf("[LOG] %s | %s | %s\n", task, status, message))
}

# --- UI定義 ---
ui <- fluidPage(
  titlePanel("DebugTool7 総合テスト版 (ライブデバッグ付き)"),
  tabsetPanel(
    id = "mainTabs",
    type = "tabs",
    tabPanel("ファイル一覧", DTOutput("fileTable")),
    tabPanel("ディレクトリツリー", shinyTree("tree")),
    tabPanel("進捗状況",
             fluidRow(
               column(6, align = "center",
                      actionBttn("refresh", "更新", style = "fill", color = "primary")),
               column(6, align = "center",
                      actionBttn("analyze", "解析実行", style = "gradient", color = "success"))
             ),
             br(),
             fluidRow(
               column(12, align = "center",
                      actionBttn("run_tasks", "タスク診断実行",
                                 style = "bordered", color = "warning"))
             )),
    tabPanel("デバッグログ", DTOutput("debugLogTable")),
    tabPanel("内部構造可視化", verbatimTextOutput("shinyDebug")),
    tabPanel("ライブデバッグ",
             verbatimTextOutput("liveInputLog"))
  )
)

# --- server 定義 ---
server <- function(input, output, session) {
  
  project_root <- "C:/Users/user/Desktop/test7/debugTool7"
  
  # --- ファイル一覧 ---
  output$fileTable <- renderDT({
    df <- data.frame(
      ファイル名 = basename(list.files(project_root)),
      パス = list.files(project_root, full.names = TRUE),
      stringsAsFactors = FALSE
    )
    datatable(df)
  })
  
  # --- ディレクトリツリー ---
  output$tree <- renderTree({
    list("DebugTool7" = list.files(project_root))
  })
  
  # --- デバッグログ ---
  log_data <- reactiveVal(data.frame(
    時刻 = character(), タスク = character(),
    ステータス = character(), メッセージ = character(),
    stringsAsFactors = FALSE
  ))
  
  add_log_entry <- function(task, status, message) {
    add_log(task, status, message)
    df <- log_data()
    df <- rbind(df, data.frame(
      時刻 = format(Sys.time(), "%H:%M:%S"),
      タスク = task, ステータス = status, メッセージ = message,
      stringsAsFactors = FALSE
    ))
    log_data(df)
  }
  
  output$debugLogTable <- renderDT({
    datatable(log_data(), options = list(pageLength = 10))
  })
  
  # --- 操作イベント ---
  observeEvent(input$refresh, {
    add_log_entry("更新", "✅ 成功", "ファイル一覧を更新しました。")
  })
  
  observeEvent(input$analyze, {
    add_log_entry("解析実行", "⌛ 実行中", "解析を開始しました。")
    Sys.sleep(1)
    add_log_entry("解析実行", "✅ 成功", "解析が完了しました。")
  })
  
  observeEvent(input$run_tasks, {
    add_log_entry("タスク診断", "✅ 成功", "すべてのタスクを仮実行しました。")
  })
  
  # --- 内部構造可視化 ---
  output$shinyDebug <- renderPrint({
    inputs <- reactiveValuesToList(input)
    cat("[INFO] 現在の Shiny 入力状態:\n")
    print(names(inputs))
    cat("\n[INFO] 現在のセッション情報:\n")
    print(session$clientData)
    cat("\n[INFO] 現在の reactiveValues:\n")
    print(log_data())
  })
  
  # --- ライブデバッグタブ ---
  output$liveInputLog <- renderPrint({
    # 0.5秒ごとに自動更新
    invalidateLater(500, session)
    inputs <- reactiveValuesToList(input)
    cat("[LIVE INPUT LOG] 現在の input 状態:\n")
    for(nm in names(inputs)) {
      val <- inputs[[nm]]
      # 値が長すぎる場合は省略
      if(is.character(val) && nchar(val) > 100) val <- paste0(substr(val, 1, 100), "...")
      cat(sprintf("%s : %s\n", nm, toString(val)))
    }
  })
  
  # --- セッション終了ログ ---
  session$onSessionEnded(function() {
    cat("[INFO] Shiny セッション終了\n")
  })
  
  cat("[INFO] server 関数設定完了\n")
}

# --- 起動 ---
cat("[INFO] Shiny アプリ起動準備完了\n")

app <- shinyApp(ui = ui, server = server)

# ポート固定 + 外部ブラウザ + ブロック回避
shiny::runApp(app,
              host = "127.0.0.1",
              port = 8888,
              launch.browser = TRUE)

cat("[INFO] 起動完了\n")

#################################################################
#さらに一歩進めて、**「どの reactive / observe / observeEvent がいつ更新されたかをリアルタイムに追跡・表示するライブトラッキング機能」**を Shiny に組み込んだバージョンを作ります。
# 
# 🔹 特徴
# 
# リアルタイム reactive 更新ログ
# 
# log_data の更新やボタン押下、解析イベントなどが 実行された瞬間にログ表示
# 
# 更新タイムスタンプ付き
# 
# どの reactive がいつ更新されたか一目で分かる
# 
# ライブデバッグタブと統合
# 
# input の変化、reactiveValues の変化、observeEvent の実行を 一画面で可視化

# Shiny サーバが正常かどうかの確認
# 
# UI→input→reactive→ログまでのフロー確認
# 
# タスクや解析の挙動確認
# 
# すべてを一画面で追跡できる状態になりま

###########################################################
# --- launch_debugtool7_test_liveReactive.R ---
##########################################################
#C:/Users/user/Desktop/test7/debugTool7/launch_debugtool7_test_liveReactive.R
# 実行方法
# setwd("C:/Users/user/Desktop/test7/debugTool7")
# source("launch_debugtool7_test_liveReactive.R")



cat("\n=== DebugTool7 総合テスト + ライブリアクティブ追跡 ===\n")

suppressPackageStartupMessages({
  library(shiny)
  library(shinydashboard)
  library(shinyWidgets)
  library(shinyTree)
  library(DT)
})

# --- ダミーログ関数 ---
add_log <- function(task, status, message) {
  cat(sprintf("[LOG] %s | %s | %s\n", task, status, message))
}

# --- UI定義 ---
ui <- fluidPage(
  titlePanel("DebugTool7 ライブリアクティブ追跡版"),
  tabsetPanel(
    id = "mainTabs",
    type = "tabs",
    tabPanel("ファイル一覧", DTOutput("fileTable")),
    tabPanel("ディレクトリツリー", shinyTree("tree")),
    tabPanel("進捗状況",
             fluidRow(
               column(6, align = "center",
                      actionBttn("refresh", "更新", style = "fill", color = "primary")),
               column(6, align = "center",
                      actionBttn("analyze", "解析実行", style = "gradient", color = "success"))
             ),
             br(),
             fluidRow(
               column(12, align = "center",
                      actionBttn("run_tasks", "タスク診断実行",
                                 style = "bordered", color = "warning"))
             )),
    tabPanel("デバッグログ", DTOutput("debugLogTable")),
    tabPanel("内部構造可視化", verbatimTextOutput("shinyDebug")),
    tabPanel("ライブデバッグ", verbatimTextOutput("liveInputLog")),
    tabPanel("リアクティブ追跡", verbatimTextOutput("liveReactiveLog"))
  )
)

# --- server 定義 ---
server <- function(input, output, session) {
  
  project_root <- "C:/Users/user/Desktop/test7/debugTool7"
  
  # --- ファイル一覧 ---
  output$fileTable <- renderDT({
    df <- data.frame(
      ファイル名 = basename(list.files(project_root)),
      パス = list.files(project_root, full.names = TRUE),
      stringsAsFactors = FALSE
    )
    datatable(df)
  })
  
  # --- ディレクトリツリー ---
  output$tree <- renderTree({
    list("DebugTool7" = list.files(project_root))
  })
  
  # --- デバッグログ ---
  log_data <- reactiveVal(data.frame(
    時刻 = character(), タスク = character(),
    ステータス = character(), メッセージ = character(),
    stringsAsFactors = FALSE
  ))
  
  # --- ライブリアクティブログ ---
  reactive_log <- reactiveVal(data.frame(
    時刻 = character(),
    reactive_name = character(),
    value_summary = character(),
    stringsAsFactors = FALSE
  ))
  
  log_reactive <- function(name, val) {
    df <- reactive_log()
    df <- rbind(df, data.frame(
      時刻 = format(Sys.time(), "%H:%M:%S"),
      reactive_name = name,
      value_summary = ifelse(is.null(val), "NULL", toString(val)),
      stringsAsFactors = FALSE
    ))
    reactive_log(df)
  }
  
  # --- サーバ内部関数で更新時に記録 ---
  add_log_entry <- function(task, status, message) {
    add_log(task, status, message)
    df <- log_data()
    df <- rbind(df, data.frame(
      時刻 = format(Sys.time(), "%H:%M:%S"),
      タスク = task,
      ステータス = status,
      メッセージ = message,
      stringsAsFactors = FALSE
    ))
    log_data(df)
    # 同時に reactive_log にも記録
    log_reactive(task, paste0(status, " | ", message))
  }
  
  output$debugLogTable <- renderDT({
    datatable(log_data(), options = list(pageLength = 10))
  })
  
  # --- 操作イベント ---
  observeEvent(input$refresh, {
    add_log_entry("更新", "✅ 成功", "ファイル一覧を更新しました。")
  })
  
  observeEvent(input$analyze, {
    add_log_entry("解析実行", "⌛ 実行中", "解析を開始しました。")
    Sys.sleep(1)
    add_log_entry("解析実行", "✅ 成功", "解析が完了しました。")
  })
  
  observeEvent(input$run_tasks, {
    add_log_entry("タスク診断", "✅ 成功", "すべてのタスクを仮実行しました。")
  })
  
  # --- 内部構造可視化 ---
  output$shinyDebug <- renderPrint({
    inputs <- reactiveValuesToList(input)
    cat("[INFO] 現在の Shiny 入力状態:\n")
    print(names(inputs))
    cat("\n[INFO] 現在のセッション情報:\n")
    print(session$clientData)
    cat("\n[INFO] 現在の reactiveValues:\n")
    print(log_data())
  })
  
  # --- ライブデバッグ ---
  output$liveInputLog <- renderPrint({
    invalidateLater(500, session)
    inputs <- reactiveValuesToList(input)
    cat("[LIVE INPUT LOG] 現在の input 状態:\n")
    for(nm in names(inputs)) {
      val <- inputs[[nm]]
      if(is.character(val) && nchar(val) > 100) val <- paste0(substr(val,1,100),"...")
      cat(sprintf("%s : %s\n", nm, toString(val)))
    }
  })
  
  # --- ライブリアクティブ追跡 ---
  output$liveReactiveLog <- renderPrint({
    invalidateLater(500, session)
    df <- reactive_log()
    cat("[LIVE REACTIVE LOG] 更新履歴:\n")
    if(nrow(df) > 0) {
      print(df[(nrow(df)-9):nrow(df), , drop=FALSE]) # 最新10件のみ表示
    } else {
      cat("まだ更新はありません。\n")
    }
  })
  
  # --- セッション終了ログ ---
  session$onSessionEnded(function() {
    cat("[INFO] Shiny セッション終了\n")
  })
  
  cat("[INFO] server 関数設定完了\n")
}

# --- 起動 ---
cat("[INFO] Shiny アプリ起動準備完了\n")

app <- shinyApp(ui = ui, server = server)

shiny::runApp(app,
              host = "127.0.0.1",
              port = 8888,
              launch.browser = TRUE)

cat("[INFO] 起動完了\n")

