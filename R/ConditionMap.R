#C:/Users/user/Desktop/test7/debugTool7/R/ConditionMap.R




# ============================================================
# ConditionMap.R
# 各タブ・ボタンの制約条件定義表（共通参照）
# ============================================================

TabConditions <- data.frame(
  tab_name = c("ファイル一覧", "ディレクトリツリー", "Lint結果",
               "Test結果", "進捗", "ログ", "設定", "ヘルプ"),
  required_state = c("always", "always", "always",
                     "lint_done", "test_done", "always", "always", "always"),
  stringsAsFactors = FALSE
)

ButtonConditions <- data.frame(
  button_id = c("btn_lint", "btn_test"),
  required_state = c("always", "lint_done"),
  stringsAsFactors = FALSE
)
