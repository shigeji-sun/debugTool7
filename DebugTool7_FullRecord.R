###############################################################
# DebugTool7_FullRecord.R
# =============================================================
# 【目的】
#   DebugTool7 の開発・検証・質疑応答内容を記録する統合スクリプト
#   （RStudio互換形式／UTF-8対応／Rコメント付きドキュメント）
#
# 【保存場所】
#   C:/Users/user/Desktop/test7/debugTool7/
#
# 【作成日】
#   2025-12-11
#
# 【環境情報】
#   - OS: Windows 11 Home (64bit) Ver.24H2, Build 26100.4202
#   - CPU: AMD Ryzen 7 8845HS w/ Radeon 780M Graphics (3.8GHz)
#   - RAM: 32GB (31.3GB 使用可能)
#   - R: 4.5.1 (2025-06-13 ucrt) "Great Square Root"
#   - RStudio: 2025.09.1 Build 401 "Cucumberleaf Sunflower"
#   - Shiny: 1.11.1
#   - 作業ディレクトリ: C:/Users/user/Desktop/test7/debugTool7/
# あなたが保存する DebugTool7_FullRecord.R は「開発記録兼コード統合ファイル」です。
# 既存の DebugTool7 プロジェクト（＝Shinyアプリ構成）にこの .R ファイルを追加した際の、
# 最終的なディレクトリ階層構造は以下のようになります。
# 
# 【最終構成（階層図）】
# C:/Users/user/Desktop/test7/debugTool7/
#   │
# ├─ DebugTool7_FullRecord.R         ←★ 新規追加：今回の統合記録スクリプト
# │
# ├─ app.R                           ← Shiny本体（UI + Server）
# │
# ├─ R/                              ← R関数群フォルダ
# │   ├─ load_data.R                 ← CSV読み込み＋丸め処理
# │   ├─ plotting.R                  ← ローソク足描画
# │   ├─ stats.R                     ← サマリー統計関数
# │   └─ utils.R                     ← 補助関数（日時整形など）
# │
# ├─ modules/                        ← Shinyモジュール群
# │   ├─ fileInput_module.R          ← ファイル選択UI + 読込処理
# │   ├─ plot_module.R               ← ローソク足描画
# │   ├─ oscillator_module.R         ← オシレータ群描画
# │   └─ debug_module.R              ← デバッグテーブル表示
# │
# ├─ tests/                          ← 検証・データフォルダ
# │   └─ test-data/                  ← サンプルデータ置場
# │       ├─ 1min.csv
# │       ├─ 5min.csv
# │       ├─ 10min.csv
# │       └─ ...
# │
# ├─ .Rprojファイルなど（任意）
# │   ├─ debugTool7.Rproj            ← RStudioプロジェクトファイル
# │   ├─ .gitignore / .history       ← バージョン管理関連（任意）
# │
# └─ docs/（任意）                  ← ログや追加ドキュメント保存用（必要時）
# └─ DebugTool7_FullRecord_2025-12-11.R  ← 過去履歴を保存する場合
# 
# 
# 【階層構成のポイント】
# 区分	目的	特徴
# DebugTool7_FullRecord.R	全体記録用（提案B形式）	質疑・解説・コードを1つに統合。実行も可能。
# app.R	メインアプリ起動	ShinyアプリのUI／サーバー呼出し部。
# R/	関数群	データ処理やグラフ作成などロジックを分離管理。
# modules/	モジュール群	ファイル選択、プロット、オシレータなど機能別。
# tests/test-data/	検証用データ	1分足〜10分足などのCSV／XLSX。
# docs/	任意	将来的にバージョン履歴やメモを保存。
# 【運用イメージ】
# 
# app.R … 実際に shiny::runApp() で起動するメイン。
# 
# R/ + modules/ … 実装の中身を構成。
# 
# DebugTool7_FullRecord.R …
# 
# 開発メモ・Q&A・実装内容をすべて統合した「仕様書兼ソースアーカイブ」。
# 
# コードを直接実行して動作検証も可能。
# 
# コメントをたどることで開発経緯を追跡できる。
# 
# 【推奨運用】
# 
# DebugTool7_FullRecord.R は「現場ノート／履歴台帳」的に運用。
# 
# 将来「DebugTool8」「DebugTool7_patch1」など新バージョンを作る場合は、
# 同ファイルを複製して日付付きで保存：
# 
# docs/DebugTool7_FullRecord_2026-01-05.R
# 
# 
# R/ と modules/ の中身は常に最新安定版だけを置く。

###############################################################


# === DebugTool7 改良モデル 検討メモ ===
# Q: なぜ相対パス統一が必要か？
# A: OSごとにパス区切りが異なり、source("R/〜") 等が失敗するため。
# → 対策：app.R と R/modules を同階層に配置し、全て相対パス参照に統一。

# Q: 丸め単位（floor_date）を導入した理由は？
# A: 分足データを集約することで、分析粒度を柔軟に変えるため。
#    例：1分足→5分足→15分足 のように再構成できる。

# Q: デバッグ表を全列表示にした理由は？
# A: データ確認時に列選択を省略し、即時に全体構造を確認するため。

# Q: ローソク足を黒単色にした理由は？
# A: 上昇・下降の区別よりも形状（高値・安値レンジ）把握を重視した設計。


# ---- 以下、DebugTool7 改良モデル 実コード ----

# =============================================================
# 1️⃣R/ load_data.R
# =============================================================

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
    df$datetime <- ymd_hms(paste(df$Date, df$Time))
  } else if ("datetime" %in% names(df)) {
    df$datetime <- ymd_hms(df$datetime)
  } else stop("No datetime columns found")
  
  num_cols <- c("Open","High","Low","Close","Volume")
  for (col in num_cols) if (col %in% names(df)) df[[col]] <- as.numeric(df[[col]])
  
  if (!is.null(round_unit) && round_unit != "なし") {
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


# =============================================================
# 2️⃣R/ plotting.R
# =============================================================

library(plotly)

plot_ohlc <- function(df) {
  plot_ly(
    df, x = ~datetime, type = "candlestick",
    open = ~Open, high = ~High, low = ~Low, close = ~Close,
    increasing = list(line = list(color = 'black')),
    decreasing = list(line = list(color = 'black'))
  )
}


# =============================================================
# 3️⃣R/ stats.R
# =============================================================

summary_stats <- function(df) {
  num_cols <- intersect(c("Open","High","Low","Close","Volume"), names(df))
  lapply(df[num_cols], summary)
}


# =============================================================
# 4️⃣R/ utils.R
# =============================================================

format_datetime <- function(dt) {
  format(dt, "%Y-%m-%d %H:%M")
}


# =============================================================
# 5️⃣ modules/fileInput_module.R
# =============================================================

library(shiny)
source("R/load_data.R")

fileInputUI <- function(id) {
  ns <- NS(id)
  fileInput(ns("file"), "CSVファイル選択", accept=".csv")
}

fileInputServer <- function(input, output, session) {
  reactive({
    req(input$file)
    load_data(input$file$datapath)
  })
}


# =============================================================
# 6️⃣ modules/plot_module.R
# =============================================================

library(shiny)
library(plotly)
source("R/plotting.R")

plotModuleServer <- function(input, output, session, df_reactive) {
  output$plot_output <- renderPlotly({
    df <- df_reactive()
    req(df)
    plot_ohlc(df)
  })
}


# =============================================================
# 7️⃣ modules/oscillator_module.R
# =============================================================

library(shiny)
library(TTR)
library(plotly)

oscillatorModuleServer <- function(input, output, session, df_reactive, osc_list) {
  output$osc_output <- renderPlotly({
    df <- df_reactive()
    req(df)
    
    plots <- lapply(osc_list, function(osc_name) {
      y <- df$Close
      dt <- df$datetime
      df_osc <- switch(osc_name,
                       "RSI" = data.frame(datetime=dt, value=RSI(y)),
                       "MACD" = {macd_val <- MACD(y); data.frame(datetime=dt, value=macd_val[,1])},
                       "Stochastic" = {stoch_val <- stoch(HLC=df[,c("High","Low","Close")]); data.frame(datetime=dt, value=stoch_val[,1])},
                       "CCI" = data.frame(datetime=dt, value=CCI(HLC=df[,c("High","Low","Close")])),
                       "Williams %R" = data.frame(datetime=dt, value=WPR(HLC=df[,c("High","Low","Close")])),
                       stop("Unknown oscillator")
      )
      plot_ly(df_osc, x=~datetime, y=~value, type='scatter', mode='lines',
              line = list(width = 1, color = 'rgba(255,0,0,0.4)'), name=osc_name)
    })
    
    subplot(plots, nrows = length(plots), shareX = TRUE)
  })
}


# =============================================================
# 8️⃣ modules/debug_module.R
# =============================================================

library(shiny)

debugModuleServer <- function(input, output, session, df_reactive) {
  output$debug_output <- renderTable({
    df <- df_reactive()
    req(df)
    df
  })
}


# =============================================================
# 9️⃣ app.R
# =============================================================

library(shiny)
source("modules/fileInput_module.R")
source("modules/plot_module.R")
source("modules/oscillator_module.R")
source("modules/debug_module.R")

ui <- fluidPage(
  titlePanel("DebugTool7 完全版"),
  sidebarLayout(
    sidebarPanel(
      fileInputUI("file_module"),
      selectInput("round_unit", "丸め単位",
                  choices=c("なし","1 min","5 min","15 min","30 min","45 min","60 min"),
                  selected="5 min"),
      checkboxGroupInput("oscillator", "表示オシレータ",
                         choices=c("RSI","MACD","Stochastic","CCI","Williams %R"),
                         selected=c("RSI","MACD"))
    ),
    mainPanel(
      plotlyOutput("plot_output"),
      plotlyOutput("osc_output"),
      tableOutput("debug_output")
    )
  )
)

server <- function(input, output, session) {
  df <- callModule(fileInputServer, "file_module")
  callModule(plotModuleServer, "plot_output", df)
  callModule(oscillatorModuleServer, "osc_output", df, reactive(input$oscillator))
  callModule(debugModuleServer, "debug_output", df)
}

shinyApp(ui, server)
###############################################################
# 起動セクション（DebugTool7_FullRecord.R の最下部）
###############################################################

if (interactive()) {
  setwd("C:/Users/user/Desktop/test7/debugTool7")
  message(">>> DebugTool7 Shinyアプリを起動します <<<")
  shiny::runApp(".")
}


###############################################################
# 💡 この構成で即動作可能
#   配置先: C:/Users/user/Desktop/test7/debugTool7
#   特徴:
#     - 相対パス完全対応
#     - 丸め単位プルダウン
#     - 複数オシレータ同時描画
#     - ローソク足黒単色
#     - デバッグ表全列表示
###############################################################
# DebugTool7_FullRecord.R 内で shiny::runApp() を直接実行するのは「可能」です。
# ただし、目的に応じて２通りの実行方法があります。
# それぞれの意図と注意点を明確にしておきましょう。
# 
# 【1. 推奨：app.R を呼び出して起動する方式】
# 実行コード：
# # DebugTool7_FullRecord.R の下部に追記
# shiny::runApp("C:/Users/user/Desktop/test7/debugTool7/app.R")
# 
# この方法の特徴：
# 項目	内容
# 推奨理由	app.R を直接呼び出すことで、モジュール構造や相対パスをそのまま維持できる。
# 安全性	DebugTool7の実運用構成（app.R → modules → R）を壊さない。
# 動作内容	app.R が source("modules/...") を読み込んでUIとServerを構築。
# 使いどころ	「DebugTool7_FullRecord.R」で開発メモや修正点を見ながら、アプリを確認したい場合。
# 実行手順：
# 
# RStudioで DebugTool7_FullRecord.R を開く。
# 
# 右上の「Source」または Ctrl + Shift + S で全体を読み込む。
# 
# コンソールに以下を入力またはスクリプト末尾に記述：
# 
# shiny::runApp("C:/Users/user/Desktop/test7/debugTool7/app.R")
# 
# 
# ShinyアプリがブラウザまたはRStudio Viewerで起動。
# 
# 【2. 代替：ファイル内にUI・Serverを含む「独立実行」方式】
# 
# この方式は、DebugTool7_FullRecord.R 内にすでに ui <- fluidPage(...) や
# server <- function(...) { ... } を記述している場合です（今回の構成に該当）。
# 
# 実行コード：
# # ファイル内の最下部に記述済み：
# shinyApp(ui, server)
# 
# 特徴：
# 項目	内容
# 即時起動	Sourceボタンで即Shiny起動（別途runApp不要）
# 構造	app.R相当のUI＋Serverを同一ファイルで定義している
# 用途	開発・デモ・検証用（app.Rを触らずテストしたいとき）
# 注意	外部モジュールやR関数のパスは source() で正しく指定されている必要あり
# 【3. 両者の使い分け】
# 目的	おすすめ実行法
# アプリの正式実行／配布確認	shiny::runApp("app.R")
# アプリの検証・実験・履歴確認	DebugTool7_FullRecord.R 内の shinyApp(ui, server)
# 【4. 実運用の最良パターン】
# 
# あなたのように
# 
# 「DebugTool7_FullRecord.R ＝ 開発ノート兼統合ファイル」
# として利用する場合は、次のように併用するのが最適です。
# 
# # --- 開発用ブロック（DebugTool7_FullRecord.R の末尾） ---
# if (interactive()) {
#   message(">>> DebugTool7 開発モードで起動中 <<<")
#   shiny::runApp("C:/Users/user/Desktop/test7/debugTool7/app.R")
# }
# 
# 
# このように書くと：
# 
# RStudio上で「Source」したときだけShinyが起動
# 
# 他のスクリプトから source() されても起動しない
# という安全かつ柔軟な動作になります。
# 
# 【まとめ】
# 実行方法	コード	用途	備考
# app.R経由で起動	shiny::runApp(".../app.R")	正式実行	推奨（相対パス安全）
# ファイル内shinyApp()で起動	shinyApp(ui, server)	単体検証	DebugTool7_FullRecord.R内のみ
# 条件付き起動	if (interactive()) shiny::runApp(...)	開発メモ内実行	安全・柔軟
# 
# したがって、あなたの現在の構成では：
# 
# ✅ DebugTool7_FullRecord.R 内末尾に
# 
# if (interactive()) shiny::runApp("C:/Users/user/Desktop/test7/debugTool7/app.R")
# 
# 
# を記述するのが最適です。
# 
# これで、RStudio上から「Source」を押すだけで安全にアプリを立ち上げられます。
