#C:/Users/user/Desktop/test6/DebugTool6/DebugTool6_fileInput/copy_and_check_run.R
# 1.RStudio で DebugTool6 を開く
# 作業ディレクトリは DebugTool6 のフォルダに設定：

setwd("C:/Users/user/Desktop/test6/DebugTool6_fileInput")
getwd()  # 確認
#############   実効結果  ############X 
#> getwd()  # 確認
#[1] "C:/Users/user/Desktop/test6/DebugTool6_fileInput"getwd()  # 確認

#2.スクリプトを実行
# source("copy_and_check_run.R", echo = TRUE)
# #############   実効結果  ############
# > source("copy_and_check_run.R", echo = TRUE)
# file(filename, "r", encoding = encoding) でエラー: 
#   コネクションを開くことができません
# 追加情報: 警告メッセージ:
#   file(filename, "r", encoding = encoding) で:
#   ファイル 'copy_and_check_run.R' を開くことができません: No such file or directory
# 上記理由：
# 現在の作業ディレクトリ "C:/Users/user/Desktop/test6/DebugTool6_fileInput" には copy_and_check_run.R が存在していません。
# そのため、source() で読み込もうとしても当然エラーになります。

#２．スクリプトを確認・作成する:修正１

# まず copy_and_check_run.R を実際に このフォルダ内に保存する必要があります。
# もしまだ作成していない場合は、以下の手順で作成できます。

#コピー＆確認＋Shiny起動用スクリプトを作成
script_path <- file.path(getwd(), "copy_and_check_run.R")
# 
# script_content <- '
# ======== copy_and_check_run.R ========
# DebugTool6 から DebugTool7 への自動コピーと確認、Shiny起動

src_root <- getwd()  # 現在のDebugTool6プロジェクト
dst_root <- "C:/Users/user/Desktop/test7/DebugTool7_fileInput"  # 新規プロジェクト

dirs_to_copy <- c("R", "modules")
files_to_copy <- c("app.R")

if(!dir.exists(dst_root)) dir.create(dst_root, recursive = TRUE)

# フォルダコピー
for(d in dirs_to_copy){
  src_dir <- file.path(src_root, d)
  dst_dir <- file.path(dst_root, d)
  if(!dir.exists(dst_dir)) dir.create(dst_dir, recursive = TRUE)
  if(dir.exists(src_dir)){
    file.copy(list.files(src_dir, full.names = TRUE), dst_dir, overwrite = TRUE)
  }
}

# 個別ファイルコピー
for(f in files_to_copy){
  src_file <- file.path(src_root, f)
  dst_file <- file.path(dst_root, f)
  if(file.exists(src_file)){
    file.copy(src_file, dst_file, overwrite = TRUE)
  } else {
    cat("⚠ コピー元が存在しません:", src_file, "\\n")
  }
}

# コピー後の確認
all_files <- list.files(dst_root, recursive = TRUE, full.names = TRUE, all.files = TRUE)
cat("\\n=== コピー後のファイル一覧 ===\\n")
cat("合計件数:", length(all_files), "\\n")
for(f in all_files) cat("- ", f, "\\n")

# 主要ファイル確認
for(f in c("R/load_data.R", "modules/fileInput_module.R", "app.R")){
  cat(f, ": ", file.exists(file.path(dst_root, f)), "\\n")
}

# Shiny起動（app.R があれば）
if(file.exists(file.path(dst_root, "app.R"))){
  cat("\\n✅ app.R が存在します。Shiny アプリを起動します...\\n")
  shiny::runApp(dst_root)
}
'

writeLines(script_content, con = script_path)
cat("✅ copy_and_check_run.R を作成しました:", script_path, "\n")
source("copy_and_check_run.R", echo = TRUE)
