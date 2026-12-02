# Pre-render de Quarto. Sólo el orquestador certifica los archivos recién generados.
ruta <- "datos/procesados/huellas_libro.csv"
original <- "datos/originales/2019_estructural_empresarial_bdd.csv"
etapas <- list.files("scripts", "^0[1-9]_.*[.]R$", full.names = TRUE)
productos <- list.files("datos/procesados", "[.](csv|rds)$", full.names = TRUE)
archivos <- c(original, etapas, "scripts/celdas_2019.R", "scripts/muestras_historicas.R",
              setdiff(productos, ruta))
if (identical(commandArgs(TRUE), "--registrar")) {
  stopifnot(all(file.exists(archivos)), length(productos) > 0)
  write.csv(data.frame(archivo = archivos, md5 = unname(tools::md5sum(archivos))),
            ruta, row.names = FALSE)
} else {
  instruccion <- "Ejecute Rscript --vanilla scripts/00_reconstruir.R desde la raíz."
  if (!file.exists(ruta)) stop("Faltan los resultados certificados. ", instruccion)
  certificado <- read.csv(ruta, colClasses = "character")
  if (!all(file.exists(certificado$archivo)) ||
      !identical(unname(tools::md5sum(certificado$archivo)), certificado$md5))
    stop("Cambió una fuente o un producto desde la última reconstrucción. ", instruccion)
}
