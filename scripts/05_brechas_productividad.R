# Las brechas territoriales quedan suprimidas. Este paso consolida la tabla de
# celdas y actualiza la salida historica para que no exponga rankings obsoletos.
rutas <- file.path("datos/procesados", paste0("diagnostico_",
  c("sectorial", "territorial", "provincia_sector"), "_2019.rds"))
celdas <- do.call(rbind, lapply(rutas, readRDS))
cruces <- subset(celdas, Nivel == "Provincia-sector")
stopifnot(nrow(cruces) == 120L, all(is.na(cruces$Productividad_USD)),
          all(is.na(cruces$Horas_por_trabajador)))
brechas <- cruces[c("Provincia", "Nombre_provincia", "Sector", "Empresas_muestra", "Estado")]
brechas$Brecha_productividad_pct <- NA_real_
brechas$Diferencia_horas <- NA_real_
saveRDS(brechas, "datos/procesados/brechas_productividad_2019.rds")
write.csv(celdas, "datos/procesados/celdas_issue_2.csv", na = "", row.names = FALSE,
          fileEncoding = "UTF-8")
