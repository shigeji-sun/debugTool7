#C:/Users/user/Desktop/test7/debugTool7/debug_helpers.R

# 名前を debug_helpers.R にして保存
# 保存先フォルダ：
# C:\Users\user\Desktop\test7\debugTool7\
# （ファイル名の末尾に「.txt」がついていないことを確認してください）
# 
# 確認コマンド（Rのコンソールで実行）
# setwd("C:/Users/user/Desktop/test7/debugTool7/")
# list.files(pattern = "debug_helpers")
# 結果
# [1] "debug_helpers.R"
# と出ればOKです。
# 実行テスト
# source("debug_helpers.R")
# test_write("C:/Users/user/Desktop/test7/debugTool7/")
# 結果に
# ✅ writexl による書き込みテスト成功：
# C:/Users/user/Desktop/test7/debugTool7/\file10e46e4c67ef.xlsx 
#[1] "C:/Users/user/Desktop/test7/debugTool7/\\file10e46e4c67ef.xlsx"
# と表示されれば準備完了です。
# 
# これで quick_run.R や create_estimate_complete_final.R も
# 問題なく連動する状態になります。

######## 現状確認  ################
# チェック項目	結果	判定
# debug_helpers.R の配置	✔ 存在（確認済）	✅ OK
# source("debug_helpers.R") の実行	✔ 成功	✅ OK
# writexl 出力機能	✔ 成功（Excel ファイル生成）	✅ OK
# R の動作状態	✔ 安定（node stack overflow なし）	✅ OK
# 
# つまり、
# 書き込みライブラリ（writexl）・補助関数群・環境パス設定のすべてが正しく構成済み
# という状態です。
# 次にやること（ここで「見積書」本体を出す）
# 1️⃣ 以下をそのまま R コンソールに貼り付け：
# setwd("C:/Users/user/Desktop/test7/debugTool7/")
# source("create_estimate_complete_final.R")
# 
# 2️⃣ 実行後に下記で出力ファイルを確認：
# check_excel_output("C:/Users/user/Desktop/test7/debugTool7/estimate_complete_final.xlsx")
# 
# 
# 3️⃣ 問題なく出力されていれば：
# shell.exec("C:/Users/user/Desktop/test7/debugTool7/estimate_complete_final.xlsx")
# で Excel が開きます。


###################################################
# debug_helpers.R
# ---- デバッグ補助スクリプト ----
###################################################
library(dplyr)
library(writexl)

# 簡易ログ出力関数
write_debug_log <- function(msg, path="debug_log.txt", append=TRUE){
  ts <- format(Sys.time(), "%Y-%m-%d %H:%M:%S")
  line <- paste0("[", ts, "] ", msg, "\n")
  cat(line, file = path, append = append)
}

# 出力ファイルの存在・整合チェック
check_excel_output <- function(out_path){
  ok <- file.exists(out_path)
  write_debug_log(paste("check_excel_output:", out_path, "exists=", ok))
  if (ok) {
    cat("✅ 出力ファイルを確認しました：", out_path, "\n")
  } else {
    cat("❌ 出力ファイルが見つかりません：", out_path, "\n")
  }
  return(ok)
}

# root, sums を検算する関数
verify_root_and_sums <- function(root_df, expected_sum_1142=NULL, expected_sum_973=NULL){
  root_df <- root_df %>% mutate(小計 = as.numeric(小計))
  calc1142 <- sum(root_df %>% filter(建物コード=="1142-2") %>% pull(小計), na.rm=TRUE)
  calc973  <- sum(root_df %>% filter(建物コード=="973-1") %>% pull(小計), na.rm=TRUE)
  calc_all <- calc1142 + calc973
  write_debug_log(paste0("calc1142=", calc1142, ", calc973=", calc973, ", calc_all=", calc_all))
  if(!is.null(expected_sum_1142) && expected_sum_1142 != calc1142){
    write_debug_log(paste("⚠ 差異：expected_sum_1142=", expected_sum_1142, "→ 実際=", calc1142))
  }
  if(!is.null(expected_sum_973) && expected_sum_973 != calc973){
    write_debug_log(paste("⚠ 差異：expected_sum_973=", expected_sum_973, "→ 実際=", calc973))
  }
  cat("✅ 自動検算結果：1142-2=", format(calc1142, big.mark=","), 
      " / 973-1=", format(calc973, big.mark=","), 
      " / 合計=", format(calc_all, big.mark=","), "\n")
  return(list(calc1142=calc1142, calc973=calc973, calc_all=calc_all))
}

# writexl テスト（確認用）
test_write <- function(folder){
  tmp <- tempfile(tmpdir = folder, fileext = ".xlsx")
  df <- data.frame(A=1:3, B=c("a","b","c"))
  tryCatch({
    writexl::write_xlsx(list(test=df), path = tmp)
    write_debug_log(paste("test_write OK:", tmp))
    cat("✅ writexl による書き込みテスト成功：", tmp, "\n")
    return(tmp)
  }, error = function(e){
    write_debug_log(paste("test_write FAILED:", e$message))
    cat("❌ writexl テスト失敗：", e$message, "\n")
    return(NULL)
  })
}
