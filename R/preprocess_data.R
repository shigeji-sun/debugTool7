
# 列名統一と型変換
preprocess_data <- function(df) {
  # 日付＋時間 → POSIXct
  df$DateTime <- as.POSIXct(paste(df$日付, df$時間),
                            format = "%Y-%m-%dT%H:%M:%S", tz = "UTC")
  
  # 数値列変換
  num_cols <- c("始値", "高値", "安値", "終値", "出来高")
  for (col in num_cols) {
    df[[col]] <- as.numeric(df[[col]])
  }
  return(df)
}
