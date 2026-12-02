# Issue 5 · Inventario y limpieza

**Documentación local aprobada.** En `5b72dc1` hay 180 archivos rastreados. Se proponen 139 bajas y se conservan 41 entradas.

| Clase | Rastreados iniciales | Decisión |
|---|---:|---|
| Fuentes, capítulos y configuración | 30 | Conservar, incluidos el proyecto R y los recursos gráficos. |
| Microdatos originales | 1 | Conservar CSV público del Tomo I. |
| Documentación y bibliografía | 10 | Conservar diccionarios, fuentes y evidencias revisadas. |
| Resultados regenerables | 41 | Retirar 31 archivos de `_book/` y 10 de `datos/procesados/`. |
| Sesiones y temporales | 97 | Retirar 60 entradas de RStudio, 34 de Quarto, dos sesiones y un volcado SCSS. |
| Registro local de ejecución | 1 | Retirar el registro bruto del Issue 3 por sus rutas de máquina. Conservar el [extracto público](issue_3_verificacion.txt). |

La consulta previa devolvió `has_pages=false`, sin rama `gh-pages` ni workflow de despliegue. El libro permanece en disco. [Metadatos](https://api.github.com/repos/JorgKings/horas-productividad-ecuador-ENESEM2019)

Inventarios locales: `documentacion/local/issue_5_inventario.csv` (rutas, decisión y huellas) e `issue_5_excluidos.txt` (ignorados sin seguimiento). Las instrucciones privadas quedan excluidas localmente. Se conserva el historial.

## Operaciones sujetas a aprobación

Selección propuesta:

- `.gitignore`, `README.md`
- `documentacion/dependencias.tsv`, `documentacion/issue_3_verificacion.txt`
- `documentacion/issue_3_metodologia.md` (cambio del enlace al registro)
- `documentacion/issue_5_metodologia.md`, `documentacion/issue_5_validacion.txt`
- `scripts/validar_issue_5.R`
- Las 139 bajas de seguimiento detalladas en el inventario privado.

Preparar los ocho archivos o cambios indicados (`git add`), aplicar las bajas conservando las copias locales (`git rm --cached`), crear un commit y hacer push requieren autorización. Los cambios académicos previos quedan separados.

## Borrador para el profesor

Profesor, el README documenta dependencias y reconstrucción. Pasaron las [15 verificaciones](issue_5_validacion.txt), incluidas las de integridad y privacidad. El índice permanece intacto. Las bajas quedan a su consideración.
