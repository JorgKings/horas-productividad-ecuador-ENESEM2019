# Utilidades de presentación; no filtran datos ni estiman modelos.
numero_libro <- function(x, decimales = 1) {
  formatC(x, format = "f", digits = decimales, big.mark = ".", decimal.mark = ",")
}

tabla_libro <- function(x, align = NULL) {
  if (knitr::is_latex_output()) {
    tabla <- knitr::kable(x, format = "latex", booktabs = TRUE, longtable = TRUE,
                          row.names = FALSE, align = align, linesep = "")
    # Repetir encabezados si una tabla continúa en la página siguiente.
    tabla[] <- sub("\\midrule", "\\midrule\n\\endhead", tabla, fixed = TRUE)
    tabla
  } else {
    knitr::kable(x, row.names = FALSE, align = align)
  }
}
