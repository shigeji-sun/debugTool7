#C:/Users/user/Desktop/test7/debugTool7/inst/shiny_tree_app/ui_shiny_tree_tabview.R
# DebugTool7 プロジェクト構造（最新版）
# C:/Users/user/Desktop/test7/debugTool7/
#   │
# ├─ launch_debugtool7.R              ← ★ 実行エントリ（Shiny起動）
# │
# ├─ config/
#   │   └─ debug_targets.csv            ← 各デバッグタスクのON/OFF設定
# │
# ├─ R/
#   │   ├─ debug_functions.R            ← devtools_check / lintr / stylerなどの実処理
# │   └─ （その他Rモジュール）
# │
# ├─ modules/
#   │   └─ debug_module.R               ← Shiny拡張モジュール（UI・Server）
# │
# ├─ inst/
#   │   └─ shiny_tree_app/
#   │       ├─ ui_shiny_tree_tabview.R  ← ★ UI定義ファイル（画面構成）
# │       └─ server_shiny_tree.R      ← ★ サーバーロジック（イベント制御）
# │
# └─ logs/                            ← （今後追加予定：ログ保存フォルダ）


# 実行の仕組み（呼び出し関係）
# RStudioコンソールで実行
# 
# .rs.restartR()
# setwd("C:/Users/user/Desktop/test7/debugTool7")
# source("launch_debugtool7.R")
# launch_debugtool7.R が行うこと
# 
# 作業ディレクトリ (debugTool7) を設定
# 
# 必要なパッケージをロード（shiny, shinydashboard, DT, など）
# 
# 下記を source() で読み込む：
# 
# inst/shiny_tree_app/ui_shiny_tree_tabview.R
# inst/shiny_tree_app/server_shiny_tree.R
# 
# 
# 最後に：
# 
# shiny::shinyApp(ui = ui, server = server)
# 
# 
# を呼び出し、Shinyアプリ全体を起動。
# 
# Shiny内部構成
# 
# ui_shiny_tree_tabview.R → アプリ画面全体のUI構成を提供
# 
# server_shiny_tree.R → UIでの操作（ボタン、ツリー、進捗バー）に対応する処理を定義
# 
# 両者を shinyApp(ui = ui, server = server) で統合
# 
# 結果
# 
# ブラウザまたはRStudioのShinyビューアで
# DebugTool7 Tree Viewer が起動。
# 
# 内部的には launch_debugtool7.R がすべてを束ねる「ランチャー」として機能。
# 
# ✅ まとめ図（呼び出し関係）
# (1) 実行者: あなた
# │
# ▼
# launch_debugtool7.R  ──────────────┐
# │                             │
# ├─ source("inst/shiny_tree_app/ui_shiny_tree_tabview.R") → 変数 ui を定義
# │
# ├─ source("inst/shiny_tree_app/server_shiny_tree.R")      → 変数 server を定義
# │
# ▼
# shiny::shinyApp(ui = ui, server = server)
# │
# ▼
# Shinyアプリ起動（UI＋Server動作開始）
# 
# ✅ 重要なポイント
# 
# launch_debugtool7.R は「メイン起動スクリプト」であり、個々のUI・Serverファイルを明示的に呼び出す中継役 です。
# 
# ui_shiny_tree_tabview.R と server_shiny_tree.R はそれぞれ「部品」であり、
# 単体で実行してもアプリは動かない（両方セットで必要）設計です。
# 
# この構成は Rパッケージ構造（inst/フォルダ配下にShinyを格納）に準拠しており、
# 後に devtools::install() でパッケージ化しても動作可能なように整理されています。
# 
# ✅ 実行フローまとめ
# 手順	実行者	処理内容	結果
# 1	ユーザー	source("launch_debugtool7.R")	メインスクリプトを起動
# 2	R	ui / server を読み込み	Shiny構成読み込み完了
# 3	R	shiny::shinyApp(ui, server) 実行	ブラウザでUI起動
# 4	Shiny	イベント検出 (refresh, analyze)	結果テーブルに反映
# 
# この構造を理解しておくと、
# 今後「launch_debugtool7.R に新しい Shiny モジュールを追加」などの拡張をしても、
# 迷わず安全に編集できます。
# ===============================================================
# ui_shiny_tree_tabview.R : DebugTool7 Tree Viewer（4タブ完全版）
# ===============================================================

# library(shiny)
# library(shinydashboard)
# library(shinyWidgets)
# library(shinyTree)
# library(DT)
# 
# ui <- fluidPage(
#   titlePanel("DebugTool7 Tree Viewer"),
#   
#   tabsetPanel(
#     id = "mainTabs",
#     type = "tabs",
#     
#     # --- タブ1：ファイル一覧 ---
#     tabPanel(
#       title = "ファイル一覧",
#       fluidRow(
#         column(
#           width = 12,
#           box(
#             title = "ファイル一覧テーブル",
#             width = 12,
#             solidHeader = TRUE,
#             status = "primary",
#             DTOutput("fileTable")
#           )
#         )
#       )
#     ),
#     
#     # --- タブ2：ディレクトリツリー ---
#     tabPanel(
#       title = "ディレクトリツリー",
#       fluidRow(
#         column(
#           width = 12,
#           box(
#             title = "ディレクトリ構造",
#             width = 12,
#             solidHeader = TRUE,
#             status = "info",
#             shinyTree(
#               "tree",
#               checkbox = FALSE,
#               theme = "proton",
#               themeIcons = TRUE,
#               themeDots = TRUE
#             ),
#             tags$style(HTML("
#               .jstree-icon.jstree-ocl {
#                 font-size: 18px !important;
#                 margin-right: 4px;
#               }
#               .jstree-anchor .jstree-icon.jstree-themeicon {
#                 color: #f4c542 !important;
#               }
#               .jstree-anchor span {
#                 color: #f5f5f5 !important;
#               }
#               .jstree-clicked {
#                 background-color: #007bff !important;
#                 color: white !important;
#               }
#             "))
#           )
#         )
#       )
#     ),
#     # --- タブ3：進捗状況 ---
#     tabPanel(
#       title = "進捗状況",
#       fluidRow(
#         column(
#           width = 12,
#           box(
#             title = "進捗バー",
#             width = 12,
#             solidHeader = TRUE,
#             status = "success",
#             progressBar(
#               id = "progress_bar",
#               value = 0,
#               total = 100,
#               title = "進捗",
#               display_pct = TRUE,
#               striped = TRUE
#             )
#           )
#         )
#       ),
#       br(),
#       fluidRow(
#         column(
#           width = 6, align = "center",
#           actionBttn("refresh", "更新", style = "fill", color = "primary")
#         ),
#         column(
#           width = 6, align = "center",
#           actionBttn("analyze", "解析実行", style = "gradient", color = "success")
#         )
#       )
#     ),
#     
#     # --- タブ4：デバッグ機能ログ出力 ---
#     tabPanel(
#       title = "デバッグ機能ログ出力",
#       fluidRow(
#         column(
#           width = 12,
#           box(
#             title = "デバッグ結果一覧",
#             width = 12,
#             solidHeader = TRUE,
#             status = "warning",
#             DTOutput("debugLogTable")
#           )
#         )
#       )
#     )
#   )
# )

# 完全版：ui_shiny_tree_tabview.R（2026-01-17 修正版）

# RStudio コンソールで以下を実行：
# .rs.restartR()
# setwd("C:/Users/user/Desktop/test7/debugTool7")
# source("launch_debugtool7.R")
# 正常起動時のShiny画面構成（期待結果）：
# 
# タブ1：ファイル一覧（DataTable）
# 
# タブ2：ディレクトリツリー（shinyTree構造）
# 
# タブ3：進捗状況（更新／解析実行／タスク診断ボタン）
# 
# タブ4：デバッグ機能ログ出力（ログ履歴）

# ===============================================================
# ui_shiny_tree_tabview.R : DebugTool7 Tree Viewer（4タブ＋タスク診断統合版）
# ===============================================================

library(shiny)
library(shinydashboard)
library(shinyWidgets)
library(shinyTree)
library(DT)

ui <- fluidPage(
  titlePanel("DebugTool7 Tree Viewer"),
  
  tabsetPanel(
    id = "mainTabs",
    type = "tabs",
    
    # --- タブ1：ファイル一覧 ---
    tabPanel(
      title = "ファイル一覧",
      fluidRow(
        column(
          width = 12,
          box(
            title = "ファイル一覧テーブル",
            width = 12,
            solidHeader = TRUE,
            status = "primary",
            DTOutput("fileTable")
          )
        )
      )
    ),
    
    # --- タブ2：ディレクトリツリー ---
    tabPanel(
      title = "ディレクトリツリー",
      fluidRow(
        column(
          width = 12,
          box(
            title = "ディレクトリ構造",
            width = 12,
            solidHeader = TRUE,
            status = "info",
            shinyTree(
              "tree",
              checkbox = FALSE,
              theme = "proton",
              themeIcons = TRUE,
              themeDots = TRUE
            ),
            tags$style(HTML("
              .jstree-icon.jstree-ocl {
                font-size: 18px !important;
                margin-right: 4px;
              }
              .jstree-anchor .jstree-icon.jstree-themeicon {
                color: #f4c542 !important;
              }
              .jstree-anchor span {
                color: #f5f5f5 !important;
              }
              .jstree-clicked {
                background-color: #007bff !important;
                color: white !important;
              }
            "))
          )
        )
      )
    ),
    
    # --- タブ3：進捗状況 ---
    tabPanel(
      title = "進捗状況",
      fluidRow(
        column(
          width = 12,
          box(
            title = "進捗バー",
            width = 12,
            solidHeader = TRUE,
            status = "success",
            progressBar(
              id = "progress_bar",
              value = 0,
              total = 100,
              title = "進捗",
              display_pct = TRUE,
              striped = TRUE
            )
          )
        )
      ),
      br(),
      fluidRow(
        column(
          width = 4, align = "center",
          actionBttn("refresh", "更新", style = "fill", color = "primary")
        ),
        column(
          width = 4, align = "center",
          actionBttn("analyze", "解析実行", style = "gradient", color = "success")
        ),
        column(
          width = 4, align = "center",
          actionBttn("run_tasks",
                     "タスク診断（lintr / styler / check）実行",
                     style = "bordered", color = "warning")
        )
      )
    ),
    
    # --- タブ4：デバッグ機能ログ出力 ---
    tabPanel(
      title = "デバッグ機能ログ出力",
      fluidRow(
        column(
          width = 12,
          box(
            title = "デバッグ結果一覧",
            width = 12,
            solidHeader = TRUE,
            status = "warning",
            DTOutput("debugLogTable")
          )
        )
      )
    )
  )
)


