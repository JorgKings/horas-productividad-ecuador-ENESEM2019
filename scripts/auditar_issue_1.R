# Ejecutar desde la raiz, despues de 01_preparar_base.R. knitr genera la tabla Quarto.
auditar <- function() {
  archivo <- "datos/originales/2019_estructural_empresarial_bdd.csv"
  d <- read.csv2(archivo, encoding = "UTF-8", stringsAsFactors = FALSE,
                 colClasses = c(id_empresa = "character", provincia = "character"))
  b <- readRDS("datos/procesados/base_estudio.rds")
  dic <- "documentacion/Diccionario de Datos Tomo I.ods"
  archivos <- c(archivo, dic, "documentacion/Perfil de Metadatos Tomo I.ods",
                "documentacion/inec_ficha_9_2019.pdf",
                "scripts/01_preparar_base.R", "scripts/auditar_issue_1.R",
                "datos/procesados/base_estudio.rds")
  cat("AUDITORIA ISSUE 1 | ENESEM 2019\n", R.version.string, "\nMD5:\n")
  print(tools::md5sum(archivos))
  pruebas <- logical()
  verificar <- function(nombre, condicion) {
    pruebas[nombre] <<- isTRUE(condicion)
  }
  n <- nrow(d)
  # Git usa LF en el objeto y puede materializar CRLF en Windows.
  verificar("CSV de la edicion auditada", unname(tools::md5sum(archivo)) %in%
              c("3c179eafe1a524195170807b2c49f696", "eeb6aaf7732c3cf932b1d1a168fec200"))
  verificar("Dimensiones, identificacion y orden",
            identical(dim(d), c(3779L, 1060L)) && !anyNA(d$id_empresa) &&
              !anyDuplicated(d$id_empresa) && identical(d$id_empresa, b$id_empresa))
  datos_compartidos <- intersect(names(d), names(b))
  verificar("Codigos originales intactos", identical(d[datos_compartidos], b[datos_compartidos]))

  # El diccionario de esta edicion tiene dos celdas de texto por variable.
  # Se contrasta cada identificador extraido con la cabecera completa del CSV.
  con <- unz(dic, "content.xml", open = "rb")
  xml <- rawToChar(readBin(con, "raw", n = unzip(dic, list = TRUE)$Length[
    unzip(dic, list = TRUE)$Name == "content.xml"]))
  close(con)
  Encoding(xml) <- "UTF-8"
  xml <- gsub("<text:s/>", " ", xml, fixed = TRUE)
  filas <- strsplit(xml, "</table:table-row>", fixed = TRUE)[[1]]
  celdas <- regmatches(filas, gregexpr("<text:p>[^<]*</text:p>", filas))
  pares <- lapply(celdas[lengths(celdas) >= 2], function(x) {
    gsub("</?text:p>", "", x[1:2])
  })
  etiquetas <- as.data.frame(do.call(rbind, pares), stringsAsFactors = FALSE)
  names(etiquetas) <- c("codigo", "etiqueta")
  etiquetas <- etiquetas[etiquetas$codigo %in% names(d), ]
  verificar("Inventario completo de etiquetas del diccionario",
            setequal(etiquetas$codigo, names(d)) && nrow(etiquetas) == ncol(d))
  texto <- tolower(iconv(etiquetas$etiqueta, "UTF-8", "ASCII//TRANSLIT"))
  empleo <- grepl("personal|ocupad|trabajador|emplead|permanente|temporal|persona|empleo", texto)
  anual <- grepl("anual|promedio|enero|diciembre|meses|ano", texto)
  cat("\nEmpleo y temporalidad: candidatos lexicos (incluye salarios, costos y otras coincidencias).\n")
  print(etiquetas[empleo & anual, ], row.names = FALSE)
  cat("\nCodigos de empleo total, horas y funcionamiento:\n")
  print(etiquetas[etiquetas$codigo %in% c("v5090","v5430","totalpeoc","v5174","hanuales") |
                    grepl("meses de (actividad|operacion|funcionamiento)|meses trabajados", texto), ],
        row.names = FALSE)

  h <- d$hanuales
  m <- d$v5174
  e <- d$totalpeoc
  y <- d$valag
  w <- d$f_exp
  conocida <- is.finite(h) & is.finite(m)
  igual <- conocida & h == 12 * m
  excepcion <- conocida & !igual
  estado <- factor(ifelse(!conocida, "faltante", ifelse(igual, "coincide", "excepcion")),
                   levels = c("coincide", "excepcion", "faltante"))
  cat("\nIdentidad h = 12*m por imputacion (1 si, 2 no):\n")
  print(addmargins(table(estado, d$imputada, useNA = "ifany")))
  cat("\nMultiplicador implicito h/m para m>0 (no es una medicion de meses):\n")
  print(table(h[m > 0] / m[m > 0], useNA = "ifany"))
  cat("Coincidencias cero/cero:", sum(igual & m == 0), "\n")
  cat("\nExcepciones por empresa:\n")
  print(d[excepcion, c("id_empresa","hanuales","v5174","totalpeoc","imputada")],
        row.names = FALSE)
  verificar("Identidad de horas mensuales", all(m == d$v5172 + d$v5173))
  verificar("Identidad de empleo de noviembre", all(e == d$v5090))
  grupos <- paste0("v", seq(5009, 5081, by = 9))
  verificar("Nueve grupos ocupacionales suman el total", all(e == rowSums(d[grupos])))
  verificar("Valor agregado al centavo", all(abs(y - (d$prodtota - d$consint)) < 0.005))
  verificar("Marca de imputacion contra nota tecnica", all(d$imputada %in% 1:2) &&
              sum(d$imputada == 1) == 39)
  verificar("Clasificacion exhaustiva 12x", identical(as.integer(table(estado)), c(3727L,52L,0L)))
  verificar("Banderas y multiplicadores de la base", all(b$estado_horas_anuales ==
    c("coincide_12","excepcion_12","faltante")[as.integer(estado)]) &&
    all(b$factor_anualizacion_implicito[m > 0] == h[m > 0] / m[m > 0]) &&
    all(is.na(b$factor_anualizacion_implicito[m == 0])))
  positivo_parcial <- excepcion & h > 0 & m > 0
  mult <- h[positivo_parcial] / m[positivo_parcial]
  verificar("Multiplicadores positivos distintos de doce", length(mult) == 23 &&
              all(mult %in% 1:11))
  verificar("Distinguir cero/cero de exposicion positiva", sum(igual & m == 0) == 73 &&
              sum(excepcion & h == 0 & m > 0) == 29)

  # Referencia independiente de los cocientes y convenciones historicas.
  comprobar_ratio <- function(x, a, den, permitido) {
    permitido <- permitido & is.finite(a) & is.finite(den) & den > 0
    all(is.na(x[!permitido])) && all(x[permitido] == a[permitido] / den[permitido])
  }
  verificar("Horas anualizadas por ocupado (actividad positiva)",
            comprobar_ratio(b$horas_anualizadas_por_ocupado_nov, h, e, h > 0))
  verificar("VA anual por ocupado, incluido signo",
            comprobar_ratio(b$va_anual_por_ocupado_nov, y, e, TRUE))
  verificar("VA anual por hora, incluido signo",
            comprobar_ratio(b$va_anual_por_hora_anualizada, y, h, TRUE))
  verificar("Intensidad de noviembre, incluye cero registrado",
            comprobar_ratio(b$horas_nov_por_ocupado_nov, m, e, m >= 0))
  verificar("Compatibilidad de nombres historicos",
            identical(b$valagh, b$va_anual_por_hora_anualizada) &&
              identical(b$horas_por_trabajador, b$horas_anualizadas_por_ocupado_nov) &&
              identical(b$productividad_por_trabajador, b$va_anual_por_ocupado_nov))
  rubros <- paste0("v", c(4011,4037,4061,4075,4089,4103))
  capital <- b$capital_edificios_equipo_inicial_usd
  verificar("Capital inicial por componentes", all(capital == Reduce("+", d[rubros])) &&
              all(as.matrix(d[rubros]) >= 0))
  perfil <- function(x) {
    fin <- x[is.finite(x)]
    c(NA_o_inf = length(x)-length(fin), cero = sum(fin == 0), negativo = sum(fin < 0),
      quantile(fin, c(0,.01,.25,.5,.75,.99,1), names = TRUE))
  }
  cat("\nDistribuciones sin ponderar, sin recorte:\n")
  variables <- c("hanuales","v5174","totalpeoc","valag","f_exp","v4145","sal31dic",
                 "capital_edificios_equipo_inicial_usd","horas_anualizadas_por_ocupado_nov",
                 "va_anual_por_ocupado_nov","va_anual_por_hora_anualizada","horas_nov_por_ocupado_nov")
  print(t(vapply(b[variables], perfil, numeric(10))), digits = 9)
  cat("\nExtremos de intensidad por encima de 360 horas/mes (manual, revision):\n")
  extremos <- which(b$horas_nov_por_ocupado_nov > 360)
  print(b[extremos, c("id_empresa","v5174","totalpeoc","horas_nov_por_ocupado_nov")],
        row.names = FALSE)
  cat("\nMuestras independientes por estimando; las exclusiones pueden coincidir:\n")
  valido_peso <- is.finite(w) & w > 0
  anual <- b$muestra_correlacion
  mensual <- is.finite(b$horas_nov_por_ocupado_nov)
  regla_b <- is.finite(y) & is.finite(e) & e > 0 & is.finite(m) & m > 0 &
    is.finite(capital) & !is.na(d$des_sector) & nzchar(trimws(d$des_sector)) &
    !is.na(d$provincia) & nzchar(trimws(d$provincia))
  verificar("Muestra B y reglas de elegibilidad", identical(regla_b, b$muestra_b_noviembre))
  muestras <- list(intensidad_anual = is.finite(b$horas_por_trabajador),
                   va_persona = is.finite(b$productividad_por_trabajador),
                   va_hora = b$muestra_valagh, anual_A = anual, mensual = mensual,
                   B = regla_b, B_sin_imputadas = regla_b & d$imputada == 2,
                   B_va_positivo = regla_b & y > 0, B_capital_positivo = regla_b & capital > 0,
                   B_horas_anuales_positivas = regla_b & h > 0,
                   oficial_valagpo = y > 0 & e > 0 & valido_peso,
                   oficial_valagh = y > 0 & h > 0 & valido_peso)
  contar <- function(s) c(validas = sum(s), excluidas = sum(!s),
                          imputadas_validas = sum(s & d$imputada == 1))
  print(t(vapply(muestras, contar, integer(3))))
  cat("Exclusiones B consecutivas:\n")
  print(table(factor(ifelse(!is.finite(y), "1_VA", ifelse(!is.finite(e) | e <= 0, "2_empleo",
     ifelse(!is.finite(m) | m <= 0, "3_horas", ifelse(!regla_b, "4_controles", "5_elegible")))),
     levels = c("1_VA","2_empleo","3_horas","4_controles","5_elegible"))))
  verificar("Conteos analiticos A y B", sum(anual) == 3677 && sum(regla_b) == 3706)
  verificar("Validez del factor final: finito y positivo", all(valido_peso))
  cat("\nControles externos nacionales, con los filtros por indicador de cuadro 8:\n")
  expandir_ratio <- function(a, den, s) sum(a[s]*w[s]) / sum(den[s]*w[s])
  va_persona <- expandir_ratio(y, e, muestras$oficial_valagpo)
  va_hora <- expandir_ratio(y, h, muestras$oficial_valagh)
  print(c(empresas = sum(w), empleo = sum(w*e), VA_millones = sum(w*y)/1e6,
          va_persona = va_persona, va_hora = va_hora, pesos_menores_a_uno = sum(w < 1)))
  verificar("Totales nacionales INEC al redondeo publicado",
            round(sum(w)) == 14430 && round(sum(w*e)) == 996894 && round(sum(w*y)/1e6) == 31484)
  verificar("Valor agregado por persona publicado", round(va_persona) == 33719)
  verificar("Valor agregado por hora publicado", round(va_hora, 2) == 12.83)
  # Escenario contrafactual: suponer 12 meses para todas. No altera hanuales.
  s12 <- y > 0 & m > 0 & valido_peso
  comun_h <- muestras$oficial_valagh & s12
  cat("Sensibilidad del VA/h nacional, cociente de sumas (N y USD/h):\n")
  print(rbind(publicado = c(sum(muestras$oficial_valagh), va_hora),
    publicado_comun = c(sum(comun_h), expandir_ratio(y, h, comun_h)),
    doce_meses_comun = c(sum(comun_h), expandir_ratio(y, 12*m, comun_h)),
    doce_meses_elegibles = c(sum(s12), expandir_ratio(y, 12*m, s12))))

  cat("\nSensibilidad A: N, intensidad mediana, Pearson y Spearman con VA/persona.",
      "\nUnidad de intensidad en TODOS los escenarios: horas por persona y mes",
      "(h anual /12 solo para comparar la escala). Sin pesos, sin inferencia.\n")
  sensibilidad <- function(x, s) {
    a <- x[s]
    p <- b$va_anual_por_ocupado_nov[s]
    c(n = length(a), mediana = median(a), pearson = cor(a,p), spearman = cor(a,p,method="spearman"))
  }
  ia <- b$horas_anualizadas_por_ocupado_nov / 12
  im <- b$horas_nov_por_ocupado_nov
  comun <- anual & regla_b
  p <- b$va_anual_por_ocupado_nov
  central <- function(x) {
    lim <- quantile(x[comun], c(.01,.99))
    is.finite(x) & x >= lim[1] & x <= lim[2]
  }
  print(rbind(anual_comun = sensibilidad(ia,comun), noviembre_comun = sensibilidad(im,comun),
     noviembre_B = sensibilidad(im,regla_b), noviembre_sin_imputadas = sensibilidad(im,regla_b & d$imputada==2),
     anual_sin_imputadas = sensibilidad(ia,comun & d$imputada==2),
     anual_solo_coincidencias = sensibilidad(ia,comun & igual),
     anual_central = sensibilidad(ia,comun & central(ia) & central(p))), digits = 8)
  cat("\nAcoplamiento: VA/E = (H/E)*(VA/H). Descomposicion de la covarianza logaritmica\n")
  verificar("Identidad del producto de cocientes", isTRUE(all.equal(p[comun],
              b$horas_por_trabajador[comun] * b$valagh[comun])))
  s <- comun & y > 0
  X <- log(h[s]); Y <- log(y[s]); D <- log(e[s])
  partes <- c(cov_h_va = cov(X,Y), menos_cov_h_e = -cov(X,D),
              menos_cov_va_e = -cov(Y,D), var_e = var(D))
  observada <- cov(X-D,Y-D)
  print(c(n = sum(s), partes, suma = sum(partes), observada = observada))
  verificar("Descomposicion de covarianza con divisor comun",
            isTRUE(all.equal(unname(sum(partes)), observada)))

  # Solo la matriz de regresores candidatos. No se ajusta una regresion.
  matriz <- model.matrix(~ totalpeoc + horas_nov_por_ocupado_nov +
              capital_edificios_equipo_inicial_usd + factor(des_sector) + factor(provincia),
              b[regla_b, ])
  est <- scale(matriz[, -1, drop = FALSE])
  cat("\nDiseno B. Continuas: correlaciones; matriz centrada y estandarizada con dummies:\n")
  print(cor(est[,1:3]))
  rango <- qr(est)$rank
  print(c(n = nrow(est), columnas_sin_intercepto = ncol(est), rango = rango,
          condicion = kappa(est,exact = TRUE)))
  verificar("Diseno B sin colinealidad exacta", rango == ncol(est))
  # Evaluar solo el bloque vigente de la tabla, sin ejecutar capitulos historicos.
  capitulo <- "capitulos/datos_variables.qmd"
  lineas <- readLines(capitulo, encoding = "UTF-8")
  inicio <- which(lineas == "```{r}")
  fin <- which(lineas == "```")
  stopifnot(length(inicio) == 1L, length(fin) == 1L, fin > inicio)
  entorno_tabla <- new.env(parent = environment())
  tabla <- eval(parse(text = lineas[seq(inicio + 1, fin - 1)]), entorno_tabla)
  verificar("Tabla Quarto reproduce muestras auditadas",
            inherits(tabla, "knitr_kable") && identical(as.integer(entorno_tabla$n),
              as.integer(c(n, sum(mensual), sum(anual), sum(is.finite(p)),
                           sum(b$muestra_valagh), sum(regla_b)))))
  documentos <- c("index.qmd", capitulo, "capitulos/introduccion.qmd",
    "capitulos/diagnostico_sectorial.qmd", "capitulos/diagnostico_territorial.qmd",
    "capitulos/problemas_potencialidades.qmd", "capitulos/evidencia_correlacional.qmd",
    "documentacion/issue_1_metodologia.md")
  enlaces_validos <- function(doc) {
    lineas <- readLines(doc, encoding = "UTF-8")
    coincidencias <- regmatches(lineas, gregexpr("\\]\\([^)]+\\)", lineas))
    destinos <- sub("^\\]\\((.*)\\)$", "\\1", unlist(coincidencias))
    locales <- destinos[!grepl("^(https?://|#)", destinos)]
    all(file.exists(file.path(dirname(doc), locales)))
  }
  verificar("Enlaces de evidencia locales", all(vapply(documentos, enlaces_validos, logical(1))))
  print(data.frame(prueba = names(pruebas), resultado = ifelse(pruebas,"PASS","FAIL")), row.names = FALSE)
  cat(sprintf("\n%d aprobadas | %d fallidas\n", sum(pruebas), sum(!pruebas)))
  if (!all(pruebas)) stop("Revisar pruebas FAIL en el registro.")
}

salida <- "documentacion/issue_1_auditoria.txt"
registrar <- function() {
  conexion <- file(salida, "wt", encoding = "UTF-8")
  sink(conexion)
  on.exit({sink(); close(conexion)})
  options(width = 160, max.print = 20000)
  auditar()
}
registrar()
cat("Registro completo:", salida, "\n")
