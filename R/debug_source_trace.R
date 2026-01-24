# C:/Users/user/Desktop/test7/debugTool7/R/debug_source_trace.R
# コンソールで実行：source("C:/Users/user/Desktop/test7/debugTool7/R/debug_source_trace.R")
# ==========================================================
# トレースログ初期化（DebugTool7診断用・暫定対応）
# ==========================================================
if (!exists("trace_log", envir = .GlobalEnv)) {
  trace_log <- data.frame(
    time = character(0),
    module = character(0),
    message = character(0),
    stringsAsFactors = FALSE
  )
}



trace_log <- "C:/Users/user/Desktop/test7/debugTool7/logs/source_trace.log"
cat("\n==== DebugTool7 source() トレース開始 ====\n", file = trace_log, append = TRUE)
cat("開始時刻:", Sys.time(), "\n", file = trace_log, append = TRUE)

if ("source" %in% methods::getGenerics()) {
  untrace(source, silent = TRUE)
}

trace(source, tracer = quote({
  args <- as.list(match.call())
  srcfile <- if ("file" %in% names(args)) args$file else NA
  wd <- getwd()
  cat("\n=== SOURCE CALLED ===\n", file = trace_log, append = TRUE)
  cat("file =", deparse(srcfile), "\n", file = trace_log, append = TRUE)
  cat("getwd() =", wd, "\n", file = trace_log, append = TRUE)
  cat("呼び出しスタック:\n", file = trace_log, append = TRUE)
  calls <- sys.calls()
  for (i in seq_along(calls)) {
    cat(sprintf("  [%02d] %s\n", i, deparse(calls[[i]])), file = trace_log, append = TRUE)
  }
  cat("--------------------------------------------\n", file = trace_log, append = TRUE)
}), print = FALSE)
cat("trace(source) 設定完了\n", file = trace_log, append = TRUE)
