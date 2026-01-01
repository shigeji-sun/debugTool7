#C:/Users/user/Desktop/test7/debugTool7/R/debug_functions.R
# デバッグログ関数
log_debug <- function(message) {
  # logs ディレクトリがなければ作成
  if (!dir.exists("logs")) dir.create("logs", recursive = TRUE)
  
  log_file <- file.path("logs", "debug.log")
  cat(Sys.time(), "-", message, "\n", file = log_file, append = TRUE)
}

# 列名チェック関数
check_columns <- function(df, required_cols) {
  missing <- setdiff(required_cols, names(df))
  if (length(missing) > 0) {
    log_debug(paste("欠損列:", paste(missing, collapse = ",")))
    stop(paste("必要な列が不足しています:", paste(missing, collapse = ",")))
  }
}
