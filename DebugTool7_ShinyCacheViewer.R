#C:/Users/user/Desktop/test7/debugTool7/DebugTool7_ShinyCacheViewer.R
# 作業ディレクトリをスクリプト保存先に設定
# setwd("C:/Users/user/Desktop/test7/debugTool7")

# スクリプトを実行すると Shiny アプリが立ち上がる
# source("DebugTool7_ShinyCacheViewer.R")
# もしくは、RStudio 上でスクリプトを開き、右上の 「Run App」 ボタンを押すと起動できます

library(shiny)
library(promises)
library(future)
library(dplyr)
library(plotly)
library(bigmemory)
library(lubridate)
library(DT)

options(future.globals.maxSize = 2*1024^3)
plan(sequential)
options(shiny.maxRequestSize = 30*1024^2)

# キャッシュ保存ディレクトリ
cache_dir <- "data_cache"
if(!dir.exists(cache_dir)) dir.create(cache_dir)

# ------------------- データ処理関数 -------------------

load_data <- function(file_path) {
  start_time <- Sys.time()
  raw_data <- tryCatch({
    read.csv(file_path, stringsAsFactors = FALSE, header = TRUE)
  }, error = function(e) stop(paste("Error reading file:", e$message)))
  print(paste("Data loading time:", Sys.time() - start_time))
  return(raw_data)
}

preprocess_data <- function(raw_data) {
  start_time <- Sys.time()
  expected_cols <- c("Date", "Time", "Open", "High", "Low", "Close", "Volume")
  colnames(raw_data) <- expected_cols
  
  cleaned_data <- raw_data %>%
    filter(!is.na(as.numeric(Open)), !is.na(as.numeric(High)),
           !is.na(as.numeric(Low)), !is.na(as.numeric(Close)),
           !is.na(as.numeric(Volume))) %>%
    mutate(across(Open:Volume, as.numeric))
  
  date_part <- as.Date(cleaned_data$Date)
  time_part <- format(as.POSIXct(cleaned_data$Time), "%H:%M:%S")
  datetime_posix <- as.POSIXct(paste(date_part, time_part), tz = "Asia/Tokyo")
  
  valid_idx <- !is.na(datetime_posix)
  cleaned_data <- cleaned_data[valid_idx, ]
  cleaned_data$DateTime <- datetime_posix[valid_idx]
  cleaned_data$DateTimeNumeric <- as.numeric(cleaned_data$DateTime)
  
  sorted_data <- cleaned_data %>% arrange(DateTime)
  
  numeric_data <- sorted_data %>% select(Open, High, Low, Close, Volume, DateTimeNumeric)
  big_data <- as.big.matrix(as.matrix(numeric_data))
  attr(big_data, "column_names") <- colnames(numeric_data)
  
  print(paste("Data preprocessing time:", Sys.time() - start_time))
  return(big_data)
}

aggregate_data <- function(big_data, time_value, time_unit) {
  mat <- big_data[,]
  colnames(mat) <- attr(big_data, "column_names")
  df <- as.data.frame(mat)
  df$DateTime <- as.POSIXct(df$DateTimeNumeric, origin="1970-01-01", tz="Asia/Tokyo")
  
  unit_str <- paste(time_value, time_unit)
  
  agg <- df %>%
    mutate(DateTimeAgg = floor_date(DateTime, unit = unit_str)) %>%
    group_by(DateTimeAgg) %>%
    summarise(
      DateTime = first(DateTimeAgg),
      Open = first(Open),
      High = max(High, na.rm=TRUE),
      Low = min(Low, na.rm=TRUE),
      Close = last(Close),
      Volume = sum(Volume, na.rm=TRUE),
      .groups = "drop"
    ) %>% arrange(DateTime)
  
  return(agg)
}

save_cache <- function(data) {
  fname <- paste0("cache_", format(Sys.time(), "%Y%m%d_%H%M%S"), ".rds")
  saveRDS(data, file.path(cache_dir, fname))
  return(fname)
}

# ------------------- UI -------------------

ui <- fluidPage(
  titlePanel("Nikkei 225 Futures Viewer"),
  sidebarLayout(
    sidebarPanel(
      fileInput("file1", "CSV File", accept=".csv"),
      numericInput("time_value", "時間間隔", value=1, min=1),
      selectInput("time_unit", "時間単位", choices=c("分"="minutes","時"="hours","日"="days"), selected="minutes"),
      actionButton("loadData", "Load Data"),
      hr(),
      h4("キャッシュ管理"),
      DTOutput("cache_table"),
      actionButton("delete_selected", "選択削除"),
      actionButton("delete_all", "全削除"),
      hr(),
      textOutput("status"),
      verbatimTextOutput("debug_info")
    ),
    mainPanel(
      plotlyOutput("chart")
    )
  )
)

# ------------------- SERVER -------------------

server <- function(input, output, session){
  app_state <- reactiveValues(
    nikkei_data = NULL,
    status_msg = "Ready",
    debug_text = ""
  )
  
  # キャッシュ一覧
  refresh_cache_table <- function() {
    files <- list.files(cache_dir, pattern="\\.rds$", full.names=TRUE)
    data.frame(File=basename(files), stringsAsFactors=FALSE)
  }
  
  output$cache_table <- renderDT({
    datatable(refresh_cache_table(), selection="single", options=list(pageLength=5))
  })
  
  # Load CSV
  observeEvent(input$loadData, {
    req(input$file1)
    file_path <- input$file1$datapath
    app_state$status_msg <- "Loading..."
    
    future({
      raw <- load_data(file_path)
      bigd <- preprocess_data(raw)
      agg <- aggregate_data(bigd, input$time_value, input$time_unit)
      agg
    }) %...>% {
      df <- .
      if(nrow(df)==0) {
        app_state$status_msg <- "No data after processing"
      } else {
        fname <- save_cache(df)
        app_state$nikkei_data <- df
        app_state$status_msg <- paste("Data loaded & cached as", fname)
      }
    } %...!% {
      err <- .
      app_state$status_msg <- paste("Error:", conditionMessage(err))
    }
  })
  
  # Cache削除
  observeEvent(input$delete_selected, {
    sel <- input$cache_table_rows_selected
    if(length(sel)) {
      files <- list.files(cache_dir, pattern="\\.rds$", full.names=TRUE)
      file.remove(files[sel])
    }
  })
  observeEvent(input$delete_all, {
    files <- list.files(cache_dir, pattern="\\.rds$", full.names=TRUE)
    file.remove(files)
  })
  
  # グラフ描画
  output$chart <- renderPlotly({
    df <- app_state$nikkei_data
    req(df)
    
    plot_ly(df, x=~DateTime, type="candlestick",
            open=~Open, high=~High, low=~Low, close=~Close,
            increasing=list(line=list(color="black")),
            decreasing=list(line=list(color="black"))) %>%
      layout(title="Nikkei 225 Futures",
             xaxis=list(title="DateTime", type='date', rangeslider=list(visible=TRUE)),
             yaxis=list(title="Price"))
  })
  
  output$status <- renderText({ app_state$status_msg })
  output$debug_info <- renderPrint({ app_state$debug_text })
}

# ------------------- RUN APP -------------------
shinyApp(ui, server)

library(shiny)
library(promises)
library(future)
library(dplyr)
library(plotly)
library(bigmemory)
library(lubridate)
library(DT)

options(future.globals.maxSize = 2*1024^3)
plan(sequential)
options(shiny.maxRequestSize = 30*1024^2)

# キャッシュ保存ディレクトリ
cache_dir <- "data_cache"
if(!dir.exists(cache_dir)) dir.create(cache_dir)

# ------------------- データ処理関数 -------------------

load_data <- function(file_path) {
  start_time <- Sys.time()
  raw_data <- tryCatch({
    read.csv(file_path, stringsAsFactors = FALSE, header = TRUE)
  }, error = function(e) stop(paste("Error reading file:", e$message)))
  print(paste("Data loading time:", Sys.time() - start_time))
  return(raw_data)
}

preprocess_data <- function(raw_data) {
  start_time <- Sys.time()
  expected_cols <- c("Date", "Time", "Open", "High", "Low", "Close", "Volume")
  colnames(raw_data) <- expected_cols
  
  cleaned_data <- raw_data %>%
    filter(!is.na(as.numeric(Open)), !is.na(as.numeric(High)),
           !is.na(as.numeric(Low)), !is.na(as.numeric(Close)),
           !is.na(as.numeric(Volume))) %>%
    mutate(across(Open:Volume, as.numeric))
  
  date_part <- as.Date(cleaned_data$Date)
  time_part <- format(as.POSIXct(cleaned_data$Time), "%H:%M:%S")
  datetime_posix <- as.POSIXct(paste(date_part, time_part), tz = "Asia/Tokyo")
  
  valid_idx <- !is.na(datetime_posix)
  cleaned_data <- cleaned_data[valid_idx, ]
  cleaned_data$DateTime <- datetime_posix[valid_idx]
  cleaned_data$DateTimeNumeric <- as.numeric(cleaned_data$DateTime)
  
  sorted_data <- cleaned_data %>% arrange(DateTime)
  
  numeric_data <- sorted_data %>% select(Open, High, Low, Close, Volume, DateTimeNumeric)
  big_data <- as.big.matrix(as.matrix(numeric_data))
  attr(big_data, "column_names") <- colnames(numeric_data)
  
  print(paste("Data preprocessing time:", Sys.time() - start_time))
  return(big_data)
}

aggregate_data <- function(big_data, time_value, time_unit) {
  mat <- big_data[,]
  colnames(mat) <- attr(big_data, "column_names")
  df <- as.data.frame(mat)
  df$DateTime <- as.POSIXct(df$DateTimeNumeric, origin="1970-01-01", tz="Asia/Tokyo")
  
  unit_str <- paste(time_value, time_unit)
  
  agg <- df %>%
    mutate(DateTimeAgg = floor_date(DateTime, unit = unit_str)) %>%
    group_by(DateTimeAgg) %>%
    summarise(
      DateTime = first(DateTimeAgg),
      Open = first(Open),
      High = max(High, na.rm=TRUE),
      Low = min(Low, na.rm=TRUE),
      Close = last(Close),
      Volume = sum(Volume, na.rm=TRUE),
      .groups = "drop"
    ) %>% arrange(DateTime)
  
  return(agg)
}

save_cache <- function(data) {
  fname <- paste0("cache_", format(Sys.time(), "%Y%m%d_%H%M%S"), ".rds")
  saveRDS(data, file.path(cache_dir, fname))
  return(fname)
}

# ------------------- UI -------------------

ui <- fluidPage(
  titlePanel("Nikkei 225 Futures Viewer"),
  sidebarLayout(
    sidebarPanel(
      fileInput("file1", "CSV File", accept=".csv"),
      numericInput("time_value", "時間間隔", value=1, min=1),
      selectInput("time_unit", "時間単位", choices=c("分"="minutes","時"="hours","日"="days"), selected="minutes"),
      actionButton("loadData", "Load Data"),
      hr(),
      h4("キャッシュ管理"),
      DTOutput("cache_table"),
      actionButton("delete_selected", "選択削除"),
      actionButton("delete_all", "全削除"),
      hr(),
      textOutput("status"),
      verbatimTextOutput("debug_info")
    ),
    mainPanel(
      plotlyOutput("chart")
    )
  )
)

# ------------------- SERVER -------------------

server <- function(input, output, session){
  app_state <- reactiveValues(
    nikkei_data = NULL,
    status_msg = "Ready",
    debug_text = ""
  )
  
  # キャッシュ一覧
  refresh_cache_table <- function() {
    files <- list.files(cache_dir, pattern="\\.rds$", full.names=TRUE)
    data.frame(File=basename(files), stringsAsFactors=FALSE)
  }
  
  output$cache_table <- renderDT({
    datatable(refresh_cache_table(), selection="single", options=list(pageLength=5))
  })
  
  # Load CSV
  observeEvent(input$loadData, {
    req(input$file1)
    file_path <- input$file1$datapath
    app_state$status_msg <- "Loading..."
    
    future({
      raw <- load_data(file_path)
      bigd <- preprocess_data(raw)
      agg <- aggregate_data(bigd, input$time_value, input$time_unit)
      agg
    }) %...>% {
      df <- .
      if(nrow(df)==0) {
        app_state$status_msg <- "No data after processing"
      } else {
        fname <- save_cache(df)
        app_state$nikkei_data <- df
        app_state$status_msg <- paste("Data loaded & cached as", fname)
      }
    } %...!% {
      err <- .
      app_state$status_msg <- paste("Error:", conditionMessage(err))
    }
  })
  
  # Cache削除
  observeEvent(input$delete_selected, {
    sel <- input$cache_table_rows_selected
    if(length(sel)) {
      files <- list.files(cache_dir, pattern="\\.rds$", full.names=TRUE)
      file.remove(files[sel])
    }
  })
  observeEvent(input$delete_all, {
    files <- list.files(cache_dir, pattern="\\.rds$", full.names=TRUE)
    file.remove(files)
  })
  
  # グラフ描画
  output$chart <- renderPlotly({
    df <- app_state$nikkei_data
    req(df)
    
    plot_ly(df, x=~DateTime, type="candlestick",
            open=~Open, high=~High, low=~Low, close=~Close,
            increasing=list(line=list(color="black")),
            decreasing=list(line=list(color="black"))) %>%
      layout(title="Nikkei 225 Futures",
             xaxis=list(title="DateTime", type='date', rangeslider=list(visible=TRUE)),
             yaxis=list(title="Price"))
  })
  
  output$status <- renderText({ app_state$status_msg })
  output$debug_info <- renderPrint({ app_state$debug_text })
}

# ------------------- RUN APP -------------------
shinyApp(ui, server)

library(shiny)
library(promises)
library(future)
library(dplyr)
library(plotly)
library(bigmemory)
library(lubridate)
library(DT)

options(future.globals.maxSize = 2*1024^3)
plan(sequential)
options(shiny.maxRequestSize = 30*1024^2)

# キャッシュ保存ディレクトリ
cache_dir <- "data_cache"
if(!dir.exists(cache_dir)) dir.create(cache_dir)

# ------------------- データ処理関数 -------------------

load_data <- function(file_path) {
  start_time <- Sys.time()
  raw_data <- tryCatch({
    read.csv(file_path, stringsAsFactors = FALSE, header = TRUE)
  }, error = function(e) stop(paste("Error reading file:", e$message)))
  print(paste("Data loading time:", Sys.time() - start_time))
  return(raw_data)
}

preprocess_data <- function(raw_data) {
  start_time <- Sys.time()
  expected_cols <- c("Date", "Time", "Open", "High", "Low", "Close", "Volume")
  colnames(raw_data) <- expected_cols
  
  cleaned_data <- raw_data %>%
    filter(!is.na(as.numeric(Open)), !is.na(as.numeric(High)),
           !is.na(as.numeric(Low)), !is.na(as.numeric(Close)),
           !is.na(as.numeric(Volume))) %>%
    mutate(across(Open:Volume, as.numeric))
  
  date_part <- as.Date(cleaned_data$Date)
  time_part <- format(as.POSIXct(cleaned_data$Time), "%H:%M:%S")
  datetime_posix <- as.POSIXct(paste(date_part, time_part), tz = "Asia/Tokyo")
  
  valid_idx <- !is.na(datetime_posix)
  cleaned_data <- cleaned_data[valid_idx, ]
  cleaned_data$DateTime <- datetime_posix[valid_idx]
  cleaned_data$DateTimeNumeric <- as.numeric(cleaned_data$DateTime)
  
  sorted_data <- cleaned_data %>% arrange(DateTime)
  
  numeric_data <- sorted_data %>% select(Open, High, Low, Close, Volume, DateTimeNumeric)
  big_data <- as.big.matrix(as.matrix(numeric_data))
  attr(big_data, "column_names") <- colnames(numeric_data)
  
  print(paste("Data preprocessing time:", Sys.time() - start_time))
  return(big_data)
}

aggregate_data <- function(big_data, time_value, time_unit) {
  mat <- big_data[,]
  colnames(mat) <- attr(big_data, "column_names")
  df <- as.data.frame(mat)
  df$DateTime <- as.POSIXct(df$DateTimeNumeric, origin="1970-01-01", tz="Asia/Tokyo")
  
  unit_str <- paste(time_value, time_unit)
  
  agg <- df %>%
    mutate(DateTimeAgg = floor_date(DateTime, unit = unit_str)) %>%
    group_by(DateTimeAgg) %>%
    summarise(
      DateTime = first(DateTimeAgg),
      Open = first(Open),
      High = max(High, na.rm=TRUE),
      Low = min(Low, na.rm=TRUE),
      Close = last(Close),
      Volume = sum(Volume, na.rm=TRUE),
      .groups = "drop"
    ) %>% arrange(DateTime)
  
  return(agg)
}

save_cache <- function(data) {
  fname <- paste0("cache_", format(Sys.time(), "%Y%m%d_%H%M%S"), ".rds")
  saveRDS(data, file.path(cache_dir, fname))
  return(fname)
}

# ------------------- UI -------------------

ui <- fluidPage(
  titlePanel("Nikkei 225 Futures Viewer"),
  sidebarLayout(
    sidebarPanel(
      fileInput("file1", "CSV File", accept=".csv"),
      numericInput("time_value", "時間間隔", value=1, min=1),
      selectInput("time_unit", "時間単位", choices=c("分"="minutes","時"="hours","日"="days"), selected="minutes"),
      actionButton("loadData", "Load Data"),
      hr(),
      h4("キャッシュ管理"),
      DTOutput("cache_table"),
      actionButton("delete_selected", "選択削除"),
      actionButton("delete_all", "全削除"),
      hr(),
      textOutput("status"),
      verbatimTextOutput("debug_info")
    ),
    mainPanel(
      plotlyOutput("chart")
    )
  )
)

# ------------------- SERVER -------------------

server <- function(input, output, session){
  app_state <- reactiveValues(
    nikkei_data = NULL,
    status_msg = "Ready",
    debug_text = ""
  )
  
  # キャッシュ一覧
  refresh_cache_table <- function() {
    files <- list.files(cache_dir, pattern="\\.rds$", full.names=TRUE)
    data.frame(File=basename(files), stringsAsFactors=FALSE)
  }
  
  output$cache_table <- renderDT({
    datatable(refresh_cache_table(), selection="single", options=list(pageLength=5))
  })
  
  # Load CSV
  observeEvent(input$loadData, {
    req(input$file1)
    file_path <- input$file1$datapath
    app_state$status_msg <- "Loading..."
    
    future({
      raw <- load_data(file_path)
      bigd <- preprocess_data(raw)
      agg <- aggregate_data(bigd, input$time_value, input$time_unit)
      agg
    }) %...>% {
      df <- .
      if(nrow(df)==0) {
        app_state$status_msg <- "No data after processing"
      } else {
        fname <- save_cache(df)
        app_state$nikkei_data <- df
        app_state$status_msg <- paste("Data loaded & cached as", fname)
      }
    } %...!% {
      err <- .
      app_state$status_msg <- paste("Error:", conditionMessage(err))
    }
  })
  
  # Cache削除
  observeEvent(input$delete_selected, {
    sel <- input$cache_table_rows_selected
    if(length(sel)) {
      files <- list.files(cache_dir, pattern="\\.rds$", full.names=TRUE)
      file.remove(files[sel])
    }
  })
  observeEvent(input$delete_all, {
    files <- list.files(cache_dir, pattern="\\.rds$", full.names=TRUE)
    file.remove(files)
  })
  
  # グラフ描画
  output$chart <- renderPlotly({
    df <- app_state$nikkei_data
    req(df)
    
    plot_ly(df, x=~DateTime, type="candlestick",
            open=~Open, high=~High, low=~Low, close=~Close,
            increasing=list(line=list(color="black")),
            decreasing=list(line=list(color="black"))) %>%
      layout(title="Nikkei 225 Futures",
             xaxis=list(title="DateTime", type='date', rangeslider=list(visible=TRUE)),
             yaxis=list(title="Price"))
  })
  
  output$status <- renderText({ app_state$status_msg })
  output$debug_info <- renderPrint({ app_state$debug_text })
}

# ------------------- RUN APP -------------------
shinyApp(ui, server)
