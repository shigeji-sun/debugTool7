# ==============================================================================
# エリオット波動 推進波（Impulse）厳格判定スクリプト
# 目的: 抽出された6つのポイント(起点〜5波終点)が絶対ルールを満たすか判定する
# ==============================================================================

# 1. コア判定関数の定義
check_valid_impulse <- function(points, direction = "up") {
  if (length(points) != 6) {
    return(list(is_valid = FALSE, error_reason = "Error: データは6ポイント必要です", pattern = NA))
  }

  p0 <- points[1]
  p1 <- points[2]
  p2 <- points[3]
  p3 <- points[4]
  p4 <- points[5]
  p5 <- points[6]
  result <- list(is_valid = TRUE, error_reason = "Valid Impulse (ルール適合)", pattern = "Impulse")

  if (direction == "up") {
    # 絶対ルール1: 第2波の起点割れ
    if (p2 <= p0) {
      result$is_valid <- FALSE
      result$error_reason <- "Rule Violation: 第2波が第1波の起点(p0)を下回っています"
      return(result)
    }
    # 絶対ルール2: 第3波が最短にならない
    w1 <- abs(p1 - p0)
    w3 <- abs(p3 - p2)
    w5 <- abs(p5 - p4)
    if (w3 <= w1 && w3 <= w5) {
      result$is_valid <- FALSE
      result$error_reason <- "Rule Violation: 第3波が3つの推進波の中で最短になっています"
      return(result)
    }
    # 絶対ルール3: 第4波のオーバーラップ
    if (p4 <= p1) {
      result$is_valid <- FALSE
      result$error_reason <- "Rule Violation: 第4波が第1波の高値(p1)と重複しています"
      return(result)
    }
    # トレンドの有無 (高値・安値の切り上げ)
    if (!(p1 < p3 && p3 < p5) || !(p0 < p2 && p2 < p4)) {
      result$is_valid <- FALSE
      result$error_reason <- "Invalid: トレンド不在 (高値または安値が切り上がっていません)"
      return(result)
    }
  } else {
    # 下降推進波
    if (p2 >= p0) {
      result$is_valid <- FALSE
      result$error_reason <- "Rule Violation: 第2波が第1波の起点(p0)を上回っています"
      return(result)
    }
    w1 <- abs(p0 - p1)
    w3 <- abs(p2 - p3)
    w5 <- abs(p4 - p5)
    if (w3 <= w1 && w3 <= w5) {
      result$is_valid <- FALSE
      result$error_reason <- "Rule Violation: 第3波が最短になっています"
      return(result)
    }
    if (p4 >= p1) {
      result$is_valid <- FALSE
      result$error_reason <- "Rule Violation: 第4波が第1波と重複しています"
      return(result)
    }
    if (!(p1 > p3 && p3 > p5) || !(p0 > p2 && p2 > p4)) {
      result$is_valid <- FALSE
      result$error_reason <- "Invalid: トレンド不在 (高値または安値が切り下がっていません)"
      return(result)
    }
  }
  return(result)
}

# 2. 実行テスト (RStudioでこのまま実行可能です)
cat("--- テスト実行 ---\n")
# ユーザー指摘の「間違ったカウント」を再現したデータ
case_err <- c(38020, 38260, 37970, 38180, 37930, 38140)
res <- check_valid_impulse(case_err, direction = "up")
print(res)
