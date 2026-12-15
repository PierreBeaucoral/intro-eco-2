# telecharger_mobilites.R · CM 9, « Biens, capitaux, travail : trois mobilités ».
# Télécharge trois séries de la Banque mondiale (World Development Indicators, API publique),
# agrégat Monde (WLD), et écrit data/cm9/mobilites_monde_1970_2024.csv.
# Usage, depuis la racine du projet :  Rscript data/cm9/telecharger_mobilites.R
# Les trois séries ne sont pas modifiées ; seule la fusion par année est faite.
options(HTTPUserAgent = "cours-economie-L1/1.0")
series <- c(commerce_pct_pib = "NE.TRD.GNFS.ZS",       # exportations + importations de biens et services, % du PIB
            ide_pct_pib      = "BX.KLT.DINV.WD.GD.ZS", # IDE, entrées nettes, % du PIB
            migrants_pct_pop = "SM.POP.TOTL.ZS")       # stock de migrants internationaux, % de la population
lire <- function(code) {
  url <- sprintf("https://api.worldbank.org/v2/country/WLD/indicator/%s?format=json&per_page=200", code)
  r <- jsonlite::fromJSON(url)
  stopifnot(is.data.frame(r[[2]]), all(r[[2]]$countryiso3code == "WLD"))
  d <- r[[2]][!is.na(r[[2]]$value), c("date", "value")]
  data.frame(annee = as.integer(d$date), valeur = d$value)
}
d <- lapply(names(series), function(n) setNames(lire(series[[n]]), c("annee", n)))
out <- Reduce(function(a, b) merge(a, b, by = "annee", all = TRUE), d)
# 2025 exclu : l'agrégat Monde de la dernière année ne couvre qu'une partie des pays
out <- out[out$annee >= 1970 & out$annee <= 2024, ]
out <- out[order(out$annee), ]
out[-1] <- lapply(out[-1], round, 3)
utils::write.csv(out, here::here("data/cm9/mobilites_monde_1970_2024.csv"), row.names = FALSE, na = "")
cat(nrow(out), "lignes,", min(out$annee), "à", max(out$annee), "\n")
