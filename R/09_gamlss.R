# =============================================================================
# Dengue en Caldas, 2015-2024: regresión cuantílica para conteos
# Paso 9. Comparación con GAMLSS para conteos
# Autores: Jennyfer Portilla Yela, Jose Esteban Cepeda Zuñiga y Didier Manuel Castro Vasquez
# Se ejecuta desde main.R (abre primero dengue_caldas_rq.Rproj).
# =============================================================================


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
# Criterios de información; los modelos que fallan quedan fuera y se informa si no convergieron
criterios <- bind_rows(lapply(names(ajustes), function(n) { m <- ajustes[[n]]
  data.frame(modelo = n, AIC = AIC(m), BIC = GAIC(m, k = log(m$N)), convergio = m$converged) }))
fallidos <- setdiff(as.vector(outer(c("consulta", "deterioro"), as.vector(outer(c("NBI", "PIG", "SICHEL"), c("constante", "modelada"), paste)), paste)), names(ajustes))
criterios <- bind_rows(criterios, data.frame(modelo = fallidos, AIC = NA, BIC = NA, convergio = FALSE))
criterios
write.csv(criterios, file.path("resultados", "caldas_criterios_gamlss.csv"), row.names = FALSE)
# Para comparar con la regresión cuantílica: binomial negativa con dispersión constante y el modelo
# de menor AIC entre los que convergieron
mejor <- sapply(c("consulta", "deterioro"), function(rv) {
  cc <- criterios %>% filter(startsWith(modelo, rv), convergio) %>% arrange(AIC)
  sub(paste0(rv, " "), "", cc$modelo[1]) })
mejor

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
  for (mod in unique(c("NBI constante", mejor[[rv]]))) {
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
