# Desde la raíz. Todas las consultas de Git son de lectura.
auditar <- function() {
  log <- "documentacion/issue_5_validacion.txt"
  writeLines("Issue 5 | Validación local de Git y reproducibilidad", log)
  anotar <- function(...) cat(..., "\n", file = log, append = TRUE)
  pruebas <- logical()
  prueba <- function(nombre, ok) {
    ok <- isTRUE(ok)
    pruebas <<- c(pruebas, ok)
    anotar(if (ok) "APROBADA |" else "FALLIDA |", nombre)
  }
  git <- function(...) {
    args <- c("--no-optional-locks", "-c", "core.quotepath=false", ...)
    x <- suppressWarnings(system2("git", vapply(args, shQuote, character(1)), stdout = TRUE, stderr = TRUE))
    if (!is.null(attr(x, "status"))) stop("Falló la consulta Git: ", args[4])
    x
  }
  leer <- function(p) readLines(p, encoding = "UTF-8", warn = FALSE)
  rutas <- c(".RData", ".Rhistory", ".Rproj.user", ".quarto",
             "_quarto_internal_scss_error.scss", "_book", "datos/procesados",
             "documentacion/issue_3_ejecucion.txt")
  csv <- "datos/originales/2019_estructural_empresarial_bdd.csv"
  esenciales <- c(csv, "references.bib", "_quarto.yml", "index.qmd", "custom.scss",
    list.files("capitulos", "[.]qmd$", full.names = TRUE), list.files("scripts", "^0[0-9]_.*[.]R$", full.names = TRUE),
    "scripts/celdas_2019.R", "scripts/muestras_historicas.R", "scripts/verificar_insumos_libro.R",
    "scripts/preparar_insumos_libro.R", "scripts/presentacion_libro.R", "scripts/validar_issue_3.R", "documentacion/apa.csl", "documentacion/inec_ficha_9_2019.pdf",
    "documentacion/issue_1_metodologia.md", "documentacion/issue_2_metodologia.md",
    "documentacion/Diccionario de Datos Tomo I.ods", "documentacion/Perfil de Metadatos Tomo I.ods")
  indice <- git("rev-parse", "--git-path", "index")
  huella_inicial <- tools::sha256sum(indice)
  inicial <- git("ls-files")
  real <- git("ls-files", "--", rutas)
  prueba("Fuentes científicas y entradas del orquestador presentes y versionadas",
         all(file.exists(esenciales)) && all(esenciales %in% inicial))
  prueba("CSV de la edición pública auditada, con LF o CRLF", unname(tools::md5sum(csv)) %in%
    c("3c179eafe1a524195170807b2c49f696", "eeb6aaf7732c3cf932b1d1a168fec200"))
  locales <- git("check-ignore", "-v", "--", "AGENTS.md")
  prueba("Archivo local de instrucciones presente, excluido por info/exclude y ajeno al índice",
    file.exists("AGENTS.md") && any(grepl("info/exclude:", locales, fixed = TRUE)) &&
    !length(git("ls-files", "--", "AGENTS.md")))
  ejemplos <- c(".RData", ".Rhistory", ".Rproj.user/estado", ".quarto/estado", ".Renviron",
    ".env", "_book/index.html", "datos/procesados/base_estudio.rds", "_quarto_internal_scss_error.scss",
    "documentacion/issue_3_ejecucion.txt", "documentacion/local/ejemplo.txt")
  reglas <- git("check-ignore", "--no-index", "-v", "--", ejemplos)
  prueba("Reglas compartidas cubren productos, sesiones y registros locales",
    length(reglas) == length(ejemplos) && all(startsWith(reglas, ".gitignore:")))
  prueba("Ninguna alta privada preparada", !length(git("diff", "--cached", "--name-only",
    "--diff-filter=ACMRT", "--", c(rutas, "AGENTS.md", ".Renviron", ".env", "documentacion/local"))))

  inventario <- "documentacion/local/issue_5_inventario.csv"
  inv <- read.csv(inventario, fileEncoding = "UTF-8-BOM")
  retiro <- subset(inv, decision == "retirar_del_indice")
  prueba("Inventario completo y propuesta limitada a las rutas acordadas",
    !anyDuplicated(inv$ruta) && setequal(inv$ruta, inicial) &&
      setequal(retiro$ruta, real) && !any(esenciales %in% real))
  prueba("Archivos propuestos conservados en disco con sus huellas originales",
    nrow(retiro) > 0 && all(file.exists(retiro$ruta)) &&
      identical(toupper(unname(tools::sha256sum(retiro$ruta))), retiro$sha256_previo))
  doc <- paste(leer("README.md"), collapse = "\n")
  comandos <- c("Rscript --vanilla scripts/00_reconstruir.R", "quarto render . --to html --no-clean",
                "quarto render . --to pdf --no-clean")
  prueba("README contiene los comandos y los formatos del proyecto",
    all(vapply(comandos, grepl, logical(1), x = doc, fixed = TRUE)) &&
    all(c("  html:", "  pdf:") %in% leer("_quarto.yml")) &&
    any(grepl("--no-clean", system2("quarto", c("render", "--help"), stdout = TRUE), fixed = TRUE)))
  enlaces <- regmatches(doc, gregexpr("\\]\\([^)]+\\)", doc))[[1]]
  enlaces <- sub("^\\]\\((.*)\\)$", "\\1", enlaces)
  prueba("Enlaces locales del README disponibles", all(file.exists(enlaces[!grepl("^https://", enlaces)])))
  manifest <- read.delim("documentacion/dependencias.tsv", colClasses = "character")
  pkgs <- c("knitr", "rmarkdown", "ggplot2", "tinytex", "jsonlite")
  requeridos <- vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)
  versiones <- c(R = as.character(getRversion()), Quarto = system2("quarto", "--version", stdout = TRUE)[1],
    Pandoc = sub("^pandoc ", "", system2("quarto", c("pandoc","--version"), stdout = TRUE)[1]),
    pdfTeX = sub("^pdfTeX ([^ ]+) .*", "\\1", system2("pdflatex", "--version", stdout = TRUE)[1]),
    vapply(pkgs, function(p) if (requeridos[p]) as.character(packageVersion(p)) else "ausente", character(1)))
  prueba("Versiones del entorno contrastadas con el manifiesto",
    identical(unname(versiones[manifest$componente]), manifest$version))
  rs <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")
  # Inspeccionar el punto de entrada sin lanzar el orquestador ni sus auditorías.
  prueba("Orquestador R analizable y etapas 01 a 09 disponibles",
    length(parse("scripts/00_reconstruir.R", encoding = "UTF-8")) > 0 &&
    identical(substr(sort(list.files("scripts", "^0[1-9]_.*[.]R$")),1,2),sprintf("%02d",1:9)))
  humo <- function() {
    raiz <- getwd()
    d <- tempfile("enesem-")
    dir.create(file.path(d, "datos/originales"), recursive = TRUE)
    dir.create(file.path(d, "scripts"))
    script <- "scripts/01_preparar_base.R"
    if (!file.copy(csv, file.path(d, csv)) || !file.copy(script, file.path(d, script))) return(FALSE)
    setwd(d)
    on.exit(setwd(raiz))
    if (dir.exists("datos/procesados")) return(FALSE)
    r <- system2(rs, c("--vanilla", script), stdout = TRUE, stderr = TRUE)
    is.null(attr(r, "status")) && nrow(readRDS("datos/procesados/base_estudio.rds")) == 3779
  }
  prueba("Sesión limpia desde el CSV reconstruye la base sin productos previos", humo())
  if (file.exists("datos/procesados/huellas_libro.csv")) {
    salida <- system2(rs, c("--vanilla","scripts/verificar_insumos_libro.R"), stdout = TRUE, stderr = TRUE)
    prueba("Insumos certificados vigentes para el libro", is.null(attr(salida, "status")))
  }
  # Revisar texto científico y de la propuesta, sin volcar coincidencias ni información privada.
  fuentes <- unique(c(setdiff(inicial,real), git("ls-files","--others","--exclude-standard")))
  fuentes <- fuentes[grepl("\\.(R|qmd|md|bib|yml|tsv|txt|Rproj)$|^\\.gitignore$",fuentes) &
                     !startsWith(fuentes,"documentacion/local/")]
  patron <- paste0("(?i)([a-z]:[\\\\/](users|workspace|home|program files)[\\\\/]|",
    "/(Users|home)/[[:alnum:]_.-]+/|-----BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY-----|",
    "github_pat_[[:alnum:]_]{20,}|gh[pousr]_[[:alnum:]]{20,}|AKIA[A-Z0-9]{16}|",
    "(password|api[_-]?key|access[_-]?token)\\s*[:=]\\s*[\"'][[:alnum:]_+/=-]{12,})")
  prueba("Texto seleccionado sin patrones detectados de rutas privadas, claves o credenciales",
    !any(vapply(fuentes, function(p) any(grepl(patron, leer(p), perl = TRUE)), logical(1))))
  anotar("Archivos rastreados:", length(inicial), "| bajas propuestas:", length(real),
         "| restantes en la propuesta:", length(setdiff(inicial, real)))
  prueba("Índice idéntico al inicial (SHA-256) y ningún cambio preparado",
    identical(huella_inicial, tools::sha256sum(indice)) && !length(git("diff", "--cached", "--name-only")))
  anotar("Resultado:", sum(pruebas), "aprobadas,", sum(!pruebas), "fallidas.")
  if (!all(pruebas)) quit(status = 1)
}
auditar()
