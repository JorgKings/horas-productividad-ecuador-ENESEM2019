# Horas de trabajo y desempeño empresarial en Ecuador

Este repositorio contiene nuestro proyecto de investigación sobre la relación entre las horas de trabajo y el desempeño productivo de las empresas ecuatorianas, utilizando los datos de la Encuesta Estructural Empresarial (ENESEM) de 2019, publicada por el Instituto Nacional de Estadística y Censos (INEC).

El estudio tiene un enfoque cuantitativo y transversal, con la empresa como unidad de análisis. Nos interesa conocer cómo se relaciona la intensidad horaria del trabajo con el valor agregado empresarial, considerando también el empleo, el capital y las diferencias entre sectores económicos y provincias.

Actualmente estamos revisando la especificación econométrica del estudio. Los análisis anteriores se conservan como parte del proceso de investigación, pero no representan los resultados definitivos del nuevo enfoque empresarial.

## Datos utilizados

Trabajamos con los microdatos públicos del Tomo I de ENESEM 2019, que incluyen información económica y laboral de las empresas comprendidas en la encuesta.

La base original se encuentra en:

`datos/originales/2019_estructural_empresarial_bdd.csv`

Los datos también pueden consultarse en la página oficial del INEC:

[Encuesta Estructural Empresarial 2019](https://www.ecuadorencifras.gob.ec/encuesta-estructural-empresarial-2019/)

Si se descarga nuevamente la base, debe conservarse el formato original del CSV, incluido su nombre, codificación y separador. Es importante utilizar el archivo correspondiente al Tomo I, ya que el Tomo II y los tabulados publicados son productos diferentes.

## Organización del proyecto

Los archivos están organizados de la siguiente manera:

| Carpeta o archivo   | Contenido                                                                                   |
| ------------------- | ------------------------------------------------------------------------------------------- |
| `datos/originales/` | Base de datos original del INEC.                                                            |
| `datos/procesados/` | Bases y tablas generadas mediante R.                                                        |
| `scripts/`          | Código utilizado para preparar los datos, realizar los análisis y comprobar los resultados. |
| `capitulos/`        | Capítulos de la investigación escritos en Quarto.                                           |
| `index.qmd`         | Página inicial del libro.                                                                   |
| `_quarto.yml`       | Configuración general del documento.                                                        |
| `references.bib`    | Referencias bibliográficas utilizadas en el estudio.                                        |
| `documentacion/`    | Metodología, diccionarios, dependencias y registros de validación.                          |
| `_book/`            | Versión generada del libro en HTML y PDF.                                                   |

Los archivos de `datos/procesados/` y `_book/` se generan localmente. No es necesario descargarlos desde GitHub para reconstruir el proyecto.

## Cómo reproducir los resultados

Instala R y Quarto. En R, instala los paquetes del libro con este comando. Las versiones verificadas figuran en `documentacion/dependencias.tsv`.

```r
install.packages(c("knitr", "rmarkdown", "ggplot2", "tinytex", "jsonlite"))
```

Desde la carpeta que contiene `_quarto.yml`, ejecuta:

```sh
quarto render . --to html
```

Abre `_book/index.html` en tu navegador. En una descarga limpia, el primer renderizado prepara los datos desde el CSV del Tomo I incluido en el repositorio. En los siguientes, Quarto comprueba las huellas de fuentes y productos, reconstruye las etapas afectadas y reutiliza los resultados vigentes. El registro de la última preparación se guarda en `datos/procesados/preparacion_libro.log`.

HTML solo necesita R, sus paquetes y Quarto. Para generar además `_book/ENESEM-2019.pdf`, instala una distribución de LaTeX con pdfLaTeX, KOMA-Script, Latin Modern y soporte de español. Usa este comando para conservar el HTML ya generado:

```sh
quarto render . --to pdf --no-clean
```

Si quieres conservar un PDF previo al actualizar el HTML, usa `quarto render . --to html --no-clean`. Para reproducir ambos formatos desde cero en una carpeta aislada y verificar también las tablas, cifras y figuras del libro, ejecuta `Rscript --vanilla scripts/00_reconstruir.R`.

Las comprobaciones de reproducibilidad del Issue #3 se documentan en `documentacion/issue_3_metodologia.md`. El registro completo de ejecución se conserva localmente y el repositorio incluye un extracto de verificación sin rutas personales.

## Avances de la investigación

El proyecto ha pasado por una revisión metodológica a partir de las observaciones realizadas por nuestro profesor.

Hasta el momento se han trabajado los siguientes aspectos:

| Issue                                                                                                         | Trabajo realizado                                                                                   |
| ------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------- |
| #1. Indicadores                                                                                               | Revisión de las horas trabajadas, el empleo y la construcción de los indicadores de productividad.  |
| #2. Diseño muestral                                                                                           | Revisión de los factores de expansión y de las limitaciones de las comparaciones territoriales.     |
| #3. Reproducibilidad                                                                                          | Reconstrucción de tablas, gráficos y resultados a partir de la base original.                       |
| [#4. Literatura y contribución](https://github.com/JorgKings/horas-productividad-ecuador-ENESEM2019/issues/4) | Revisión de antecedentes científicos y delimitación del aporte de la investigación.                 |
| #5. Organización del repositorio                                                                              | Documentación de la ejecución, dependencias y revisión de los archivos que deben mantenerse en Git. |

Las revisiones técnicas se han realizado localmente. La aceptación definitiva de las observaciones corresponde a la revisión académica.

## Consideraciones metodológicas

Para interpretar los resultados es importante tener presentes algunas características de ENESEM 2019.

Las horas anuales de trabajo se estiman a partir de las horas registradas en noviembre y los meses de operación de cada empresa. Esta metodología es utilizada por el INEC, pero supone que la intensidad del trabajo de noviembre es representativa de los meses considerados. Por ello, distinguimos entre las horas observadas en noviembre y las horas anualizadas.

También es necesario considerar que no todas las empresas tienen información válida para cada indicador. Los criterios de inclusión se documentan según el análisis realizado, sin modificar la base original.

En las comparaciones territoriales utilizamos los factores de expansión disponibles, aunque la información pública no permite estimar adecuadamente la precisión de todas las desagregaciones provinciales. Por esa razón, algunas comparaciones se presentan únicamente con fines descriptivos y exploratorios.

Finalmente, los resultados de las correlaciones realizadas en versiones anteriores del proyecto permanecen identificados como análisis históricos. La nueva investigación busca estudiar asociaciones entre características empresariales, sin interpretar automáticamente estas relaciones como efectos causales.

## Estado actual

Hemos avanzado en la revisión de los indicadores, la preparación de los datos, la reproducibilidad de los resultados y la fundamentación teórica.

La siguiente etapa consiste en definir y estimar el modelo econométrico empresarial, evaluar sus resultados y contrastarlos con los antecedentes científicos revisados.

Este repositorio reúne tanto el trabajo desarrollado como las correcciones realizadas durante el proceso de investigación.
