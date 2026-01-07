
# C:/Users/user/Desktop/test7/debugTool7/R/load_data.R
# C:/Users/user/Desktop/test7/debugTool7/R/load_data.R
# ===============================================================
# load_data.R : CSV 読込＋列整形処理
# ===============================================================
# 目的：
#   ・Shiny側でアップロードされたCSVを安全に読み込む
#   ・日付・時間を統合して DateTime 列を生成
#   ・列名を統一（日本語／英語混在に対応）

load_data <- function(file_path) {
  start_time <- Sys.time()
  message("[INFO] データ読み込み開始: ", file_path)
  
  # --- CSV 読込 ---
  raw_data <- tryCatch({
    read.csv(file_path, stringsAsFactors = FALSE, fileEncoding = "UTF-8-BOM")
  }, error = function(e) {
    stop(paste("CSVファイルの読込に失敗しました:", e$message))
  })
  
  # --- 列名の標準化 ---
  colnames(raw_data) <- gsub("\\s+", "", colnames(raw_data))
  names(raw_data) <- sub("Date", "日付", names(raw_data))
  names(raw_data) <- sub("Time", "時間", names(raw_data))
  names(raw_data) <- sub("Open", "始値", names(raw_data))
  names(raw_data) <- sub("High", "高値", names(raw_data))
  names(raw_data) <- sub("Low", "安値", names(raw_data))
  names(raw_data) <- sub("Close", "終値", names(raw_data))
  names(raw_data) <- sub("Volume", "出来高", names(raw_data))
  
  # --- 日付・時間列の統合 ---
  if (all(c("日付", "時間") %in% names(raw_data))) {
    raw_data$DateTime <- as.POSIXct(
      paste(raw_data$日付, raw_data$時間),
      tz = "UTC", format = "%Y-%m-%d %H:%M:%S"
    )
  } else if ("日付" %in% names(raw_data)) {
    raw_data$DateTime <- as.POSIXct(raw_data$日付, tz = "UTC")
  } else {
    stop("日付／時間列が見つかりません。")
  }
  
  # --- データ型変換 ---
  numeric_cols <- intersect(c("始値", "高値", "安値", "終値", "出来高"), names(raw_data))
  for (col in numeric_cols) {
    raw_data[[col]] <- as.numeric(raw_data[[col]])
  }
  
  # --- 並び替え ---
  raw_data <- raw_data[order(raw_data$DateTime), ]
  
  end_time <- Sys.time()
  message("[INFO] データ読み込み完了: ", round(difftime(end_time, start_time, units = "secs"), 3), " 秒")
  
  return(raw_data)
}


# ============================================================
# 時間足集約
# ============================================================
aggregate_data <- function(df, time_value = 1, time_unit = "minutes") {
  agg_unit <- paste(time_value, time_unit)
  df %>%
    mutate(datetime_floor = floor_date(datetime, unit = agg_unit)) %>%
    group_by(datetime_floor) %>%
    summarise(
      datetime = first(datetime_floor),
      Open = first(Open),
      High = max(High, na.rm = TRUE),
      Low = min(Low, na.rm = TRUE),
      Close = last(Close),
      Volume = sum(Volume, na.rm = TRUE),
      .groups = "drop"
    ) %>%
    arrange(datetime)
}

# ============================================================
# 黒単色ローソク足描画関数
# ============================================================
render_chart <- function(data) {
  if (is.null(data) || nrow(data) == 0) {
    return(plot_ly() %>% layout(title = "No data available"))
  }
  
  plot_ly(data = data,
          x = ~datetime,
          type = "candlestick",
          open = ~Open,
          high = ~High,
          low = ~Low,
          close = ~Close,
          increasing = list(line = list(color = "black"), fillcolor = "black"),
          decreasing = list(line = list(color = "black"), fillcolor = "black"),
          name = "Candlestick") %>%
    layout(
      title = "Nikkei 225 Futures (Mono Black)",
      xaxis = list(title = "Date-Time", rangeslider = list(visible = TRUE)),
      yaxis = list(title = "Price")
    )
}
