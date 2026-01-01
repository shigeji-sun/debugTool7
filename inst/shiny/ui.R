#C:/Users/user/Desktop/test7/debugTool7/inst/shiny/ui.R
library(shiny)
library(DT)
library(plotly)

fluidPage(
  titlePanel("DebugTool7：ローソク足＋オシレーター表示"),
  
  sidebarLayout(
    sidebarPanel(
      fileInput("file_csv", "CSVファイル選択", accept = ".csv"),
      dateRangeInput("date_range", "表示期間",
                     start = Sys.Date() - 30, end = Sys.Date()),
      selectInput("color_incr", "陽線色", choices = c("黒","赤","緑"), selected = "黒"),
      selectInput("color_decr", "陰線色", choices = c("黒","赤","緑"), selected = "黒"),
      checkboxGroupInput("indicators", "表示オシレーター",
                         choices = c("RSI","MACD","SMA"), selected = c("RSI")),
      actionButton("save_cache", "キャッシュ保存"),
      actionButton("clear_cache", "キャッシュ削除"),
      hr(),
      verbatimTextOutput("debugInfo")
    ),
    
    mainPanel(
      DTOutput("dataTable"),
      plotlyOutput("candlePlot"),
      DTOutput("cacheTable")
    )
  )
)
