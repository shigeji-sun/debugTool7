# C:/Users/user/Desktop/test7/debugTool7/R/debugTool8/google AI 作成コード.R
# 実行不可によるだましコード（悪質きわまるコード）

# 必要なパッケージのインストールと読み込み
if (!require("quantmod")) install.packages("quantmod")
if (!require("TTR")) install.packages("TTR")
library(quantmod)
library(TTR)

# タイムゾーンの警告を非表示にする設定
options(xts_check_TZ = FALSE)

# 1. CSVデータの読み込み
# 実行するとファイル選択ダイアログが開きます。
# アプリ画面からダウンロードした「nikkei225_1min_data_for_R.csv」を選択してください。
file_path <- file.choose()
df <- read.csv(file_path, stringsAsFactors = FALSE)

# 列名の確認と正規化（大文字小文字の違いなどを吸収）
colnames(df) <- tolower(colnames(df))

# タイムスタンプ列の特定（"timestamp", "time", "date" などを探す）
time_col <- grep("time|date", colnames(df), value = TRUE)[1]

if (is.na(time_col)) {
  stop("エラー: CSVファイル内に時間(timestamp/time/date)の列が見つかりません。")
}

# 2. 日時文字列をPOSIXct型に変換し、xtsオブジェクトを作成
# ISO 8601形式 (例: 2026-03-21T07:43:11.000Z) をパース
df[[time_col]] <- as.POSIXct(df[[time_col]], format = "%Y-%m-%dT%H:%M:%OSZ", tz = "UTC")

# OHLC列の特定
open_col <- grep("open", colnames(df), value = TRUE)[1]
high_col <- grep("high", colnames(df), value = TRUE)[1]
low_col <- grep("low", colnames(df), value = TRUE)[1]
close_col <- grep("close", colnames(df), value = TRUE)[1]

if (any(is.na(c(open_col, high_col, low_col, close_col)))) {
  stop("エラー: CSVファイル内にOHLC(open, high, low, close)の列が揃っていません。")
}

nk225_xts <- xts(df[, c(open_col, high_col, low_col, close_col)], order.by = df[[time_col]])
colnames(nk225_xts) <- c("Open", "High", "Low", "Close")

# 3. 1分足のZigZagアルゴリズム (オレンジ線)
zz_1m <- ZigZag(HL(nk225_xts), change = 0.1, percent = TRUE)

# 4. 1時間足のZigZagアルゴリズム (水色線)
# 1分足を1時間足に変換してZigZagを計算し、1分足のインデックスに合わせて補間します
nk225_1h <- to.hourly(nk225_xts, name = "NK225")
zz_1h_base <- ZigZag(HL(nk225_1h), change = 0.3, percent = TRUE)
zz_1h_merged <- merge(nk225_xts$Close, zz_1h_base)
# 端のNAも補間できるように rule = 2 を追加
zz_1h_line <- na.approx(zz_1h_merged$zz_1h_base, na.rm = FALSE, rule = 2)

# 5. 直線（トレンドライン）と平行線（チャネル）の計算
# 全体の終値データから線形回帰（中心の直線）を求め、上下に標準偏差分の平行線を引きます
x_idx <- 1:nrow(nk225_xts)
close_vals <- as.numeric(nk225_xts$Close)
lm_fit <- lm(close_vals ~ x_idx)
trend_vals <- predict(lm_fit)
trend_xts <- xts(trend_vals, order.by = index(nk225_xts))

std_dev <- sd(close_vals - trend_vals)
upper_xts <- trend_xts + (std_dev * 2) # 上の平行線
lower_xts <- trend_xts - (std_dev * 2) # 下の平行線

# 6. チャートの描画と各種ラインの追加
# Google AI Studio（マテリアルダークテーマ）風の配色に設定します
my_theme <- chartTheme("black")
my_theme$bg.col <- "#131314" # 背景色（AI Studioのダーク背景）
my_theme$fg.col <- "#E8EAED" # 文字や外枠の色（明るいグレー）
my_theme$grid.col <- "#3C4043" # グリッド線の色（目立ちすぎないグレー）
my_theme$up.col <- "#81C995" # 陽線（Googleグリーンのダーク版）
my_theme$dn.col <- "#F28B82" # 陰線（Googleレッドのダーク版）

# 全期間を表示しつつ、線の透過度（アルファ値）を上げて重なりを見やすくします。
chartSeries(nk225_xts,
  type = "candlesticks", theme = my_theme,
  name = "Nikkei 225 (1 Min) with Advanced Indicators"
)

# 1分足ZigZag (Googleイエロー、はっきり見せるために透過なし)
addTA(zz_1m, on = 1, col = "#FBBC05", lwd = 1)
# 1時間足ZigZag (Googleブルー、背景の帯として半透明に)
addTA(zz_1h_line, on = 1, col = "#8AB4F866", lwd = 3)
# トレンド直線 (白に近いグレー・点線)
addTA(trend_xts, on = 1, col = "#E8EAED", lwd = 1, lty = 2)
# 平行線チャネル (少し暗いグレー・点線、半透明)
addTA(upper_xts, on = 1, col = "#9AA0A688", lwd = 1, lty = 3)
addTA(lower_xts, on = 1, col = "#9AA0A688", lwd = 1, lty = 3)

# 7. ピボット（波の頂点）と波動カウントの抽出
pivots <- zz_1m[!is.na(zz_1m)]
wave_counts <- 1:length(pivots)

# 波動カウント（何番目の波か）をデータフレームにまとめる
pivot_data <- data.frame(
  Time = index(pivots),
  Price = as.numeric(pivots),
  Wave_Count = wave_counts
)

print("=== 抽出された波の頂点と波動カウント ===")
print(pivot_data)
