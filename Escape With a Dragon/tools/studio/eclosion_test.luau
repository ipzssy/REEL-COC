-- Barre de commande Studio (Play, vue SERVEUR) : rejoue la cinématique d'éclosion pour 4 paliers de rareté,
-- sans créer de dragon (affichage seul). Choisit une espèce par palier dans le catalogue.
local RS = game:GetService("ReplicatedStorage")
local Catalog = require(RS.Shared.Catalog)
local remote = RS.Remotes.HatchReveal
local plr = game.Players:GetPlayers()[1]
local wanted = { "Commun", "Rare", "Legendaire", "Cosmique" }
for _, rar in wanted do
	for _, d in Catalog.DragonList do
		if d.rarity == rar then
			remote:FireClient(
				plr,
				{ species = d.id, size = "Moyen", mutation = "Normal", power = d.baseStats.power, orbValue = 42 }
			)
			print("[test éclosion] envoyé :", d.name, rar)
			break
		end
	end
end
