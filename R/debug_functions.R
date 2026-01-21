# ===============================================================
# R/debug_functions.R : DebugTool7 ログ出力用ユーティリティ
# ===============================================================

add_log <- function(task, status, message) {
  log_dir <- "logs"
  if (!dir.exists(log_dir)) dir.create(log_dir, showWarnings = FALSE)
  log_file <- file.path(log_dir, paste0("debug_log_", format(Sys.Date(), "%Y%m%d"), ".txt"))
  timestamp <- format(Sys.time(), "%H:%M:%S")
  log_entry <- data.frame(
    時刻 = timestamp,
    タスク = task,
    ステータス = status,
    メッセージ = message,
    stringsAsFactors = FALSE
  )
  if (!file.exists(log_file)) {
    write.table(log_entry, file = log_file, sep = "	", quote = FALSE, row.names = FALSE)
  } else {
    write.table(log_entry,
      file = log_file, sep = "	", quote = FALSE, row.names = FALSE,
      col.names = FALSE, append = TRUE
    )
  }
  cat(sprintf("[LOG] %s | %s | %s | %s\n", timestamp, task, status, message))
}
