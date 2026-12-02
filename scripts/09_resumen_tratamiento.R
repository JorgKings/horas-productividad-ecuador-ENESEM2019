source("scripts/muestras_historicas.R", encoding = "UTF-8")
b <- readRDS("datos/procesados/base_estudio.rds")
m <- muestras_historicas(b)
peso <- is.finite(b$f_exp) & b$f_exp > 0
anomalia <- with(b, is.finite(v5174) & v5174 > 0 & is.finite(hanuales) & hanuales == 0)
registrar <- function(tipo, nombre, regla, usar) {
  stopifnot(is.logical(usar), length(usar) == nrow(b), !anyNA(usar))
  data.frame(tipo, nombre, regla, iniciales = nrow(b), finales = sum(usar),
             fuera = sum(!usar), imputadas = sum(usar & b$imputada == 1),
             anomalias_conservadas = sum(usar & anomalia))
}
filas <- list()
agregar <- function(tipo, nombre, regla, usar) {
  filas[[length(filas) + 1L]] <<- registrar(tipo, nombre, regla, usar)
}
agregar("Universo observado", "Original", "Todo el Tomo I", rep(TRUE, nrow(b)))
for (v in c("hanuales", "v5174", "totalpeoc", "valag", "f_exp")) {
  x <- b[[v]]
  for (s in c("positivo", "cero", "negativo", "sin valor finito")) {
    usar <- switch(s, positivo = is.finite(x) & x > 0, cero = is.finite(x) & x == 0,
                   negativo = is.finite(x) & x < 0, !is.finite(x))
    agregar("Diagnóstico", v, s, usar)
  }
}
agregar("Diagnóstico", "Imputación", "imputada = 1", b$imputada == 1)
agregar("Diagnóstico", "Horas discrepantes", "v5174 > 0 y hanuales = 0", anomalia)
for (v in c("horas_nov_por_ocupado_nov", "horas_anualizadas_por_ocupado_nov",
            "va_anual_por_ocupado_nov", "va_anual_por_hora_anualizada")) {
  agregar("Indicador empresarial", v, "Cociente finito según 01", is.finite(b[[v]]))
}
agregar("Filtro INEC", "VA por ocupado", "VA y empleo positivos, peso válido",
        peso & is.finite(b$va_anual_por_ocupado_nov) & b$valag > 0)
agregar("Filtro INEC", "VA por hora", "VA y horas positivos, peso válido",
        peso & b$muestra_valagh & b$valag > 0)
agregar("Diseño B provisional", "Noviembre", "Elegibilidad con controles de 01", b$muestra_b_noviembre)
agregar("Diseño B provisional", "Comparación de intensidades", "Misma muestra B con intensidad anual válida",
        b$muestra_b_noviembre & is.finite(b$horas_anualizadas_por_ocupado_nov))
reglas <- c(general = "Ambos cocientes finitos y sector conocido",
  ponderada = "Ambos cocientes finitos y peso válido",
  sector_pond = "General con peso válido", central = "General dentro de P1–P99 de ambos cocientes (inclusive)",
  mineria = "Minería con ambos cocientes y peso válido", mineria_central = "Minería dentro de P1–P99 de VA por ocupado")
for (id in names(m)) agregar("Histórico", id, reglas[[id]], m[[id]])
for (sector in sort(unique(b$sector))) {
  for (id in c("general", "sector_pond")) {
    agregar("Histórico sectorial", sector, reglas[[id]], m[[id]] & b$sector == sector)
  }
}
tabla <- do.call(rbind, filas)
write.csv(tabla, "datos/procesados/muestras_issue_3.csv", row.names = FALSE, fileEncoding = "UTF-8")
# Mantener el contrato de la tabla histórica con sus siete filas.
historica <- data.frame(Indicador = c("Empresas originales", "Sin indicador de horas valido",
  "Sin indicador de productividad valido", "Productividad no positiva",
  "Horas anuales por trabajador menores a 1000", "Empresas validas para correlacion",
  "Empresas validas con valor agregado positivo"),
  Observaciones = c(nrow(b), sum(!is.finite(b$horas_por_trabajador)),
  sum(!is.finite(b$productividad_por_trabajador)), sum(b$productividad_por_trabajador <= 0, na.rm = TRUE),
  sum(b$revision_horas), sum(m$general), sum(m$general & b$valag > 0)))
saveRDS(historica, "datos/procesados/resumen_tratamiento_2019.rds")
