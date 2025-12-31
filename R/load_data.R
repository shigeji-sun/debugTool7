#C:/Users/user/Desktop/test7/debugTool7/R/load_data.R
# 【②】既存ファイル修正：R/load_data.R
# 
# キャッシュ連動および黒単色ローソク足対応（全体改訂版）
# ============================================================
# DebugTool7: キャッシュ対応データ読込＆黒単色チャート版
# ============================================================

library(dplyr)
library(lubridate)
library(bigmemory)
library(plotly)

# キャッシュディレクトリ作成
get_cache_dir <- function() {
  cache_dir <- file.path(getwd(), "data_cache")
  if (!dir.exists(cache_dir)) dir.create(cache_dir)
  cache_dir
}

# キャッシュファイルパス生成
get_cache_path <- function(file_path, time_value = 1, time_unit = "minutes") {
  file_name <- basename(file_path)
  name_base <- tools::file_path_sans_ext(file_name)
  cache_dir <- get_cache_dir()
  file.path(cache_dir, sprintf("%s_%s%s_cached.rds", 
                               name_base, time_value, substr(time_unit, 1, 1)))
}

# ============================================================
# CSV読込 + キャッシュ連動
# ============================================================
load_data <- function(file_path, time_value = 1, time_unit = "minutes") {
  cache_file <- get_cache_path(file_path, time_value, time_unit)
  
  if (file.exists(cache_file)) {
    message("💾 キャッシュからロード: ", basename(cache_file))
    return(readRDS(cache_file))
  }
  
  start_time <- Sys.time()
  message("▶ 新規データ読込: ", basename(file_path))
  
  raw_data <- read.csv(file_path, stringsAsFactors = FALSE, header = TRUE)
  
  # 列名統一
  colnames(raw_data) <- c("Date", "Time", "Open", "High", "Low", "Close", "Volume")
  
  # 数値変換
  raw_data <- raw_data %>%
    mutate(across(c(Open, High, Low, Close, Volume), as.numeric))
  
  # 日時生成
  date_part <- as.Date(raw_data$Date)
  time_part <- format(as.POSIXct(raw_data$Time), "%H:%M:%S")
  raw_data$datetime <- as.POSIXct(paste(date_part, time_part), format="%Y-%m-%d %H:%M:%S", tz="Asia/Tokyo")
  raw_data <- raw_data[complete.cases(raw_data$datetime), ]
  
  # 集約
  df <- aggregate_data(raw_data, time_value, time_unit)
  
  # キャッシュ保存
  saveRDS(df, cache_file)
  message("✅ キャッシュ保存: ", basename(cache_file))
  
  end_time <- Sys.time()
  message("完了: ", nrow(df), "行 (", round(difftime(end_time, start_time, units="secs"), 2), "秒)")
  df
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
