# ENESEM 2019, Tomo I. Ejecutar desde la raiz con Rscript --vanilla.
ruta_original <- "datos/originales/2019_estructural_empresarial_bdd.csv"
datos <- read.csv2(ruta_original, encoding = "UTF-8", stringsAsFactors = FALSE,
                   colClasses = c(id_empresa = "character", provincia = "character"))

# Costo historico inicial de edificios y equipo potencialmente en servicio.
rubros_capital <- c("v4011", "v4037", "v4061", "v4075", "v4089", "v4103")
originales <- c("id_empresa", "provincia", "des_region", "des_sector", "des_letra",
                "des_tamano", "hanuales", "v5174", "v5172", "v5173", "v5090",
                "totalpeoc", "valag", "prodtota", "consint", "sal31dic", "v4145",
                rubros_capital, "totremun", "f_exp", "imputada")
stopifnot(all(originales %in% names(datos)), !anyNA(datos$id_empresa),
          all(nzchar(datos$id_empresa)), !anyDuplicated(datos$id_empresa))
base_estudio <- datos[originales]
numericas <- setdiff(originales, c("id_empresa", "provincia", "des_region",
                                   "des_sector", "des_letra", "des_tamano"))
stopifnot(all(vapply(base_estudio[numericas], is.numeric, logical(1))))

cociente <- function(numerador, denominador) {
  resultado <- rep(NA_real_, length(numerador))
  usar <- is.finite(numerador) & is.finite(denominador) & denominador > 0
  resultado[usar] <- numerador[usar] / denominador[usar]
  resultado
}

base_estudio <- within(base_estudio, {
  factor_anualizacion_implicito <- cociente(hanuales, v5174)
  estado_horas_anuales <- ifelse(!is.finite(hanuales) | !is.finite(v5174), "faltante",
    ifelse(hanuales == 12 * v5174, "coincide_12", "excepcion_12"))
  horas_nov_por_ocupado_nov <- cociente(v5174, totalpeoc)
  horas_nov_por_ocupado_nov[is.finite(v5174) & v5174 < 0] <- NA_real_
  horas_anualizadas_por_ocupado_nov <- cociente(hanuales, totalpeoc)
  # Convencion historica: la intensidad anual solo se informa con horas positivas.
  horas_anualizadas_por_ocupado_nov[is.finite(hanuales) & hanuales <= 0] <- NA_real_
  va_anual_por_ocupado_nov <- cociente(valag, totalpeoc)
  va_anual_por_hora_anualizada <- cociente(valag, hanuales)
})
capital <- base_estudio[rubros_capital]
base_estudio$capital_edificios_equipo_inicial_usd <- rowSums(capital)
capital_valido <- rowSums(!is.finite(as.matrix(capital)) | capital < 0) == 0
base_estudio$muestra_b_noviembre <- with(base_estudio,
  is.finite(valag) & is.finite(horas_nov_por_ocupado_nov) &
    horas_nov_por_ocupado_nov > 0 & capital_valido &
    !is.na(des_sector) & nzchar(trimws(des_sector)) &
    !is.na(provincia) & nzchar(trimws(provincia)))

# Contrato con scripts 02-09. Los nombres historicos reproducen sus muestras.
base_estudio <- within(base_estudio, {
  anio <- 2019
  region <- des_region
  sector <- des_sector
  actividad <- des_letra
  tamano <- des_tamano
  horas_anuales <- hanuales
  personal_ocupado <- totalpeoc
  valor_agregado <- valag
  activos_fijos <- sal31dic
  remuneraciones <- totremun
  factor_expansion <- f_exp
  horas_por_trabajador <- horas_anualizadas_por_ocupado_nov
  productividad_por_trabajador <- va_anual_por_ocupado_nov
  valagh <- va_anual_por_hora_anualizada
  muestra_valagh <- is.finite(valagh)
  muestra_valagh_ponderada <- muestra_valagh & is.finite(f_exp) & f_exp > 0
  muestra_correlacion <- is.finite(horas_por_trabajador) &
    is.finite(productividad_por_trabajador)
  muestra_log <- muestra_correlacion & valor_agregado > 0
  horas_semanales <- horas_por_trabajador / 52
  revision_horas <- is.finite(horas_por_trabajador) & horas_por_trabajador < 1000
  revision_productividad <- is.finite(productividad_por_trabajador) &
    productividad_por_trabajador <= 0
  revision_valagh <- muestra_valagh & valagh <= 0
})

stopifnot(identical(base_estudio[originales], datos[originales]),
          !anyNA(base_estudio$muestra_b_noviembre))
dir.create("datos/procesados", recursive = TRUE, showWarnings = FALSE)
saveRDS(base_estudio, "datos/procesados/base_estudio.rds")
cat("Empresas conservadas:", nrow(base_estudio), "\n")
