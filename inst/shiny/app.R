#C:/Users/user/Desktop/test7/debugTool7/inst/shiny/app.R
library(shiny)
source("R/load_data.R")
source("R/plotting.R")
source("R/utils.R")
source("inst/shiny/modules/fileInput_module.R")
source("inst/shiny/modules/oscillator_module.R")

ui <- fluidPage(
  titlePanel("自由時間選択＋複数オシレーター Shiny アプリ"),
  sidebarLayout(
    sidebarPanel(
      fileInputUI("csv_file_module"),
      selectInput("y_col", "表示列", choices = c("Open","High","Low","Close","Volume"), selected = "Close"),
      numericInput("refresh_sec", "自動更新間隔 (秒)", value = 10, min = 1)
    ),
    mainPanel(
      plotOutput("plot_price"),
      plotOutput("plot_sma"),
      plotOutput("plot_rsi")
    )
  )
)

server <- function(input, output, session) {
  # データ読み込み
  data <- fileInputServer("csv_file_module")
  
  # 自動更新タイマー
  autoInvalidate <- reactiveTimer(intervalMs = 1000 * isolate(input$refresh_sec))
  
  observe({
    autoInvalidate()
    df <- data()
    req(df)
    df <- computeOscillators(df)
    
    plots <- oscillatorPlot(df)
    
    output$plot_price <- renderPlot({ plots$price })
    output$plot_sma   <- renderPlot({ plots$sma })
    output$plot_rsi   <- renderPlot({ plots$rsi })
  })
}

shinyApp(ui, server)
