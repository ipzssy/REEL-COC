--!strict
-- Déclaration unique des remotes. Le serveur les crée, le client les attend.
-- Règle : le client n'envoie que des INTENTIONS (ids, indices) ; jamais de montant, rareté ou résultat.

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = {}

Net.Events = {
	"StateSync", -- S->C : état public du profil (argent, sac, niveaux...)
	"AdminHello", -- C->S : () demande son rôle ; le serveur ne répond qu'aux membres de l'équipe (phase 9)
	"AdminRequest", -- C->S : (commande: string, paramètres: table, jeton de confirmation: string?) revalidés serveur
	"AdminReply", -- S->C : réponses de l'Admin (rôle, résultats, demandes de confirmation) — équipe seulement
	"Notify", -- S->C : notifications (œuf rare, erreurs, récompenses)
	"OfflineSummary", -- S->C : récapitulatif de retour
	"HatchReveal", -- S->C : affichage de l'éclosion (espèce, taille, mutation, stats) — résultat déjà acté serveur
	"BuyUpgrade", -- C->S : (upgradeId: string, quantité: number?)
	"BuySlot", -- C->S : ()
	"Teleport", -- C->S : ("Home" | "Wild")
	"RollLizard", -- C->S : (rollSlot: number)
	"BuyRolledLizard", -- ancien (adoption retirée le 2026-12-18) : plus écouté
	"LancerRoll", -- C->S : () — Roll sur socles : un lancement GRATUIT pour tous les socles (RollService, V324)
	"AdopterLezard", -- C->S : (socle: number) — V324 : adopter le lézard tiré sur ce socle (prix en pièces du jeu)
	"Intro", -- C->S : ("passer" | "anneaux") — V324 : introduction (IntroService ; le serveur vérifie tout)
	"Cadeau", -- C->S : ("reclamer") — V324 : cadeau quotidien (CadeauxService ; jour vérifié par le serveur)
	"Rebirth", -- C->S : ()
	"PlaceEgg", -- C->S : (eggUid: string)
	"HatchReady", -- C->S : () éclore tous les œufs prêts
	"AssignDragon", -- C->S : (dragonUid: string, slot: number)
	"EquipBest", -- C->S : (critère : "production" | "vitesse" | "puissance" | "general") — phase 2 intégration
	"UpgradeDragon", -- C->S : (dragonUid: string, kind: "Level" | "Speed") — phase 6
	"SetSetting", -- C->S : (key: string, value: any)
	"SetDragonRole", -- C->S : (uid, "none"|"companion"|"mount", compagnon remplacé?) — phase 7
	"BuySaddle", -- C->S : (id de selle)
	"EquipSaddle", -- C->S : (id de selle)
	"ToggleMount", -- C->S : () monter / descendre
	"VolMonture", -- C->S : ("decoller" | "atterrir") — §0.4 vol en monture (intention ; le serveur valide)
	"FuseDragons", -- C->S : (uidA, uidB, confirmé: boolean) — phase 7
	"ToggleDragonLock", -- C->S : (uid) — phase 7, cadenas anti-suppression
	"FusionReveal", -- S->C : résultat d'une fusion (affichage)
	"ReleaseDragon", -- C->S : (uid) — phase 8, libère un dragon non protégé
	"RestLizard", -- C->S : (uid, au repos: boolean) — phase 8
	"SetLizardRole", -- C->S : (uid, "explorer" | "harvester") — phase 9
	"BuyExplorerSlot", -- C->S : () — phase 9, emplacement d'explorateur en pièces
	"UpgradeExplorer", -- C->S : (uid) — phase 9, niveau d'explorateur en pièces
	"Training", -- C->S : ("buy" | "start" | "stop") — phase 9, station d'entraînement du village
	"Tutorial", -- C->S : ("pause" | "resume" | "skip") — phase 8
	"IndexOpened", -- C->S : () ouverture de l'Index (assistance) — phase 8
	"Assistance", -- C->S : ("complet" | "discret" | "aucun" | "chemin_on" | "chemin_off" | "plus_tard") — refonte V2
	"Bienvenue", -- C->S : ("vue" | "caresse") — V253 première expérience (accueil du dragon de départ, 1re caresse)
	"Bapteme", -- C->S : ("commencer" | "atterrir") — V253 baptême de l'air (intention ; BaptemeService décide)
	"ForceTraining", -- ancien (station de Force retirée le 2026-12-18) : plus écouté
	"Piste", -- C->S : ("quitter") — Piste draconique (PisteService) : quitter la piste tout de suite
	"UseMutationItem", -- C->S : (itemId, "dragon" | "egg", uid) — phase 7, fiole de mutation garantie
	-- Arène « Colisée des Blasons » (finalisation, ArenaService) : intentions seulement, tout est revalidé serveur
	"ArenaSetTeam", -- C->S : (place 1-3, dragonUid: string ; "" = vider)
	"ArenaQueue", -- C->S : ("classe" | "entrainement", difficulté: string?)
	"ArenaCancel", -- C->S : () quitter la file
	"ArenaPick", -- C->S : (indice 1-3 dans l'équipe) dragon de la manche
	"ArenaAction", -- C->S : ("esquive" | "capacite" | "ultime")
	"ArenaForfeit", -- C->S : () abandon (défaite classée, sans aucune perte matérielle)
	"ArenaClaimReward", -- C->S : (rewardId: string) échange en médailles ou porter un titre
	"ArenaProfile", -- S->C : rang, points, médailles, équipe, récompenses, classement (affichage)
	"ArenaState", -- S->C : instantané du combat à 10 Hz (PV, jauges, recharges, préparations)
	"ArenaEvent", -- S->C : phases du match et événements de combat (télégraphes, coups, esquives) pour les effets
}
Net.Functions = {
	"GetCatalogOdds", -- C->S : (kind) -> probabilités affichées
	"PreviewRebirth", -- C->S : () -> pertes/gains
}

local folder: Folder
if RunService:IsServer() then
	folder = Instance.new("Folder")
	folder.Name = "Remotes"
	for _, name in Net.Events do
		local r = Instance.new("RemoteEvent")
		r.Name = name
		r.Parent = folder
	end
	for _, name in Net.Functions do
		local r = Instance.new("RemoteFunction")
		r.Name = name
		r.Parent = folder
	end
	folder.Parent = ReplicatedStorage
else
	folder = ReplicatedStorage:WaitForChild("Remotes") :: Folder
end

function Net.event(name: string): RemoteEvent
	return folder:WaitForChild(name) :: RemoteEvent
end

function Net.func(name: string): RemoteFunction
	return folder:WaitForChild(name) :: RemoteFunction
end

return Net
