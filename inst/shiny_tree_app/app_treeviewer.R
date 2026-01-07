#C:/Users/user/Desktop/test7/debugTool7/inst/shiny_tree_app/app_treeviewer.R
# ===============================================================
# ui_shiny_tree_tabview.R : DebugTool7 Tree Viewer（視認性改良版）
# ===============================================================

library(shiny)
library(shinydashboard)
library(shinyWidgets)
library(shinyTree)
library(DT)

# ===============================================================
# UI定義
# ===============================================================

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
              theme = "proton",      # 明るめテーマ
              themeIcons = TRUE,      # フォルダ／ファイルアイコン表示ON
              themeDots = TRUE
            ),
            # --- 見やすさ改善CSS ---
            tags$style(HTML("
              /* 展開矢印（三角）を拡大 */
              .jstree-icon.jstree-ocl {
                font-size: 18px !important;
                margin-right: 4px;
              }

              /* フォルダアイコンを黄色に */
              .jstree-anchor .jstree-icon.jstree-themeicon {
                color: #f4c542 !important;
              }

              /* ファイル名を白に（テーマが暗い場合） */
              .jstree-anchor span {
                color: #f5f5f5 !important;
              }

              /* 選択中ノードを青強調 */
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
          width = 6,
          align = "center",
          actionBttn("refresh", "更新", style = "fill", color = "primary")
        ),
        column(
          width = 6,
          align = "center",
          actionBttn("analyze", "解析実行", style = "gradient", color = "success")
        )
      )
    )
  )
)
