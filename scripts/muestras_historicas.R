# Definiciones del archivo histórico, compartidas por cálculo, gráfico y libro.
muestras_historicas <- function(b) {
  general <- b$muestra_correlacion
  sector <- !is.na(b$sector) & nzchar(trimws(b$sector))
  peso <- is.finite(b$f_exp) & b$f_exp > 0
  intervalo <- function(x, usar) {
    limites <- quantile(x[usar], c(.01, .99), names = FALSE, type = 7)
    usar & is.finite(x) & x >= limites[1] & x <= limites[2]
  }
  grupo <- general & sector
  mina <- grupo & peso & b$sector == "Minería"
  list(general = grupo, ponderada = general & peso, sector_pond = grupo & peso,
       central = intervalo(b$horas_por_trabajador, grupo) &
         intervalo(b$productividad_por_trabajador, grupo),
       mineria = mina, mineria_central = intervalo(b$productividad_por_trabajador, mina))
}
cor_historica <- function(d, nombre) {
  data.frame(Analisis = nombre, Empresas = nrow(d),
    Pearson = cor(d$horas_por_trabajador, d$productividad_por_trabajador),
    Spearman = cor(d$horas_por_trabajador, d$productividad_por_trabajador, method = "spearman"))
}
pearson_ponderada <- function(d) {
  cov.wt(d[c("horas_por_trabajador", "productividad_por_trabajador")],
         wt = d$f_exp, cor = TRUE)$cor[1, 2]
}
