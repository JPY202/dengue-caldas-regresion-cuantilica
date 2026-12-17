# =============================================================================
# Dengue en Caldas, 2015-2024: regresión cuantílica para conteos
# Paso 3. Mapas por subregión (MGN 2018 del DANE; requiere internet)
# Autores: Jennyfer Portilla Yela, Jose Esteban Cepeda Zuñiga y Didier Manuel Castro Vasquez
# Se ejecuta desde main.R (abre primero dengue_caldas_rq.Rproj).
# =============================================================================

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
ggsave(file.path("resultados", "caldas_mapa_referencia_R.png"), width = 7.2, height = 4.4, dpi = 600)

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
ggsave(file.path("resultados", "caldas_mapa_tasas_R.png"), width = 7.2, height = 2.6, dpi = 600)

# Tasa anual por subregión, 2015-2024
subs %>% left_join(tasas_anuales, by = "subregion") %>%
  ggplot() + geom_sf(aes(fill = pmax(tasa, 1)), colour = "black", linewidth = 0.3) +
  facet_wrap(~ anio, nrow = 2) +
  scale_fill_distiller(palette = "Blues", direction = 1, trans = "log10", name = "Tasa por\n100.000 hab.") +
  theme_void()
ggsave(file.path("resultados", "caldas_mapas_tasa_anual_R.png"), width = 7.2, height = 3, dpi = 600)
mapa_var("cons_p90", "P90 tiempo de\nconsulta (días)", "Oranges")
ggsave(file.path("resultados", "caldas_mapa_p90_consulta_R.png"), width = 7.2, height = 2.6, dpi = 600)
mapa_var("hosp_pct", "Hospitalizados\n(%)", "Purples")
ggsave(file.path("resultados", "caldas_mapa_hospitalizados_R.png"), width = 7.2, height = 2.6, dpi = 600)
