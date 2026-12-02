# Desde la raiz del proyecto. Definiciones y reglas compartidas por nivel.
source("scripts/celdas_2019.R", encoding = "UTF-8")
tabla <- diagnostico_celdas("Provincia-sector")
saveRDS(tabla, "datos/procesados/diagnostico_provincia_sector_2019.rds")
