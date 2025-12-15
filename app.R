#C:/Users/user/Desktop/test7/debugTool7/inst/shiny/app.R
# library(shiny)
# library(plotly)
# app.R の最初に追加
# R スクリプト
# source("C:/Users/user/Desktop/test7/debugTool7/R/load_data.R")
# source("C:/Users/user/Desktop/test7/debugTool7/R/plotting.R")
# source("C:/Users/user/Desktop/test7/debugTool7/R/stats.R")
# source("C:/Users/user/Desktop/test7/debugTool7/R/utils.R")

# モジュール
# source("C:/Users/user/Desktop/test7/debugTool7/inst/shiny/modules/fileInput_module.R")
# source("C:/Users/user/Desktop/test7/debugTool7/inst/shiny/modules/plot_module.R")
# source("C:/Users/user/Desktop/test7/debugTool7/inst/shiny/modules/oscillator_module.R")
# source("C:/Users/user/Desktop/test7/debugTool7/inst/shiny/modules/debug_module.R")

# ui <- fluidPage(
#   titlePanel("汎用 Shiny データ解析"),
#   sidebarLayout(
#     sidebarPanel(
#       fileInputUI("csv_file_module"),
#       selectInput("round_unit","丸め単位",choices=c("なし","1 min","5 min","15 min","30 min","45 min","60 min"),selected="5 min"),
#       selectInput("y_col","表示列",choices=c("Open","High","Low","Close","Volume"),selected="Close"),
#       selectInput("oscillator","オシレータ",choices=c("RSI","MACD","Stochastic","CCI","Williams %R"),selected="RSI"),
#       selectInput("debug_item","デバッグ項目",choices=c("Open","High","Low","Close","Volume","datetime"),multiple=TRUE,selected=c("Close","Volume"))
#     ),
#     mainPanel(
#       plotlyOutput("plot_output"),
#       plotlyOutput("osc_output"),
#       tableOutput("debug_output")
#     )
#   )
# )
# 
# ui <- fluidPage(
#   titlePanel("汎用 Shiny データ解析"),
#   
#   sidebarLayout(
#     sidebarPanel(
#       fileInputUI("csv_file_module"),
#       selectInput("round_unit","丸め単位",
#                   choices=c("なし","1 min","5 min","15 min","30 min","45 min","60 min"),
#                   selected="5 min"),
#       selectInput("y_col","表示列",
#                   choices=c("Open","High","Low","Close","Volume"),
#                   selected="Close"),
#       selectInput("oscillator","オシレータ",
#                   choices=c("RSI","MACD","Stochastic","CCI","Williams %R"),
#                   selected="RSI"),
#       selectInput("debug_item","デバッグ項目",
#                   choices=c("Open","High","Low","Close","Volume","datetime"),
#                   multiple=TRUE,
#                   selected=c("Close","Volume")),
#       
#       # 🔽 実行ボタンをここに追加！
#       actionButton("run_analysis", "実行", 
#                    class = "btn btn-primary",
#                    icon = icon("play-circle"))
#     ),
#     
#     mainPanel(
#       plotlyOutput("plot_output"),
#       plotlyOutput("osc_output"),
#       tableOutput("debug_output")
#     )
#   )
# )

# server <- function(input, output, session) {
#   df <- callModule(fileInputServer,"csv_file_module")
#   callModule(plotModuleServer,"plot_output",df,input$y_col,input$round_unit)
#   callModule(oscillatorModuleServer,"osc_output",df,input$oscillator)
#   callModule(debugModuleServer,"debug_output",df,input$debug_item)
# }

# 🧠 server 側（最低限の追加）
# 
# このボタンを押して処理を動かすには、
# server 関数の中に以下のような observeEvent() を追加します👇
# 
# 今の app.R に対応して モジュールも含めて最低限動作確認できるサンプル server を作ります。
# ここでは ダミーデータで表示確認できるレベル にします。

# server <- function(input, output, session) {
#   
#   observeEvent(input$run_analysis, {
#     # ボタンが押された時の処理を書く
#     
#     # 例: データ読み込み・計算・出力更新など
#     output$plot_output <- renderPlotly({
#       # ここにグラフ作成処理
#     })
#     
#     output$osc_output <- renderPlotly({
#       # ここにオシレーター作成処理
#     })
#     
#     output$debug_output <- renderTable({
#       # ここにデバッグ出力処理
#     })
#   })
# }

# server <- function(input, output, session) {
#   
#   # 🔹 ファイル入力モジュール初期化
#   fileInputServer("csv_file_module")
#   
#   # 🔹 ダミーデータを用意（モジュールから取得する場合は適宜置き換え）
#   dummy_data <- reactiveVal(
#     data.frame(
#       datetime = Sys.time() + 1:10 * 60,
#       Open = runif(10, 100, 200),
#       High = runif(10, 100, 200),
#       Low = runif(10, 100, 200),
#       Close = runif(10, 100, 200),
#       Volume = sample(100:500, 10)
#     )
#   )
#   
  # 🔹 実行ボタン押下時の処理
  # observeEvent(input$run_analysis, {
  #   
  #   data <- dummy_data()  # 実際はファイルモジュールから読み込む
  #   
  #   # 🔹 メインプロット描画
  #   output$plot_output <- renderPlotly({
  #     plot_ly(data, x = ~datetime, y = as.formula(paste0("~", input$y_col)),
  #             type = 'scatter', mode = 'lines+markers')
  #   })
    
    # 🔹 オシレーター描画（簡易サンプル）
    # output$osc_output <- renderPlotly({
    #   osc <- switch(input$oscillator,
    #                 "RSI" = runif(nrow(data), 0, 100),
    #                 "MACD" = runif(nrow(data), -1, 1),
    #                 "Stochastic" = runif(nrow(data), 0, 100),
    #                 "CCI" = runif(nrow(data), -200, 200),
    #                 "Williams %R" = runif(nrow(data), -100, 0))
    #   plot_ly(data, x = ~datetime, y = osc, type = 'scatter', mode = 'lines+markers')
    # })
    # 
    # 🔹 デバッグテーブル出力
#     output$debug_output <- renderTable({
#       req(input$debug_item)  # 選択された列だけ表示
#       data[, input$debug_item, drop = FALSE]
#     })
#     
#   })
# }



# shinyApp(ui, server)

##############  実行結果            ##################
# > getwd()
# [1] "C:/Users/user/Desktop/test7/debugTool7"
# > list.files("R")
# [1] "load_data.R" "plotting.R"  "stats.R"     "utils.R"    
# > list.files("inst/shiny")
# [1] "app.R"   "modules"
# > list.files("inst/shiny/modules")
# [1] "debug_module.R"      "fileInput_module.R"  "oscillator_module.R"
# [4] "plot_module.R"      
# > list.files("tests/test-data")
# [1] "10min.csv"       "15min.csv"       "1min.csv"        "20min.csv"      
# [5] "30min.csv"       "3min.csv"        "5min.csv"        "60min.csv"      
# [9] "N225f_2021.xlsx"

# 完璧です！！🎉👏
# 
# フォルダ構成も理想的な「Rパッケージ＋Shiny統合プロジェクト」になっています ✅
# 
# ✅ 現在の状態（成功ポイント）
# 確認項目	結果
# getwd() が C:/Users/user/Desktop/test7/debugTool7	✅ OK
# R/ に関数スクリプト群（load_data, plotting, stats, utils）	✅ OK
# inst/shiny/app.R が存在	✅ OK
# inst/shiny/modules/ に各モジュール	✅ OK
# tests/test-data/ にCSV・Excelデータ	✅ OK
# → DebugTool6 の機能は DebugTool7 に完全移行	🎯 移行完了

# 次に行うおすすめのステップ（選べます）
# 
# ここから目的に応じて3つの方向があります👇
# 
# ステップ	内容	実行コマンド（RStudioコンソール）
# 🅐 Shinyアプリ起動確認	アプリが動くか確認	shiny::runApp("inst/shiny")
# 🅑 パッケージ機能確認	R関数群・NAMESPACE・DESCRIPTIONの整合性確認	devtools::document() → devtools::load_all()
# 🅒 テスト確認	testthat構文を確認・実行	devtools::test()
# 🅐 まずは Shiny 起動を試すのが最も確実です
# 
# 👇 RStudio コンソールで実行してください：
# shiny::runApp("inst/shiny")
##########    実効結果            ############
# Restarting R session...
# > shiny::runApp("inst/shiny")
# 要求されたパッケージ shiny をロード中です
# 警告: パッケージ ‘shiny’ はバージョン 4.5.2 の R の下で造られました
# 警告: パッケージ ‘plotly’ はバージョン 4.5.2 の R の下で造られました
# 要求されたパッケージ ggplot2 をロード中です
# 警告: パッケージ ‘ggplot2’ はバージョン 4.5.2 の R の下で造られました
# 
# 次のパッケージを付け加えます: ‘plotly’
# 
# 以下のオブジェクトは ‘package:ggplot2’ からマスクされています:
#   
#   last_plot
# 
# 以下のオブジェクトは ‘package:stats’ からマスクされています:
#   
#   filter
# 
# 以下のオブジェクトは ‘package:graphics’ からマスクされています:
#   
#   layout
# 
# 警告: パッケージ ‘dplyr’ はバージョン 4.5.2 の R の下で造られました
# 
# 次のパッケージを付け加えます: ‘dplyr’
# 
# 以下のオブジェクトは ‘package:stats’ からマスクされています:
#   
#   filter, lag
# 
# 以下のオブジェクトは ‘package:base’ からマスクされています:
#   
#   intersect, setdiff, setequal, union
# 
# 警告: パッケージ ‘lubridate’ はバージョン 4.5.2 の R の下で造られました
# 
# 次のパッケージを付け加えます: ‘lubridate’
# 
# 以下のオブジェクトは ‘package:base’ からマスクされています:
#   
#   date, intersect, setdiff, union
# 
# 
# Listening on http://127.0.0.1:6138

# 素晴らしいです！！！
# この出力は Shiny アプリが正常に起動した証拠 です 🎉👏
# 
################# ✅ 状況まとめ################
# 項目	状態
# コピー作業（DebugTool6 → DebugTool7）	✅ 完了
# ファイル構成（R / inst / modules / tests）	✅ 正常配置
# app.R 構文エラー（「>」）	✅ 修正済み
# shiny::runApp("inst/shiny")	✅ 起動成功
# ブラウザ or RStudio Viewer に画面が表示	🚀 起動OK（Listening on http://127.0.0.1:6138）
############## 🧭 次のおすすめステップ##########
# 
# ここから、あなたの目的に応じて次のような方向に進めます👇
# 
# ステップ	内容	コマンド例
# 🅐 アプリの動作確認・調整	モジュール間の動作・UIの調整・テーマ（青背景Shiny風など）	→ 見た目の改善などを一緒に確認
# 🅑 パッケージ機能の動作確認	R/ 内の関数を devtools 経由で読み込み・動作テスト	devtools::load_all()
# 🅒 ドキュメント生成	roxygen2 で man/ に関数説明を自動生成	devtools::document()
# 🅓 テスト動作確認	testthat による自動テスト実行	devtools::test()
# 🅔 コード品質チェック	lintr でスタイルチェック	lintr::lint_package()

# 「汎用 Shiny データ解析」は立ち上がり「汎用 Shiny データ解析、丸め単位、表示列、オシレータ、オシレータ」等の選定項目は表示されるもそれらの選定に対して実行しようにも実行ボタンが見当たりません

# この ui 定義を拝見すると、アプリの構造は非常にしっかりしていますが、
# 「実行」ボタン（＝解析をスタートさせるトリガー）が存在していません。
# これが「選定はできるけど実行できない」原因です ✅
############🎯 解決方針#########

# Shiny で何らかの処理を“明示的に”起動するには、
# actionButton() を UI に追加し、
# observeEvent(input$〇〇, {...}) で server 側に処理を書く必要があります。

##########✅改善版 UI（実行ボタン追加＋見やすく配置）########

# 以下のように修正してください👇
# ui <- fluidPage(
#   titlePanel("汎用 Shiny データ解析"),
#   
#   sidebarLayout(
#     sidebarPanel(
#       fileInputUI("csv_file_module"),
#       selectInput("round_unit","丸め単位",
#                   choices=c("なし","1 min","5 min","15 min","30 min","45 min","60 min"),
#                   selected="5 min"),
#       selectInput("y_col","表示列",
#                   choices=c("Open","High","Low","Close","Volume"),
#                   selected="Close"),
#       selectInput("oscillator","オシレータ",
#                   choices=c("RSI","MACD","Stochastic","CCI","Williams %R"),
#                   selected="RSI"),
#       selectInput("debug_item","デバッグ項目",
#                   choices=c("Open","High","Low","Close","Volume","datetime"),
#                   multiple=TRUE,
#                   selected=c("Close","Volume")),
#       
#       # 🔽 実行ボタンをここに追加！
#       actionButton("run_analysis", "実行", 
#                    class = "btn btn-primary",
#                    icon = icon("play-circle"))
#     ),
#     
#     mainPanel(
#       plotlyOutput("plot_output"),
#       plotlyOutput("osc_output"),
#       tableOutput("debug_output")
#     )
#   )
# )
# 
###############################################################################
# 先ほどの軽量サンプルに モジュールと R スクリプトを組み込んで、本物の CSV データを読み込める形に拡張 した
###############################################################################
#C:/Users/user/Desktop/test7/debugTool7/
# │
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


#コンソールにて実行　　shiny::runApp("inst/shiny")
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
# 
# ご希望があれば、
# この階層図を RStudioのコメント形式で直接 .R に挿入できる図解コメントブロック
# （#で整形された階層ツリー）として出力します。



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

# > shiny::runApp("inst/shiny")
# 要求されたパッケージ shiny をロード中です
# 警告: パッケージ ‘shiny’ はバージョン 4.5.2 の R の下で造られました
# Warning in ..stacktraceon..({ : 複数の app.R が見つかりました。先頭のファイルを使用します。
#   最新の app.R を inst/shiny にコピーしました。
#   Warning in file(filename, "r", encoding = encoding) :
#     ファイル 'modules/fileInput_module.R' を開くことができません: No such file or directory
#   file(filename, "r", encoding = encoding) でエラー: 
#     コネクションを開くことができません