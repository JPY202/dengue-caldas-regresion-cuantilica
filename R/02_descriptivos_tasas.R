# =============================================================================
# Dengue en Caldas, 2015-2024: regresión cuantílica para conteos
# Paso 2. Descriptivos y tasas por 100.000 habitantes (proyecciones DANE)
# Autores: Jennyfer Portilla Yela, Jose Esteban Cepeda Zuñiga y Didier Manuel Castro Vasquez
# Se ejecuta desde main.R (abre primero dengue_caldas_rq.Rproj).
# =============================================================================

# ---- 2. Descriptivos -------------------------------------------------------------
table(dc$subregion, dc$periodo)
prop.table(table(dc$periodo, dc$hosp), 1)
cuantiles <- function(x) quantile(x, c(.25, .5, .75, .9, .95), na.rm = TRUE)
tapply(dc$t_cons, dc$periodo, cuantiles)
tapply(dh$t_det, dh$periodo, cuantiles)

por_subregion <- dc %>%
  group_by(subregion, periodo) %>%
  summarise(n = n(), cons_p50 = median(t_cons), cons_p90 = quantile(t_cons, .9),
            hosp_pct = 100 * mean(hosp), .groups = "drop") %>%
  mutate(registros_anuales = ifelse(periodo == "2024", n, n / 9))
por_subregion

por_anio <- dc %>%
  group_by(anio) %>%
  summarise(n = n(), hosp_pct = 100 * mean(hosp),
            cons_p50 = median(t_cons), cons_p75 = quantile(t_cons, .75), cons_p90 = quantile(t_cons, .9),
            det_p50 = median(t_det, na.rm = TRUE), det_p90 = quantile(t_det, .9, na.rm = TRUE))
por_anio

# ---- 3. Población y tasas por 100.000 habitantes ---------------------------------
# Proyecciones municipales del DANE por área (CNPV 2018):
#   data/DCD-area-proypoblacion-Mun-2005-2017_VP.xlsx  (hoja NuevaMpal, encabezado en la fila 12)
#   data/PPED-AreaMun-2018-2042_VP.xlsx                (hoja PobMunicipalxÁrea, encabezado en la fila 8)
p1 <- read_excel(file.path("data", "DCD-area-proypoblacion-Mun-2005-2017_VP.xlsx"), sheet = 1, skip = 11)
p2 <- read_excel(file.path("data", "PPED-AreaMun-2018-2042_VP.xlsx"), sheet = "PobMunicipalxÁrea", skip = 7)
names(p1)[names(p1) == "Población"] <- "pob"
names(p2)[names(p2) == "TOTAL"] <- "pob"
pob <- bind_rows(p1 %>% dplyr::select(DP, MPIO, MPIO_NOM = DPMP, anio = `AÑO`, area_geo = `ÁREA GEOGRÁFICA`, pob),
                 p2 %>% dplyr::select(DP, MPIO, MPIO_NOM = DPMP, anio = `AÑO`, area_geo = `ÁREA GEOGRÁFICA`, pob)) %>%
  filter(DP == "17", !is.na(anio)) %>%
  mutate(anio = as.integer(anio), pob = as.numeric(pob)) %>%
  filter(anio >= 2015, anio <= 2024)

sin_tilde <- function(x) toupper(chartr("ÁÉÍÓÚÜÑáéíóúüñ", "AEIOUUNaeiouun", trimws(x)))
subregiones <- list(
  "Alto Occidente"     = c("FILADELFIA", "LA MERCED", "MARMATO", "RIOSUCIO", "SUPIA"),
  "Alto Oriente"       = c("MANZANARES", "MARQUETALIA", "MARULANDA", "PENSILVANIA"),
  "Bajo Occidente"     = c("ANSERMA", "BELALCAZAR", "RISARALDA", "SAN JOSE", "VITERBO"),
  "Centro Sur"         = c("CHINCHINA", "MANIZALES", "NEIRA", "PALESTINA", "VILLAMARIA"),
  "Magdalena Caldense" = c("LA DORADA", "NORCASIA", "SAMANA", "VICTORIA"),
  "Norte"              = c("AGUADAS", "ARANZAZU", "PACORA", "SALAMINA"))
m2s <- setNames(rep(names(subregiones), lengths(subregiones)), unlist(subregiones))
pob$subregion <- m2s[sin_tilde(pob$MPIO_NOM)]

# Numerador: todos los registros con subregión de ocurrencia
reg <- cd %>% filter(!is.na(subregion), subregion != "")
tasas_anuales <- reg %>% count(subregion, anio, name = "casos") %>%
  right_join(pob %>% filter(area_geo == "Total") %>% group_by(subregion, anio) %>%
               summarise(pob = sum(pob), .groups = "drop"), by = c("subregion", "anio")) %>%
  mutate(casos = coalesce(casos, 0L), tasa = 1e5 * casos / pob)
tasas_periodo <- tasas_anuales %>%
  mutate(periodo = ifelse(anio == 2024, "2024", "2015-2023")) %>%
  group_by(subregion, periodo) %>%
  summarise(casos = sum(casos), persona_anios = sum(pob), .groups = "drop") %>%
  mutate(tasa = 1e5 * casos / persona_anios)   # 2015-2023: tasa promedio anual
tasas_periodo

tasa_caldas <- reg %>% count(anio, name = "casos") %>%
  left_join(pob %>% filter(area_geo == "Total") %>% group_by(anio) %>% summarise(pob = sum(pob)), by = "anio") %>%
  mutate(tasa = 1e5 * casos / pob)
tasa_caldas

# Tasas por área: cabecera frente a centros poblados y rural disperso
tasas_area <- reg %>%
  mutate(area2 = ifelse(UBI_RESIDEN == "Cabecera municipal", "Cabecera", "Centro poblado y rural disperso"),
         periodo = ifelse(anio == 2024, "2024", "2015-2023")) %>%
  count(area2, periodo, name = "casos") %>%
  left_join(pob %>% filter(area_geo != "Total") %>%
              mutate(area2 = ifelse(area_geo == "Cabecera Municipal", "Cabecera", "Centro poblado y rural disperso"),
                     periodo = ifelse(anio == 2024, "2024", "2015-2023")) %>%
              group_by(area2, periodo) %>% summarise(persona_anios = sum(pob), .groups = "drop"),
            by = c("area2", "periodo")) %>%
  mutate(tasa = 1e5 * casos / persona_anios)
tasas_area

por_subregion <- por_subregion %>%
  left_join(tasas_periodo %>% dplyr::select(subregion, periodo, tasa), by = c("subregion", "periodo"))

# ---- Tablas guardadas --------------------------------------------------------------
write.csv(tasa_caldas, file.path("resultados", "caldas_tasas_anuales_departamento.csv"), row.names = FALSE)
write.csv(tasas_anuales, file.path("resultados", "caldas_tasas_anuales_subregion.csv"), row.names = FALSE)
write.csv(tasas_area, file.path("resultados", "caldas_tasas_area_periodo.csv"), row.names = FALSE)
write.csv(por_subregion, file.path("resultados", "caldas_subregion_por_periodo.csv"), row.names = FALSE)
write.csv(por_anio, file.path("resultados", "caldas_resumen_por_anio.csv"), row.names = FALSE)

# Cuadro 1: características por periodo, n (%), y cuantiles de los tiempos
n_pct <- function(x) sprintf("%d (%.1f)", sum(x), 100 * mean(x))
cuadro1 <- bind_rows(lapply(split(dc, dc$periodo), function(d) {
  q <- function(v) { v <- v[!is.na(v)]; paste0(quantile(v, .5), " (", quantile(v, .75), "; ",
                                              quantile(v, .9), "; ", quantile(v, .95), ")") }
  tibble(caracteristica = c("Registros",
           paste("Subregión:", c("Magdalena Caldense", "Centro Sur", "Alto Occidente", "Bajo Occidente", "Norte", "Alto Oriente")),
           paste("Área:", c("Cabecera municipal", "Centro poblado", "Rural disperso")),
           paste("Edad:", c("Primera infancia", "Infancia", "Adolescencia", "Juventud", "Adultez", "Adulto mayor")),
           "Sexo femenino", "Etnia indígena", "Al menos un signo de alarma", "Hospitalizado", "Dengue grave",
           "Días síntomas-consulta: mediana (p75; p90; p95)", "Días síntomas-hospitalización: mediana (p75; p90; p95)"),
         valor = c(as.character(nrow(d)),
           sapply(c("Magdalena Caldense", "Centro Sur", "Alto Occidente", "Bajo Occidente", "Norte", "Alto Oriente"),
                  function(s) n_pct(d$subregion == s)),
           sapply(c("Cabecera municipal", "Centro poblado", "Rural disperso"), function(a) n_pct(d$UBI_RESIDEN == a)),
           sapply(c("Primera infancia", "Infancia", "Adolescencia", "Juventud", "Adultez", "Adulto mayor"),
                  function(e) n_pct(d$GRUPO_ETAREO == e)),
           n_pct(d$SEXO == "F"), n_pct(d$indigena == 1), n_pct(d$alarma == 1), n_pct(d$hosp == 1), n_pct(d$grave == 1),
           q(d$t_cons), q(d$t_det)),
         periodo = as.character(d$periodo[1]))
})) %>% pivot_wider(names_from = periodo, values_from = valor)
write.csv(cuadro1, file.path("resultados", "caldas_cuadro1_por_periodo.csv"), row.names = FALSE)
