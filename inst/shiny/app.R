#C:/Users/user/Desktop/test7/debugTool7/inst/shiny/app.R
# DebugTool7/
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
#   └─ 任意のCSV
#実行コマンド(コンソールにて実行)
#setwd("C:/Users/user/Desktop/test7/debugTool7")
#shiny::runApp("app.R")

###########    ポイント  ##########
# app.R は DebugTool7/ 直下
# R/ フォルダ内に load_data.R, plotting.R, stats.R, utils.R
# modules/ フォルダ内に fileInput_module.R, plot_module.R, oscillator_module.R, debug_module.R
# デバッグ表は全列表示（列選択なし）
# ローソク足は単色黒
# オシレータは細線かつ半透明
# 時系列データをそのまま利用（丸めはプルダウン選択可能）

#shiny::runApp("inst/shiny")  コンソールにて実行

# =====================================================
# DebugTool7 Shiny アプリ起動ファイル（自動パス対応版）
# =====================================================

# 必要パッケージ読み込み
# library(shiny)
# library(plotly)
# library(ggplot2)
# library(dplyr)
# library(lubridate)
# 
# # 📁 作業ディレクトリを自動設定
# #   この app.R が置かれている場所を基準にパスを補正
# app_dir <- dirname(normalizePath(sys.frame(1)$ofile, mustWork = TRUE))
# setwd(app_dir)
# 
# # ✅ Shiny アプリ起動時の安全パス処理
# if (!file.exists("app.R") && file.exists("inst/shiny/app.R")) {
#   message("💡 inst/shiny/app.R を基準に再設定しました。")
#   setwd("inst/shiny")
# }
# 
# # ========== UI 定義 ==========
# ui <- fluidPage(
#   titlePanel("汎用 Shiny データ解析"),
#   
#   sidebarLayout(
#     sidebarPanel(
#       fileInput("file", "CSVファイルを選択", accept = ".csv"),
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
#       # 実行ボタン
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
# # ========== SERVER 定義 ==========
# server <- function(input, output, session) {
#   observeEvent(input$run_analysis, {
#     # 仮の動作：選択内容をコンソールに出力
#     cat("実行ボタン押下: ", input$oscillator, "\n")
#     
#     # 仮の表示
#     output$plot_output <- renderPlotly({
#       p <- ggplot(data = mtcars, aes(x = wt, y = mpg)) +
#         geom_point(color = "steelblue") +
#         theme_minimal()
#       ggplotly(p)
#     })
#   })
# }

# ========== アプリ起動 ==========
# shinyApp(ui = ui, server = server)

###############    実効結果            ################
# Restarting R session... > shiny::runApp("inst/shiny") 要求されたパッケージ shiny をロード中です 警告: パッケージ ‘shiny’ はバージョン 4.5.2 の R の下で造られました Error in shinyAppDir(): ! No Shiny application exists at the path "inst/shiny" Run rlang::last_trace() to see where the error occurred.

# なるほど、ありがとうございます。
# このエラーは「inst/shiny の中に app.R が存在しない（または認識されていない）」ことを意味します。
# 
# 確認してみましょう。R コンソールで次を実行してください👇
# 
# getwd()
# list.files("inst/shiny")
# 
# > getwd()
#[1] "C:/Users/user/Desktop/test7/debugTool7"

# 結果に app.R が 含まれていない 場合は、
# おそらく inst/shiny ではなく別の場所（例：inst/app/app.R）に保存されています。
# 
# ✅ 解決手順
# 
# app.R の正確な場所を探す
# list.files(recursive = TRUE, pattern = "app.R$")

# > list.files("inst/shiny")
#character(0)
#> list.files(recursive = TRUE, pattern = "app.R$")
#[1] "app.R" 

# もし結果が：
# inst/app/app.R
# 
# 
# のようになっていたら、
# 以下のようにして正しい場所へ移動します👇
# 
# file.rename("inst/app/app.R", "inst/shiny/app.R")
#> file.rename("inst/app/app.R", "inst/shiny/app.R")
# [1] FALSE
# 警告メッセージ:
#   file.rename("inst/app/app.R", "inst/shiny/app.R") で:
#   cannot rename file 'inst/app/app.R' to 'inst/shiny/app.R', reason '指定されたパスが見つかりません。' 
# 
# そして再度実行：
# 
# shiny::runApp("inst/shiny")

###########  改訂版      ###############
# ==============================
# Shiny アプリ自動実行スクリプト
# ==============================

# # 作業ディレクトリ（ご自身のパスに合わせて変更してください）
# proj_dir <- "C:/Users/user/Desktop/test7/debugTool7"
# setwd(proj_dir)
# 
# # 必要なパッケージをロード
# if (!require(shiny)) install.packages("shiny")
# library(shiny)
# 
# # Shiny アプリ用フォルダのパス
# shiny_dir <- file.path(proj_dir, "inst/shiny")
# 
# # フォルダが存在しなければ作成
# if (!dir.exists(shiny_dir)) {
#   dir.create(shiny_dir, recursive = TRUE)
#   message("フォルダ 'inst/shiny' を作成しました。")
# }
# 
# # app.R のパス
# app_source <- list.files(proj_dir, recursive = TRUE, pattern = "app\\.R$", full.names = TRUE)
# 
# # app.R が見つかれば inst/shiny に移動
# if (length(app_source) == 1) {
#   file.copy(app_source, file.path(shiny_dir, "app.R"), overwrite = TRUE)
#   message("app.R を 'inst/shiny/' にコピーしました。")
# } else if (length(app_source) == 0) {
#   stop("app.R がプロジェクト内に見つかりません。")
# } else {
#   stop("複数の app.R が見つかりました。1つだけにしてください。")
# }
# 
# # Shiny アプリを実行
# shiny::runApp(shiny_dir)
#############  実行結果################
# shiny::runApp('inst/shiny')
# 要求されたパッケージ shiny をロード中です
# 警告: パッケージ ‘shiny’ はバージョン 4.5.2 の R の下で造られました
# file.copy(app_source, file.path(shiny_dir, "app.R"), overwrite = TRUE) でエラー: 
#   同じファイルにコピーすることはできません

# ==========================================
# Shiny アプリ自動起動スクリプト（完全自動化版）
# ==========================================
# > getwd()
# [1] "C:/Users/user/Desktop/test7/debugTool7"

# 1️⃣ 作業ディレクトリを設定
# proj_dir <- "C:/Users/user/Desktop/test7/debugTool7"  # ご自身のパスに変更
# setwd(proj_dir)
# 
# # 2️⃣ Shiny パッケージ読み込み（なければインストール）
# if (!require(shiny)) install.packages("shiny")
# library(shiny)
# 
# # 3️⃣ Shiny アプリ用フォルダ
# shiny_dir <- file.path(proj_dir, "inst/shiny")
# 
# # 4️⃣ Shiny フォルダがなければ作成
# if (!dir.exists(shiny_dir)) {
#   dir.create(shiny_dir, recursive = TRUE)
#   message("フォルダ 'inst/shiny' を作成しました。")
# }
# 
# # 5️⃣ プロジェクト内で最新の app.R を探す
# app_source <- list.files(proj_dir, recursive = TRUE, pattern = "app\\.R$", full.names = TRUE)
# 
# # app.R が見つからなければ停止
# if (length(app_source) == 0) stop("app.R がプロジェクト内に見つかりません。")
# if (length(app_source) > 1) warning("複数の app.R が見つかりました。先頭のファイルを使用します。")
# 
# # 6️⃣ inst/shiny にコピー（上書き）
# file.copy(app_source[1], file.path(shiny_dir, "app.R"), overwrite = TRUE)
# message("最新の app.R を inst/shiny にコピーしました。")
# 
# # 7️⃣ Shiny アプリを起動
# shiny::runApp(shiny_dir)

########### 実行結果            ###########
# getwd()
# [1] "C:/Users/user/Desktop/test7/debugTool7"
# > runApp('inst/shiny')
# file.copy(app_source[1], file.path(shiny_dir, "app.R"), overwrite = TRUE) でエラー: 
#   同じファイルにコピーすることはできません
# エラーの意味
# file.copy(app_source[1], file.path(shiny_dir, "app.R"), overwrite = TRUE) でエラー:
#   同じファイルにコピーすることはできません
# 
# 
# これは、「コピー元 と コピー先 が同じファイルを指している」ために出るエラーです。
# つまり：
# 
# app_source[1] → "C:/Users/user/Desktop/test7/debugTool7/inst/shiny/app.R"
# 
# file.path(shiny_dir, "app.R") → "C:/Users/user/Desktop/test7/debugTool7/inst/shiny/app.R"
# 
# この2つが全く同じパスだから、
# 「同じ場所にコピーはできません」とRが警告を出して止まっています。
# 
# ✅ 解決方法（安全で自動的に動作する改良版）
# 
# 以下のように、コピー元とコピー先が同じときはスキップ するようにすればOKです。




# ==========================================
# Shiny アプリ自動起動スクリプト（改良済み）
# ==========================================

# 1️⃣ 作業ディレクトリを設定
proj_dir <- "C:/Users/user/Desktop/test7/debugTool7"
setwd(proj_dir)

# 2️⃣ Shiny パッケージ読み込み（なければインストール）
if (!require(shiny)) install.packages("shiny")
library(shiny)

# 3️⃣ Shiny アプリ用フォルダ
shiny_dir <- file.path(proj_dir, "inst/shiny")

# 4️⃣ Shiny フォルダがなければ作成
if (!dir.exists(shiny_dir)) {
  dir.create(shiny_dir, recursive = TRUE)
  message("フォルダ 'inst/shiny' を作成しました。")
}

# 5️⃣ プロジェクト内で app.R を探す
app_source <- list.files(proj_dir, recursive = TRUE, pattern = "app\\.R$", full.names = TRUE)

if (length(app_source) == 0) stop("app.R がプロジェクト内に見つかりません。")
if (length(app_source) > 1) warning("複数の app.R が見つかりました。先頭のファイルを使用します。")

# 6️⃣ コピー元とコピー先が異なる場合のみコピー
src <- normalizePath(app_source[1])
dst <- normalizePath(file.path(shiny_dir, "app.R"), mustWork = FALSE)

if (src != dst) {
  file.copy(src, dst, overwrite = TRUE)
  message("最新の app.R を inst/shiny にコピーしました。")
} else {
  message("コピー不要：すでに inst/shiny/app.R が最新です。")
}

# 7️⃣ Shiny アプリを実行
shiny::runApp(shiny_dir)

###############  実効結果       ###############
# > shiny::runApp('inst/shiny')
# 要求されたパッケージ shiny をロード中です
# 警告: パッケージ ‘shiny’ はバージョン 4.5.2 の R の下で造られました
# コピー不要：すでに inst/shiny/app.R が最新です。
# コピー不要：すでに inst/shiny/app.R が最新です。
# コピー不要：すでに inst/shiny/app.R が最新です。
# コピー不要：すでに inst/shiny/app.R が最新です。
# ・・・・・・・・・・・・・・・・
# `<current-expression>` でエラー: node stack overflow
# wrapup 中にエラーが起こりました: node stack overflow
# Error: no more error handlers available (recursive errors?); invoking 'abort' restart

# ここまでで Shiny アプリの自動コピー部分は完全に動作 しています。
# 問題は最後に出たこの部分ですね👇
# 
# <current-expression> でエラー: node stack overflow  
# wrapup 中にエラーが起こりました: node stack overflow  
# Error: no more error handlers available (recursive errors?); invoking 'abort' restart
# 
# 🔍 このエラーの正体
# 
# node stack overflow は R の内部メモリ（評価スタック）が再帰的に膨れ上がった ときに出るエラーです。
# Shiny アプリのファイルコピー処理は成功しているため、
# このエラーは アプリ内の app.R のコード側 に起因しています。
# 
# 🧭 よくある原因ベスト3
# 原因	説明	対策
# ① 無限再帰	source("app.R") や runApp("inst/shiny") を app.R 内で呼び出している	app.R 内に runApp() の記述がないか確認
# ② サーバ関数やUI関数の自己呼び出し	server() の中で自分自身を callModule() している	モジュール構成や callModule() の構造を見直す
# ③ 反応式の無限ループ	reactive() / observeEvent() で互いに更新し合う構造	isolate() で依存を切るなどの調整が必要
# # 🧩 確認手順
# # 
# # app.R の中身を確認します。
# # 
# # 最上部付近に以下のような行がないか探してください：
# 
# shiny::runApp("inst/shiny")
# 
# 
# または
# 
# source("app.R")
# 
# 
# これらが存在すると、自分自身を呼び出し続けて無限再帰になります。
# 
# もしあったら削除してください。
# 
# app.R の中には UI 定義と server 定義、そして shinyApp(ui, server) の1行だけ がある状態が正しいです。
# 
# 正しい最小構成の例：
# 
# library(shiny)
# 
# ui <- fluidPage(
#   titlePanel("テストアプリ"),
#   textOutput("msg")
# )
# 
# server <- function(input, output, session) {
#   output$msg <- renderText("Shiny アプリが起動しました！")
# }
# 
# shinyApp(ui, server)
# 
# 🧰 修正後のテスト方法
# 
# app.R の中身を修正（無限呼び出しを削除）
# 
# R を再起動（Session → Restart R）
# 
# 下記の3行だけを実行してテスト：
# 
# setwd("C:/Users/user/Desktop/test7/debugTool7")
# library(shiny)
# shiny::runApp("inst/shiny")
# 
# 
# これで 「node stack overflow」エラーが出なければ成功 です。

