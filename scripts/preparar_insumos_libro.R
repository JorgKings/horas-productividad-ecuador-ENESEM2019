# Paso previo para cualquier formato. Cada cálculo se ejecuta en una sesión limpia de R.
source("scripts/verificar_insumos_libro.R", encoding = "UTF-8")

preparar <- function() {
  faltan <- fuentes_datos[!file.exists(fuentes_datos)]
  if (length(faltan)) stop("Faltan fuentes del proyecto: ", paste(faltan, collapse = ", "),
    ". Para el CSV original, consulte Datos utilizados en README.md.")
  carpeta <- dirname(ruta_huellas)
  dir.create(carpeta, recursive = TRUE, showWarnings = FALSE)
  bloqueo <- file.path(carpeta, ".preparando")
  if (!dir.create(bloqueo, showWarnings = FALSE))
    stop("Preparación bloqueada: ", bloqueo,
      ". Si se interrumpió una ejecución, retire el directorio vacío tras comprobar que no queda otra activa.")
  on.exit(unlink(bloqueo, recursive = TRUE), add = TRUE)

  actuales <- tools::md5sum(archivos)
  registro <- leer_huellas()
  if (identical(registro, actuales)) {
    message("Insumos verificados. Se reutilizan los productos certificados.")
    return(invisible(NULL))
  }
  cambios <- if (is.null(registro)) archivos else
    archivos[is.na(actuales) | actuales != registro]
  # 02–04 y 06–09 consumen la base. 05 consolida las tres tablas de 02–04.
  insumos <- c(list(original), rep(list(c(celdas, salidas[[1]])), 3),
    list(unlist(salidas[2:4])), rep(list(c(historicas, salidas[[1]])), 4))
  ejecutar <- function(script, argumentos = character()) {
    r <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")
    message("Ejecutando ", script)
    salida <- tempfile()
    on.exit(unlink(salida))
    estado <- system2(r, c("--vanilla", shQuote(script), argumentos), stdout = salida, stderr = salida)
    cat("\n>>> ", script, " ", argumentos, "\n", sep = "", file = log, append = TRUE)
    if (!file.append(log, salida) || estado != 0L) stop("Falló ", script, ". Consulte ", log)
  }
  log <- file.path(carpeta, "preparacion_libro.log")
  cat(format(Sys.time(), tz = "UTC", usetz = TRUE), R.version.string,
      "\nArchivos por comprobar:", paste(cambios, collapse = ", "), "\n", file = log)
  for (i in seq_along(etapas)) {
    if (any(c(etapas[i], insumos[[i]], salidas[[i]]) %in% cambios)) {
      ejecutar(etapas[i])
      cambios <- union(cambios, salidas[[i]])
    }
  }
  ejecutar("scripts/validar_issue_3.R", "datos")
  final <- tools::md5sum(archivos)
  fijos <- union(fuentes_datos, setdiff(archivos, cambios))
  if (anyNA(final) || !identical(final[fijos], actuales[fijos]))
    stop("Falta un producto o cambió un insumo durante la preparación. Repita el renderizado.")
  temporal <- tempfile(tmpdir = carpeta)
  on.exit(unlink(temporal), add = TRUE)
  write.csv(data.frame(archivo = archivos, md5 = unname(final)), temporal, row.names = FALSE)
  if (!file.rename(temporal, ruta_huellas)) stop("No se pudo guardar ", ruta_huellas)
  verificar_insumos()
  message("Insumos reconstruidos y verificados. Registro: ", log)
}
preparar()
