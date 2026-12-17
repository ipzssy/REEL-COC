# OUTILS_DESIGN_ALTERNATIVES.md — créer les interfaces sans abonnement (étude du 2026-12-17)

Demande : trouver des outils gratuits qui permettent **réellement** à Claude de créer et de modifier des interfaces
professionnelles. Figma reste installé (lecture seulement en offre gratuite, voir `OUTILS_EXTERNES.md`).
Sources : pages officielles lues le 2026-12-17 (liens en bas). **Rien n'est installé ni créé en dehors du test HTML → PNG.**
La direction artistique actuelle ne change pas avant validation du GDD V3.

## Comparaison
| | SVG / HTML → PNG (Chrome ou Edge sans fenêtre) | Penpot + MCP officiel | Lunacy + MCP local | Figma Starter | Canva |
|---|---|---|---|---|---|
| Création par Claude | **oui, testé** | oui (code via l'API Plugin) | oui (calques, SVG) | **non** (écriture réservée aux offres payantes) | génération IA, contrôle faible |
| Modification par Claude | oui (fichiers versionnés, diff Git) | oui | oui, avec annuler/rétablir | non | partielle |
| Composants | fichiers SVG + variables CSS (jetons) | oui : composants, variantes, jetons W3C | oui : composants, styles, variables | lecture | kits de marque payants |
| Icônes | vectorielles, écrites par Claude | vectorielles, import SVG | vectorielles + bibliothèque Icons8 (attribution) | lecture | contenus sous licence Canva |
| Animations | prototypes CSS, puis TweenService en Luau | transitions entre écrans seulement | prototypage basique | lecture | vidéo marketing |
| Export | PNG transparent, toute taille | PNG, JPG, WEBP, SVG, PDF, CSS | PNG, SVG, PDF | PNG / SVG (20 appels/mois) | PNG, PDF, MP4 |
| Automatisation | totale, sans compte ni quota | MCP + onglet Penpot ouvert dans le navigateur | MCP local, sans navigateur | 20 appels par mois | environ 20 requêtes/min |
| Gratuit | sans limite | cloud : 8 membres, 10 Go, 7 jours d'historique ; auto-hébergé : illimité | logiciel gratuit ; 10 documents en ligne | oui, très limité | fonctions clés en Pro |
| Qualité atteignable | très bonne pour l'interface, moyenne pour l'illustration détaillée | professionnelle (outil de niveau Figma) | professionnelle | — | marketing |
| Licence | libre | open source (MPL-2.0), format ouvert | propriétaire gratuit | propriétaire | licence de contenu Canva |
| Maturité du MCP | — | jeune : bug d'export SVG (#10878), forte consommation de jetons | non testé | stable | stable |

Écartés : Pixso (siège payant), Framer (sites web, gratuité temporaire), Excalidraw / tldraw (croquis seulement).
Canva : réservé au marketing.

## Raccordement à Roblox Studio (commun à toutes les solutions)
- Image ≤ 1024 × 1024 : au-delà, Roblox réduit l'image, ce qui casse les découpes d'atlas. Formats PNG, JPG, BMP, TGA.
  Chaque envoi passe par la modération et crée un nouvel id (pas de mise à jour d'une image).
- Envoi : outil Studio `upload_image` (MCP), ou Open Cloud `POST /assets/v1/assets` avec une clé API à la permission
  « assets » (jamais dans le dépôt).
- Boutons extensibles : `ScaleType = Slice` + `SliceCenter`. Les marges sont notées dans un manifeste.
- Aucun outil ne produit un ScreenGui : la structure est toujours reconstruite en Luau. Les animations se font avec TweenService.

## Test réel (2026-12-17) : `OUTILS_TEST/chaine_html_png/`
Bouton HTML/CSS et icône SVG (exemples **neutres**, pas la direction artistique du jeu) rendus par Edge sans fenêtre :
`msedge --headless=new --default-background-color=00000000 --window-size=W,H --screenshot=… fichier.html`.
Résultat : PNG 512 × 160 et 256 × 256, fond **transparent** vérifié (alpha 0 au coin), contour, dégradé, ombre portée
et texte détouré corrects. Aucune fenêtre affichée. Envoi vers Roblox non refait ici : la chaîne PNG → `upload_image`
a déjà servi pour les images Blender.

## Recommandation (PROVISOIRE, décision du propriétaire et de ChatGPT)
1. **Chaîne principale : SVG / HTML écrits par Claude → PNG → Roblox.**
   - Aucun compte, aucun quota, résultats reproductibles. Sources et rendus dans GitHub, donc lisibles par ChatGPT.
   - Organisation proposée : `UI/source/` (SVG, HTML), `UI/jetons.json` (couleurs, rayons, contours, ombres, au format
     W3C, importable dans Penpot), `UI/export/` (PNG ≤ 1024), `UI/manifeste.json` (tailles, SliceCenter, ids Roblox).
   - Limite : les icônes très illustrées restent plus belles dans Blender (rendu 3D, comme `blender/icones/`) → les
     deux se combinent.
2. **Canevas de relecture : Penpot (cloud gratuit)**, quand le propriétaire veut voir et retoucher lui-même les écrans
   PC / téléphone / tablette / console. Le MCP distant officiel fonctionne une fois le compte connecté. Exporter une
   archive `.penpot` dans GitHub après chaque séance, car l'historique gratuit n'est que de 7 jours.
3. **Lunacy** : solution de remplacement si Penpot s'avère instable (MCP local plus complet, mais logiciel propriétaire).

Ce que le propriétaire doit faire pour Penpot (si retenu) :
- créer un compte gratuit sur penpot.app ;
- Claude ajoute ensuite le serveur MCP (`claude mcp add --transport http penpot https://design.penpot.app/mcp/stream`) ;
- le propriétaire fait `/mcp` → Authenticate → « Allow access », puis, dans un fichier Penpot, MCP → Connect.

## Sources
- https://penpot.app/pricing · https://help.penpot.app/mcp/ · https://github.com/penpot/penpot/tree/develop/mcp
- https://help.penpot.app/user-guide/design-systems/design-tokens/ · https://github.com/penpot/penpot/issues/11729
- https://lunacy.docs.icons8.com/mcp/ · https://lunacy.docs.icons8.com/subscriptions
- https://developers.figma.com/docs/figma-mcp-server/rate-limits-access/ · https://www.canva.com/help/mcp-canva-usage/
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/cloud/guides/usage-assets.md
- https://create.roblox.com/docs/reference/engine/classes/ImageLabel
