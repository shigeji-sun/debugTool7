#C:/Users/user/Desktop/test7/debugTool7/inst/shiny_tree_app/ui_shiny_tree_tabview.R


# 起動方法（コンソール上で実行）
# .rs.restartR()
# source("C:/Users/user/Desktop/test7/debugTool7/inst/shiny_tree_app/ui_shiny_tree_tabview.R")
# source("C:/Users/user/Desktop/test7/debugTool7/inst/shiny_tree_app/server_shiny_tree.R")
# shiny::shinyApp(ui = ui, server = server)


# ===============================================================
# ui_shiny_tree_tabview.R : DebugTool7 Tree Viewer（dashboard構成・完全動作版）
# ===============================================================

library(shiny)
library(shinydashboard)
library(shinyWidgets)
library(shinyTree)
library(DT)

ui <- dashboardPage(
  dashboardHeader(title = "DebugTool7 Tree Viewer"),
  dashboardSidebar(
    sidebarMenu(
      menuItem("ファイル一覧", tabName = "files", icon = icon("table")),
      menuItem("ディレクトリツリー", tabName = "tree", icon = icon("folder-tree")),
      menuItem("進捗状況", tabName = "progress", icon = icon("chart-line"))
    )
  ),
  dashboardBody(
    tabItems(
      
      # --- タブ1：ファイル一覧 ---
      tabItem(
        tabName = "files",
        fluidRow(
          box(
            title = "ファイル一覧テーブル",
            width = 12,
            solidHeader = TRUE,
            status = "primary",
            DTOutput("fileTable")
          )
        )
      ),
      
      # --- タブ2：ディレクトリツリー ---
      tabItem(
        tabName = "tree",
        fluidRow(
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
      ),
      
      # --- タブ3：進捗状況 ---
      tabItem(
        tabName = "progress",
        fluidRow(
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
)
