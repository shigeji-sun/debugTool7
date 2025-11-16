#C:/Users/user/Desktop/test6/DebugTool6/DebugTool6_fileInput/copy_and_check.R
# ======== 設定 ========
src_root <- "C:/Users/user/Desktop/test6/DebugTool6_fileInput"  # 元プロジェクト
dst_root <- "C:/R_local/DebugTool6_fileInput"                   # コピー先プロジェクト

dirs_to_copy <- c("R", "modules")   # コピーするフォルダ
files_to_copy <- c("app.R")         # コピーする個別ファイル

# ======== コピー先の作成 ========
if(!dir.exists(dst_root)) dir.create(dst_root, recursive = TRUE)

# ======== フォルダコピー ========
for(d in dirs_to_copy){
  src_dir <- file.path(src_root, d)
  dst_dir <- file.path(dst_root, d)
  
  if(!dir.exists(src_dir)) {
    cat("⚠ コピー元が存在しません:", src_dir, "\n")
  } else {
    if(!dir.exists(dst_dir)) dir.create(dst_dir, recursive = TRUE)
    file.copy(list.files(src_dir, full.names = TRUE), dst_dir, overwrite = TRUE)
  }
}

# ======== 個別ファイルコピー ========
for(f in files_to_copy){
  src_file <- file.path(src_root, f)
  if(!file.exists(src_file)){
    cat("⚠ コピー元が存在しません:", src_file, "\n")
  } else {
    file.copy(src_file, file.path(dst_root, f), overwrite = TRUE)
  }
}

# ======== コピー後の確認 ========
all_files <- list.files(dst_root, recursive = TRUE, full.names = TRUE, all.files = TRUE)

cat("\n=== コピー後のファイル一覧 ===\n")
cat("合計件数:", length(all_files), "\n\n")
for(f in all_files) cat("- ", f, "\n")

# 主要ファイルの存在確認
cat("\n=== 主要ファイル存在確認 ===\n")
for(f in c("R/load_data.R", "modules/fileInput_module.R", "app.R")){
  cat(f, ": ", file.exists(file.path(dst_root, f)), "\n")
}
