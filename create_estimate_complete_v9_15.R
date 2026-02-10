#C:/Users/user/Desktop/test7/debugTool7/create_estimate_complete_v9_15.R
# 実行方法
# setwd("C:/Users/user/Desktop/test7/debugTool7/")
# source("create_estimate_complete_v9_15.R")
# #Rstudio からexcelを直接開く
# RStudio のコンソールで次を入力：
#shell.exec("C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v9_15.xlsx")




# ============================================================
# create_estimate_complete_v9_15.R
# 見積書（鏡）正式レイアウト版 + 内訳／根拠罫線なし
# ============================================================

library(openxlsx)
library(dplyr)

# 出力先
out_path <- "C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v9_15.xlsx"

# ============================================================
# 1. 小計・合計定義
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
# 3. スタイル設定
# ============================================================
title_style <- createStyle(fontName="游ゴシック", fontSize=18,
                           textDecoration="bold", halign="center", valign="center")

body_style <- createStyle(fontName="游ゴシック", fontSize=10.5,
                          halign="center", valign="center")

money_style <- createStyle(fontName="游ゴシック", fontSize=10.5,
                           numFmt="#,##0", halign="right", valign="center")

# ============================================================
# 4. 見積書（鏡）
# ============================================================
mergeCells(wb, "見積書", cols=2:6, rows=2)
writeData(wb, "見積書", "見　積　書", startCol=2, startRow=2)
addStyle(wb, "見積書", title_style, rows=2, cols=2)

# ---- 基本情報
data_basic <- data.frame(
  項目=c("宛名","件名","見積日","見積番号","有効期限","発行者"),
  内容=c("山城　茂樹 様","中野家建物取壊し工事 見積書","令和8年2月9日",
       "ICK-5887","発行日より30日間","石内地産株式会社")
)
writeData(wb, "見積書", data_basic, startCol=2, startRow=5, colNames=TRUE)
addStyle(wb, "見積書", body_style, rows=6:(6+nrow(data_basic)), cols=2:3, gridExpand=TRUE)

# ---- 右上：会社情報
company_info <- c(
  "石内地産株式会社",
  "宅地建物取引士（広島）第013659号",
  "不動産キャリアパーソン認定　第34-000281号",
  "広島県知事免許（１）第11151号",
  "〒731-5102 広島市佐伯区五日市町大字石内12261番地1",
  "TEL：082-928-0394　FAX：082-928-1901",
  "mobile：090-3633-4050",
  "E-mail：ic-chisan@aquamarine.bforth.com"
)
writeData(wb, "見積書", company_info, startCol=8, startRow=3, colNames=FALSE)

# ---- 内訳表
data_items <- data.frame(
  項目名=c("仮設工事","建物本体解体","内装撤去工事","基礎解体工事",
        "廃材分別・積込","産業廃棄物処分","敷地整地"),
  数量=c(1,1,1,1,1,1,1),
  単位=rep("一式",7),
  単価=c(150000,800000,200000,250000,120000,180000,60000),
  金額=c(150000,800000,200000,250000,120000,180000,60000)
)
writeData(wb, "見積書", data_items, startCol=2, startRow=13, colNames=TRUE)
addStyle(wb, "見積書", body_style, rows=14:(14+nrow(data_items)), cols=2:6, gridExpand=TRUE)
addStyle(wb, "見積書", money_style, rows=14:(14+nrow(data_items)), cols=6, gridExpand=TRUE)

# ---- 小計・合計
totals <- data.frame(
  項目=c("小計","消費税（10%）","合計（税込）"),
  金額=c(sum_all, tax_amt, grand_total)
)
writeData(wb, "見積書", totals, startCol=5, startRow=22, colNames=TRUE)
addStyle(wb, "見積書", money_style, rows=23:(23+nrow(totals)), cols=6, gridExpand=TRUE)

# ---- 工期
writeData(wb, "見積書", "【工期】　令和8年4月1日 ～ 令和8年6月30日（予定）", startCol=2, startRow=27)

# ---- 備考
remarks <- c(
  "【備考】",
  "・本見積書は現地確認およびヒアリング内容に基づき算出しています。",
  "・埋設物、地中障害物等が発見された場合は、別途協議といたします。",
  "・解体工事中における近隣対応は当社が責任をもって行います。",
  "・廃棄物は法令に基づき適正処理を実施いたします。"
)
writeData(wb, "見積書", remarks, startCol=2, startRow=29)

# ---- 印欄
writeData(wb, "見積書", "（印）＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿", startCol=8, startRow=37)

# ---- 余白・列幅調整
setColWidths(wb, "見積書", cols=2:8, widths=c(15,28,10,10,14,14,5))
setRowHeights(wb, "見積書", rows=2:40, heights=20)

# ============================================================
# 5. 見積内訳・根拠内訳（罫線なし）
# ============================================================
writeData(wb, "見積内訳",
          data.frame(
            区分=c("1142-2 現場分","973-1 現場分","共通まとめ"),
            小計=c(sum_1142, sum_973, grand_total)
          ),
          startCol=2, startRow=3
)

writeData(wb, "根拠内訳",
          data.frame(
            建物コード=c("1142-2","973-1"),
            小計=c(sum_1142, sum_973)
          ),
          startCol=2, startRow=3
)

# ============================================================
# 6. 保存
# ============================================================
saveWorkbook(wb, out_path, overwrite=TRUE)
cat("✅ 完成版Excelを出力しました：", out_path, "\n")
