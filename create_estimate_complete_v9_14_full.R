#C:/Users/user/Desktop/test7/debugTool7/create_estimate_complete_v9_14_full.R
# 実行手順
setwd("C:/Users/user/Desktop/test7/debugTool7/")
source("create_estimate_complete_v9_14_full.R")
# 
# Excel打ち出し
# shell.exec("C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v9_14_full.xlsx")



# =========================================================
# create_estimate_complete_v9_14_full.R
# 3シート完全セット（鏡・見積内訳・根拠内訳）
# =========================================================

library(openxlsx)
library(dplyr)

out_path <- "C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v9_14_full.xlsx"

# -------------------------
# 定数・金額計算
# -------------------------
sum_1142 <- 2275000
sum_973  <- 1134000
sum_all  <- sum_1142 + sum_973
tax_rate <- 0.10
tax_amt  <- round(sum_all * tax_rate, -3)
grand_total <- sum_all + tax_amt

# -------------------------
# Workbook
# -------------------------
wb <- createWorkbook()
addWorksheet(wb, "見積書")
addWorksheet(wb, "見積内訳")
addWorksheet(wb, "根拠内訳")

# -------------------------
# スタイル
# -------------------------
title_style <- createStyle(fontName="游ゴシック", fontSize=18, textDecoration="bold", halign="center")
header_style <- createStyle(fontName="游ゴシック", fontSize=12, textDecoration="bold", fgFill="#F2F2F2", halign="center")
center_style <- createStyle(fontName="游ゴシック", fontSize=10.5, halign="center")
money_style  <- createStyle(fontName="游ゴシック", fontSize=10.5, halign="right", numFmt="#,##0")

# =========================================================
# 見積書（鏡）
# =========================================================
writeData(wb, "見積書", "見　積　書", startCol=4, startRow=2)
addStyle(wb, "見積書", title_style, rows=2, cols=4)
writeData(wb, "見積書", "工事名：中野宅（木造住宅）取り壊し工事（2か所）", startCol=2, startRow=5)

company_info <- c(
  "石内地産株式会社",
  "宅地建物取引士（広島）第013659号",
  "不動産キャリアパーソン認定　第34-000281号",
  "mobile：090-3633-4050",
  "広島県知事免許（１）第11151号",
  "〒731-5102 広島市佐伯区五日市町大字石内12261番地1",
  "TEL：082-928-0394　FAX：082-928-1901",
  "E-mail：ic-chisan@aquamarine.bforth.com"
)
writeData(wb, "見積書", company_info, startCol=7, startRow=5, colNames=FALSE)

mirror_data <- data.frame(
  建物コード = c("1142-2","973-1","合計（課税前）","消費税（10%）","合計（税込）"),
  内容 = c("一式（別紙参照）","一式（別紙参照）","","",""),
  金額 = c(sum_1142,sum_973,sum_all,tax_amt,grand_total)
)
writeData(wb, "見積書", mirror_data, startCol=2, startRow=14, colNames=TRUE)
addStyle(wb, "見積書", center_style, rows=15:(14+nrow(mirror_data)), cols=2:3, gridExpand=TRUE)
addStyle(wb, "見積書", money_style, rows=15:(14+nrow(mirror_data)), cols=4, gridExpand=TRUE)

# =========================================================
# 見積内訳
# =========================================================
writeData(wb, "見積内訳", "1142-2 現場分", startCol=2, startRow=2)
addStyle(wb, "見積内訳", header_style, rows=2, cols=2)
data_1142 <- data.frame(
  項目=c("建物・外構一式撤去","基礎撤去","廃材処理・整地仕上","合計"),
  小計=c(1150000,720000,405000,sum_1142)
)
writeData(wb, "見積内訳", data_1142, startCol=2, startRow=4, colNames=TRUE)
addStyle(wb, "見積内訳", money_style, rows=5:(4+nrow(data_1142)), cols=3, gridExpand=TRUE)

writeData(wb, "見積内訳", "973-1 現場分", startCol=2, startRow=10)
addStyle(wb, "見積内訳", header_style, rows=10, cols=2)
data_973 <- data.frame(
  項目=c("建物撤去","基礎撤去","廃材処理","合計"),
  小計=c(480000,320000,334000,sum_973)
)
writeData(wb, "見積内訳", data_973, startCol=2, startRow=12, colNames=TRUE)
addStyle(wb, "見積内訳", money_style, rows=13:(12+nrow(data_973)), cols=3, gridExpand=TRUE)

writeData(wb, "見積内訳", "共通まとめ", startCol=2, startRow=18)
addStyle(wb, "見積内訳", header_style, rows=18, cols=2)
data_sum <- data.frame(
  項目=c("合計（課税前）","消費税（10%）","合計（税込）"),
  金額=c(sum_all,tax_amt,grand_total)
)
writeData(wb, "見積内訳", data_sum, startCol=2, startRow=20, colNames=TRUE)
addStyle(wb, "見積内訳", money_style, rows=21:(20+nrow(data_sum)), cols=3, gridExpand=TRUE)

# =========================================================
# 根拠内訳（完全版）
# =========================================================
root <- tribble(
  ~建物コード,~項目,~数量,~単位,~単価,~小計,
  # --- 1142-2 ---
  "1142-2","普通作業員",30,"人日",22000,660000,
  "1142-2","重機オペレーター",5,"人日",28000,140000,
  "1142-2","交通誘導員（2名×5日）",10,"人日",19000,190000,
  "1142-2","バックホウ0.4m3リース",5,"日",17000,85000,
  "1142-2","4tダンプリース",5,"日",14000,70000,
  "1142-2","宿泊費（作業者按分）",30,"泊",7000,210000,
  "1142-2","家財・什器撤去",1,"式",50000,50000,
  "1142-2","家財処分",0.5,"t",8000,4000,
  "1142-2","衣類処分",1,"式",5000,5000,
  "1142-2","アスベスト事前調査",1,"式",18000,18000,
  "1142-2","アスベスト養生",1,"式",14400,14400,
  "1142-2","アスベスト除去",1,"式",43000,43000,
  "1142-2","アスベスト廃棄",1,"式",21000,21000,
  "1142-2","防護具・特殊清掃",1,"式",60000,60000,
  "1142-2","散水設備設置・運転",1,"式",10000,10000,
  "1142-2","飛散防止養生",1,"式",18000,18000,
  "1142-2","防塵マスク・防護具",1,"式",3000,3000,
  "1142-2","現場清掃・粉塵回収",1,"式",5400,5400,
  # --- 973-1 ---
  "973-1","普通作業員",15,"人日",22000,330000,
  "973-1","重機オペレーター",3,"人日",28000,84000,
  "973-1","交通誘導員（2名×3日）",6,"人日",19000,114000,
  "973-1","バックホウ0.4m3リース",3,"日",17000,51000,
  "973-1","4tダンプリース",3,"日",14000,42000,
  "973-1","宿泊費（作業者按分）",15,"泊",7000,105000,
  "973-1","家財・什器撤去（小規模）",1,"式",30000,30000,
  "973-1","アスベスト事前調査",1,"式",10800,10800,
  "973-1","アスベスト養生",1,"式",8600,8600,
  "973-1","アスベスト除去",1,"式",25800,25800,
  "973-1","アスベスト廃棄",1,"式",12600,12600,
  "973-1","防護具・特殊清掃",1,"式",36000,36000,
  "973-1","散水設備設置・運転",1,"式",6000,6000,
  "973-1","飛散防止養生",1,"式",10800,10800,
  "973-1","防塵マスク・防護具",1,"式",1800,1800,
  "973-1","現場清掃・粉塵回収",1,"式",3200,3200
)
writeData(wb, "根拠内訳", root, startCol=1, startRow=1, colNames=TRUE)
addStyle(wb, "根拠内訳", center_style, rows=1, cols=1:6, gridExpand=TRUE)
addStyle(wb, "根拠内訳", money_style, rows=2:(nrow(root)+1), cols=5:6, gridExpand=TRUE)

# =========================================================
# 印刷設定
# =========================================================
for(s in c("見積書","見積内訳","根拠内訳")){
  pageSetup(wb, s, orientation="portrait", paperSize=9, scale=90)
  setHeaderFooter(wb, s, header=c("", paste0("&C", s," ― 中野宅（木造住宅）取り壊し工事 ―"), ""), footer=c("", "&Cページ &P / &N", ""))
}

# =========================================================
# 保存
# =========================================================
saveWorkbook(wb, out_path, overwrite=TRUE)
cat("✅ 出力完了：", out_path, "\n")
