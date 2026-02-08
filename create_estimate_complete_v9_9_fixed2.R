#C:/Users/user/Desktop/test7/debugTool7/create_estimate_complete_v9_9_fixed2.R
# 実行方法
setwd("C:/Users/user/Desktop/test7/debugTool7/")
source("create_estimate_complete_v9_9_fixed2.R")

# #Rstudio からexcelを直接開く
# RStudio のコンソールで次を入力：
#shell.exec("C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v9_9_fixed.xlsx")

# create_estimate_complete_v9_9_fixed2.R
# openxlsx v4.x 対応版（border指定修正）

library(openxlsx)
library(dplyr)

out_path <- "C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v9_9_fixed.xlsx"

root <- tribble(
  ~建物コード, ~項目, ~数量, ~単位, ~単価,
  "1142-2","普通作業員",30,"人日",22000,
  "1142-2","重機オペレーター",5,"人日",28000,
  "1142-2","交通誘導員（2名×5日）",10,"人日",19000,
  "1142-2","バックホウ0.4m3リース",5,"日",17000,
  "1142-2","4tダンプリース",5,"日",14000,
  "1142-2","宿泊費（作業者按分）",30,"泊",7000,
  "1142-2","家財・什器撤去",1,"式",50000,
  "1142-2","家財処分",0.5,"t",8000,
  "1142-2","衣類処分",1,"式",5000,
  "1142-2","アスベスト事前調査",1,"式",18000,
  "1142-2","アスベスト養生",1,"式",14400,
  "1142-2","アスベスト除去",1,"式",43000,
  "1142-2","アスベスト廃棄",1,"式",21000,
  "1142-2","防護具・特殊清掃",1,"式",60000,
  "1142-2","散水設備設置・運転",1,"式",10000,
  "1142-2","飛散防止養生",1,"式",18000,
  "1142-2","防塵マスク・防護具",1,"式",3000,
  "1142-2","現場清掃・粉塵回収",1,"式",5400,
  "973-1","普通作業員",15,"人日",22000,
  "973-1","重機オペレーター",3,"人日",28000,
  "973-1","交通誘導員（2名×3日）",6,"人日",19000,
  "973-1","バックホウ0.4m3リース",3,"日",17000,
  "973-1","4tダンプリース",3,"日",14000,
  "973-1","宿泊費（作業者按分）",15,"泊",7000,
  "973-1","家財・什器撤去（小規模）",1,"式",50000,
  "973-1","家財処分",0.5,"t",8000,
  "973-1","衣類処分",1,"式",5000,
  "973-1","アスベスト事前調査",1,"式",10800,
  "973-1","アスベスト養生",1,"式",8600,
  "973-1","アスベスト除去",1,"式",25800,
  "973-1","アスベスト廃棄",1,"式",12600,
  "973-1","防護具・特殊清掃",1,"式",36000,
  "973-1","散水設備設置・運転",1,"式",6000,
  "973-1","飛散防止養生",1,"式",10800,
  "973-1","防塵マスク・防護具",1,"式",1800,
  "973-1","現場清掃・粉塵回収",1,"式",3200
) %>% mutate(小計 = 数量 * 単価)

sum_1142 <- sum(filter(root, 建物コード == "1142-2")$小計)
sum_973  <- sum(filter(root, 建物コード == "973-1")$小計)
sum_all  <- sum_1142 + sum_973
tax_rate <- 0.10
tax_amt  <- round(sum_all * tax_rate, -3)
grand_total <- sum_all + tax_amt

wb <- createWorkbook()
addWorksheet(wb, "見積書")
addWorksheet(wb, "見積内訳")
addWorksheet(wb, "根拠内訳")

# スタイル（border指定削除）
title_style <- createStyle(fontName="游ゴシック", fontSize=18, textDecoration="bold", halign="center", valign="center")
company_style <- createStyle(fontName="游ゴシック", fontSize=10, halign="left", valign="center")
center_header <- createStyle(fontName="游ゴシック", fontSize=11, halign="center", valign="center")
body_left <- createStyle(fontName="游ゴシック", fontSize=10.5, halign="left", valign="center")
body_right <- createStyle(fontName="游ゴシック", fontSize=10.5, halign="right", valign="center", numFmt="#,##0")
title_box <- createStyle(fontName="游ゴシック", fontSize=12, textDecoration="bold", halign="center", valign="center", border="TopBottomLeftRight")

# 見積書
writeData(wb, "見積書", "見　積　書", startCol=4, startRow=6)
addStyle(wb, "見積書", title_style, rows=6, cols=4)
writeData(wb, "見積書", paste0("作成日時：", format(Sys.Date(), "%Y年%m月%d日")), startCol=7, startRow=6)

company_info <- c(
  "石内地産株式会社","宅地建物取引士（広島）第013659号","不動産キャリアパーソン認定　第34-000281号",
  "mobile：090-3633-4050","広島県知事免許（１）第11151号",
  "〒731-5102 広島市佐伯区五日市町大字石内12261番地1",
  "TEL：082-928-0394　FAX：082-928-1901",
  "E-mail：ic-chisan@aquamarine.bforth.com")
writeData(wb, "見積書", company_info, startCol=6, startRow=8)
writeData(wb, "見積書", "工事名：中野宅（木造住宅）取り壊し工事（2か所）", startCol=2, startRow=17)
data_main <- data.frame(
  建物コード=c("1142-2","973-1","合計（課税前）","消費税（10%）","合計（税込）"),
  内容=c("一式（別紙参照）","一式（別紙参照）","","",""),
  金額=c(sum_1142,sum_973,sum_all,tax_amt,grand_total))
writeData(wb, "見積書", data_main, startCol=2, startRow=20, colNames=TRUE)
addStyle(wb, "見積書", center_header, rows=20, cols=2:4)
addStyle(wb, "見積書", body_right, rows=21:(20+nrow(data_main)), cols=4, gridExpand=TRUE)

# 見積内訳
writeData(wb, "見積内訳", "1142-2 現場分", startCol=2, startRow=2)
addStyle(wb, "見積内訳", title_box, rows=2, cols=2)
data_1142 <- root %>% filter(建物コード=="1142-2") %>% select(項目, 小計)
writeData(wb, "見積内訳", data_1142, startCol=2, startRow=4, colNames=TRUE)
addStyle(wb, "見積内訳", center_header, rows=4, cols=2:3)
addStyle(wb, "見積内訳", body_right, rows=5:(4+nrow(data_1142)), cols=3, gridExpand=TRUE)
writeData(wb, "見積内訳", data.frame(項目="合計", 小計=sum_1142), startCol=2, startRow=5+nrow(data_1142))

# 根拠内訳
writeData(wb, "根拠内訳", root, startCol=1, startRow=1, colNames=TRUE)
addStyle(wb, "根拠内訳", center_header, rows=1, cols=1:6)
addStyle(wb, "根拠内訳", body_left, rows=2:(1+nrow(root)), cols=1:2, gridExpand=TRUE)
addStyle(wb, "根拠内訳", center_header, rows=2:(1+nrow(root)), cols=3:4, gridExpand=TRUE)
addStyle(wb, "根拠内訳", body_right, rows=2:(1+nrow(root)), cols=5:6, gridExpand=TRUE)
setColWidths(wb, "根拠内訳", cols=1:6, widths="auto")

saveWorkbook(wb, out_path, overwrite=TRUE)
cat("✅ 出力完了：", out_path, "\n")



