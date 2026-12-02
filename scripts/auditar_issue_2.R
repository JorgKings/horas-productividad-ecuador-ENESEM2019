# Ejecutar desde la raiz despues de los scripts 02 a 05. Auditoria exclusiva del Issue 2.
auditar <- function() {
  registro <- file("documentacion/issue_2_auditoria.txt", "wt", encoding = "UTF-8")
  sink(registro)
  on.exit({sink(); close(registro)})
  pruebas <- logical()
  verificar <- function(nombre, valor) {
    pruebas[nombre] <<- isTRUE(valor)
    cat(if (isTRUE(valor)) "PASS" else "FAIL", nombre, "\n")
  }
  mismo <- function(x, y) isTRUE(all.equal(as.numeric(x), as.numeric(y), tolerance = 1e-10))
  insumo <- "datos/originales/2019_estructural_empresarial_bdd.csv"
  rutas <- file.path("datos/procesados", paste0("diagnostico_",
    c("sectorial","territorial","provincia_sector"), "_2019.rds"))
  csv <- "datos/procesados/celdas_issue_2.csv"
  codigos <- names(read.csv2(insumo, nrows = 0))
  # Leer solo los campos necesarios. Preservar los ceros iniciales de provincia.
  conservar <- c("id_empresa","provincia","des_sector","des_tamano","cod_letra",
                 "k","f_exp","imputada","hanuales","valag","totalpeoc")
  clases <- setNames(rep("NULL", length(codigos)), codigos)
  clases[conservar] <- NA_character_
  clases[c("id_empresa","provincia")] <- "character"
  d <- read.csv2(insumo, colClasses = clases, encoding = "UTF-8")
  a <- readRDS("datos/procesados/base_estudio.rds")
  t <- do.call(rbind, lapply(rutas, readRDS))
  v <- with(d, is.finite(valag) & hanuales > 0 & totalpeoc > 0)
  cat("ENESEM 2019 | Issue 2 |", R.version.string, "\n")
  print(tools::md5sum(c(insumo,"datos/procesados/base_estudio.rds",
      "scripts/celdas_2019.R",list.files("scripts",pattern="^0[2-5]_",full.names=TRUE),
      "scripts/auditar_issue_2.R",rutas,csv)))
  cat("\nCampos del CSV para el diseno y la clasificacion:\n")
  print(intersect(c("f_exp","id_empresa","provincia","cod_region","des_region","cod_letra",
    "des_letra","cod_sector","des_sector","cod_tamano","des_tamano","k","imputada"), codigos))
  candidatos <- grep("estrat|dominio|congl|(^|_)upm|^pst$|n_fin|fpc|replica|forzosa|prob_incl",
                     codigos, ignore.case = TRUE, value = TRUE)
  cat("Candidatos adicionales segun nombres de campos:", toString(candidatos), "\n")
  verificar("Cobertura e identificacion", ncol(read.csv2(insumo,nrows=0)) == 1060 &&
    nrow(d)==3779 && !anyNA(d$id_empresa) && !anyDuplicated(d$id_empresa))
  verificar("Plan publicado: faltan Pst y N_fin; k es constante", !length(candidatos) &&
    all(d$k==1) && all(conservar %in% codigos))
  verificar("Codigos y empresas coinciden entre CSV y base procesada",
    identical(a$id_empresa,d$id_empresa) && identical(a$provincia,d$provincia) &&
    identical(a$sector,d$des_sector) && all(vapply(c("f_exp","imputada","valag","totalpeoc","hanuales"),
      function(z) identical(a[[z]], d[[z]]), logical(1))))
  verificar("Pesos finales validos, incluido el inferior a uno", all(is.finite(d$f_exp) & d$f_exp > 0) &&
    sum(d$f_exp<1)==1 && sum(d$f_exp==1)==3069)
  verificar("Total expandido del marco actualizado", round(sum(d$f_exp))==14430)
  verificar("Muestra conjunta historica, con VA no positivo incluido", sum(v)==3677 &&
    any(v & d$valag<=0) && all(d$imputada %in% 1:2) && sum(d$imputada==1)==39)
  sector <- t[t$Nivel=="Sector",]
  provincia <- t[t$Nivel=="Provincia",]
  cruz <- t[t$Nivel=="Provincia-sector",]
  verificar("Grilla de sectores, provincias y cruces sin duplicados",
    nrow(sector)==5 && nrow(provincia)==24 && nrow(cruz)==120 &&
      !anyDuplicated(t[c("Nivel","Provincia","Sector")]) &&
      setequal(provincia$Provincia, sprintf("%02d",1:24)) &&
      all(table(cruz$Sector,cruz$Provincia)==1))
  # Tabla 14 de la metodologia INEC, p. 56: toda la poblacion cubierta.
  oficiales <- data.frame(sector=c("Comercio","Construcción","Manufactura","Minería","Servicios"),
    empresas=c(7486,789,1927,193,4035), empleo=c(277140,46018,245025,32379,396331))
  j <- match(oficiales$sector,sector$Sector)
  verificar("Cinco conteos expandidos contra cifras oficiales", all(round(sector$Expandidas_total[j])==oficiales$empresas))
  emp <- tapply(d$totalpeoc*d$f_exp,d$des_sector,sum)
  verificar("Cinco totales de empleo contra cifras oficiales", all(round(emp[oficiales$sector])==oficiales$empleo))
  cat("\nReferencia Tabla 14 (INEC), calculado sobre todos los registros:\n")
  oficiales$empresas_calculadas <- sector$Expandidas_total[j]
  oficiales$empleo_calculado <- as.numeric(emp[oficiales$sector])
  print(oficiales)
  controles <- matrix(FALSE,nrow(t),6,dimnames=list(NULL,c("Conteos y exclusiones","Expansion e imputacion",
      "Distribucion de pesos","Kish y concentracion","Regla editorial","Cocientes y supresion")))
  for (i in seq_len(nrow(t))) {
    f <- t[i,]
    en <- (is.na(f$Provincia) | d$provincia == f$Provincia) &
          (is.na(f$Sector) | d$des_sector == f$Sector)
    s <- en & v
    w <- d$f_exp[s]
    den <- w*d$totalpeoc[s]
    n <- sum(s)
    kish <- if(n) 1/sum((w/sum(w))^2) else NA_real_
    cuota <- if(n) max(den/sum(den)) else NA_real_
    permitido <- n>0 && (f$Nivel=="Sector" || (f$Nivel=="Provincia" && cuota < .5))
    controles[i,1] <- all(c(f$Registros,f$Empresas_muestra,f$Excluidas)==c(sum(en),n,sum(en & !v)))
    controles[i,2] <- mismo(c(f$Expandidas_total,f$Expandidas_elegibles,f$Imputadas_total,f$Imputadas_elegibles),
                             c(sum(d$f_exp[en]),sum(w),sum(d$imputada[en]==1),sum(d$imputada[s]==1)))
    q <- if(n) quantile(w,c(0,.25,.5,.75,1)) else rep(NA_real_,5)
    controles[i,3] <- mismo(unlist(f[c("Peso_min","Peso_p25","Peso_mediana","Peso_p75","Peso_max")]),q)
    controles[i,4] <- mismo(c(f$N_efectivo_pesos,f$Cuota_max_empleo,f$Cuota_max_peso),
                         c(kish,cuota,if(n) max(w/sum(w)) else NA_real_))
    controles[i,5] <- (f$Estado %in% c("Descriptivo sectorial nacional","Exploratorio provincial")) == permitido &&
       nzchar(f$Advertencia)
    observado <- c(f$Horas_por_trabajador,f$Productividad_USD)
    controles[i,6] <- if(permitido) mismo(observado, c(sum(w*d$hanuales[s]),sum(w*d$valag[s]))/sum(den)) else all(is.na(observado))
  }
  for(k in colnames(controles)) verificar(paste(k,"en las 149 celdas"),all(controles[,k]))
  verificar("Cruces vacios y sin resultados economicos", sum(cruz$Registros==0)==36 &&
     all(is.na(cruz$Productividad_USD)) && all(is.na(cruz$Horas_por_trabajador)))
  verificar("Sin corte de diez; supresion por concentracion", any(provincia$Empresas_muestra<10 &
    is.finite(provincia$Productividad_USD)) && any(provincia$Empresas_muestra>=10 & is.na(provincia$Productividad_USD)))
  exportada <- read.csv(csv,fileEncoding="UTF-8",na.strings="",colClasses=c(Provincia="character"))
  verificar("Tabla CSV reproduce las tres salidas locales",
    isTRUE(all.equal(t,exportada,check.attributes=FALSE,tolerance=1e-10)))
  brechas <- readRDS("datos/procesados/brechas_productividad_2019.rds")
  verificar("Brechas anteriores retiradas", nrow(brechas)==120 && all(is.na(brechas$Brecha_productividad_pct)) &&
     all(is.na(brechas$Diferencia_horas)) && identical(brechas$Estado,cruz$Estado))
  # Ejecuta solo los tres capitulos modificados. El texto y las figuras de prueba
  # quedan en el directorio temporal; la edicion historica del libro se conserva.
  raiz <- getwd()
  knitr::opts_knit$set(root.dir = raiz)
  knitr::opts_chunk$set(error = FALSE, fig.path = file.path(tempdir(), "issue2-"))
  capitulos <- c("diagnostico_sectorial","diagnostico_territorial","problemas_potencialidades")
  for (nombre in capitulos) {
    entrada <- file.path("capitulos", paste0(nombre,".qmd"))
    destino <- file.path(tempdir(), paste0(nombre,".md"))
    entorno <- new.env(parent = globalenv())
    knitr::knit(entrada, output = destino, envir = entorno, quiet = TRUE)
    pagina <- paste(readLines(destino, encoding = "UTF-8"), collapse = "\n")
    correcto <- switch(nombre,
      diagnostico_sectorial = mismo(entorno$tabla_2$Productividad,sector$Productividad_USD),
      diagnostico_territorial = sum(entorno$visible)==18 && grepl("Omitido",pagina,fixed=TRUE),
      problemas_potencialidades = sum(entorno$x$Registros==0)==36 &&
        !grepl("177,51|54,78", pagina))
    verificar(paste("Ejecucion Quarto/knitr",nombre), correcto)
  }
  cat("\nEstado por nivel:\n");print(with(t,table(Nivel,Estado)))
  cat("\nResumen por nivel:\n");print(aggregate(t[c("Registros","Empresas_muestra","Expandidas_total",
      "Expandidas_elegibles","Imputadas_total","Imputadas_elegibles")],t["Nivel"],sum))
  cat(sprintf("\n%d aprobadas | %d fallidas\n", sum(pruebas),sum(!pruebas)))
  if(!all(pruebas)) stop("Revisar el registro del Issue 2.")
}
auditar()
