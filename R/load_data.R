#C:/Users/user/Desktop/test7/debugTool7/R/load_data.R
# 【DebugTool7 最終安定版 階層構造】
# 
# C:/Users/user/Desktop/test7/debugTool7/
#   │
# ├─ app.R                                   ← メイン Shiny アプリ本体
# │
# ├─ R/                                      ← データ処理・ユーティリティ群
# │   ├─ load_data.R                         ← CSV読込・丸め単位処理
# │   ├─ plotting.R                          ← ローソク足描画（plotly）
# │   ├─ stats.R                             ← 基本統計処理
# │   └─ utils.R                             ← 汎用関数（日時整形など）
# │
# ├─ modules/                                ← Shiny モジュール構成
# │   ├─ fileInput_module.R                  ← ファイル選択・読込処理
# │   ├─ plot_module.R                       ← ローソク足チャート描画
# │   ├─ oscillator_module.R                 ← オシレータ群（RSI, MACD等）
# │   └─ debug_module.R                      ← データテーブル全出力
# │
# ├─ tests/                                  ← 検証用データセット
# │   └─ test-data/
#   │       ├─ 1min.csv
# │       ├─ 3min.csv
# │       ├─ 5min.csv
# │       ├─ 10min.csv
# │       ├─ 15min.csv
# │       ├─ 30min.csv
# │       ├─ 60min.csv
# │       └─ N225f_2021.xlsx
# │
# ├─ DebugTool7_FullRecord.R                ← 会話＋コード記録用（履歴）
# ├─ DebugTool7_StructureSetup_v2.R         ← 構成チェック＆起動確認用
# ├─ DebugTool7_Cleanup.R                   ← 不要フォルダ自動整理
# └─ debugTool7_VersionPolicy.R             ← バージョン方針・更新履歴

library(dplyr)
library(lubridate)

load_data <- function(file_path, round_unit = NULL) {
  if (!file.exists(file_path)) stop("File not found: ", file_path)
  
  df <- read.csv(file_path, stringsAsFactors = FALSE)
  
  col_map <- c("日付"="Date","時間"="Time","始値"="Open","高値"="High",
               "安値"="Low","終値"="Close","出来高"="Volume")
  names(df) <- ifelse(names(df) %in% names(col_map),
                      col_map[names(df)], names(df))
  
  if (all(c("Date","Time") %in% names(df))) {
    df$datetime <- ymd_hms(paste(df$Date, df$Time))
  } else if ("datetime" %in% names(df)) {
    df$datetime <- ymd_hms(df$datetime)
  } else stop("No datetime columns found")
  
  num_cols <- c("Open","High","Low","Close","Volume")
  for (col in num_cols)
    if (col %in% names(df)) df[[col]] <- as.numeric(df[[col]])
  
  if (!is.null(round_unit) && round_unit != "なし") {
    df <- df %>%
      mutate(datetime = floor_date(datetime, unit = round_unit)) %>%
      group_by(datetime) %>%
      summarise(Open=first(Open), High=max(High,na.rm=TRUE),
                Low=min(Low,na.rm=TRUE), Close=last(Close),
                Volume=sum(Volume,na.rm=TRUE), .groups="drop")
  }
  
  df
}



