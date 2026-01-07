
# ===============================================================
# ui_shiny_tree_dashboard.R : Shiny Tree Viewer (Dashboard構成)
# ===============================================================

library(shiny)
library(shinydashboard)
library(DT)
library(shinyTree)
library(shinyWidgets)

ui <- dashboardPage(
  dashboardHeader(title = "DebugTool7 Tree Viewer"),
  dashboardSidebar(
    sidebarMenu(
      menuItem("構造ビュー", tabName = "structure", icon = icon("sitemap")),
      menuItem("進捗・状態", tabName = "progress", icon = icon("chart-line")),
      hr(),
      actionButton("refresh", "更新", icon = icon("sync")),
      actionButton("analyze", "解析実行", icon = icon("play")),
      hr(),
      helpText("DebugTool7 ディレクトリ構造ビューア")
    )
  ),
  dashboardBody(
    tabItems(
      # --- 構造ビュー ---
      tabItem(tabName = "structure",
        fluidRow(
          column(
            width = 6,
            box(title = "ファイル一覧", status = "primary", solidHeader = TRUE, width = 12,
                DTOutput("fileTable"))
          ),
          column(
            width = 6,
            box(title = "ディレクトリツリー", status = "info", solidHeader = TRUE, width = 12,
                shinyTree("tree", checkbox = FALSE, theme = "default"))
          )
        )
      ),
      # --- 進捗ビュー ---
      tabItem(tabName = "progress",
        box(title = "進捗状況", status = "success", solidHeader = TRUE, width = 12,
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
    )
  )
)
