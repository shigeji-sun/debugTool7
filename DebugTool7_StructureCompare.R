
# ================================================================
# DebugTool7_StructureCompare.R
# ================================================================
# 【目的】
#   現在のディレクトリ構成をスキャンし、
#   「設計仕様（ConfigurationMap）」との差異を自動診断する。
# ================================================================

cat("=== DebugTool7 構成比較ツール ===\n\n")

# ------------------------------------------------
# ① 現在の構造を取得
# ------------------------------------------------
actual_files <- list.files(".", recursive = TRUE, all.files = TRUE)
actual_files <- actual_files[!grepl("^\\.", actual_files)]  # .git など除外

# ------------------------------------------------
# ② 理想構造を ConfigurationMap.R から抽出
# ------------------------------------------------
if (!file.exists("DebugTool7_ConfigurationMap.R")) {
  stop("Error: DebugTool7_ConfigurationMap.R が存在しません。")
}

map_lines <- readLines("DebugTool7_ConfigurationMap.R", encoding = "UTF-8")
expected_files <- gsub("^.*├─\\s*", "", grep("├─", map_lines, value = TRUE))
expected_files <- expected_files[!expected_files %in% c("", NA)]

# ------------------------------------------------
# ③ 差分比較
# ------------------------------------------------
missing_files <- setdiff(expected_files, basename(actual_files))
extra_files   <- setdiff(basename(actual_files), expected_files)
common_files  <- intersect(basename(actual_files), expected_files)

# ------------------------------------------------
# ④ 結果出力
# ------------------------------------------------
cat("✅ 比較対象: ConfigurationMap.R × 現在の構造\n")
cat("------------------------------------------------------------\n")

if (length(missing_files) > 0) {
  cat("⚠ 欠落ファイル（存在すべきだが見つからない）:\n")
  cat(paste0(" - ", missing_files, collapse = "\n"), "\n\n")
} else {
  cat("✅ 欠落ファイルなし。\n\n")
}

if (length(extra_files) > 0) {
  cat("⚠ 余分なファイル（ConfigurationMap に未登録）:\n")
  cat(paste0(" - ", extra_files, collapse = "\n"), "\n\n")
} else {
  cat("✅ 余分なファイルなし。\n\n")
}

cat("📁 一致確認済み（設計通りのファイル）:\n")
cat(paste0(" - ", common_files, collapse = "\n"), "\n")
cat("------------------------------------------------------------\n")

# ------------------------------------------------
# ⑤ ログ保存
# ------------------------------------------------
timestamp <- format(Sys.time(), "%Y%m%d_%H%M%S")
logfile <- paste0("StructureCompare_Report_", timestamp, ".txt")

sink(logfile, append = FALSE)
cat("=== DebugTool7 構成比較レポート ===\n")
cat("実行日時:", format(Sys.time(), "%Y-%m-%d %H:%M:%S"), "\n\n")
cat("欠落ファイル:\n", paste(missing_files, collapse = "\n"), "\n\n")
cat("余分なファイル:\n", paste(extra_files, collapse = "\n"), "\n\n")
cat("一致ファイル:\n", paste(common_files, collapse = "\n"), "\n")
sink()

cat("\n📄 レポートを保存しました:", logfile, "\n")
cat("=== 比較完了 ===\n")

writeLines(compare_code, "DebugTool7_StructureCompare.R", useBytes = TRUE)
cat("✅ DebugTool7_StructureCompare.R を生成しました。\n")
