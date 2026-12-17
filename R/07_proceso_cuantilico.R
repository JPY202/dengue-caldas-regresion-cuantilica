# =============================================================================
# Dengue en Caldas, 2015-2024: regresión cuantílica para conteos
# Paso 7. Proceso cuantílico y prueba de Wald de igualdad entre cuantiles
# Autores: Jennyfer Portilla Yela, Jose Esteban Cepeda Zuñiga y Didier Manuel Castro Vasquez
# Se ejecuta desde main.R (abre primero dengue_caldas_rq.Rproj).
# =============================================================================

taus_g <- c(seq(0.1, 0.9, 0.1), 0.95)
proceso <- list(); igualdad <- list()
for (cfg in list(list("deterioro", dh, "t_det", f_det), list("consulta", dc, "t_cons", f_cons))) {
  dd <- cfg[[2]]; X <- model.matrix(cfg[[4]], dd); y <- dd[[cfg[[3]]]]
  b <- boot_conjunto(y, X, taus_g, R = R_PROCESO, m_boot = 5, semilla = 21)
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
