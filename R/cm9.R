# cm9.R · graphiques du CM 9 (à quoi servent les droits de douane ?),
# partagés par la page de cours (base_size = 16) et les diapos (base_size = 24).
# Dépend de R/theme_cours.R (couleurs_eco, ordre_series, police_cours, theme_cours).
#
# Toutes les valeurs numériques annoncées dans cours/cm9.qmd sont définies ici
# une seule fois, puis vérifiées par les stopifnot() en fin de fichier.

proche <- function(x, y, tol = 1e-6) abs(x - y) < tol

# ---------------------------------------------------------------------------
# 1. Avantage comparatif (Exemple 1 de la page) : deux pays fictifs, A et B,
#    deux biens, blé (tonnes) et vêtements (lots). Le travail est le seul facteur.
#    Heures de travail nécessaires pour produire une unité :
#      A : blé 2 h, vêtements 4 h, 120 h disponibles ;
#      B : blé 12 h, vêtements 6 h, 240 h disponibles.
#    A est plus productif pour les deux biens (avantage absolu partout),
#    mais B a un avantage comparatif dans les vêtements.
#    Autarcie : chaque pays consacre la moitié de ses heures à chaque bien.
#    Échange : 1 lot de vêtements contre 1 tonne de blé, 20 contre 20.
# ---------------------------------------------------------------------------
ricardo_cm9 <- data.frame(
  pays = c("A", "B"),
  h_ble = c(2, 12), h_vet = c(4, 6), heures = c(120, 240)
)
ricardo_cm9$max_ble <- ricardo_cm9$heures / ricardo_cm9$h_ble   # tout en blé
ricardo_cm9$max_vet <- ricardo_cm9$heures / ricardo_cm9$h_vet   # tout en vêtements
ricardo_cm9$co_vet  <- ricardo_cm9$h_vet / ricardo_cm9$h_ble    # coût d'opportunité d'un lot de vêtements, en tonnes de blé
ricardo_cm9$aut_ble <- ricardo_cm9$heures / 2 / ricardo_cm9$h_ble
ricardo_cm9$aut_vet <- ricardo_cm9$heures / 2 / ricardo_cm9$h_vet
echange_cm9 <- 20   # A vend 20 t de blé à B contre 20 lots de vêtements
ricardo_cm9$con_ble <- c(ricardo_cm9$max_ble[1] - echange_cm9, echange_cm9)   # A : produit 60, vend 20 ; B : achète 20
ricardo_cm9$con_vet <- c(echange_cm9, ricardo_cm9$max_vet[2] - echange_cm9)   # A : achète 20 ; B : produit 40, vend 20

#' Frontières de production de A et de B (droites), point d'autarcie (cercle
#' vide) et consommation après spécialisation et échange (point plein, hors
#' de la frontière). Graduations chiffrées assumées : la figure illustre
#' l'exemple chiffré.
#' @param etape construction pas à pas pour les diapos : 1 = frontières seules ;
#'   2 = ajoute l'autarcie ; 3 = figure complète (échange), identique à celle de
#'   la page (valeur par défaut)
graphe_ricardo <- function(base_size = 16, etape = 3) {
  r <- ricardo_cm9
  r$panneau <- factor(paste("Pays", r$pays), levels = c("Pays A", "Pays B"))
  frontiere <- data.frame(panneau = rep(r$panneau, each = 2),
                          vet = c(0, r$max_vet[1], 0, r$max_vet[2]),
                          ble = c(r$max_ble[1], 0, r$max_ble[2], 0))
  taille <- base_size / 3.2
  g <- ggplot() +
    geom_line(data = frontiere, aes(vet, ble), colour = couleurs_eco[["neutre"]], linewidth = 1.3)
  if (etape >= 3) g <- g +
    geom_segment(data = r, aes(x = aut_vet, y = aut_ble, xend = con_vet, yend = con_ble),
                 colour = couleurs_eco[["demande"]], linewidth = 0.7,
                 arrow = grid::arrow(length = grid::unit(0.22, "cm"), type = "closed"))
  if (etape >= 2) g <- g +
    geom_point(data = r, aes(aut_vet, aut_ble), shape = 21, fill = "white",
               colour = couleurs_eco[["equilibre"]], size = 3, stroke = 1.1)
  if (etape >= 3) g <- g +
    geom_point(data = r, aes(con_vet, con_ble), colour = couleurs_eco[["demande"]], size = 3.2)
  # à droite du point, pour ne pas déborder sur l'axe vertical du pays A
  # « autarcie » à droite du point (pas de débordement sur l'axe vertical) et du côté
  # où la frontière ne barre pas le mot : en dessous pour A (au-delà de la droite,
  # sous la flèche), au-dessus pour B (frontière peu pentue)
  if (etape >= 2) g <- g +
    geom_text(data = r, aes(aut_vet + c(4, 1), aut_ble + c(-4, 3), label = "autarcie"),
              hjust = 0, family = police_cours, size = taille, colour = couleurs_eco[["equilibre"]])
  if (etape >= 3) g <- g +
    geom_text(data = r, aes(con_vet, con_ble, label = "avec échange"), nudge_x = 1.2, nudge_y = 2.6,
              hjust = 0, family = police_cours, size = taille, colour = couleurs_eco[["demande"]])
  g +
    facet_wrap(~panneau, nrow = 1, axes = "all") +   # axe vertical tracé dans les deux panneaux
    scale_x_continuous(breaks = c(0, 10, 20, 30, 40)) +
    scale_y_continuous(breaks = c(0, 10, 20, 30, 40, 50, 60)) +
    coord_cartesian(xlim = c(0, 45), ylim = c(0, 65), expand = FALSE, clip = "off") +
    labs(x = "Vêtements (lots)", y = "Blé (tonnes)") +
    theme_cours(base_size = base_size) +
    theme(strip.text = element_text(family = police_cours, hjust = 0, size = rel(0.9)),
          panel.spacing = grid::unit(2, "lines"),
          axis.text = element_text(size = rel(0.8)))
}

# ---------------------------------------------------------------------------
# 2. Droit de douane dans un petit pays (Exemple 2 de la page)
#    Marché intérieur fictif de tee-shirts, P en euros, Q en millions par an.
#    Demande intérieure : Qd = 100 - P ; offre intérieure : Qo = P.
#    Prix mondial Pw = 20 € (le pays est trop petit pour l'influencer) ;
#    droit de douane unitaire t = 10 € par tee-shirt.
# ---------------------------------------------------------------------------
tarif_cm9 <- list(d_a = 100, pm = 20, t = 10)
qd_cm9 <- function(p) tarif_cm9$d_a - p
qo_cm9 <- function(p) p
p_avec_cm9 <- tarif_cm9$pm + tarif_cm9$t
imports_sans_cm9 <- qd_cm9(tarif_cm9$pm) - qo_cm9(tarif_cm9$pm)   # 80 - 20 = 60
imports_avec_cm9 <- qd_cm9(p_avec_cm9) - qo_cm9(p_avec_cm9)       # 70 - 30 = 40
# Aires (millions d'euros), notations de la figure : a, b, c, d
aire_a_cm9 <- (qo_cm9(tarif_cm9$pm) + qo_cm9(p_avec_cm9)) / 2 * tarif_cm9$t   # gain des producteurs
aire_b_cm9 <- (qo_cm9(p_avec_cm9) - qo_cm9(tarif_cm9$pm)) * tarif_cm9$t / 2   # perte sèche (production)
aire_c_cm9 <- imports_avec_cm9 * tarif_cm9$t                                    # recette de l'État
aire_d_cm9 <- (qd_cm9(tarif_cm9$pm) - qd_cm9(p_avec_cm9)) * tarif_cm9$t / 2   # perte sèche (consommation)
perte_conso_cm9 <- (qd_cm9(tarif_cm9$pm) + qd_cm9(p_avec_cm9)) / 2 * tarif_cm9$t   # perte des consommateurs

#' Droit de douane dans un petit pays : demande et offre intérieures, prix
#' mondial Pw et prix intérieur Pw + t, aires a, b, c, d.
#' @param chiffres TRUE : graduations de l'exemple chiffré ; FALSE : graphique
#'   théorique, seuls Pw et Pw + t sont étiquetés
#' @param base_size 16 (page) ou 24 (diapos)
#' @param etape construction pas à pas pour les diapos : 1 = libre-échange
#'   (Pw, Q₁, Q₄, importations sans droit) ; 2 = ajoute le droit (Pw + t, Q₂, Q₃,
#'   importations avec droit) ; 3 = ajoute les transferts (aires a et c) ;
#'   4 = figure complète (pertes sèches b et d), identique à celle de la page
#'   (valeur par défaut)
graphe_tarif <- function(chiffres = TRUE, base_size = 16, etape = 4) {
  pm <- tarif_cm9$pm; pt <- p_avec_cm9
  q1 <- qo_cm9(pm); q2 <- qo_cm9(pt); q3 <- qd_cm9(pt); q4 <- qd_cm9(pm)
  i_p <- if (etape >= 2) 1:2 else 1            # Pw seul, ou Pw et Pw + t
  i_q <- if (etape >= 2) 1:4 else c(1, 4)      # Q₁, Q₄ (puis Q₂, Q₃)
  i_aire <- if (etape >= 4) c("a", "b", "c", "d") else c("a", "c")   # transferts, puis pertes sèches
  aires <- rbind(
    data.frame(aire = "a", x = c(0, q1, q2, 0), y = c(pm, pm, pt, pt)),
    data.frame(aire = "b", x = c(q1, q2, q2), y = c(pm, pt, pm)),
    data.frame(aire = "c", x = c(q2, q3, q3, q2), y = c(pm, pm, pt, pt)),
    data.frame(aire = "d", x = c(q3, q4, q3), y = c(pm, pm, pt))
  )
  remplissage <- c(a = couleurs_eco[["offre"]], b = couleurs_eco[["alerte"]],
                   c = couleurs_eco[["neutre"]], d = couleurs_eco[["alerte"]])
  centres <- data.frame(aire = c("a", "b", "c", "d"),
                        x = c(q1 * 0.6, q1 + (q2 - q1) * 0.67, (q2 + q3) / 2, q3 + (q4 - q3) * 0.33),
                        y = c((pm + pt) / 2, pm + (pt - pm) * 0.33, (pm + pt) / 2, pm + (pt - pm) * 0.33))
  aires <- aires[aires$aire %in% i_aire, ]
  centres <- centres[centres$aire %in% i_aire, ]
  taille <- base_size / 3
  q <- seq(0, 100, length.out = 2)
  courbes <- data.frame(q = q, demande = tarif_cm9$d_a - q, offre = q)
  g <- ggplot()
  if (etape >= 3) g <- g +
    geom_polygon(data = aires, aes(x, y, group = aire, fill = aire), alpha = 0.35) +
    scale_fill_manual(values = remplissage) +
    geom_text(data = centres, aes(x, y, label = aire), family = police_cours,
              fontface = "italic", size = taille)
  g <- g +
    annotate("segment", x = 0, xend = 100, y = c(pm, pt)[i_p], yend = c(pm, pt)[i_p],
             colour = couleurs_eco[["equilibre"]], linewidth = 0.6, linetype = c("solid", "22")[i_p]) +
    annotate("segment", x = c(q1, q2, q3, q4)[i_q], xend = c(q1, q2, q3, q4)[i_q], y = 0,
             yend = c(pm, pt, pt, pm)[i_q], linetype = "22", colour = couleurs_eco[["neutre"]]) +
    geom_line(data = courbes, aes(q, demande), colour = couleurs_eco[["demande"]], linewidth = 1.4) +
    geom_line(data = courbes, aes(q, offre), colour = couleurs_eco[["offre"]], linewidth = 1.4) +
    annotate("text", x = c(95, 52), y = c(12, 60), label = c("D", "O"),
             colour = couleurs_eco[c("demande", "offre")], family = police_cours, size = taille) +
    # importations sans et avec droit, empilées sous Pw (zone vide du graphique)
    annotate("segment", x = c(q1, q2)[i_p], xend = c(q4, q3)[i_p], y = c(pm - 3, pm - 10)[i_p],
             yend = c(pm - 3, pm - 10)[i_p],
             linewidth = 0.5, colour = couleurs_eco[["neutre"]],
             arrow = grid::arrow(ends = "both", length = grid::unit(0.15, "cm"))) +
    # fond blanc : le texte n'est pas barré par les pointillés de Q₂ et Q₃
    annotate("label", x = (q1 + q4) / 2, y = c(pm - 5.8, pm - 12.8)[i_p],
             label = c("importations sans droit", "importations avec droit")[i_p],
             family = police_cours, size = taille * 0.75, colour = couleurs_eco[["neutre"]],
             fill = "white", linewidth = 0)   # sans bordure (label.size ignoré depuis ggplot2 4.0)
  if (chiffres) {
    g <- g + scale_x_continuous(breaks = c(q1, q2, q3, q4)[i_q], labels = c(q1, q2, q3, q4)[i_q]) +
      scale_y_continuous(breaks = c(pm, pt)[i_p], labels = c("Pw = 20", "Pw + t = 30")[i_p]) +
      labs(x = "Quantité Q (millions de tee-shirts)", y = "Prix P (€)")
  } else {
    g <- g + scale_x_continuous(breaks = c(q1, q2, q3, q4)[i_q], labels = c("Q₁", "Q₂", "Q₃", "Q₄")[i_q]) +
      scale_y_continuous(breaks = c(pm, pt)[i_p], labels = c("Pw", "Pw + t")[i_p]) +
      labs(x = "Quantité Q", y = "Prix P")
  }
  g + coord_cartesian(xlim = c(0, 100), ylim = c(0, 65), expand = FALSE, clip = "off") +
    theme_cours(base_size = base_size)
}

# ---------------------------------------------------------------------------
# 3. Incidence dans un grand pays (Exemple 3 de la page)
#    Même droit t = 10 €, mais les exportateurs étrangers baissent leur prix
#    hors droit de 20 € à 19 € : ils paient 1 € du droit, les acheteurs 9 €.
#    Variante (point 5) : baisse de 2 €, le pays gagne.
# ---------------------------------------------------------------------------
baisse_export_cm9 <- 1
part_etranger_cm9 <- 100 * baisse_export_cm9 / tarif_cm9$t           # 10 %
part_interieur_cm9 <- 100 - part_etranger_cm9                        # 90 %
# Bilan du grand pays : prix intérieur 19 + 10 = 29 €, au lieu de 20 € sans droit
p_grand_cm9 <- tarif_cm9$pm - baisse_export_cm9 + tarif_cm9$t                    # 29 €
imports_grand_cm9 <- qd_cm9(p_grand_cm9) - qo_cm9(p_grand_cm9)                    # 71 - 29 = 42 millions
paye_etranger_cm9 <- baisse_export_cm9 * imports_grand_cm9                        # 42 M€
hausse_grand_cm9 <- p_grand_cm9 - tarif_cm9$pm                                    # 9 €
aire_b_grand_cm9 <- (qo_cm9(p_grand_cm9) - qo_cm9(tarif_cm9$pm)) * hausse_grand_cm9 / 2   # 40,5 M€
aire_d_grand_cm9 <- (qd_cm9(tarif_cm9$pm) - qd_cm9(p_grand_cm9)) * hausse_grand_cm9 / 2   # 40,5 M€

# ---------------------------------------------------------------------------
# 4. Graphique de données : recettes douanières américaines, oct. 2024 - sept. 2026
#    Trésor américain, Monthly Treasury Statement, table 4, « Customs Duties »,
#    en Md$ par mois, brut et net des remboursements.
#    Fichier et provenance : data/cm9/recettes_douane_us.csv et data/cm9/SOURCES.md
# ---------------------------------------------------------------------------
recettes_cm9 <- utils::read.csv(here::here("data/cm9/recettes_douane_us.csv"))
recettes_cm9$date <- as.Date(recettes_cm9$date)
# Exercice budgétaire américain : d'octobre (année N-1) à septembre (année N)
recettes_cm9$exercice <- as.integer(format(recettes_cm9$date, "%Y")) +
  (as.integer(format(recettes_cm9$date, "%m")) >= 10)
total_exercice <- function(col, ex) sum(recettes_cm9[[col]][recettes_cm9$exercice == ex])
mois_cm9 <- function(col, jour) recettes_cm9[[col]][recettes_cm9$date == as.Date(jour)]

#' Recettes douanières américaines mensuelles, brutes et nettes des
#' remboursements (Md$). Repères : 2 avril 2025 et 20 février 2026.
graphe_recettes_douane <- function(base_size = 16) {
  # chaque mois est tracé au 1er du mois (le CSV donne le dernier jour),
  # pour qu'un point tombe sur la graduation de son mois
  diapo <- base_size > 16   # diapos : noms, titre d'axe, source et repères plus courts
  debut_mois <- as.Date(format(recettes_cm9$date, "%Y-%m-01"))
  series <- if (diapo) c("Brutes", "Nettes des remboursements") else
    c("Recettes brutes", "Recettes nettes des remboursements")
  d <- rbind(
    data.frame(date = debut_mois, serie = series[1], md = recettes_cm9$brut),
    data.frame(date = debut_mois, serie = series[2], md = recettes_cm9$net)
  )
  # étiquettes de part et d'autre de chaque repère, là où il n'y a pas de données ;
  # en diapo, à des hauteurs distinctes pour qu'elles ne se chevauchent pas
  reperes <- data.frame(date = as.Date(c("2025-04-02", "2026-02-20")), cote = c(1, -1),
                        y = if (diapo) c(-24, 12) else c(-24, -10),
                        lab = if (diapo) c("2 avril 2025", "Arrêt du 20/02/2026") else
                          c("2 avril 2025 :\n« Jour de la libération »", "20 février 2026 :\narrêt de la Cour suprême"))
  ticks <- as.Date(c("2024-10-01", "2025-01-01", "2025-04-01", "2025-07-01", "2025-10-01",
                     "2026-01-01", "2026-04-01", "2026-07-01", "2026-10-01"))
  noms <- c("oct.\n2024", "janv.\n2025", "avr.", "juil.", "oct.", "janv.\n2026", "avr.", "juil.", "oct.")
  if (diapo) noms[c(3, 4, 7, 8)] <- ""   # diapos : moins d'étiquettes
  ggplot(d, aes(date, md, colour = serie)) +
    geom_hline(yintercept = 0, colour = couleurs_eco[["equilibre"]], linewidth = 0.4) +
    geom_vline(data = reperes, aes(xintercept = date), linetype = "22", colour = couleurs_eco[["neutre"]]) +
    geom_text(data = reperes, aes(x = date + 6 * cote, y = y, label = lab, hjust = (1 - cote) / 2),
              inherit.aes = FALSE, vjust = 0, lineheight = 0.9, family = police_cours,
              size = base_size / 3.6, colour = couleurs_eco[["neutre"]]) +
    geom_line(linewidth = 1.1) +
    geom_point(size = 1.4) +
    scale_colour_manual(values = ordre_series[1:2]) +
    scale_x_date(breaks = ticks, labels = noms,
                 expand = expansion(mult = c(0.02, 0.1))) +   # marge à droite : la graduation « oct. » 2026 n'est pas rognée
    scale_y_continuous(breaks = seq(-20, 30, 10), labels = function(x) sub("-", "\u2212", x)) +   # vrai signe moins
    coord_cartesian(ylim = c(-27, 35)) +
    labs(x = NULL, y = if (diapo) "Md$ par mois" else "Milliards de dollars par mois",
         caption = if (diapo) "Source : Trésor des États-Unis (21/10/2026)." else
           "Source : Trésor des États-Unis, Monthly Treasury Statement, table 4, « Customs Duties »\n(téléchargé le 21/10/2026).") +
    theme_cours(base_size = base_size, donnees = TRUE) +
    theme(plot.caption = element_text(margin = margin(t = 10)))
}

# ---------------------------------------------------------------------------
# 5. Commerce de biens UE-États-Unis (tableau de la page), Eurostat ext_lt_maineu
# ---------------------------------------------------------------------------
commerce_cm9 <- utils::read.csv(here::here("data/cm9/commerce_ue_usa.csv"))
commerce_cm9$solde <- commerce_cm9$exportations - commerce_cm9$importations

# ---------------------------------------------------------------------------
# 6. Graphique de données : prix hors droit des importations et prix à la
#    consommation des biens aux États-Unis, janv. 2024 - sept. 2026 (BLS).
#    Si les exportateurs étrangers payaient le droit, les prix hors droit des
#    importations baisseraient. Indices ramenés à 100 en janvier 2025.
#    Octobre 2025 manque (pas de collecte pendant la fermeture de l'administration).
#    Fichier et provenance : data/cm9/prix_import_conso_us.csv et data/cm9/SOURCES.md
# ---------------------------------------------------------------------------
prix_cm9 <- utils::read.csv(here::here("data/cm9/prix_import_conso_us.csv"))
prix_cm9$date <- as.Date(prix_cm9$date)
base_cm9 <- prix_cm9$date == as.Date("2025-01-01")
prix_cm9$import_100 <- 100 * prix_cm9$prix_import / prix_cm9$prix_import[base_cm9]
prix_cm9$conso_100  <- 100 * prix_cm9$prix_conso_biens / prix_cm9$prix_conso_biens[base_cm9]
# variation en % d'une colonne entre deux mois (AAAA-MM-01)
variation_cm9 <- function(col, de, a) {
  x <- prix_cm9[[col]]
  100 * (x[prix_cm9$date == as.Date(a)] / x[prix_cm9$date == as.Date(de)] - 1)
}

#' Prix hors droit des importations (hors carburants) et prix à la consommation
#' des biens hors alimentation et énergie, base 100 en janvier 2025.
#' Repère : 2 avril 2025. Le mois manquant (octobre 2025) coupe les courbes.
#' @param base_size 16 (page) ou 24 (diapos)
graphe_prix_import <- function(base_size = 16) {
  diapo <- base_size > 16   # diapos : étiquettes plus courtes
  series <- if (diapo) c("Importations, hors droit", "Biens de consommation") else
    c("Prix des importations, hors droit (hors carburants)",
      "Prix à la consommation des biens (hors alimentation et énergie)")
  d <- rbind(
    data.frame(date = prix_cm9$date, indice = prix_cm9$import_100, serie = series[1]),
    data.frame(date = prix_cm9$date, indice = prix_cm9$conso_100, serie = series[2])
  )
  d$serie <- factor(d$serie, levels = unique(d$serie))
  ticks <- as.Date(c("2024-01-01", "2024-07-01", "2025-01-01", "2025-07-01",
                     "2026-01-01", "2026-07-01"))
  noms <- c("janv.\n2024", "juil.", "janv.\n2025", "juil.", "janv.\n2026", "juil.")
  if (diapo) noms[c(2, 4, 6)] <- ""
  source_txt <- "Source : Bureau of Labor Statistics, séries EIUIREXFUELS et CUSR0000SACL1E\n(téléchargées le 21/10/2026) ; base 100 calculée par l'auteur."
  if (diapo) source_txt <- "Source : Bureau of Labor Statistics (21/10/2026)."
  ggplot(d, aes(date, indice, colour = serie)) +
    geom_hline(yintercept = 100, colour = couleurs_eco[["equilibre"]], linewidth = 0.4) +
    geom_vline(xintercept = as.Date("2025-04-02"), linetype = "22", colour = couleurs_eco[["neutre"]]) +
    annotate("text", x = as.Date("2025-04-02") - 8, y = 105.5, hjust = 1, vjust = 1,
             label = "2 avril 2025 :\n« Jour de la libération »", lineheight = 0.9,
             family = police_cours, size = base_size / 3.6, colour = couleurs_eco[["neutre"]]) +
    geom_line(linewidth = 1.1, na.rm = TRUE) +
    geom_point(size = 1.3, na.rm = TRUE) +
    scale_colour_manual(values = ordre_series[1:2]) +
    scale_x_date(breaks = ticks, labels = noms) +
    scale_y_continuous(breaks = seq(98, 106, 2), labels = function(x) format(x, decimal.mark = ",")) +
    coord_cartesian(ylim = c(97.5, 106.5)) +
    guides(colour = guide_legend(ncol = if (diapo) 2 else 1)) +
    labs(x = NULL, y = if (diapo) "Base 100 : janv. 2025" else "Indice, base 100 en janvier 2025",
         caption = source_txt) +
    theme_cours(base_size = base_size, donnees = TRUE) +
    theme(plot.caption = element_text(margin = margin(t = 10)))
}

# ---------------------------------------------------------------------------
# 7. Graphiques de données sur longue période (BEA, comptes nationaux, via FRED),
#    1929-2025, années civiles : droit de douane effectif (7 a) et part des droits
#    de douane dans les impôts de l'État fédéral (7 b). Même tracé pour les deux.
# ---------------------------------------------------------------------------
virgule_cm9 <- function(x, n = 1) formatC(x, format = "f", digits = n, decimal.mark = ",")

#' Série annuelle en %, 1929-2025, avec quelques années étiquetées
#' (« année : valeur % ») ; la dernière année (2025) en rouge.
#' @param d données (colonne `annee` et colonne `col`)
#' @param reperes années étiquetées ; dx, dy : décalage des étiquettes
#'   (en années, en points de %) ; hj : alignement horizontal
#' @param y_lab, source_txt titre de l'axe vertical et source (sous le graphique)
serie_longue_cm9 <- function(d, col, reperes, dx, dy, hj, y_lab, source_txt, base_size = 16) {
  r <- d[d$annee %in% reperes, ]
  derniere <- r$annee == max(d$annee)
  ggplot(d, aes(annee, .data[[col]])) +
    geom_line(colour = couleurs_eco[["demande"]], linewidth = 1.1) +
    geom_point(data = r, size = 2.4,
               colour = ifelse(derniere, couleurs_eco[["alerte"]], couleurs_eco[["demande"]])) +
    annotate("text", x = r$annee + dx, y = r[[col]] + dy, hjust = hj,
             label = paste0(r$annee, " : ", virgule_cm9(r[[col]]), " %"),
             colour = ifelse(derniere, couleurs_eco[["alerte"]], couleurs_eco[["neutre"]]),
             family = police_cours, size = base_size / 3.6) +
    scale_x_continuous(breaks = seq(1930, 2020, if (base_size > 16) 20 else 10),
                       expand = expansion(mult = c(0.01, 0.04))) +
    scale_y_continuous(breaks = seq(0, 20, 5), labels = function(x) paste(x, "%")) +
    coord_cartesian(ylim = c(0, 21)) +
    labs(x = NULL, y = y_lab, caption = source_txt) +
    theme_cours(base_size = base_size, donnees = TRUE) +
    theme(plot.caption = element_text(margin = margin(t = 10)))
}

# 7 a. Droit de douane effectif des États-Unis : droits de douane perçus par l'État
#      fédéral (NIPA table 3.5) ÷ importations de biens (NIPA table 1.1.5), en %.
#      Ce « droit effectif » n'est pas le droit moyen cité dans la page (Guimbard :
#      4,9 %, 24,2 %, 15 %) : il est plus bas, car les achats se détournent des
#      produits les plus taxés, certains produits sont exemptés et les droits sont
#      versés avec retard.
#      Fichier et provenance : data/cm9/droit_effectif_us_1929_2025.csv et data/cm9/SOURCES.md
effectif_cm9 <- utils::read.csv(here::here("data/cm9/droit_effectif_us_1929_2025.csv"))
taux_effectif_cm9 <- function(an) effectif_cm9$taux_effectif_pct[effectif_cm9$annee == an]

#' Droit de douane effectif des États-Unis, 1929-2025 ; repères : 1933 (pic),
#' 1946, 2024 et 2025 (en rouge).
#' @param base_size 16 (page) ou 24 (diapos)
graphe_droit_effectif <- function(base_size = 16) {
  diapo <- base_size > 16   # diapos : titre d'axe et source plus courts
  serie_longue_cm9(
    effectif_cm9, "taux_effectif_pct", reperes = c(1933, 1946, 2024, 2025),
    dx = c(2, 2, -2, -2), dy = c(0.3, 1.4, -1.6, 0.6), hj = c(0, 0, 1, 1),
    y_lab = if (diapo) "% des importations de biens" else "Droits perçus, en % des importations de biens",
    source_txt = if (diapo) "Source : BEA, comptes nationaux, via FRED (22/10/2026)." else
      paste0("Source : BEA, comptes nationaux, tables 3.5 et 1.1.5 (via FRED, séries\n",
             "B235RC1A027NBEA et A255RC1A027NBEA, consulté le 22/10/2026) ; calcul de l'auteur."),
    base_size = base_size)
}

# 7 b. Part des droits de douane dans les impôts courants de l'État fédéral
#      (sans les cotisations sociales), en %.
#      Fichier et provenance : data/cm9/part_douane_impots_federaux_1929_2025.csv et data/cm9/SOURCES.md
part_douane_cm9 <- utils::read.csv(here::here("data/cm9/part_douane_impots_federaux_1929_2025.csv"))
part_douane_an_cm9 <- function(an) part_douane_cm9$part_douane_pct[part_douane_cm9$annee == an]

#' Droits de douane en % des impôts de l'État fédéral américain, 1929-2025 ;
#' repères : 1931 (pic), 2024 et 2025 (en rouge).
#' @param base_size 16 (page) ou 24 (diapos)
graphe_part_douane <- function(base_size = 16) {
  diapo <- base_size > 16
  serie_longue_cm9(
    part_douane_cm9, "part_douane_pct", reperes = c(1931, 2024, 2025),
    dx = c(2, -2, -2), dy = c(0.3, -1.4, 0.6), hj = c(0, 1, 1),
    y_lab = if (diapo) "% des impôts fédéraux" else "Droits de douane, en % des impôts fédéraux",
    source_txt = if (diapo) "Source : BEA, comptes nationaux, via FRED (22/10/2026)." else
      paste0("Source : BEA, comptes nationaux (via FRED, séries B235RC1A027NBEA\n",
             "et W006RC1A027NBEA, consulté le 22/10/2026) ; calcul de l'auteur."),
    base_size = base_size)
}

# ---------------------------------------------------------------------------
# 8. Graphique de données : exportations mensuelles de biens de l'UE à 27 vers
#    les États-Unis, janv. 2023 - août 2026, Md€, corrigées des variations
#    saisonnières et des jours ouvrables (CVS-CJO). Eurostat, ext_st_eu27_2020sitc.
#    Les sommes annuelles des valeurs brutes redonnent le tableau de la page
#    (commerce_cm9, jeu annuel ext_lt_maineu) : vérifié en fin de fichier.
#    Fichier et provenance : data/cm9/export_ue_usa_mensuel_2023_2026.csv et data/cm9/SOURCES.md
# ---------------------------------------------------------------------------
export_cm9 <- utils::read.csv(here::here("data/cm9/export_ue_usa_mensuel_2023_2026.csv"))
export_cm9$date <- as.Date(export_cm9$date)
# moyenne mensuelle CVS-CJO, ou somme des valeurs brutes, entre deux mois (AAAA-MM-01)
periode_export_cm9 <- function(de, a) export_cm9$date >= as.Date(de) & export_cm9$date <= as.Date(a)
moy_export_cm9 <- function(de, a) mean(export_cm9$export_cvs_md[periode_export_cm9(de, a)])
somme_brut_cm9 <- function(de, a) sum(export_cm9$export_brut_md[periode_export_cm9(de, a)])
moy2024_export_cm9 <- moy_export_cm9("2024-01-01", "2024-12-01")

#' Exportations mensuelles de biens de l'UE vers les États-Unis (CVS-CJO, Md€).
#' Repères : moyenne de 2024 (tirets horizontaux), 2 avril 2025, pic de mars 2025.
#' @param base_size 16 (page) ou 24 (diapos)
graphe_export_ue_usa <- function(base_size = 16) {
  diapo <- base_size > 16   # diapos : étiquettes, titre d'axe et source plus courts
  neutre <- couleurs_eco[["neutre"]]; bleu <- couleurs_eco[["demande"]]
  taille <- base_size / 3.6
  pic <- export_cm9[which.max(export_cm9$export_cvs_md), ]
  ticks <- as.Date(paste0(rep(2023:2026, each = 2), c("-01-01", "-07-01")))
  noms <- c("janv.\n2023", "juil.", "janv.\n2024", "juil.", "janv.\n2025", "juil.", "janv.\n2026", "juil.")
  if (diapo) noms[c(2, 4, 6, 8)] <- ""
  ggplot(export_cm9, aes(date, export_cvs_md)) +
    geom_hline(yintercept = moy2024_export_cm9, linetype = "22", colour = neutre) +
    geom_vline(xintercept = as.Date("2025-04-02"), linetype = "22", colour = neutre) +
    geom_line(colour = bleu, linewidth = 1.1) +
    geom_point(colour = bleu, size = 1.3) +
    annotate("text", x = as.Date("2025-04-02") + 10, y = 64, hjust = 0, lineheight = 0.9,
             label = if (diapo) "2 avril 2025" else "2 avril 2025 :\n« Jour de la libération »",
             family = police_cours, size = taille, colour = neutre) +
    annotate("text", x = pic$date - 12, y = pic$export_cvs_md, hjust = 1, lineheight = 0.9,
             label = paste0("mars 2025 :\n", virgule_cm9(pic$export_cvs_md), " Md€"),
             family = police_cours, size = taille, colour = bleu) +
    # diapos : « moyenne 2024 » seul (la valeur est dans le texte), pour ne pas toucher la courbe
    annotate("text", x = as.Date("2023-01-01"), y = moy2024_export_cm9 + if (diapo) 1.9 else 1.6, hjust = 0,
             label = if (diapo) "moyenne 2024" else
               paste0("moyenne 2024 : ", virgule_cm9(moy2024_export_cm9), " Md€"),
             family = police_cours, size = taille, colour = neutre) +
    scale_x_date(breaks = ticks, labels = noms) +
    scale_y_continuous(breaks = seq(30, 70, 10)) +
    coord_cartesian(ylim = c(30, 70)) +
    labs(x = NULL, y = if (diapo) "Md€ par mois (CVS-CJO)" else "Milliards d'euros par mois (CVS-CJO)",
         caption = if (diapo) "Source : Eurostat, ext_st_eu27_2020sitc (22/10/2026)." else
           paste0("Source : Eurostat, ext_st_eu27_2020sitc, exportations de l'UE à 27 vers les États-Unis,\n",
                  "corrigées des variations saisonnières et des jours ouvrables (consulté le 22/10/2026).")) +
    theme_cours(base_size = base_size, donnees = TRUE) +
    theme(plot.caption = element_text(margin = margin(t = 10)))
}

# ---------------------------------------------------------------------------
# 9. Graphique de données : part de la Chine dans les importations de biens des
#    États-Unis (Census Bureau, base douanière, via FRED) et emploi salarié de
#    l'industrie manufacturière (BLS, CES3000000001, moyenne annuelle), 1990-2025.
#    Deux panneaux superposés, même axe des années ; repère : la Chine entre à
#    l'OMC en décembre 2001. La simultanéité ne prouve pas la cause.
#    Fichier et provenance : data/cm9/chine_emploi_industriel_us_1990_2025.csv et data/cm9/SOURCES.md
# ---------------------------------------------------------------------------
chine_cm9 <- utils::read.csv(here::here("data/cm9/chine_emploi_industriel_us_1990_2025.csv"))
chine_an_cm9 <- function(col, an) chine_cm9[[col]][match(an, chine_cm9$annee)]

#' Part de la Chine dans les importations américaines (en haut, rouge) et
#' emploi industriel américain (en bas, bleu), 1990-2025, quelques années étiquetées.
#' @param base_size 16 (page) ou 24 (diapos)
graphe_chine_emploi <- function(base_size = 16) {
  diapo <- base_size > 16   # diapos : titres de panneaux et source plus courts
  pas <- if (diapo) 2 else 1
  cols <- c("part_chine_pct", "emploi_industrie_millions")
  panneaux <- if (diapo) c("Part de la Chine dans les importations (%)", "Emploi industriel (millions)") else
    c("Part de la Chine dans les importations de biens des États-Unis (%)",
      "Emploi salarié de l'industrie manufacturière (millions)")
  en_facteur <- function(i) factor(panneaux[i], levels = panneaux)
  d <- rbind(data.frame(annee = chine_cm9$annee, v = chine_cm9[[cols[1]]], panneau = en_facteur(1)),
             data.frame(annee = chine_cm9$annee, v = chine_cm9[[cols[2]]], panneau = en_facteur(2)))
  # années étiquetées et décalage des étiquettes (en années, en unités du panneau)
  pts <- rbind(data.frame(i = 1, annee = c(1990, 2010, 2025), dx = 0, dy = c(3.4, -2.8, -2.6), hj = c(0, 0.5, 0.5)),
               data.frame(i = 2, annee = c(1990, 2000, 2010, 2025), dx = c(0, -0.6, 0, 0),
                          dy = c(0.8, -0.8, -0.8, 0.8), hj = c(0, 1, 0.5, 0.5)))
  if (diapo) pts$dy <- pts$dy * 1.5   # texte plus grand : étiquettes plus loin de la courbe
  pts$v <- mapply(chine_an_cm9, cols[pts$i], pts$annee)
  pts$lab <- paste0(virgule_cm9(pts$v), ifelse(pts$i == 1, " %", ""))
  pts$panneau <- en_facteur(pts$i)
  bornes <- data.frame(annee = 1990, v = c(0, 26, 10, 19.5), panneau = en_facteur(c(1, 1, 2, 2)))
  # repère OMC : à droite du trait (page) ; à gauche en diapo, où il toucherait la courbe
  omc <- data.frame(annee = if (diapo) 2001.5 else 2002.4, v = 25, panneau = en_facteur(1))
  ggplot(d, aes(annee, v, colour = panneau)) +
    geom_blank(data = bornes) +   # même étendue verticale que le prototype validé
    geom_vline(xintercept = 2001.95, linetype = "22", colour = couleurs_eco[["neutre"]]) +
    geom_text(data = omc, label = "Chine à l'OMC\n(déc. 2001)", hjust = if (diapo) 1 else 0, vjust = 1, lineheight = 0.9,
              family = police_cours, size = base_size / 3.6, colour = couleurs_eco[["neutre"]]) +
    geom_line(linewidth = 1.1) +
    geom_point(data = pts, size = 2) +
    geom_text(data = pts, aes(x = annee + dx, y = v + dy, label = lab, hjust = hj),
              family = police_cours, size = base_size / 3.6) +
    scale_colour_manual(values = setNames(unname(couleurs_eco[c("alerte", "demande")]), panneaux)) +
    scale_x_continuous(breaks = seq(1990, 2025, if (diapo) 10 else 5)) +
    # graduations entières : 0 à 25 % (panneau du haut), 10 à 18 millions (panneau du bas) ;
    # une sur deux en diapo
    scale_y_continuous(breaks = function(l) if (l[2] > 22) seq(0, 25, 5 * pas) else seq(10, 18, 2 * pas)) +
    facet_wrap(~panneau, ncol = 1, scales = "free_y") +
    labs(x = NULL, y = NULL,
         caption = if (diapo) "Sources : Census Bureau via FRED ; BLS (22/10/2026)." else
           paste0("Sources : Census Bureau via FRED (IMPCH et IMP0015, importations de biens, base douanière) ;\n",
                  "BLS, CES3000000001 (moyenne annuelle) ; consulté le 22/10/2026 ; calcul de l'auteur.")) +
    theme_cours(base_size = base_size, donnees = TRUE) +
    theme(legend.position = "none",
          strip.text = element_text(family = police_cours, hjust = 0, size = rel(0.85)),
          panel.spacing = grid::unit(1.2, "lines"),
          plot.caption = element_text(margin = margin(t = 10)))
}

# ---------------------------------------------------------------------------
# 9 b. Graphique de données : trois mobilités, Monde, 1970-2024 (Banque mondiale, WDI) :
#      commerce de biens et services (NE.TRD.GNFS.ZS, % du PIB), entrées nettes
#      d'investissements directs étrangers (BX.KLT.DINV.WD.GD.ZS, % du PIB), stock de
#      migrants internationaux (SM.POP.TOTL.ZS, % de la population ; une valeur tous les
#      cinq ans, puis 2024). Trois panneaux superposés, échelles verticales propres,
#      toutes à partir de 0 : les unités diffèrent, on lit les ordres de grandeur et les tendances.
#      Fichier et provenance : data/cm9/mobilites_monde_1970_2024.csv (produit par
#      data/cm9/telecharger_mobilites.R) et data/cm9/SOURCES.md
# ---------------------------------------------------------------------------
mobilites_cm9 <- utils::read.csv(here::here("data/cm9/mobilites_monde_1970_2024.csv"))
mobilites_an_cm9 <- function(col, an) mobilites_cm9[[col]][match(an, mobilites_cm9$annee)]

#' Commerce, IDE et migrants dans le monde, 1970-2024, en trois panneaux ;
#' valeurs étiquetées : première et dernière années disponibles, et le pic des IDE (2007).
#' @param base_size 16 (page) ou 24 (diapos)
graphe_mobilites <- function(base_size = 16) {
  diapo <- base_size > 16   # diapos : titres de panneaux et source plus courts
  cols <- c("commerce_pct_pib", "ide_pct_pib", "migrants_pct_pop")
  panneaux <- if (diapo) c("Biens et services : commerce (% du PIB)", "Capitaux : IDE (% du PIB)", "Travail : migrants (% de la pop.)") else
    c("Biens et services : exportations + importations (% du PIB mondial)",
      "Capitaux : entrées nettes d'IDE (% du PIB mondial)",
      "Travail : stock de migrants (% de la population mondiale)")
  en_facteur <- function(i) factor(panneaux[i], levels = panneaux)
  d <- do.call(rbind, lapply(1:3, function(i) {
    x <- mobilites_cm9[!is.na(mobilites_cm9[[cols[i]]]), ]
    data.frame(annee = x$annee, v = x[[cols[i]]], panneau = en_facteur(i))
  }))
  # années étiquetées, décalage vertical (en unités du panneau) et alignement
  pts <- data.frame(i = c(1, 1, 2, 2, 2, 3, 3),
                    annee = c(1970, 2024, 1970, 2007, 2024, 1990, 2024),
                    dy = c(-14, 19, 1.2, 1.0, 3.2, 1.3, 1.3),
                    hj = c(0, 1, 0, 0.5, 1, 0, 1))
  if (diapo) pts$dy <- c(0, 24, 2.0, 1.2, 3.8, 1.8, 1.8)   # diapos : panneaux plus bas, étiquettes plus écartées
  pts$v <- mapply(mobilites_an_cm9, cols[pts$i], pts$annee)
  pts$lab <- if (diapo) paste0(virgule_cm9(pts$v), " %") else paste0(pts$annee, " : ", virgule_cm9(pts$v), " %")
  pts$panneau <- en_facteur(pts$i)
  if (diapo) pts <- pts[-1, ]   # diapos : pas d'étiquette 1970 pour le commerce (la valeur est dans le texte)
  bornes <- data.frame(annee = 1970, v = c(if (diapo) 20 else 0, if (diapo) 92 else 85, 0, 7.5, 0, 6), panneau = en_facteur(c(1, 1, 2, 2, 3, 3)))
  ggplot(d, aes(annee, v, colour = panneau)) +
    geom_blank(data = bornes) +
    geom_line(linewidth = 1.1) +
    geom_point(size = if (diapo) 2.4 else 1.8) +
    geom_text(data = pts, aes(x = annee, y = v + dy, label = lab, hjust = hj),
              family = police_cours, size = base_size / 3.6) +
    scale_colour_manual(values = setNames(unname(couleurs_eco[c("demande", "offre", "alerte")]), panneaux)) +
    scale_x_continuous(breaks = seq(1970, 2020, 10), expand = expansion(mult = c(0.02, 0.04))) +
    scale_y_continuous(breaks = function(l) if (l[2] > 20) (if (diapo) c(20, 50) else seq(0, 60, 30)) else (if (diapo) c(0, 5) else seq(0, 6, 2))) +
    facet_wrap(~panneau, ncol = 1, scales = "free_y") +
    labs(x = NULL, y = NULL,
         caption = if (diapo) NULL else   # diapos : la source est dans la ligne .wp-source
           paste0("Source : Banque mondiale, World Development Indicators, agrégat Monde\n",
                  "(séries NE.TRD.GNFS.ZS, BX.KLT.DINV.WD.GD.ZS et SM.POP.TOTL.ZS,\n",
                  "consulté le 15/12/2026).")) +
    theme_cours(base_size = base_size, donnees = TRUE) +
    theme(legend.position = "none",
          strip.text = element_text(family = police_cours, hjust = 0, size = rel(0.85)),
          panel.spacing = grid::unit(1.2, "lines"),
          plot.caption = element_text(margin = margin(t = 10)))
}

# ---------------------------------------------------------------------------
# 10. Vérifications : chaque chiffre annoncé dans cours/cm9.qmd
# ---------------------------------------------------------------------------
# Exemple 1 : avantage comparatif
stopifnot(
  all(ricardo_cm9$h_ble[1] < ricardo_cm9$h_ble[2], ricardo_cm9$h_vet[1] < ricardo_cm9$h_vet[2]),  # A meilleur partout
  proche(ricardo_cm9$co_vet, c(2, 0.5)),                       # coût d'un lot de vêtements : 2 t (A), 0,5 t (B)
  proche(ricardo_cm9$max_ble, c(60, 20)), proche(ricardo_cm9$max_vet, c(30, 40)),
  proche(ricardo_cm9$aut_ble, c(30, 10)), proche(ricardo_cm9$aut_vet, c(15, 20)),
  proche(sum(ricardo_cm9$aut_ble), 40), proche(sum(ricardo_cm9$aut_vet), 35),   # monde en autarcie
  proche(ricardo_cm9$max_ble[1], 60), proche(ricardo_cm9$max_vet[2], 40),       # monde spécialisé : 60 t, 40 lots
  proche(ricardo_cm9$con_ble, c(40, 20)), proche(ricardo_cm9$con_vet, c(20, 20)),
  all(ricardo_cm9$con_ble >= ricardo_cm9$aut_ble), all(ricardo_cm9$con_vet >= ricardo_cm9$aut_vet),
  # le prix d'échange (1 lot = 1 t) est compris entre les deux coûts d'opportunité
  1 < ricardo_cm9$co_vet[1], 1 > ricardo_cm9$co_vet[2]
)
# Exemple 2 : droit de douane, petit pays
stopifnot(
  proche(qd_cm9(20), 80), proche(qo_cm9(20), 20), proche(imports_sans_cm9, 60),
  proche(qd_cm9(30), 70), proche(qo_cm9(30), 30), proche(imports_avec_cm9, 40),
  proche(100 * tarif_cm9$t / tarif_cm9$pm, 50),                       # droit de 50 % du prix mondial
  proche(perte_conso_cm9, 750), proche(aire_a_cm9, 250), proche(aire_c_cm9, 400),
  proche(aire_b_cm9, 50), proche(aire_d_cm9, 50),
  proche(perte_conso_cm9, aire_a_cm9 + aire_b_cm9 + aire_c_cm9 + aire_d_cm9),
  proche(perte_conso_cm9 - aire_a_cm9 - aire_c_cm9, 100),            # perte sèche totale
  proche(qd_cm9(50), qo_cm9(50))                                      # autarcie à 50 € (hors figure)
)
# Exemple 3 : incidence, grand pays
stopifnot(proche(part_etranger_cm9, 10), proche(part_interieur_cm9, 90),
          proche(p_grand_cm9, 29), proche(hausse_grand_cm9, 9),
          proche(qd_cm9(p_grand_cm9), 71), proche(imports_grand_cm9, 42),
          proche(paye_etranger_cm9, 42),                               # 42 M€ payés par l'étranger
          proche(aire_b_grand_cm9, 40.5), proche(aire_d_grand_cm9, 40.5),
          proche(aire_b_grand_cm9 + aire_d_grand_cm9, 81),              # perte sèche
          paye_etranger_cm9 < aire_b_grand_cm9 + aire_d_grand_cm9)       # le pays reste perdant
# Données du Trésor américain (Md$)
stopifnot(
  nrow(recettes_cm9) == 24, !anyNA(recettes_cm9),
  proche(round(total_exercice("brut", 2025), 1), 202.4),
  proche(round(total_exercice("brut", 2026), 1), 317.8),
  proche(round(total_exercice("net", 2025), 1), 194.9),
  proche(round(total_exercice("net", 2026), 1), 173.2),
  proche(round(100 * (total_exercice("brut", 2026) / total_exercice("brut", 2025) - 1)), 57),
  proche(round(total_exercice("brut", 2025) - total_exercice("net", 2025), 1), 7.5),
  proche(round(total_exercice("brut", 2026) - total_exercice("net", 2026)), 145),
  proche(round(mois_cm9("brut", "2024-10-31"), 1), 7.9),
  proche(round(max(recettes_cm9$brut), 1), 33.1), proche(mois_cm9("brut", "2025-10-31"), max(recettes_cm9$brut)),
  proche(round(mois_cm9("brut", "2026-09-30"), 1), 25.3),
  all(recettes_cm9$net[recettes_cm9$date %in% as.Date(c("2026-05-31", "2026-06-30", "2026-07-31"))] < 0),
  proche(round(min(recettes_cm9$net), 1), -25.6)
)
# Données Eurostat (Md€)
stopifnot(
  proche(commerce_cm9$annee, 2023:2025),
  proche(commerce_cm9$exportations, c(505.9, 535.6, 554.7)),   # tableau de la page, 2023-2025
  proche(commerce_cm9$importations, c(347.8, 337.4, 356.7)),
  proche(commerce_cm9$solde, c(158.1, 198.2, 198.0), tol = 1e-6)
)
# Données du BLS (indices de prix)
stopifnot(
  nrow(prix_cm9) == 33, sum(is.na(prix_cm9$prix_import)) == 1,           # seul octobre 2025 manque
  is.na(prix_cm9$prix_import[prix_cm9$date == as.Date("2025-10-01")]),
  proche(prix_cm9$prix_import[base_cm9], 129.8),
  proche(prix_cm9$prix_import[prix_cm9$date == as.Date("2025-09-01")], 129.8),
  proche(round(variation_cm9("prix_import", "2025-01-01", "2025-09-01"), 1), 0),      # 0 % en 2025
  proche(round(variation_cm9("prix_conso_biens", "2025-01-01", "2025-09-01"), 1), 1.0),  # +1,0 %
  proche(round(variation_cm9("prix_conso_biens", "2024-01-01", "2024-09-01"), 1), -0.6), # -0,6 %
  proche(round(variation_cm9("prix_import", "2025-12-01", "2026-09-01"), 1), 5.2),    # +5,2 %
  max(prix_cm9$import_100, na.rm = TRUE) < 106.5, min(prix_cm9$import_100, na.rm = TRUE) > 97.5  # dans l'axe
)
# Données du BEA : droit effectif et part des droits dans les impôts fédéraux (%)
stopifnot(
  nrow(effectif_cm9) == 97, !anyNA(effectif_cm9), proche(effectif_cm9$annee, 1929:2025),
  proche(round(taux_effectif_cm9(2024), 1), 2.6), proche(round(taux_effectif_cm9(2025), 1), 8.0),
  proche(round(taux_effectif_cm9(1946), 1), 9.7), proche(round(taux_effectif_cm9(1933), 1), 18.7),
  proche(effectif_cm9$annee[which.max(effectif_cm9$taux_effectif_pct)], 1933),          # pic : 1933
  # 2025 : le plus haut depuis 1946 (plus haut qu'en 1947-2024, plus bas qu'en 1946)
  max(effectif_cm9$taux_effectif_pct[effectif_cm9$annee %in% 1947:2024]) < taux_effectif_cm9(2025),
  taux_effectif_cm9(1946) > taux_effectif_cm9(2025),
  nrow(part_douane_cm9) == 97, !anyNA(part_douane_cm9),
  proche(part_douane_cm9$droits_md, effectif_cm9$droits_md),                             # mêmes droits perçus
  proche(round(part_douane_an_cm9(1931), 1), 19.8), proche(round(part_douane_an_cm9(2024), 1), 2.7),
  proche(round(part_douane_an_cm9(2025), 1), 7.5), part_douane_an_cm9(2025) < 10,       # moins d'un dixième
  proche(part_douane_cm9$annee[which.max(part_douane_cm9$part_douane_pct)], 1931),
  # 2025 : la part la plus haute depuis 1938
  max(part_douane_cm9$part_douane_pct[part_douane_cm9$annee %in% 1939:2024]) < part_douane_an_cm9(2025),
  part_douane_an_cm9(1938) > part_douane_an_cm9(2025)
)
# Données Eurostat mensuelles (Md€) : recoupement avec le tableau annuel de la page
stopifnot(
  nrow(export_cm9) == 44, !anyNA(export_cm9),
  proche(round(sapply(2023:2025, function(a) somme_brut_cm9(paste0(a, "-01-01"), paste0(a, "-12-01"))), 1),
         commerce_cm9$exportations),                                                    # 505,9 ; 535,6 ; 554,7
  proche(round(moy2024_export_cm9, 1), 44.5),
  export_cm9$date[which.max(export_cm9$export_cvs_md)] == as.Date("2025-03-01"),
  proche(round(max(export_cm9$export_cvs_md), 1), 67.6),
  proche(round(moy_export_cm9("2025-10-01", "2026-02-01"), 1), 38.8),
  proche(round(export_cm9$export_cvs_md[export_cm9$date == as.Date("2026-08-01")], 1), 45.0),
  # avril-décembre : 382,9 Md€ en 2025 contre 407,7 Md€ en 2024 (valeurs brutes)
  proche(round(somme_brut_cm9("2025-04-01", "2025-12-01"), 1), 382.9),
  proche(round(somme_brut_cm9("2024-04-01", "2024-12-01"), 1), 407.7),
  min(export_cm9$export_cvs_md) > 30, max(export_cm9$export_cvs_md) < 70                # dans l'axe
)
# Census Bureau et BLS : part de la Chine (%) et emploi industriel (millions)
stopifnot(
  nrow(chine_cm9) == 36, !anyNA(chine_cm9), proche(chine_cm9$annee, 1990:2025),
  proche(round(chine_an_cm9("part_chine_pct", c(2000, 2010, 2025)), 1), c(8.2, 19.1, 9.0)),
  proche(chine_cm9$annee[which.max(chine_cm9$part_chine_pct)], 2017),
  proche(round(chine_an_cm9("emploi_industrie_millions", c(2000, 2010, 2025)), 1), c(17.3, 11.5, 12.6)),
  # 2000-2010 : la part de la Chine fait plus que doubler, l'emploi industriel perd un tiers
  chine_an_cm9("part_chine_pct", 2010) > 2 * chine_an_cm9("part_chine_pct", 2000),
  proche(round(100 * (1 - chine_an_cm9("emploi_industrie_millions", 2010) /
                        chine_an_cm9("emploi_industrie_millions", 2000))), 33),
  max(chine_cm9$part_chine_pct) < 26, min(chine_cm9$emploi_industrie_millions) > 10      # dans les axes
)

# ---------------------------------------------------------------------------
# 11. Graphiques de données : répartition du coût des droits par revenu
#     (paragraphe « Par revenu » de la page, @fig-biens-revenu-quintiles et
#     @fig-cout-droits-deciles). Fichiers et provenance : data/cm9/SOURCES.md ;
#     CSV construits par data/cm9/preparer_revenu.R (jamais appelé au rendu).
# ---------------------------------------------------------------------------
# 11 a. BLS, Consumer Expenditure Surveys, quintiles de revenu avant impôt, 2023 :
#       dépense en biens (six postes) en % du revenu après impôt. 2023 et non 2024 :
#       le BLS n'a pas produit le revenu après impôt dans les tableaux 2024.
cex_cm9 <- utils::read.csv(here::here("data/cm9/depenses_biens_quintiles_us_2023_2024.csv"))
biens_q_cm9 <- cex_cm9$biens_pct_rev_apres[cex_cm9$annee == 2023 & cex_cm9$groupe %in% paste0("Q", 1:5)]
# 11 b. Yale Budget Lab, droits en vigueur au 24/08/2026, après substitution des achats :
#       coût annuel en % du revenu après impôts et transferts et en dollars de 2025.
ybl_cm9 <- utils::read.csv(here::here("data/cm9/cout_droits_deciles_yale_2026.csv"))
ybl_d_cm9 <- ybl_cm9[ybl_cm9$decile != "Total", ]
# 11 c. Tax Policy Center (cité dans le texte seulement) : hausse du taux moyen
#       d'imposition fédérale, en points de revenu monétaire élargi, 2026.
tpc_cm9 <- utils::read.csv(here::here("data/cm9/hausse_impot_droits_quintiles_tpc_2026.csv"))
tpc_pts_cm9 <- function(g) tpc_cm9$hausse_taux_moyen_pts[tpc_cm9$groupe == g]

#' Barres verticales étiquetées (« valeur % ») ; les deux extrêmes, à comparer, en rouge.
#' @param x étiquettes des groupes, dans l'ordre ; y valeurs en %
#' @param ymax, pas étendue et pas de l'axe vertical ; n_axe décimales des graduations
#' @param x_lab, y_lab, source_txt titres des axes et source (sous le graphique)
barres_revenu_cm9 <- function(x, y, ymax, pas, n_axe, x_lab, y_lab, source_txt, base_size = 16) {
  d <- data.frame(x = factor(x, levels = x), y = y)
  d$couleur <- ifelse(seq_along(y) %in% c(1, length(y)), couleurs_eco[["alerte"]], couleurs_eco[["demande"]])
  ggplot(d, aes(x, y)) +
    geom_col(aes(fill = couleur), width = 0.7) +
    # diapos : valeurs sans « % » (déjà sur l'axe), pour que dix étiquettes ne se touchent pas
    geom_text(aes(label = if (base_size > 16) virgule_cm9(y) else paste(virgule_cm9(y), "%"),
                  colour = couleur), vjust = -0.5,
              family = police_cours, size = base_size / 3.6) +
    scale_fill_identity() + scale_colour_identity() +
    scale_y_continuous(limits = c(0, ymax), breaks = seq(0, ymax, pas),
                       labels = function(v) paste(virgule_cm9(v, n_axe), "%"), expand = c(0, 0)) +
    labs(x = x_lab, y = y_lab, caption = source_txt) +
    theme_cours(base_size = base_size, donnees = TRUE) +
    theme(legend.position = "none", plot.caption = element_text(margin = margin(t = 10)))
}

#' Dépense en biens de consommation des ménages américains, en % du revenu après
#' impôt, par quintile de revenu avant impôt, 2023 (BLS).
#' @param base_size 16 (page) ou 24 (diapos)
graphe_biens_revenu <- function(base_size = 16) {
  diapo <- base_size > 16   # diapos : titres d'axe et source plus courts
  barres_revenu_cm9(
    c("20 % les plus\nmodestes", "2e", "3e", "4e", "20 % les plus\naisés"), biens_q_cm9,
    ymax = 60, pas = 10, n_axe = 0,
    x_lab = if (diapo) "Quintile de revenu avant impôt" else "Cinquième (quintile) de revenu avant impôt",
    y_lab = if (diapo) "% du revenu après impôt" else "Biens, en % du revenu après impôt",
    source_txt = if (diapo) "Source : BLS, Consumer Expenditure Surveys 2023 (23/10/2026)." else
      paste0("Source : BLS, Consumer Expenditure Surveys, 2023 (téléchargé le 23/10/2026) ;\n",
             "calcul de l'auteur."),
    base_size = base_size)
}

#' Coût annuel estimé des droits de douane américains en vigueur, en % du revenu
#' après impôts et transferts, par décile de revenu (Yale Budget Lab, 24/08/2026).
#' @param base_size 16 (page) ou 24 (diapos)
graphe_cout_droits_deciles <- function(base_size = 16) {
  diapo <- base_size > 16
  barres_revenu_cm9(
    ybl_d_cm9$decile, ybl_d_cm9$pct_revenu_postsub, ymax = 1.6, pas = 0.4, n_axe = 1,
    x_lab = if (diapo) "Décile (1 : plus modestes ; 10 : plus aisés)" else
      "Décile de revenu (1 : plus modestes ; 10 : plus aisés)",
    y_lab = if (diapo) "% du revenu disponible" else "Coût, en % du revenu disponible",
    source_txt = if (diapo) "Source : Yale Budget Lab (24/08/2026)." else
      paste0("Source : Yale Budget Lab, « The State of U.S. Tariffs », mise à jour du 24/08/2026\n",
             "(droits en vigueur, après substitution des achats ; téléchargé le 23/10/2026)."),
    base_size = base_size)
}

# Vérifications : chiffres du paragraphe « Par revenu » et des deux légendes
stopifnot(
  length(biens_q_cm9) == 5, nrow(ybl_d_cm9) == 10, identical(ybl_d_cm9$decile, as.character(1:10)),
  proche(biens_q_cm9, c(48.9, 26.8, 23.2, 19.9, 15.6)),                           # BLS, 2023
  proche(round(biens_q_cm9[1] / biens_q_cm9[5], 1), 3.1),                         # 3,1 fois
  proche(round(ybl_d_cm9$pct_revenu_postsub[c(1, 10)], 2), c(1.32, 0.42)),        # Yale, % du revenu
  proche(round(ybl_d_cm9$pct_revenu_postsub[c(1, 10)], 1), c(1.3, 0.4)),
  proche(round(range(ybl_d_cm9$pct_revenu_postsub[2:9]), 1), c(0.6, 0.8)),        # déciles 2 à 9
  proche(round(ybl_d_cm9$pct_revenu_postsub[1] / ybl_d_cm9$pct_revenu_postsub[10]), 3),   # trois fois
  proche(round(ybl_d_cm9$usd_postsub[c(1, 10)], -1), c(490, 2100)),               # environ 490 et 2 100 $
  proche(c(tpc_pts_cm9("Lowest Quintile"), tpc_pts_cm9("Top Quintile")), c(0.8, 0.6)),   # TPC, points
  max(biens_q_cm9) < 60, max(ybl_d_cm9$pct_revenu_postsub) < 1.6                  # dans les axes
)

# Trois mobilités (section « Biens, capitaux, travail » de la page) : chiffres cités dans le texte et la légende
stopifnot(
  nrow(mobilites_cm9) == 55, min(mobilites_cm9$annee) == 1970, max(mobilites_cm9$annee) == 2024,
  proche(round(mobilites_an_cm9("commerce_pct_pib", c(1970, 2024)), 1), c(25.8, 56.7)),
  proche(round(mobilites_an_cm9("ide_pct_pib", c(1970, 2007, 2024)), 1), c(0.5, 5.3, 1.2)),
  which.max(mobilites_cm9$ide_pct_pib) == match(2007, mobilites_cm9$annee),            # pic des IDE : 2007
  proche(round(mobilites_an_cm9("migrants_pct_pop", c(1990, 2024)), 1), c(2.9, 3.7)),
  sum(!is.na(mobilites_cm9$migrants_pct_pop)) == 8,                                    # 1990-2020 tous les 5 ans, puis 2024
  max(mobilites_cm9$commerce_pct_pib) < 85, max(mobilites_cm9$ide_pct_pib) < 7.5,
  max(mobilites_cm9$migrants_pct_pop, na.rm = TRUE) < 6                                # dans les axes
)

# Audit du 23/12/2026 : chiffres ajoutés ou corrigés dans la page
stopifnot(
  # exemple 3, point 5 : baisse de 2 €, prix intérieur 28 €
  proche(qd_cm9(28) - qo_cm9(28), 44), proche(2 * 44, 88),
  proche(2 * (28 - tarif_cm9$pm)^2 / 2, 64),                           # b + d
  proche(88 - 64, 24),                                                 # gain du pays
  # recettes nettes : 194,9 -> 173,2 Md$, soit -11 %
  proche(round(100 * (total_exercice("net", 2026) / total_exercice("net", 2025) - 1)), -11),
  # prix : septembre 2026, et jamais sous janvier 2025 depuis le 2 avril 2025
  proche(round(prix_cm9$import_100[prix_cm9$date == as.Date("2026-09-01")], 1), 106.0),
  proche(round(prix_cm9$conso_100[prix_cm9$date == as.Date("2026-09-01")], 1), 101.7),
  min(prix_cm9$import_100[prix_cm9$date >= as.Date("2025-04-01")], na.rm = TRUE) >= 100,
  # revenu, 1er et 5e quintiles : dépense totale / revenu, part des biens dans la dépense
  proche(round(cex_cm9$depense_pct_rev_apres[cex_cm9$annee == 2023 & cex_cm9$groupe %in% c("Q1", "Q5")]), c(209, 71)),
  proche(cex_cm9$biens_pct_depense[cex_cm9$annee == 2023 & cex_cm9$groupe %in% c("Q1", "Q5")], c(23.4, 21.9))
)
