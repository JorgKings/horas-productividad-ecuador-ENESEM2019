source("scripts/muestras_historicas.R", encoding = "UTF-8")
b <- readRDS("datos/procesados/base_estudio.rds")
m <- muestras_historicas(b)
mineria <- rbind(cor_historica(b[m$mineria, ], "Minería completa"),
                cor_historica(b[m$mineria_central, ], "Minería P1–P99 de VA por ocupado"))
ponderada <- data.frame(Empresas = sum(m$ponderada), Pearson_ponderada = pearson_ponderada(b[m$ponderada, ]))
saveRDS(list(ponderada = ponderada, mineria = mineria,
             cuantiles_mineria = quantile(b$productividad_por_trabajador[m$mineria], c(0,.5,.95,.99,1))),
        "datos/procesados/verificacion_historica_2019.rds")
