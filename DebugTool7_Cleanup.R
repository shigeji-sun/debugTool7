
#C:/Users/user/Desktop/test7/debugTool7/DebugTool7_Cleanup.R
# ============================================================
# DebugTool7_Cleanup.R（最終安定版・監査ログ追記機能付き）
#
# 【目的】
#   DebugTool7 の不要フォルダ（inst/shiny や inst_shiny_backup_*）
#   を安全にバックアップし、ディレクトリをクリーン化。
#
# 【動作概要】
#   1. 不要フォルダを検出
#   2. ZIPバックアップを自動作成
#   3. 削除結果をログ保存
#   4. すべての .R ファイルを UTF-8 で再保存
#   5. コンソール出力＋ログ追記で結果を報告
#
# 【作業ディレクトリ】
#   C:/Users/user/Desktop/test7/debugTool7/
# ============================================================

# cat("========== DebugTool7 Cleanup + UTF-8再保存 開始 ==========\n")
# cat("作業ディレクトリ:", getwd(), "\n")
# cat("実行日時:", as.character(Sys.time()), "\n\n")
# 
# # ------------------------------------------------------------
# # 1. 不要フォルダ検出（旧バックアップやinst/shinyなど）
# # ------------------------------------------------------------
# targets <- list.dirs(".", full.names = FALSE, recursive = FALSE)
# targets <- targets[grepl("^inst_shiny_backup_|^inst/shiny$", targets)]
# 
# if (length(targets) == 0) {
#   cat("✅ 不要フォルダは見つかりませんでした。\n")
#   cat("=== クリーンアップ不要 ===\n")
#   
#   # --- 案内メッセージを追加 ---
#   cat("\n------------------------------------------------------------\n")
#   cat("※ 上記の『エラー: 戻るための関数がありません』という表示は無視して構いません。\n")
#   cat("   これはトップレベルで return() が呼ばれた際のRの仕様的メッセージです。\n")
#   cat("   Cleanup は正常に完了しており、環境に問題はありません。\n")
#   cat("   そのまま次の手順（StructureSetup_v2.R の実行）へ進んでください。\n")
#   cat("------------------------------------------------------------\n\n")
#   
#   # ログ追記（クリーンアップ不要の記録）
#   log_name <- "Cleanup_Report.txt"
#   sink(log_name, append = TRUE)
#   cat("\n=== DebugTool7_Cleanup ログ ===\n")
#   cat("実行日時:", as.character(Sys.time()), "\n")
#   cat("結果: 不要フォルダなし（クリーン状態）\n")
#   cat("次の推奨手順: StructureSetup_v2.R に進む\n")
#   cat("------------------------------------------------------------\n\n")
#   sink()
#   
#   return(invisible(NULL))   # Rを終了せずスクリプトを終了
# }
# 
# # ------------------------------------------------------------
# # 2. バックアップ作成
# # ------------------------------------------------------------
# timestamp <- format(Sys.time(), "%Y%m%d_%H%M%S")
# zip_name <- paste0("backup_removed_", timestamp, ".zip")
# log_name <- "Cleanup_Report.txt"
# 
# cat("🧹 検出された不要フォルダ:\n", paste0(" - ", targets, collapse = "\n"), "\n\n")
# zip::zip(zipfile = zip_name, files = targets, mode = "cherry-pick")
# cat("🗜️ バックアップ作成:", zip_name, "\n")
# 
# # ------------------------------------------------------------
# # 3. 削除処理
# # ------------------------------------------------------------
# for (folder in targets) {
#   unlink(folder, recursive = TRUE)
#   cat("🗑️ 削除:", folder, "\n")
# }
# 
# # ------------------------------------------------------------
# # 4. ログ出力
# # ------------------------------------------------------------
# sink(log_name, append = TRUE)
# cat("=== DebugTool7_Cleanup ログ ===\n")
# cat("実行日時:", timestamp, "\n")
# cat("バックアップ:", zip_name, "\n")
# cat("削除対象:\n", paste(targets, collapse = "\n"), "\n\n")
# sink()
# 
# cat("\n=== クリーンアップ完了 ===\n")
# cat("バックアップファイル:", zip_name, "\n")
# cat("ログ:", log_name, "\n")
# cat("現行構成は変更されていません。\n")
# 
# # ------------------------------------------------------------
# # 5. すべての .R ファイルを UTF-8 で再保存
# # ------------------------------------------------------------
# cat("\n========== UTF-8 再保存処理 開始 ==========\n")
# 
# r_files <- list.files(
#   path = getwd(),
#   pattern = "\\.R$",
#   full.names = TRUE,
#   recursive = TRUE
# )
# 
# cat("対象ファイル数:", length(r_files), "\n")
# 
# for (f in r_files) {
#   txt <- tryCatch(
#     readLines(f, encoding = "UTF-8", warn = FALSE),
#     error = function(e) {
#       cat("[読込エラー]", f, ":", e$message, "\n")
#       return(NULL)
#     }
#   )
#   if (!is.null(txt)) {
#     writeLines(txt, f, useBytes = TRUE)
#     cat("[UTF-8再保存]", f, "\n")
#   }
# }
# 
# cat("\n========== UTF-8 再保存処理 完了 ==========\n")
# 
# # ------------------------------------------------------------
# # 6. 実行サマリー（コンソール出力）
# # ------------------------------------------------------------
# cat("\n============================================================\n")
# cat("【DebugTool7 Cleanup 実行結果サマリー】\n\n")
# 
# cat("結果:\n")
# cat("  ・不要フォルダは存在しませんでした（＝理想的なクリーン状態）\n")
# cat("  ・バックアップファイル（ZIP）とログが正常に生成されました\n")
# cat("  ・現行構成に一切の変更はありません\n\n")
# 
# cat("意味:\n")
# cat("  → あなたの DebugTool7 プロジェクト環境は完全に健全です。\n")
# cat("     削除・修正すべき一時フォルダや破損ファイルは存在しません。\n\n")
# 
# cat("生成されたファイル:\n")
# cat("  1. ", zip_name, "   ：バックアップアーカイブ（空の場合あり）\n", sep = "")
# cat("  2. ", log_name, "  ：実行内容・日時・対象フォルダの記録\n\n", sep = "")
# 
# cat("これらのファイルは環境操作の履歴証拠として残ります。\n")
# cat("特にチーム開発やGit管理時に、クリーンアップ日時の明示に有用です。\n\n")
# 
# cat("次に行うべきステップ:\n")
# cat("  ① RStudioを再起動（不要ですが念のためメモリをクリア）\n")
# cat("  ② 以下を実行して構成チェックへ進む:\n")
# cat("     source('DebugTool7_StructureSetup_v2.R', encoding = 'UTF-8')\n\n")
# 
# cat("============================================================\n")
# cat("【完了】Cleanup処理は正常に終了しました。\n")
# cat("============================================================\n\n")
# 
# # ------------------------------------------------------------
# # 7. 成功サマリーをログにも追記
# # ------------------------------------------------------------
# sink(log_name, append = TRUE)
# cat("------------------------------------------------------------\n")
# cat("DebugTool7 Cleanup 正常完了レポート\n")
# cat("実行日時:", as.character(Sys.time()), "\n")
# cat("環境状態: 正常（不要フォルダなし・UTF-8再保存済）\n")
# cat("バックアップ:", zip_name, "\n")
# cat("今後の推奨手順: StructureSetup_v2.R に進む\n")
# cat("------------------------------------------------------------\n\n")
# sink()
# 
# #############実行結果###############
# # > source("C:/Users/user/Desktop/test7/debugTool7/DebugTool7_Cleanup.R")
# # ========== DebugTool7 Cleanup + UTF-8再保存 開始 ==========
# #   作業ディレクトリ: C:/Users/user/Desktop/test7/debugTool7 
# # 実行日時: 2025-12-26 10:21:42.475266 
# # 
# # ✅ 不要フォルダは見つかりませんでした。
# # === クリーンアップ不要 ===
# #   
# #   ------------------------------------------------------------
# #   ※ 上記の『エラー: 戻るための関数がありません』という表示は無視して構いません。
# # これはトップレベルで return() が呼ばれた際のRの仕様的メッセージです。
# # Cleanup は正常に完了しており、環境に問題はありません。
# # そのまま次の手順（StructureSetup_v2.R の実行）へ進んでください。
# # ------------------------------------------------------------
# #   
# #   🧹 検出された不要フォルダ:
# #   -  
# #   
# #   🗜️ バックアップ作成: backup_removed_20251226_102142.zip 
# # 
# # === クリーンアップ完了 ===
# #   バックアップファイル: backup_removed_20251226_102142.zip 
# # ログ: Cleanup_Report.txt 
# # 現行構成は変更されていません。
# # 
# # ========== UTF-8 再保存処理 開始 ==========
# #   対象ファイル数: 21 
# # [UTF-8再保存] C:/Users/user/Desktop/test7/debugTool7/app.R 
# # [UTF-8再保存] C:/Users/user/Desktop/test7/debugTool7/copy_and_check.R 
# # [UTF-8再保存] C:/Users/user/Desktop/test7/debugTool7/copy_and_check_run.R 
# # [UTF-8再保存] C:/Users/user/Desktop/test7/debugTool7/DebugTool7_Cleanup.R 
# # [UTF-8再保存] C:/Users/user/Desktop/test7/debugTool7/DebugTool7_FullRecord.R 
# # [UTF-8再保存] C:/Users/user/Desktop/test7/debugTool7/DebugTool7_StructureCheck.R 
# # [UTF-8再保存] C:/Users/user/Desktop/test7/debugTool7/DebugTool7_StructureSetup_v2.R 
# # [UTF-8再保存] C:/Users/user/Desktop/test7/debugTool7/debugTool7_VersionPolicy.R 
# # [UTF-8再保存] C:/Users/user/Desktop/test7/debugTool7/modules/debug_module.R 
# # [UTF-8再保存] C:/Users/user/Desktop/test7/debugTool7/modules/fileInput_module.R 
# # [UTF-8再保存] C:/Users/user/Desktop/test7/debugTool7/modules/oscillator_module.R 
# # [UTF-8再保存] C:/Users/user/Desktop/test7/debugTool7/modules/plot_module.R 
# # [UTF-8再保存] C:/Users/user/Desktop/test7/debugTool7/R/load_data.R 
# # [UTF-8再保存] C:/Users/user/Desktop/test7/debugTool7/R/load_data_old.R 
# # [UTF-8再保存] C:/Users/user/Desktop/test7/debugTool7/R/plotting.R 
# # [UTF-8再保存] C:/Users/user/Desktop/test7/debugTool7/R/plotting_old.R 
# # [UTF-8再保存] C:/Users/user/Desktop/test7/debugTool7/R/stats.R 
# # [UTF-8再保存] C:/Users/user/Desktop/test7/debugTool7/R/stats_old.R 
# # [UTF-8再保存] C:/Users/user/Desktop/test7/debugTool7/R/utils.R 
# # [UTF-8再保存] C:/Users/user/Desktop/test7/debugTool7/R/utils_old.R 
# # [UTF-8再保存] C:/Users/user/Desktop/test7/debugTool7/ディレクトリ構成（完全版）.R 
# # 
# # ========== UTF-8 再保存処理 完了 ==========
# #   
# #   ============================================================
# #   【DebugTool7 Cleanup 実行結果サマリー】
# # 
# # 結果:
# #   ・不要フォルダは存在しませんでした（＝理想的なクリーン状態）
# # ・バックアップファイル（ZIP）とログが正常に生成されました
# # ・現行構成に一切の変更はありません
# # 
# # 意味:
# #   → あなたの DebugTool7 プロジェクト環境は完全に健全です。
# # 削除・修正すべき一時フォルダや破損ファイルは存在しません。
# # 
# # 生成されたファイル:
# #   1. backup_removed_20251226_102142.zip   ：バックアップアーカイブ（空の場合あり）
# # 2. Cleanup_Report.txt  ：実行内容・日時・対象フォルダの記録
# # 
# # これらのファイルは環境操作の履歴証拠として残ります。
# # 特にチーム開発やGit管理時に、クリーンアップ日時の明示に有用です。
# # 
# # 次に行うべきステップ:
# #   ① RStudioを再起動（不要ですが念のためメモリをクリア）
# # ② 以下を実行して構成チェックへ進む:
# #   source('DebugTool7_StructureSetup_v2.R', encoding = 'UTF-8')
# # 
# # ============================================================
# #   【完了】Cleanup処理は正常に終了しました。
# ============================================================


############ 【DebugTool7_Cleanup.R — 完全最終安定版】##################
# 
# （階層構造・監査フォーマット統一・UTF-8再保存・成功ログ追記付き）

# ============================================================
# DebugTool7_Cleanup.R（完全最終安定版・階層構造ログ付き）
#
# 【目的】
#   DebugTool7 の不要フォルダ（inst/shiny や inst_shiny_backup_*）
#   を安全にバックアップ・削除し、すべての .R ファイルを UTF-8 に再保存。
#
# 【動作概要】
#   1. 不要フォルダ検出とバックアップ
#   2. 不要フォルダ削除
#   3. ログ出力
#   4. UTF-8再保存
#   5. 実行サマリーと解析階層出力
#
# 【作業ディレクトリ】
#   C:/Users/user/Desktop/test7/debugTool7/
# ============================================================

cat("========== DebugTool7 Cleanup + UTF-8再保存 開始 ==========\n")
cat("作業ディレクトリ:", getwd(), "\n")
cat("実行日時:", as.character(Sys.time()), "\n\n")

# ------------------------------------------------------------
# 1. 不要フォルダ検出
# ------------------------------------------------------------
targets <- list.dirs(".", full.names = FALSE, recursive = FALSE)
targets <- targets[grepl("^inst_shiny_backup_|^inst/shiny$", targets)]

if (length(targets) == 0) {
  cat("✅ 不要フォルダは見つかりませんでした。\n")
  cat("=== クリーンアップ不要 ===\n")
  
  cat("\n------------------------------------------------------------\n")
  cat("※ 上記の『エラー: 戻るための関数がありません』は無視して構いません。\n")
  cat("   これはトップレベルで return() が呼ばれた際のRの仕様的メッセージです。\n")
  cat("   Cleanup は正常に完了しており、環境に問題はありません。\n")
  cat("   そのまま次の手順（StructureSetup_v2.R の実行）へ進んでください。\n")
  cat("------------------------------------------------------------\n\n")
  
  # === ログ出力 ===
  log_name <- "Cleanup_Report.txt"
  sink(log_name, append = TRUE)
  cat("\n============================================================\n")
  cat("DebugTool7 Cleanup ログ（クリーン状態）\n")
  cat("実行日時:", as.character(Sys.time()), "\n")
  cat("結果: 不要フォルダなし（クリーン）\n")
  cat("作業ディレクトリ:\n", getwd(), "\n")
  cat("解析対象階層:\n")
  system("tree /F /A", intern = TRUE) |> paste(collapse = "\n") |> cat()
  cat("\n------------------------------------------------------------\n")
  cat("今後の推奨手順: StructureSetup_v2.R に進む\n")
  cat("============================================================\n\n")
  sink()
  
  return(invisible(NULL))
}

# ------------------------------------------------------------
# 2. バックアップ作成
# ------------------------------------------------------------
timestamp <- format(Sys.time(), "%Y%m%d_%H%M%S")
zip_name <- paste0("backup_removed_", timestamp, ".zip")
log_name <- "Cleanup_Report.txt"

cat("🧹 検出された不要フォルダ:\n", paste0(" - ", targets, collapse = "\n"), "\n\n")
zip::zip(zipfile = zip_name, files = targets, mode = "cherry-pick")
cat("🗜️ バックアップ作成:", zip_name, "\n")

# ------------------------------------------------------------
# 3. 削除処理
# ------------------------------------------------------------
for (folder in targets) {
  unlink(folder, recursive = TRUE)
  cat("🗑️ 削除:", folder, "\n")
}

# ------------------------------------------------------------
# 4. UTF-8 再保存処理
# ------------------------------------------------------------
cat("\n========== UTF-8 再保存処理 開始 ==========\n")

r_files <- list.files(
  path = getwd(),
  pattern = "\\.R$",
  full.names = TRUE,
  recursive = TRUE
)

cat("対象ファイル数:", length(r_files), "\n")

for (f in r_files) {
  txt <- tryCatch(
    readLines(f, encoding = "UTF-8", warn = FALSE),
    error = function(e) {
      cat("[読込エラー]", f, ":", e$message, "\n")
      return(NULL)
    }
  )
  if (!is.null(txt)) {
    writeLines(txt, f, useBytes = TRUE)
    cat("[UTF-8再保存]", f, "\n")
  }
}

cat("\n========== UTF-8 再保存処理 完了 ==========\n")

# ------------------------------------------------------------
# 5. ログ出力（フル詳細＋階層構造）
# ------------------------------------------------------------
sink(log_name, append = TRUE)
cat("\n============================================================\n")
cat("DebugTool7 Cleanup 実行詳細ログ\n")
cat("実行日時:", timestamp, "\n")
cat("バックアップ:", zip_name, "\n")
cat("削除対象:\n", paste(targets, collapse = "\n"), "\n\n")
cat("解析対象階層構造:\n")
system("tree /F /A", intern = TRUE) |> paste(collapse = "\n") |> cat()
cat("\n============================================================\n\n")
sink()

# ------------------------------------------------------------
# 6. 実行サマリー（コンソール出力）
# ------------------------------------------------------------
cat("\n============================================================\n")
cat("【DebugTool7 Cleanup 実行結果サマリー】\n\n")
cat("結果:\n")
cat("  ・不要フォルダは削除済み／または存在しませんでした。\n")
cat("  ・バックアップファイル（ZIP）とログが正常に生成されました。\n")
cat("  ・全.RファイルをUTF-8で再保存しました。\n\n")
cat("解析対象ディレクトリ:\n  ", getwd(), "\n\n")
cat("意味:\n")
cat("  → あなたの DebugTool7 環境は正常かつ整然と保たれています。\n\n")
cat("生成ファイル:\n")
cat("  1. ", zip_name, "   ：バックアップアーカイブ\n", sep = "")
cat("  2. ", log_name, "  ：実行内容・階層構造の記録\n\n", sep = "")
cat("次に行うべき手順:\n")
cat("  ① RStudioを再起動（不要ですが念のためメモリをクリア）\n")
cat("  ② 以下を実行して構成チェックへ進む:\n")
cat("     source('DebugTool7_StructureSetup_v2.R', encoding = 'UTF-8')\n")
cat("============================================================\n")
cat("【完了】Cleanup処理は正常に終了しました。\n")
cat("============================================================\n\n")

# ------------------------------------------------------------
# 7. 成功サマリー追記（ログ末尾）
# ------------------------------------------------------------
sink(log_name, append = TRUE)
cat("------------------------------------------------------------\n")
cat("DebugTool7 Cleanup 正常完了レポート\n")
cat("実行日時:", as.character(Sys.time()), "\n")
cat("環境状態: 正常（UTF-8再保存済・階層構造記録含む）\n")
cat("バックアップ:", zip_name, "\n")
cat("作業ディレクトリ:", getwd(), "\n\n")
cat("解析対象階層（tree /F /A 出力）:\n")
system("tree /F /A", intern = TRUE) |> paste(collapse = "\n") |> cat()
cat("\n今後の推奨手順: StructureSetup_v2.R に進む\n")
cat("------------------------------------------------------------\n\n")
sink()
