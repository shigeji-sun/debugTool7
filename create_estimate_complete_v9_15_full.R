#C:/Users/user/Desktop/test7/debugTool7/create_estimate_complete_v9_15_full.R
# 実行方法：
# 実行手順
# setwd("C:/Users/user/Desktop/test7/debugTool7/")
# source("create_estimate_complete_v9_15_full.R")
# 
# Excel打ち出し
# shell.exec("C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v9_15_full.xlsx")




###########################################################
# create_estimate_complete_v9_15_full.R
# 印刷最適化済みExcel見積書を自動生成（A4対応・罫線・右寄せ等）
###########################################################

suppressPackageStartupMessages({
  library(openxlsx)
  library(dplyr)
  library(glue)
})

###########################################################
# 1. 見積データ生成部
# ※ あなたのv9_14_full.Rの出力をここで読み込んでもOK
#   例: estimate_data <- readRDS("estimate_result.Rds")
###########################################################
estimate_data <- data.frame(
  項目名 = c("仮設工事", "建物本体解体", "内装撤去工事", "基礎解体工事",
          "廃材分別・積込", "産業廃棄物処分", "敷地整地"),
  数量 = c(1, 1, 1, 1, 1, 1, 1),
  単位 = rep("一式", 7),
  単価 = c(150000, 800000, 200000, 250000, 120000, 180000, 60000)
) %>%
  mutate(金額 = 数量 * 単価)

subtotal <- sum(estimate_data$金額)
tax <- round(subtotal * 0.10)
total <- subtotal + tax

###########################################################
# 2. Excelワークブック作成
###########################################################
timestamp <- format(Sys.time(), "%Y%m%d_%H%M")
outfile <- glue("見積書_中野家_{timestamp}.xlsx")

wb <- createWorkbook()
addWorksheet(wb, "見積書")

###########################################################
# 3. 書式定義
###########################################################
style_title <- createStyle(fontSize = 18, textDecoration = "bold", halign = "center", valign = "center")
style_header <- createStyle(fontSize = 12, textDecoration = "bold", halign = "center", border = "TopBottomLeftRight")
style_table <- createStyle(border = "TopBottomLeftRight", halign = "center")
style_currency <- createStyle(border = "TopBottomLeftRight", numFmt = "#,##0", halign = "right")
style_total <- createStyle(fontSize = 12, textDecoration = "bold", border = "TopBottomLeftRight", halign = "right")
style_text <- createStyle(halign = "left", valign = "top", wrapText = TRUE)

###########################################################
# 4. タイトル・基本情報
###########################################################
mergeCells(wb, sheet = "見積書", rows = 1, cols = 1:5)
writeData(wb, "見積書", "見　積　書", startRow = 1, startCol = 1)
addStyle(wb, "見積書", style_title, rows = 1, cols = 1)

info <- data.frame(
  項目 = c("宛名", "件名", "見積日", "見積番号", "有効期限", "発行者"),
  内容 = c("山城　茂樹 様", "中野家建物取壊し工事 見積書",
         "令和8年2月9日", "ICK-5887", "発行日より30日間", "石内地産株式会社")
)
writeData(wb, "見積書", info, startRow = 3, startCol = 1, borders = "all")
addStyle(wb, "見積書", style_table, rows = 3:(3 + nrow(info)), cols = 1:2, gridExpand = TRUE)

###########################################################
# 5. 明細表
###########################################################
start_row <- 11
headers <- c("項目名", "数量", "単位", "単価（円）", "金額（円）")
writeData(wb, "見積書", headers, startRow = start_row, startCol = 1)
addStyle(wb, "見積書", style_header, rows = start_row, cols = 1:5, gridExpand = TRUE)

writeData(wb, "見積書", estimate_data, startRow = start_row + 1, startCol = 1, borders = "rows")
addStyle(wb, "見積書", style_table, rows = (start_row + 1):(start_row + nrow(estimate_data)), cols = 1:3, gridExpand = TRUE)
addStyle(wb, "見積書", style_currency, rows = (start_row + 1):(start_row + nrow(estimate_data)), cols = 4:5, gridExpand = TRUE)

###########################################################
# 6. 小計・税・合計
###########################################################
sum_row <- start_row + nrow(estimate_data) + 2
summary_table <- data.frame(
  項目 = c("小計", "消費税（10%）", "合計（税込）"),
  金額 = c(subtotal, tax, total)
)
writeData(wb, "見積書", summary_table, startRow = sum_row, startCol = 4, colNames = FALSE)
addStyle(wb, "見積書", style_total, rows = sum_row:(sum_row + 2), cols = 4:5, gridExpand = TRUE)

###########################################################
# 7. 工期・備考・発行者情報
###########################################################
row_info <- sum_row + 5
writeData(wb, "見積書", "【工期】　令和8年4月1日 ～ 令和8年6月30日（予定）", startRow = row_info, startCol = 1)
addStyle(wb, "見積書", style_text, rows = row_info, cols = 1)

writeData(wb, "見積書",
          "【備考】
・本見積書は現地確認およびヒアリング内容に基づき算出しています。
・埋設物、地中障害物等が発見された場合は、別途協議といたします。
・解体工事中における近隣対応は当社が責任をもって行います。
・廃棄物は法令に基づき適正処理を実施いたします。", 
          startRow = row_info + 2, startCol = 1)
addStyle(wb, "見積書", style_text, rows = (row_info + 2):(row_info + 6), cols = 1)

writeData(wb, "見積書",
          "石内地産株式会社
宅地建物取引士（広島）第013659号
不動産キャリアパーソン認定　第34-000281号
広島県知事免許（１）第11151号
〒731-5102 広島市佐伯区五日市町大字石内12261番地1
TEL：082-928-0394　FAX：082-928-1901
mobile：090-3633-4050
E-mail：ic-chisan@aquamarine.bforth.com", 
          startRow = row_info + 10, startCol = 1)
addStyle(wb, "見積書", style_text, rows = (row_info + 10):(row_info + 17), cols = 1)

###########################################################
# 8. レイアウト最適化・印刷設定
###########################################################
setColWidths(wb, "見積書", cols = 1:5, widths = c(25, 10, 10, 15, 15))
pageSetup(wb, "見積書", orientation = "portrait", paperSize = 9,
          fitToWidth = 1, fitToHeight = 0, printTitleRows = 1)

setHeaderFooter(wb, "見積書", 
                header = c("", "石内地産株式会社　見積書", ""),
                footer = c("", "Page &P of &N", "")
)

###########################################################
# 9. 保存
###########################################################
saveWorkbook(wb, outfile, overwrite = TRUE)
cat(glue("\n✅ 印刷最適化済みExcel見積書を生成しました： {outfile}\n"))
