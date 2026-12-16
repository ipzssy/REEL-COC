# Suivi visuel — 2026-12-16 (nuit) : phase 3, lot 3 (virages, sons des créatures, plan de prises)

**Statut :** PROVISOIRE, en attente de validation — place privée v230.

## Nouveautés
- **Virages** : les dragons s'inclinent dans les courbes de leur trajet (tour du vortex surtout, jusqu'à 35°) et
  la monture s'incline en vol (16° au plus, le cavalier reste droit). Retour à plat une fois posés.
- **Sons originaux** (synthétisés, aucun échantillon externe) joués avec les gestes : salut (trille), caresse
  (ronronnement), flaire (reniflements), gratte (griffes sur la pierre), décollage (battement d'aile). Hauteur selon
  la taille du dragon, volume « Effets », portée 70 studs. Fichiers : [blender/sons](../../blender/sons) (`dragon_*.wav`).
- **Plan de prises automatique** : `tools/visite/prises.luau` (20 prises : vues aériennes, village, 4 bases,
  12 biomes, gros plans), pour compléter la visite dès que Studio peut passer au premier plan.

## Preuves (mesures en jeu, Studio en arrière-plan : aucune image du monde)
- Les 5 sons se chargent dans Roblox (durées 0,35 à 1,6 s) ; pendant un Salut, le son est attaché au dragon et joue
  (Alpha Draconis, hauteur 0,74 : grand dragon, son plus grave).
- Roulis maximal relevé sur les dragons en vol de la base 1 pendant 20 s : 33,4°.
- Monture en chute avec rotation : roulis jusqu'à 5,5° en l'air, 0° une fois posée (essai court, 17 images).
- Non vérifié : rendu visuel et écoute réelle (à faire au premier plan) ; modération des sons « en cours d'examen »
  par Roblox au moment de l'envoi, mais ils se chargeaient déjà en Studio.
