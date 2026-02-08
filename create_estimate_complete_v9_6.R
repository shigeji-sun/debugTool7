#C:/Users/user/Desktop/test7/debugTool7/create_estimate_complete_v9_6.R

# create_estimate_complete_v9_6.R

# create_estimate_complete_v9_6.R
# RStudioで実行可能な完全版

# create_estimate_complete_v9_6.R

library(openxlsx)
library(dplyr)

# -------------------------
# 出力先ファイル
# -------------------------
out_path <- "C:/Users/user/Desktop/test7/debugTool7/estimate_complete_v9_6.xlsx"

# -------------------------
# データ読み込み
# -------------------------
# Excelファイルに事前に整理した「根拠内訳」を用意してください
input_path <- "C:/Users/user/Desktop/test7/debugTool7/root_data.xlsx"
root <- read.xlsx(input_path, sheet = 1, colNames = TRUE, detectDates = FALSE, skipEmptyRows = TRUE)

# -------------------------
# データ整形・計算
# -------------------------
# 小計が未設定の場合は計算（数量 * 単価）
if(!"小計" %in% colnames(root) || any(is.na(root$小計))) {
  root <- root %>%
    mutate(小計 = 数量 * 単価)
}

# 建物コードごとの小計集計
summary_by_building <- root %>%
  group_by(建物コード) %>%
  summarise(合計 = sum(小計, na.rm = TRUE))

# 総計
sum_all <- sum(summary_by_building$合計)
tax_rate <- 0.10
tax_amt <- round(sum_all * tax_rate, -3)
grand_total <- sum_all + tax_amt

# -------------------------
# Excel出力
# -------------------------
wb <- createWorkbook()

# 根拠内訳シート
addWorksheet(wb, "根拠内訳")
writeData(wb, "根拠内訳", root)

# 集計シート
addWorksheet(wb, "建物別集計")
writeData(wb, "建物別集計", summary_by_building)

# 総計シート
addWorksheet(wb, "総計")
writeData(wb, "総計", data.frame(項目 = c("合計", "消費税", "総合計"),
                               金額 = c(sum_all, tax_amt, grand_total)))

# Excel保存
saveWorkbook(wb, out_path, overwrite = TRUE)

# Windowsなら出力ファイルを開く
shell.exec(out_path)

    
