#C:/Users/user/Desktop/test7/debugTool7/create_estimate_complete_v9_15_fix.R
# 実行：
# setwd("C:/Users/user/Desktop/test7/debugTool7/")
# source("create_estimate_complete_v9_15_fix.R")
# 
# 出力ファイル：
# shell.exec("C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v9_15_fix.xlsx ")


# ============================================================
# create_estimate_complete_v9_15_fix.R
# v9_15 のフォーマット調整版（数値・構造変更なし）
# ============================================================

library(openxlsx)
library(dplyr)

# 出力パス
out_path <- "C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v9_15_fix.xlsx"

# 元データ読込
base_file <- "C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v9_15.xlsx"
wb0 <- loadWorkbook(base_file)

# ============================================================
# 1. フォーマット修正設定
# ============================================================

# スタイル：共通（罫線なし）
plain_style <- createStyle(
  fontName = "游ゴシック",
  fontSize = 10.5,
  halign = "center",
  valign = "center"
)

# スタイル：タイトル中央寄せ
title_style <- createStyle(
  fontName = "游ゴシック",
  fontSize = 16,
  textDecoration = "bold",
  halign = "center",
  valign = "center"
)

# ============================================================
# 2. 鏡ページ（会社情報配置調整）
# ============================================================
if ("見積書" %in% sheets(wb0)) {
  sheet <- "見積書"
  mergeCells(wb0, sheet, cols = 6:8, rows = 5:13)
  addStyle(wb0, sheet, title_style, rows = 2, cols = 5)
}

# ============================================================
# 3. 見積内訳／根拠内訳：枠線削除
# ============================================================
for (s in c("見積内訳", "根拠内訳")) {
  if (s %in% sheets(wb0)) {
    addStyle(wb0, s, plain_style,
             rows = 1:200, cols = 1:10,
             gridExpand = TRUE)
  }
}

# ============================================================
# 4. 保存
# ============================================================
saveWorkbook(wb0, out_path, overwrite = TRUE)
cat("✅ フォーマット修正版を出力しました：", out_path, "\n")
