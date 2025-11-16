#C:/Users/user/Desktop/test6/DebugTool6/DebugTool6_fileInput/R/stats.R
summary_stats <- function(df) {
  num_cols <- intersect(c("Open","High","Low","Close","Volume"), names(df))
  stats <- lapply(df[num_cols], summary)
  return(stats)
}
