#C:/Users/user/Desktop/test7/debugTool7/R/load_data.R
#ディレクトリ構成（最終版） 
# DebugTool7/
# ├─ app.R
# ├─ R/
# │  ├─ load_data.R
# │  ├─ plotting.R
# │  ├─ stats.R
# │  └─ utils.R
# ├─ modules/
# │  ├─ fileInput_module.R４のファイルはR
# │  ├─ plot_module.R
# │  ├─ oscillator_module.R
# │  └─ debug_module.R
# ├─ tests/test-data/
# │  └─ （各CSVデータ）
# └─ debug7.Rproj


library(dplyr)
library(lubridate)

load_data <- function(file_path, round_unit = NULL) {
  if (!file.exists(file_path)) stop("File not found: ", file_path)
  
  df <- read.csv(file_path, stringsAsFactors = FALSE)
  
  col_map <- c(
    "日付"="Date","時間"="Time",
    "始値"="Open","高値"="High","安値"="Low","終値"="Close","出来高"="Volume"
  )
  names(df) <- ifelse(names(df) %in% names(col_map), col_map[names(df)], names(df))
  
  if (all(c("Date","Time") %in% names(df))) {
    # ISO形式（"T" や "Z"を含む文字列）にも対応
    df$datetime <- suppressWarnings({
      # まずISO形式を直接パース（例: "2021-01-04T00:00:00Z"）
      dt1 <- ymd_hms(df$Date, quiet = TRUE)
      tm1 <- ymd_hms(df$Time, quiet = TRUE)
      
      # 通常の結合形式（"2021-01-04 09:00:00"）も試す
      dt2 <- ymd_hms(paste(df$Date, df$Time), quiet = TRUE)
      
      # どちらもNAならPOSIXctに強制変換
      if (all(is.na(dt1)) && all(is.na(dt2))) {
        dt_final <- parse_date_time(paste(df$Date, df$Time),
                                    orders = c("Ymd HMS", "Y-m-dTHMSz", "Ymd HM"),
                                    tz = "Asia/Tokyo")
      } else {
        # ISO形式の場合は日付＋時刻の加算
        dt_final <- dt1 + seconds(period_to_seconds(as.period(hms(format(tm1, "%H:%M:%S")))))
        dt_final[is.na(dt_final)] <- dt2[is.na(dt_final)]
      }
      dt_final
    })  
  } else if ("datetime" %in% names(df)) {
    df$datetime <- ymd_hms(df$datetime)
  } else stop("No datetime columns found")
  
  num_cols <- c("Open","High","Low","Close","Volume")
  for (col in num_cols) if (col %in% names(df)) df[[col]] <- as.numeric(df[[col]])
  
  if (!is.null(round_unit)) {
    df <- df %>%
      mutate(datetime = floor_date(datetime, unit = round_unit)) %>%
      group_by(datetime) %>%
      summarise(
        Open = first(Open),
        High = max(High, na.rm=TRUE),
        Low = min(Low, na.rm=TRUE),
        Close = last(Close),
        Volume = sum(Volume, na.rm=TRUE),
        .groups = "drop"
      )
  }
  
  return(df)
}
round_data <- function(df, round_unit=NULL) {
  if (is.null(round_unit)) return(df)
  df %>%
    mutate(datetime = floor_date(datetime, unit = round_unit)) %>%
    group_by(datetime) %>%
    summarise(
      Open = first(Open),
      High = max(High, na.rm=TRUE),
      Low = min(Low, na.rm=TRUE),
      Close = last(Close),
      Volume = sum(Volume, na.rm=TRUE),
      .groups = "drop"
    )
}



