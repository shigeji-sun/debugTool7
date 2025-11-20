#C:/Users/user/Desktop/test7/debugTool7/modules/fileInput_module.R
library(shiny)
source("R/load_data.R")

fileInputUI <- function(id) {
  ns <- NS(id)
  fileInput(ns("file"), "CSVファイル選択", accept=".csv")
}

fileInputServer <- function(input, output, session) {
  reactive({
    req(input$file)
    load_data(input$file$datapath)
  })
}



