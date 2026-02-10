#C:/Users/user/Desktop/test7/debugTool7/R/wave_detect.R


detect_zigzag <- function(df, threshold=0.01) { 
  n <- nrow(df)
  points <- data.frame(Index=1, Price=df$終値[1])
  last_dir <- 0
  for(i in 2:n){
    change <- (df$終値[i]-tail(points$Price,1))/tail(points$Price,1)
    if(abs(change)>=threshold){
      dir <- sign(change)
      if(dir!=last_dir){
        points <- rbind(points,data.frame(Index=i,Price=df$終値[i]))
        last_dir <- dir
      }
    }
  }
  points$DateTime <- df$DateTime[points$Index]
  return(points)
}
