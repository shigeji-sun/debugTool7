#C:/Users/user/Desktop/test7/debugTool7/R/DebugTool_Class.R

# ==============================================================
# DebugTool7 Logic v3 : R6クラス最小動作版（テスト安定版）
# ==============================================================

library(R6)

DebugTool <- R6Class("DebugTool",
                     public = list(
                       repo_path = NULL,
                       logs_path = NULL,
                       
                       initialize = function(repo_path = getwd()) {
                         self$repo_path <- normalizePath(repo_path, winslash = "/")
                         self$logs_path <- file.path(self$repo_path, "logs")
                         if (!dir.exists(self$logs_path)) dir.create(self$logs_path, recursive = TRUE)
                         message("[INIT] DebugTool initialized at: ", self$repo_path)
                       },
                       
                       search = function(keyword, file_pattern = "*.R") {
                         if (nchar(keyword) == 0) {
                           message("[WARN] 空のキーワードです。")
                           return(invisible(NULL))
                         }
                         
                         old_wd <- getwd()
                         on.exit(setwd(old_wd))
                         setwd(self$repo_path)
                         
                         git_cmd <- sprintf('git grep -n --heading "%s" -- "%s"', keyword, file_pattern)
                         result <- tryCatch(system(git_cmd, intern = TRUE),
                                            error = function(e) character(0))
                         
                         if (length(result) == 0) {
                           message("[INFO] 該当なし: ", keyword)
                           return(invisible(NULL))
                         }
                         
                         result <- result[!grepl("^.+:$", result)]
                         df <- data.frame(raw = result, stringsAsFactors = FALSE)
                         df$file <- sub(":.*", "", df$raw)
                         df$line <- as.integer(sub(".*:(\\d+):.*", "\\1", df$raw))
                         df$text <- sub(".*:\\d+:(.*)", "\\1", df$raw)
                         df <- df[, c("file", "line", "text")]
                         message(sprintf("[OK] 検索完了 (%d件): '%s'", nrow(df), keyword))
                         return(df)
                       }
                     )
)
