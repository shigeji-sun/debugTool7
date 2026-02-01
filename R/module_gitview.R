#C:/Users/user/Desktop/test7/debugTool7/R/module_gitview.R




# =============================================================
# module_gitview.R
# Git 履歴可視化モジュール（gert を使用、読み取り専用）
# 提案B 形式（R module）
# =============================================================
# Functions:
#   git_list_commits(path, n = 100)
#   git_commit_details(commit)
#   git_diff_for_commit(commit)
# =============================================================

git_list_commits <- function(path = ".", n = 200) {
  if (!requireNamespace("gert", quietly = TRUE)) {
    stop("gert package required (install.packages('gert'))")
  }
  wd <- normalizePath(path, mustWork = TRUE)
  # safety: only proceed if this is a git repo
  if (!gert::git_find_repository(wd, search_parent_directories = FALSE)) {
    return(data.frame(hash = NA_character_, author = NA_character_, 
                      email = NA_character_, when = NA_character_, summary = "No git repo"))
  }
  # list commits
  commits <- gert::git_log(repo = wd, max = n)
  # returns columns: commit (hash), author, email, time, summary
  df <- data.frame(
    hash = commits$commit,
    author = commits$author,
    email = commits$email,
    when = as.character(commits$time),
    summary = commits$summary,
    stringsAsFactors = FALSE
  )
  return(df)
}

git_commit_details <- function(path = ".", commit) {
  if (!requireNamespace("gert", quietly = TRUE)) {
    stop("gert package required")
  }
  wd <- normalizePath(path, mustWork = TRUE)
  # commit info
  info <- tryCatch(gert::git_commit_info(commit, repo = wd), error = function(e) NULL)
  # modified files in that commit
  changes <- tryCatch(gert::git_diff(commit = commit, repo = wd), error = function(e) NULL)
  list(info = info, diff = changes)
}

git_diff_for_commit <- function(path = ".", commit) {
  # return unified diff as character vector (safe)
  wd <- normalizePath(path, mustWork = TRUE)
  d <- tryCatch(gert::git_diff(commit = commit, repo = wd), error = function(e) NULL)
  if (is.null(d) || nrow(d) == 0) return(character(0))
  # gert::git_diff returns columns; we assemble a human readable snippet
  apply(d, 1, paste, collapse = " | ")
}
