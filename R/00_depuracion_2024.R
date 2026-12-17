# =============================================================================
# Dengue en Caldas, 2015-2024: regresión cuantílica para conteos
# Paso 0. Depuración de los registros de 2024
# Autores: Jennyfer Portilla Yela, Jose Esteban Cepeda Zuñiga y Didier Manuel Castro Vasquez
#
# La base de Mendeley (Correa, 2026) coincide en el número de registros por año con los
# microdatos nacionales de SIVIGILA (eventos 210 y 220, Caldas como departamento
# de procedencia) en 2015-2023, salvo 2018 (49 frente a 47), pero en 2024 trae 4.828 registros frente a 2.668.
# Este paso conserva de 2024 solo los registros de Mendeley que tienen pareja en
# la base nacional, emparejando uno a uno por edad (años), sexo, mes de inicio de
# síntomas, días hasta la consulta y hospitalización.
# Entradas: data/Dengue_Caldas_2015_2024_Mendeley_original.csv
#           data/sivigila_nacional_caldas_2024.csv
# Salida:   data/Dengue_Caldas_2015_2024_depurada.csv
# =============================================================================

men <- read.csv(file.path("data", "Dengue_Caldas_2015_2024_Mendeley_original.csv"),
                fileEncoding = "UTF-8", check.names = FALSE, stringsAsFactors = FALSE,
                colClasses = "character", na.strings = character(0))
nac <- read.csv(file.path("data", "sivigila_nacional_caldas_2024.csv"),
                colClasses = "character", na.strings = c("", "NA"))

fecha <- function(x) as.Date(sub(" .*$", "", x), format = "%d/%m/%Y")
nac$ini  <- fecha(nac$INI_SIN)
nac$clave <- paste(ifelse(nac$UNI_MED == "1", as.integer(nac$EDAD), 0L), nac$SEXO,
                   format(nac$ini, "%Y-%m"),
                   as.integer(fecha(nac$FEC_CON) - nac$ini),
                   c("1" = "SI", "2" = "NO")[nac$PAC_HOS], sep = "|")
disp <- table(nac$clave)   # registros nacionales disponibles por clave

men$clave <- paste(as.integer(men$EDAD), men$SEXO, men$FECHA_INICIO_SINTOMA,
                   as.integer(men$`TIEMPO DE CONSULTA`), men$HOSPITALIZADO, sep = "|")
es24 <- men$`AÑO` == "2024"
orden <- ave(seq_len(nrow(men)), men$clave, es24, FUN = seq_along)   # orden dentro de la clave
n_disp <- as.integer(disp[men$clave]); n_disp[is.na(n_disp)] <- 0L
men$en_base_nacional <- !es24 | orden <= n_disp

cat("2024 en Mendeley:", sum(es24), "| con pareja nacional:", sum(es24 & men$en_base_nacional),
    "| base nacional:", nrow(nac), "\n")
dep <- men[men$en_base_nacional, setdiff(names(men), c("clave", "en_base_nacional"))]
write.csv(dep, file.path("data", "Dengue_Caldas_2015_2024_depurada.csv"), row.names = FALSE,
          fileEncoding = "UTF-8", na = "")
