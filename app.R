#C:/Users/user/Desktop/test7/debugTool7/inst/shiny/app.R
library(shiny)
library(plotly)
# R フォルダ
source("../../R/load_data.R")
source("../../R/plotting.R")
source("../../R/stats.R")
source("../../R/utils.R")

# modules フォルダ
source("../../modules/fileInput_module.R")
source("../../modules/plot_module.R")
source("../../modules/oscillator_module.R")
source("../../modules/debug_module.R")

ui <- fluidPage(
  titlePanel("汎用 Shiny データ解析"),
  
  sidebarLayout(
    sidebarPanel(
      fileInputUI("csv_file_module"),
      selectInput("round_unit","丸め単位",choices=c("なし","1 min","5 min","15 min","30 min","45 min","60 min"),selected="5 min"),
      selectInput("y_col","表示列",choices=c("Open","High","Low","Close","Volume"),selected="Close"),
      selectInput("oscillator","オシレータ",choices=c("RSI","MACD","Stochastic","CCI","Williams %R"),selected="RSI"),
      selectInput("debug_item","デバッグ項目",choices=c("Open","High","Low","Close","Volume","datetime"),multiple=TRUE,selected=c("Close","Volume"))
    ),
    mainPanel(
      plotlyOutput("plot_output"),
      plotlyOutput("osc_output"),
      tableOutput("debug_output")
    )
  )
)

server <- function(input, output, session) {
  df <- callModule(fileInputServer,"csv_file_module")
  callModule(plotModuleServer,"plot_output",df,input$y_col,input$round_unit)
  callModule(oscillatorModuleServer,"osc_output",df,input$oscillator)
  callModule(debugModuleServer,"debug_output",df,input$debug_item)
}

shinyApp(ui, server)
