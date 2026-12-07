# Dengue en Caldas, 2015–2024: regresión cuantílica para conteos

Código, datos y resultados del artículo *Más allá del promedio: heterogeneidad en los tiempos de consulta y hospitalización durante la epidemia de dengue de 2024 en Caldas, Colombia. Un análisis con regresión cuantílica para conteos* (manuscrito en preparación).

**Autores:** Jennyfer Portilla Yela y Jose Esteban Cepeda Zuñiga (Escuela de Estadística, Universidad del Valle), y Didier Manuel Castro Vasquez (Universidad Autónoma de Occidente).

## Qué hace el análisis

- Describe la epidemia de dengue de 2024 en Caldas frente a 2015–2023 con tasas por 100.000 habitantes por subregión, mapas y un canal endémico mensual (método de cuartiles).
- Estima, con regresión cuantílica para conteos (*jittering* de Machado y Santos Silva, 2005), el efecto del año epidémico y de las características de los pacientes sobre los cuantiles 0,50 a 0,95 de dos tiempos:
  - inicio de síntomas → consulta (8.273 registros);
  - inicio de síntomas → hospitalización (3.267 hospitalizados).
- Compara con una regresión binomial negativa y con modelos GAMLSS (binomial negativa, Poisson-inversa gaussiana y Sichel).
- Incluye interacciones (2024 × nivel endémico previo y 2024 × signos de alarma), el proceso cuantílico con una prueba de Wald de igualdad entre cuantiles y cuatro análisis de sensibilidad.

## Estructura

```
R/regresion_cuantilica_dengue_caldas.R   script completo (depuración, tasas, mapas, modelos, tablas)
data/                                    datos de entrada (ver fuentes y licencias abajo)
resultados/                              tablas CSV, figuras PNG e INFORME.md con los resultados
```

## Cómo reproducir

1. Instalar R (≥ 4.2) y los paquetes `dplyr`, `tidyr`, `quantreg`, `MASS`, `ggplot2`, `sf`, `readxl`, `gamlss` y `gamlss.dist`.
2. Ejecutar desde la carpeta raíz del repositorio:

   ```r
   source("R/regresion_cuantilica_dengue_caldas.R")
   ```

El script escribe sus tablas y figuras en `resultados/`. Los límites municipales se descargan al vuelo desde una copia del Marco Geoestadístico Nacional 2018 en GitHub (`caticoa3/colombia_mapa`), así que se necesita conexión a internet para los mapas.

Tiempo aproximado: el bootstrap del modelo principal tarda unos 10 minutos y los análisis adicionales (interacciones, proceso cuantílico y sensibilidad) unos 25 minutos. Para una prueba rápida, reduzca `R` y el número de réplicas de *jittering* (`m`).

Las figuras de `resultados/` (`caldas_*.png`) se produjeron con Python (matplotlib y geopandas) a partir de las mismas tablas; el script de R genera versiones equivalentes con sufijo `_R.png`.

## Fuentes de datos y licencias

| Archivo | Fuente | Licencia |
|---|---|---|
| `data/Dengue_Caldas_2015_2024_Original_Spanish.csv` | Correa, C. (2026). *Dengue Surveillance Data from Caldas, Colombia, 2015–2024*. Mendeley Data, v2. https://doi.org/10.17632/7wx8bkpsft.2. Origen: SIVIGILA, Instituto Nacional de Salud. | CC BY 4.0 |
| `data/DCD-area-proypoblacion-Mun-2005-2017_VP.xlsx` | DANE. Proyecciones y retroproyecciones de población municipal por área, 2005–2017 (CNPV 2018). | Datos abiertos del DANE; citar la fuente |
| `data/PPED-AreaMun-2018-2042_VP.xlsx` | DANE. Proyecciones de población municipal por área, 2018–2042 (actualización 2025). | Datos abiertos del DANE; citar la fuente |
| Límites municipales (descarga en el script) | DANE. Marco Geoestadístico Nacional 2018. | Datos abiertos del DANE; citar la fuente |

Los archivos de datos se incluyen sin modificaciones. Los registros de vigilancia son anonimizados y de acceso público.

## Limitaciones principales

- Las tasas cuentan registros, no personas; la fuente conserva filas idénticas.
- Las fechas solo tienen año y mes; los tiempos en días son los reportados por la fuente.
- El numerador es la subregión de ocurrencia y el denominador, la población residente.
- La proporción de hospitalizados varía mucho entre años, lo que indica cambios en qué casos se notifican.

## Cómo citar

Portilla Yela J, Cepeda Zuñiga JE, Castro Vasquez DM. *Dengue en Caldas, 2015–2024: regresión cuantílica para conteos* [código y datos]. GitHub; 2026.

## Licencia

El código se distribuye bajo la licencia MIT (ver `LICENSE`). Los datos conservan la licencia de su fuente original.
