# =============================================================================
# Dengue en Caldas, 2015-2024: regresión cuantílica para conteos
# Paso 4. Regresión cuantílica para conteos y binomial negativa
# Autores: Jennyfer Portilla Yela, Jose Esteban Cepeda Zuñiga y Didier Manuel Castro Vasquez
# Se ejecuta desde main.R (abre primero dengue_caldas_rq.Rproj).
# =============================================================================

# ---- 5. Regresión cuantílica para conteos ----------------------------------------
f_cons <- ~ periodo + subregion + area + edad_g + sexo + indigena + hosp + alarma
f_det  <- ~ periodo + subregion + area + edad_g + sexo + indigena + alarma + grave
Xc <- model.matrix(f_cons, dc)
Xd <- model.matrix(f_det, dh)

taus <- c(0.50, 0.75, 0.90, 0.95)
R <- R_BOOT   # réplicas bootstrap (200 en el artículo; ver main.R)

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
ggsave(file.path("resultados", "caldas_figura_razones_R.png"), width = 10, height = 4.5, dpi = 600)
