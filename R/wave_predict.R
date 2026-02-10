#C:/Users/user/Desktop/test7/debugTool7/R/wave_predict.R




#R/wave_predict.R

predict_next_wave <- function(wave_df) {
  # 簡易移動平均法を用いた次波予測（本番はMLモデルに置換可）
  last_wave <- tail(wave_df,1)
  est_price <- last_wave$EndPrice + (last_wave$EndPrice - last_wave$StartPrice)
  est_time  <- last_wave$End + (last_wave$End - last_wave$Start)
  data.frame(DateTime=est_time, Price=est_price, Label="予測")
}

