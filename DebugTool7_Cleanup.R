###############################################################
# DebugTool7_Cleanup.R
# =============================================================
# 【目的】
#   DebugTool7 の不要フォルダ（inst/shiny や inst_shiny_backup_*）
#   を安全にバックアップし、ディレクトリをクリーン化。
#
# 【動作概要】
#   1. 不要フォルダを検出
#   2. ZIPバックアップを自動作成
#   3. 削除結果をログ保存
#
# 【作業ディレクトリ】
#   C:/Users/user/Desktop/test7/debugTool7/
###############################################################

library(zip)

setwd("C:/Users/user/Desktop/test7/debugTool7")
cat("=== DebugTool7_Cleanup 開始 ===\n")

# 対象フォルダを検出
targets <- list.dirs(".", full.names = FALSE, recursive = FALSE)
targets <- targets[grepl("^inst_shiny_backup_|^inst/shiny$", targets)]

if (length(targets) == 0) {
  cat("✅ 不要フォルダは見つかりませんでした。\n")
  cat("=== クリーンアップ不要 ===\n")
  quit(save = "no")
}

# バックアップ作成
timestamp <- format(Sys.time(), "%Y%m%d_%H%M%S")
zip_name <- paste0("backup_removed_", timestamp, ".zip")
log_name <- "Cleanup_Report.txt"

cat("🧹 検出された不要フォルダ:\n", paste0(" - ", targets, collapse = "\n"), "\n\n")

zip::zip(zipfile = zip_name, files = targets, mode = "cherry-pick")
cat("🗜️ バックアップ作成:", zip_name, "\n")

# 削除処理
for (folder in targets) {
  unlink(folder, recursive = TRUE)
  cat("🗑️ 削除:", folder, "\n")
}

# ログ保存
sink(log_name, append = TRUE)
cat("=== DebugTool7_Cleanup ログ ===\n")
cat("実行日時:", timestamp, "\n")
cat("バックアップ:", zip_name, "\n")
cat("削除対象:\n", paste(targets, collapse = "\n"), "\n\n")
sink()

cat("\n=== クリーンアップ完了 ===\n")
cat("バックアップファイル:", zip_name, "\n")
cat("ログ:", log_name, "\n")
cat("現行構成は変更されていません。\n")
###############################################################
