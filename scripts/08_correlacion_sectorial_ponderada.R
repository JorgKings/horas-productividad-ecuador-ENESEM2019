source("scripts/muestras_historicas.R", encoding = "UTF-8")
b <- readRDS("datos/procesados/base_estudio.rds")
d <- b[muestras_historicas(b)$sector_pond, ]
tabla <- do.call(rbind, lapply(split(d, d$sector), function(x) {
  data.frame(Sector = x$sector[1], Empresas = nrow(x), Pearson_ponderada = pearson_ponderada(x),
             Spearman_no_ponderada = cor(x$horas_por_trabajador, x$productividad_por_trabajador, method = "spearman"))
}))
saveRDS(tabla, "datos/procesados/correlacion_sectorial_ponderada_2019.rds")
