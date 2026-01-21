# ===============================================================
# check_all_Rscripts.R
# Rスクリプト一括構文検査・品質検証スクリプト（DebugTool7汎用）
# ===============================================================
# 実行方法：
# source("check_all_Rscripts.R", echo = TRUE)
# ===============================================================
# （旧）check_all_Rscripts.R → 統合済のため削除可能
# debugModuleShinyApp_fixed.R   ← Shiny統合済み版に変更
# ======== 初期設定 ========
library(lintr)
library(styler)
library(devtools)
library(tools)

target_dir <- "test_dir"  # 検査対象ディレクトリ
report_file <- file.path(target_dir, "Rscript_check_report.txt")

cat("\n=== Rスクリプト検証開始 ===\n")
cat("対象ディレクトリ:", normalizePath(target_dir), "\n")

# ===============================================================
# 1. Rファイル一覧取得
# ===============================================================
files <- list.files(target_dir, pattern = "\\.R$", full.names = TRUE, recursive = TRUE)
if (length(files) == 0) {
  stop("検査対象の .R ファイルが存在しません。")
}

cat("検査対象ファイル数:", length(files), "\n")

# ===============================================================
# 2. 構文チェック（parse）
# ===============================================================
cat("\n--- 構文チェック ---\n")

bad <- sapply(files, function(f) {
  tryCatch({
    parse(f)
    FALSE  # 正常構文
  }, error = function(e) {
    cat("構文エラー:", f, "\n  → ", e$message, "\n")
    TRUE
  })
})

syntax_errors <- files[bad]
cat("\n構文エラー検出数:", length(syntax_errors), "\n")

# ===============================================================
# 3. コーディング規約診断（lintr）
# ===============================================================
cat("\n--- lintr 検証 ---\n")
lintr_results <- list()

for (f in files[!bad]) {
  cat("lintr:", basename(f), "\n")
  result <- tryCatch({
    lintr::lint(f)
  }, error = function(e) {
    paste("lintr実行中エラー:", e$message)
  })
  lintr_results[[f]] <- result
}

# ===============================================================
# 4. 自動整形（styler）
# ===============================================================
cat("\n--- styler 自動整形 ---\n")
for (f in files[!bad]) {
  tryCatch({
    styler::style_file(f)
    cat("整形完了:", basename(f), "\n")
  }, error = function(e) {
    cat("整形エラー:", f, "→", e$message, "\n")
  })
}

# ===============================================================
# 5. devtools 検証（check, test）
# ===============================================================
cat("\n--- devtools 検証 ---\n")
dev_check <- tryCatch({
  devtools::check(path = target_dir, quiet = TRUE)
  "成功"
}, error = function(e) paste("エラー:", e$message))

dev_test <- tryCatch({
  devtools::test(path = target_dir)
  "成功"
}, error = function(e) paste("エラー:", e$message))

# ===============================================================
# 6. レポート出力
# ===============================================================
cat("\n--- 検査レポート出力 ---\n")
con <- file(report_file, encoding = "UTF-8", open = "wt")

writeLines(c(
  "===============================================",
  "Rスクリプト検査レポート",
  format(Sys.time(), "%Y-%m-%d %H:%M:%S"),
  "===============================================",
  "\n■ 構文エラー一覧:",
  if (length(syntax_errors) == 0) "なし" else paste(syntax_errors, collapse = "\n"),
  "\n\n■ lintr 結果:",
  paste(sapply(names(lintr_results), function(f) {
    paste0(basename(f), ": ", length(lintr_results[[f]]), "件")
  }), collapse = "\n"),
  "\n\n■ devtools 検証:",
  paste0("check: ", dev_check),
  paste0("test : ", dev_test)
), con)

close(con)

cat("✅ 検査レポートを出力しました:", report_file, "\n")
cat("\n=== 検査完了 ===\n")