#C:/Users/user/Desktop/test7/debugTool7/inst/shiny_tree_app/ui_shiny_tree.R
# ===============================================================
# ui_shiny_tree.R : Shiny Tree Viewer（統合版UI, 互換修正版）
# ===============================================================

library(shiny)
library(DT)
library(shinyTree)
library(shinyWidgets)

ui <- fluidPage(
  titlePanel("DebugTool7 Tree Viewer"),
  
  # --- 全体レイアウト構成 ---
  fluidRow(
    column(
      width = 4,
      h4("ファイル一覧"),
      DTOutput("fileTable")
    ),
    column(
      width = 8,
      h4("ディレクトリツリー"),
      shinyTree("tree", checkbox = FALSE, theme = "default")
    )
  ),
  
  hr(),
  
  # --- 下部進捗ゲージ ---
  fluidRow(
    column(
      width = 12,
      h4("進捗状況"),
      progressBar(
        id = "progress_bar",
        value = 0,
        total = 100,
        title = "進捗",
        display_pct = TRUE,
        striped = TRUE
      )
    )
  ),
  
  hr(),
  
  # --- 操作ボタン ---
  fluidRow(
    column(
      width = 12,
      actionBttn("refresh", "更新", style = "fill", color = "primary"),
      actionBttn("analyze", "解析実行", style = "gradient", color = "success")
    )
  )
)

