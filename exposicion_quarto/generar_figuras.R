# Script auxiliar exclusivo de exposicion_quarto/
# Lee datos certificados de ../datos/procesados/ sin modificarlos ni alterar scripts principales.
# Ejecutar desde la raiz del repositorio:
#   Rscript --vanilla exposicion_quarto/generar_figuras.R

library(ggplot2)

raiz <- if (file.exists("datos/procesados/diagnostico_sectorial_2019.rds")) "." else ".."
ruta_proc <- file.path(raiz, "datos/procesados")
ruta_out  <- file.path(raiz, "exposicion_quarto/figuras")
dir.create(ruta_out, recursive = TRUE, showWarnings = FALSE)

num_es <- function(x, dec = 1) {
  formatC(x, format = "f", digits = dec, big.mark = ".", decimal.mark = ",")
}

etiquetas_es <- function(x) {
  format(round(x), big.mark = ".", decimal.mark = ",", scientific = FALSE, trim = TRUE)
}

tema_slide <- theme_minimal(base_size = 13) +
  theme(
    plot.background = element_rect(fill = "#FFFFFF", color = NA),
    panel.background = element_rect(fill = "#FFFFFF", color = NA),
    panel.grid.major.x = element_blank(),
    panel.grid.minor = element_blank(),
    plot.title = element_text(face = "bold", color = "#142838", size = 13.5),
    plot.subtitle = element_text(color = "#475569", size = 10.5),
    axis.title = element_text(color = "#334155", size = 11),
    axis.text = element_text(color = "#1E293B", size = 10.5)
  )

# 1. Diagnostico sectorial (Objetivo 1) -------------------------------------
sec <- readRDS(file.path(ruta_proc, "diagnostico_sectorial_2019.rds"))
sec$Sector <- factor(sec$Sector, levels = c("Comercio", "Construcción", "Manufactura", "Minería", "Servicios"))

p_horas <- ggplot(sec, aes(x = Sector, y = Horas_por_trabajador)) +
  geom_col(width = 0.62, fill = "#176B87") +
  geom_text(aes(label = num_es(Horas_por_trabajador, 1)), vjust = -0.45, size = 3.8, fontface = "bold", color = "#142838") +
  scale_y_continuous(labels = etiquetas_es, expand = expansion(mult = c(0, 0.16))) +
  labs(
    title = "A. Horas anualizadas por ocupado",
    subtitle = "Cociente ponderado (n = 3.677 empresas elegibles)",
    x = NULL, y = "Horas / ocupado"
  ) +
  tema_slide

p_prod <- ggplot(sec, aes(x = Sector, y = Productividad_USD, fill = Sector == "Minería")) +
  geom_col(width = 0.62, show.legend = FALSE) +
  scale_fill_manual(values = c("FALSE" = "#176B87", "TRUE" = "#C88A2E")) +
  geom_text(aes(label = paste0("$", num_es(Productividad_USD, 0))), vjust = -0.45, size = 3.8, fontface = "bold", color = "#142838") +
  scale_y_continuous(labels = etiquetas_es, expand = expansion(mult = c(0, 0.16))) +
  labs(
    title = "B. Valor agregado anual por ocupado",
    subtitle = "Minería multiplica 6,5x a Servicios pese a +4,9% en horas",
    x = NULL, y = "USD / ocupado"
  ) +
  tema_slide

ggsave(file.path(ruta_out, "fig_sector_horas.png"), p_horas, width = 5.6, height = 4.1, dpi = 300, bg = "#FFFFFF")
ggsave(file.path(ruta_out, "fig_sector_productividad.png"), p_prod, width = 5.6, height = 4.1, dpi = 300, bg = "#FFFFFF")

# 2. Diagnostico territorial y celdas (Objetivo 1) --------------------------
terr <- readRDS(file.path(ruta_proc, "diagnostico_territorial_2019.rds"))
terr_vis <- subset(terr, Estado == "Exploratorio provincial")
terr_vis$Nombre_corta <- ifelse(terr_vis$Nombre_provincia == "Santo Domingo de los Tsáchilas",
                                "Santo Domingo", terr_vis$Nombre_provincia)
terr_vis$Nombre_corta <- reorder(terr_vis$Nombre_corta, terr_vis$Productividad_USD)

p_terr <- ggplot(terr_vis, aes(x = Nombre_corta, y = Productividad_USD)) +
  geom_col(width = 0.68, fill = "#176B87") +
  geom_text(aes(label = paste0("$", num_es(Productividad_USD, 0))), hjust = -0.1, size = 3.2, color = "#142838") +
  coord_flip() +
  scale_y_continuous(labels = etiquetas_es, expand = expansion(mult = c(0, 0.22))) +
  labs(
    title = "VA/ocupado en 18 provincias exploratorias",
    subtitle = "6 provincias omitidas por concentración (>= 50 %); sin rankings ni EE",
    x = NULL, y = "VA anual por ocupado de noviembre (USD)"
  ) +
  tema_slide +
  theme(
    plot.title.position = "plot",
    panel.grid.major.x = element_line(color = "#E2E8F0"),
    panel.grid.major.y = element_blank()
  )

ggsave(file.path(ruta_out, "fig_territorial_exploratorio.png"), p_terr, width = 7.0, height = 4.6, dpi = 300, bg = "#FFFFFF")

# 3. Grafico conceptual ilustrativo: MCO lineal vs Splines ------------------
set.seed(2019)
x_grid <- seq(1600, 3400, length.out = 200)
# Curva conceptual ilustrativa (no corresponde a datos reales de ENESEM)
y_spline <- 18000 + 36 * (x_grid - 1600) - 0.017 * (x_grid - 1600)^2
y_mco <- 19500 + 8.5 * (x_grid - 1600)
df_conc <- data.frame(
  horas = rep(x_grid, 2),
  va = c(y_mco, y_spline),
  Modelo = factor(rep(c("MCO lineal (pendiente constante)", "Especificación flexible con splines"), each = length(x_grid)),
                  levels = c("MCO lineal (pendiente constante)", "Especificación flexible con splines"))
)

p_conc <- ggplot(df_conc, aes(x = horas, y = va, color = Modelo, linetype = Modelo)) +
  geom_line(linewidth = 1.45) +
  scale_color_manual(values = c("#142838", "#C88A2E")) +
  scale_linetype_manual(values = c("dashed", "solid")) +
  annotate("text", x = 1970, y = 37200, label = "Posible ganancia inicial\npor uso de capacidad", size = 3.5, color = "#142838") +
  annotate("text", x = 3080, y = 23200, label = "Posible atenuación\npor fatiga o congestión", size = 3.5, color = "#9A6415") +
  annotate("label", x = 2500, y = 41500,
           label = "ESQUEMA ILUSTRATIVO CONCEPTUAL — NO SON DATOS NI RESULTADOS DE ENESEM 2019",
           size = 3.2, fontface = "bold", fill = "#FEF3C7", color = "#92400E") +
  scale_y_continuous(labels = etiquetas_es, limits = c(15000, 44000)) +
  scale_x_continuous(labels = etiquetas_es) +
  labs(
    title = "Propuesta metodológica: MCO lineal frente a splines no lineales",
    subtitle = "Contraste empírico por investigar en la etapa econométrica; signo y curvatura no presupuestos",
    x = "Intensidad horaria anualizada conceptual (horas / ocupado)",
    y = "Valor agregado condicional conceptual (USD)",
    color = NULL, linetype = NULL
  ) +
  tema_slide +
  theme(legend.position = "bottom", legend.text = element_text(size = 11))

ggsave(file.path(ruta_out, "fig_innovacion_splines.png"), p_conc, width = 8.4, height = 4.4, dpi = 300, bg = "#FFFFFF")
cat("Figuras generadas en:", ruta_out, "\n")
