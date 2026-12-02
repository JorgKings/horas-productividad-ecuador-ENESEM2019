# Diagnosticos del Issue 2. Una fila por celda; los margenes se calculan directamente.
provincias_2019 <- setNames(
  c("Azuay", "Bolívar", "Cañar", "Carchi", "Cotopaxi", "Chimborazo", "El Oro",
    "Esmeraldas", "Guayas", "Imbabura", "Loja", "Los Ríos", "Manabí",
    "Morona Santiago", "Napo", "Pastaza", "Pichincha", "Tungurahua",
    "Zamora Chinchipe", "Galápagos", "Sucumbíos", "Orellana",
    "Santo Domingo de los Tsáchilas", "Santa Elena"), sprintf("%02d", 1:24))
sectores_2019 <- c("Comercio", "Construcción", "Manufactura", "Minería", "Servicios")

resumir_celda <- function(d, nivel) {
  # Misma muestra conjunta de los diagnosticos 02-04 anteriores; VA admite todo signo.
  valida <- with(d, is.finite(hanuales) & hanuales > 0 & is.finite(valag) &
                   is.finite(totalpeoc) & totalpeoc > 0)
  a <- d[valida, , drop = FALSE]
  n <- nrow(a)
  w <- a$f_exp
  empleo <- a$totalpeoc * w
  cuota <- if (n) max(empleo) / sum(empleo) else NA_real_
  cuantiles <- if (n) as.numeric(quantile(w, c(0,.25,.5,.75,1))) else rep(NA_real_,5)

  # Politica editorial para cocientes. La cuota se refiere al denominador economico.
  estado <- if (!nrow(d)) "Sin observaciones" else if (!n) "Sin elegibles" else
    if (nivel == "Provincia-sector") "Suprimido: cruce fuera de dominio" else
    if (nivel == "Sector") "Descriptivo sectorial nacional" else
    if (cuota >= 0.5) "Suprimido: empleo concentrado" else "Exploratorio provincial"
  mostrar <- estado %in% c("Descriptivo sectorial nacional", "Exploratorio provincial")
  notas <- c("Precisión de diseño sin estimar",
    if (nivel != "Sector") "Provincia de la empresa fuera de los dominios de diseño",
    if (nrow(d) > n) "Exclusiones por criterios del indicador",
    if (n && max(w) >= sum(w)/2) "Una empresa concentra al menos la mitad del peso elegible",
    if (n && cuota >= 0.5) "Una empresa aporta al menos la mitad del empleo expandido elegible",
    if (any(a$imputada == 1)) "Incluye empresas imputadas")
  data.frame(
    Registros = nrow(d), Expandidas_total = sum(d$f_exp),
    Imputadas_total = sum(d$imputada == 1), Empresas_muestra = n,
    Excluidas = nrow(d)-n, Expandidas_elegibles = sum(w), Imputadas_elegibles = sum(a$imputada == 1),
    Peso_min = cuantiles[1], Peso_p25 = cuantiles[2], Peso_mediana = cuantiles[3],
    Peso_p75 = cuantiles[4], Peso_max = cuantiles[5],
    N_efectivo_pesos = if (n) sum(w)^2 / sum(w^2) else NA_real_,
    Cuota_max_peso = if (n) max(w)/sum(w) else NA_real_,
    Cuota_max_empleo = cuota,
    Horas_por_trabajador = if (mostrar) sum(a$hanuales*w)/sum(empleo) else NA_real_,
    Productividad_USD = if (mostrar) sum(a$valag*w)/sum(empleo) else NA_real_,
    Estado = estado, Advertencia = paste(notas, collapse = ". "), stringsAsFactors = FALSE)
}

diagnostico_celdas <- function(nivel) {
  b <- readRDS("datos/procesados/base_estudio.rds")
  stopifnot(!anyDuplicated(b$id_empresa), all(is.finite(b$f_exp) & b$f_exp > 0),
            all(b$imputada %in% 1:2), all(b$sector %in% sectores_2019),
            all(b$provincia %in% names(provincias_2019)))
  grilla <- expand.grid(
    Provincia = if (nivel == "Sector") NA_character_ else names(provincias_2019),
    Sector = if (nivel == "Provincia") NA_character_ else sectores_2019,
    KEEP.OUT.ATTRS = FALSE, stringsAsFactors = FALSE)
  filas <- lapply(seq_len(nrow(grilla)), function(i) {
    p <- grilla$Provincia[i]
    s <- grilla$Sector[i]
    d <- b[(is.na(p) | b$provincia == p) & (is.na(s) | b$sector == s), , drop = FALSE]
    resumir_celda(d, nivel)
  })
  data.frame(Nivel = nivel, grilla, Nombre_provincia = unname(provincias_2019[grilla$Provincia]),
             do.call(rbind, filas), row.names = NULL)
}
