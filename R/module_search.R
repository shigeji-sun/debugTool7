#C:/Users/user/Desktop/test7/debugTool7/R/module_search.R




# =============================================================
# module_search.R
# ソース・議事録・コメント全文検索モジュール（単純 grep ベース）
# 提案B 形式
# Functions:
#   search_sources(path_roots = c("R","modules","archive/comments"), query, file_types = c("R","md","txt"))
# =============================================================

search_sources <- function(path_roots = c("R", "modules", "archive/comments"), query, file_types = c("R","md","txt")) {
  # Returns data.frame: file, line_no, snippet
  if (is.null(query) || nchar(query) == 0) return(data.frame())
  roots <- path_roots[file.exists(path_roots)]
  if (length(roots) == 0) return(data.frame(file=NA, line=NA, snippet="No search roots"))
  matches <- list()
  for (root in roots) {
    files <- list.files(root, pattern = paste0("\\.(", paste(file_types, collapse="|"), ")$"), recursive = TRUE, full.names = TRUE)
    for (f in files) {
      # read safely
      txt <- tryCatch(readLines(f, warn = FALSE, encoding = "UTF-8"), error = function(e) character(0))
      if (length(txt) == 0) next
      # find lines matching query (case-insensitive)
      hit_idx <- grep(query, txt, ignore.case = TRUE)
      if (length(hit_idx) > 0) {
        for (i in hit_idx) {
          snippet <- substr(txt[i], 1, 400)
          matches[[length(matches) + 1]] <- data.frame(file = f, line_no = i, snippet = snippet, stringsAsFactors = FALSE)
        }
      }
    }
  }
  if (length(matches) == 0) return(data.frame())
  df <- do.call(rbind, matches)
  return(df)
}
