
# ============================================================
# PROYECTO: HORAS DE TRABAJO Y PRODUCTIVIDAD LABORAL
# ECUADOR - ENESEM 2019
# SCRIPT 01: PREPARACION DE LA BASE DE ESTUDIO
# ============================================================

# 1. IMPORTAR LA BASE ORIGINAL -------------------------------

datos <- read.csv2(
  "datos/originales/2019_estructural_empresarial_bdd.csv",
  fileEncoding = "UTF-8",
  stringsAsFactors = FALSE,
  colClasses = c(
    id_empresa = "character",
    provincia = "character"
  )
)

cat("Dimensiones de la base original:\n")
print(dim(datos))

# Verificar las variables que utilizaremos
variables_necesarias <- c(
  "id_empresa",
  "provincia",
  "des_region",
  "des_sector",
  "des_letra",
  "des_tamano",
  "hanuales",
  "totalpeoc",
  "valag",
  "sal31dic",
  "totremun",
  "f_exp"
)

faltantes <- setdiff(variables_necesarias, names(datos))

if (length(faltantes) > 0) {
  stop(
    "Faltan variables en ENESEM: ",
    paste(faltantes, collapse = ", ")
  )
}

# Verificar que las variables de calculo sean numericas
variables_numericas <- c(
  "hanuales", "totalpeoc", "valag", "f_exp"
)

for (v in variables_numericas) {
  if (!is.numeric(datos[[v]])) {
    stop("La variable ", v, " no es numerica.")
  }
}


# 2. SELECCIONAR LAS VARIABLES NECESARIAS --------------------

# Mantener los nombres utilizados por los scripts existentes
# para evitar incompatibilidades con los capitulos Quarto.

base_estudio <- data.frame(
  id_empresa = datos$id_empresa,
  anio = 2019,
  provincia = datos$provincia,
  region = datos$des_region,
  sector = datos$des_sector,
  actividad = datos$des_letra,
  tamano = datos$des_tamano,
  horas_anuales = datos$hanuales,
  personal_ocupado = datos$totalpeoc,
  valor_agregado = datos$valag,
  activos_fijos = datos$sal31dic,
  remuneraciones = datos$totremun,
  factor_expansion = datos$f_exp
)

# Conservar tambien los nombres originales de ENESEM.
# Estos permiten verificar los calculos con la base del INEC.

base_estudio$hanuales <- datos$hanuales
# hanuales: total anual de horas trabajadas

base_estudio$valag <- datos$valag
# valag: valor agregado anual

base_estudio$totalpeoc <- datos$totalpeoc
# totalpeoc: personal ocupado de noviembre

base_estudio$f_exp <- datos$f_exp
# f_exp: factor de expansion

base_estudio$des_sector <- datos$des_sector
# des_sector: descripcion del sector economico


# 3. CONSTRUIR LOS INDICADORES ECONOMICOS --------------------

# 3.1. INDICADORES ANTERIORES
#
# Se conservan para garantizar la compatibilidad con los
# scripts y capitulos existentes.
#
# ADVERTENCIA METODOLOGICA:
# El denominador totalpeoc corresponde a noviembre,
# mientras que las horas y el valor agregado son anuales.
# Estos indicadores permanecen como provisionales.

base_estudio$horas_por_trabajador <- with(
  base_estudio,
  ifelse(
    is.finite(horas_anuales) &
      is.finite(personal_ocupado) &
      horas_anuales > 0 &
      personal_ocupado > 0,
    horas_anuales / personal_ocupado,
    NA_real_
  )
)

base_estudio$productividad_por_trabajador <- with(
  base_estudio,
  ifelse(
    is.finite(valor_agregado) &
      is.finite(personal_ocupado) &
      personal_ocupado > 0,
    valor_agregado / personal_ocupado,
    NA_real_
  )
)


# 3.2. NUEVO INDICADOR: PRODUCTIVIDAD POR HORA
#
# valagh = valag / hanuales
#
# Unidad: USD de valor agregado por hora trabajada.
# Numerador y denominador corresponden al anio 2019.
#
# Se permiten valores agregados negativos o iguales a cero.
# Estos se identificaran en los controles de calidad.

base_estudio$valagh <- rep(
  NA_real_,
  nrow(base_estudio)
)

validos_valagh <- with(
  base_estudio,
  is.finite(valag) &
    is.finite(hanuales) &
    hanuales > 0
)

base_estudio$valagh[validos_valagh] <-
  base_estudio$valag[validos_valagh] /
  base_estudio$hanuales[validos_valagh]


# 4. IDENTIFICAR LAS MUESTRAS DE ANALISIS --------------------

# 4.1. Muestra para productividad por hora

base_estudio$muestra_valagh <- with(
  base_estudio,
  is.finite(valagh)
)

# 4.2. Muestra para productividad horaria ponderada

base_estudio$muestra_valagh_ponderada <- with(
  base_estudio,
  muestra_valagh &
    is.finite(f_exp) &
    f_exp > 0
)

# 4.3. Muestra de correlacion anterior
#
# Se conserva para los scripts existentes.
# NO debe confundirse con la muestra de productividad horaria.

base_estudio$muestra_correlacion <- with(
  base_estudio,
  is.finite(horas_por_trabajador) &
    is.finite(productividad_por_trabajador)
)

# 4.4. Muestra anterior para posibles logaritmos

base_estudio$muestra_log <- with(
  base_estudio,
  muestra_correlacion &
    is.finite(valor_agregado) &
    valor_agregado > 0
)


# 5. TRATAMIENTO Y CONTROL DE CALIDAD ------------------------

# 5.1. Promedio semanal equivalente
#
# Es una transformacion aritmetica de horas por trabajador.
# NO representa necesariamente la jornada semanal efectiva.
# Usa como denominador el personal ocupado de noviembre.

base_estudio$horas_semanales <-
  base_estudio$horas_por_trabajador / 52

# 5.2. Identificar horas anuales por trabajador inferiores
# a 1000. Este umbral es exploratorio, no una exclusion.

base_estudio$revision_horas <- with(
  base_estudio,
  is.finite(horas_por_trabajador) &
    horas_por_trabajador < 1000
)

# 5.3. Identificar productividad anterior no positiva

base_estudio$revision_productividad <- with(
  base_estudio,
  is.finite(productividad_por_trabajador) &
    productividad_por_trabajador <= 0
)

# 5.4. Identificar productividad horaria no positiva

base_estudio$revision_valagh <- with(
  base_estudio,
  is.finite(valagh) &
    valagh <= 0
)


# 6. VERIFICACIONES ANTES DEL GUARDADO -----------------------

# Comprobar que no se perdieron empresas
stopifnot(
  nrow(base_estudio) == nrow(datos)
)

# Comprobar que las variables originales se conservaron
stopifnot(
  identical(base_estudio$hanuales, datos$hanuales),
  identical(base_estudio$valag, datos$valag),
  identical(base_estudio$totalpeoc, datos$totalpeoc),
  identical(base_estudio$f_exp, datos$f_exp),
  identical(base_estudio$des_sector, datos$des_sector)
)

# Comprobar que el indicador nuevo tiene valores finitos
# dentro de la muestra seleccionada
stopifnot(
  all(is.finite(
    base_estudio$valagh[base_estudio$muestra_valagh]
  ))
)

# Comprobar que los indicadores de muestra no tienen NA
stopifnot(
  !anyNA(base_estudio$muestra_valagh),
  !anyNA(base_estudio$muestra_valagh_ponderada),
  !anyNA(base_estudio$muestra_correlacion),
  !anyNA(base_estudio$muestra_log)
)


# 7. GUARDAR LA BASE PROCESADA -------------------------------

# Crear la carpeta si no existe
dir.create(
  "datos/procesados",
  recursive = TRUE,
  showWarnings = FALSE
)

# Guardar una sola vez, despues de todos los controles
saveRDS(
  base_estudio,
  "datos/procesados/base_estudio.rds"
)


# 8. MOSTRAR EL RESUMEN DEL PROCESAMIENTO --------------------

cat("\n")
cat("============================================\n")
cat("RESUMEN DE PREPARACION - ENESEM 2019\n")
cat("============================================\n")

cat(
  "Empresas originales:",
  nrow(datos), "\n"
)

cat(
  "Empresas en base procesada:",
  nrow(base_estudio), "\n"
)

cat(
  "Provincias:",
  length(unique(base_estudio$provincia)), "\n"
)

cat("\nEMPRESAS POR SECTOR:\n")
print(table(base_estudio$sector, useNA = "ifany"))

cat("\nMUESTRAS DE ANALISIS:\n")

cat(
  "Productividad horaria valida:",
  sum(base_estudio$muestra_valagh), "\n"
)

cat(
  "Productividad horaria ponderada:",
  sum(base_estudio$muestra_valagh_ponderada), "\n"
)

cat(
  "Correlacion anterior:",
  sum(base_estudio$muestra_correlacion), "\n"
)

cat(
  "Muestra anterior con valor agregado positivo:",
  sum(base_estudio$muestra_log), "\n"
)

cat("\nCONTROL DE CALIDAD:\n")

cat(
  "Horas por trabajador inferiores a 1000:",
  sum(base_estudio$revision_horas), "\n"
)

cat(
  "Productividad por trabajador no positiva:",
  sum(base_estudio$revision_productividad), "\n"
)

cat(
  "Productividad por hora no positiva:",
  sum(base_estudio$revision_valagh), "\n"
)

cat("\nRESUMEN DE PRODUCTIVIDAD POR HORA:\n")
print(summary(base_estudio$valagh))

cat("\n")
cat("Base procesada guardada correctamente.\n")
cat("Archivo: datos/procesados/base_estudio.rds\n")

