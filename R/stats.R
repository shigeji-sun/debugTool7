# C:/Users/user/Desktop/test7/debugTool7/R/stats.R
# ============================================================
# オシレータ計算関数群（RSI・MACD・Stochastic）
# ============================================================

library(dplyr)

# --- RSI（相対力指数） ---
calc_RSI <- function(price, n = 14) {
  delta <- diff(price)
  up <- pmax(delta, 0)
  down <- -pmin(delta, 0)
  avg_up <- stats::filter(up, rep(1 / n, n), sides = 1)
  avg_down <- stats::filter(down, rep(1 / n, n), sides = 1)
  RS <- avg_up / avg_down
  RSI <- 100 - (100 / (1 + RS))
  c(rep(NA, n), RSI)
}

# --- MACD ---
calc_MACD <- function(price, short = 12, long = 26, signal = 9) {
  EMA_short <- stats::filter(price, rep(1 / short, short), sides = 1)
  EMA_long <- stats::filter(price, rep(1 / long, long), sides = 1)
  MACD_line <- EMA_short - EMA_long
  Signal_line <- stats::filter(MACD_line, rep(1 / signal, signal), sides = 1)
  Histogram <- MACD_line - Signal_line
  data.frame(MACD_line, Signal_line, Histogram)
}

# --- Stochastic (%K, %D) ---
calc_Stochastic <- function(high, low, close, n = 14, d = 3) {
  highest_high <- zoo::rollapply(high, n, max, fill = NA, align = "right")
  lowest_low <- zoo::rollapply(low, n, min, fill = NA, align = "right")
  percent_K <- 100 * (close - lowest_low) / (highest_high - lowest_low)
  percent_D <- zoo::rollapply(percent_K, d, mean, fill = NA, align = "right")
  data.frame(percent_K, percent_D)
}
