# =============================================================================
# Dengue en Caldas, 2015-2024: el año epidémico 2024 frente a 2015-2023
# Descripción con mapas por subregión y regresión cuantílica para conteos de
# (1) tiempo inicio de síntomas -> consulta y
# (2) tiempo inicio de síntomas -> hospitalización (solo hospitalizados)
#
# Autores: Jennyfer Portilla Yela, Jose Esteban Cepeda Zuñiga,
#          Didier Manuel Castro Vasquez
#
# Datos: Correa, C. (2026). Dengue Surveillance Data from Caldas, Colombia,
#        2015-2024. Mendeley Data, v2. doi:10.17632/7wx8bkpsft.2 (CC BY 4.0)
#        Fuente original: SIVIGILA, Instituto Nacional de Salud.
# Límites: DANE, Marco Geoestadístico Nacional 2018, nivel municipal
#          (copia GeoJSON en github.com/caticoa3/colombia_mapa).
# Método: Machado y Santos Silva (2005), regresión cuantílica para conteos con
#         jittering; IC por bootstrap no paramétrico de percentiles.
# =============================================================================

library(dplyr)
library(tidyr)
library(quantreg)
library(MASS)
library(ggplot2)
library(sf)

# ---- 1. Lectura y preparación --------------------------------------------------
# Ejecutar desde la carpeta raíz del repositorio
dir.create("resultados", showWarnings = FALSE)
ruta <- file.path("data", "Dengue_Caldas_2015_2024_Original_Spanish.csv")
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
library(readxl)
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

# ---- 4. Mapas por subregión ------------------------------------------------------
url_mgn <- "https://raw.githubusercontent.com/caticoa3/colombia_mapa/master/co_2018_MGN_MPIO_POLITICO.geojson"
mpios <- st_read(url_mgn, quiet = TRUE) %>% filter(DPTO_CCDGO == "17")
mpios$subregion <- m2s[sin_tilde(mpios$MPIO_CNMBR)]
subs <- mpios %>% group_by(subregion) %>% summarise(.groups = "drop")

# Mapa de referencia
ggplot(mpios) +
  geom_sf(aes(fill = subregion), colour = "grey55", linewidth = 0.2) +
  geom_sf(data = subs, fill = NA, colour = "black", linewidth = 0.5) +
  geom_sf_text(aes(label = tools::toTitleCase(tolower(MPIO_CNMBR))), size = 2.2) +
  labs(fill = "Subregión") + theme_void()
ggsave(file.path("resultados", "caldas_mapa_referencia_R.png"), width = 7.2, height = 4.4, dpi = 400)

# Tasa por 100.000 hab., percentil 90 del tiempo de consulta y % hospitalizados
mapa_var <- function(var, etiqueta, paleta, trans = "identity") {
  dd <- subs %>% left_join(por_subregion, by = "subregion")
  ggplot(dd) +
    geom_sf(aes(fill = .data[[var]]), colour = "black", linewidth = 0.4) +
    geom_sf_text(aes(label = round(.data[[var]], 1)), size = 2.5) +
    facet_wrap(~ periodo) +
    scale_fill_distiller(palette = paleta, direction = 1, trans = trans, name = etiqueta) +
    theme_void()
}
mapa_var("tasa", "Tasa por\n100.000 hab.", "Blues", "log10")
ggsave(file.path("resultados", "caldas_mapa_tasas_R.png"), width = 7.2, height = 2.6, dpi = 400)

# Tasa anual por subregión, 2015-2024
subs %>% left_join(tasas_anuales, by = "subregion") %>%
  ggplot() + geom_sf(aes(fill = pmax(tasa, 1)), colour = "black", linewidth = 0.3) +
  facet_wrap(~ anio, nrow = 2) +
  scale_fill_distiller(palette = "Blues", direction = 1, trans = "log10", name = "Tasa por\n100.000 hab.") +
  theme_void()
ggsave(file.path("resultados", "caldas_mapas_tasa_anual_R.png"), width = 7.2, height = 3, dpi = 400)
mapa_var("cons_p90", "P90 tiempo de\nconsulta (días)", "Oranges")
ggsave(file.path("resultados", "caldas_mapa_p90_consulta_R.png"), width = 7.2, height = 2.6, dpi = 400)
mapa_var("hosp_pct", "Hospitalizados\n(%)", "Purples")
ggsave(file.path("resultados", "caldas_mapa_hospitalizados_R.png"), width = 7.2, height = 2.6, dpi = 400)

# ---- 5. Regresión cuantílica para conteos ----------------------------------------
f_cons <- ~ periodo + subregion + area + edad_g + sexo + indigena + hosp + alarma
f_det  <- ~ periodo + subregion + area + edad_g + sexo + indigena + alarma + grave
Xc <- model.matrix(f_cons, dc)
Xd <- model.matrix(f_det, dh)

# z = y + U(0,1); t(z; tau) = log(z - tau); se promedian m réplicas
rq_conteo <- function(y, X, tau, m = 50, semilla = 2022) {
  set.seed(semilla)
  B <- sapply(seq_len(m), function(j) {
    z <- y + runif(length(y))
    t <- log(pmax(z - tau, 1e-5))
    suppressWarnings(rq.fit(X, t, tau = tau, method = "br")$coefficients)
  })
  rowMeans(B)
}

taus <- c(0.50, 0.75, 0.90, 0.95)
R <- 200   # réplicas bootstrap (unos 10 minutos en total)

ajustar <- function(y, X, nombre) {
  bind_rows(lapply(taus, function(tau) {
    est <- rq_conteo(y, X, tau, m = 50)
    set.seed(1000 + round(100 * tau))
    bs <- replicate(R, {
      i <- sample.int(nrow(X), replace = TRUE)
      rq_conteo(y[i], X[i, ], tau, m = 10, semilla = sample.int(1e6, 1))
    })
    data.frame(respuesta = nombre, tau = tau, termino = colnames(X), beta = est,
               ee = apply(bs, 1, sd),
               li = apply(bs, 1, quantile, 0.025), ls = apply(bs, 1, quantile, 0.975))
  }))
}

res_rq <- bind_rows(ajustar(dc$t_cons, Xc, "consulta"),
                    ajustar(dh$t_det, Xd, "deterioro")) %>%
  mutate(razon = exp(beta), razon_li = exp(li), razon_ls = exp(ls),
         signif = li > 0 | ls < 0)
res_rq

# ---- 6. Binomial negativa (efecto sobre la media) --------------------------------
nb_c <- glm.nb(update(f_cons, t_cons ~ .), data = dc)
nb_d <- glm.nb(update(f_det, t_det ~ .), data = dh)
tab_nb <- function(f, nombre) {
  ci <- confint.default(f)
  data.frame(respuesta = nombre, termino = names(coef(f)), IRR = exp(coef(f)),
             li = exp(ci[, 1]), ls = exp(ci[, 2]), p = summary(f)$coefficients[, 4])
}
res_nb <- bind_rows(tab_nb(nb_c, "consulta"), tab_nb(nb_d, "deterioro"))
res_nb
write.csv(res_rq, file.path("resultados", "caldas_coeficientes_regresion_cuantilica.csv"), row.names = FALSE)
write.csv(res_nb, file.path("resultados", "caldas_coeficientes_binomial_negativa.csv"), row.names = FALSE)

# ---- 7. Figura: razones por cuantil ----------------------------------------------
fig <- res_rq %>%
  filter(termino %in% c("periodo2024", "subregionMagdalena Caldense", "subregionNorte",
                        "subregionAlto Occidente", "areaRural disperso", "indigena",
                        "edad_gAdulto mayor", "alarma")) %>%
  left_join(res_nb %>% dplyr::select(respuesta, termino, IRR, nb_li = li, nb_ls = ls),
            by = c("respuesta", "termino"))
ggplot(fig, aes(factor(tau), razon)) +
  geom_rect(aes(xmin = -Inf, xmax = Inf, ymin = nb_li, ymax = nb_ls), fill = "grey90") +
  geom_hline(aes(yintercept = IRR), colour = "grey50") +
  geom_hline(yintercept = 1, linetype = 3) +
  geom_pointrange(aes(ymin = razon_li, ymax = razon_ls), colour = "#1f5a99") +
  scale_y_log10() + facet_grid(respuesta ~ termino) +
  labs(x = expression(tau), y = "Razón sobre el cuantil (escala log)") + theme_bw()
ggsave(file.path("resultados", "caldas_figura_razones_R.png"), width = 10, height = 4.5, dpi = 400)

# =============================================================================
# ANÁLISIS ADICIONALES
# =============================================================================

# ---- 8. Curva epidémica mensual y canal endémico (método de cuartiles) ----------
reg_mes <- reg %>%
  mutate(ini = as.Date(paste0(FECHA_INICIO_SINTOMA, "-01")),
         y = as.integer(format(ini, "%Y")), m = as.integer(format(ini, "%m"))) %>%
  filter(y >= 2015, y <= 2024)                       # excluye 2 registros con inicio en 2025
canal <- function(d) {
  cnt <- d %>% count(y, m) %>% complete(y = 2015:2024, m = 1:12, fill = list(n = 0))
  base <- cnt %>% filter(y <= 2023) %>% group_by(m) %>%
    summarise(q1 = quantile(n, .25), mediana = median(n), q3 = quantile(n, .75), .groups = "drop")
  base %>% left_join(cnt %>% filter(y == 2024) %>% dplyr::select(m, obs_2024 = n), by = "m")
}
canal_tab <- bind_rows(
  canal(reg_mes) %>% mutate(unidad = "Caldas"),
  bind_rows(lapply(split(reg_mes, reg_mes$subregion), function(d) canal(d) %>% mutate(unidad = d$subregion[1]))))
canal_tab %>% group_by(unidad) %>%
  summarise(casos_2024 = sum(obs_2024), esperados = sum(mediana), exceso = sum(obs_2024 - mediana),
            meses_sobre_q3 = sum(obs_2024 > q3), mes_pico = m[which.max(obs_2024)])
ggplot(canal_tab, aes(m)) +
  geom_ribbon(aes(ymin = 0, ymax = q1), fill = "#c7e9c0") +
  geom_ribbon(aes(ymin = q1, ymax = mediana), fill = "#fff3b0") +
  geom_ribbon(aes(ymin = mediana, ymax = q3), fill = "#fdd0a2") +
  geom_line(aes(y = obs_2024), colour = "#cb181d") + geom_point(aes(y = obs_2024), colour = "#cb181d", size = 0.8) +
  facet_wrap(~ unidad, scales = "free_y", nrow = 2) +
  scale_x_continuous(breaks = c(1, 4, 7, 10), labels = c("ene", "abr", "jul", "oct")) +
  labs(x = NULL, y = "Registros por mes") + theme_bw()
ggsave(file.path("resultados", "caldas_canal_endemico_R.png"), width = 7.2, height = 3.9, dpi = 400)

# ---- 9. Interacciones: efecto de 2024 por nivel endémico previo y por alarma -----
# Nivel endémico previo según la tasa 2015-2023 (por 100.000): bajo < 30, medio 30-100, alto > 100
nivel_previo <- c("Centro Sur" = "bajo", "Norte" = "bajo", "Alto Oriente" = "bajo",
                  "Alto Occidente" = "medio", "Bajo Occidente" = "medio", "Magdalena Caldense" = "alto")
dc <- dc %>% mutate(nivel = factor(nivel_previo[as.character(subregion)], c("bajo", "medio", "alto")),
                    p24 = as.integer(periodo == "2024"))
dh <- dc %>% filter(!is.na(t_det))

# Ajuste y bootstrap conjunto: el mismo remuestreo para todos los tau
boot_conjunto <- function(y, X, taus, R, m_boot, semilla = 7) {
  est <- sapply(taus, function(tau) rq_conteo(y, X, tau, m = 50))
  set.seed(semilla)
  bs <- array(NA, c(ncol(X), length(taus), R), dimnames = list(colnames(X), taus, NULL))
  for (r in seq_len(R)) {
    i <- sample.int(nrow(X), replace = TRUE); s <- sample.int(1e6, 1)
    for (k in seq_along(taus)) bs[, k, r] <- rq_conteo(y[i], X[i, , drop = FALSE], taus[k], m = m_boot, semilla = s + k)
  }
  dimnames(est) <- list(colnames(X), taus)
  list(est = est, bs = bs)
}
interacciones <- list()
for (cfg in list(list("deterioro", dh, "t_det", f_det, 200), list("consulta", dc, "t_cons", f_cons, 100))) {
  dd <- cfg[[2]]; y <- dd[[cfg[[3]]]]
  for (tipo in c("nivel", "alarma")) {
    fx <- update(cfg[[4]], if (tipo == "nivel") ~ . - periodo + p24:nivel else ~ . + periodo:alarma)
    X <- model.matrix(fx, dd)
    b <- boot_conjunto(y, X, taus, R = cfg[[5]], m_boot = 10, semilla = 11)
    ef <- if (tipo == "nivel") {
      function(B) c(bajo = unname(B["p24:nivelbajo"]), medio = unname(B["p24:nivelmedio"]), alto = unname(B["p24:nivelalto"]))
    } else {
      function(B) c(sin_alarma = unname(B["periodo2024"]), con_alarma = unname(B["periodo2024"] + B["periodo2024:alarma"]))
    }
    for (k in seq_along(taus)) {
      e <- ef(b$est[, k]); bb <- apply(b$bs[, k, ], 2, ef)
      interacciones[[length(interacciones) + 1]] <- data.frame(respuesta = cfg[[1]], interaccion = tipo, grupo = names(e), tau = taus[k],
        razon = exp(e), li = exp(apply(bb, 1, quantile, .025)), ls = exp(apply(bb, 1, quantile, .975)))
    }
  }
}
interacciones <- bind_rows(interacciones)
interacciones
write.csv(interacciones, file.path("resultados", "caldas_interacciones_2024.csv"), row.names = FALSE)

# ---- 10. Proceso cuantílico y prueba de igualdad entre cuantiles ------------------
taus_g <- c(seq(0.1, 0.9, 0.1), 0.95)
proceso <- list(); igualdad <- list()
for (cfg in list(list("deterioro", dh, "t_det", f_det), list("consulta", dc, "t_cons", f_cons))) {
  dd <- cfg[[2]]; X <- model.matrix(cfg[[4]], dd); y <- dd[[cfg[[3]]]]
  b <- boot_conjunto(y, X, taus_g, R = 100, m_boot = 5, semilla = 21)
  for (j in colnames(X)[-1]) {
    proceso[[length(proceso) + 1]] <- data.frame(respuesta = cfg[[1]], termino = j, tau = taus_g, razon = exp(b$est[j, ]),
      li = exp(apply(b$bs[j, , ], 1, quantile, .025)), ls = exp(apply(b$bs[j, , ], 1, quantile, .975)))
    # Wald: H0 beta_tau iguales en todos los tau, con covarianza bootstrap de las diferencias
    D <- b$bs[j, -1, ] - matrix(b$bs[j, 1, ], nrow = length(taus_g) - 1, ncol = dim(b$bs)[3], byrow = TRUE)
    d <- b$est[j, -1] - b$est[j, 1]
    # ginv coincide con solve cuando la covarianza es invertible y evita que el script se detenga con pocas réplicas
    W <- as.numeric(t(d) %*% MASS::ginv(cov(t(D))) %*% d)
    igualdad[[length(igualdad) + 1]] <- data.frame(respuesta = cfg[[1]], termino = j, W = W, gl = length(d),
                                                   p = pchisq(W, length(d), lower.tail = FALSE))
  }
}
proceso <- bind_rows(proceso); igualdad <- bind_rows(igualdad)
igualdad
write.csv(proceso, file.path("resultados", "caldas_proceso_cuantilico.csv"), row.names = FALSE)
write.csv(igualdad, file.path("resultados", "caldas_prueba_igualdad_cuantiles.csv"), row.names = FALSE)

# ---- 11. Sensibilidad ----------------------------------------------------------------
escenarios <- list(
  base            = function(d) d,
  sin_duplicados  = function(d) d %>% filter(!duplicado),
  sin_anios_pocos = function(d) d %>% filter(!anio %in% c(2017, 2018, 2021)),
  hasta_30_dias   = function(d) d,
  ref_2019_2020   = function(d) d %>% filter(anio %in% c(2019, 2020, 2024)))
sensibilidad <- list()
for (es in names(escenarios)) for (cfg in list(list("deterioro", "t_det", f_det), list("consulta", "t_cons", f_cons))) {
  dd <- escenarios[[es]](dc)
  if (cfg[[1]] == "deterioro") dd <- dd %>% filter(!is.na(t_det))
  if (es == "hasta_30_dias") dd <- dd[dd[[cfg[[2]]]] <= 30, ]
  dd <- droplevels(dd); X <- model.matrix(cfg[[3]], dd); q <- qr(X); X <- X[, sort(q$pivot[seq_len(q$rank)]), drop = FALSE]
  b <- boot_conjunto(dd[[cfg[[2]]]], X, c(0.5, 0.95), R = 100, m_boot = 5, semilla = 31)
  for (j in intersect(c("periodo2024", "indigena", "edad_gAdulto mayor", "alarma", "subregionMagdalena Caldense", "subregionNorte"), colnames(X)))
    for (k in 1:2) sensibilidad[[length(sensibilidad) + 1]] <- data.frame(escenario = es, respuesta = cfg[[1]], n = nrow(dd), termino = j,
      tau = c(0.5, 0.95)[k], razon = exp(b$est[j, k]), li = exp(quantile(b$bs[j, k, ], .025)), ls = exp(quantile(b$bs[j, k, ], .975)))
}
sensibilidad <- bind_rows(sensibilidad)
sensibilidad
write.csv(sensibilidad, file.path("resultados", "caldas_sensibilidad.csv"), row.names = FALSE)

# ---- 12. Comparación con GAMLSS para conteos ----------------------------------------
library(gamlss); library(gamlss.dist)
mu_c <- update(f_cons, t_cons ~ .); mu_d <- update(f_det, t_det ~ .)
sig  <- ~ periodo + subregion + edad_g + indigena + alarma
ajustes <- list()
for (cfg in list(list("consulta", dc, mu_c), list("deterioro", dh, mu_d))) {
  dd <- as.data.frame(cfg[[2]][, all.vars(cfg[[3]])])
  for (fam in c("NBI", "PIG", "SICHEL")) for (sm in c("constante", "modelada")) {
    m <- tryCatch(gamlss(cfg[[3]], sigma.formula = if (sm == "modelada") sig else ~ 1, family = fam, data = dd,
                         control = gamlss.control(n.cyc = 200, trace = FALSE)), error = function(e) NULL)
    if (!is.null(m)) ajustes[[paste(cfg[[1]], fam, sm)]] <- m
  }
}
sapply(ajustes, function(m) c(AIC = AIC(m), BIC = GAIC(m, k = log(m$N))))

# Cuantil de Y + U(0,1) bajo una distribución discreta (comparable con el jittering)
qz <- function(fam, par, tau) {
  df <- get(paste0("d", fam)); k <- 0; Fk1 <- 0
  repeat { pk <- do.call(df, c(list(x = k), par)); if (Fk1 + pk >= tau) break; Fk1 <- Fk1 + pk; k <- k + 1 }
  k + (tau - Fk1) / pk
}
ref <- data.frame(periodo = factor("2015-2023", levels(dc$periodo)), subregion = factor("Centro Sur", levels(dc$subregion)),
  area = factor("Cabecera municipal", levels(dc$area)), edad_g = factor("Adultez", levels(dc$edad_g)),
  sexo = factor("F", levels(dc$sexo)), indigena = 0L, hosp = 0L, alarma = 0L, grave = 0L)
cambios <- list(periodo2024 = function(p) { p$periodo[] <- "2024"; p }, indigena = function(p) { p$indigena <- 1L; p },
  `edad_gAdulto mayor` = function(p) { p$edad_g[] <- "Adulto mayor"; p }, alarma = function(p) { p$alarma <- 1L; p },
  `subregionMagdalena Caldense` = function(p) { p$subregion[] <- "Magdalena Caldense"; p },
  subregionNorte = function(p) { p$subregion[] <- "Norte"; p })
comparacion <- list()
for (rv in c("consulta", "deterioro")) {
  muf <- if (rv == "consulta") mu_c else mu_d; dd <- if (rv == "consulta") dc else dh
  dd2 <- as.data.frame(dd[, all.vars(muf)]); covs <- all.vars(muf)[-1]
  for (mod in c("NBI constante", "SICHEL modelada")) {
    m <- ajustes[[paste(rv, mod)]]; fam <- m$family[1]
    for (tm in names(cambios)) {
      nd <- rbind(ref, cambios[[tm]](ref))[, covs]
      pa <- predictAll(m, newdata = nd, data = dd2, type = "response")
      pars <- lapply(1:2, function(i) { l <- list(mu = pa$mu[i]); if (!is.null(pa$sigma)) l$sigma <- pa$sigma[i]; if (!is.null(pa$nu)) l$nu <- pa$nu[i]; l })
      for (tau in taus) comparacion[[length(comparacion) + 1]] <- data.frame(respuesta = rv, modelo = paste("GAMLSS", mod), termino = tm, tau = tau,
          razon = (qz(fam, pars[[2]], tau) - tau) / (qz(fam, pars[[1]], tau) - tau))
    }
  }
}
comparacion <- bind_rows(res_rq %>% filter(termino %in% names(cambios)) %>%
                           transmute(respuesta, modelo = "Regresión cuantílica", termino, tau, razon),
                         bind_rows(comparacion))
comparacion %>% tidyr::pivot_wider(names_from = modelo, values_from = razon)
write.csv(comparacion, file.path("resultados", "caldas_comparacion_qr_gamlss.csv"), row.names = FALSE)
