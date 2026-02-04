#C:/Users/user/Desktop/test7/debugTool7/create_estimate_complete.R




# ------------------------------------------------------------
# ファイル名: create_estimate_complete.R
# 機能: 3シート構成の完成版見積 Excel (鏡 + まとめ + 根拠内訳)
# 対応環境:
#   - Windows 11 / R 4.5.1 / RStudio 2025.09.1
#   - パッケージ: writexl, dplyr
# 出力先: C:/Users/user/Desktop/test7/debugTool7/estimate_complete.xlsx
# ------------------------------------------------------------

# ---- ライブラリ読み込み ----
library(dplyr)
library(writexl)

# ---- 出力ファイルパス ----
out_path <- "C:/Users/user/Desktop/test7/debugTool7/estimate_complete.xlsx"

# ============================================================
# 【シート③】根拠内訳  ----
# ============================================================

# ※ 相見積提出用 → 単価は空欄
root_detail <- tibble::tibble(
  建物コード = c(
    "1142-2","1142-2","1142-2","1142-2","1142-2",
    "973-1","973-1"
  ),
  項目 = c(
    "普通作業員（人日）",
    "重機オペレーター（人日）",
    "重機使用料（時間）",
    "廃材処分費",
    "家財・衣類撤去",
    "外壁撤去",
    "植樹撤去"
  ),
  数量 = c(10,4,40,1,1,1,1),
  単位 = c("人日","人日","時間","式","式","式","式"),
  単価_円 = NA_real_,  # 相見積用：空欄
  小計_円 = NA_real_   # 後で Excel 内で計算式挿入
)

# ---- Excel数式を設定 (C列×E列=F列) ----
# writexl はネイティブ数式を直接サポートしないため、
# 後で openxlsx 版に切り替えて「=C2*E2」などを挿入します。
# ここではダミー計算欄を用意
root_detail <- root_detail %>%
  mutate(小計_円 = 数量 * ifelse(is.na(単価_円), 0, 単価_円))

# ---- 小計・調整行を付加 ----
# Excel内でSUMIF再現を手動で作る代わりに補助集計行を下部に追加
summary_tbl <- tibble::tibble(
  建物コード = c("1142-2 小計","973-1 小計","目標合計（確定）",
            "調整金額（自動）","合計（根拠）"),
  項目 = "",
  数量 = NA,
  単位 = "",
  単価_円 = NA,
  小計_円 = c(NA, NA, 3883000, NA, NA)
)

root_detail_full <- bind_rows(root_detail, summary_tbl)

# ============================================================
# 【シート②】見積内訳（まとめ） ----
# ============================================================
estimate_summary <- tibble::tibble(
  建物コード = c("1142-2", "973-1", "", "合計（根拠参照）"),
  内訳説明 = c("家屋1142-2取壊し工事", "家屋973-1取壊し工事", "", ""),
  小計参照_円 = c(NA, NA, NA, NA)
)

# ============================================================
# 【シート①】見積書（鏡） ----
# ============================================================
estimate_cover <- tibble::tibble(
  項目 = c(
    "実施業者名","住所","電話番号","見積番号","作成日","見積名義",
    "金額（税込）確定","相見積提出用（印刷・提出可）"
  ),
  記入欄 = c(
    "（仮）業者名",
    "（仮）住所",
    "（仮）000-0000-0000",
    "EST-20260204-001",
    format(Sys.Date(), "%Y-%m-%d"),
    "中野家家屋取り壊し工事（2か所）",
    "＝根拠内訳!F21",  # Excel参照
    "※自由編集可"
  )
)

# ============================================================
# 書き込み実行 ----
# ============================================================

# 一時保存（計算式挿入のため openxlsx で上書き）
writexl::write_xlsx(
  list(
    "見積書" = estimate_cover,
    "見積内訳" = estimate_summary,
    "根拠内訳" = root_detail_full
  ),
  path = out_path
)

# ============================================================
# Excel数式挿入・調整 (openxlsx利用)
# ============================================================
library(openxlsx)
wb <- loadWorkbook(out_path)
s3 <- "根拠内訳"

# 数式: 小計 = C行 × E行
for (r in 2:(nrow(root_detail) + 1)) {
  writeFormula(wb, s3, x = sprintf("=C%d*E%d", r, r), startCol = 6, startRow = r)
}

# 建物別小計
r_1142 <- nrow(root_detail) + 2
r_973  <- nrow(root_detail) + 3
r_total <- nrow(root_detail) + 7
writeFormula(wb, s3, x = sprintf("=SUMIF(A2:A%d,\"1142-2\",F2:F%d)", nrow(root_detail)+1, nrow(root_detail)+1), startCol=6, startRow=r_1142)
writeFormula(wb, s3, x = sprintf("=SUMIF(A2:A%d,\"973-1\",F2:F%d)", nrow(root_detail)+1, nrow(root_detail)+1), startCol=6, startRow=r_973)
writeFormula(wb, s3, x = sprintf("=F%d-(F%d+F%d)", r_total-3, r_1142, r_973), startCol=6, startRow=r_total-2)
writeFormula(wb, s3, x = sprintf("=F%d+F%d+F%d", r_1142, r_973, r_total-2), startCol=6, startRow=r_total-1)

# 合計欄書式
addStyle(wb, s3, style = createStyle(numFmt = "#,##0"), cols = 6,
         rows = 2:(r_total), gridExpand = TRUE)

saveWorkbook(wb, out_path, overwrite = TRUE)

# 完了通知
cat("✅ 完成版 Excel を出力しました：\n", out_path, "\n")
