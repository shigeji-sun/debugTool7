#C:/Users/user/Desktop/test7/debugTool7/launch_debugtool7.R

# ===============================================================
# launch_debugtool7.R : DebugTool7 起動スクリプト（完全再構成版）
# ===============================================================

# ---- プロジェクトルート設定 ----
project_root <- "C:/Users/user/Desktop/test7/debugTool7"
setwd(project_root)
cat("[INFO] 作業ディレクトリを設定:", project_root, "\n")

# ---- 必須パッケージ読込 ----
packages <- c("shiny", "shinydashboard", "shinyWidgets", "shinyTree", "DT", "fs")
for (pkg in packages) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    install.packages(pkg)
  }
  library(pkg, character.only = TRUE)
}
cat("[INFO] 必須パッケージ読込完了\n")

# ---- 主要ファイル存在チェック ----
ui_file <- file.path(project_root, "inst/shiny_tree_app/ui_shiny_tree_tabview.R")
server_file <- file.path(project_root, "inst/shiny_tree_app/server_shiny_tree.R")

if (!file.exists(ui_file)) stop("[ERROR] UIファイルが見つかりません: ", ui_file)
if (!file.exists(server_file)) stop("[ERROR] Serverファイルが見つかりません: ", server_file)

# ---- UI / Server ロード ----
source(ui_file, encoding = "UTF-8")
source(server_file, encoding = "UTF-8")
cat("[INFO] Shiny 構成ファイル読み込み完了\n")

# ---- debug_functions.R 読み込み ----
debug_func_file <- file.path(project_root, "R/debug_functions.R")
if (file.exists(debug_func_file)) {
  source(debug_func_file, encoding = "UTF-8")
  cat("[INFO] debug_functions.R 読み込み完了\n")
} else {
  cat("[WARN] debug_functions.R は存在しません（スキップ）\n")
}

# ---- DebugTool7 起動 ----
cat("[INFO] DebugTool7 Shiny アプリを起動します...\n")
shiny::runApp(list(ui = ui, server = server), launch.browser = TRUE)
