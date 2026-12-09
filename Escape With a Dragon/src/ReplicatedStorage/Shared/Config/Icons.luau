--!strict
-- Icônes originales de l'interface (blender/icones/icon_<clé>.png, générées par blender/scripts/icons.py).
-- Tant que `id` est vide, l'emoji de repli s'affiche. Après import dans Roblox (Studio > Asset Manager >
-- Import > Images), coller l'identifiant "rbxassetid://<nombre>" dans `id` : toute étiquette dont le texte
-- commence par l'emoji affiche alors l'image (Theme.iconize), sans autre modification du HUD.
export type Icon = { emoji: string, id: string }

local Icons: { [string]: Icon } = {
	coin = { emoji = "🪙", id = "" },
	egg = { emoji = "🥚", id = "" },
	dragon = { emoji = "🐉", id = "" },
	lizard = { emoji = "🦎", id = "" },
	upgrade = { emoji = "⬆️", id = "" },
	rebirth = { emoji = "🔄", id = "" },
	index = { emoji = "📖", id = "" },
	settings = { emoji = "⚙️", id = "" },
	stats = { emoji = "📊", id = "" },
	backpack = { emoji = "🎒", id = "" },
	day = { emoji = "☀️", id = "" },
	night = { emoji = "🌙", id = "" },
	home = { emoji = "🏠", id = "" },
	wild = { emoji = "🌲", id = "" },
	roll = { emoji = "🎲", id = "" },
	orb = { emoji = "🔮", id = "" },
	strength = { emoji = "💪", id = "" },
	speed = { emoji = "⚡", id = "" },
	friends = { emoji = "👥", id = "" },
	sparkle = { emoji = "✨", id = "" },
}

return Icons
