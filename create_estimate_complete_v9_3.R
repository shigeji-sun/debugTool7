#C:/Users/user/Desktop/test7/debugTool7/create_estimate_complete_v9_3.R
# 実行（重要）
# RStudio のコンソールで（Excelを閉じたまま）：
# setwd("C:/Users/user/Desktop/test7/debugTool7/")
# source("create_estimate_complete_v9_3.R")
# 生成ファイルの中身をRで確認（そのまま実行）
# 保存成功になったら、Excel を開く前にRで中身を読み出して表示できます（素早く確認できます）。
# 以下を実行してください（Rコンソール）：
# 
# library(openxlsx)
# p <- "C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v9_3.xlsx"
# file.exists(p)            # TRUE になっているか
# readWorkbook(p, sheet="見積内訳")


# 確認ポイント（3箇所）
# 開いたら次を確認してください：
# 「見積書」シート
# タイトル「見　積　書」が中央に太字で表示されている
# 消費税（10%）と合計（税込）が鏡内に追加されている
# 「見積内訳」シート
# 「1142-2 現場分」の最下段に
# → 合計　2,275,000 と左列・右列の2列構成になっている
# 「973-1 現場分」も同様に
# → 合計　1,134,000 と左列・右列の2列構成
# 共通まとめブロックに税計算が正しく反映されている
# 「根拠内訳」シート
# 見出しと数量×単価の表が整っている



# create_estimate_complete_v9_3.R
library(openxlsx)
library(dplyr)

out_path <- "C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v9_3.xlsx"

# 固定小計（確定値）
sum_1142 <- 2275000
sum_973  <- 1134000
sum_all  <- sum_1142 + sum_973
tax_rate <- 0.10
tax_amt  <- round(sum_all * tax_rate, 0)
grand_total <- sum_all + tax_amt

wb <- createWorkbook()
addWorksheet(wb, "見積書")
addWorksheet(wb, "見積内訳")
addWorksheet(wb, "根拠内訳")

title_style <- createStyle(fontName="游ゴシック", fontSize=16,
                           textDecoration=c("bold","underline"),
                           halign="center", valign="center")
section_title <- createStyle(fontName="游ゴシック", fontSize=12,
                             textDecoration="bold",
                             fgFill="#F2F2F2", border="TopBottomLeftRight",
                             halign="center", valign="center")
body_style <- createStyle(fontName="游ゴシック", fontSize=10.5,
                          border="TopBottomLeftRight")
sum_style <- createStyle(fontName="游ゴシック", fontSize=10.5,
                         textDecoration="bold", border="TopBottomLeftRight", numFmt="#,##0")
money_style <- createStyle(fontName="游ゴシック", fontSize=10.5,
                           numFmt="#,##0", halign="right", border="TopBottomLeftRight")

# 見積書（鏡）
writeData(wb, "見積書", "見　積　書", startCol=5, startRow=2)
addStyle(wb, "見積書", title_style, rows=2, cols=5)
writeData(wb, "見積書", "工事名：中野宅（木造住宅）取り壊し工事（2か所）", startCol=2, startRow=5)

data_main <- data.frame(
  項目 = c("1142-2 小計","973-1 小計","合計（課税前）","消費税（10%）","合計（税込）"),
  金額 = c(sum_1142, sum_973, sum_all, tax_amt, grand_total)
)
writeData(wb, "見積書", data_main, startCol=2, startRow=8, colNames=TRUE)
addStyle(wb, "見積書", body_style, rows=9:(8+nrow(data_main)), cols=2:3, gridExpand=TRUE)
addStyle(wb, "見積書", money_style, rows=9:(8+nrow(data_main)), cols=3, gridExpand=TRUE)

# 見積内訳：1142-2
writeData(wb, "見積内訳", "1142-2 現場分", startCol=2, startRow=2)
addStyle(wb, "見積内訳", section_title, rows=2, cols=2)
data_1142 <- data.frame(
  項目 = c("建物本体・外構撤去", "付帯工事・基礎撤去", "廃材処理・整地仕上"),
  小計 = c(1150000, 720000, 405000)
)
writeData(wb, "見積内訳", data_1142, startCol=2, startRow=4, colNames=TRUE)
addStyle(wb, "見積内訳", body_style, rows=5:(4+nrow(data_1142)), cols=2:3, gridExpand=TRUE)
# 合計を「項目／小計」の2列で出力（確実）
writeData(wb, "見積内訳", data.frame(項目="合計", 小計=sum_1142),
          startCol=2, startRow=8, colNames=FALSE)
addStyle(wb, "見積内訳", sum_style, rows=8, cols=2:3, gridExpand=TRUE)
addStyle(wb, "見積内訳", money_style, rows=8, cols=3, gridExpand=TRUE)

# 見積内訳：973-1
writeData(wb, "見積内訳", "973-1 現場分", startCol=2, startRow=11)
addStyle(wb, "見積内訳", section_title, rows=11, cols=2)
data_973 <- data.frame(
  項目 = c("建物撤去", "基礎撤去", "廃材処理"),
  小計 = c(480000, 320000, 334000)
)
writeData(wb, "見積内訳", data_973, startCol=2, startRow=13, colNames=TRUE)
addStyle(wb, "見積内訳", body_style, rows=14:(13+nrow(data_973)), cols=2:3, gridExpand=TRUE)
writeData(wb, "見積内訳", data.frame(項目="合計", 小計=sum_973),
          startCol=2, startRow=17, colNames=FALSE)
addStyle(wb, "見積内訳", sum_style, rows=17, cols=2:3, gridExpand=TRUE)
addStyle(wb, "見積内訳", money_style, rows=17, cols=3, gridExpand=TRUE)

# 共通まとめ
writeData(wb, "見積内訳", "共通まとめ", startCol=2, startRow=20)
addStyle(wb, "見積内訳", section_title, rows=20, cols=2)
data_total <- data.frame(
  項目 = c("合計（課税前）", "消費税（10%）", "合計（税込）"),
  金額 = c(sum_all, tax_amt, grand_total)
)
writeData(wb, "見積内訳", data_total, startCol=2, startRow=22, colNames=TRUE)
addStyle(wb, "見積内訳", sum_style, rows=23:(22+nrow(data_total)), cols=2:3, gridExpand=TRUE)
addStyle(wb, "見積内訳", money_style, rows=23:(22+nrow(data_total)), cols=3, gridExpand=TRUE)

# 根拠内訳（簡易表示）
writeData(wb, "根拠内訳", "数量・単価根拠（主要項目抜粋）", startCol=2, startRow=2)
addStyle(wb, "根拠内訳", title_style, rows=2, cols=2)
data_root <- data.frame(
  建物コード = c("1142-2","1142-2","973-1","973-1"),
  項目 = c("普通作業員","重機オペレーター","普通作業員","重機オペレーター"),
  数量 = c(20,5,10,3),
  単位 = c("人日","人日","人日","人日"),
  単価 = c(10000,12000,10000,12000),
  小計 = c(200000,60000,100000,36000)
)
writeData(wb, "根拠内訳", data_root, startCol=2, startRow=4, colNames=TRUE)
addStyle(wb, "根拠内訳", body_style, rows=5:(4+nrow(data_root)), cols=2:7, gridExpand=TRUE)
writeData(wb, "根拠内訳", data.frame(合計_1142=sum_1142, 合計_973=sum_973, 合計_総計=sum_all),
          startCol=2, startRow=12, colNames=TRUE)
addStyle(wb, "根拠内訳", sum_style, rows=13, cols=2:4, gridExpand=TRUE)

# 印刷設定
for(s in c("見積書","見積内訳","根拠内訳")){
  pageSetup(wb, s, orientation="portrait", paperSize=9, top=0.5, bottom=0.5, left=0.5, right=0.5)
  setHeaderFooter(wb, s, header = c("", paste0("&C", s, " ― 中野宅（木造住宅）取り壊し工事 ―"), ""), footer = c("", "&Cページ &P / &N", ""))
}

# 保存
cat("保存パス確認：", out_path, "\n")
cat("ワークブックシート名：", names(wb), "\n")
tryCatch({
  saveWorkbook(wb, out_path, overwrite=TRUE)
  cat("✅ ファイル保存成功：", out_path, "\n")
}, error = function(e) {
  cat("❌ 保存中にエラーが発生しました：", e$message, "\n")
})
