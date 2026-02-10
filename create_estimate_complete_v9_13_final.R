#C:/Users/user/Desktop/test7/debugTool7/create_estimate_complete_v9_13_final.R
# 実行手順
# setwd("C:/Users/user/Desktop/test7/debugTool7/")
# source("create_estimate_complete_v9_13_final.R")
# 
# Excel打ち出し
# shell.exec("C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v9_13_final.xlsx")

# > list.files(pattern = "create_estimate_complete")
# [1] "create_estimate_complete.R"               "create_estimate_complete_v7.R"           
# [3] "create_estimate_complete_v9.R"            "create_estimate_complete_v9_1.R"         
# [5] "create_estimate_complete_v9_10.R"         "create_estimate_complete_v9_10_writexl.R"
# [7] "create_estimate_complete_v9_12_writexl.R" "create_estimate_complete_v9_13_final.R"  
# [9] "create_estimate_complete_v9_14_full.R"    "create_estimate_complete_v9_2.R"         
# [11] "create_estimate_complete_v9_3.R"          "create_estimate_complete_v9_4.R"         
# [13] "create_estimate_complete_v9_5.R"          "create_estimate_complete_v9_5_fixed.R"   
# [15] "create_estimate_complete_v9_6.R"          "create_estimate_complete_v9_7.R"         
# [17] "create_estimate_complete_v9_8.R"          "create_estimate_complete_v9_9_fixed.R"   
# [19] "create_estimate_complete_v9_9_fixed2.R"   "create_estimate_complete_v9_9_safe.R"  
# これでフォルダ内にすべての履歴版が揃っており、
# 最も安定して動作確認が取れているのは次の 3 つです👇
# 
# バージョン	出力方法	特徴
# v9_10_writexl.R	✅ writexl使用	node stack overflow が出ない安定版
# v9_12_writexl.R	✅ writexl使用	書式整理済み（鏡・見積内訳・根拠内訳）
# v9_13_final.R	✅ 最終調整版（openxlsx版）	ただし openxlsx 不安定報告あり
###########コンソール実行結果###############
# > list.files(pattern = "create_estimate_complete")
# [1] "create_estimate_complete.R"               "create_estimate_complete_v7.R"         
# [3] "create_estimate_complete_v9.R"            "create_estimate_complete_v9_1.R"       
# [5] "create_estimate_complete_v9_10.R"         "create_estimate_complete_v9_10_writexl.R"
# [7] "create_estimate_complete_v9_12_writexl.R" "create_estimate_complete_v9_13_final.R"
# [9] "create_estimate_complete_v9_14_full.R"    "create_estimate_complete_v9_2.R"      
# [11] "create_estimate_complete_v9_3.R"          "create_estimate_complete_v9_4.R"      
# [13] "create_estimate_complete_v9_5.R"          "create_estimate_complete_v9_5_fixed.R"
# [15] "create_estimate_complete_v9_6.R"          "create_estimate_complete_v9_7.R"      
# [17] "create_estimate_complete_v9_8.R"          "create_estimate_complete_v9_9_fixed.R"
# [19] "create_estimate_complete_v9_9_fixed2.R"   "create_estimate_complete_v9_9_safe.R"    

# > setwd("C:/Users/user/Desktop/test7/debugTool7/")
# > source("debug_helpers.R")  # デバッグ補助を読み込み
# > source("create_estimate_complete_v9_12_writexl.R")  # 出力スクリプト実行
# ✅ 出力完了： C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v9_12_writexl.xlsx 
# 
# > check_excel_output("C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v9_12_writexl.xlsx")
# ✅ 出力ファイルを確認しました： C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v9_12_writexl.xlsx 
# [1] TRUE
# >
#   EXCELを開く
#   > shell.exec("C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v9_12_writexl.xlsx")
#  
 
####　中野家建物取り壊し見積書　　印刷用フォーマット以外完成品　　　####
# =====================================================
# create_estimate_complete_v9_13_final.R
# 最終安定版（正式フォーマット）
# =====================================================

library(openxlsx)
library(dplyr)

# 出力先
out_path <- "C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v9_13_final.xlsx"

# -----------------------------
# 金額定義
# -----------------------------
sum_1142 <- 2275000
sum_973  <- 1134000
sum_all  <- sum_1142 + sum_973
tax_rate <- 0.10
tax_amt  <- round(sum_all * tax_rate, -3)
grand_total <- sum_all + tax_amt

# -----------------------------
# ワークブック作成
# -----------------------------
wb <- createWorkbook()

addWorksheet(wb, "見積書")
addWorksheet(wb, "見積内訳")
addWorksheet(wb, "根拠内訳")

# -----------------------------
# スタイル定義（安全版）
# -----------------------------
title_style <- createStyle(
  fontName = "游ゴシック",
  fontSize = 18,
  textDecoration = "bold",
  halign = "center",
  valign = "center"
)

header_style <- createStyle(
  fontName = "游ゴシック",
  fontSize = 11,
  textDecoration = "bold",
  halign = "center",
  valign = "center",
  fgFill = "#F2F2F2",
  border = "TopBottomLeftRight"
)

body_style <- createStyle(
  fontName = "游ゴシック",
  fontSize = 10.5,
  halign = "left",
  valign = "center"
)

money_style <- createStyle(
  fontName = "游ゴシック",
  fontSize = 10.5,
  halign = "right",
  valign = "center",
  numFmt = "#,##0"
)

center_style <- createStyle(
  fontName = "游ゴシック",
  fontSize = 10.5,
  halign = "center",
  valign = "center"
)

# =====================================================
# 見積書（鏡）
# =====================================================
writeData(wb, "見積書", "見　積　書", startCol = 4, startRow = 2)
addStyle(wb, "見積書", title_style, rows = 2, cols = 4)

# 工事名
writeData(wb, "見積書", "工事名：中野宅（木造住宅）取り壊し工事（2か所）", startCol = 2, startRow = 5)

# 会社情報（右側）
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
writeData(wb, "見積書", company_info, startCol = 7, startRow = 5, colNames = FALSE)

# 金額表
mirror_data <- data.frame(
  建物コード = c("1142-2","973-1","合計（課税前）","消費税（10%）","合計（税込）"),
  内容 = c("一式（別紙参照）","一式（別紙参照）","","",""),
  金額 = c(sum_1142,sum_973,sum_all,tax_amt,grand_total)
)
writeData(wb, "見積書", mirror_data, startCol = 2, startRow = 14, colNames = TRUE)
addStyle(wb, "見積書", center_style, rows = 15, cols = 2:3, gridExpand = TRUE)
addStyle(wb, "見積書", money_style, rows = 15:(14 + nrow(mirror_data)), cols = 4, gridExpand = TRUE)

# =====================================================
# 見積内訳
# =====================================================
# 1142-2 現場分
writeData(wb, "見積内訳", "1142-2 現場分", startCol = 2, startRow = 2)
addStyle(wb, "見積内訳", header_style, rows = 2, cols = 2)
sheet_1142 <- data.frame(
  項目 = c("建物・外構一式撤去","基礎撤去","廃材処理・整地仕上","合計"),
  小計 = c(1150000,720000,405000,sum_1142)
)
writeData(wb, "見積内訳", sheet_1142, startCol = 2, startRow = 4, colNames = TRUE)
addStyle(wb, "見積内訳", money_style, rows = 5:(4 + nrow(sheet_1142)), cols = 3, gridExpand = TRUE)

# 973-1 現場分
writeData(wb, "見積内訳", "973-1 現場分", startCol = 2, startRow = 10)
addStyle(wb, "見積内訳", header_style, rows = 10, cols = 2)
sheet_973 <- data.frame(
  項目 = c("建物撤去","基礎撤去","廃材処理","合計"),
  小計 = c(480000,320000,334000,sum_973)
)
writeData(wb, "見積内訳", sheet_973, startCol = 2, startRow = 12, colNames = TRUE)
addStyle(wb, "見積内訳", money_style, rows = 13:(12 + nrow(sheet_973)), cols = 3, gridExpand = TRUE)

# 共通まとめ
writeData(wb, "見積内訳", "共通まとめ", startCol = 2, startRow = 18)
addStyle(wb, "見積内訳", header_style, rows = 18, cols = 2)
sheet_summary <- data.frame(
  項目 = c("合計（課税前）","消費税（10%）","合計（税込）"),
  金額 = c(sum_all,tax_amt,grand_total)
)
writeData(wb, "見積内訳", sheet_summary, startCol = 2, startRow = 20, colNames = TRUE)
addStyle(wb, "見積内訳", money_style, rows = 21:(20 + nrow(sheet_summary)), cols = 3, gridExpand = TRUE)

# =====================================================
# 根拠内訳
# =====================================================
root <- tribble(
  ~建物コード,~項目,~数量,~単位,~単価,~小計,
  "1142-2","普通作業員",30,"人日",22000,660000,
  "1142-2","重機オペレーター",5,"人日",28000,140000,
  "1142-2","交通誘導員（2名×5日）",10,"人日",19000,190000,
  "1142-2","バックホウ0.4m3リース",5,"日",17000,85000,
  "1142-2","4tダンプリース",5,"日",14000,70000,
  "973-1","普通作業員",15,"人日",22000,330000,
  "973-1","重機オペレーター",3,"人日",28000,84000,
  "973-1","交通誘導員（2名×3日）",6,"人日",19000,114000,
  "973-1","バックホウ0.4m3リース",3,"日",17000,51000,
  "973-1","4tダンプリース",3,"日",14000,42000
)
writeData(wb, "根拠内訳", root, startCol = 1, startRow = 1, colNames = TRUE)
addStyle(wb, "根拠内訳", center_style, rows = 1, cols = 1:6, gridExpand = TRUE)
addStyle(wb, "根拠内訳", money_style, rows = 2:(nrow(root)+1), cols = 5:6, gridExpand = TRUE)

# =====================================================
# 印刷設定
# =====================================================
for(s in c("見積書","見積内訳","根拠内訳")){
  pageSetup(wb, s, orientation = "portrait", paperSize = 9, scale = 90)
  setHeaderFooter(wb, s,
                  header = c("", paste0("&C", s, " ― 中野宅（木造住宅）取り壊し工事 ―"), ""),
                  footer = c("", "&Cページ &P / &N", ""))
}

# =====================================================
# 保存
# =====================================================
saveWorkbook(wb, out_path, overwrite = TRUE)
cat("✅ 出力完了：", out_path, "\n")
