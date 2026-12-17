# =============================================================================
# Más allá del promedio: heterogeneidad en los tiempos de consulta y
# hospitalización durante la epidemia de dengue de 2024 en Caldas, Colombia.
# Un análisis con regresión cuantílica para conteos
#
# Autores: Jennyfer Portilla Yela y Jose Esteban Cepeda Zuñiga (Escuela de Estadística, Universidad del Valle)
#          Didier Manuel Castro Vasquez (Universidad Autónoma de Occidente)
#
# Uso: abra dengue_caldas_rq.Rproj en RStudio y ejecute este archivo
#      (source("main.R")). Todo se lee de data/ y se escribe en resultados/.
# =============================================================================

# ---- Configuración -----------------------------------------------------------
RAPIDO      <- FALSE  # TRUE: pocas réplicas bootstrap, para probar que todo corre (~2 min)
HACER_MAPAS <- TRUE   # los mapas descargan los límites municipales (requiere internet)

# Réplicas bootstrap usadas en el artículo (unos 15 a 35 minutos en total)
R_BOOT       <- if (RAPIDO) 5 else 200  # modelo principal (paso 4)
R_INTER_HOSP <- if (RAPIDO) 5 else 200  # interacciones, tiempo hasta hospitalización (paso 6)
R_INTER_CONS <- if (RAPIDO) 5 else 100  # interacciones, tiempo hasta consulta (paso 6)
R_PROCESO    <- if (RAPIDO) 5 else 100  # proceso cuantílico y prueba de Wald (paso 7)
R_SENS       <- if (RAPIDO) 5 else 100  # sensibilidad (paso 8)

paquetes <- c("dplyr", "tidyr", "quantreg", "MASS", "ggplot2", "readxl", "sf", "gamlss", "gamlss.dist", "gridExtra")
faltan <- paquetes[!vapply(paquetes, requireNamespace, logical(1), quietly = TRUE)]
if (length(faltan)) stop("Instale primero: install.packages(c(", paste0('"', faltan, '"', collapse = ", "), "))")
suppressPackageStartupMessages({
  library(MASS)      # antes de dplyr, para que select() sea el de dplyr
  library(dplyr); library(tidyr); library(quantreg); library(ggplot2)
  library(readxl); library(sf); library(gamlss); library(gamlss.dist)
})
dir.create("resultados", showWarnings = FALSE)

# ---- Pasos -------------------------------------------------------------------
source(file.path("R", "funciones.R"), encoding = "UTF-8")
pasos <- c("00_depuracion_2024.R", "01_datos.R", "02_descriptivos_tasas.R", if (HACER_MAPAS) "03_mapas.R",
           "04_regresion_cuantilica.R", "05_canal_endemico.R", "06_interacciones.R",
           "07_proceso_cuantilico.R", "08_sensibilidad.R", "09_gamlss.R",
           "10_figuras_articulo.R")
for (p in pasos) {
  message("== ", p, " (", format(Sys.time(), "%H:%M"), ")")
  source(file.path("R", p), encoding = "UTF-8", echo = FALSE)
}
writeLines(capture.output(sessionInfo()), file.path("resultados", "sessionInfo.txt"))
message("Listo. Tablas y figuras en resultados/.")
