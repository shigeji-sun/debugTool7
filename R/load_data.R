#C:/Users/user/Desktop/test7/debugTool7/R/load_data.R
# C:/Users/user/Desktop/test7/DebugTool7/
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
#   └─ sample.csv

# 
# R/load_data.R
library(dplyr)
library(lubridate)

load_data <- function(file_path, round_unit = NULL) {
  if (!file.exists(file_path)) stop("File not found: ", file_path)
  
  df <- read.csv(file_path, stringsAsFactors = FALSE)
  
  # 列名変換
  col_map <- c(
    "日付"="Date","時間"="Time",
    "始値"="Open","高値"="High","安値"="Low","終値"="Close","出来高"="Volume"
  )
  names(df) <- ifelse(names(df) %in% names(col_map), col_map[names(df)], names(df))
  
  # datetime列
  if (all(c("Date","Time") %in% names(df))) {
    df$datetime <- ymd_hms(paste(df$Date, df$Time))
  } else if ("datetime" %in% names(df)) {
    df$datetime <- ymd_hms(df$datetime)
  } else stop("No datetime columns found")
  
  # 数値列
  num_cols <- c("Open","High","Low","Close","Volume")
  for (col in num_cols) if(col %in% names(df)) df[[col]] <- as.numeric(df[[col]])
  
  # 丸め単位
  if(!is.null(round_unit) && round_unit != "なし") {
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

