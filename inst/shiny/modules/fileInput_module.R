#C:/Users/user/Desktop/test7/debugTool7/inst/shiny/modules/fileInput_module.R
fileInputUI <- function(id) {
  ns <- NS(id)
  fileInput(ns("file"), "CSV ファイル選択")
}

fileInputServer <- function(id) {
  moduleServer(id, function(input, output, session) {
    reactive({
      req(input$file)
      df <- read.csv(input$file$datapath, stringsAsFactors = FALSE)
      # datetime 列作成
      if(!"datetime" %in% colnames(df)) {
        df$datetime <- as.POSIXct(paste(df$日付, df$時間), tz="UTC")
      }
      df
    })
  })
}
