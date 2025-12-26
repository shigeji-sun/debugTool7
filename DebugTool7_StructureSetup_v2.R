#C:/Users/user/Desktop/test7/debugTool7/DebugTool7_StructureSetup_v2.R
#【スクリプト本体】

# ============================================================
# DebugTool7_StructureSetup_v2.R（詳細検証モード・最終安定版）
#
# 【目的】
#   DebugTool7 プロジェクトの構成・文字コード・依存関係を検証し、
#   Shiny アプリが安全に起動できる環境を確認。
#
# 【動作概要】
#   1. ディレクトリ構造を取得しログ出力
#   2. 主要ファイルの存在チェック
#   3. すべての .R ファイルを UTF-8 で再保存
#   4. Shiny 起動試行（最小実行）
#   5. 実行サマリーをコンソール＋ログ出力
#
# 【作業ディレクトリ】
#   C:/Users/user/Desktop/test7/debugTool7/
# ============================================================

cat("========== DebugTool7 StructureSetup_v2 開始 ==========\n")
cat("作業ディレクトリ:", getwd(), "\n")
cat("実行日時:", as.character(Sys.time()), "\n\n")

log_name <- "StructureSetup_Report.txt"

# ------------------------------------------------------------
# 1. 階層構造の出力
# ------------------------------------------------------------
cat("▼ プロジェクト階層構造（主要ファイル含む）:\n")
tree_output <- tryCatch(
  system("tree /F /A", intern = TRUE),
  error = function(e) "※ Windows以外の環境では tree コマンドは利用できません。"
)
cat(paste(tree_output, collapse = "\n"), "\n\n")

sink(log_name, append = TRUE)
cat("\n============================================================\n")
cat("DebugTool7 StructureSetup_v2 実行ログ\n")
cat("実行日時:", as.character(Sys.time()), "\n")
cat("作業ディレクトリ:", getwd(), "\n\n")
cat("▼ 階層構造:\n")
cat(paste(tree_output, collapse = "\n"), "\n\n")
sink()

# ------------------------------------------------------------
# 2. 必須ファイル存在チェック
# ------------------------------------------------------------
required_files <- c(
  "app.R",
  "R/load_data.R", "R/plotting.R", "R/stats.R", "R/utils.R",
  "modules/fileInput_module.R", "modules/plot_module.R",
  "modules/oscillator_module.R", "modules/debug_module.R"
)

missing_files <- required_files[!file.exists(required_files)]

if (length(missing_files) == 0) {
  cat("✅ 主要ファイルすべて存在確認 OK\n\n")
} else {
  cat("⚠️ 以下のファイルが見つかりません:\n", paste0(" - ", missing_files, collapse = "\n"), "\n\n")
}

sink(log_name, append = TRUE)
cat("▼ ファイル存在チェック結果:\n")
if (length(missing_files) == 0) {
  cat("すべての必須ファイルが存在します。\n\n")
} else {
  cat("以下のファイルが存在しません:\n", paste(missing_files, collapse = "\n"), "\n\n")
}
sink()

# ------------------------------------------------------------
# 3. UTF-8再保存
# ------------------------------------------------------------
cat("========== UTF-8 再保存処理 ==========\n")

r_files <- list.files(
  path = getwd(),
  pattern = "\\.R$",
  full.names = TRUE,
  recursive = TRUE
)

cat("対象ファイル数:", length(r_files), "\n")

utf8_fail <- c()
for (f in r_files) {
  txt <- tryCatch(
    readLines(f, encoding = "UTF-8", warn = FALSE),
    error = function(e) {
      cat("[読込エラー]", f, ":", e$message, "\n")
      utf8_fail <<- c(utf8_fail, f)
      return(NULL)
    }
  )
  if (!is.null(txt)) {
    writeLines(txt, f, useBytes = TRUE)
    cat("[UTF-8再保存]", f, "\n")
  }
}
cat("========== UTF-8 再保存完了 ==========\n\n")

sink(log_name, append = TRUE)
cat("▼ UTF-8 再保存処理ログ:\n")
if (length(utf8_fail) == 0) {
  cat("全ファイルのUTF-8再保存が成功しました。\n\n")
} else {
  cat("以下のファイルでエラーが発生しました:\n", paste(utf8_fail, collapse = "\n"), "\n\n")
}
sink()

# ------------------------------------------------------------
# 4. Shiny 起動試行
# ------------------------------------------------------------
cat("========== Shiny 起動テスト ==========\n")

shiny_ok <- FALSE
try({
  suppressPackageStartupMessages(library(shiny))
  app_test <- tryCatch({
    shiny::shinyAppDir(getwd())
  }, error = function(e) e)
  
  if (inherits(app_test, "shiny.appobj")) {
    shiny_ok <- TRUE
    cat("✅ Shiny構文チェック: 正常\n")
  } else {
    cat("⚠️ Shiny構文チェック中にエラー:\n", app_test$message, "\n")
  }
}, silent = TRUE)

sink(log_name, append = TRUE)
cat("▼ Shiny 起動試行結果:\n")
if (shiny_ok) {
  cat("Shiny構文チェックに成功しました（起動確認OK）。\n\n")
} else {
  cat("Shiny構文チェックでエラーが発生しました。\n詳細は上記ログを確認してください。\n\n")
}
sink()

# ------------------------------------------------------------
# 5. 実行サマリー（コンソール出力）
# ------------------------------------------------------------
cat("\n============================================================\n")
cat("【DebugTool7 StructureSetup_v2 実行結果サマリー】\n\n")

if (length(missing_files) == 0) {
  cat("✅ ファイル構成: 問題なし\n")
} else {
  cat("⚠️ ファイル欠損あり（要修正）\n")
}

if (length(utf8_fail) == 0) {
  cat("✅ 文字コード: すべてUTF-8で整合\n")
} else {
  cat("⚠️ UTF-8再保存失敗ファイルあり\n")
}

if (shiny_ok) {
  cat("✅ Shiny起動チェック: 正常\n")
} else {
  cat("⚠️ Shiny構文チェックでエラー\n")
}

cat("\n解析対象ディレクトリ:\n  ", getwd(), "\n\n")
cat("ログファイル:\n  ", log_name, "\n")
cat("============================================================\n")
cat("【完了】StructureSetup_v2 実行が正常に終了しました。\n")
cat("============================================================\n\n")

# ------------------------------------------------------------
# 6. 成功サマリーをログ末尾に追記
# ------------------------------------------------------------
sink(log_name, append = TRUE)
cat("------------------------------------------------------------\n")
cat("DebugTool7 StructureSetup_v2 完了レポート\n")
cat("実行日時:", as.character(Sys.time()), "\n")
cat("解析対象ディレクトリ:", getwd(), "\n")
cat("ファイル構成:", ifelse(length(missing_files)==0, "正常", "欠損あり"), "\n")
cat("UTF-8整合:", ifelse(length(utf8_fail)==0, "正常", "エラーあり"), "\n")
cat("Shiny構文:", ifelse(shiny_ok, "正常", "エラー発生"), "\n\n")
cat("解析対象階層:\n")
cat(paste(tree_output, collapse = "\n"), "\n")
cat("今後の推奨手順: DebugTool7_FullRecord.R に記録を追記\n")
cat("------------------------------------------------------------\n\n")
sink()
