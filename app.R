#C:/Users/user/Desktop/test7/debugTool7/app.R
# 実行方法：
# 
# setwd("C:/Users/user/Desktop/test7/debugTool7")
# shiny::runApp("app.R")
# DebugTool7 拡張版 最終構成（ファイル名・保存先明示）
# DebugTool7/                        <- プロジェクトルート
# │
# ├─ R/                              <- R スクリプト本体
# │   ├─ load_data.R                 <- CSV/キャッシュ読み込み
# │   ├─ preprocess_data.R           <- 列名統一・型変換
# │   ├─ plot_candlestick.R          <- ローソク足描画（Plotly）
# │   └─ debug_functions.R           <- デバッグ用関数
# │
# ├─ inst/shiny/                      <- Shiny アプリ本体
# │   ├─ ui.R                         <- UI 定義
# │   └─ server.R                     <- Server 処理
# │
# ├─ data_cache/                       <- 前処理済みキャッシュ保存（自動生成される）
# │   └─ *.rds
# │
# ├─ logs/                             <- デバッグログ自動生成される）
# │   └─ debug.log
# │
# ├─ tests/test-data/                  <- サンプル CSV
# │   └─ sample.csv
# │
# └─ ConfigurationMap.R                <- システム構造・モジュール管理

# 1. R スクリプト内容
# ファイル: R/load_data.R
# CSV またはキャッシュ読み込み
load_data <- function(file_path) {
  if (!file.exists(file_path)) stop("ファイルが存在しません")
  df <- read.csv(file_path, stringsAsFactors = FALSE)
  return(df)
}

# ファイル: R/preprocess_data.R
# 列名統一と型変換
preprocess_data <- function(df) {
  df$DateTime <- as.POSIXct(paste(df$日付, df$時間),
                            format = "%Y-%m-%dT%H:%M:%S")
  num_cols <- c("始値", "高値", "安値", "終値", "出来高")
  for(col in num_cols){
    df[[col]] <- as.numeric(df[[col]])
  }
  return(df)
}

# ファイル: R/plot_candlestick.R
library(plotly)

plot_candlestick <- function(df, color_incr="black", color_decr="black") {
  plot_ly(df, x = ~DateTime, type = "candlestick",
          open = ~始値, high = ~高値, low = ~安値, close = ~終値,
          increasing = list(line = list(color = color_incr)),
          decreasing = list(line = list(color = color_decr)))
}

# ファイル: R/debug_functions.R
log_debug <- function(message) {
  log_file <- "logs/debug.log"
  cat(Sys.time(), "-", message, "\n", file = log_file, append = TRUE)
}

check_columns <- function(df, required_cols) {
  missing <- setdiff(required_cols, names(df))
  if(length(missing) > 0){
    log_debug(paste("欠損列:", paste(missing, collapse = ",")))
    stop("必要な列が不足しています")
  }
}

# 2. Shiny スクリプト内容
ファイル: inst/shiny/ui.R
library(shiny)
library(DT)
library(plotly)

fluidPage(
  titlePanel("ローソク足＋オシレーター表示"),
  sidebarLayout(
    sidebarPanel(
      fileInput("file_csv", "CSVファイル選択", accept = ".csv"),
      dateRangeInput("date_range", "表示期間",
                     start = Sys.Date()-30, end = Sys.Date()),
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

# ファイル: inst/shiny/server.R
library(shiny)
library(plotly)
library(TTR)
source("R/load_data.R")
source("R/preprocess_data.R")
source("R/plot_candlestick.R")
source("R/debug_functions.R")

function(input, output, session) {
  
  loaded_data <- reactive({
    req(input$file_csv)
    df <- load_data(input$file_csv$datapath)
    df <- preprocess_data(df)
    check_columns(df, c("日付","時間","始値","高値","安値","終値","出来高"))
    df
  })
  
  filtered_data <- reactive({
    df <- loaded_data()
    df[df$DateTime >= input$date_range[1] & df$DateTime <= input$date_range[2], ]
  })
  
  output$dataTable <- renderDT({ filtered_data() })
  
  output$candlePlot <- renderPlotly({
    df <- filtered_data()
    req(df)
    p <- plot_ly(df, x = ~DateTime, type = "candlestick",
                 open = ~始値, high = ~高値, low = ~安値, close = ~終値,
                 increasing = list(line = list(color = input$color_incr)),
                 decreasing = list(line = list(color = input$color_decr)))
    
    # 複数オシレーター追加
    if("RSI" %in% input$indicators){
      rsi <- RSI(df$終値, n=14)
      p <- add_lines(p, x=df$DateTime, y=rsi, yaxis="y2", name="RSI", line=list(color="blue"))
    }
    if("SMA" %in% input$indicators){
      sma <- SMA(df$終値, n=20)
      p <- add_lines(p, x=df$DateTime, y=sma, name="SMA", line=list(color="orange"))
    }
    if("MACD" %in% input$indicators){
      macd_vals <- MACD(df$終値)
      p <- add_lines(p, x=df$DateTime, y=macd_vals$macd, name="MACD", line=list(color="green"))
    }
    
    layout(p, yaxis2=list(overlaying="y", side="right", showgrid=FALSE))
  })
  
  observeEvent(input$save_cache, {
    df <- loaded_data()
    cache_path <- file.path("data_cache",
                            paste0(tools::file_path_sans_ext(input$file_csv$name), ".rds"))
    saveRDS(df, cache_path)
    log_debug(paste("キャッシュ保存:", cache_path))
  })
  
  observeEvent(input$clear_cache, {
    files <- list.files("data_cache", full.names = TRUE)
    file.remove(files)
    log_debug("キャッシュ削除")
  })
  
  output$cacheTable <- renderDT({
    files <- list.files("data_cache", full.names = TRUE)
    data.frame(File = basename(files))
  })
  
  output$debugInfo <- renderPrint({
    list(
      LoadedRows = nrow(loaded_data()),
      FilteredRows = nrow(filtered_data()),
      SelectedIndicators = input$indicators,
      CacheFiles = list.files("data_cache")
    )
  })
}

# 3. 保存先・実行方法

# プロジェクトルート: DebugTool7/
#   
#   Shiny 実行:
#   
  setwd("DebugTool7/inst/shiny")
shiny::runApp(".")


# CSV ファイルは tests/test-data/sample.csv をアップロード
# 
# この構成で以下が可能です:
#   
#   元データ即時ローソク足描画
# 
# 日付範囲フィルター
# 
# キャッシュ保存／削除／一覧表示
# 
# ローソク足＋複数オシレーター（RSI/MACD/SMA）同時描画
# 
# デバッグ情報（読み込み行数、フィルター後行数、選択オシレーター、キャッシュ状況）
# 
# 必要であれば、キャッシュの自動読み込みや複数 CSV 同時処理、オシレーターの副軸改善などの追加拡張例 も提示可能です。
# 
# 作成しますか？









library(shiny)
library(plotly)
library(DT)


# UI
ui <- fluidPage(
  titlePanel("ローソク足表示（元データ）"),
  sidebarLayout(
    sidebarPanel(
      fileInput("file_csv", "CSVファイルを選択", accept = ".csv")
    ),
    mainPanel(
      DTOutput("dataTable"),
      plotlyOutput("candlePlot")
    )
  )
)

# サーバ
if(!dir.exists("data_cache")) dir.create("data_cache")
if(!dir.exists("logs")) dir.create("logs")

server <- function(input, output, session) {
  
  # CSV読み込み
  loaded_data <- reactive({
    req(input$file_csv)
    df <- read.csv(input$file_csv$datapath, stringsAsFactors = FALSE)
    
    # 日付と時間をまとめてPOSIXctに変換
    df$DateTime <- as.POSIXct(paste(df$日付, df$時間), format = "%Y-%m-%dT%H:%M:%S")
    
    # 必要であれば数値列を明示的に変換
    df$始値 <- as.numeric(df$始値)
    df$高値 <- as.numeric(df$高値)
    df$安値 <- as.numeric(df$安値)
    df$終値 <- as.numeric(df$終値)
    df$出来高 <- as.numeric(df$出来高)
    
    df
  })
  
  # データテーブル表示
  output$dataTable <- renderDT({
    req(loaded_data())
    loaded_data()
  })
  
  # ローソク足描画
  output$candlePlot <- renderPlotly({
    df <- loaded_data()
    req(df)
    
    plot_ly(df, x = ~DateTime, type = "candlestick",
            open = ~始値, high = ~高値, low = ~安値, close = ~終値,
            increasing = list(line = list(color = 'black')),
            decreasing = list(line = list(color = 'black')))
  })
  
}

# アプリ起動
shinyApp(ui, server)
