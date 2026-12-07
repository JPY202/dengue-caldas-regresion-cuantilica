# Dengue en Caldas, 2015-2024: el año epidémico 2024 frente a 2015-2023

## Datos
- Registros de dengue de SIVIGILA para Caldas, 2015-2024 (Correa, 2026, Mendeley Data, doi:10.17632/7wx8bkpsft.2, CC BY 4.0): 8.294 registros y 46 variables. Las fechas vienen solo con año y mes; los tiempos en días vienen reportados en la fuente. La base no trae fecha de notificación, estrato ni régimen.
- Muestra analítica: 8.273 registros con tiempo de consulta y subregión de ocurrencia (3.445 de 2015-2023 y 4.828 de 2024); 3.267 hospitalizados con tiempo hasta la hospitalización. Se conservan las filas idénticas, como en el repositorio original.
- Población: proyecciones municipales del DANE por área (2005-2017 y 2018-2042), sumadas por subregión. Límites: Marco Geoestadístico Nacional 2018 del DANE.

## Descripción

![Mapa de referencia](caldas_mapa_referencia.png)

Figura 1. Municipios y subregiones de Caldas.

![Mapas por subregión](caldas_mapas_subregion.png)

Figura 2. Tasa de registros por 100.000 habitantes, percentil 90 del tiempo de consulta y porcentaje de hospitalizados, por subregión, 2015-2023 (promedio anual) frente a 2024.

![Tasa anual](caldas_mapas_tasa_anual.png)

Figura 3. Tasa anual por 100.000 habitantes por subregión; junto al año, la tasa de todo el departamento.

![Serie anual](caldas_serie_anual.png)

Figura 4. Tasa departamental y porcentaje hospitalizado por año (a) y percentiles 50, 75 y 90 del tiempo de consulta (b) y del tiempo hasta la hospitalización (c). Símbolos abiertos: años con menos de 110 registros.

- La tasa departamental pasó de entre 4,2 y 117,6 por 100.000 en 2015-2023 a 459,8 en 2024.
- En 2024 las tasas más altas fueron Norte (1.105,4), Alto Occidente (1.080,0) y Bajo Occidente (1.068,0), frente a promedios anuales de 13,5, 74,7 y 64,4 en 2015-2023. Magdalena Caldense, la subregión con la tasa más alta antes de 2024 (137,0), llegó a 825,2. Centro Sur pasó de 13,5 a 174,7 y Alto Oriente de 25,3 a 88,8.
- La tasa en centros poblados y rural disperso fue mayor que en las cabeceras en los dos periodos: 52,1 frente a 32,9 en 2015-2023 y 615,2 frente a 411,9 en 2024.
- En 2024 hubo menos hospitalizados (34,1 % frente a 47,0 %) y menos registros con al menos un signo de alarma (34,7 % frente a 48,1 %). Entre 2018 y 2023 la mayoría de años tuvo más de 69 % de hospitalizados, lo que sugiere que fuera de las epidemias se notifican sobre todo los casos más graves.
- Los cuantiles marginales cambiaron poco: tiempo de consulta con mediana 3 y p90 7 en ambos periodos, p95 de 8 a 9; tiempo hasta la hospitalización con p75 de 5 a 6 y p95 de 8 a 9.

## Método
Regresión cuantílica para conteos de Machado y Santos Silva (2005), con 50 réplicas de jittering, en tau = 0.50, 0.75, 0.90 y 0.95, e intervalos de confianza del 95 % por bootstrap de percentiles (200 réplicas). Covariables: periodo (2024 frente a 2015-2023), subregión (referencia Centro Sur), área de residencia, grupo de edad (referencia adultez), sexo, etnia indígena, al menos un signo de alarma y hospitalización (tiempo de consulta) o dengue grave (tiempo hasta la hospitalización). Comparación con una binomial negativa con las mismas covariables.

![Razones por cuantil](caldas_figura_razones.png)

Figura 5. Razones multiplicativas sobre el cuantil (puntos, IC 95 % bootstrap) frente a la razón de tasas de la binomial negativa (línea y banda gris).

## Resultados de los modelos

Tiempo inicio de síntomas -> consulta (n = 8.273):
- 2024: un poco más largo en el centro (tau = 0.50: 1,08 [1,03; 1,13]; tau = 0.75: 1,05 [1,01; 1,09]) y sin diferencia en la cola (tau = 0.95: 0,99 [0,93; 1,04]). La binomial negativa da el signo contrario (IRR 0,95 [0,91; 0,99]), porque en 2015-2023 hubo retrasos extremos (máximo 367 días frente a 45 en 2024) que pesan sobre la media.
- Etnia indígena: retraso mayor en todos los cuantiles, más fuerte en la cola (tau = 0.50: 1,45 [1,27; 1,59]; tau = 0.95: 1,89 [1,29; 2,98]).
- Adulto mayor: sin diferencia en la mediana (0,97 [0,91; 1,04]) y retraso mayor en la cola (tau = 0.95: 1,16 [1,06; 1,27]).
- Signos de alarma: retraso mayor en el centro (tau = 0.50: 1,25 [1,20; 1,29]) que desaparece en la cola (tau = 0.95: 0,95 [0,90; 1,02]).
- Todas las subregiones consultan antes que Centro Sur (razones entre 0,67 y 0,88), en todos los cuantiles salvo Alto Oriente en tau = 0.90 (0,85 [0,72; 1,00]).

Tiempo inicio de síntomas -> hospitalización (hospitalizados, n = 3.267):
- 2024: sin diferencia hasta tau = 0.90 y más largo en la cola (tau = 0.95: 1,11 [1,03; 1,21]). La binomial negativa no lo detecta con claridad (IRR 1,05 [1,00; 1,10], p = 0,057).
- Signos de alarma y dengue grave: más tiempo en la mediana (1,15 [1,08; 1,23] y 1,19 [1,06; 1,31]) y sin diferencia en la cola.
- Adulto mayor: más tiempo en tau = 0.75 y 0.90 (1,09 [1,03; 1,17] y 1,10 [1,01; 1,20]).
- Magdalena Caldense: menos tiempo que Centro Sur en todos los cuantiles (0,89 a 0,92).


## Curva epidémica y canal endémico

![Canal endémico](caldas_canal_endemico.png)

Figura 6. Registros mensuales de 2024 (línea roja) sobre el canal endémico 2015-2023 por el método de cuartiles: éxito hasta Q1, seguridad entre Q1 y la mediana, alerta entre la mediana y Q3; por encima de Q3, epidemia. Mes según la fecha de inicio de síntomas; se excluyen 2 registros con inicio en 2025.

| Unidad | Registros 2024 | Esperados (suma de medianas) | Exceso | Meses sobre Q3 | Mes pico (registros) |
|---|---|---|---|---|---|
| Caldas | 4824 | 188 | 4636 | 12 | julio (648) |
| Magdalena Caldense | 908 | 60 | 848 | 12 | enero (116) |
| Bajo Occidente | 819 | 12 | 807 | 12 | abril (183) |
| Centro Sur | 1098 | 24 | 1074 | 12 | mayo (169) |
| Norte | 760 | 2 | 758 | 11 | mayo (157) |
| Alto Occidente | 1190 | 8 | 1182 | 11 | agosto (310) |
| Alto Oriente | 49 | 1 | 48 | 12 | octubre (8) |

- Caldas estuvo en zona de epidemia los 12 meses de 2024.
- La epidemia avanzó en el tiempo de oriente a occidente: Magdalena Caldense, la subregión históricamente endémica, tuvo su pico en enero; luego Bajo Occidente (abril), Centro Sur y Norte (mayo), Alto Occidente (agosto) y Alto Oriente (octubre).

## Comparación con GAMLSS para conteos

Se ajustaron GAMLSS binomial negativa (NBI), Poisson-inversa gaussiana (PIG) y Sichel, cada uno con la dispersión constante o modelada (periodo, subregión, edad, etnia indígena y alarma), con las mismas covariables en la media que los modelos cuantílicos.

| Modelo | AIC consulta | BIC consulta | AIC hospitalización | BIC hospitalización |
|---|---|---|---|---|
| NBI, dispersión constante | 39.666,1 | 39.799,5 | 15.561,9 | 15.677,7 |
| NBI, dispersión modelada | 39.179,0 | 39.403,7 | 15.500,5 | 15.695,4 |
| PIG, dispersión constante | 39.139,8 | 39.273,2 | 15.477,5 | 15.593,3 |
| PIG, dispersión modelada | 38.727,9 | 38.952,6 | 15.423,8 | 15.618,7 |
| Sichel, dispersión constante | 38.525,6 | 38.666,0 | 15.351,7 | 15.473,6 |
| Sichel, dispersión modelada | 38.421,2 | 38.652,9 | 15.330,8 | 15.531,8 |

![Comparación con GAMLSS](caldas_comparacion_qr_gamlss.png)

Figura 7. Razones por cuantil de la regresión cuantílica (puntos, IC 95 %) y las implícitas en dos GAMLSS, calculadas para un perfil de referencia con la misma definición, (Q_tau(Y+U) - tau) del perfil con la característica sobre el del perfil de referencia.

- La binomial negativa impone un efecto casi constante en todos los cuantiles: 2024 en el tiempo de consulta da 0,95 en todos (la regresión cuantílica, 1,08 en la mediana) y el adulto mayor 1,03 (la regresión cuantílica, 1,16 en tau = 0.95).
- La Sichel con dispersión modelada recupera el efecto de 2024 en la mediana del tiempo de consulta (1,06 frente a 1,08) y la caída del efecto de los signos de alarma hacia la cola (1,27 en tau = 0.50 a 0,93 en tau = 0.95; regresión cuantílica 1,25 a 0,95).
- No recupera los efectos que existen solo en la cola: adulto mayor en consulta (1,04 frente a 1,16 en tau = 0.95) ni el alargamiento de 2024 en el tiempo hasta la hospitalización (1,04 frente a 1,11 en tau = 0.95).
- El modelo Sichel con dispersión modelada mostró coeficientes de dispersión en valores extremos (intercepto y alarma en consulta, etnia indígena en hospitalización), señal de problemas de identificabilidad.

## Interacciones, proceso cuantílico y sensibilidad

El efecto de 2024 sobre el tiempo hasta la consulta dependió del nivel endémico previo (tabla 4): en la mediana, el tiempo fue mayor en 2024 en las subregiones de nivel medio (1,27 (1,17–1,37)) y bajo (1,13 (1,06–1,19)) y menor en la de nivel alto, Magdalena Caldense (0,91 (0,87–0,95)). En el tiempo hasta la hospitalización, el alargamiento de la cola en 2024 se concentró en los hospitalizados sin signos de alarma (τ = 0,90: 1,15 (1,02–1,30); τ = 0,95: 1,19 (1,03–1,49)), mientras que en quienes tenían signos de alarma no fue significativo (τ = 0,95: 1,08 (0,97–1,22)). Por nivel endémico, el tiempo hasta la hospitalización fue menor en 2024 en la mediana en la subregión de nivel alto (0,90 (0,84–0,96)) y mayor en la de nivel medio (1,09 (1,01–1,21)).

La prueba de Wald rechazó la igualdad del efecto entre cuantiles (τ = 0,10 a 0,95) para signos de alarma en la consulta (p < 0,001), adulto mayor en la consulta (p < 0,001), etnia indígena en la consulta (p = 0,013); en la hospitalización, para signos de alarma (p = 0,002), adulto mayor (p = 0,015) (tabla suplementaria S3; figura 6). Para el periodo 2024 la prueba no rechazó la igualdad entre cuantiles en ninguno de los dos tiempos (consulta: p = 0,098; hospitalización: p = 0,137); el alargamiento de la cola del tiempo hasta la hospitalización se limita al percentil 95 y no basta para concluir que el efecto de 2024 varíe a lo largo de toda la distribución.

![Proceso cuantílico](caldas_proceso_cuantilico.png)

Figura 8. Proceso cuantílico de efectos seleccionados entre tau = 0.10 y 0.95 (puntos, IC 95 % bootstrap de 100 réplicas); p de la prueba de Wald de igualdad del efecto en todos los cuantiles.

En los análisis de sensibilidad, el alargamiento de la cola del tiempo hasta la hospitalización en 2024 (τ = 0,95) se mantuvo: 1,12 (1,04–1,22) sin filas idénticas; 1,13 (1,04–1,24) sin 2017, 2018 y 2021; 1,10 (1,03–1,20) con tiempos de 30 días o menos; 1,16 (1,04–1,28) con 2019–2020 como referencia. También se mantuvieron los efectos en la cola del tiempo hasta la consulta para la etnia indígena (entre 1,78 y 2,15) y para los adultos mayores (entre 1,14 y 1,16). En cambio, el aumento de la mediana del tiempo hasta la consulta en 2024 no fue robusto: con 2019–2020 como referencia la razón fue 0,93 (0,89–0,97), es decir, un tiempo menor (tabla suplementaria S2).

## Limitaciones
- Las tasas usan registros, no casos únicos: la fuente no permite identificar personas y conserva 44 grupos de filas idénticas (89 registros).
- El numerador es la subregión de ocurrencia; el denominador, la población residente.
- La proporción de hospitalizados varía mucho entre años, lo que indica cambios en qué casos se notifican; los modelos ajustan por hospitalización y signos de alarma, pero el sesgo de notificación puede persistir.
- 2017, 2018 y 2021 tienen menos de 110 registros.
- Los tiempos son los reportados en la fuente; las fechas solo tienen año y mes, así que no se pudieron verificar.
- La subregión es la unidad espacial más fina disponible; no hay municipio.
- La variable de signos de alarma es una construcción del análisis a partir de 9 signos registrados.
- El canal endémico usa los 9 años previos, que incluyen el periodo epidémico 2015-2016; esto eleva el cuartil 3 de los primeros meses.

## Archivos
- ../R/regresion_cuantilica_dengue_caldas.R: script completo (depuración, tasas, mapas, modelos y figura).
- caldas_tabla1_por_periodo.csv, caldas_cuantiles_tiempos_por_periodo.csv, caldas_subregion_por_periodo.csv.
- caldas_tasas_subregion_periodo.csv, caldas_tasas_anuales_subregion.csv, caldas_tasas_anuales_departamento.csv, caldas_tasas_area_periodo.csv.
- caldas_coeficientes_regresion_cuantilica.csv, caldas_coeficientes_binomial_negativa.csv.
- caldas_canal_endemico.csv, caldas_canal_endemico_resumen.csv, caldas_comparacion_qr_gamlss.csv.
- caldas_interacciones_2024.csv, caldas_proceso_cuantilico.csv, caldas_prueba_igualdad_cuantiles.csv, caldas_sensibilidad.csv.
