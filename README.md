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

El procesamiento de los datos se realiza en **R**, mientras que el documento final se genera mediante **Quarto**.

Para ejecutar el proyecto se necesita tener instalados R y Quarto. También se requiere una distribución de LaTeX compatible con pdfLaTeX, KOMA-Script, Latin Modern y español si se desea generar la versión PDF.

Las versiones utilizadas durante las verificaciones están registradas en documentacion/dependencias.tsv.

Los paquetes principales de R pueden instalarse con:

```
install.packages(c(
  "knitr",
  "rmarkdown",
  "ggplot2",
  "tinytex",
  "jsonlite"
))
```

Estas instrucciones instalan las versiones disponibles actualmente. Para reproducir un entorno histórico específico, se deben consultar las versiones documentadas.

### Ejecutar el proyecto completo

Desde una terminal situada en la carpeta principal del repositorio, ejecutar:

```
Rscript --vanilla scripts/00_reconstruir.R
```

Este script parte de la base original y ejecuta los procedimientos de preparación, análisis y validación en el orden establecido.

También verifica los archivos necesarios y genera el libro en HTML y PDF.

Una vez finalizado el proceso, los documentos pueden encontrarse en:

- `_book/index.html`
- `_book/ENESEM-2019.pdf`

### Volver a generar el libro

Si únicamente se modificó el texto y los datos procesados siguen siendo válidos, puede actualizarse el documento utilizando:

```
quarto render . --to html --no-clean
quarto render . --to pdf --no-clean
```

Antes de compilar, el proyecto comprueba que los archivos utilizados correspondan a los resultados generados. Si los datos o los scripts de cálculo han cambiado, debe ejecutarse nuevamente el proceso completo.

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
