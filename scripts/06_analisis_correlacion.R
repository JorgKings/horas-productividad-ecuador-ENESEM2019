source("scripts/muestras_historicas.R", encoding = "UTF-8")
b <- readRDS("datos/procesados/base_estudio.rds")
m <- muestras_historicas(b)
d <- b[m$general, ]
general <- cor_historica(d, "General")
central <- cor_historica(b[m$central, ], "Percentiles 1-99")
sectorial <- do.call(rbind, lapply(split(d, d$sector), function(x) {
  tabla <- cor_historica(x, x$sector[1])
  names(tabla)[1] <- "Sector"
  tabla
}))
saveRDS(general, "datos/procesados/correlacion_general_2019.rds")
saveRDS(central, "datos/procesados/correlacion_sensibilidad_2019.rds")
saveRDS(sectorial, "datos/procesados/correlacion_sectorial_2019.rds")
