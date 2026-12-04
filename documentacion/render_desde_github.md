# Renderizado desde una descarga limpia

**Estado.** Aprobado localmente para HTML y PDF.

**Trabajo realizado.** El paso previo exigía un certificado generado por el orquestador. Ahora compara las huellas MD5 del CSV, los scripts y los 13 productos contra un inventario cerrado. Si falta el certificado o su estructura es inválida, ejecuta las nueve etapas en sesiones limpias de R. Ante cambios identificables recalcula las etapas afectadas y sus dependientes. Valida los datos antes de publicar el certificado. Tanto Quarto como el orquestador utilizan la misma preparación, que solo ejecuta R.

**Pruebas.** Se cotejaron las rutas y los identificadores de los 50 archivos de GitHub con la revisión local `3396e8aa16501ddd58f16370211d84b40b56d96e`. El CSV del Tomo I, los capítulos y los recursos del libro estaban disponibles. Se extrajo esa revisión con `git archive` y se aplicaron exclusivamente los cambios de renderizado. La copia empezó sin procesados, libro, cachés ni sesiones.

| Comprobación | Resultado |
| --- | --- |
| `quarto render . --to html` con pdfLaTeX fuera de PATH | Nueve páginas. 16 pruebas de datos aprobadas. |
| `quarto render . --to pdf --no-clean` | PDF generado. 13 pruebas del libro aprobadas. |
| Reutilización entre formatos | Los 13 productos y el certificado conservaron tamaños y fechas. |
| Pruebas dirigidas en otra copia | Ocho aprobadas. Se comprobaron la reparación selectiva, las huellas, el inventario incompleto y el bloqueo por fuente ausente. |

**Archivos modificados.** `README.md`, `_quarto.yml` y, en `scripts/`, `00_reconstruir.R`, `preparar_insumos_libro.R`, `verificar_insumos_libro.R`, `validar_issue_3.R` y `validar_issue_5.R`. Los registros completos están en `documentacion/local/render_desde_github/`.

**Problemas pendientes.** La versión publicada todavía utiliza el flujo anterior.

**Próxima acción recomendada.** Revisar el cambio local antes de autorizar su incorporación a GitHub.
