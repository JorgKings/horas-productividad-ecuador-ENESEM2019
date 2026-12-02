# Horas de trabajo y desempeño empresarial en Ecuador

Investigación transversal con empresas medianas y grandes de las actividades cubiertas por la Encuesta Estructural Empresarial (ENESEM) 2019. La pregunta es cómo varía el valor agregado anual entre empresas con distinta intensidad horaria de noviembre, a empleo, capital inicial, sector y provincia comparables. La especificación empresarial está pendiente de revisión académica.

## Datos y estructura

| Ruta | Contenido |
|---|---|
| `datos/originales/2019_estructural_empresarial_bdd.csv` | Microdatos públicos del Tomo I, incluidos como entrada. Cada fila corresponde a una empresa. |
| `scripts/` | Preparación, diagnósticos, reconstrucción de correlaciones históricas y validadores. |
| `index.qmd`, `capitulos/`, `_quarto.yml` | Fuentes y configuración del libro. `references.bib`, `custom.scss` y `documentacion/apa.csl` definen bibliografía y presentación. |
| `documentacion/` | Diccionario, metadatos, ficha del INEC, dependencias y evidencia metodológica. |
| `datos/procesados/`, `_book/` | Productos locales generados por el orquestador, incluidos tablas de muestras y celdas, HTML y PDF. |

Una copia que incluya el CSV puede reconstruirse sin descargar otros microdatos. Si falta, obtener la **base de datos del Tomo I** en la página pública del INEC, extraer el CSV y conservar su nombre, codificación y separador original. El Tomo II y los tabulados son productos distintos. [ENESEM 2019, información estadística](https://www.ecuadorencifras.gob.ec/encuesta-estructural-empresarial-2019/)

## Entorno y reconstrucción

El [manifiesto de dependencias](documentacion/dependencias.tsv) registra las versiones verificadas de R, paquetes, Quarto, Pandoc y pdfLaTeX. Instalar R y Quarto, y una distribución LaTeX con pdfLaTeX, KOMA-Script, Latin Modern y soporte para español. El paquete R `tinytex` y la distribución TeX son componentes distintos. Para instalar los paquetes directos desde R:

```r
install.packages(c("knitr", "rmarkdown", "ggplot2", "tinytex", "jsonlite"))
```

La instalación ordinaria usa las versiones disponibles en el repositorio de paquetes. Para contrastar un resultado histórico, consultar las versiones del manifiesto. Desde una terminal en la raíz del proyecto, con `Rscript`, `quarto` y `pdflatex` en el PATH, ejecutar:

```sh
Rscript --vanilla scripts/00_reconstruir.R
```

El comando parte del CSV en un directorio vacío, ejecuta las etapas 01–09, comprueba los productos y compila el libro en ambos formatos. Abrir `_book/index.html` o `_book/ENESEM-2019.pdf`. El registro completo permanece en `documentacion/issue_3_ejecucion.txt`. Las tablas enlazadas por los informes se crean en `datos/procesados/`.

Si solo cambió el manuscrito y ya existen productos certificados, se puede recompilar el libro desde la misma raíz:

```sh
quarto render . --to html --no-clean
quarto render . --to pdf --no-clean
```

El control previo verifica las huellas del CSV, los scripts de cálculo y los productos. Si difieren o falta el inventario, ejecutar el orquestador.

## Alcance y estado

| Issue | Estado |
|---|---|
| [1 · Indicadores](documentacion/issue_1_metodologia.md) | Técnicamente atendido. Pendiente de revisión académica. |
| [2 · Diseño muestral](documentacion/issue_2_metodologia.md) | Técnicamente atendido. Pendiente de revisión académica. |
| [3 · Reproducción](documentacion/issue_3_metodologia.md) | Técnicamente atendido. Pendiente de revisión académica. |
| [4 · Literatura y contribución](https://github.com/JorgKings/horas-productividad-ecuador-ENESEM2019/issues/4) | Técnicamente atendido. Pendiente de revisión académica. |
| [5 · Organización del repositorio](documentacion/issue_5_metodologia.md) | Inventario, documentación y validación locales completados. Las bajas de seguimiento están propuestas y requieren aprobación. |

Las horas anuales se estiman a partir de noviembre y los meses de operación. Su uso requiere que el mes represente la actividad del período. La elegibilidad cambia según el indicador. Los pesos finales describen la muestra expandida, pero faltan elementos para cuantificar la precisión de los cocientes territoriales. Las correlaciones históricas comparten un denominador de empleo. La evidencia transversal permite estudiar asociaciones empresariales y deja abierta su dirección causal.
