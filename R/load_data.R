#C:/Users/user/Desktop/test7/debugTool7/R/load_data.R
# C:/Users/user/Desktop/test7/debugTool7/
#   ├─ R/
#   │   └─ load_data.R        ← CSV 読み込み関数
# ├─ tests/test-data/
#   │   └─ sample.csv         ← 読み込む CSV
# └─ inst/shiny/
#   └─ app.R              ← Shiny アプリ本体
# 
# R/load_data.R

# CSV読み込み + 日本語列対応 + datetime生成
load_csv_data <- function(filename) {
  filepath <- file.path("C:/Users/user/Desktop/test7/debugTool7/tests/test-data", filename)
  
  if (!file.exists(filepath)) {
    stop(paste("CSVファイルが存在しません:", filepath))
  }
  
  # 文字コード対策（Excel保存などShift-JISの可能性も考慮）
  data <- tryCatch({
    read.csv(filepath, fileEncoding = "UTF-8", stringsAsFactors = FALSE)
  }, error = function(e) {
    read.csv(filepath, fileEncoding = "CP932", stringsAsFactors = FALSE)
  })
  
  # --- 列名の統一（日本語を英語に変換）---
  names(data) <- trimws(names(data))
  names(data) <- gsub("日付", "Date", names(data))
  names(data) <- gsub("時間", "Time", names(data))
  names(data) <- gsub("始値", "Open", names(data))
  names(data) <- gsub("高値", "High", names(data))
  names(data) <- gsub("安値", "Low", names(data))
  names(data) <- gsub("終値", "Close", names(data))
  names(data) <- gsub("出来高", "Volume", names(data))
  
  # --- datetime列を作成 ---
  if (all(c("Date", "Time") %in% names(data))) {
    data$datetime <- as.POSIXct(paste(data$Date, data$Time), tz = "UTC")
  } else if ("Date" %in% names(data)) {
    data$datetime <- as.POSIXct(data$Date, tz = "UTC")
  } else {
    # fallback: 行番号で代用
    data$datetime <- seq_len(nrow(data))
  }
  
  # 列の並びを整える
  col_order <- c("datetime", "Open", "High", "Low", "Close", "Volume")
  existing <- col_order[col_order %in% names(data)]
  data <- data[, unique(c(existing, names(data)))]  # 既存 + その他
  
  return(data)
}


