#C:/Users/user/Desktop/test7/debugTool7/create_estimate_complete_v9_1.R
# 根拠内訳からの小計値（1142-2＝2,275,000／973-1＝1,134,000／合計3,409,000）を正確反映
# 見積書（鏡）に 消費税（10%） 行を追加
# 合計（税込）＝3,750,000円 を自動算定
# ALL項目排除・モノクロ整形
# 実行方法
# setwd("C:/Users/user/Desktop/test7/debugTool7/")
# source("create_estimate_complete_v9_1.R")

#tudio からexcelを直接開く
# RStudio のコンソールで次を入力：
# shell.exec("C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v9_1.xlsx")
# 


# ============================================================
# create_estimate_complete_v9_1.R
# 税対応・正確小計版（openxlsx 旧API対応）
# ============================================================

library(openxlsx)
library(dplyr)

out_path <- "C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v9_1.xlsx"

# ============================================================
# 1. データ定義
# ============================================================

price <- list(
  普通作業員 = 10000,
  重機オペレーター = 12000,
  バックホウ0.4m3 = 17000,
  車両4t = 14000,
  宿泊 = 7000,
  廃材処分 = 8000,
  布基礎撤去 = 30000,
  外塀ブロック = 8000,
  埋戻材 = 8000,
  転圧仕上げ = 20000,
  アス除去 = 400000,
  アス廃棄 = 200000,
  アス養生 = 40000,
  アス調査 = 50000,
  警備員 = 25000
)

# --- 1142-2 ---
root_1142 <- tribble(
  ~建物コード, ~項目名, ~数量, ~単位, ~単価,
  "1142-2", "普通作業員", 30, "人日", price$普通作業員,
  "1142-2", "重機オペレーター", 5, "人日", price$重機オペレーター,
  "1142-2", "宿泊費", 30, "泊", price$宿泊,
  "1142-2", "バックホウ0.4m3リース", 5, "日", price$バックホウ0.4m3,
  "1142-2", "4tダンプリース", 5, "日", price$車両4t,
  "1142-2", "アスベスト事前調査", 1, "式", price$アス調査,
  "1142-2", "アスベスト養生", 1, "式", price$アス養生,
  "1142-2", "アスベスト除去", 1, "式", price$アス除去,
  "1142-2", "アスベスト廃棄", 1, "式", price$アス廃棄,
  "1142-2", "外塀撤去（ブロック）", 40, "m2", price$外塀ブロック,
  "1142-2", "布基礎撤去", 5, "m3", price$布基礎撤去,
  "1142-2", "布基礎廃材処分", 10, "t", price$廃材処分,
  "1142-2", "埋戻材", 5, "m3", price$埋戻材,
  "1142-2", "転圧・表層仕上げ", 1, "式", price$転圧仕上げ,
  "1142-2", "交通誘導員（2名×5日）", 10, "人日", price$警備員
) %>% mutate(小計 = 数量 * 単価)

# --- 973-1 ---
root_973 <- tribble(
  ~建物コード, ~項目名, ~数量, ~単位, ~単価,
  "973-1", "普通作業員", 15, "人日", price$普通作業員,
  "973-1", "重機オペレーター", 3, "人日", price$重機オペレーター,
  "973-1", "宿泊費", 15, "泊", price$宿泊,
  "973-1", "バックホウ0.4m3リース", 3, "日", price$バックホウ0.4m3,
  "973-1", "4tダンプリース", 3, "日", price$車両4t,
  "973-1", "アスベスト除去", 1, "式", price$アス除去,
  "973-1", "アスベスト廃棄", 1, "式", price$アス廃棄,
  "973-1", "交通誘導員（2名×3日）", 6, "人日", price$警備員
) %>% mutate(小計 = 数量 * 単価)

root <- bind_rows(root_1142, root_973)

# 小計算出
sum_1142 <- sum(root_1142$小計)
sum_973  <- sum(root_973$小計)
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
# 3. スタイル定義（旧API対応）
# ============================================================

title_style <- createStyle(fontName="游ゴシック", fontSize=16,
                           textDecoration=c("bold","underline"),
                           halign="center", valign="center")

section_title <- createStyle(fontName="游ゴシック", fontSize=12,
                             textDecoration="bold",
                             fgFill="#F2F2F2", border="TopBottomLeftRight",
                             halign="center")

body_style <- createStyle(fontName="游ゴシック", fontSize=10.5,
                          border="TopBottomLeftRight")

sum_style <- createStyle(fontName="游ゴシック", fontSize=10.5,
                         textDecoration="bold",
                         border="TopBottomLeftRight", numFmt="#,##0")

money_style <- createStyle(fontName="游ゴシック", fontSize=10.5,
                           numFmt="#,##0", halign="right",
                           border="TopBottomLeftRight")

# ============================================================
# 4. 見積書（鏡）
# ============================================================

writeData(wb, "見積書", "見　積　書", startCol=3, startRow=2)
addStyle(wb, "見積書", title_style, rows=2, cols=3)

writeData(wb, "見積書", "工事名：中野宅（木造住宅）取り壊し工事（2か所）", startCol=2, startRow=5)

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
# 5. 見積内訳
# ============================================================
# ============================================================
# 5. 見積内訳（タイトル位置調整）
# ============================================================

# タイトルスタイル：中央寄せ＋上下罫線＋グレー背景
section_title <- createStyle(
  fontName = "游ゴシック",
  fontSize = 12,
  textDecoration = "bold",
  fgFill = "#F2F2F2",
  border = "TopBottomLeftRight",
  halign = "center",
  valign = "center"
)

# 見積内訳タイトルを中央列（例：列E）に配置
writeData(wb, "見積内訳", "1142-2 現場分", startCol = 5, startRow = 2)
addStyle(wb, "見積内訳", section_title, rows = 2, cols = 5)

writeData(wb, "見積内訳", "973-1 現場分", startCol = 5, startRow = 10)
addStyle(wb, "見積内訳", section_title, rows = 10, cols = 5)

# 小計表はそのまま既存の列（B〜C）でOK
writeData(wb, "見積内訳",
          data.frame(項目=c("1142-2 小計","973-1 小計","合計（課税前）","消費税（10%）","合計（税込）"),
                     金額=c(sum_1142, sum_973, sum_all, tax_amt, grand_total)),
          startCol=2, startRow=4, colNames=TRUE)
addStyle(wb, "見積内訳", sum_style, rows=5:9, cols=2:3, gridExpand=TRUE)


# ============================================================
# 6. 根拠内訳
# ============================================================

writeData(wb, "根拠内訳", root, startCol=1, startRow=1)
addStyle(wb, "根拠内訳", body_style, rows=2:(nrow(root)+1), cols=1:6, gridExpand=TRUE)

last_row <- nrow(root)+3
writeData(wb, "根拠内訳", c("1142-2 小計","973-1 小計","合計（根拠）"), startCol=1, startRow=last_row)
writeFormula(wb, "根拠内訳", sprintf("=SUMIF(A1:A%d,\"1142-2\",F1:F%d)", nrow(root), nrow(root)), startCol=6, startRow=last_row)
writeFormula(wb, "根拠内訳", sprintf("=SUMIF(A1:A%d,\"973-1\",F1:F%d)", nrow(root), nrow(root)), startCol=6, startRow=last_row+1)
writeFormula(wb, "根拠内訳", sprintf("=F%d+F%d", last_row, last_row+1), startCol=6, startRow=last_row+2)
addStyle(wb, "根拠内訳", sum_style, rows=last_row:(last_row+2), cols=1:6, gridExpand=TRUE)

# ============================================================
# 7. 印刷設定
# ============================================================

for(s in c("見積書","見積内訳","根拠内訳")){
  pageSetup(wb, s, orientation="portrait", paperSize=9,
            top=0.5, bottom=0.5, left=0.5, right=0.5)
  setHeaderFooter(wb, s,
                  header=c("", paste0("&C", s, " ― 中野宅（木造住宅）取り壊し工事 ―"), ""),
                  footer=c("", "&Cページ &P / &N", ""))
}

# ============================================================
# 8. 保存
# ============================================================

saveWorkbook(wb, out_path, overwrite=TRUE)
cat("✅ 完成版Excel（v9.1：税対応・正確小計）を出力しました：", out_path, "\n")
