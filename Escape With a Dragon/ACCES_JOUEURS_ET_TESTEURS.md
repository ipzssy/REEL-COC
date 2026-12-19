# Jouer hors Studio et inviter 3 testeurs

**Mise à jour du 2026-12-19 : version jouée = V323** (publiée par Claude avec ton accord, expérience toujours privée).
Version jouable précédente : V296 (historique des versions). Tag git `v323-essai-prive`.


Version jouée par les testeurs : **V296** de la place privée = V294 + correction de la caresse du dragon
(publiée le 2026-12-18 par Claude, avec ton accord, en mode Essai). Point de restauration : **V294** (tag git
`v1-candidate-finale`). Le jeu reste en mode **Essai** (« Playtest ») : seuls toi, les éditeurs et les testeurs invités peuvent
y entrer. **Rien n'est rendu public.**

- Place privée : **106636963352161** (expérience 10783922406), lien direct : https://www.roblox.com/games/106636963352161
- Jeu principal 106866125914148 : **non touché**. Les sauvegardes de la place privée sont séparées (autre expérience).

## 1. Rendre une version jouable (déjà fait pour la V296 ; à refaire après chaque nouvelle version)
Dans Studio, l'enregistrement (« Save », Team Create) crée une version mais ne change pas celle que reçoivent les
joueurs. Il faut **publier la place privée** (cela met à jour le jeu privé, sans le rendre public) :
1. Ouvrir Roblox Studio > la place « EWAD - Stockage de données de test (privé) ».
2. Vérifier : Fichier > Historique des versions, la dernière version est la 294 (ou plus récente si Studio a fait un
   enregistrement automatique sans changement).
3. Fichier > **Publier sur Roblox** (Alt+P).
4. Creator Hub > Créations > l'expérience privée > **Gérer l'audience** : laisser **Essai / Playtest**. Ne pas choisir
   **Public**.

## 2. Jouer depuis ton PC
1. Fermer Studio (pas obligatoire).
2. Ouvrir https://www.roblox.com/games/106636963352161 en étant connecté avec ton compte (propriétaire), puis **Jouer**.
   Le jeu se lance dans l'application Roblox. Un filigrane « aperçu » peut s'afficher : c'est normal en mode Essai.

## 3. Jouer depuis ton téléphone
1. Installer l'application Roblox et se connecter avec **le même compte**.
2. Ouvrir le lien ci-dessus sur le téléphone (envoie-le-toi par message) : il ouvre la page du jeu dans l'application.
3. Toucher **Jouer**. C'est le premier essai sur un **vrai** téléphone : noter tout bouton trop petit ou caché.

## 4. Inviter 3 personnes (« testeurs anticipés », jusqu'à 10)
Conditions Roblox (annonce d'octobre 2026 et documentation officielle) :
- ton compte doit avoir fait la **vérification d'âge** (pièce d'identité ou estimation faciale) ;
- chaque testeur doit être **ami Roblox** avec ton compte et avoir fait sa vérification d'âge ;
- même tranche d'âge que toi, sinon il faut être **Amis de confiance** (Trusted Friends) ;
- l'option « Aperçu de jeux » ne doit pas être coupée sur leur compte (contrôle parental pour les moins de 16 ans).

Procédure (au choix) :
- **Studio** : bouton **Collaborer** (en haut à droite) > onglet **Testeurs anticipés** (Early testers) > ajouter les
  3 amis > **Enregistrer**. Ils reçoivent une notification ; le bouton **Copier le lien** donne le lien à leur envoyer.
- **Creator Hub** : Créations > l'expérience privée > Configurer > **Autorisations** > Collaborateurs > même liste.

Ne pas leur donner la permission **Modifier** (Edit) : elle ouvre la place dans Studio. Un testeur n'a besoin d'aucun
rôle dans `AdminRoles` (le panneau d'administration reste réservé au propriétaire).

## 5. Partie à 4
0. **À régler une fois par toi** : Creator Hub > Créations > l'expérience privée > Places > la place > Configurer >
   **Taille du serveur = 4** (actuellement **50**, lu le 2026-12-18). Sinon un 5e joueur entre dans le serveur et le jeu
   l'exclut (« Serveur complet. ») au lieu de l'envoyer dans un autre serveur. (Claude n'a pas le droit
   `universe-place:write` pour le faire.)
1. Toi : lancer le jeu en premier.
2. Les testeurs : ton profil Roblox > **Rejoindre** pendant que tu joues (le plus sûr pour arriver dans ton serveur),
   ou le lien du jeu. Le jeu est prévu pour 4 joueurs par serveur (réglage « joueurs max » de la place à vérifier
   dans Creator Hub > Configurer > Places si un testeur arrive seul dans un autre serveur).
3. À vérifier ensemble : 4 bases occupées, vol d'œufs entre joueurs, Arène à 2, Renaissance, sauvegarde après
   déconnexion et reconnexion, lisibilité sur téléphone.
4. Noter les problèmes (heure, joueur, appareil, ce qui s'est passé) ; une capture ou une vidéo aide beaucoup.

## 6. Revenir en arrière
La V294 reste le point de restauration : Studio > Fichier > Historique des versions > V294 > Restaurer, puis publier
de nouveau. Le code correspondant est le tag git `v1-candidate-finale`.
