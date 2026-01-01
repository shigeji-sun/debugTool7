#C:/Users/user/Desktop/test7/debugTool7/inst/shiny/server.R
library(shiny)
library(plotly)
library(TTR)

# モジュール読込（パスを明示的に指定）
source(file.path("R", "load_data.R"))
source(file.path("R", "preprocess_data.R"))
source(file.path("R", "plot_candlestick.R"))
source(file.path("R", "debug_functions.R"))

function(input, output, session) {
  
  # data_cache/logs ディレクトリ自動作成
  if (!dir.exists("data_cache")) dir.create("data_cache", recursive = TRUE)
  if (!dir.exists("logs")) dir.create("logs", recursive = TRUE)
  
  # データ読み込み
  loaded_data <- reactive({
    req(input$file_csv)
    df <- load_data(input$file_csv$datapath)
    df <- preprocess_data(df)
    check_columns(df, c("日付","時間","始値","高値","安値","終値","出来高"))
    df
  })
  
  # 日付フィルター
  filtered_data <- reactive({
    df <- loaded_data()
    df[df$DateTime >= input$date_range[1] & df$DateTime <= input$date_range[2], ]
  })
  
  # テーブル表示
  output$dataTable <- renderDT({ filtered_data() })
  
  # ローソク足＋オシレーター描画
  output$candlePlot <- renderPlotly({
    df <- filtered_data()
    req(df)
    
    p <- plot_candlestick(df, color_incr=input$color_incr, color_decr=input$color_decr)
    
    # オシレーター重ね描画
    if ("RSI" %in% input$indicators) {
      rsi <- RSI(df$終値, n=14)
      p <- add_lines(p, x=df$DateTime, y=rsi, yaxis="y2", name="RSI", line=list(color="blue"))
    }
    if ("SMA" %in% input$indicators) {
      sma <- SMA(df$終値, n=20)
      p <- add_lines(p, x=df$DateTime, y=sma, name="SMA", line=list(color="orange"))
    }
    if ("MACD" %in% input$indicators) {
      macd_vals <- MACD(df$終値)
      p <- add_lines(p, x=df$DateTime, y=macd_vals$macd, name="MACD", line=list(color="green"))
    }
    
    layout(p, yaxis2=list(overlaying="y", side="right", showgrid=FALSE))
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
    files <- list.files("data_cache", full.names=TRUE)
    if (length(files) > 0) file.remove(files)
    log_debug("キャッシュ削除")
  })
  
  # キャッシュ一覧
  output$cacheTable <- renderDT({
    files <- list.files("data_cache", full.names=TRUE)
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
