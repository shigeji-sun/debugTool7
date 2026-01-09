
# ===============================================================
# launch_treeviewer.R : DebugTool7 Shiny Tree Viewer 起動スクリプト
# ===============================================================

library(shiny)
library(DT)
library(jsonlite)
library(fs)

# --- アプリディレクトリ指定 ---
tree_app_dir <- "C:/Users/user/Desktop/test7/debugTool7/inst/shiny_tree_app"

# --- 実行ログ出力 ---
cat("=== DebugTool7 Tree Viewer 起動 ===\n")
cat("ディレクトリ :", tree_app_dir, "\n")
cat("開始時刻     :", Sys.time(), "\n")
cat("===============================\n\n")

# --- 起動処理 ---
source(file.path(tree_app_dir, "ui_shiny_tree.R"))
source(file.path(tree_app_dir, "server_shiny_tree.R"))
shiny::shinyApp(ui = ui, server = server)
