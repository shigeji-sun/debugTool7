#C:/Users/user/Desktop/test7/debugTool7/launch_debugtool7.R
# 以下に、DebugTool7の正式なランチャースクリプト launch_debugtool7.R の最新版（整形済み・コメント付き・完全実行可能版） を示します。
# 
# このコードは、現在のディレクトリ構造・UI・Server構成に完全対応しています。
# （上書き保存場所は必ず：
# C:/Users/user/Desktop/test7/debugTool7/launch_debugtool7.R です）
# 構造的な流れ（再確認）
# launch_debugtool7.R
# ├─ source("inst/shiny_tree_app/ui_shiny_tree_tabview.R")   
#                      ←      UIを定義
# └─ source("inst/shiny_tree_app/server_shiny_tree.R")                                     ← server関数を定義


# 実行手順（明日の確認時）
# 
#ファイル保存後、RStudioコンソールで実行：

# .rs.restartR()
# setwd("C:/Users/user/Desktop/test7/debugTool7")
# source("launch_debugtool7.R")
# ===============================================================
# launch_debugtool7.R : DebugTool7 メイン起動スクリプト
# ===============================================================

cat("[INFO] 作業ディレクトリを設定: ", getwd(), "\n\n")

# --- 必須パッケージロード ---
required_pkgs <- c(
  "shiny", "shinydashboard", "shinyWidgets", "shinyTree", "DT",
  "fs", "lintr", "styler", "devtools", "testthat"
)
invisible(lapply(required_pkgs, function(pkg) {
  if (!requireNamespace(pkg, quietly = TRUE)) install.packages(pkg)
  library(pkg, character.only = TRUE)
}))
cat("[INFO] 必須パッケージ読込完了\n")

# --- 構成ファイル読込 ---
source("inst/shiny_tree_app/ui_shiny_tree_tabview.R", encoding = "UTF-8")
source("inst/shiny_tree_app/server_shiny_tree.R", encoding = "UTF-8")
source("R/debug_functions.R", local = TRUE)
cat("[INFO] Shiny構成ファイル読み込み完了\n")
cat("[INFO] debug_functions.R 読み込み完了\n")

# --- UI / SERVER 認識診断 ---
cat("\n=== launch_debugtool7.R UI/Server 確認 ===\n")
cat("UI オブジェクト存在:", exists("ui"), "\n")
cat("SERVER オブジェクト存在:", exists("server"), "\n")
if (exists("ui")) cat("UI クラス:", class(ui), "\n")
if (exists("server")) cat("SERVER クラス:", class(server), "\n")
cat("=== 確認終了 ===\n\n")

# --- アプリ起動 ---
cat("[INFO] DebugTool7 Shiny アプリを起動します...\n\n")
options(shiny.launch.browser = TRUE)
cat("\n[DEBUG] shinyApp 起動テスト開始...\n")
tryCatch({
  app <- shiny::shinyApp(ui = ui, server = server)
  cat("[DEBUG] shinyApp オブジェクト作成成功。\n")
  options(shiny.launch.browser = TRUE)
  shiny::runApp(app, launch.browser = TRUE)
  cat("[DEBUG] runApp 実行完了。\n")
}, error = function(e) {
  cat("[ERROR] shinyApp 起動中に例外発生:\n", conditionMessage(e), "\n")
})
cat("[DEBUG] 起動シーケンス終了。\n")

# --- Shiny アプリ起動（実行部分） ---
cat("\n[DEBUG] shinyApp 起動テスト開始...\n")
tryCatch({
  app <- shiny::shinyApp(ui = ui, server = server)
  cat("[DEBUG] shinyApp オブジェクト作成成功。\n")
  
  # runApp()で実際に起動（外部ブラウザ強制）
  shiny::runApp(app, launch.browser = TRUE, port = 0, host = "127.0.0.1")
  
  cat("[DEBUG] runApp 実行完了。\n")
}, error = function(e) {
  cat("[ERROR] shinyApp 起動中に例外発生:\n", conditionMessage(e), "\n")
})
cat("[DEBUG] 起動シーケンス終了。\n")
