#C:/Users/user/Desktop/test7/debugTool7/DESCRIPTION.R
#下記を一度だけ実行してください。
# file.exists("C:/Users/user/Desktop/test7/debugTool7/DESCRIPTION") で確認

########## DESCRIPTION を設置する効果（Shinyとの関係）###############


# （1）devtools::test() が確実に動作
# 
# testthat の自動探索が機能し、
# tests/testthat/test_*.R ファイルを自動で検出・実行できます。
# 
# （2）Shiny統合が安定化
# 
# devtools::test() を Shiny サーバ内で実行するときに、
# 内部で find_package_root_file() が呼ばれますが、
# DESCRIPTION がないと即時エラー終了します。
# 設置するとこの検知に成功し、
# Shiny からも確定的にテストを可視化できます。
# 
# （3）今後の保守性が向上
# 
# roxygen2::document() による自動ドキュメント化
# devtools::check() によるパッケージ品質検証
# CI/CD（自動テスト）対応
# これらが全て DESCRIPTION を基準に動作します。


# 要するに：
# DESCRIPTION は “パッケージの戸籍”
# これがないと devtools 系の機能は一切有効化されない
# 置くことで Shiny＋devtools の統合環境が確実に動作する



#############  DESCRIPTIONファイル生成  #########
cat("
Package: debugTool7
Title: DebugTool7 Integrated Shiny Lint/Test Tool
Version: 0.1.0
Description: Shiny-based integrated debugging, linting, and testing framework for R projects.
Authors@R: person('Shigeki', 'Yamashiro', email='user@example.com', role=c('aut', 'cre'))
License: MIT
Encoding: UTF-8
LazyData: true
Depends: R (>= 4.5.0)
Imports:
    shiny,
    DT,
    lintr,
    devtools,
    testthat
", file = "C:/Users/user/Desktop/test7/debugTool7/DESCRIPTION")
