#C:/Users/user/Desktop/test7/debugTool7/inst/shiny_tree_app/server_shiny_tree.R
# ===============================================================
# server_shiny_tree.R : Tree Viewer サーバーロジック（完全互換版）
# ===============================================================

library(shiny)
library(DT)
library(shinyTree)
library(shinyWidgets)
library(fs)

server <- function(input, output, session) {
  
  project_root <- "C:/Users/user/Desktop/test7/debugTool7"
  
  # --- ファイル一覧取得 ---
  get_file_list <- reactive({
    files <- tryCatch({
      dir_ls(project_root, recurse = TRUE, type = "file")
    }, error = function(e) character(0))
    if (length(files) == 0) {
      return(data.frame(ファイル名 = "なし", パス = "-", 更新日 = "-"))
    }
    data.frame(
      ファイル名 = basename(files),
      パス = files,
      更新日 = format(file_info(files)$modification_time, "%Y-%m-%d %H:%M:%S"),
      stringsAsFactors = FALSE
    )
  })
  
  # --- ツリー構造生成 ---
  build_tree <- function(base_path) {
    if (!dir_exists(base_path)) return(list("Error" = "パスが存在しません"))
    nodes <- list()
    items <- dir_ls(base_path, type = "any")
    for (item in items) {
      name <- basename(item)
      if (dir_exists(item)) {
        nodes[[name]] <- build_tree(item)
      } else {
        nodes[[name]] <- name
      }
    }
    return(nodes)
  }
  
  # --- ファイルテーブル描画 ---
  output$fileTable <- renderDT({
    datatable(get_file_list(), options = list(pageLength = 10))
  })
  
  # --- ツリー描画 ---
  output$tree <- renderTree({
    build_tree(project_root)
  })
  
  # --- 起動時に初回描画（once引数非対応版） ---
  observe({
    isolate({
      output$fileTable <- renderDT({
        datatable(get_file_list(), options = list(pageLength = 10))
      })
      output$tree <- renderTree({
        build_tree(project_root)
      })
    })
  })
  
  # --- 更新ボタン ---
  observeEvent(input$refresh, {
    output$fileTable <- renderDT({
      datatable(get_file_list(), options = list(pageLength = 10))
    })
    output$tree <- renderTree({
      build_tree(project_root)
    })
  })
  
  # --- 進捗バー ---
  observeEvent(input$analyze, {
    for (i in seq(0, 100, 10)) {
      updateProgressBar(session, "progress_bar", value = i)
      Sys.sleep(0.1)
    }
  })
}
