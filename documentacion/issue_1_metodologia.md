# Issue 1 · Medición del trabajo y del valor agregado empresarial

**Estado interno del Issue 1: técnicamente atendido, pendiente de revisión académica.** Se acepta la auditoría. El uso de `hanuales` es legítimo cuando se documenta la construcción del INEC, se explicita el supuesto de horas mensuales constantes durante los meses de operación y se justifica su relación con la pregunta económica. La ficha oficial respalda la medición. La elección del regresor exige además justificar qué margen de trabajo representa y considerar simultaneidad y error de medición.

## Evidencia para la decisión

La [ficha 9 del INEC](inec_ficha_9_2019.pdf), apartado «Limitaciones técnicas», establece que las horas de noviembre se multiplican por los meses que operó la empresa. El formulario pregunta por esos meses en la sección C. En las 1.060 variables publicadas del Tomo I no encontramos ese campo ni doce plantillas mensuales o un promedio anual de ocupados. El formulario 5.1 mide personas en noviembre, el 5.3 las redistribuye por provincia y el capítulo de establecimientos también las refiere a noviembre. Los sueldos anuales son flujos monetarios. Reconstruir empleo con ellos exigiría conocer salarios y composición a lo largo del año. [Formulario 2019](https://www.ecuadorencifras.gob.ec/documentos/web-inec/Estadisticas_Economicas/Encuesta_Estructural_Empresarial/2019/2019_ENESEM_Formulario.pdf)

| Comprobación por empresa | Resultado en los microdatos |
|---|---:|
| Horas anuales iguales a 12 × noviembre | 3.727 de 3.779 (98,62 %), incluidas 73 con ambas cifras en cero |
| Horas de noviembre positivas y multiplicador implícito 12 | 3.654 |
| Multiplicador positivo inferior a 12 | 23, con valores enteros entre 1 y 10 |
| Noviembre positivo y horas anuales en cero | 29 |
| Pares faltantes o no finitos | 0 |
| Empresas imputadas | 39. De ellas, 3 difieren de 12 × noviembre |

Los 23 multiplicadores son compatibles con actividad parcial. Los meses independientes no están disponibles para validarlos empresa por empresa. El cociente 0/0 tampoco informa duración. En las otras 29 empresas, un multiplicador cero resulta incompatible con trabajar en noviembre bajo la regla documentada. La causa administrativa queda indeterminada. Las 29 filas conservan sus valores originales y aportan al VA por ocupado y al diseño B mensual. Quedan fuera de VA/hora por denominador cero y de la sensibilidad con intensidad anualizada por la regla de horas anuales positivas. La marca de imputación no permite atribuirle estas anomalías. [Registro reproducible, incluidas las excepciones por identificador](issue_1_auditoria.txt)

La suma de horas normales y extraordinarias, la suma del empleo de nueve grupos y la diferencia entre producción y consumo intermedio reproducen sus totales en las 3.779 empresas. Hay 102 ceros en horas anuales, 73 en horas mensuales y 72 en empleo. El VA registra 141 negativos y un cero. En la muestra microeconómica se conserva el signo. Una empresa alcanza 365,21 horas por ocupado en noviembre, por encima del referente de revisión de 360 del manual. Se conserva señalada. Los percentiles, extremos y muestras por imputación constan en el registro. [Manual, capítulo 5](https://www.ecuadorencifras.gob.ec/documentos/web-inec/Estadisticas_Economicas/Encuesta_Estructural_Empresarial/2019/2019_ENESEM_Manual_Entrevistador_Critica.pdf#page=128)

**Reproducción externa.** Con los filtros positivos y el cociente de totales ponderados del cuadro 8 nacional, R obtiene **33.718,61 USD por ocupado** (3.570 empresas) y **12,83144 USD por hora** (3.544). Coinciden con 33.719 y 12,83 publicados. Con todos los registros se reproducen al redondeo 14.430 empresas, 996.894 ocupados y 31.484 millones de USD de VA. El peso final es positivo en todas las filas. Se conserva un peso de 0,9447. Estos contrastes son nacionales. [Sintaxis oficial, Tomo I, Agregados y Tabulados Nacional](https://www.ecuadorencifras.gob.ec/documentos/web-inec/Estadisticas_Economicas/Encuesta_Estructural_Empresarial/2019/2019_ENESEM_Sintaxis.zip) · [Boletín](https://www.ecuadorencifras.gob.ec/documentos/web-inec/Estadisticas_Economicas/Encuesta_Estructural_Empresarial/2019/2019_ENESEM_Boletin.pdf) · [Resultados, indicadores 3.3–3.4](https://www.ecuadorencifras.gob.ec/documentos/web-inec/Estadisticas_Economicas/Encuesta_Estructural_Empresarial/2019/2019_ENESEM_Principales_Resultados.pdf)

## Pregunta principal y alternativas

**Pregunta propuesta.** Entre las empresas medianas y grandes cubiertas por ENESEM, ¿cómo varía el valor agregado anual con las horas por ocupado registradas en noviembre, a empleo, capital inicial, sector y provincia comparables? La elección responde a la unidad empresarial, los períodos observables y las relaciones contables. No se estimaron regresiones ni se utilizaron valores *p* para elegirla.

| Diseño | Uso y fundamento | Límite decisivo |
|---|---|---|
| A. VA por ocupado frente a horas por ocupado | Descripción histórica de productividad aparente e intensidad. VA/ocupado y VA/hora tienen fórmulas oficiales. Horas anualizadas/ocupado es una derivación del estudio. | Ambos cocientes de A comparten el empleo. Un error en plantilla mueve ambas variables. La medida anualizada también incorpora los meses operados. |
| **B. VA anual en niveles frente a empleo, intensidad de noviembre y controles** | **Propuesta principal provisional.** Horas y plantilla corresponden al mismo mes. Su cociente mide el margen intensivo por ocupado. El cociente anualizado incorpora además la duración de operación, incluso con idéntica intensidad mensual. El VA en niveles conserva ceros y valores negativos. | La demanda y la tecnología pueden determinar simultáneamente insumos y VA. Noviembre puede ser atípico. La asociación tiene alcance descriptivo. |
| C. VA anual frente a empleo y capital inicial, con sector y provincia | Alternativa si la pregunta exige explicar desempeño sin suponer que noviembre caracteriza la intensidad del resto del año. En ese caso, describir intensidad mensual por separado. | Permite estudiar escala e insumos, pero no identificar la contribución del margen horario. El empleo sigue referido a noviembre. |

B se plantea como una **aproximación aditiva en niveles**: VA anual como función de empleo, horas mensuales por ocupado, capital inicial, efectos de sector y provincia. No impone elasticidades Cobb–Douglas. La población analítica inicial son las empresas observadas con empleo y horas mensuales positivos, VA finito y controles completos. De 3.779 quedan 3.706 tras separar 72 sin empleo y una más sin horas. Incluye 39 imputadas, 137 con VA no positivo y 77 con capital inicial seleccionado igual a cero. El cuadro de elegibilidad distingue una especificación en logaritmos, que cambiaría la muestra. El uso de pesos en una estimación futura dependerá de si se describe la muestra empresarial o se quiere representar el universo de la encuesta.

### Matriz de fundamentos y controles candidatos

| Código ENESEM | Medición, período y papel | Fundamento económico y referencia | Limitación o decisión |
|---|---|---|---|
| `valag` | VA nominal anual en USD. Dependiente B y C | Producción neta de consumos intermedios, asociada al uso de trabajo y capital. OCDE, 2001, §§2–3. | Dispersión extrema, precios y mezcla de productos. VA contable negativo es admisible. |
| `totalpeoc = v5090` | Personas de noviembre. Control de escala de trabajo en B y C | Margen extensivo del insumo trabajo. Formulario 5.1 y OCDE, §4. | Tiempo parcial, estacionalidad, composición y simultaneidad con demanda. |
| `v5174 / totalpeoc` | Horas normales más extras por ocupado de noviembre. Explicativa B | Margen intensivo por persona, condicionado a plantilla. Formulario 5.2 y OCDE, §4. | Promedio empresarial. El error del conteo de personas también entra en el control de empleo. |
| `hanuales`, `valag / hanuales`, `valag / totalpeoc` | Horas estimadas y productividad aparente anual. Descriptivos | Medición institucional del producto por unidad de trabajo. Fichas INEC 8–9, OCDE, §§2 y 4. | Estabilidad del mes. Para el agregado publicado aplican filtros positivos y pesos. Evitar incluir productividad horaria junto a cocientes algebraicamente relacionados. |
| `v4011, v4037, v4061, v4075, v4089, v4103` | Suma en USD históricos al **1 de enero** de edificios, maquinaria e instalaciones, mobiliario y equipo de oficina, computación, vehículos y equipo caminero. Control B y C | Bienes duraderos que posibilitan producir con una plantilla dada. El stock de apertura precede al flujo anual. OCDE, §5, y formulario, capítulo 4. | Aproximación parcial: omite terrenos, obras en curso, maquinaria en montaje, biológicos, otros tangibles y activos arrendados fuera del balance. El costo contable no mide utilización, calidad o servicios efectivos. |
| `v4145`, `sal31dic`, `fbkf_1` | Stock total inicial, costo histórico de cierre y formación bruta de capital fijo del año | El stock inicial amplio sirve de sensibilidad a la cobertura de activos. OCDE, manual de capital. | Usar `v4145` en lugar de la suma parcial para ese contraste. El saldo final incorpora operaciones de 2019 y la inversión es un flujo. |
| `des_tamano` | Categoría de tamaño, clasificación empresarial de la ronda. Descriptivo | Escala y heterogeneidad. Metodología INEC, p. 18, prioridad a ventas y luego a empleo. | La plantilla ya está en B, y las ventas se relacionan con VA. Excluir como control simultáneo. |
| `des_sector` | Sector de actividad de la empresa en 2019. Control categórico | Técnicas, precios y composición de insumos difieren por actividad. INEC, CIIU y OCDE, §3. | Cinco agrupaciones amplias. No agregar simultáneamente todas sus categorías y las de una CIIU anidada. |
| `provincia` | Provincia de identificación de la empresa, 2019. Control categórico | Localización y acceso a mercados, proveedores y trabajo. Duranton y Puga, 2004. | Una sede puede abarcar establecimientos en varias provincias. El coeficiente no identifica un efecto de aglomeración ni representatividad provincial. |

El estudio excluye producción y consumo intermedio como controles de su diferencia contable, así como horas totales junto a empleo e intensidad como si fueran tres insumos independientes. Para el capital no se interpreta cero contable como ausencia de acceso a equipos. [OCDE, medición de productividad](https://doi.org/10.1787/9789264194519-en) · [OCDE, medición de capital](https://doi.org/10.1787/9789264193260-en) · [Duranton y Puga, economías de aglomeración](https://www.nber.org/papers/w9931)

## Sensibilidad y riesgos estadísticos

**Sensibilidad propuesta para B, pendiente de revisión académica.** Comparar `v5174 / totalpeoc` con `hanuales / (12 × totalpeoc)` en las mismas 3.677 empresas elegibles para B con horas anuales positivas, manteniendo VA, controles y ponderación idénticos. Dividir por 12 expresa la intensidad anualizada en horas por ocupado y mes calendario equivalente. Para empresas con operación parcial incorpora los meses inactivos. Los contrastes de correlación de la tabla siguiente corresponden al diseño A.

| Contraste | Resultado | Lectura |
|---|---|---|
| A, mismas 3.677 empresas y VA/ocupado | Pearson −0,04772 con horas anualizadas y −0,04898 con noviembre. Spearman −0,00750 y −0,00978, respectivamente. | Aísla el cambio de medida del cambio de muestra. Con noviembre en las 3.706 elegibles de B, Pearson es −0,04816. Son correlaciones descriptivas sin pesos. |
| A, composición y extremos | Pearson anual −0,04848 sin imputadas (3.639), −0,01296 en las coincidencias positivas con 12 meses implícitos (3.654) y −0,05596 en el intervalo conjunto p1–p99 de intensidad y VA/ocupado (3.534). | Cambiar la muestra altera la magnitud. Se informan escenarios sin recortar los microdatos. |
| VA/hora nacional | 12,83144 con horas publicadas. Imponer 12 meses produce 12,82096 en las mismas 3.544 empresas y 12,84565 al admitir las 3.569 elegibles bajo ese supuesto. | Distingue el efecto del denominador del cambio de elegibilidad. La regla constante de doce meses es contrafactual. |
| Dependencia algebraica | Con valores positivos, la covarianza entre log(H/E) y log(VA/E) es −0,01627 en 3.544 empresas. La contribución algebraica de la varianza de log(E) es +1,97483 y los demás términos la compensan. | La covarianza observada incluye términos de escala, sin identificar el efecto de un divisor común por separado. Además, VA/E = (H/E) × (VA/H). |
| Colinealidad B | Matriz estandarizada de regresores y categorías de referencia: rango 30 de 30 y número de condición 4,47. Correlación empleo–intensidad 0,057. | La matriz tiene rango completo en esta muestra. Esto deja abiertos el error de medición y la simultaneidad. |

Un error del 10 % en la plantilla representativa anual no puede estimarse con el Tomo I. Como sensibilidad algebraica, si la plantilla media fuese 1,10 veces la de noviembre, ambos cocientes por persona se reducirían en 9,09 % respecto del valor publicado por persona de noviembre. Una desviación heterogénea entre empresas puede alterar rangos y correlaciones.

## Reproducción y trazabilidad

Desde la raíz del repositorio, con R en una sesión limpia:

```sh
Rscript --vanilla scripts/01_preparar_base.R
Rscript --vanilla scripts/auditar_issue_1.R
```

La auditoría relee el CSV y verifica la base guardada. Usa R base para los controles económicos y `knitr` para ejecutar la tabla del capítulo. Registra huellas de los insumos y del código, conteos sin ponderar, cuantiles, excepciones por identificador, filtros, escenarios, identidades y pruebas en [issue_1_auditoria.txt](issue_1_auditoria.txt). El diccionario aporta las etiquetas y el perfil de metadatos identifica la edición. La ficha 9 se conserva tal como se distribuye en el paquete «Resultados», sección 71 del catálogo ANDA. [Materiales oficiales](https://anda.inec.gob.ec/anda5/index.php/catalog/875/related-materials)

**Pruebas finales: 30 aprobadas, 0 fallidas y 0 pendientes de esta etapa.** En la primera corrida, el lector omitió ocho etiquetas con espacios codificados en el XML del diccionario. Se corrigió la lectura del espacio ODS y se verificó la correspondencia de los 1.060 códigos con el CSV. La causa de las 29 anomalías de origen no es identificable con el archivo público y queda documentada como limitación. La estimación econométrica y la regeneración del libro completo quedan fuera de esta etapa.

| Archivos o resultados locales | Acción y vigencia |
|---|---|
| `scripts/01_preparar_base.R`, `scripts/auditar_issue_1.R`, `datos/procesados/base_estudio.rds` | Preparación, auditoría independiente y base regenerada con todos los originales utilizados, incluidos los códigos de noviembre, imputación y capital. Se mantienen los nombres históricos para los scripts 02–09. |
| `capitulos/datos_variables.qmd`, `capitulos/introduccion.qmd`, `index.qmd` | Definiciones oficiales, pregunta propuesta, muestra y aviso sobre el resumen y las conclusiones anteriores. |
| `capitulos/diagnostico_sectorial.qmd`, `capitulos/diagnostico_territorial.qmd`, `capitulos/problemas_potencialidades.qmd`, `capitulos/evidencia_correlacional.qmd` | Señalización de resultados históricos. Interpretación corregida de las horas en el diagnóstico sectorial. |
| `documentacion/issue_1_metodologia.md`, `documentacion/issue_1_auditoria.txt`, `documentacion/inec_ficha_9_2019.pdf` | Informe y borrador al profesor, registro de pruebas y fuente primaria. |
| `datos/procesados/`: `diagnostico_sectorial_2019.rds`, `diagnostico_territorial_2019.rds`, `diagnostico_provincia_sector_2019.rds`, `brechas_productividad_2019.rds` | Cachés históricos. Recalcular si se sustituye intensidad anual por mensual o se cambia la muestra. La fórmula descriptiva de VA/ocupado se conserva. |
| `datos/procesados/`: `correlacion_general_2019.rds`, `correlacion_sectorial_2019.rds`, `correlacion_sectorial_ponderada_2019.rds`, `correlacion_sensibilidad_2019.rds`, `resumen_tratamiento_2019.rds` | Las correlaciones pertenecen a A. Reconstruir las salidas afectadas después de la decisión académica. La tabla vigente de muestras se calcula desde la nueva base. |
| `_book/` | Edición renderizada anterior. La regeneración completa queda para la etapa de resultados. |

## Borrador para el profesor · Sin publicar

Profesor, registramos el Issue 1 como **técnicamente atendido y pendiente de su revisión académica**. La auditoría aceptada reúne 30 pruebas aprobadas y 0 fallidas.

| Criterio del Issue 1 | Evidencia y decisión |
|---|---|
| 1. Definiciones oficiales | Noviembre aporta las horas y la plantilla. El INEC anualiza las horas por los meses de operación bajo el supuesto de constancia mensual. [Ficha 9](inec_ficha_9_2019.pdf) · [Definiciones y períodos](../capitulos/datos_variables.qmd) |
| 2. Alternativa de empleo anual | El diccionario y el formulario delimitan el empleo a noviembre. Entre los 1.060 códigos del Tomo I no encontramos una plantilla media anual ni una serie mensual para calcularla. [Inventario auditado](issue_1_auditoria.txt) |
| 3. Justificación metodológica | La construcción oficial permite utilizar las horas anualizadas. Para B proponemos provisionalmente intensidad de noviembre porque compara horas y plantilla del mismo mes y separa intensidad de duración de operación. [Alternativas y controles](#pregunta-principal-y-alternativas) |
| 4. Sensibilidad | R contrastó las medidas de tiempo en la misma muestra de 3.677 empresas para A. Proponemos comparar ambas en esa misma muestra y con idénticos controles para B. [Resultados y pruebas](issue_1_auditoria.txt) · [Código de auditoría](../scripts/auditar_issue_1.R) |
| 5. Interpretación del manuscrito | La pregunta revisada tiene alcance asociativo. Los capítulos distinguen los resultados históricos de la propuesta pendiente de estimación. [Introducción](../capitulos/introduccion.qmd) · [Resumen histórico](../index.qmd) |
