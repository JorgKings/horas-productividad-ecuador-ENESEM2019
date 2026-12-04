# Desde la raíz del repositorio: Rscript --vanilla scripts/00_reconstruir.R
# La sesión de cada etapa sólo recibe archivos de la reconstrucción actual.
reconstruir <- function() {
  raiz <- normalizePath(".", winslash = "/")
  log <- file.path(raiz, "documentacion/issue_3_ejecucion.txt")
  registrar <- function(...) cat(..., "\n", file = log, append = TRUE)
  registrar("\nENESEM 2019 | Reconstrucción limpia del Issue 3")
  tryCatch({
    registrar(format(Sys.time(), tz = "UTC", usetz = TRUE), R.version.string)
    entrada <- "datos/originales/2019_estructural_empresarial_bdd.csv"
    etapas <- sort(list.files("scripts", "^0[1-9]_.*[.]R$", full.names = TRUE))
    stopifnot(identical(substr(basename(etapas), 1, 2), sprintf("%02d", 1:9)))
    dependencias <- c("knitr", "rmarkdown", "ggplot2", "tinytex")
    for (p in dependencias) {
      if (!requireNamespace(p, quietly = TRUE)) stop("Falta el paquete ", p)
      registrar(p, as.character(packageVersion(p)))
    }
    quarto <- Sys.which("quarto")
    tex <- Sys.which("pdflatex")
    if (!nzchar(quarto) || !nzchar(tex)) stop("Se requieren Quarto y pdfLaTeX en PATH")
    registrar("Quarto", system2(quarto, "--version", stdout = TRUE))
    registrar(system2(tex, "--version", stdout = TRUE)[1])
    r <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")
    Sys.setenv(QUARTO_R = r, R_PROFILE_USER = tempfile(), R_ENVIRON_USER = tempfile())
    fuentes <- c(entrada, etapas, "scripts/muestras_historicas.R", "scripts/celdas_2019.R",
      "scripts/validar_issue_3.R", "scripts/verificar_insumos_libro.R", "scripts/preparar_insumos_libro.R",
      "scripts/presentacion_libro.R",
      "_quarto.yml", "index.qmd", "references.bib", "custom.scss",
      list.files("capitulos", "[.]qmd$", full.names = TRUE), "documentacion/apa.csl",
      "documentacion/inec_ficha_9_2019.pdf", "documentacion/issue_1_metodologia.md",
      "documentacion/issue_2_metodologia.md")
    faltan <- fuentes[!file.exists(fuentes)]
    if (length(faltan)) stop("Falta una entrada: ", paste(faltan, collapse = ", "))
    aislada <- tempfile("enesem-")
    if (!dir.create(aislada)) stop("No se pudo crear la carpeta aislada")
    copiar <- function(archivos, desde, hasta) {
      for (carpeta in unique(dirname(archivos))) {
        dir.create(file.path(hasta, carpeta), recursive = TRUE, showWarnings = FALSE)
      }
      for (a in archivos) {
        if (!file.copy(file.path(desde, a), file.path(hasta, a), overwrite = TRUE))
          stop("Error de copia: ", a)
      }
    }
    copiar(fuentes, raiz, aislada)
    setwd(aislada)
    on.exit(setwd(raiz), add = TRUE)
    registrar("Fuentes copiadas a", normalizePath(aislada), "| MD5:")
    for (a in fuentes) registrar(unname(tools::md5sum(a)), a)
    stopifnot(!any(file.exists(c("datos/procesados", "_book", "_freeze", ".quarto", ".RData"))))
    ejecutar <- function(programa, args) {
      registrar("\n>>>", basename(programa), paste(args, collapse = " "))
      salida <- tempfile()
      estado <- system2(programa, args, stdout = salida, stderr = salida)
      if (file.exists(salida)) file.append(log, salida)
      if (estado != 0) stop("Código ", estado, " en ", paste(args, collapse = " "))
    }
    ejecutar(r, c("--vanilla", "scripts/preparar_insumos_libro.R"))
    if (!file.append(log, "datos/procesados/preparacion_libro.log")) stop("Error al guardar el registro de datos")
    for (formato in c("html", "pdf"))
      ejecutar(quarto, c("render", ".", "--to", formato, "--no-clean"))
    ejecutar(r, c("--vanilla", "scripts/validar_issue_3.R", "libro"))
    productos <- c(list.files("datos/procesados", full.names = TRUE),
                   list.files("_book", recursive = TRUE, full.names = TRUE))
    # Sólo se reemplazan los productos generados. Se respaldan para revertir una copia parcial.
    respaldo <- tempfile("anteriores-")
    dir.create(respaldo)
    anteriores <- productos[file.exists(file.path(raiz, productos))]
    copiar(anteriores, raiz, respaldo)
    tryCatch({
      copiar(productos, aislada, raiz)
      stopifnot(identical(unname(tools::md5sum(productos)),
                          unname(tools::md5sum(file.path(raiz, productos)))))
    }, error = function(e) {
      copiar(anteriores, respaldo, raiz)
      unlink(file.path(raiz, setdiff(productos, anteriores)))
      stop(e)
    })
    registrar("\nProductos generados y verificados por MD5:")
    for (a in productos) registrar(unname(tools::md5sum(a)), a)
    registrar("FIN CORRECTO")
  }, error = function(e) { registrar("FALLO:", conditionMessage(e)); stop(e) })
}
reconstruir()
