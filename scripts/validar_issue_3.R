# Auditoría focalizada. Las pruebas interrumpen el flujo ante una discrepancia.
pruebas <- 0L
verificar <- function(nombre, ok) {
  if (!isTRUE(ok)) stop("FALLIDA | ", nombre)
  pruebas <<- pruebas + 1L
  cat("APROBADA |", nombre, "\n")
}
igual <- function(x, y) isTRUE(all.equal(unname(x), unname(y), tolerance = 1e-10, check.attributes = FALSE))
leer <- function(x) readRDS(file.path("datos/procesados", paste0(x, "_2019.rds")))
b <- readRDS("datos/procesados/base_estudio.rds")
general <- leer("correlacion_general")
central <- leer("correlacion_sensibilidad")
ver <- leer("verificacion_historica")
archivo <- "datos/procesados/muestras_issue_3.csv"
muestras <- read.csv(archivo, fileEncoding = "UTF-8")
modo <- match.arg(commandArgs(TRUE)[1], c("datos", "libro"))
if (modo == "datos") {
  csv <- "datos/originales/2019_estructural_empresarial_bdd.csv"
  columnas <- names(read.csv2(csv, nrows = 0, encoding = "UTF-8"))
  tipos <- setNames(rep("NULL", length(columnas)), columnas)
  tipos[c("id_empresa", "des_sector")] <- "character"
  # El CSV cita algunos números. read.csv2 infiere estas columnas tras quitar comillas.
  tipos[c("hanuales", "v5174", "valag", "totalpeoc", "f_exp", "imputada")] <- NA_character_
  a <- read.csv2(csv, encoding = "UTF-8", colClasses = tipos)
  verificar("Original y filas preservadas en su orden", identical(a$id_empresa, b$id_empresa) &&
    all(vapply(names(a), function(v) igual(a[[v]], b[[v]]), logical(1))))
  h <- a$hanuales / a$totalpeoc
  y <- a$valag / a$totalpeoc
  conj <- is.finite(h) & h > 0 & a$totalpeoc > 0 & is.finite(y)
  g <- conj & !is.na(a$des_sector) & nzchar(trimws(a$des_sector))
  w <- a$f_exp
  p <- conj & is.finite(w) & w > 0
  dentro <- function(x, m) {
    lim <- quantile(x[m], c(.01,.99), names = FALSE)
    m & x >= lim[1] & x <= lim[2]
  }
  cotejar <- function(t, m) t$Empresas == sum(m) &&
    igual(t$Pearson, cor(h[m], y[m])) && igual(t$Spearman, cor(rank(h[m]), rank(y[m])))
  verificar("General y rangos desde el CSV", cotejar(general, g))
  recorte <- dentro(h, g) & dentro(y, g)
  verificar("Sensibilidad conjunta e insumo del gráfico", cotejar(central, recorte))
  pond <- function(m) {
    x <- h[m] - weighted.mean(h[m], w[m])
    z <- y[m] - weighted.mean(y[m], w[m])
    sum(w[m]*x*z) / sqrt(sum(w[m]*x*x) * sum(w[m]*z*z))
  }
  verificar("Pearson ponderado por momentos centrados", ver$ponderada$Empresas == sum(p) &&
    igual(ver$ponderada$Pearson_ponderada, pond(p)))
  mina <- g & p & a$des_sector == "Minería"
  verificar("Muestras mineras y correlaciones", cotejar(ver$mineria[1, ], mina) &&
    cotejar(ver$mineria[2, ], dentro(y, mina)))
  sec <- leer("correlacion_sectorial")
  sp <- leer("correlacion_sectorial_ponderada")
  celdas <- leer("diagnostico_sectorial")
  for (s in sec$Sector) {
    m <- g & a$des_sector == s
    v <- m & p
    t <- sp[sp$Sector == s, ]
    cel <- celdas[celdas$Sector == s, ]
    verificar(paste("Tablas, barras y pares en", s), cotejar(sec[sec$Sector == s, ], m) &&
      t$Empresas == sum(v) && igual(t$Pearson_ponderada, pond(v)) &&
      igual(t$Spearman_no_ponderada, cor(rank(h[v]), rank(y[v]))) &&
      cel$Empresas_muestra == sum(v) &&
      igual(cel$Productividad_USD, sum(w[v]*a$valag[v])/sum(w[v]*a$totalpeoc[v])) &&
      igual(cel$Horas_por_trabajador, sum(w[v]*a$hanuales[v])/sum(w[v]*a$totalpeoc[v])))
  }
  verificar("Balance por estimando", all(muestras$finales + muestras$fuera == nrow(a)) &&
    all(muestras$imputadas <= muestras$finales))
  anom <- with(a, hanuales == 0 & v5174 > 0)
  verificar("Conservación de las 29 empresas discrepantes", sum(anom) == 29 &&
    muestras$anomalias_conservadas[muestras$nombre == "Original"] == sum(anom) &&
    muestras$anomalias_conservadas[muestras$nombre == "general"] == 0)
  verificar("Criterios registrados para la muestra histórica", identical(as.integer(c(sum(g),
    sum(p), sum(g & p), sum(recorte), sum(mina), sum(dentro(y, mina)))),
    muestras$finales[muestras$tipo == "Histórico"]))
  for (nivel in c("sectorial","territorial","provincia_sector")) {
    t <- leer(paste0("diagnostico_", nivel))
    verificar(paste("Conteos por celda", nivel), sum(t$Empresas_muestra) == sum(g & p) &&
      sum(t$Registros) == nrow(a))
  }
  cat("Entorno R de cálculo\n")
  print(sessionInfo())
} else {
  pre_render <- normalizePath("scripts/verificar_insumos_libro.R")
  control <- new.env()
  source(pre_render, local = control, encoding = "UTF-8")
  control$verificar_insumos()
  verificar("Quarto acepta el inventario de la ejecución actual", TRUE)
  probar_bloqueo <- function() {
    raiz <- getwd()
    carpeta <- tempfile()
    dir.create(carpeta)
    setwd(carpeta)
    on.exit(setwd(raiz))
    bloqueado <- function(mensaje) tryCatch({
      control$verificar_insumos()
      FALSE
    }, error = function(e) grepl(mensaje, conditionMessage(e), fixed = TRUE))
    verificar("Quarto bloquea una ejecución sin inventario", bloqueado("Faltan los resultados"))
    dir.create("datos/procesados", recursive = TRUE)
    for (dir in unique(dirname(control$archivos))) dir.create(dir, recursive = TRUE, showWarnings = FALSE)
    for (archivo in control$archivos) writeLines("original", archivo)
    write.csv(data.frame(archivo = control$archivos, md5 = unname(tools::md5sum(control$archivos))),
              control$ruta_huellas, row.names = FALSE)
    control$verificar_insumos()
    writeLines("cambio posterior", control$original)
    verificar("Quarto detecta un insumo alterado", bloqueado("Cambió una fuente"))
  }
  probar_bloqueo()
  paginas <- c("_book/index.html", file.path("_book/capitulos",
    sub("[.]qmd$", ".html", list.files("capitulos", "[.]qmd$"))))
  verificar("Todos los capítulos HTML", all(file.exists(paginas)) && all(file.size(paginas) > 0))
  html <- function(ruta) paste(readLines(ruta, encoding = "UTF-8", warn = FALSE), collapse = "\n")
  corr <- html("_book/capitulos/evidencia_correlacional.html")
  contiene <- function(x) grepl(x, corr, fixed = TRUE)
  fmt <- function(x) formatC(x, format = "f", digits = 4, decimal.mark = ",")
  verificar("Conteos históricos en narrativa y tabla HTML", all(vapply(c(general$Empresas,
    central$Empresas), function(n) contiene(paste(n, "empresas")) || contiene(paste(n, "dentro")), logical(1))) &&
    all(vapply(c(general$Empresas,central$Empresas), function(n) contiene(paste0(">",n,"</td>")),logical(1))))
  verificar("Coeficientes del texto y de sus tablas HTML", all(vapply(
    fmt(c(ver$ponderada$Pearson_ponderada, ver$mineria$Pearson)), function(v)
      length(strsplit(corr, v, fixed = TRUE)[[1]]) >= 3L, logical(1))))
  verificar("Conteo original en la portada", grepl(paste(nrow(b), "registros empresariales"),
    html(paginas[1]), fixed = TRUE))
  for (id in c("fig-horas-sector", "fig-productividad-sector", "fig-caja-horas",
               "fig-caja-productividad", "fig-historica-dispersion")) {
    pagina <- if (id == "fig-historica-dispersion") corr else html("_book/capitulos/diagnostico_sectorial.html")
    patron <- paste0('<img[^>]+src="([^"]*',id,'[^"]*[.]png)"')
    fuente <- regmatches(pagina, regexec(patron, pagina))[[1]]
    verificar(paste("Gráfico enlazado y reconstruido", id), length(fuente) == 2L &&
      isTRUE(file.size(file.path("_book/capitulos", fuente[2])) > 0))
  }
  pdf <- "_book/ENESEM-2019.pdf"
  verificar("Libro PDF generado por pdfLaTeX", file.exists(pdf) && rawToChar(readBin(pdf, "raw", 5)) == "%PDF-")
}
cat(sprintf("Resultado %s: %d aprobadas, 0 fallidas.\n", modo, pruebas))
