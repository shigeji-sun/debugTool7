#C:/Users/user/Desktop/test7/debugTool7/create_estimate_complete_v9_2.R
# 実行方法
# setwd("C:/Users/user/Desktop/test7/debugTool7/")
# source("create_estimate_complete_v9_2.R")

#tudio からexcelを直接開く
# RStudio のコンソールで次を入力：
# shell.exec("C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v9_2.xlsx")
# 





# ============================================================
# create_estimate_complete_v9_2.R
# 最終提出用（1142-2／973-1／共通）三分構成 + 消費税対応
# ============================================================

library(openxlsx)
library(dplyr)

# 出力先
out_path <- "C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v9_2.xlsx"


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

title_style <- createStyle(
  fontName="游ゴシック",
  fontSize=16,
  textDecoration=c("bold","underline"),
  halign="center",
  valign="center"
)

section_title <- createStyle(
  fontName="游ゴシック",
  fontSize=12,
  textDecoration="bold",
  fgFill="#F2F2F2",
  border="TopBottomLeftRight",
  halign="center",
  valign="center"
)

body_style <- createStyle(
  fontName="游ゴシック",
  fontSize=10.5,
  border="TopBottomLeftRight"
)

sum_style <- createStyle(
  fontName="游ゴシック",
  fontSize=10.5,
  textDecoration="bold",
  border="TopBottomLeftRight",
  numFmt="#,##0"
)

money_style <- createStyle(
  fontName="游ゴシック",
  fontSize=10.5,
  numFmt="#,##0",
  halign="right",
  border="TopBottomLeftRight"
)

# ============================================================
# 4. 見積書（鏡）
# ============================================================

writeData(wb, "見積書", "見　積　書", startCol=5, startRow=2)
addStyle(wb, "見積書", title_style, rows=2, cols=5)

writeData(wb, "見積書",
          "工事名：中野宅（木造住宅）取り壊し工事（2か所）",
          startCol=2, startRow=5)

data_main <- data.frame(
  建物コード = c("1142-2","973-1","合計（課税前）","消費税（10%）","合計（税込）"),
  内容 = c("一式（別紙参照）","一式（別紙参照）","","",""),
  金額 = c(sum_1142, sum_973, sum_all, tax_amt, grand_total)
)

writeData(wb, "見積書", data_main, startCol=2, startRow=8, colNames=TRUE)
addStyle(wb, "見積書", body_style, rows=9:(9+nrow(data_main)), cols=2:4, gridExpand=TRUE)

company_info <- c(
  "石内地産株式会社",
  "宅地建物取引士（広島）第013659号",
  "不動産キャリアパーソン認定　第34-000281号",
  "mobile：090-3633-4050",
  "広島県知事免許（１）第11151号",
  "〒731-5102 広島市佐伯区五日市町大字石内12261番地1",
  "TEL：082-928-0394　FAX：082-928-1901",
  "E-mail：ic-chisan@aquamarine.bforth.com",
  "（印）＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿"
)
writeData(wb, "見積書", company_info, startCol=6, startRow=5, colNames=FALSE)

# ============================================================
# 5. 見積内訳（3ブロック構成）
# ============================================================

# --- 1142-2ブロック
writeData(wb, "見積内訳", "1142-2 現場分", startCol=2, startRow=2)
addStyle(wb, "見積内訳", section_title, rows=2, cols=2)

data_1142 <- data.frame(
  項目 = c("建物本体・外構撤去", "付帯工事・基礎撤去", "廃材処理・整地仕上"),
  小計 = c(1150000, 720000, 405000)
)
writeData(wb, "見積内訳", data_1142, startCol=2, startRow=4, colNames=TRUE)
addStyle(wb, "見積内訳", body_style, rows=5:(4+nrow(data_1142)), cols=2:3, gridExpand=TRUE)

# ↓↓↓ colNames=FALSE に変更
writeData(wb, "見積内訳", data.frame(合計=2275000), startCol=3, startRow=9, colNames=FALSE)
addStyle(wb, "見積内訳", sum_style, rows=9, cols=3, gridExpand=TRUE)

# --- 973-1ブロック
writeData(wb, "見積内訳", "973-1 現場分", startCol=2, startRow=12)
addStyle(wb, "見積内訳", section_title, rows=12, cols=2)

data_973 <- data.frame(
  項目 = c("建物撤去", "基礎撤去", "廃材処理"),
  小計 = c(480000, 320000, 334000)
)
writeData(wb, "見積内訳", data_973, startCol=2, startRow=14, colNames=TRUE)
addStyle(wb, "見積内訳", body_style, rows=15:(14+nrow(data_973)), cols=2:3, gridExpand=TRUE)

# ↓↓↓ colNames=FALSE に変更
writeData(wb, "見積内訳", data.frame(合計=1134000), startCol=3, startRow=19, colNames=FALSE)
addStyle(wb, "見積内訳", sum_style, rows=19, cols=3, gridExpand=TRUE)

# --- 共通まとめ
writeData(wb, "見積内訳", "共通まとめ", startCol=2, startRow=22)
addStyle(wb, "見積内訳", section_title, rows=22, cols=2)

data_total <- data.frame(
  項目 = c("合計（課税前）", "消費税（10%）", "合計（税込）"),
  金額 = c(sum_all, tax_amt, grand_total)
)
writeData(wb, "見積内訳", data_total, startCol=2, startRow=24, colNames=TRUE)
addStyle(wb, "見積内訳", sum_style, rows=25:(24+nrow(data_total)), cols=2:3, gridExpand=TRUE)
# --- 共通まとめ
writeData(wb, "見積内訳", "共通まとめ", startCol=2, startRow=22)
addStyle(wb, "見積内訳", section_title, rows=22, cols=2)

summary_tbl <- data.frame(
  項目 = c("合計（課税前）", "消費税（10%）", "合計（税込）"),
  金額 = c(sum_all, tax_amt, grand_total)
)
writeData(wb, "見積内訳", summary_tbl, startCol=2, startRow=24, colNames=TRUE)
addStyle(wb, "見積内訳", sum_style, rows=25:(24+nrow(summary_tbl)), cols=2:3, gridExpand=TRUE)

# ============================================================
# 6. 根拠内訳（概要のみ／整形省略）
# ============================================================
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
          startCol=2, startRow=12)
addStyle(wb, "根拠内訳", sum_style, rows=12, cols=2:4, gridExpand=TRUE)

# ============================================================
# 7. 印刷設定（簡略）
# ============================================================
for(s in c("見積書","見積内訳","根拠内訳")){
  pageSetup(wb, s, orientation="portrait", paperSize=9, scale=95)
}

# ============================================================
# 8. 保存（デバッグ出力付き）
# ============================================================

cat("保存パス確認：", out_path, "\n")
cat("ワークブックシート名：", names(wb), "\n")

tryCatch({
  saveWorkbook(wb, out_path, overwrite=TRUE)
  cat("✅ ファイル保存成功：", out_path, "\n")
}, error = function(e) {
  cat("❌ 保存中にエラーが発生しました：", e$message, "\n")
})