#C:/Users/user/Desktop/test7/debugTool7/create_estimate_complete_v7.R
#source("create_estimate_complete_v7.R") を実行。
# 実行後、コンソールに
# # ✅ 完成版Excelを出力しました： C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v7.xlsx
# > source("create_estimate_complete_v7.R")
# ✅ 完成版Excelを出力しました： C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v7.xlsx 

# 上記が表示されれば見積書がExcelで完成されている
#excelファイルの起動方法は以下を実行
# shell.exec("C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v7.xlsx")
# または：
# 
# system("start excel C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v7.x
# =========================================================
# 見積書完成版 v7
# 中野宅（木造住宅）取り壊し工事
# =========================================================
#install.packages(c("openxlsx","dplyr"))

library(openxlsx)
library(dplyr)

# 出力先
out_path <- "C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v7.xlsx"

# --------------------------------------------
# 単価定義（暫定固定値、参考記述なし）
# --------------------------------------------
price <- list(
  普通作業員 = 10000,
  
  重機オペレーター = 12000,
  バックホウ_0_4 = 17000,
  車両_4t = 14000,
  廃材処分_t = 8000,
  家財処分_式 = 50000,
  衣類処分_式 = 5000,
  宿泊_泊 = 7000,
  アス調査 = 50000,
  アス養生 = 40000,
  アス除去 = 120000,
  アス廃棄 = 60000,
  アス防護 = 10000,
  粉塵_散水 = 25000,
  粉塵_養生 = 50000,
  粉塵_防護具 = 8000,
  粉塵_清掃 = 15000,
  警備_人日 = 25000,
  道路使用申請 = 5000,
  道路占用申請 = 5000,
  規制資機材 = 10000,
  ブロック廃材_t単価 = 8000,
  埋戻材_m3 = 8000,
  転圧仕上げ = 20000
)

# --------------------------------------------
# 根拠内訳（数量×単価）
# --------------------------------------------
root <- tribble(
  ~建物コード, ~項目, ~数量, ~単位, ~単価,
  "ALL","普通作業員",10,"人日",price$普通作業員,
  "ALL","重機オペレーター",4,"人日",price$重機オペレーター,
  "ALL","バックホウ0.4m3リース",5,"日",price$バックホウ_0_4,
  "ALL","4tダンプリース",5,"日",price$車両_4t,
  "ALL","家財・什器撤去",1,"式",price$家財処分_式,
  "ALL","家財処分",0.5,"t",price$廃材処分_t,
  "ALL","衣類処分",1,"式",price$衣類処分_式,
  "ALL","宿泊費",5,"泊",price$宿泊_泊,
  # アスベスト関連
  "ALL","アスベスト事前調査",1,"式",price$アス調査,
  "ALL","アスベスト養生",1,"式",price$アス養生,
  "ALL","アスベスト除去",1,"式",price$アス除去,
  "ALL","アスベスト廃棄",1,"式",price$アス廃棄,
  "ALL","防護具・特殊清掃",1,"式",price$アス防護,
  # 粉塵対策
  "ALL","散水設備設置・運転",1,"式",price$粉塵_散水,
  "ALL","飛散防止養生",1,"式",price$粉塵_養生,
  "ALL","防塵マスク・防護具",1,"式",price$粉塵_防護具,
  "ALL","現場清掃・粉塵回収",1,"式",price$粉塵_清掃,
  # 交通警備
  "ALL","交通誘導員（2名×5日）",10,"人日",price$警備_人日,
  "ALL","道路使用許可申請",1,"式",price$道路使用申請,
  "ALL","道路占用許可申請",1,"式",price$道路占用申請,
  "ALL","規制資機材設置・撤去",1,"式",price$規制資機材,
  # 外塀・布基礎（1142-2）
  "1142-2","外塀撤去（ブロック）",40,"m2",NA_real_,
  "1142-2","外塀廃材処分",12,"t",price$ブロック廃材_t単価,
  "1142-2","布基礎撤去",5,"m3",NA_real_,
  "1142-2","布基礎廃材処分",10,"t",price$ブロック廃材_t単価,
  "1142-2","埋戻材",5,"m3",price$埋戻材_m3,
  "1142-2","転圧・表層仕上げ",1,"式",price$転圧仕上げ,
  "1142-2","重機（外塀）日数",1,"日",price$バックホウ_0_4,
  "1142-2","車両（外塀）日数",1,"日",price$車両_4t,
  "1142-2","労務（外塀）",3,"人日",price$普通作業員,
  "1142-2","養生・清掃（外塀）",1,"式",10000
) %>% mutate(小計 = NA_real_)

# --------------------------------------------
# Workbook作成
# --------------------------------------------
wb <- createWorkbook()

# =========================================================
# 1. 見積書（鏡）
# =========================================================
addWorksheet(wb, "見積書", gridLines = FALSE)

# タイトル
writeData(wb, "見積書", "見　積　書", startCol = 3, startRow = 2)
addStyle(wb, "見積書", createStyle(fontSize = 18, textDecoration = "bold"), rows = 2, cols = 3)

# 工事名
writeData(wb, "見積書", "工事名：中野宅（木造住宅）取り壊し工事", startCol = 3, startRow = 4)
addStyle(wb, "見積書", createStyle(fontSize = 11, textDecoration = "bold"), rows = 4, cols = 3)

# 物件行
mirror_df <- data.frame(
  対象 = c("1142-2","973-1","合計（税込）"),
  内容 = c("1式（別紙参照）","1式（別紙参照）",""),
  金額 = c("","",NA)
)
writeData(wb, "見積書", mirror_df, startCol = 3, startRow = 6)
# 合計式
writeFormula(wb, "見積書", x = "=根拠内訳!F200", startCol = 5, startRow = 8)
addStyle(wb, "見積書", createStyle(fontSize = 14, textDecoration = "bold"), rows = 8, cols = 5)

# 業者情報（右上）
company_info <- c(
  "石内地産株式会社",
  "宅地建物取引士（広島）第013659号",
  "不動産キャリアパーソン認定　第34-000281号",
  "mobile：090-3633-4050",
  "広島県知事免許（１）第11151号",
  "〒731-5102",
  "広島市佐伯区五日市町大字石内12261番地1",
  "TEL：082-928-0394　FAX：082-928-1901",
  "E-mail：ic-chisan@aquamarine.bforth.com"
)
writeData(wb, "見積書", data.frame(X=company_info), startCol = 8, startRow = 2, colNames = FALSE)
addStyle(wb, "見積書", createStyle(fontName = "Meiryo UI", fontSize = 10), rows = 2:(2+length(company_info)), cols = 8, gridExpand = TRUE)

# =========================================================
# 2. 見積内訳（建物別小計一覧）
# =========================================================
addWorksheet(wb, "見積内訳")
writeData(wb, "見積内訳", data.frame(建物コード=c("1142-2","973-1","ALL","合計"), 小計=c(NA,NA,NA,NA)))
writeFormula(wb, "見積内訳", "=SUMIF(根拠内訳!A:A,\"1142-2\",根拠内訳!F:F)", startCol = 2, startRow = 2)
writeFormula(wb, "見積内訳", "=SUMIF(根拠内訳!A:A,\"973-1\",根拠内訳!F:F)", startCol = 2, startRow = 3)
writeFormula(wb, "見積内訳", "=SUMIF(根拠内訳!A:A,\"ALL\",根拠内訳!F:F)", startCol = 2, startRow = 4)
writeFormula(wb, "見積内訳", "=B2+B3+B4", startCol = 2, startRow = 5)

# =========================================================
# 3. 根拠内訳（数量・単価明細）
# =========================================================
addWorksheet(wb, "根拠内訳")
writeData(wb, "根拠内訳", root, startCol = 1, startRow = 1)
for(i in 2:(nrow(root)+1)){
  writeFormula(wb,"根拠内訳",sprintf("=C%d*E%d",i,i),startCol=6,startRow=i)
}
# 小計・合計部
last_row <- nrow(root)+3
writeData(wb,"根拠内訳",c("1142-2 小計","973-1 小計","共通 小計","合計（根拠）"),startCol=1,startRow=last_row)
writeFormula(wb,"根拠内訳",sprintf('=SUMIF(A2:A%d,"1142-2",F2:F%d)',nrow(root)+1,nrow(root)+1),startCol=6,startRow=last_row)
writeFormula(wb,"根拠内訳",sprintf('=SUMIF(A2:A%d,"973-1",F2:F%d)',nrow(root)+1,nrow(root)+1),startCol=6,startRow=last_row+1)
writeFormula(wb,"根拠内訳",sprintf('=SUMIF(A2:A%d,"ALL",F2:F%d)',nrow(root)+1,nrow(root)+1),startCol=6,startRow=last_row+2)
writeFormula(wb,"根拠内訳",sprintf('=F%d+F%d+F%d',last_row,last_row+1,last_row+2),startCol=6,startRow=last_row+3)
addStyle(wb,"根拠内訳",createStyle(fontSize=11,fgFill="#FFD966",textDecoration="bold"),rows=last_row+3,cols=6)

# 見積書合計リンク
writeFormula(wb,"見積書",sprintf("=根拠内訳!F%d",last_row+3),startCol=5,startRow=8)

# --------------------------------------------
# 印刷設定
# --------------------------------------------
for(s in c("見積書","見積内訳","根拠内訳")){
  title_txt <- switch(s,
                      "見積書"="見積書（鏡）",
                      "見積内訳"="見積内訳　―　中野宅（木造住宅）取り壊し工事　―",
                      "根拠内訳"="根拠内訳　―　中野宅（木造住宅）取り壊し工事　―"
  )
  pageSetup(wb, s, orientation="portrait", paperSize=9, scale=95)
  setHeaderFooter(
    wb, s,
    header = c("", paste0("&C", title_txt), ""),
    footer = c("", "&Cページ &P / &N", "")
  )
}

  
# 保存
saveWorkbook(wb, out_path, overwrite=TRUE)
cat("✅ 完成版Excelを出力しました：", out_path, "\n")
