# ファイル名: DebugTool7_Full8Tabs.R
# 保存場所例: C:/Users/user/Desktop/test7/debugTool7/DebugTool7_Full8Tabs.R
# 注意: UTF-8 (BOMなし)で保存してください

library(shiny)
library(shinyjs)
library(shinyWidgets)
library(DT)
library(dplyr)
library(lubridate)
library(ggplot2)
library(plotly)
library(lintr)
library(devtools)
library(usethis)
library(testthat)

# 共通ログ関数
add_log <- function(type, message) {
  cat(paste0("[", type, "] ", message, "\n"))
}

# UI -------------------------------------------------------------
ui <- fluidPage(
  useShinyjs(),
  titlePanel("DebugTool7 - 8 Tabs"),
  sidebarLayout(
    sidebarPanel(
      width = 3,
      h4("操作パネル"),
      actionButton("runLint", "Lint実行"),
      actionButton("runTest", "テスト実行")
    ),
    mainPanel(
      width = 9,
      tabsetPanel(
        tabPanel("ファイル一覧", DTOutput("fileTable")),
        tabPanel("デイレクトリーツリー", verbatimTextOutput("dirTree")),
        tabPanel("Lint結果", DTOutput("lintTable")),
        tabPanel("テスト結果", verbatimTextOutput("testResult")),
        tabPanel("構造チェック", verbatimTextOutput("structureCheck")),
        tabPanel("ログ", verbatimTextOutput("logOutput")),
        tabPanel("グラフ", plotlyOutput("plotGraph")),
        tabPanel("その他", verbatimTextOutput("otherInfo"))
      )
    )
  )
)

# SERVER ----------------------------------------------------------
server <- function(input, output, session) {
  
  sharedEnv <- new.env()
  
  # ファイル一覧表示
  output$fileTable <- renderDT({
    files <- list.files(path = ".", full.names = TRUE)
    datatable(data.frame(File = files), options = list(pageLength = 10))
  })
  
  # ディレクトリーツリー
  output$dirTree <- renderPrint({
    list.files(path = ".", recursive = TRUE)
  })
  
  # Lint実行
  observeEvent(input$runLint, {
    tryCatch({
      rFiles <- list.files(pattern = "\\.R$", recursive = TRUE)
      lints <- lapply(rFiles, lintr::lint)
      lintDF <- data.frame(
        ファイル = unlist(lapply(lints, function(x) x$filename)),
        行 = unlist(lapply(lints, function(x) x$line_number)),
        メッセージ = unlist(lapply(lints, function(x) x$message)),
        種類 = unlist(lapply(lints, function(x) x$type)),
        stringsAsFactors = FALSE
      )
      output$lintTable <- renderDT({ datatable(lintDF, options = list(pageLength = 10)) })
      add_log("Lint", paste(length(lints), "ファイルをチェックしました"))
    }, error = function(e) {
      add_log("Lint", e$message)
    })
  })
  
  # テスト実行
  observeEvent(input$runTest, {
    tryCatch({
      testRes <- testthat::test_dir("tests", reporter = "summary")
      output$testResult <- renderPrint({ testRes })
      add_log("Test", "テスト実行完了")
    }, error = function(e) {
      add_log("Test", e$message)
    })
  })
  
  # 構造チェック（仮）
  output$structureCheck <- renderPrint({
    "UIとServerの構造チェックはここに出力"
  })
  
  # ログ出力
  output$logOutput <- renderPrint({
    "操作ログがここに表示されます"
  })
  
  # グラフ（サンプル）
  output$plotGraph <- renderPlotly({
    plot_ly(data = iris, x = ~Sepal.Length, y = ~Petal.Length,
            color = ~Species, type = "scatter", mode = "markers")
  })
  
  # その他（仮）
  output$otherInfo <- renderPrint({
    "その他情報"
  })
  
}

# Run the application
shinyApp(ui = ui, server = server)
