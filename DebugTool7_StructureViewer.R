
# ================================================================
# DebugTool7_StructureViewer.R
# ================================================================
# 【目的】
#   フォルダ構成比較結果を Shiny GUI で可視化。
#   欠落・余分・一致を色分け表示し、診断を容易にする。
# ================================================================

library(shiny)
library(DT)

# -------------------------------
# 比較関数
# -------------------------------
compare_structure <- function() {
  actual_files <- list.files(".", recursive = TRUE, all.files = TRUE)
  actual_files <- actual_files[!grepl("^\\.", actual_files)]
  
  if (!file.exists("DebugTool7_ConfigurationMap.R")) {
    return(data.frame(Category="Error", File="DebugTool7_ConfigurationMap.R が存在しません"))
  }
  
  map_lines <- readLines("DebugTool7_ConfigurationMap.R", encoding = "UTF-8")
  expected_files <- gsub("^.*├─\\s*", "", grep("├─", map_lines, value = TRUE))
  expected_files <- expected_files[!expected_files %in% c("", NA)]
  
  missing_files <- setdiff(expected_files, basename(actual_files))
  extra_files   <- setdiff(basename(actual_files), expected_files)
  common_files  <- intersect(basename(actual_files), expected_files)
  
  df <- data.frame(
    Category = c(rep("欠落", length(missing_files)),
                 rep("余分", length(extra_files)),
                 rep("一致", length(common_files))),
    File = c(missing_files, extra_files, common_files),
    stringsAsFactors = FALSE
  )
  df
}

# -------------------------------
# Shiny UI
# -------------------------------
ui <- fluidPage(
  titlePanel("DebugTool7 構成差分ビューア"),
  sidebarLayout(
    sidebarPanel(
      h4("比較操作"),
      actionButton("refresh_btn", "再比較"),
      hr(),
      h5("凡例："),
      tags$ul(
        tags$li(tags$span(style="color:red;font-weight:bold;", "欠落"), "＝理想構成にあるが存在しない"),
        tags$li(tags$span(style="color:orange;font-weight:bold;", "余分"), "＝理想構成にない実ファイル"),
        tags$li(tags$span(style="color:green;font-weight:bold;", "一致"), "＝設計通り存在")
      )
    ),
    mainPanel(
      DTOutput("table_output"),
      hr(),
      textOutput("summary_output")
    )
  )
)

# -------------------------------
# Server
# -------------------------------
server <- function(input, output, session) {
  data_reactive <- reactiveVal(compare_structure())
  
  observeEvent(input$refresh_btn, {
    data_reactive(compare_structure())
  })
  
  output$table_output <- renderDT({
    df <- data_reactive()
    datatable(df, rownames = FALSE, options = list(pageLength = 20)) %>%
      formatStyle(
        "Category",
        target = "row",
        backgroundColor = styleEqual(
          c("欠落", "余分", "一致"),
          c("#FFCCCC", "#FFF3B0", "#D9FDD3")
        )
      )
  })
  
  output$summary_output <- renderText({
    df <- data_reactive()
    paste0(
      "欠落: ", sum(df$Category == "欠落"), " 件　/　",
      "余分: ", sum(df$Category == "余分"), " 件　/　",
      "一致: ", sum(df$Category == "一致"), " 件　/　合計: ", nrow(df), " 件"
    )
  })
}

shinyApp(ui, server)

