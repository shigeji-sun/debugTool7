#C:/Users/user/Desktop/test7/debugTool7/R/wave_detect_multi.R




#R/wave_detect_multi.R

detect_multi_wave <- function(df, higher_res="5 min", lower_res="1 min") {
  # 上位足: aggregate (OHLCV)
  df_high <- df %>%
    dplyr::group_by(TimeGroup=cut(DateTime, breaks=higher_res)) %>%
    dplyr::summarise(Open=first(始値),High=max(高値),Low=min(安値),Close=last(終値))
  # 下位足: 元データ
  df_low <- df
  list(high=df_high, low=df_low)
}
