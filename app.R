#C:/Users/user/Desktop/test7/debugTool7/inst/shiny/app.R
# DebugTool7/
#   ├─ app.R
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

# R/内スクリプトを直下参照
source("R/load_data.R")
source("R/plotting.R")
source("R/stats.R")
source("R/utils.R")

# modules/内スクリプトを直下参照
source("modules/fileInput_module.R")
source("modules/plot_module.R")
source("modules/oscillator_module.R")
source("modules/debug_module.R")

ui <- fluidPage(
  titlePanel("汎用 Shiny データ解析（ローソク足＋オシレータ）"),
  sidebarLayout(
    sidebarPanel(
      fileInputUI("csv_file_module"),
      selectInput("round_unit","丸め単位",choices=c("なし","1 min","5 min","15 min","30 min","45 min","60 min"), selected="5 min"),
      selectInput("oscillator","オシレータ",choices=c("RSI","MACD","Stochastic","CCI","Williams %R"), selected="RSI")
    ),
    mainPanel(
      plotlyOutput("ohlc_plot"),
      plotlyOutput("osc_plot"),
      tableOutput("debug_output")
    )
  )
)

server <- function(input, output, session) {
  df <- callModule(fileInputServer, "csv_file_module")
  
  # ローソク足プロット
  callModule(plotModuleServer, "ohlc_plot", df, y_col=NULL, round_unit=input$round_unit)
  
  # オシレータプロット
  callModule(oscillatorModuleServer, "osc_plot", df, osc_name=input$oscillator)
  
  # デバッグ用テーブル（全項目表示）
  callModule(debugModuleServer, "debug_output", df, items=NULL)
}

shinyApp(ui, server)
