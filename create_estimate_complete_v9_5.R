#C:/Users/user/Desktop/test7/debugTool7/create_estimate_complete_v9_5.R
# 実行手順
# setwd("C:/Users/user/Desktop/test7/debugTool7/")
# source("create_estimate_complete_v9_5.R")
# EXCEL出力
# shell.exec("C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v9_5.xlsx")


# create_estimate_complete_v9_5.R
# 正式見積フォーマット復元＋調整額削除版
library(openxlsx)
library(dplyr)

# 出力先
out_path <- "C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v9_5.xlsx"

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
# 根拠内訳データ（調整行なし）
# -------------------------
root <- read.table(header=TRUE, text="
建物コード 項目 数量 単位 単価 小計
1142-2 普通作業員 30 人日 10000 300000
1142-2 重機オペレーター 5 人日 12000 60000
1142-2 バックホウ0.4m3リース 5 日 17000 85000
1142-2 4tダンプリース 5 日 14000 70000
1142-2 宿泊費（作業者按分） 30 泊 7000 210000
1142-2 家財・什器撤去 1 式 50000 50000
1142-2 家財処分 0.5 t 8000 4000
1142-2 衣類処分 1 式 5000 5000
1142-2 アスベスト事前調査 1 式 50000 50000
1142-2 アスベスト養生 1 式 40000 40000
1142-2 アスベスト除去 1 式 120000 120000
1142-2 アスベスト廃棄 1 式 60000 60000
1142-2 防護具・特殊清掃 1 式 10000 10000
1142-2 散水設備設置・運転 1 式 25000 25000
1142-2 飛散防止養生 1 式 50000 50000
1142-2 防塵マスク・防護具 1 式 8000 8000
1142-2 現場清掃・粉塵回収 1 式 15000 15000
1142-2 交通誘導員（2名×5日） 10 人日 25000 250000
1142-2 道路使用許可申請 1 式 5000 5000
1142-2 道路占用許可申請 1 式 5000 5000
1142-2 規制資機材設置・撤去 1 式 10000 10000
1142-2 外塀撤去（ブロック） 40 m2 8000 320000
1142-2 外塀廃材処分 12 t 8000 96000
1142-2 布基礎撤去 5 m3 30000 150000
1142-2 布基礎廃材処分 10 t 8000 80000
1142-2 埋戻材 5 m3 8000 40000
1142-2 転圧・表層仕上げ 1 式 20000 20000
1142-2 養生・清掃（外塀） 1 式 10000 10000
973-1 普通作業員 15 人日 10000 150000
973-1 重機オペレーター 3 人日 12000 36000
973-1 バックホウ0.4m3リース 3 日 17000 51000
973-1 4tダンプリース 3 日 14000 42000
973-1 宿泊費（作業者按分） 15 泊 7000 105000
973-1 家財・什器撤去（小規模） 1 式 30000 30000
973-1 アスベスト除去 1 式 120000 120000
973-1 アスベスト廃棄 1 式 60000 60000
973-1 交通誘導員（2名×3日） 6 人日 25000 150000
973-1 建物撤去（小規模） 1 式 500000 500000
973-1 基礎撤去（軽微） 2 m3 25000 50000
973-1 清掃・仕上げ 1 式 10000 10000
")

# -------------------------
# Excel 出力処理
# -------------------------
wb <- createWorkbook()
addWorksheet(wb, "見積書")
addWorksheet(wb, "見積内訳")
addWorksheet(wb, "根拠内訳")

# スタイル
title_style <- createStyle(fontName="游ゴシック", fontSize=18, textDecoration="bold",
                           halign="center", valign="center")
section_title <- createStyle(fontName="游ゴシック", fontSize=12, textDecoration="bold",
                             fgFill="#F2F2F2", border="TopBottomLeftRight", halign="center")
body_style <- createStyle(fontName="游ゴシック", fontSize=10.5, border="TopBottomLeftRight")
money_style <- createStyle(fontName="游ゴシック", fontSize=10.5, numFmt="#,##0",
                           halign="right", border="TopBottomLeftRight")
sum_style <- createStyle(fontName="游ゴシック", fontSize=10.5, textDecoration="bold",
                         border="TopBottomLeftRight", numFmt="#,##0")

# -------------------------
# 見積書（鏡）
# -------------------------
writeData(wb, "見積書", "見　積　書", startCol=4, startRow=2)
addStyle(wb, "見積書", title_style, rows=2, cols=4)

# 工事名
writeData(wb, "見積書", "工事名：中野宅（木造住宅）取り壊し工事（2か所）", startCol=2, startRow=5)

# 金額表
data_main <- data.frame(
  建物コード = c("1142-2","973-1","合計（課税前）","消費税（10%）","合計（税込）"),
  内容 = c("一式（別紙参照）","一式（別紙参照）","","",""),
  金額 = c(sum_1142, sum_973, sum_all, tax_amt, grand_total)
)
writeData(wb, "見積書", data_main, startCol=2, startRow=8, colNames=TRUE)
addStyle(wb, "見積書", body_style, rows=9:(9+nrow(data_main)), cols=2:4, gridExpand=TRUE)
addStyle(wb, "見積書", money_style, rows=9:(9+nrow(data_main)), cols=4, gridExpand=TRUE)

# 会社情報（右上）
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
writeData(wb, "見積書", company_info, startCol=6, startRow=5, colNames=FALSE)

# -------------------------
# 見積内訳
# -------------------------
writeData(wb, "見積内訳", "1142-2 現場分", startCol=2, startRow=2)
addStyle(wb, "見積内訳", section_title, rows=2, cols=2)
writeData(wb, "見積内訳", data.frame(項目=c("建物・外構一式撤去","基礎撤去","廃材処理・整地仕上"),
                                 小計=c(1150000,720000,405000)), startCol=2, startRow=4, colNames=TRUE)
addStyle(wb, "見積内訳", body_style, rows=5:7, cols=2:3, gridExpand=TRUE)
writeData(wb, "見積内訳", data.frame(項目="合計", 小計=sum_1142), startCol=2, startRow=8, colNames=FALSE)
addStyle(wb, "見積内訳", sum_style, rows=8, cols=2:3)

writeData(wb, "見積内訳", "973-1 現場分", startCol=2, startRow=11)
addStyle(wb, "見積内訳", section_title, rows=11, cols=2)
writeData(wb, "見積内訳", data.frame(項目=c("建物撤去","基礎撤去","廃材処理"),
                                 小計=c(480000,320000,334000)), startCol=2, startRow=13, colNames=TRUE)
addStyle(wb, "見積内訳", body_style, rows=14:16, cols=2:3, gridExpand=TRUE)
writeData(wb, "見積内訳", data.frame(項目="合計", 小計=sum_973), startCol=2, startRow=17, colNames=FALSE)
addStyle(wb, "見積内訳", sum_style, rows=17, cols=2:3)

writeData(wb, "見積内訳", "共通まとめ", startCol=2, startRow=20)
addStyle(wb, "見積内訳", section_title, rows=20, cols=2)
writeData(wb, "見積内訳", data.frame(項目=c("合計（課税前）","消費税（10%）","合計（税込）"),
                                 金額=c(sum_all,tax_amt,grand_total)), startCol=2, startRow=22, colNames=TRUE)
addStyle(wb, "見積内訳", sum_style, rows=23:25, cols=2:3, gridExpand=TRUE)

# -------------------------
# 根拠内訳
# -------------------------
writeData(wb, "根拠内訳", root, startCol=1, startRow=1, colNames=TRUE)
addStyle(wb, "根拠内訳", body_style, rows=2:(nrow(root)+1), cols=1:6, gridExpand=TRUE)

# 印刷設定
for(s in c("見積書","見積内訳","根拠内訳")){
  pageSetup(wb, s, orientation="portrait", paperSize=9, scale=90)
  setHeaderFooter(wb, s, header=c("", paste0("&C", s," ― 中野宅（木造住宅）取り壊し工事 ―"), ""),
                  footer=c("", "&Cページ &P / &N", ""))
}

saveWorkbook(wb, out_path, overwrite=TRUE)
cat("✅ 出力完了：", out_path, "\n")
