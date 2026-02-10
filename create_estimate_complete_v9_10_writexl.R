#C:/Users/user/Desktop/test7/debugTool7/create_estimate_complete_v9_10_writexl.R
# 実行手順（確実版）
# setwd("C:/Users/user/Desktop/test7/debugTool7/")
# source("create_estimate_complete_v9_10_writexl.R")
# Excel打ち出し
# shell.exec("C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v9_10_writexl.xlsx")



# create_estimate_complete_v9_10_writexl.R
# 安定版：openxlsx依存なし、writexlを使用

library(writexl)
library(dplyr)

# 出力パス
out_path <- "C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v9_10_writexl.xlsx"

# -------------------------
# 基本金額設定
# -------------------------
sum_1142 <- 2275000
sum_973  <- 1134000
sum_all  <- sum_1142 + sum_973
tax_rate <- 0.10
tax_amt  <- round(sum_all * tax_rate, -3)
grand_total <- sum_all + tax_amt

# -------------------------
# 鏡（見積書）
# -------------------------
sheet_mirror <- data.frame(
  建物コード = c("1142-2", "973-1", "合計（課税前）", "消費税（10%）", "合計（税込）"),
  内容 = c("一式（別紙参照）", "一式（別紙参照）", "", "", ""),
  金額 = c(sum_1142, sum_973, sum_all, tax_amt, grand_total)
)

# -------------------------
# 見積内訳
# -------------------------
sheet_breakdown <- list(
  "1142-2 現場分" = data.frame(
    項目 = c("建物・外構一式撤去", "基礎撤去", "廃材処理・整地仕上"),
    小計 = c(1150000, 720000, 405000)
  ),
  "973-1 現場分" = data.frame(
    項目 = c("建物撤去", "基礎撤去", "廃材処理"),
    小計 = c(480000, 320000, 334000)
  ),
  "共通まとめ" = data.frame(
    項目 = c("合計（課税前）", "消費税（10%）", "合計（税込）"),
    金額 = c(sum_all, tax_amt, grand_total)
  )
)

# -------------------------
# 根拠内訳
# -------------------------
sheet_root <- data.frame(
  建物コード = c("1142-2","1142-2","1142-2","1142-2","1142-2",
            "973-1","973-1","973-1","973-1","973-1"),
  項目 = c("普通作業員","重機オペレーター","交通誘導員（2名×5日）",
         "バックホウ0.4m3リース","4tダンプリース",
         "普通作業員","重機オペレーター","交通誘導員（2名×3日）",
         "バックホウ0.4m3リース","4tダンプリース"),
  数量 = c(30,5,10,5,5,15,3,6,3,3),
  単位 = c("人日","人日","人日","日","日",
         "人日","人日","人日","日","日"),
  単価 = c(22000,28000,19000,17000,14000,
         22000,28000,19000,17000,14000),
  小計 = c(660000,140000,190000,85000,70000,
         330000,84000,114000,51000,42000)
)

# -------------------------
# まとめ
# -------------------------
# Excelに出力するリストを構成
data_list <- list(
  "見積書" = sheet_mirror,
  "見積内訳_1142-2" = sheet_breakdown[["1142-2 現場分"]],
  "見積内訳_973-1" = sheet_breakdown[["973-1 現場分"]],
  "共通まとめ" = sheet_breakdown[["共通まとめ"]],
  "根拠内訳" = sheet_root
)

# -------------------------
# 書き出し
# -------------------------
write_xlsx(data_list, path = out_path)

cat("✅ Excel出力完了：", out_path, "\n")





