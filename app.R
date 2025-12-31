#C:/Users/user/Desktop/test7/debugTool7/app.R
# 【③】Shinyメインファイル：app.R（統合版）
# 
# 最後に、UI・Server 双方にキャッシュ管理モジュールを統合します。
# ============================================================
# DebugTool7: Shinyアプリ統合版（キャッシュ管理＋黒単色表示）
# ============================================================

library(shiny)
library(plotly)
source("R/load_data.R")
source("modules/cache_module.R")

ui <- fluidPage(
  titlePanel("DebugTool7: 時系列データビューア"),
  
  sidebarLayout(
    sidebarPanel(
      fileInput("file1", "CSVファイル選択", accept = ".csv"),
      numericInput("time_value", "時間間隔（数値）:", value = 1, min = 1),
      selectInput("time_unit", "時間単位:",
                  choices = c("分" = "minutes", "時" = "hours", "日" = "days")),
      actionButton("loadData", "データ読込"),
      hr(),
      actionButton("show_cache", "キャッシュ管理を開く", icon = icon("database")),
      textOutput("status")
    ),
    
    mainPanel(
      tabsetPanel(
        tabPanel("ローソク足チャート", plotlyOutput("chart")),
        tabPanel("キャッシュ管理", cacheModuleUI("cache_module"))
      )
    )
  )
)

server <- function(input, output, session) {
  df_reactive <- reactiveVal(NULL)
  
  observeEvent(input$loadData, {
    req(input$file1)
    df <- load_data(input$file1$datapath, input$time_value, input$time_unit)
    df_reactive(df)
    output$status <- renderText(paste("データ読込完了:", nrow(df), "行"))
  })
  
  output$chart <- renderPlotly({
    req(df_reactive())
    render_chart(df_reactive())
  })
  
  # キャッシュ管理モジュール呼び出し
  callModule(cacheModuleServer, "cache_module")
}

shinyApp(ui, server)
