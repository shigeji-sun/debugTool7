#C:/Users/user/Desktop/test7/debugTool7/reate_estimate_complete_v9_7.R
# 実行方法
# setwd("C:/Users/user/Desktop/test7/debugTool7/")
# source("create_estimate_complete_v9_7.R")

#Rstudio からexcelを直接開く
# RStudio のコンソールで次を入力：
# shell.exec("C:/Users/user/Desktop/test7/debugTool7/create_estimate_complete_v9_7.xlsx")



# create_estimate_complete_v9_7.R

library(openxlsx)
library(dplyr)

out_path <- "C:/Users/user/Desktop/test7/debugTool7/create_estimate_complete_v9_7.xlsx"

# -------------------------
# 労働者単価設定（日当）
# -------------------------
wage_normal <- 22000
wage_heavy <- 28000
wage_traffic <- 19000

# -------------------------
# 固定小計
# -------------------------
sum_1142 <- 2275000
sum_973  <- 1134000
sum_all  <- sum_1142 + sum_973
tax_rate <- 0.10
tax_amt  <- round(sum_all * tax_rate, -3)
grand_total <- sum_all + tax_amt

# -------------------------
# 根拠内訳
# -------------------------
root_1142 <- tribble(
  ~建物コード, ~項目, ~数量, ~単位, ~単価,
  "1142-2", "普通作業員", 30, "人日", wage_normal,
  "1142-2", "重機オペレーター", 5, "人日", wage_heavy,
  "1142-2", "交通誘導員（2名×5日）", 10, "人日", wage_traffic,
  "1142-2", "家財・什器撤去", 1, "式", 50000,
  "1142-2", "家財処分", 0.5, "t", 8000,
  "1142-2", "衣類処分", 1, "式", 5000,
  "1142-2", "アスベスト事前調査", 1, "式", 30000,
  "1142-2", "アスベスト養生", 1, "式", 24000,
  "1142-2", "アスベスト除去", 1, "式", 72000,
  "1142-2", "アスベスト廃棄", 1, "式", 36000,
  "1142-2", "防護具・特殊清掃", 1, "式", 10000,
  "1142-2", "散水設備設置・運転", 1, "式", 15000,
  "1142-2", "飛散防止養生", 1, "式", 30000,
  "1142-2", "防塵マスク・防護具", 1, "式", 5000,
  "1142-2", "現場清掃・粉塵回収", 1, "式", 9000
) %>% mutate(小計 = 数量 * 単価)

# 973-1 に不足項目を追加・単価修正
root_973 <- tribble(
  ~建物コード, ~項目, ~数量, ~単位, ~単価,
  "973-1", "普通作業員", 15, "人日", wage_normal,
  "973-1", "重機オペレーター", 3, "人日", wage_heavy,
  "973-1", "交通誘導員（2名×3日）", 6, "人日", wage_traffic,
  "973-1", "家財・什器撤去", 1, "式", 50000,
  "973-1", "家財処分", 0.5, "t", 8000,
  "973-1", "衣類処分", 1, "式", 5000,
  "973-1", "アスベスト事前調査", 1, "式", 30000,
  "973-1", "アスベスト養生", 1, "式", 24000,
  "973-1", "アスベスト除去", 1, "式", 72000,
  "973-1", "アスベスト廃棄", 1, "式", 36000,
  "973-1", "防護具・特殊清掃", 1, "式", 10000,
  "973-1", "散水設備設置・運転", 1, "式", 15000,
  "973-1", "飛散防止養生", 1, "式", 30000,
  "973-1", "防塵マスク・防護具", 1, "式", 5000,
  "973-1", "現場清掃・粉塵回収", 1, "式", 9000
) %>% mutate(小計 = 数量 * 単価)

# 合体
root <- bind_rows(root_1142, root_973)

# -------------------------
# Excel出力
# -------------------------
wb <- createWorkbook()
addWorksheet(wb, "見積書")
addWorksheet(wb, "見積内訳")
addWorksheet(wb, "根拠内訳")

# スタイル
title_style <- createStyle(fontName="游ゴシック", fontSize=16, textDecoration="bold", halign="center", valign="center")
section_title <- createStyle(fontName="游ゴシック", fontSize=12, textDecoration="bold", fgFill="#F2F2F2", border="TopBottomLeftRight", halign="center")
body_style <- createStyle(fontName="游ゴシック", fontSize=10.5, border="TopBottomLeftRight")
money_style <- createStyle(fontName="