# Inventario cerrado de fuentes y productos de las etapas 01 a 09.
ruta_huellas <- "datos/procesados/huellas_libro.csv"
original <- "datos/originales/2019_estructural_empresarial_bdd.csv"
etapas <- file.path("scripts", paste0(c("01_preparar_base", "02_diagnostico_sectorial",
  "03_diagnostico_territorial", "04_diagnostico_provincia_sector", "05_brechas_productividad",
  "06_analisis_correlacion", "07_verificacion_correlacion", "08_correlacion_sectorial_ponderada",
  "09_resumen_tratamiento"), ".R"))
salidas <- lapply(list("base_estudio.rds", "diagnostico_sectorial_2019.rds",
  "diagnostico_territorial_2019.rds", "diagnostico_provincia_sector_2019.rds",
  c("brechas_productividad_2019.rds", "celdas_issue_2.csv"),
  c("correlacion_general_2019.rds", "correlacion_sectorial_2019.rds", "correlacion_sensibilidad_2019.rds"),
  "verificacion_historica_2019.rds", "correlacion_sectorial_ponderada_2019.rds",
  c("muestras_issue_3.csv", "resumen_tratamiento_2019.rds")), function(x) file.path("datos/procesados", x))
celdas <- "scripts/celdas_2019.R"
historicas <- "scripts/muestras_historicas.R"
fuentes_datos <- c(original, etapas, celdas, historicas, "scripts/validar_issue_3.R",
                   "scripts/verificar_insumos_libro.R", "scripts/preparar_insumos_libro.R",
                   "scripts/presentacion_libro.R")
archivos <- c(fuentes_datos, unlist(salidas, use.names = FALSE))

leer_huellas <- function() {
  if (!file.exists(ruta_huellas)) return(NULL)
  tabla <- tryCatch(read.csv(ruta_huellas, colClasses = "character"),
                    error = function(e) NULL)
  if (!identical(names(tabla), c("archivo", "md5")) || anyNA(tabla) ||
      anyDuplicated(tabla$archivo) || !setequal(archivos, tabla$archivo) ||
      !all(grepl("^[[:xdigit:]]{32}$", tabla$md5))) return(NULL)
  setNames(tabla$md5, tabla$archivo)[archivos]
}

verificar_insumos <- function() {
  if (!file.exists(ruta_huellas)) stop("Faltan los resultados certificados.")
  registro <- leer_huellas()
  if (is.null(registro) || !identical(registro, tools::md5sum(archivos)))
    stop("Cambió una fuente, un producto o el inventario del libro.")
  invisible(TRUE)
}

if (sys.nframe() == 0L) verificar_insumos()
