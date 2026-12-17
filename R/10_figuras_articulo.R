# =============================================================================
# Dengue en Caldas, 2015-2024: regresión cuantílica para conteos
# Paso 10. Figuras del artículo (600 dpi, ancho de 153 mm)
# Autores: Jennyfer Portilla Yela, Jose Esteban Cepeda Zuñiga y Didier Manuel Castro Vasquez
# Se ejecuta desde main.R, después de los pasos 1 a 9.
# =============================================================================

dir.create(file.path("resultados", "figuras_articulo"), showWarnings = FALSE)
fig <- function(n) file.path("resultados", "figuras_articulo", n)
ancho <- 153 / 25.4   # pulgadas
tema <- theme_bw(base_size = 9) + theme(panel.grid.minor = element_blank(), strip.background = element_blank())

# Figura 1. Municipios y subregiones (mapa de referencia del paso 3)
if (exists("mpios")) {
  ggplot(mpios) +
    geom_sf(aes(fill = subregion), colour = "grey55", linewidth = 0.2) +
    geom_sf(data = subs, fill = NA, colour = "black", linewidth = 0.5) +
    geom_sf_text(aes(label = tools::toTitleCase(tolower(MPIO_CNMBR))), size = 1.8) +
    labs(fill = "Subregión", x = NULL, y = NULL) + theme_void(base_size = 9)
  ggsave(fig("Figura1.png"), width = ancho, height = 3.9, dpi = 600, bg = "white")

  # Figura 2. Tasa, P90 del tiempo hasta la consulta y % hospitalizados, por periodo
  dd <- subs %>% left_join(por_subregion, by = "subregion")
  panel <- function(var, etiqueta, paleta, trans = "identity", dig = 0) {
    ggplot(dd) + geom_sf(aes(fill = .data[[var]]), colour = "black", linewidth = 0.3) +
      geom_sf_text(aes(label = round(.data[[var]], dig)), size = 2.1) + facet_wrap(~ periodo) +
      scale_fill_distiller(palette = paleta, direction = 1, trans = trans, name = etiqueta) +
      theme_void(base_size = 8) + theme(legend.key.height = unit(0.35, "cm"), legend.title = element_text(size = 7),
                                     plot.margin = margin(2, 12, 2, 2))
  }
  g <- gridExtra::arrangeGrob(panel("tasa", "Tasa por\n100.000\nhab.", "Blues", "log10"),
                              panel("cons_p90", "P90 síntomas\na consulta\n(días)", "Oranges"),
                              panel("hosp_pct", "Hospitali-\nzados (%)", "Purples"), ncol = 1)
  ggsave(fig("Figura2.png"), g, width = ancho, height = 6.6, dpi = 600, bg = "white")

  # Figura suplementaria S1. Tasa anual por subregión
  ta <- tasa_caldas %>% transmute(anio, rotulo = paste0(anio, ": ", round(tasa)))
  subs %>% left_join(tasas_anuales, by = "subregion") %>% left_join(ta, by = "anio") %>%
    ggplot() + geom_sf(aes(fill = pmax(tasa, 1)), colour = "black", linewidth = 0.25) +
    facet_wrap(~ rotulo, nrow = 2) +
    scale_fill_distiller(palette = "Blues", direction = 1, trans = "log10", name = "Tasa por\n100.000 hab.") +
    theme_void(base_size = 8)
  ggsave(fig("FiguraS1.png"), width = ancho, height = 2.8, dpi = 600, bg = "white")
}

# Figura 3. Canal endémico (paso 5)
file.copy(file.path("resultados", "caldas_canal_endemico_R.png"), fig("Figura3.png"), overwrite = TRUE)

# Figura 4. (a) tasa anual; (b) % hospitalizados; (c, d) percentiles de los tiempos por año
anual <- tasa_caldas %>% left_join(dc %>% group_by(anio) %>% summarise(hosp_pct = 100 * mean(hosp)), by = "anio")
ga <- ggplot(anual, aes(anio, tasa)) +
  geom_col(fill = "#9ecae1", width = 0.7) +
  scale_y_log10(breaks = c(1, 10, 100, 1000), labels = c("1", "10", "100", "1.000")) +
  scale_x_continuous(breaks = c(2015, 2018, 2021, 2024)) +
  labs(x = NULL, y = "Tasa por 100.000 hab. (escala log)", title = "a  Tasa anual") + tema
gb <- ggplot(anual, aes(anio, hosp_pct)) +
  geom_line(colour = "#6a51a3") + geom_point(colour = "#6a51a3", size = 1.2) +
  scale_y_continuous(limits = c(0, 100)) + scale_x_continuous(breaks = c(2015, 2018, 2021, 2024)) +
  labs(x = NULL, y = "Hospitalizados (%)", title = "b  Hospitalización") + tema
pct <- function(d, v, titulo) {
  d %>% group_by(anio) %>%
    summarise(n = sum(!is.na(.data[[v]])), p50 = quantile(.data[[v]], .5, type = 1, na.rm = TRUE),
              p75 = quantile(.data[[v]], .75, type = 1, na.rm = TRUE), p90 = quantile(.data[[v]], .9, type = 1, na.rm = TRUE)) %>%
    pivot_longer(c(p50, p75, p90), names_to = "percentil", values_to = "dias") %>%
    mutate(pocos = n < 110) %>%   # símbolo abierto: año con menos de 110 registros
    ggplot(aes(anio, dias, colour = percentil)) + geom_line() +
    geom_point(aes(shape = pocos), size = 1.4, fill = "white", show.legend = FALSE) +
    scale_shape_manual(values = c(`FALSE` = 16, `TRUE` = 21)) +
    scale_colour_manual(values = c(p50 = "#08519c", p75 = "#6baed6", p90 = "#e6550d"), name = NULL) +
    scale_x_continuous(breaks = c(2015, 2018, 2021, 2024)) + scale_y_continuous(limits = c(0, NA)) +
    labs(x = NULL, y = "Días", title = titulo) + tema + theme(legend.position = "bottom")
}
g4 <- gridExtra::arrangeGrob(ga, gb, pct(dc, "t_cons", "c  Síntomas a consulta"),
                             pct(dh, "t_det", "d  Síntomas a hospitalización"), nrow = 2)
ggsave(fig("Figura4.png"), g4, width = ancho, height = 4.6, dpi = 600, bg = "white")

# Figura 5. Razones de la regresión cuantílica frente a la binomial negativa (paso 4)
resp <- c(consulta = "Síntomas a consulta", deterioro = "Síntomas a hospitalización")
res_nb <- read.csv(file.path("resultados", "caldas_coeficientes_binomial_negativa.csv"), check.names = FALSE)
sel5 <- c(periodo2024 = "2024 vs 2015-2023", `subregionMagdalena Caldense` = "Magdalena C. vs Centro Sur",
          subregionNorte = "Norte vs Centro Sur", `subregionAlto Occidente` = "Alto Occidente vs Centro Sur",
          `areaRural disperso` = "Rural disperso vs cabecera", indigena = "Indígena vs otra",
          `edad_gAdulto mayor` = "Adulto mayor vs adultez", alarma = "Con vs sin alarma")
f5 <- res_rq %>% filter(termino %in% names(sel5)) %>%
  left_join(res_nb %>% dplyr::select(respuesta, termino, IRR, nb_li = li, nb_ls = ls), by = c("respuesta", "termino")) %>%
  mutate(termino = factor(sel5[termino], sel5), respuesta = factor(resp[respuesta], resp))
ggplot(f5, aes(factor(tau), razon)) +
  geom_rect(aes(xmin = -Inf, xmax = Inf, ymin = nb_li, ymax = nb_ls), fill = "grey90") +
  geom_hline(aes(yintercept = IRR), colour = "grey50") +
  geom_hline(yintercept = 1, linetype = "dotted") +
  geom_pointrange(aes(ymin = razon_li, ymax = razon_ls), colour = "#08519c", size = 0.2) +
  scale_x_discrete(labels = c("0,50", "0,75", "0,90", "0,95")) +
  scale_y_log10(breaks = c(0.6, 0.8, 1, 1.5, 2, 3)) +
  facet_grid(respuesta ~ termino, labeller = label_wrap_gen(12)) +
  labs(x = expression("Cuantil (" * tau * ")"), y = "Razón sobre el cuantil (escala log)") +
  tema + theme(axis.text.x = element_text(angle = 90, vjust = 0.5, size = 6))
ggsave(fig("Figura5.png"), width = ancho, height = 4.2, dpi = 600, bg = "white")

# Figura 6. Proceso cuantílico con la prueba de Wald (paso 7)
sel <- c(periodo2024 = "2024 vs 2015-2023", indigena = "Indígena vs otra",
         `edad_gAdulto mayor` = "Adulto mayor vs adultez", alarma = "Con vs sin alarma")
pr <- proceso %>% filter(termino %in% names(sel)) %>%
  mutate(termino = factor(sel[termino], sel), respuesta = factor(resp[respuesta], resp))
pv <- igualdad %>% filter(termino %in% names(sel)) %>%
  mutate(termino = factor(sel[termino], sel), respuesta = factor(resp[respuesta], resp),
         rot = ifelse(p < 0.001, "p < 0,001", paste0("p = ", formatC(p, format = "f", digits = 3, decimal.mark = ","))))
ggplot(pr, aes(tau, razon)) + geom_hline(yintercept = 1, linetype = "dotted") +
  geom_ribbon(aes(ymin = li, ymax = ls), fill = "#9ecae1", alpha = 0.6) +
  geom_line(colour = "#08519c") + geom_point(colour = "#08519c", size = 1) +
  geom_text(data = pv, aes(x = 0.1, y = 3, label = rot), hjust = 0, size = 2.5) +
  facet_grid(respuesta ~ termino) + scale_y_log10(breaks = c(0.6, 0.8, 1, 1.5, 2, 3)) +
  labs(x = expression("Cuantil (" * tau * ")"), y = "Razón sobre el cuantil (escala log)") + tema
ggsave(fig("Figura6.png"), width = ancho, height = 3.8, dpi = 600, bg = "white")

# Figura 7. Regresión cuantílica frente a GAMLSS (paso 9)
sel7 <- c(sel, `subregionMagdalena Caldense` = "Magdalena C. vs Centro Sur", subregionNorte = "Norte vs Centro Sur")
qr <- res_rq %>% filter(termino %in% names(sel7)) %>%
  mutate(termino = factor(sel7[termino], sel7), respuesta = factor(resp[respuesta], resp))
gm <- comparacion %>% filter(modelo != "Regresión cuantílica") %>%
  mutate(modelo = ifelse(modelo == "GAMLSS NBI constante", "GAMLSS binomial negativa", "GAMLSS de menor AIC")) %>%
  mutate(termino = factor(sel7[termino], sel7), respuesta = factor(resp[respuesta], resp))
ggplot() + geom_hline(yintercept = 1, linetype = "dotted") +
  geom_line(data = gm, aes(factor(tau), razon, group = modelo, colour = modelo, linetype = modelo)) +
  geom_pointrange(data = qr, aes(factor(tau), razon, ymin = razon_li, ymax = razon_ls),
                  colour = "#08519c", size = 0.2) +   # puntos e IC 95 %: regresión cuantílica
  scale_colour_manual(values = c("GAMLSS binomial negativa" = "grey45", "GAMLSS de menor AIC" = "#e6550d"), name = NULL) +
  scale_linetype_manual(values = c("GAMLSS binomial negativa" = "dashed", "GAMLSS de menor AIC" = "solid"), name = NULL) +
  scale_x_discrete(labels = c("0,50", "0,75", "0,90", "0,95")) +
  facet_grid(respuesta ~ termino, labeller = label_wrap_gen(14)) + scale_y_log10(breaks = c(0.6, 0.8, 1, 1.5, 2, 3)) +
  labs(x = expression("Cuantil (" * tau * ")"), y = "Razón sobre el cuantil (escala log)") +
  tema + theme(legend.position = "top", axis.text.x = element_text(angle = 90, vjust = 0.5, size = 6.5))
ggsave(fig("Figura7.png"), width = ancho, height = 4.2, dpi = 600, bg = "white")
