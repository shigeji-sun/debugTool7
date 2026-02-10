#C:/Users/user/Desktop/test7/debugTool7/create_estimate_final.R
# 実行用
# setwd("C:/Users/user/Desktop/test7/debugTool7/")
# source("create_estimate_final.R")
# 打ち出用
# shell.exec("C:/Users/user/Desktop/test7/estimate_final.xlsx ")


# create_estimate_final.R
# 現状まで修正済み：建物コード・明細・小計・合計

# ライブラリ
library(openxlsx)

# 出力用Excelファイルパス
output_file <- "C:/Users/user/Desktop/test7/estimate_final.xlsx"

# データ作成
estimate_data <- data.frame(
  建物コード = c("1142-2", "1142-2", "1142-2",
            "973-1", "973-1", "973-1"),
  項目       = c("材料費", "工事費", "設備費",
               "材料費", "工事費", "設備費"),
  数量       = c(10, 1, 1, 5, 1, 1),
  単位       = c("個", "式", "式", "個", "式", "式"),
  単価       = c(50000, 1500000, 275000, 100000, 500000, 134000),
  小計       = c(500000, 1500000, 275000, 500000, 500000, 134000)
)

# 建物ごとの小計を計算
building_codes <- unique(estimate_data$建物コード)
subtotal_rows <- data.frame()
for(code in building_codes){
  sub_total <- sum(estimate_data$小計[estimate_data$建物コード == code])
  subtotal_rows <- rbind(subtotal_rows,
                         data.frame(建物コード = code,
                                    項目 = "小計",
                                    数量 = NA,
                                    単位 = NA,
                                    単価 = NA,
                                    小計 = sub_total))
}

# 合計
total_sum <- sum(subtotal_rows$小計)
total_row <- data.frame(建物コード = "合計",
                        項目 = NA,
                        数量 = NA,
                        単位 = NA,
                        単価 = NA,
                        小計 = total_sum)

# 最終データ結合
final_data <- rbind(estimate_data, subtotal_rows, total_row)

# Excel出力
wb <- createWorkbook()
addWorksheet(wb, "見積")
writeData(wb, sheet = "見積", x = final_data, startCol = 1, startRow = 1, withFilter = TRUE)

# ヘッダー直下と建物ごとの明細最下行に下罫線を引く
header_row <- 1
for(code in building_codes){
  last_row <- max(which(final_data$建物コード == code))
  addStyle(wb, sheet = "見積",
           style = createStyle(border = "bottom", borderStyle = "thin"),
           rows = last_row, cols = 1:ncol(final_data), gridExpand = TRUE)
}
# ヘッダー下
addStyle(wb, sheet = "見積",
         style = createStyle(border = "bottom", borderStyle = "thin"),
         rows = header_row, cols = 1:ncol(final_data), gridExpand = TRUE)

# 保存
saveWorkbook(wb, output_file, overwrite = TRUE)

cat("Excel出力完了:", output_file, "\n")
