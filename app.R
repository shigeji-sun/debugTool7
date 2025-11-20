#C:/Users/user/Desktop/test7/debugTool7/inst/shiny/app.R
# DebugTool7/
# ├─ app.R
# ├─ R/
# │   ├─ load_data.R
# │   ├─ plotting.R
# │   ├─ stats.R
# │   └─ utils.R
# ├─ modules/
# │   ├─ fileInput_module.R
# │   ├─ plot_module.R
# │   ├─ oscillator_module.R
# │   └─ debug_module.R
# └─ tests/test-data/
#   └─ 任意のCSV
#実行コマンド(コンソールにて実行)
#setwd("C:/Users/user/Desktop/test7/debugTool7")
#shiny::runApp("app.R")

###########    ポイント  ##########
# app.R は DebugTool7/ 直下
# R/ フォルダ内に load_data.R, plotting.R, stats.R, utils.R
# modules/ フォルダ内に fileInput_module.R, plot_module.R, oscillator_module.R, debug_module.R
# デバッグ表は全列表示（列選択なし）
# ローソク足は単色黒
# オシレータは細線かつ半透明
# 時系列データをそのまま利用（丸めはプルダウン選択可能）

library(shiny)
library(plotly)

source("R/load_data.R")
source("R/plotting.R")
source("modules/fileInput_module.R")
source("modules/plot_module.R")
source("modules/oscillator_module.R")
source("modules/debug_module.R")

ui <- fluidPage(
  titlePanel("DebugTool7: 丸め単位＋複数オシレータ＋ローソク足"),
  sidebarLayout(
    sidebarPanel(
      fileInputUI("csv_file_module"),
      selectInput("round_unit","丸め単位",
                  choices=c("なし","1 min","5 min","15 min","30 min","60 min"), selected="なし"),
      checkboxGroupInput("oscillator","表示オシレータ",
                         choices=c("RSI","MACD","Stochastic","CCI","Williams %R"),
                         selected=c("RSI")),
      actionButton("update_btn","グラフ更新")
    ),
    mainPanel(
      plotlyOutput("plot_output"),
      uiOutput("osc_output_ui"),
      tableOutput("debug_output")
    )
  )
)

server <- function(input, output, session) {
  df <- callModule(fileInputServer,"csv_file_module")
  
  observeEvent(input$update_btn,{
    df_processed <- df()
    req(df_processed)
    unit <- if(input$round_unit=="なし") NULL else input$round_unit
    if(!is.null(unit)) df_processed <- load_data(df_processed, round_unit = unit)
    
    callModule(plotModuleServer,"plot_output",reactive(df_processed))
    
    output$osc_output_ui <- renderUI({
      osc_list <- input$oscillator
      if(length(osc_list)==0) return(NULL)
      lapply(seq_along(osc_list), function(i){
        plotlyOutput(paste0("osc_output_",i))
      })
    })
    
    lapply(seq_along(input$oscillator), function(i){
      callModule(oscillatorModuleServer, paste0("osc_output_",i),
                 reactive(df_processed), input$oscillator[i])
    })
    
    callModule(debugModuleServer,"debug_output",reactive(df_processed))
  })
}

shinyApp(ui, server)
