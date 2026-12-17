# =============================================================================
# Dengue en Caldas, 2015-2024: regresión cuantílica para conteos
# Paso 5. Curva epidémica mensual y canal endémico (método de cuartiles)
# Autores: Jennyfer Portilla Yela, Jose Esteban Cepeda Zuñiga y Didier Manuel Castro Vasquez
# Se ejecuta desde main.R (abre primero dengue_caldas_rq.Rproj).
# =============================================================================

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
ggsave(file.path("resultados", "caldas_canal_endemico_R.png"), width = 7.2, height = 3.9, dpi = 600)
write.csv(canal_tab, file.path("resultados", "caldas_canal_endemico.csv"), row.names = FALSE)
