# Dengue en Caldas, 2015–2024: regresión cuantílica para conteos

Proyecto de R (código, datos y resultados) del artículo *Más allá del promedio: heterogeneidad en los tiempos de consulta y hospitalización durante la epidemia de dengue de 2024 en Caldas, Colombia. Un análisis con regresión cuantílica para conteos* (manuscrito en preparación).

**Autores:** Jennyfer Portilla Yela y Jose Esteban Cepeda Zuñiga (Escuela de Estadística, Universidad del Valle), y Didier Manuel Castro Vasquez (Universidad Autónoma de Occidente).

## Datos que usa el análisis

El análisis usa `data/Dengue_Caldas_2015_2024_depurada.csv`, que se obtiene en el paso 0 (`R/00_depuracion_2024.R`) a partir de dos fuentes:

1. **Base de Mendeley** (`data/Dengue_Caldas_2015_2024_Mendeley_original.csv`, sin modificar): Correa (2026), registros individuales de dengue y dengue grave en Caldas con origen en SIVIGILA.
2. **Microdatos nacionales de SIVIGILA** (`data/sivigila_nacional_caldas_2024.csv`): extracto de los microdatos públicos de los eventos 210 (dengue) y 220 (dengue grave) de 2024, descargados del portal de vigilancia del Instituto Nacional de Salud. Se conservan solo los casos con Caldas como departamento de procedencia y las columnas necesarias para el emparejamiento.

**Por qué se depura 2024.** Entre 2015 y 2023 el número de registros por año de la base de Mendeley coincide con el de los microdatos nacionales, salvo en 2018 (49 frente a 47). En 2024 la base de Mendeley trae 4.828 registros y los microdatos nacionales 2.668. El paso 0 empareja uno a uno los registros de 2024 por edad en años, sexo, mes de inicio de síntomas, días entre síntomas y consulta, y hospitalización. Conserva los 2.650 registros de Mendeley que tienen pareja en la base nacional y deja fuera los 2.178 sin pareja. Los años 2015–2023 no cambian. La base depurada tiene 6.116 registros.

Con esa base, las muestras analíticas son 6.095 registros con tiempo síntomas–consulta y 2.362 hospitalizados con tiempo síntomas–hospitalización.

## Cómo usarlo

1. Abra `dengue_caldas_rq.Rproj` en RStudio (fija la carpeta de trabajo).
2. Instale una vez los paquetes: `install.packages(c("dplyr", "tidyr", "quantreg", "MASS", "ggplot2", "readxl", "sf", "gamlss", "gamlss.dist", "gridExtra"))`.
3. Ejecute `source("main.R")`. Con `RAPIDO <- TRUE` corre en pocos minutos con pocas réplicas bootstrap; con `FALSE` reproduce el artículo (entre 15 y 35 minutos, según el equipo).

## Estructura

```
main.R                      configuración (réplicas, mapas) y ejecución de todos los pasos
R/funciones.R               rq_conteo() (jittering de Machado y Santos Silva) y boot_conjunto()
R/00_depuracion_2024.R      emparejamiento de 2024 con los microdatos nacionales
R/01_datos.R                lectura, variables y muestras analíticas
R/02_descriptivos_tasas.R   descriptivos y tasas por 100.000 hab. (proyecciones DANE)
R/03_mapas.R                mapas por subregión (MGN 2018; requiere internet)
R/04_regresion_cuantilica.R regresión cuantílica (tau 0,50-0,95) y binomial negativa
R/05_canal_endemico.R       canal endémico mensual por cuartiles
R/06_interacciones.R        2024 x nivel endémico previo y 2024 x signos de alarma
R/07_proceso_cuantilico.R   proceso cuantílico (tau 0,10-0,95) y prueba de Wald
R/08_sensibilidad.R         análisis de sensibilidad
R/09_gamlss.R               GAMLSS (NBI, PIG, Sichel), criterios y cuantiles implícitos
R/10_figuras_articulo.R     figuras del artículo (600 dpi)
data/                       datos de entrada
resultados/                 salidas (CSV y PNG); figuras del artículo en resultados/figuras_articulo/
```

## Fuentes de datos y licencias

| Archivo | Fuente | Licencia |
|---|---|---|
| `data/Dengue_Caldas_2015_2024_Mendeley_original.csv` | Correa, C. (2026). *Dengue Surveillance Data from Caldas, Colombia, 2015–2024*. Mendeley Data, v2. https://doi.org/10.17632/7wx8bkpsft.2 (origen: SIVIGILA, INS) | CC BY 4.0 |
| `data/sivigila_nacional_caldas_2024.csv` | Instituto Nacional de Salud, SIVIGILA. Microdatos de los eventos 210 y 220, 2024 (extracto: Caldas como procedencia) | Datos públicos del INS; citar la fuente |
| `data/Dengue_Caldas_2015_2024_depurada.csv` | Derivado de los dos anteriores por `R/00_depuracion_2024.R` | CC BY 4.0 |
| `data/DCD-area-proypoblacion-Mun-2005-2017_VP.xlsx` | DANE, proyecciones municipales por área 2005–2017 (CNPV 2018) | Datos abiertos del DANE |
| `data/PPED-AreaMun-2018-2042_VP.xlsx` | DANE, proyecciones municipales por área 2018–2042 (actualización 2025) | Datos abiertos del DANE |
| Límites municipales (se descargan en `03_mapas.R`) | DANE, Marco Geoestadístico Nacional 2018 | Datos abiertos del DANE |

Los registros de vigilancia son anonimizados y de acceso público.

## Limitaciones principales

- La causa de los 2.178 registros de 2024 sin pareja en la base nacional no está documentada en la fuente.
- Las tasas cuentan registros, no personas; la fuente conserva filas idénticas.
- Las fechas de la base de Mendeley solo tienen año y mes; los tiempos en días son los reportados por la fuente.
- El numerador es la subregión de ocurrencia y el denominador, la población residente.

## Cómo citar

Portilla Yela J, Cepeda Zuñiga JE, Castro Vasquez DM. *Dengue en Caldas, 2015–2024: regresión cuantílica para conteos* [código y datos]. GitHub; 2026.

## Licencia

El código se distribuye bajo la licencia MIT (ver `LICENSE`). Los datos conservan la licencia de su fuente.
