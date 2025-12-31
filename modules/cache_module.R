#C:/Users/user/Desktop/test7/debugTool7/R/load_data.R
# 【①】新規モジュール：キャッシュ管理UI（一覧＋削除）


# ============================================================
# DebugTool7: キャッシュ管理モジュール（一覧・削除・全削除対応）
# ============================================================

library(shiny)
library(DT)

# 内部関数：キャッシュ一覧
get_cache_list <- function() {
  cache_dir <- file.path(getwd(), "data_cache")
  if (!dir.exists(cache_dir)) dir.create(cache_dir)
  files <- list.files(cache_dir, pattern = "\\.rds$", full.names = TRUE)
  
  if (length(files) == 0) {
    return(data.frame(ファイル名 = "（キャッシュなし）", サイズ = NA, 更新日時 = NA))
  }
  
  data.frame(
    ファイル名 = basename(files),
    サイズ = paste0(round(file.info(files)$size / 1024, 1), " KB"),
    更新日時 = format(file.info(files)$mtime, "%Y-%m-%d %H:%M:%S"),
    stringsAsFactors = FALSE
  )
}

# ============================================================
# UI定義
# ============================================================
cacheModuleUI <- function(id) {
  ns <- NS(id)
  tagList(
    h4("キャッシュ管理"),
    fluidRow(
      column(8, DTOutput(ns("cache_table"))),
      column(4,
             actionButton(ns("refresh"), "更新", icon = icon("sync")),
             br(), br(),
             actionButton(ns("delete_selected"), "選択削除", icon = icon("trash")),
             br(), br(),
             actionButton(ns("delete_all"), "全削除", icon = icon("ban"),
                          style = "background-color:#c00; color:white;"))
    )
  )
}

# ============================================================
# Server定義
# ============================================================
cacheModuleServer <- function(input, output, session) {
  ns <- session$ns
  cache_data <- reactiveVal(get_cache_list())
  
  observeEvent(input$refresh, {
    cache_data(get_cache_list())
  })
  
  observeEvent(input$delete_selected, {
    selected <- input$cache_table_rows_selected
    files <- list.files(file.path(getwd(), "data_cache"), pattern = "\\.rds$", full.names = TRUE)
    if (length(selected) > 0 && length(files) >= max(selected)) {
      file_to_delete <- files[selected]
      file.remove(file_to_delete)
      showNotification(paste(length(file_to_delete), "件削除しました"), type = "message")
      cache_data(get_cache_list())
    } else {
      showNotification("削除対象が選択されていません", type = "warning")
    }
  })
  
  observeEvent(input$delete_all, {
    files <- list.files(file.path(getwd(), "data_cache"), pattern = "\\.rds$", full.names = TRUE)
    if (length(files) > 0) {
      file.remove(files)
      showNotification(paste(length(files), "件のキャッシュを全削除しました"), type = "message")
      cache_data(get_cache_list())
    } else {
      showNotification("削除対象のキャッシュがありません", type = "warning")
    }
  })
  
  output$cache_table <- renderDT({
    datatable(cache_data(),
              selection = "multiple",
              rownames = FALSE,
              options = list(dom = "tp", pageLength = 10))
  })
}
