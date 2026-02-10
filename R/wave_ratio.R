#C:/Users/user/Desktop/test7/debugTool7/R/wave_ratio.R





#R/wave_ratio.R

calculate_fibonacci <- function(wave_df) {
  wave_df$Fib_0.382 <- wave_df$EndPrice - 0.382*(wave_df$EndPrice - wave_df$StartPrice)
  wave_df$Fib_0.618 <- wave_df$EndPrice - 0.618*(wave_df$EndPrice - wave_df$StartPrice)
  return(wave_df)
}
