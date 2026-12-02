# Issue 3 · Reconstrucción desde microdatos

## Reproducción

Desde la raíz, ejecutar `Rscript --vanilla scripts/00_reconstruir.R` con knitr, rmarkdown, ggplot2, tinytex, Quarto y pdfLaTeX. El orquestador copia fuentes a una carpeta vacía, ejecuta 01–09 en procesos independientes, valida los cálculos y renderiza HTML y PDF. Quarto verifica las huellas de los insumos antes de cada render. Tras validar ambos formatos se reemplazan los archivos generados. El [extracto de validación](issue_3_verificacion.txt) conserva las pruebas de la última ejecución correcta. El registro completo se genera localmente en `documentacion/issue_3_ejecucion.txt`.

## Muestras y alcance

El [inventario por estimando](../datos/procesados/muestras_issue_3.csv) documenta inclusión, imputación y discrepancias. Las filas diagnósticas se superponen. El diseño B tiene 3.706 elegibles, incluidas las 29 empresas discrepantes. La comparación mensual/anual reúne 3.677. Los [conteos por celda](../datos/procesados/celdas_issue_2.csv) distinguen cobertura, elegibilidad y supresión.

Las etapas 06–08 reconstruyen Pearson, Spearman, ponderaciones y sensibilidades conjunta y minera. La nube histórica usa el recorte conjunto. Estos resultados se conservan para auditoría. Las brechas provincia-sector siguen retiradas y el modelo empresarial queda sin estimar.

## Incidencias

**Validación final aprobada.** Pasaron 16 pruebas de datos y 13 del libro. La portada calcula el total en un bloque R y su prueba verifica el número en el HTML. Se generaron nueve páginas HTML y un PDF de 49 páginas.

El validador admite números entrecomillados. El estilo APA se distribuye localmente. Ante un paquete de interlineado ausente, el bloqueo del conversor XeLaTeX y la caché inaccesible de LuaLaTeX, el PDF utiliza pdfLaTeX, Latin Modern e interlineado nativo.

## Borrador para el profesor

Profesor, el [orquestador](../scripts/00_reconstruir.R) reconstruye las tablas y figuras desde el CSV. El inventario informa las observaciones exactas por estimación. El texto y las tablas utilizan las mismas salidas. La [auditoría](../scripts/validar_issue_3.R) contrasta los coeficientes con el original y verifica su presentación en el libro. El registro conserva las pruebas y limitaciones.
