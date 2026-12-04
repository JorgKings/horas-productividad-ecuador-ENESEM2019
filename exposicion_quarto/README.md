# Presentación académica en Quarto RevealJS

Esta carpeta es independiente del Quarto Book principal y contiene la exposición de avances del proyecto ENESEM 2019 para la asignatura **Planificación Territorial** (Universidad Nacional de Loja).

## Contenido

- `_quarto.yml`: configuración panorámica 16:9 (`1280x720`, `embed-resources: true`).
- `estilo_unl.scss`: tema institucional de presentación.
- `presentacion.qmd`: diapositivas editables con notas del expositor (`::: {.notes}`).
- `generar_figuras.R`: script auxiliar exclusivo para regenerar los gráficos a partir de `../datos/procesados/`.
- `assets/unl_logo_header.png`: logotipo oficial obtenido del portal institucional de la Universidad Nacional de Loja (`unl.edu.ec`).
- `figuras/`: gráficos en PNG generados desde los resultados certificados (y un esquema conceptual ilustrativo claramente rotulado).

## Requisitos previos al trasladar a otra computadora

1. Contar con **Quarto** y **R** (con `ggplot2` solo si deseas regenerar `figuras/`).
2. Si deseas regenerar los gráficos desde los datos procesados, primero asegúrate de tener `datos/procesados/` en la raíz del proyecto (ejecutando `Rscript --vanilla scripts/preparar_insumos_libro.R` desde la raíz) y luego corre:

```sh
Rscript --vanilla exposicion_quarto/generar_figuras.R
```

## Comando de renderizado

Desde la raíz del repositorio:

```sh
quarto render exposicion_quarto/presentacion.qmd
```

O entrando a `exposicion_quarto/`:

```sh
quarto render presentacion.qmd
```

El archivo autocontenido generado queda en `exposicion_quarto/presentacion.html`. Durante la exposición, presiona la tecla **`S`** en el navegador para abrir la vista del presentador con las notas orales.
