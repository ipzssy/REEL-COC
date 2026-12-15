# Maquettes V2 « Royaume draconique » : animations et sons prévus

**Statut : intention de conception seulement.** Rien n'est intégré ni testé dans Roblox. Aucun son n'est choisi.
Ce document répond au point 9 de la consigne (« animations fluides et sons cohérents ») et sert de cahier des charges
pour l'intégration, qui n'aura lieu qu'après votre validation.

## 1. Principes communs
- **Durées courtes :** 120 à 260 ms pour un retour d'interface, 400 à 900 ms pour une récompense. Le joueur n'attend
  jamais la fin d'une animation pour agir (les clics restent possibles).
- **Courbes :** `Back Out` (léger dépassement) pour ce qui apparaît, `Quad In` pour ce qui disparaît, `Sine InOut`
  pour les boucles. Aucune boucle rapide ni aucun clignotement fort (confort et accessibilité).
- **Option « Réduire les animations »** dans Paramètres : remplace les mouvements par de simples fondus.
- **Téléphone :** mêmes durées, effets de particules divisés par deux, pas de flou.
- **Sons :** trois réglages de volume séparés (Musique, Effets, Interface). Un même son ne peut pas se répéter plus
  de 8 fois par seconde. Aucun son agressif pour un échec : le refus est sourd et bref.

## 2. Boutons (charte : 5 familles × 5 états)
| État | Animation | Son |
|---|---|---|
| Survol (PC) | agrandissement à 104 % en 120 ms, halo doré | aucun |
| Appui | enfoncement de 4 px, ombre réduite, 80 ms | « clic de pierre » court, grave |
| Relâché | retour en 160 ms, `Back Out` | aucun |
| Indisponible | secousse horizontale de 3 px, 2 allers-retours, 180 ms | « bois sourd » très bref |
| Sélectionné | liseré doré qui respire (opacité 70 → 100 %, 1,6 s, boucle) | aucun |

## 3. Panneaux (ouverture et fermeture)
- **Ouverture :** fond assombri en 150 ms ; le panneau monte de 24 px et passe de 92 à 100 % en 220 ms (`Back Out`) ;
  la bannière à têtes de dragon arrive 60 ms après, les quatre coins en aile s'ouvrent avec un léger retard.
- **Fermeture :** 140 ms, `Quad In`, sans retard.
- **Une personnalité sonore par menu :**

| Menu | Son d'ouverture | Ambiance tant qu'il est ouvert |
|---|---|---|
| Antre des dragons (inventaire) | souffle grave + écailles qui frottent | aucune |
| Marché royal (boutique) | clochette de marché + tissu de l'auvent | brouhaha de marché très bas, optionnel |
| La forge (améliorations) | coup de marteau sur enclume | crépitement de braises très bas |
| Autel des stades (Rebirth) | carillon cristallin montant | bourdonnement magique doux |

## 4. Moments de récompense
| Moment | Animation | Son |
|---|---|---|
| Achat d'amélioration | la valeur avant → après glisse et grossit (300 ms) ; étincelles depuis l'enclume ; la jauge se remplit segment par segment | marteau + tintement métallique, ton qui monte avec le niveau |
| Pièces reçues | le compteur roule (400 ms) ; 3 à 6 pièces volent vers la plaque | cliquetis de pièces, plus dense pour les grosses sommes |
| Collecte d'orbes | les orbes filent vers le sac ; « 10 / 15 » rebondit | « bulle » courte, hauteur variable (évite la répétition) |
| Dragon équipé (« POSÉ ») | l'étiquette tombe en tournant légèrement (200 ms) | petit rugissement propre à la famille du dragon |
| Mutation | le calque de mutation balaie le portrait de gauche à droite (600 ms) | son propre à chaque mutation (Or = carillon, Diamant = cristal, Radioactif = grésillement, etc.) |
| Rareté (révélation) | le cimier apparaît en dernier, avec un éclat d'autant plus long que la rareté est haute | 12 notes de révélation, une par rareté, de plus en plus riches |
| Renaissance | la roue tourne jusqu'au nouveau médaillon (900 ms), qui s'allume ; le vortex se recolore ; écran blanc doux de 200 ms | accord montant puis souffle de vortex ; aucun son de foule ni d'alarme |

## 5. Marché royal : ce qui est interdit
- Pas de minuteur, de compte à rebours, de clignotement « offre limitée » ni de son d'urgence.
- Pas d'animation qui attire vers un achat pendant que le joueur fait autre chose.
- Le bouton « Détails » ouvre une fiche (contenu, prix, conditions) **avant** tout achat ; l'achat demande une
  confirmation.

## 6. Structures physiques (concepts)
- Forge : fumée et braises en boucle lente ; coup de marteau espacé (toutes les 6 à 10 s) audible à moins de 30 studs.
- Autel : les 12 alvéoles s'allument au fil des stades ; le vortex tourne lentement (une rotation en 12 s).
- Atelier : le chariot d'orbes avance sur ses rails quand un lézard transporte ; grincement léger.
- Sanctuaire : une lueur par couveuse occupée ; battement lumineux lent quand un œuf est prêt.
- Entraînement : flammes des anneaux en boucle. Mécanique à définir avant tout son.

## 7. Sources sonores (droits)
- Seules sources acceptées : sons créés pour le projet, ou sons dont la licence autorise l'usage commercial dans un
  jeu Roblox, **avec la preuve conservée** (lien, licence, date) dans `AUDIO.md`.
- La bibliothèque de Roblox ne suffit pas à elle seule : vérifier pour chaque son qu'il est utilisable dans un jeu
  publié.
- Aucun son repris d'un autre jeu, d'une vidéo de référence ou d'une musique connue.
- Aucune dépense : pas de pack payant sans votre accord.

## 8. Limites
- Rien de ce qui précède n'est programmé : les maquettes sont des images fixes.
- Les durées sont des valeurs de départ, à régler en jeu sur PC et sur téléphone.
- Je n'ai pas accès à un vrai téléphone : le confort mobile devra être vérifié par vous ou par des testeurs.
