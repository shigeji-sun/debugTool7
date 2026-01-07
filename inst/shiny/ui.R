#C:/Users/user/Desktop/test7/debugTool7/inst/shiny/ui.R
# DebugTool7 系 Shiny アプリ階層構造（例）
# DebugTool7/
#   │
# ├─ R/                          # R スクリプト本体
#   │   ├─ load_data.R             # CSV/キャッシュ読み込み処理
# │   ├─ preprocess_data.R       # データ前処理（列名統一・型変換など）
# │   ├─ aggregate_data.R        # 日次集約など集計処理（今回は使用しない場合も）
# │   ├─ plot_candlestick.R      # ローソク足描画処理（Plotly）
# │   ├─ debug_functions.R       # デバッグ用関数（ログ出力・構造チェック）
# │   └─ utils.R                 # 補助関数（ファイルパス管理・共通処理）
# │
# ├─ inst/shiny/                  # Shiny アプリ本体
#   │   ├─ ui.R                     # UI 定義
# │   ├─ server.R                 # サーバー処理
# │   └─ www/                     # CSS, JS, 画像など静的リソース
#   │
# ├─ data_cache/                  # キャッシュ保存フォルダ
#   │   └─ *.rds                    # 前処理済みデータ（高速表示用）
# │
# ├─ tests/                       # テスト用データ・スクリプト
#   │   └─ test-data/               # 小規模サンプル CSV
#   │
# ├─ logs/                        # デバッグログ保存先
#   │   └─ debug.log
# │
# ├─ ConfigurationMap.R           # システム構造定義・モジュール管理
# ├─ DebugTool7_VersionPolicy.R   # バージョン管理ポリシー
# └─ app.R (オプション)           # 単一ファイル統合版がある場合



library(shiny)
library(plotly)
library(DT)

# Shiny UI（拡張版オシレーター対応版）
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


# Shiny Server（拡張版　オシレーター対応版）
library(shiny)
library(plotly)
library(TTR)   # テクニカル指標計算用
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
  
  output$dataTable <- renderDT({
    filtered_data()
  })
  
  output$candlePlot <- renderPlotly({
    df <- filtered_data()
    req(df)
    
    # 基本ローソク足
    p <- plot_ly(df, x = ~DateTime, type = "candlestick",
                 open = ~始値, high = ~高値, low = ~安値, close = ~終値,
                 increasing = list(line = list(color = input$color_incr)),
                 decreasing = list(line = list(color = input$color_decr)))
    
    # オシレーター計算・追加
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
    
    # 副軸設定（RSIやMACD用）
    layout(p, yaxis2 = list(overlaying="y", side="right", showgrid=FALSE))
  })
  
  # キャッシュ保存
  observeEvent(input$save_cache, {
    df <- loaded_data()
    cache_path <- file.path("data_cache",
                            paste0(tools::file_path_sans_ext(input$file_csv$name), ".rds"))
    saveRDS(df, cache_path)
    log_debug(paste("キャッシュ保存:", cache_path))
  })
  
  # キャッシュ削除
  observeEvent(input$clear_cache, {
    files <- list.files("data_cache", full.names = TRUE)
    file.remove(files)
    log_debug("キャッシュ削除")
  })
  
  output$cacheTable <- renderDT({
    files <- list.files("data_cache", full.names = TRUE)
    data.frame(File = basename(files))
  })
  
  # デバッグ情報
  output$debugInfo <- renderPrint({
    list(
      LoadedRows = nrow(loaded_data()),
      FilteredRows = nrow(filtered_data()),
      SelectedIndicators = input$indicators,
      CacheFiles = list.files("data_cache")
    )
  })
}



# アプリ起動
shinyApp(ui, server)
