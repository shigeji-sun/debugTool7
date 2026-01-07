#C:/Users/user/Desktop/test7/debugTool7/launch_debugtool7.R
# ===============================================================
# DebugTool7 起動スクリプト（完全安定版）
# ===============================================================
# 実行方法：
# source("C:/Users/user/Desktop/test7/debugTool7/launch_debugtool7.R")
# ===============================================================

# ---- パス固定設定 ----
project_root <- normalizePath("C:/Users/user/Desktop/test7/debugTool7", winslash = "/", mustWork = TRUE)
r_dir <- file.path(project_root, "R")
app_dir <- file.path(project_root, "inst/shiny")
log_dir <- file.path(project_root, "logs")
if (!dir.exists(log_dir)) dir.create(log_dir)
log_file <- file.path(log_dir, "startup_trace.log")

cat("\n=== DebugTool7 起動準備開始 ===\n", file = log_file)
cat("プロジェクトルート:", project_root, "\n", file = log_file, append = TRUE)
cat("Shiny ディレクトリ:", app_dir, "\n", file = log_file, append = TRUE)
cat("R ディレクトリ:", r_dir, "\n", file = log_file, append = TRUE)

# ---- R スクリプトを事前に全読込 ----
source(file.path(r_dir, "load_data.R"))
source(file.path(r_dir, "preprocess_data.R"))
source(file.path(r_dir, "plot_candlestick.R"))
source(file.path(r_dir, "debug_functions.R"))

cat("[OK] Rスクリプトを全て読み込み完了\n", file = log_file, append = TRUE)

# ---- Shiny 起動 ----
cat("[INFO] Shiny アプリ起動開始\n", file = log_file, append = TRUE)
library(shiny)
shiny::runApp(appDir = app_dir)

