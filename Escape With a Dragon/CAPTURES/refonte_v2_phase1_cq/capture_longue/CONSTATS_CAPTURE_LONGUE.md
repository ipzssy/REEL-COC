# Capture longue : vraie session de début de jeu (CQ phase 1, §7)

**Fichier :** `session_debut_de_jeu.mp4` (17 min 25 s, 1280 × 688, copie allégée pour GitHub).
L'original en pleine qualité (1920 × 1032, 141 Mo) est conservé sur le PC : `session_debut_de_jeu_ORIGINAL_1920.mp4`.
`essai_10s.mp4` : essai préalable de 10 s.

## Conditions (vérifiées)
- 2026-12-14, de 16 h 48 à 17 h 06, avec votre accord. Seule la fenêtre de la place privée de test (v172) est filmée,
  par ffmpeg (`gfxcapture`, titre de fenêtre « EWAD »). Aucune autre application n'apparaît.
- Profil neuf (`ProfilVierge` = `cq_capture_longue4`), jamais votre sauvegarde. **Aucune commande d'administration,
  aucune pièce ni aucun objet ajouté.** Le personnage est déplacé par l'outil de navigation de Studio (vrais
  déplacements du personnage) ; les invites sont activées avec la vraie touche E et les menus avec de vrais clics.
- Pas de son (la capture de fenêtre n'enregistre pas l'audio). Un seul joueur. Pas de vrai téléphone.

## Déroulé (minutes de la vidéo, approximatives)
| Min | Ce qu'on voit |
|---|---|
| 0–3 | **Première tentative abandonnée** : le bouton « Poser » ne fait rien. Cause : une de mes lectures de diagnostic côté serveur avait dédoublé un canal réseau (défaut connu de l'outil Studio, pas du jeu). Arrêt et nouvelle session neuve. |
| 3–4 | Nouvelle session : « Bienvenue », flèche vers la base, Brindeflamme posé sur la dalle (touche E) : +40 /min. |
| 4–5 | La nuit tombe (production ×2, zone sauvage fermée). Première orbe ramassée, vendue. |
| 5–7 | Zone sauvage (Prairie) : premier œuf volé au nid proche, poursuite du gardien, retour, œuf posé dans l'incubateur. |
| 7–9 | Roll gratuit (Lézardeau), éclosion : **Ventelot Or** (mutation), posé automatiquement (+141 /min). |
| 9–12 | Première amélioration (Vitesse des lézards), nuit, adoption du lézard à 250 pièces. |
| 12–16 | Retour à la Prairie : œuf du nid lointain volé, **rattrapé par le gardien** à la sortie du biome, œuf rendu au nid. |
| 16–17 | La nuit renvoie le joueur au village ; vente (+139), achats Force et Vitesse du joueur. Fin. |

## Constats sur le jeu (à corriger en phase 2 si vous validez)
1. **Notifications par-dessus les boutons principaux** : « Œuf prêt à éclore », « Le jour se lève », « Nouveau lézard »
   s'affichent en bas à gauche et cachent le bouton « Adopter » ou « Lancer le Roll » dans le menu Roll. « Bravo ! » coupe
   aussi la fin du texte du conseil.
2. **Bulle du tutoriel par-dessus les menus** : elle cache le bouton « Adopter 250 » et le nom du lézard dans le résultat
   du Roll, une carte du menu Améliorer et le bas de l'aide. La flèche du tutoriel cache le titre « Vitesse du joueur » et
   le compteur de pièces du menu.
3. **Ordre du tutoriel** : il fait acheter « Vitesse des lézards » (200) juste avant le Roll, dont le lézard coûte 250 :
   le joueur ne peut pas l'adopter tout de suite (138 pièces). Il faut ~1 min d'attente.
4. **Le tutoriel saute des étapes** : « Un Roll gratuit » est passé à « Aide-le ! » puis revenu plus tard ; après le Roll,
   il passe directement à « À toi de jouer ! » alors que l'adoption n'est pas faite.
5. **Conseil retiré après 60 s** (correction de ce CQ) : à la première tentative, la consigne « Pose Brindeflamme » a
   disparu avec son invite sur la dalle. Pour une étape bloquante du tutoriel, ce retrait n'est pas souhaitable :
   proposition, ne jamais retirer les conseils du tutoriel obligatoire.
6. **Carte du dragon muté** : l'image de la carte de Ventelot reste verte alors que le modèle est doré (Or).
7. **La nuit interrompt les sorties** : 1 min de nuit toutes les 6 min (valeurs déjà validées). À deux reprises, elle a
   fermé la zone sauvage ou renvoyé le joueur au village pendant une sortie. Simple remarque, aucune valeur à changer.
8. Gardien : avec l'œuf du nid lointain (vitesse 12,6 contre 14 pour le gardien dans son biome), rattrapé. Conforme au
   comparatif des poursuites (« nid lointain très dangereux »).

## Ce qui a bien fonctionné
Pose du dragon, production, nuit ×2, ramassage, vente automatique, vol d'œuf, poursuite, incubation, éclosion avec
cinématique et carte, Roll gratuit puis adoption, améliorations (l'aide du bas se met à jour aussitôt), expulsion de nuit.
Aucune erreur du jeu dans la console (seulement un avertissement de ressource sonore déjà connu : `rbxassetid://203785492`).

## Limites et incidents de l'outil (pas du jeu)
- Les clics de l'outil Studio étaient décalés de 58 pixels (barre du haut de Roblox) au début : plusieurs clics sont tombés
  à côté des boutons et ont fermé les menus (min 8–11). Ce n'est pas un défaut du jeu.
- Vers 17 h 03, après la capture par le gardien, la vitesse du personnage est restée à 0 côté joueur alors que le serveur
  l'avait bien remise à 18. Cause **probable** : l'outil de navigation a restauré la vitesse 0 qu'il avait mémorisée
  pendant l'étourdissement. Non confirmé sur un vrai client : à vérifier en jouant vous-même (se faire rattraper, puis
  bouger).
- L'outil de clic s'est bloqué 5 minutes (17 h 06) : l'enregistrement s'arrête là. Les dernières secondes, abîmées par
  l'arrêt, ont été coupées (17 min 25 s gardées).
