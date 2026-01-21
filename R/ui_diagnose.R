# C:/Users/user/Desktop/test7/debugTool7/R/ui_diagnose.R
# . 設置場所（フォルダ階層図）】
#
# 現在の DebugTool7 の標準構成を基準にすると、
# 以下のようになります。
# C:/Users/user/Desktop/test7/debugTool7/
#   │
# ├─ launch_debugtool7.R                ← メイン起動スクリプト
# ├─ R/
#   │   ├─ debug_functions.R              ← 共通ログユーティリティ
# │   ├─ ui_diagnose.R   ←★今回ここに新規作成
# │
# ├─ inst/
#   │   └─ shiny_tree_app/
#   │        ├─ ui_shiny_tree_tabview.R   ← UI構成ファイル
# │        └─ server_shiny_tree.R       ← Server構成ファイル
# │
# ├─ config/
#   │   └─ debug_targets.csv              ← タスク診断設定
# │
# └─ logs/
#   └─ debug_log_YYYYMMDD.txt         ← 実行ログ（自動生成）
#
#
#
#
# # ===============================================================
# # R/ui_diagnose.R : DebugTool7 UI構成診断スクリプト
# # ===============================================================
#
# cat("\n=== DebugTool7 UI構成診断 開始 ===\n")
#
# base <- "inst/shiny_tree_app"
# ui_file <- file.path(base, "ui_shiny_tree_tabview.R")
# server_file <- file.path(base, "server_shiny_tree.R")
#
# # 1. ファイル存在と最終更新時刻
# cat("\n[1] ファイル存在確認:\n")
# cat(" - UI:", file.exists(ui_file), "更新日:", as.character(file.info(ui_file)$mtime), "\n")
# cat(" - SERVER:", file.exists(server_file), "更新日:", as.character(file.info(server_file)$mtime), "\n")
#
# # 2. UIファイルの構文確認
# cat("\n[2] UIファイル構文チェック:\n")
# tryCatch({
#   parse(ui_file)
#   cat("✅ UI構文チェック OK\n")
# }, error = function(e) {
#   cat("❌ UI構文エラー:", e$message, "\n")
# })
#
# # 3. serverファイルの構文確認
# cat("\n[3] SERVERファイル構文チェック:\n")
# tryCatch({
#   parse(server_file)
#   cat("✅ SERVER構文チェック OK\n")
# }, error = function(e) {
#   cat("❌ SERVER構文エラー:", e$message, "\n")
# })
#
# # 4. UI内のタブ構造解析
# cat("\n[4] UIタブ構造チェック:\n")
# ui_lines <- readLines(ui_file, encoding = "UTF-8", warn = FALSE)
# tabs <- grep("tabPanel\\(", ui_lines, value = TRUE)
# cat("検出されたタブ定義数:", length(tabs), "\n")
# if (length(tabs) > 0) print(tabs)
#
# cat("\n=== 診断終了 ===\n")

# ===============================================================
# R/ui_diagnose.R : DebugTool7 UI構成診断スクリプト
# ===============================================================
# C:/Users/user/Desktop/test7/debugTool7/R/ui_diagnose.R
# 実行手順
# setwd("C:/Users/user/Desktop/test7/debugTool7")
# source("R/ui_diagnose.R", encoding = "UTF-8")


cat("\n=== DebugTool7 UI構成診断 開始 ===\n")

base <- "inst/shiny_tree_app"
ui_file <- file.path(base, "ui_shiny_tree_tabview.R")
server_file <- file.path(base, "server_shiny_tree.R")

# 1. ファイル存在と最終更新時刻
cat("\n[1] ファイル存在確認:\n")
cat(" - UI:", file.exists(ui_file), "更新日:", as.character(file.info(ui_file)$mtime), "\n")
cat(" - SERVER:", file.exists(server_file), "更新日:", as.character(file.info(server_file)$mtime), "\n")

# 2. UIファイルの構文確認
cat("\n[2] UIファイル構文チェック:\n")
tryCatch(
  {
    parse(ui_file)
    cat("✅ UI構文チェック OK\n")
  },
  error = function(e) {
    cat("❌ UI構文エラー:", e$message, "\n")
  }
)

# 3. serverファイルの構文確認
cat("\n[3] SERVERファイル構文チェック:\n")
tryCatch(
  {
    parse(server_file)
    cat("✅ SERVER構文チェック OK\n")
  },
  error = function(e) {
    cat("❌ SERVER構文エラー:", e$message, "\n")
  }
)

# 4. UI内のタブ構造解析
cat("\n[4] UIタブ構造チェック:\n")
ui_lines <- readLines(ui_file, encoding = "UTF-8", warn = FALSE)
tabs <- grep("tabPanel\\(", ui_lines, value = TRUE)
cat("検出されたタブ定義数:", length(tabs), "\n")
if (length(tabs) > 0) print(tabs)

cat("\n=== 診断終了 ===\n")
