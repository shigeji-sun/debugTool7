# C:/Users/user/Desktop/test7/debugTool7/modules/fileInput_module.R
# ============================================================
# Shiny module: fileInput（CSV読込モジュール）moduleServer対応版
# ============================================================

library(shiny)
source("R/load_data.R")

# --- UI定義 ---
fileInputUI <- function(id) {
  ns <- NS(id)
  tagList(
    fileInput(ns("file"), "CSVファイル選択", accept = ".csv")
  )
}

# --- Server定義 ---
fileInputServer <- function(id, round_unit) {
  moduleServer(id, function(input, output, session) {
    reactive({
      req(input$file)
      load_data(input$file$datapath, round_unit())
    })
  })
}



