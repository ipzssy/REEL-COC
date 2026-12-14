# Inventaire : étude d'une capacité initiale de 200 dragons (CQ final phase 1, §4)

**Étude seulement. Aucun plafond n'est appliqué, aucune suppression automatique n'existe ni n'est prévue.**
Aujourd'hui le jeu n'a **aucune limite** de dragons : un joueur peut en accumuler sans fin.

## Taille réelle des sauvegardes (mesurée)
Profil « joueur avancé » complet (toutes les catégories d'Index pleines, 40 lézards, 50 reçus d'achat, dragons avec
tous leurs champs), encodé en JSON comme les DataStores (limite Roblox : 4 Mo par clé). Script : `tools/mesure_sauvegarde.luau` ; résultats : `../inventaire/taille_sauvegarde.csv`.

| Dragons | Taille | Part de la limite |
|---|---|---|
| 24 | 12,1 Ko | 0,29 % |
| 100 | 24,5 Ko | 0,60 % |
| **200** | **40,9 Ko** | **1,00 %** |
| 500 | 90,1 Ko | 2,20 % |
| 1000 | 172,1 Ko | 4,20 % |

**Conclusion** : la sauvegarde n'est pas ce qui limite. Un dragon coûte environ 170 octets. Ce qui limite vraiment :
1. **La synchronisation vers le joueur** : l'état envoyé au client contient la liste des dragons. Avec 200 dragons, environ
   35 Ko par envoi : à mesurer dans Studio avant de fixer le plafond (fréquence des envois, téléphone).
2. **L'interface** : une liste de 200 cartes doit rester fluide sur téléphone (chargement progressif nécessaire).

## Proposition (PROVISOIRE, à valider)
- Capacité de départ **200**, extensible plus tard par des objectifs gratuits (jamais seulement en Robux).
- **Affichage permanent** de la capacité : « 143 / 200 » dans le menu Dragons, orange à 90 %, rouge à 100 %.
- **Inventaire plein** : l'œuf éclos va en « réserve d'attente » (n'est jamais perdu) ; le joueur choisit quoi faire.
  **Aucune suppression automatique.**
- **Recherche** (existe) par nom ; **tri** (existe : rareté, production) à compléter par niveau, date, biome.
- **Favoris** (champ `favori` déjà dans la sauvegarde) : étoile, filtre « favoris ».
- **Protection** (cadenas, existe) : un dragon protégé ne peut être ni libéré, ni fusionné, ni vendu.
- **Fusion des doublons** : bouton « Fusionner les doublons » qui propose la liste des paires possibles, avec
  confirmation et sans jamais toucher aux dragons protégés ou posés.
- **Gestion du surplus** : « Libérer » plusieurs dragons à la fois contre une petite récompense (pièces ou progression
  de collection), avec récapitulatif et confirmation. Jamais de dragon Légendaire ou plus sans double confirmation.

## À faire avant de fixer le plafond
Mesurer dans Studio : poids réel des envois au client avec 200 dragons, fluidité du menu Dragons sur téléphone. Les
deux mesures demandent un profil de test rempli (jamais votre sauvegarde).
