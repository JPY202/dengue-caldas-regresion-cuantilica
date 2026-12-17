# =============================================================================
# Dengue en Caldas, 2015-2024: regresión cuantílica para conteos
# Funciones: regresión cuantílica para conteos y bootstrap conjunto
# Autores: Jennyfer Portilla Yela, Jose Esteban Cepeda Zuñiga y Didier Manuel Castro Vasquez
# Se ejecuta desde main.R (abre primero dengue_caldas_rq.Rproj).
# =============================================================================

# z = y + U(0,1); t(z; tau) = log(z - tau); se promedian m réplicas de jittering
rq_conteo <- function(y, X, tau, m = 50, semilla = 2022) {
  set.seed(semilla)
  B <- sapply(seq_len(m), function(j) {
    z <- y + runif(length(y))
    t <- log(pmax(z - tau, 1e-5))
    suppressWarnings(rq.fit(X, t, tau = tau, method = "br")$coefficients)
  })
  rowMeans(B)
}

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
