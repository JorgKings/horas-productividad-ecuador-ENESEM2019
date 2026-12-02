# Ejecutar desde la raíz, después de renderizar el libro.
# Rscript --vanilla scripts/validar_issue_4.R
validar <- function() {
  registro <- "documentacion/issue_4_validacion.txt"
  anotar <- function(...) cat(..., "\n", file = registro, append = TRUE)
  n <- 0L
  prueba <- function(nombre, cumple) {
    if (!isTRUE(cumple)) {
      anotar("FALLIDA |", nombre)
      stop(nombre, call. = FALSE)
    }
    n <<- n + 1L
    anotar("APROBADA |", nombre)
  }
  leer <- function(ruta) paste(readLines(ruta, encoding = "UTF-8", warn = FALSE), collapse = "\n")
  capturar <- function(texto, patron) regmatches(texto, gregexpr(patron, texto, perl = TRUE))[[1]]
  anotar("\nPruebas focalizadas del Issue 4 |", R.version.string, "|", format(Sys.time(), usetz = TRUE))
  # DOI contrastados con las publicaciones. Las pruebas locales detectan cambios de claves y metadatos.
  doi <- c(pencavel2015 = "10.1111/ecoj.12166", collewet2017 = "10.1016/j.labeco.2017.03.006",
    delmez2018 = "10.1111/labr.12128", camino2018 = "10.32826/cude.v41i117.91",
    campoverde2022 = "10.18235/0004664", pavcnik2002 = "10.1111/1467-937X.00205",
    ocde2001 = "10.1787/9789264194519-en")
  centrales <- names(doi)[1:6]
  todas <- c(names(doi), "inecboletin2019")
  salida <- tempfile(fileext = ".json")
  estado <- system2("quarto", c("pandoc", "references.bib", "--from=biblatex", "--to=csljson",
                               "-o", shQuote(salida)))
  prueba("Bibliografía legible por Pandoc", estado == 0 && file.exists(salida))
  bib <- jsonlite::fromJSON(salida, simplifyVector = FALSE)
  ids <- vapply(bib, "[[", character(1), "id")
  prueba("Claves bibliográficas únicas", !anyDuplicated(ids))
  names(bib) <- ids
  prueba("DOI de los seis estudios y del manual", all(vapply(names(doi), function(id) {
    identical(bib[[id]]$DOI, unname(doi[id]))
  }, logical(1))))
  prueba("Boletín oficial identificado", endsWith(bib$inecboletin2019$URL, "2019_ENESEM_Boletin.pdf"))
  intro <- leer("capitulos/introduccion.qmd")
  revision <- leer("capitulos/revision_literatura.qmd")
  citadas <- unique(sub("^@", "", capturar(paste(intro, revision),
    "@[a-zA-Z][a-zA-Z0-9_-]*")))
  prueba("Correspondencia entre citas activas y fuentes verificadas", setequal(citadas, todas))
  html <- leer("_book/capitulos/revision_literatura.html")
  referencias <- leer("_book/capitulos/referencias.html")
  for (id in centrales) {
    prueba(paste("Cita, entrada y DOI en HTML", id),
      grepl(paste0("ref-",id), html, fixed = TRUE) &&
      grepl(paste0('id="ref-',id,'"'), referencias, fixed = TRUE) &&
      grepl(unname(doi[id]), referencias, fixed = TRUE))
  }
  for (id in c("tbl-estudios-centrales", "tbl-fundamento-variables", "tbl-afirmacion-evidencia")) {
    inicio <- regexpr(paste0('id="',id,'"'), html, fixed = TRUE)[1]
    tabla <- if (inicio > 0) strsplit(substring(html, inicio), "</table>", fixed = TRUE)[[1]][1] else ""
    filas <- length(capturar(tabla, "</tr>")) - 1L
    esperadas <- switch(id, "tbl-estudios-centrales" = 6L, "tbl-fundamento-variables" = 7L,
                        "tbl-afirmacion-evidencia" = 5L)
    prueba(paste("Filas renderizadas", id, esperadas), filas == esperadas)
  }
  prueba("La pregunta y el estatus provisional figuran en la introducción renderizada",
    grepl("a empleo, capital inicial, sector y provincia comparables", leer("_book/capitulos/introduccion.html"), fixed = TRUE) &&
    grepl("sigue pendiente", leer("_book/capitulos/introduccion.html"), fixed = TRUE))
  prueba("Archivo de correlaciones identificado", grepl("Archivo histórico de correlaciones",
    leer("_book/capitulos/evidencia_correlacional.html"), fixed = TRUE))
  pdf <- "_book/ENESEM-2019.pdf"
  prueba("Libro PDF legible tras compilar", file.exists(pdf) && rawToChar(readBin(pdf, "raw", 5)) == "%PDF-")
  anotar("Resultado:", n, "aprobadas, 0 fallidas.")
}
validar()
