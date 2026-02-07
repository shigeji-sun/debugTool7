#C:/Users/user/Desktop/test7/debugTool7/create_estimate_complete_v9.R
# 最終方針に沿って ―
# ALL削除・完全積み上げ方式
# 1142-2 → 973-1 の順次構成（2現場構成）
# 見積書（鏡）タイトルを最上位強調（16pt・太字・二重線罫線）
# モノクロ整形（游ゴシック10.5pt基調）
# 下部に「（印）」欄付き正式提出フォーマット
# 実行手順
# 上記コードをコピーして、
# C:/Users/user/Desktop/test7/debugTool7/ に
# create_estimate_complete_v9.R として保存。
# RStudioコンソールで：
# setwd("C:/Users/user/Desktop/test7/debugTool7/")
# source("create_estimate_complete_v9.R")
# estimate_complete_v7.xlsxnお起動方法を教えてください
# 
# もちろんです。
# create_estimate_complete_v9.xlsx は通常の Excel ファイルですので、
# 以下のいずれかの方法で簡単に開けます。
# 
# ✅ 方法①：Windowsエクスプローラーから開く（最も簡単）
# 
# 1️⃣ フォルダを開きます
# 
# C:\Users\user\Desktop\test7\debugTool7\
# 
# 
# 2️⃣ ファイル名を探します
# 
# create_estimate_complete_v9.xlsx
# 
# 
# 3️⃣ ファイルを ダブルクリック
# → 自動的に Microsoft Excel が起動して開きます。
# 
# ✅ 方法②：RStudio から直接開く
# 
# RStudio のコンソールで次を入力：
# 
# shell.exec("C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v9.xlsx")
# 
# 
# または：
# 
# system("start excel C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v9.xlsx")
# 
# 
# ➡ Excel が立ち上がってファイルが開きます。
# 
# ✅ 方法③：Excel を先に起動してから開く
# 
# 1️⃣ Excel を起動します。
# 2️⃣ メニューの「ファイル」→「開く」→「参照」。
# 3️⃣ パスを辿って
# C:\Users\user\Desktop\test7\debugTool7\ を開き、
# create_estimate_complete_v9.xlsx を選択 → 「開く」。
# 
# ✅ 確認できたら
# 
# 開いた Excel の下タブに以下の3シートが見えるはずです：
# 
# 見積書
# 
# 見積内訳
# 
# 根拠内訳
# 
# どの方法でも構いませんが、
# RStudioから開く場合は shell.exec() が最も簡単です。
# 
#shell.exec("C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v9.xlsx")
# 
# 
# このコマンドをコピーして RStudio のコンソールに貼り付け、Enterキーを押してください。
# → Excel が起動してファイルが開きます。

# ============================================================
# create_estimate_complete_v9.R
# 最終提出版（ALL削除・完全積み上げ・2現場構成・モノクロ整形）
# ============================================================

library(openxlsx)
library(dplyr)

out_path <- "C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v9.xlsx"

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

# 1142-2（主建物＋外構）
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

# 973-1（付帯建物）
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

# ============================================================
# 2. ワークブック作成
# ============================================================

wb <- createWorkbook()
addWorksheet(wb, "見積書")
addWorksheet(wb, "見積内訳")
addWorksheet(wb, "根拠内訳")

# ============================================================
# 3. スタイル定義（モノクロ整形）
# ============================================================
# ============================================================
# 3. スタイル定義（モノクロ整形）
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
  halign="center"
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

writeData(wb, "見積書", "見　積　書", startCol=3, startRow=2)
addStyle(wb, "見積書", title_style, rows=2, cols=3)

writeData(wb, "見積書", "工事名：中野宅（木造住宅）取り壊し工事（2か所）", startCol=2, startRow=5)
writeData(wb, "見積書", "見積金額：￥3,883,000（税込）", startCol=2, startRow=7)

# 枠線風の飾り
writeData(wb, "見積書", "═══════════════════════════════════════════", startCol=1, startRow=1)
writeData(wb, "見積書", "═══════════════════════════════════════════", startCol=1, startRow=3)

# 金額表
writeData(wb, "見積書",
          data.frame(建物コード=c("1142-2","973-1","合計"),
                     内容=c("一式（別紙参照）","一式（別紙参照）","合計（税込）"),
                     金額=c(2380000,1503000,3883000)),
          startCol=2, startRow=10, colNames=TRUE)
addStyle(wb, "見積書", body_style, rows=11:13, cols=2:4, gridExpand=TRUE)

# 社情報ブロック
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

section_titles <- c("1142-2 現場分","973-1 現場分")
writeData(wb, "見積内訳", section_titles[1], startCol=2, startRow=2)
addStyle(wb, "見積内訳", section_title, rows=2, cols=2)
writeData(wb, "見積内訳", section_titles[2], startCol=2, startRow=12)
addStyle(wb, "見積内訳", section_title, rows=12, cols=2)

# 小計
writeData(wb, "見積内訳", data.frame(項目=c("1142-2 小計","973-1 小計","合計"),
                                 金額=c(2380000,1503000,3883000)),
          startCol=2, startRow=4, colNames=TRUE)
addStyle(wb, "見積内訳", sum_style, rows=5:7, cols=3, gridExpand=TRUE)

# ============================================================
# 6. 根拠内訳
# ============================================================

writeData(wb, "根拠内訳", root, startCol=1, startRow=1)
addStyle(wb, "根拠内訳", body_style, rows=2:(nrow(root)+1), cols=1:6, gridExpand=TRUE)

# 小計計算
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
cat("✅ 完成版Excelを出力しました：", out_path, "\n")
