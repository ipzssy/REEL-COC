# Contrôle qualité V6 — poursuite de la phase 9 (2026-12-13)

Résumé fidèle des instructions de l'utilisateur. Prime sur CQ_V5_INSTRUCTIONS.md en cas de conflit.

## Statut
F4 validée PROVISOIREMENT comme base d'équilibrage expérimentale. Ni l'économie ni la phase 9 ne sont validées.

## 1. F4
- Garder F4 et le retour arrière (`GameConfig.Balance`).
- Vérifier : gardiens 14 + 1,5 par biome (vérifier l'index de départ) ; planchers 0/4/8/13/18 % ; la force réduit le
  plancher au plus de moitié ; vraie différence entre les 5 tailles ; tout accessible par la progression gratuite ; aucun Robux.
- Vérifier la cohérence entre le graphique des profils et les totaux du rapport.

## 2. Économie
Analyser : biome 8 passant de 8,1 h à 14,8 h ; 108 milliards pour le gros œuf du biome 12 ; effet des Rebirth ; coûts
force/vitesse ; utilité réelle des montures, explorateurs, entraînement ; hors ligne ; profils débutant, occasionnel,
intermédiaire, avancé ; périodes sans activité intéressante. Sessions courtes agréables.
- Ne pas modifier prix ou récompenses définitivement sans présenter les résultats.
- **Ne jamais abaisser un seuil de validation pour faire passer un test** ; justifier chaque changement de critère ;
  conserver les anciens résultats.

## 3. Tests réels dans Studio (après autorisation d'afficher Studio)
12 biomes, 36 nids, 5 tailles ; profils sans bonus / bonus gratuits ; poursuites réussies et ratées ; changements de
cible ; déconnexion pendant le transport ; captures et retour au nid ; ni duplication ni perte ; animation du gardien
cohérente avec sa zone de capture. Distinguer simulations / tests automatisés avec avatars de test / vrais joueurs.

## 4. Gardiens
Modèles V5.1 + corrections V5.2 (G6, G8) ; agrandissement ×1,3 → ×1,9 provisoire ; zone de capture inchangée ;
pieds, queue, ailes, articulations, collisions, 8 animations ; 5 bruitages disponibles et réellement joués ;
imposants mais lisibles ; un seul gardien physique par biome.

## 5. PRIORITÉ : monde définitif (maquettes V2)
12 biomes, 11 transitions, 36 nids thématiques, 12 repaires, structures emblématiques, falaises, cascades,
végétation, cristaux, éclairages par biome, chemins lisibles. Identité propre à chaque biome (pas 12 chemins recolorés).
**Présenter les premières zones intégrées avant de généraliser.**

## 6. Village
Fontaine au dragon d'or, classements de performance, entrée monumentale, maisons détaillées, cascades, îles
flottantes, accès aux 4 bases, zone d'entraînement, zones d'événements. Vivant et agréable à parcourir.

## 7. Bases, Rebirth, vortex
4 bases identiques, 21 emplacements ; 12 évolutions visuelles ; vortex = stade de Rebirth seulement, jamais vendu ;
producteurs, orbes, entonnoir, récolteurs, stand de vente vérifiés ; aucune régression.

## 8. Entraînement et explorateurs
Selon maquettes : animations, gains, plafonds, améliorations gratuites, comportement et suivi des explorateurs,
pendant les poursuites, séparation des rôles, HUD PC / téléphone / tablette / console.

## 9. Optimisation
Mesures avant/après à conditions identiques (appareil, caméra, résolution, qualité, joueurs, créatures, durée).
FPS médian, ralentissements, mémoire, maillages, particules, faisceaux, lumières. Cas : 4 bases, 84 dragons,
vortex, lézards, gardiens. Objectifs 60 FPS PC, ≥ 30 FPS mobile ciblé, jamais annoncés sans mesure.

## 10. Ordre des lots
1 F4 · 2 carte et biomes · 3 village · 4 bases/Rebirth/vortex · 5 entraînement/explorateurs · 6 optimisation ·
7 Admin · 8 Chute Céleste · 9 saisons et Noël · 10 contrôle qualité global de la phase 9. Pas de phase 10 sans validation.

## 11. Autorisations
Travaux sans manipulation d'écran autorisés. **Demander explicitement avant d'afficher Studio ou de manipuler une
fenêtre.** Ne pas toucher à Netflix, aux navigateurs ni aux autres applications. Place privée et sauvegardes d'essai
uniquement. Ne rien publier, ne rien dépenser, ne pas toucher la sauvegarde personnelle.

## 12. Livrables par lot
Captures réelles Studio, vidéos si nécessaire, avant/après, chiffres, défauts restants, écarts aux maquettes, tests
faits, tests impossibles, commit GitHub. Mettre à jour documents, décisions, mémoire, plan. Les tests automatiques
seuls ne valident jamais une fonctionnalité.
