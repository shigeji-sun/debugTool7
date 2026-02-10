#C:/Users/user/Desktop/test7/debugTool7/create_estimate_complete_v9_26.R
# 実行方法
# setwd("C:/Users/user/Desktop/test7/debugTool7/")
# source("create_estimate_complete_v9_26.R")
# EXCEL打ち出し
# shell.exec("C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v9_26.xlsx")

# ============================================================
# create_estimate_complete_v9_26.R
# 見積書・見積内訳・根拠内訳（完全罫線延長／整列・中央揃え対応）
# ============================================================

library(openxlsx)
library(dplyr)

# 出力先 ------------------------------------------------------
out_path <- "C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v9_26.xlsx"

# ============================================================
# 1. 定義（小計値確定）
# ============================================================

sum_1142 <- 2275000
sum_973  <- 1134000
sum_all  <- sum_1142 + sum_973
tax_rate <- 0.10
tax_amt  <- round(sum_all * tax_rate, 0)
grand_total <- sum_all + tax_amt

# ============================================================
# 2. ワークブック作成
# ============================================================

wb <- createWorkbook()
addWorksheet(wb, "見積書")
addWorksheet(wb, "見積内訳")
addWorksheet(wb, "根拠内訳")

# ============================================================
# 3. スタイル定義
# ============================================================

title_style <- createStyle(fontName="游ゴシック", fontSize=16,
                           textDecoration="bold", halign="center", valign="center")

body_style <- createStyle(fontName="游ゴシック", fontSize=10.5,
                          border="TopBottomLeftRight", valign="center")

money_style <- createStyle(fontName="游ゴシック", fontSize=10.5,
                           numFmt="#,##0", border="TopBottomLeftRight",
                           halign="right", valign="center")

header_style <- createStyle(fontName="游ゴシック", fontSize=10.5,
                            textDecoration="bold", halign="center", valign="center",
                            border="TopBottomLeftRight", fgFill="#F2F2F2")

# ============================================================
# 4. 見積書（鏡）
# ============================================================

writeData(wb, "見積書", "見　積　書", startCol=5, startRow=2)
addStyle(wb, "見積書", title_style, rows=2, cols=5)

writeData(wb, "見積書",
          "作成日：令和8年2月9日",
          startCol=8, startRow=2)
writeData(wb, "見積書",
          c("石内地産株式会社",
            "宅地建物取引士（広島）第013659号",
            "不動産キャリアパーソン認定　第34-000281号",
            "広島県知事免許（１）第11151号",
            "〒731-5102 広島市佐伯区五日市町大字石内12261番地1",
            "TEL：082-928-0394　FAX：082-928-1901",
            "mobile：090-3633-4050",
            "E-mail：ic-chisan@aquamarine.bforth.com"),
          startCol=8, startRow=3, colNames=FALSE)

data_main <- data.frame(
  建物コード = c("1142-2","973-1","合計（課税前）","消費税（10%）","合計（税込）"),
  内容 = c("1式（別紙参照）","1式（別紙参照）","","",""),
  金額 = c(sum_1142, sum_973, sum_all, tax_amt, grand_total)
)
writeData(wb, "見積書", data_main, startCol=2, startRow=12, colNames=TRUE)
addStyle(wb, "見積書", header_style, rows=12, cols=2:4, gridExpand=TRUE)
addStyle(wb, "見積書", money_style, rows=13:(12+nrow(data_main)), cols=4, gridExpand=TRUE)

writeData(wb, "見積書",
          c("【工期】　令和8年4月1日 ～ 令和8年6月30日（予定）",
            "【備考】",
            "・本見積書は現地確認およびヒアリング内容に基づき算出しています。",
            "・埋設物、地中障害物等が発見された場合は、別途協議といたします。",
            "・解体工事中における近隣対応は当社が責任をもって行います。",
            "・廃棄物は法令に基づき適正処理を実施いたします。"),
          startCol=2, startRow=19, colNames=FALSE)

# ============================================================
# 5. 見積内訳
# ============================================================

writeData(wb, "見積内訳", "見積内訳", startCol=3, startRow=2)
addStyle(wb, "見積内訳", title_style, rows=2, cols=3)

header_row <- 5
writeData(wb, "見積内訳",
          data.frame(建物コード="建物コード", 項目="項目", 数量="数量", 単位="単位", 単価="単価", 小計="小計"),
          startCol=2, startRow=header_row, colNames=FALSE)
addStyle(wb, "見積内訳", header_style, rows=header_row, cols=2:7, gridExpand=TRUE)

# ライン延長
mergeCells(wb, "見積内訳", cols=2:8, rows=header_row+1)
writeData(wb, "見積内訳", paste0(rep("─", 110), collapse=""), startCol=2, startRow=header_row+1)
addStyle(wb, "見積内訳", createStyle(fontName="ＭＳ ゴシック", halign="center"), rows=header_row+1, cols=2:8, gridExpand=TRUE)

# データ
data_est <- data.frame(
  区分 = c("1142-2 現場分","973-1 現場分","共通まとめ"),
  小計 = c(sum_1142, sum_973, grand_total)
)
writeData(wb, "見積内訳", data_est, startCol=3, startRow=header_row+3, colNames=TRUE)
addStyle(wb, "見積内訳", money_style, rows=(header_row+4):(header_row+6), cols=4, gridExpand=TRUE)

# ============================================================
# 6. 根拠内訳
# ============================================================

writeData(wb, "根拠内訳", "根拠内訳", startCol=3, startRow=2)
addStyle(wb, "根拠内訳", title_style, rows=2, cols=3)

header_row <- 5
writeData(wb, "根拠内訳",
          data.frame(建物コード="建物コード", 項目="項目", 数量="数量", 単位="単位", 単価="単価", 小計="小計"),
          startCol=2, startRow=header_row, colNames=FALSE)
addStyle(wb, "根拠内訳", header_style, rows=header_row, cols=2:7, gridExpand=TRUE)

# フルライン延長
mergeCells(wb, "根拠内訳", cols=2:8, rows=header_row+1)
writeData(wb, "根拠内訳", paste0(rep("─", 110), collapse=""), startCol=2, startRow=header_row+1)
addStyle(wb, "根拠内訳", createStyle(fontName="ＭＳ ゴシック", halign="center"), rows=header_row+1, cols=2:8, gridExpand=TRUE)

# 集計表
data_ref <- data.frame(
  建物コード = c("1142-2","973-1"),
  小計 = c(sum_1142, sum_973)
)
writeData(wb, "根拠内訳", data_ref, startCol=2, startRow=header_row+3, colNames=TRUE)
addStyle(wb, "根拠内訳", money_style, rows=(header_row+4):(header_row+5), cols=3, gridExpand=TRUE)

# ============================================================
# 7. 保存
# ============================================================

saveWorkbook(wb, out_path, overwrite=TRUE)
cat("✅ 完成版Excelを出力しました：", out_path, "\n")
