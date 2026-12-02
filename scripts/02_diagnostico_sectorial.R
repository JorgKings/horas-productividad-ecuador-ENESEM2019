# Desde la raiz del proyecto. Definiciones y reglas compartidas por nivel.
source("scripts/celdas_2019.R", encoding = "UTF-8")
tabla <- diagnostico_celdas("Sector")
saveRDS(tabla, "datos/procesados/diagnostico_sectorial_2019.rds")
