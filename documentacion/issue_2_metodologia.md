# Issue 2 · Qué permite publicar ENESEM 2019

**Dictamen técnico.** Los pesos finales reproducen, al redondeo publicado, el número de empresas y el empleo en cada uno de los cinco sectores nacionales. Se conservan sus cocientes como estadísticas descriptivas del estudio. De 24 provincias, 18 tienen cocientes exploratorios y seis se omiten por concentración del empleo. Los 120 cruces provincia-sector se conservan como diagnóstico de cobertura. Se retiran sus cocientes y rankings. El Issue queda técnicamente atendido y pendiente de revisión académica.

### Diseño oficial y evidencia disponible

| Aspecto | Alcance comprobado para 2019 |
|---|---|
| Población y unidad | Empresa mediana A, mediana B o grande de las actividades cubiertas de Ecuador. El DIEE 2018 aportó el marco de 14.072 empresas. Se planificaron 4.217 y el archivo público contiene 3.779 con factor final. El universo actualizado equivale a 14.430 al redondeo oficial. |
| Cobertura | Se excluyen las secciones CIIU A, O, T y U y las divisiones K64, K66, Q88 y S94. El marco también excluye instituciones públicas, empresas reportadas como no ubicadas y determinadas personas naturales sin obligación de llevar contabilidad. |
| Selección | Muestreo probabilístico de empresas con selección independiente por dominio. Las grandes del marco entran con probabilidad uno. Se da seguimiento forzoso a empresas grandes en 2017 que pasaron a medianas B en 2018. Para el componente aleatorio la selección es equiprobable dentro del dominio. |
| Estratificación y alcance | Los dominios son nacionales por actividad y tamaño. La tabla 4 del diseño identifica cada dominio por sección CIIU y categoría de tamaño. Los cinco sectores amplios del estudio agregan actividades y tamaños. La provincia de identificación y su cruce con sector quedan fuera de esa definición. |
| Peso | El factor teórico se basa en la inversa de la probabilidad de selección. El INEC ajusta por cobertura y por cambios de actividad y tamaño entre los DIEE 2018 y 2019. Se usa el peso final publicado, incluso el único inferior a uno. En la base, 3.069 registros tienen peso uno. El peso final por sí solo no permite reconstruir la selección original de cada empresa. |
| Precisión prevista | Para dimensionar la muestra, el documento específico de diseño usa ventas totales de 2018, error relativo objetivo del 10 % y confianza del 90 %. La metodología general, §2.3.10, denomina absoluto a ese error. Ninguna de esas metas estima el error de VA/ocupado ni el de una provincia. |

Fuentes de la ronda: [Diseño muestral, marzo de 2021, pp. 7–18](https://www.ecuadorencifras.gob.ec/documentos/web-inec/Estadisticas_Economicas/Encuesta_Estructural_Empresarial/2019/2019_ENESEM_Metodologia%20de%20dise%C3%B1o%20muestral.pdf), [metodología general, §§2.3, 4.4 y 5.3 y tabla 14](https://www.ecuadorencifras.gob.ec/documentos/web-inec/Estadisticas_Economicas/Encuesta_Estructural_Empresarial/2019/2019_ENESEM_Metodologia.pdf), [nota técnica sobre cobertura e imputación](https://www.ecuadorencifras.gob.ec/documentos/web-inec/Estadisticas_Economicas/Encuesta_Estructural_Empresarial/2019/2019_ENESEM_NotaTecnica.pdf).

**Inventario y varianza.** En el CSV de 1.060 campos y el diccionario local constan `id_empresa` (identificador anonimizado), `f_exp`, `cod_letra`, `cod_sector`, `cod_tamano`, geografía y `imputada`. El campo `k` identifica el total nacional y vale uno en toda la base. El plan aproximado publicado por el INEC usa la empresa como unidad, `Pst` como postestrato y `N_fin` como población finita por postestrato. No se identificaron ambos últimos campos, pesos replicados ni la asignación original completa en el Tomo I. El DIEE actualizado permite cambios de clasificación. Cruzar las categorías públicas y redondear la suma de pesos no valida la correspondencia con el plan, incluidos sus grupos de certeza. Se omiten errores estándar, CV de estimación, pruebas territoriales e intervalos en los tres niveles. El número efectivo de Kish y la concentración del denominador sí pueden verificarse directamente. [Plan de análisis recomendado, pp. 16–18](https://www.ecuadorencifras.gob.ec/documentos/web-inec/Estadisticas_Economicas/Encuesta_Estructural_Empresarial/2019/2019_ENESEM_Metodologia%20de%20dise%C3%B1o%20muestral.pdf#page=17)

### Regla de presentación y resultados

La metodología general, §5.3, protege la confidencialidad y la guía del Tomo I explica la anonimización. En esos documentos y en el diseño de 2019 no se identificó una regla que certifique estos cocientes por reunir diez empresas ni un umbral territorial publicado de CV aplicable a ellos. La siguiente política es propia del proyecto. La concentración es un criterio de interpretación del cociente, independiente de la confidencialidad y de su error muestral. [Guía de la base, §5](https://www.ecuadorencifras.gob.ec/documentos/web-inec/Estadisticas_Economicas/Encuesta_Estructural_Empresarial/2019/2019_ENESEM_GUIA_DE_BDD.pdf)

| Producto | Regla y resultado |
|---|---|
| Control contra publicación oficial | Usar todas las empresas con peso válido. Los conteos expandidos redondeados de comercio, construcción, manufactura, minería y servicios son 7.486, 789, 1.927, 193 y 4.035. Los cinco totales de empleo también concuerdan con la tabla 14. Para los dos indicadores oficiales de productividad se mantienen los filtros positivos y la validación del Issue 1. |
| Descriptivo sectorial principal | Presentar los cinco cocientes nacionales de sumas ponderadas de la muestra analítica. Los descriptivos individuales del capítulo siguen siendo no ponderados. |
| Exploratorio provincial | Mostrar en orden geográfico, con advertencia y conteos. Omitir ambos cocientes si una empresa representa al menos 50 % del empleo expandido elegible: ambas razones dependen del mismo denominador y esa unidad aporta al menos tanto como todas las demás juntas. Cañar tiene 12 elegibles y se omite. Carchi tiene 9 y puede mostrarse como exploración. |
| Cruce o celda vacía | Omitir todos los cocientes provincia-sector y sus brechas, incluso para celdas grandes. Hay 84 cruces con observaciones y 36 vacíos. Para los vacíos, los conteos muestrales y sumas observadas son cero por construcción. La magnitud poblacional es desconocida. |

**Lectura de la [tabla de 149 celdas](../datos/procesados/celdas_issue_2.csv).** Cada nivel vuelve a agrupar las mismas empresas. Sumar niveles duplicaría las observaciones. `Registros`, `Expandidas_total` e `Imputadas_total` corresponden a la cobertura completa (3.779, 14.429,68 y 39). `Empresas_muestra`, `Expandidas_elegibles`, `Imputadas_elegibles` y la distribución de pesos corresponden a la muestra conjunta histórica de los diagnósticos (3.677, 13.800,63 y 38). La elegibilidad exige peso finito positivo, horas anualizadas y empleo positivos y VA finito de cualquier signo. Las 102 exclusiones quedan contadas. El diseño B y su muestra de noviembre conservan la definición del Issue 1.

Los cocientes dividen la suma ponderada de horas anualizadas o VA por la suma ponderada del personal de noviembre en **las mismas empresas**. El CSV conserva precisión numérica y deja en blanco las magnitudes omitidas. Los cinco cuantiles de `f_exp` y las cuotas máximas se refieren a los elegibles. `N_efectivo_pesos = (Σw)² / Σw²` mide la concentración de los pesos. Por ejemplo, los 1.569 elegibles de comercio equivalen a 59,76 bajo esa medida de desigualdad. El error del cociente depende además de la variación conjunta del numerador y el empleo, la selección y los ajustes del diseño.

**Implicación empresarial.** Sector y provincia pueden controlar diferencias observables entre empresas en el diseño B. La provincia es la de la empresa, cuya actividad puede abarcar otros territorios. Una asociación condicional o un efecto fijo provincial no acredita representatividad local. Para trabajos posteriores, definir primero si el estimando describe empresas observadas o la población cubierta. En el segundo caso deberán justificarse los pesos y el cálculo de la incertidumbre por separado.

### Reproducción y archivos locales

Desde la raíz, ejecutar en R con sesiones limpias los scripts 02, 03, 04 y 05 en ese orden y finalmente `Rscript --vanilla scripts/auditar_issue_2.R`. La preparación y auditoría del Issue 1 no son pasos de esta ejecución.

**Pruebas finales: 22 aprobadas y 0 fallidas.** Se verificaron los cinco totales sectoriales de empresas y empleo contra el INEC, se recalcularon los diagnósticos para cada celda desde el CSV original y se ejecutaron los bloques de los tres capítulos con `knitr` y `ggplot2`. Una primera ejecución se interrumpió al imprimir la referencia oficial porque la columna `sector` ocultó el objeto homónimo de R. Se corrigió el armado de esa tabla y terminó la auditoría focalizada. La edición histórica en `_book/` sigue siendo anterior a estos cambios. Los capítulos fuente y sus tablas contienen los resultados vigentes.

| Ubicación | Archivos de esta entrega |
|---|---|
| `scripts/` | `celdas_2019.R`, `02_diagnostico_sectorial.R`, `03_diagnostico_territorial.R`, `04_diagnostico_provincia_sector.R`, `05_brechas_productividad.R`, `auditar_issue_2.R`. |
| `datos/procesados/` | `diagnostico_sectorial_2019.rds`, `diagnostico_territorial_2019.rds`, `diagnostico_provincia_sector_2019.rds`, `brechas_productividad_2019.rds`, `celdas_issue_2.csv`. |
| `capitulos/` | `diagnostico_sectorial.qmd`, `diagnostico_territorial.qmd`, `problemas_potencialidades.qmd`. |
| `documentacion/` | Este informe, `issue_2_metodologia.md`, y el [registro de auditoría](issue_2_auditoria.txt). |

### Borrador para el profesor

Profesor, consideramos técnicamente atendido el Issue 2 y sometemos a su revisión la presentación territorial.

1. **Respaldo documental.** El diseño oficial identifica los dominios nacionales, las unidades de certeza y los insumos para estimar la varianza. Verificamos cuáles están presentes en el Tomo I.
2. **Celdas y advertencias.** La [tabla reproducible](../datos/procesados/celdas_issue_2.csv) distingue cobertura y elegibilidad en las 149 celdas. Incluye empresas observadas y expandidas, imputación, distribución y concentración de pesos.
3. **Regla de presentación.** El informe distingue la reproducción de cifras oficiales, los descriptivos sectoriales, los cocientes provinciales exploratorios y las brechas suprimidas. Documenta por qué diez observaciones no establecen precisión.
4. **Consistencia.** La [auditoría en R](../scripts/auditar_issue_2.R) confronta las celdas con el CSV original y los totales sectoriales con los del INEC. Los capítulos de [sector](../capitulos/diagnostico_sectorial.qmd), [provincia](../capitulos/diagnostico_territorial.qmd) y [cruces](../capitulos/problemas_potencialidades.qmd) consumen las salidas corregidas. La inferencia de diseño queda condicionada a obtener los campos necesarios.
