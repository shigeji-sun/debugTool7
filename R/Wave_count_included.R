#C:/Users/user/Desktop/test7/debugTool7/R/Wave_count_included.R




#R/Wave_count_included.R
detect_wave_structure <- function(zz) {
  n <- nrow(zz)
  res <- list()
  for(i in seq(1,n-2)){
    p1 <- zz$Price[i]; p2 <- zz$Price[i+1]; p3 <- zz$Price[i+2]
    retrace <- abs((p2-p3)/(p1-p2))
    type <- ifelse(retrace<0.5,"Zigzag", ifelse(retrace>=0.9 & retrace<=1.1,"Flat","Impulse"))
    # Triangle/Combination簡易判定
    if(n>=i+4 && sd(diff(zz$Price[i:(i+4)]))<0.1*mean(zz$Price[i:(i+4)])) type <- "Triangle"
    if(i+5<=n) type <- "Combination"
    res[[length(res)+1]] <- data.frame(Start=zz$DateTime[i],End=zz$DateTime[i+2],
                                       StartPrice=p1,EndPrice=p3,Type=type)
  }
  df <- do.call(rbind,res)
  df$Label <- ifelse(df$Type=="Impulse","1–5",
                     ifelse(df$Type=="Zigzag","A–B–C",
                            ifelse(df$Type=="Flat","A–B–C",
                                   ifelse(df$Type=="Triangle","A–B–C–D–E","X–Y–Z"))))
  return(df)
}
