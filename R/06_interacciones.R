# =============================================================================
# Dengue en Caldas, 2015-2024: regresión cuantílica para conteos
# Paso 6. Interacciones: efecto de 2024 por nivel endémico previo y por signos de alarma
# Autores: Jennyfer Portilla Yela, Jose Esteban Cepeda Zuñiga y Didier Manuel Castro Vasquez
# Se ejecuta desde main.R (abre primero dengue_caldas_rq.Rproj).
# =============================================================================

# Nivel endémico previo según la tasa 2015-2023 (por 100.000): bajo < 30, medio 30-100, alto > 100
nivel_previo <- c("Centro Sur" = "bajo", "Norte" = "bajo", "Alto Oriente" = "bajo",
                  "Alto Occidente" = "medio", "Bajo Occidente" = "medio", "Magdalena Caldense" = "alto")
dc <- dc %>% mutate(nivel = factor(nivel_previo[as.character(subregion)], c("bajo", "medio", "alto")),
                    p24 = as.integer(periodo == "2024"))
dh <- dc %>% filter(!is.na(t_det))

interacciones <- list()
for (cfg in list(list("deterioro", dh, "t_det", f_det, R_INTER_HOSP), list("consulta", dc, "t_cons", f_cons, R_INTER_CONS))) {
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
