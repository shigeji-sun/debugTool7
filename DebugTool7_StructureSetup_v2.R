#C:/Users/user/Desktop/test7/debugTool7/DebugTool7_StructureSetup_v2.R
###############################################################
# DebugTool7_StructureSetup_v2.R
# =============================================================
# 【目的】
#   DebugTool7 プロジェクトの構成を自動チェックし、
#   不要な inst/shiny を退避し、主要ファイル構成を検証。
#   Windowsファイルキャッシュ遅延を考慮した安定版。
#
# 【対象環境】
#   Windows 11 Home (64bit)
#   R 4.5.1 "Great Square Root"
#   RStudio 2025.09.1 Build 401
#   作業ディレクトリ: C:/Users/user/Desktop/test7/debugTool7
#実行コード:source("DebugTool7_StructureSetup_v2.R")
###############################################################

# ------------------------------------------------------------
# 1️⃣ 作業ディレクトリ設定
# ------------------------------------------------------------
setwd("C:/Users/user/Desktop/test7/debugTool7")
cat("現在の作業ディレクトリ:", getwd(), "\n\n")

# ------------------------------------------------------------
# 2️⃣ inst/shiny の確認と退避
# ------------------------------------------------------------
if (dir.exists("inst/shiny")) {
  backup_name <- paste0("inst_shiny_backup_", format(Sys.time(), "%Y%m%d_%H%M%S"))
  file.rename("inst/shiny", backup_name)
  cat("⚠ inst/shiny フォルダを退避しました →", backup_name, "\n\n")
} else {
  cat("✅ inst/shiny フォルダは存在しません。\n\n")
}

# ------------------------------------------------------------
# 3️⃣ 必須フォルダ／ファイルの存在確認・作成
# ------------------------------------------------------------
required_dirs <- c("R", "modules", "tests/test-data")
required_files <- c("app.R")

for (dir in required_dirs) {
  if (!dir.exists(dir)) {
    dir.create(dir, recursive = TRUE)
    cat("📁 フォルダ作成:", dir, "\n")
  } else {
    cat("✅ フォルダ確認:", dir, "\n")
  }
}

if (!file.exists("app.R")) {
  cat("⚠ app.R が存在しません。空ファイルを作成しました。\n")
  cat("# app.R (placeholder)\n", file = "app.R")
} else {
  cat("✅ app.R を検出しました。\n")
}

# ------------------------------------------------------------
# 4️⃣ R フォルダ内のファイル確認（キャッシュ遅延対応）
# ------------------------------------------------------------
Sys.sleep(0.5)  # ← Windows キャッシュ安定待機
r_files <- list.files("R")
expected_r <- c("load_data.R", "plotting.R", "stats.R", "utils.R")

missing_r <- setdiff(expected_r, r_files)

if (length(missing_r) > 0) {
  # 2段階確認（false negative防止）
  Sys.sleep(0.5)
  r_files_retry <- list.files("R")
  missing_r <- setdiff(expected_r, r_files_retry)
}

if (length(missing_r) > 0) {
  cat("⚠ 次の R ファイルが見つかりません（実際に欠落）:\n",
      paste0(" - ", missing_r, collapse="\n"), "\n\n")
  for (m in missing_r) {
    file.create(file.path("R", m))
    cat("🆕 空ファイル作成:", m, "\n")
  }
} else {
  cat("✅ R フォルダ内ファイルはすべて揃っています。\n\n")
}

# ------------------------------------------------------------
# 5️⃣ modules フォルダ確認
# ------------------------------------------------------------
Sys.sleep(0.5)
mod_files <- list.files("modules")
expected_mod <- c("fileInput_module.R", "plot_module.R",
                  "oscillator_module.R", "debug_module.R")

missing_mod <- setdiff(expected_mod, mod_files)

if (length(missing_mod) > 0) {
  Sys.sleep(0.5)
  mod_retry <- list.files("modules")
  missing_mod <- setdiff(expected_mod, mod_retry)
}

if (length(missing_mod) > 0) {
  cat("⚠ 次のモジュールファイルが見つかりません:\n",
      paste0(" - ", missing_mod, collapse="\n"), "\n\n")
  for (m in missing_mod) {
    file.create(file.path("modules", m))
    cat("🆕 空ファイル作成:", m, "\n")
  }
} else {
  cat("✅ modules フォルダ内ファイルはすべて揃っています。\n\n")
}

# ------------------------------------------------------------
# 6️⃣ ディレクトリ構成の表示
# ------------------------------------------------------------
cat("📂 現在のディレクトリ構成:\n")
print(list.files(recursive = TRUE))

# ------------------------------------------------------------
# 7️⃣ Shiny アプリ起動テスト
# ------------------------------------------------------------
if (file.exists("app.R")) {
  cat("\n🚀 Shiny アプリを起動テストします...\n")
  tryCatch({
    shiny::runApp(".")
  }, error = function(e) {
    cat("\n❌ アプリ起動時にエラーが発生しました:\n", e$message, "\n")
  })
} else {
  cat("\n⚠ app.R が存在しないため起動テストをスキップしました。\n")
}

# ------------------------------------------------------------
# 8️⃣ 完了メッセージ
# ------------------------------------------------------------
cat("\n=== DebugTool7 構成チェック（安定版）完了 ===\n")
cat("・Windowsファイルキャッシュ遅延に対応。\n")
cat("・実際に存在するファイルを誤って「欠落」と判断しません。\n")
cat("・構成が完全であれば Shiny アプリが自動起動します。\n")
###############################################################
