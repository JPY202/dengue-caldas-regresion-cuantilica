# =============================================================================
# Dengue en Caldas, 2015-2024: regresión cuantílica para conteos
# Paso 1. Lectura y preparación de los datos (Correa, 2026, Mendeley Data, CC BY 4.0,
#         con 2024 depurado contra los microdatos nacionales de SIVIGILA en el paso 0)
# Autores: Jennyfer Portilla Yela, Jose Esteban Cepeda Zuñiga y Didier Manuel Castro Vasquez
# Se ejecuta desde main.R (abre primero dengue_caldas_rq.Rproj).
# =============================================================================

ruta <- file.path("data", "Dengue_Caldas_2015_2024_depurada.csv")   # sale del paso 0
cr <- read.csv(ruta, fileEncoding = "UTF-8", check.names = FALSE, stringsAsFactors = FALSE)
cr$duplicado <- duplicated(cr)   # copias exactas de otra fila (se conserva la primera)

# Al menos un signo de alarma registrado (definición del análisis)
alarma_vars <- c("DOLOR_ABDOMINAL", "VOMITO", "HEPTOMEGALIA", "HEMORRAGIA_MUCOSA", "SOMNOLENCIA",
                 "HIPOTENSION", "CAIDA_PLAQUETAS", "ACUMULACION_LIQUIDOS", "AUMENTO_HEMATOMAS")
cr$alarma <- as.integer(rowSums(cr[, alarma_vars] == "SI") > 0)

cd <- cr %>% mutate(
  t_cons    = suppressWarnings(as.numeric(`TIEMPO DE CONSULTA`)),   # días síntomas -> consulta
  t_det     = suppressWarnings(as.numeric(TIEMPO_DETERIORO)),       # días síntomas -> hospitalización
  anio      = as.integer(`AÑO`),
  periodo   = factor(ifelse(anio == 2024, "2024", "2015-2023"), levels = c("2015-2023", "2024")),
  subregion = trimws(DEPTO_OCURRENCIA),
  area      = relevel(factor(UBI_RESIDEN), "Cabecera municipal"),
  edad_g    = relevel(factor(GRUPO_ETAREO), "Adultez"),
  sexo      = factor(SEXO),
  indigena  = as.integer(ETNIA == "Indígena"),
  hosp      = as.integer(HOSPITALIZADO == "SI"),
  grave     = as.integer(EVENTO == "DENGUE GRAVE"))

# Muestra analítica: tiempo de consulta y subregión registrados.
# Las filas idénticas se conservan, como en el repositorio original.
dc <- cd %>%
  filter(!is.na(t_cons), !is.na(subregion), subregion != "") %>%
  mutate(subregion = relevel(factor(subregion), "Centro Sur")) %>%
  droplevels()
dh <- dc %>% filter(!is.na(t_det))   # hospitalizados con tiempo de deterioro
nrow(dc)
nrow(dh)
