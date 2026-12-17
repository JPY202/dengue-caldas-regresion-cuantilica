# =============================================================================
# Dengue en Caldas, 2015-2024: regresión cuantílica para conteos
# Paso 8. Análisis de sensibilidad
# Autores: Jennyfer Portilla Yela, Jose Esteban Cepeda Zuñiga y Didier Manuel Castro Vasquez
# Se ejecuta desde main.R (abre primero dengue_caldas_rq.Rproj).
# =============================================================================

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
  b <- boot_conjunto(dd[[cfg[[2]]]], X, c(0.5, 0.95), R = R_SENS, m_boot = 5, semilla = 31)
  for (j in intersect(c("periodo2024", "indigena", "edad_gAdulto mayor", "alarma", "subregionMagdalena Caldense", "subregionNorte"), colnames(X)))
    for (k in 1:2) sensibilidad[[length(sensibilidad) + 1]] <- data.frame(escenario = es, respuesta = cfg[[1]], n = nrow(dd), termino = j,
      tau = c(0.5, 0.95)[k], razon = exp(b$est[j, k]), li = exp(quantile(b$bs[j, k, ], .025)), ls = exp(quantile(b$bs[j, k, ], .975)))
}
sensibilidad <- bind_rows(sensibilidad)
sensibilidad
write.csv(sensibilidad, file.path("resultados", "caldas_sensibilidad.csv"), row.names = FALSE)
