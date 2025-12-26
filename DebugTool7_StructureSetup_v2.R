#C:/Users/user/Desktop/test7/debugTool7/DebugTool7_StructureSetup_v2.R
#【スクリプト本体】
# ============================================================
# DebugTool7_StructureSetup_v2.R
# プロジェクト構成チェック & Shiny起動確認スクリプト（UTF-8対応）
# ============================================================

cat("========== DebugTool7 Structure Setup 開始 ==========\n")
cat("作業ディレクトリ:", getwd(), "\n")
cat("実行日時:", as.character(Sys.time()), "\n\n")

# ------------------------------------------------------------
# 1. ログ設定
# ------------------------------------------------------------
log_path <- file.path(getwd(), "structure_check_log.txt")
sink(log_path, append = FALSE, split = TRUE)
cat("========== DebugTool7 Structure Check Log ==========\n")
cat("ログ作成日時:", as.character(Sys.time()), "\n\n")

# ------------------------------------------------------------
# 2. 必須ディレクトリ・ファイル構成チェック
# ------------------------------------------------------------
required_dirs <- c("R", "modules", "tests/test-data")
required_files <- c(
  "app.R",
  "R/load_data.R",
  "modules/fileInput_module.R",
  "modules/plot_module.R",
  "modules/oscillator_module.R",
  "modules/debug_module.R"
)

cat("[ディレクトリ構成チェック]\n")
for (d in required_dirs) {
  if (dir.exists(d)) {
    cat("✔ OK :", d, "\n")
  } else {
    cat("✖ 欠落 :", d, "\n")
  }
}

cat("\n[ファイル構成チェック]\n")
for (f in required_files) {
  if (file.exists(f)) {
    cat("✔ OK :", f, "\n")
  } else {
    cat("✖ 欠落 :", f, "\n")
  }
}

# ------------------------------------------------------------
# 3. 文字コード確認（UTF-8整合性）
# ------------------------------------------------------------
cat("\n[文字コード確認]\n")
r_files <- list.files(pattern = "\\.R$", recursive = TRUE)
non_utf <- c()

for (f in r_files) {
  enc <- tryCatch(file.info(f)$Encoding, error = function(e) NA)
  # 実際の中身を確認
  txt <- tryCatch(readLines(f, warn = FALSE), error = function(e) NULL)
  if (!is.null(txt)) {
    if (any(!utf8ToInt(paste(txt, collapse = "")) %in% c(9:10, 13, 32:126, 160:55295, 57344:1114111))) {
      non_utf <- c(non_utf, f)
    }
  }
}
if (length(non_utf) == 0) {
  cat("✔ 全ファイル UTF-8 として正常\n")
} else {
  cat("✖ 非UTF-8ファイルあり:\n", paste(non_utf, collapse = "\n  "), "\n")
}

# ------------------------------------------------------------
# 4. 必須パッケージ確認
# ------------------------------------------------------------
cat("\n[依存パッケージ確認]\n")
required_pkgs <- c("shiny", "plotly", "dplyr", "lubridate", "TTR")

for (p in required_pkgs) {
  if (requireNamespace(p, quietly = TRUE)) {
    cat("✔ OK :", p, "\n")
  } else {
    cat("✖ 未インストール :", p, " → install.packages('", p, "')\n", sep = "")
  }
}

# ------------------------------------------------------------
# 5. Shiny アプリ起動確認
# ------------------------------------------------------------
cat("\n[Shiny 起動テスト]\n")

tryCatch({
  shiny_test <- shiny::shinyAppDir(".")
  cat("✔ app.R 読み込み成功\n")
  cat("UI / server 構造確認中...\n")
  if (!is.null(shiny_test$ui) && !is.null(shiny_test$server)) {
    cat("✔ UI と Server が定義されています\n")
  } else {
    cat("✖ app.R の構成に問題があります\n")
  }
}, error = function(e) {
  cat("✖ Shiny 読み込みエラー:", e$message, "\n")
})

# ------------------------------------------------------------
# 6. 結果まとめ
# ------------------------------------------------------------
cat("\n========== 構成チェック完了 ==========\n")
sink()

cat("\n========== DebugTool7 Structure Setup 完了 ==========\n")
cat("ログ出力先:", log_path, "\n")
cat("Cleanup 後にこのチェックを実行し、\n問題がなければ shiny::runApp('app.R') を起動できます。\n")



# 【実行手順】
# 
# 1. Cleanup 実行後、RStudioを再起動
# 
# 2. DebugTool7_StructureSetup_v2.R を開く
# 
# 3. Console で以下を実行：
# 
# source("DebugTool7_StructureSetup_v2.R", encoding = "UTF-8")
# 
# 4. 結果は structure_check_log.txt に出力されます。
# 
# 
# 
# 【判定結果の見方】
# 
# ✔ OK … 正常（構成・依存関係・文字コード・Shiny構成すべて正しい）
# 
# ✖ 欠落 / ✖ エラー … 修正対象あり（フォルダ・ファイル名・エンコードなど要確認）
# 
# 
# 
# このスクリプトにより、
# DebugTool7 が 「確実に起動可能な状態であるか」 を一目で確認できます。
# Cleanup で環境を整えた後、この StructureSetup_v2 で構成を検証することで、
# 以降の Shiny 実行はほぼ確実に安定します。
