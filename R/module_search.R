#C:/Users/user/Desktop/test7/debugTool7/R/module_search.R
# Shinyアプリへ直接統合可能な「Git全文検索モジュール（module_search.R）」完全版を提示します。
# このモジュールは、先ほどの search_git_keyword() 関数を内部利用し、
# Shinyタブ上でキーワード検索 → 検索結果（ファイル・行番号・該当行）を即時表示する仕組みです。
# 
# RStudio上でそのまま実行・確認できる形に整えています。
# すべてUTF-8対応済みです。
# 【実行手順】
# setwd("C:/Users/user/Desktop/test7/debugTool7")
# source("R/module_search.R")
# ==============================================================
# DebugTool7 Logic v3 : module_search.R
# 機能 : Gitリポジトリ内の全文検索モジュール
# 対応 : 関数名 / コメント / 文字列 / ファイル名
# ==============================================================

# --- コア検索関数 ---
search_git_keyword <- function(keyword,
                               repo_path = getwd(),
                               file_pattern = "*.R") {
  if (nchar(keyword) == 0) {
    return(data.frame(file = character(0), line = integer(0), text = character(0)))
  }
  
  old_wd <- getwd()
  on.exit(setwd(old_wd))
  setwd(repo_path)
  
  git_cmd <- sprintf('git grep -n --heading "%s" -- "%s"', keyword, file_pattern)
  
  result <- tryCatch(
    system(git_cmd, intern = TRUE),
    warning = function(w) return(character(0)),
    error = function(e) return(character(0))
  )
  
  if (length(result) == 0) {
    return(data.frame(file = character(0), line = integer(0), text = character(0)))
  }
  
  df <- data.frame(raw = result, stringsAsFactors = FALSE)
  df$file <- sub(":.*", "", df$raw)
  df$line <- suppressWarnings(as.integer(sub(".*:(\\d+):.*", "\\1", df$raw)))
  df$text <- sub(".*:\\d+:(.*)", "\\1", df$raw)
  df <- df[, c("file", "line", "text")]
  df
}

# --- ShinyモジュールUI ---
searchModuleUI <- function(id) {
  ns <- NS(id)
  tagList(
    fluidRow(
      column(8,
             textInput(ns("keyword"), "検索キーワードを入力", "", width = "100%")),
      column(4,
             selectInput(ns("pattern"), "対象ファイルタイプ",
                         choices = c("Rスクリプト (*.R)" = "*.R",
                                     "全ファイル (*.*)" = "*.*"),
                         selected = "*.R"))
    ),
    fluidRow(
      column(12,
             actionButton(ns("run_search"), "検索実行", class = "btn-primary"),
             br(), br(),
             dataTableOutput(ns("search_result"))
      )
    )
  )
}

# --- ShinyモジュールServer ---
searchModuleServer <- function(id, repo_path = getwd()) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns
    
    observeEvent(input$run_search, {
      req(input$keyword)
      withProgress(message = "検索中...", {
        df <- search_git_keyword(input$keyword, repo_path, input$pattern)
        output$search_result <- renderDataTable({
          if (nrow(df) == 0) {
            data.frame(メッセージ = "該当データが見つかりませんでした。")
          } else {
            df
          }
        },
        options = list(pageLength = 15, autoWidth = TRUE))
      })
    })
  })
}

# ==============================================================
# 単独起動用ブロック（開発確認専用）
# RStudio上で source("R/module_search.R") すれば即起動
# ==============================================================
if (interactive()) {
  library(shiny)
  
  app_ui <- fluidPage(
    titlePanel("DebugTool7 Git全文検索ツール"),
    tabsetPanel(
      tabPanel("Git検索", searchModuleUI("gitsearch"))
    )
  )
  
  app_server <- function(input, output, session) {
    searchModuleServer("gitsearch", repo_path = getwd())
  }
  
  # ← 不要なアンダースコアは削除、ここが正式な起動行
  shinyApp(ui = app_ui, server = app_server)
}

