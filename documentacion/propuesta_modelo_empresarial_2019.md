# Modelo empresarial ENESEM 2019 · Propuesta para revisión académica

**Decisión.** La explicativa principal será la intensidad horaria anualizada por persona ocupada en noviembre. La unidad de análisis es la empresa mediana o grande observada en las actividades cubiertas por el Tomo I. El resultado es su valor agregado del ejercicio 2019 en USD corrientes. El análisis principal asignará igual peso a cada empresa elegible. La comparación mensual tendrá carácter secundario. Esta propuesta actualiza la elección provisional documentada en los Issues 1–4.

## Pregunta y especificación

¿Cómo varía el valor agregado empresarial de 2019 entre empresas con distinta intensidad horaria anualizada por persona ocupada, a empleo de noviembre, capital inicial, sector y provincia comparables?

$$
Y_i=\alpha+\beta A_i+\gamma N_i+\delta K_i+\lambda_{s(i)}+\mu_{p(i)}+u_i,
\qquad A_i=\frac{\mathrm{hanuales}_i}{\mathrm{totalpeoc}_i}.
$$

Se propone estimar la proyección lineal por mínimos cuadrados ordinarios (MCO) en niveles. El contraste principal será $120\beta$ USD de diferencia en VA anual asociados con **120 horas anualizadas adicionales por ocupado de noviembre**. Esta escala equivale aritméticamente a diez horas por mes calendario. No supone diez horas adicionales en cada mes observado. A plantilla fija, el contraste implica una diferencia de $120N_i$ horas-persona anuales estimadas.

| Variable | Función económica, unidad e interpretación condicional |
|---|---|
| `valag` ($Y$) | Producción menos consumo intermedio de 2019, en USD corrientes. Aproxima el valor creado por trabajo y capital. También responde a precios, márgenes y mezcla de productos. En niveles admite VA negativo y cero. |
| `hanuales / totalpeoc` ($A$) | Horas-persona anuales estimadas por ocupado registrado en noviembre. $\beta$ expresa USD de VA anual por una unidad adicional de este cociente, a iguales controles. Recoge intensidad mensual y duración de la operación. |
| `totalpeoc` ($N$) | Personas ocupadas en noviembre. $\gamma$ expresa la diferencia en VA asociada con una persona adicional, manteniendo $A$, capital y categorías fijos. Si hay rotación o estacionalidad, la plantilla de noviembre puede diferir de la media anual. Un error en $N$ afecta simultáneamente al control y al denominador de $A$. |
| Capital de apertura ($K$) | Suma de `v4011`, `v4037`, `v4061`, `v4075`, `v4089` y `v4103` al 1 de enero, dividida por un millón. $\delta$ expresa USD de VA por un millón de USD adicionales de capital contable inicial. Edificios y equipos condicionan la capacidad productiva. Su saldo parcial a costo histórico aproxima imperfectamente los servicios del capital. La inversión del ejercicio es un flujo distinto. |
| `des_sector` y `provincia` | Controles categóricos aditivos. Sus coeficientes expresan diferencias de nivel en USD frente a Comercio y Pichincha, respectivamente, a iguales valores de las otras variables. Recogen diferencias medias de tecnología, mercados y localización. La provincia de la sede puede diferir de donde operan los establecimientos. El intercepto fija el origen de la proyección y carece de interpretación productiva a empleo cero. |

El VA en niveles evita compartir el denominador de empleo con la explicativa. Empleo, intensidad y horas totales están ligados por identidad. Por ello no se añadirá el total de horas como otro insumo libre. Tampoco se controlará por los componentes contables del VA ni por la categoría de tamaño construida con ventas y empleo. Un modelo en logaritmos restringiría la muestra por el signo del VA y el capital cero; el modelo sin intensidad respondería una pregunta sobre escala e insumos. [Definiciones y auditoría](issue_1_metodologia.md) · [Matriz teórica y evidencia ecuatoriana](../capitulos/revision_literatura.qmd) · [Medición de productividad, OCDE](https://doi.org/10.1787/9789264194519-en)

## Medición y muestras previstas

Según la ficha 9 del INEC, las horas anuales se estiman multiplicando las horas de noviembre por los meses de operación. Si $h_i=\mathrm{v5174}_i/N_i$ y $m_i$ es el número de meses operados, la construcción implica $A_i=m_i h_i$. Una empresa puede tener mayor $A$ por trabajar más intensamente durante el mes de referencia, por operar durante más meses o por ambas razones. El resultado anual también puede aumentar con el tiempo de actividad. Por tanto, $\beta$ describe una asociación con el **volumen anual de trabajo estimado por ocupado de noviembre**. Interpretarlo como jornada anual individual o productividad marginal física excedería lo observado. [INEC, ficha 9](inec_ficha_9_2019.pdf)

| Conjunto | Regla y uso previsto | Empresas |
|---|---|---:|
| Base original | Conservar todos los registros | 3.779 |
| Principal anualizado | VA finito, `hanuales` y `totalpeoc` finitos y positivos, seis componentes de capital inicial finitos y no negativos, sector y provincia informados. Se conservan 132 VA negativos, un VA cero, 77 capitales iguales a cero y 38 empresas marcadas como imputadas. | **3.677** |
| Noviembre, comparación secundaria | Los mismos identificadores de la principal tienen `v5174` positivo. Mismos controles, VA y ponderación. | **3.677** |
| Noviembre, alternativa ampliada | Añade las 29 empresas con `v5174 > 0` y `hanuales = 0`. Permite evaluar selección con el indicador mensual válido. Sus datos se mantienen íntegros. | 3.706 |

La anualización requiere que noviembre aproxime el volumen mensual de trabajo durante los meses activos. El denominador anual requeriría además estabilidad del empleo para poder interpretarse como plantilla media. La marca de imputación corresponde a la empresa. La causa de las 29 discrepancias queda indeterminada y se evita asignarles meses operados o sustituir sus horas anuales. [Inventario por estimando](../datos/procesados/muestras_issue_3.csv)

## Hipótesis y comprobaciones

1. **Asociación anual.** Contraste bilateral $H_0:\beta=0$ frente a $H_1:\beta\ne0$. Más tiempo de operación puede acompañar mayor producción; los cuellos de botella, los cambios de demanda o el trabajo a tiempo parcial pueden modificar la asociación. El signo queda abierto.
2. **Medición y duración.** Estimar el modelo principal y sustituir únicamente $A$ por $h$ en las mismas 3.677 empresas. Comparar $120\hat\beta_A$ con $10\hat\beta_h$ en USD, o, de forma equivalente, usar $12h$ como regresor de comparación y mantener el contraste de 120 unidades. Comparar directamente las pendientes brutas confundiría unidades.
   - **Duración compatible con doce meses.** En 3.654 empresas, `hanuales = 12 × v5174` con horas positivas. Restringir ambos ajustes a esas filas permite verificar que las predicciones coinciden y que $\hat\beta_h=12\hat\beta_A$, salvo redondeo, si las pendientes son estimables. Esta es una consecuencia algebraica. No constituye una validación independiente de la representatividad de noviembre.
   - **Duración compatible con actividad parcial.** En las otras 23, `hanuales / v5174` da enteros entre 1 y 10. El Tomo I carece de un campo independiente de meses operados. Estas etiquetas son inferidas, no certificadas. Describir los 23 casos y repetir el ajuste anual sin ellos; comparar el contraste en USD con el de la muestra completa y examinar su influencia. La diferencia puede recoger composición e influencia además de duración. Se evita estimar por separado un modelo con todos los controles sobre solo 23 filas.
   - **Selección por discrepancia.** Comparar el ajuste de noviembre en 3.677 y 3.706 empresas usando siempre $h$. Así se evalúa la influencia conjunta de las 29 discrepantes sin confundir un cambio de muestra con el cambio de medida.
3. **Escala.** Prespecificar como extensión el término $\theta(N_i-69)(A_i-\mathrm{mediana}(A))$ manteniendo ambos términos principales. El contraste bilateral $H_0:\theta=0$ evalúa si la pendiente anualizada en USD varía con la plantilla. Se informarán contrastes a tamaños con soporte. La interacción examina una restricción del modelo aditivo.
4. **Ponderación.** Repetir la proyección anual en la misma muestra con `f_exp` como peso positivo. Contrastar los puntos estimados: la proyección ponderada da más importancia a empresas que representan más unidades de la población cubierta. Cada especificación tendrá el papel fijado aquí, con independencia de su significación.

## Inferencia, influencia y alcance

Antes de estimar, revisar el soporte de $A$, $N$ y $K$, la variación dentro de sectores y provincias, y el rango de cada especificación. Después, examinar residuos, heterocedasticidad, apalancamiento y cambio de $120\hat\beta$ al omitir individualmente empresas influyentes. Identificar por separado el peso de los 23 casos compatibles con actividad parcial. Los extremos válidos permanecen en el ajuste principal.

La matriz principal tiene 31 columnas y rango 31. Bolívar (código 02) aporta una única empresa elegible. Su indicador provincial absorbe esa fila y genera apalancamiento uno. Para las pendientes, conservar las 3.677 empresas en la estimación puntual. Para calcular intervalos condicionales del 95 % con HC3, usar un ajuste auxiliar sin la fila ni la categoría unitaria (3.676 empresas). Antes de informar incertidumbre, verificar coincidencia numérica de las pendientes comunes, rango completo y apalancamientos inferiores a uno en el auxiliar. Repetir el diagnóstico para cada submuestra. La incertidumbre HC3 presupone independencia entre empresas; los errores robustos no corrigen simultaneidad ni sesgo de medición. [MacKinnon y White](https://doi.org/10.1016/0304-4076(85)90158-7)

La demanda y la tecnología pueden determinar simultáneamente horas, meses de operación y VA. Las características empresariales omitidas y el corte transversal limitan la interpretación a asociaciones condicionadas. Para la sensibilidad ponderada se informarán estimaciones puntuales. Sin los campos de diseño verificados para la varianza, no se atribuirá a los intervalos precisión oficial ni se usarán sector o provincia como estratos inventados. [Diseño muestral del Issue 2](issue_2_metodologia.md)

El panel belga de Delmez y Vandenberghe permite comparar la distinción conceptual entre empleo y horas por persona. Una pendiente ecuatoriana en USD por hora anualizada no es directamente comparable con sus elasticidades ni sus costos laborales. Los estudios de Pencavel y de Collewet y Sauermann motivan mecanismos de rendimiento horario en tareas concretas. La medición empresarial de ENESEM no permite recuperar sus umbrales de jornada ni el efecto de la fatiga individual. [Estudios y DOI](../capitulos/revision_literatura.qmd)

## Verificación previa reproducible

Ejecutar desde la raíz del proyecto. Se utilizan únicamente conteos, identidades y la matriz de explicativas.

```r
b <- readRDS("datos/procesados/base_estudio.rds")
rubros <- c("v4011","v4037","v4061","v4075","v4089","v4103")
capital_ok <- Reduce("&", lapply(b[rubros], function(x) is.finite(x) & x >= 0))
anual <- with(b, is.finite(valag) & is.finite(totalpeoc) & totalpeoc > 0 &
  is.finite(hanuales) & hanuales > 0 & !is.na(des_sector) & nzchar(trimws(des_sector)) &
  !is.na(provincia) & nzchar(trimws(provincia))) & capital_ok
d <- b[anual, ]
extra <- b[b$muestra_b_noviembre & !anual, ]
meses_implicitos <- d$hanuales / d$v5174
stopifnot(nrow(b) == 3779, nrow(d) == 3677, !anyDuplicated(d$id_empresa),
  all(d$muestra_b_noviembre), all(d$v5174 > 0), sum(b$muestra_b_noviembre) == 3706,
  nrow(extra) == 29, all(extra$v5174 > 0 & extra$hanuales == 0),
  sum(meses_implicitos == 12) == 3654, sum(meses_implicitos %in% 1:10) == 23,
  sum(d$valag < 0) == 132, sum(d$valag == 0) == 1, sum(d$imputada == 1) == 38,
  sum(d$capital_edificios_equipo_inicial_usd == 0) == 77, median(d$totalpeoc) == 69,
  all(is.finite(d$f_exp) & d$f_exp > 0))
X <- model.matrix(~ horas_anualizadas_por_ocupado_nov + totalpeoc +
  I(capital_edificios_equipo_inicial_usd/1e6) + factor(des_sector) + factor(provincia), d)
q <- qr(X)
unitaria <- abs(rowSums(qr.Q(q)^2) - 1) < 1e-9
stopifnot(q$rank == 31, ncol(X) == 31, sum(unitaria) == 1,
          identical(as.character(d$provincia[unitaria]), "02"))
```

**Registro de validación.** El bloque se ejecutó en una sesión limpia de R: 20 condiciones aprobadas, 0 fallidas. Se verificaron además el conteo anualizado que acompaña a la tabla del capítulo de datos, el conteo de la alternativa mensual ampliada y los enlaces locales. El modelo queda pendiente de revisión académica antes de su estimación.
