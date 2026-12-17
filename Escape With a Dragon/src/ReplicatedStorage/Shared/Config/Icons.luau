--!strict
-- Icônes originales de l'interface (blender/icones/icon_<clé>.png, générées par blender/scripts/icons.py).
-- Les 23 images sont importées (assets Image, 2026-12-10, voir blender/ASSET_IDS.md). Tant que `id` est vide, l'emoji de repli s'affiche. Après import dans Roblox (Studio > Asset Manager >
-- Import > Images), coller l'identifiant "rbxassetid://<nombre>" dans `id` : toute étiquette dont le texte
-- commence par l'emoji affiche alors l'image (Theme.iconize), sans autre modification du HUD.
-- rect = { x, y, cote } : recadrage carre (pixels de l'image 512) calcule sur la zone opaque.
-- 2026-12-17 (V253) : les icônes V3 (Config/IconesV3) passent devant ces images dès que leur id est renseigné
-- (Kit.icone) ; celles-ci restent le repli et ne doivent pas être supprimées.
export type Icon = { emoji: string, id: string, rect: { number }? }

local Icons: { [string]: Icon } = {
	coin = { emoji = "🪙", id = "rbxassetid://114559129043996", rect = { 127, 123, 259 } },
	egg = { emoji = "🥚", id = "rbxassetid://135915437788111", rect = { 128, 128, 266 } },
	dragon = { emoji = "🐉", id = "rbxassetid://101710512380732", rect = { 0, 84, 428 } },
	lizard = { emoji = "🦎", id = "rbxassetid://94661952406056", rect = { 16, 65, 447 } },
	upgrade = { emoji = "⬆️", id = "rbxassetid://113897498841792", rect = { 123, 123, 268 } },
	rebirth = { emoji = "🔄", id = "rbxassetid://116251202718291", rect = { 141, 140, 231 } },
	index = { emoji = "📖", id = "rbxassetid://121637371679701", rect = { 140, 141, 236 } },
	settings = { emoji = "⚙️", id = "rbxassetid://108339780004513", rect = { 131, 126, 255 } },
	stats = { emoji = "📊", id = "rbxassetid://74679083441362", rect = { 135, 129, 250 } },
	backpack = { emoji = "🎒", id = "rbxassetid://83839828706097", rect = { 118, 106, 270 } },
	day = { emoji = "☀️", id = "rbxassetid://91024092973450", rect = { 101, 101, 311 } },
	night = { emoji = "🌙", id = "rbxassetid://82601707048989", rect = { 106, 114, 285 } },
	home = { emoji = "🏠", id = "rbxassetid://124745244706616", rect = { 131, 148, 234 } },
	wild = { emoji = "🌲", id = "rbxassetid://107911073371977", rect = { 116, 120, 280 } },
	roll = { emoji = "🎲", id = "rbxassetid://85733801396616", rect = { 144, 152, 218 } },
	orb = { emoji = "🔮", id = "rbxassetid://72160663504996", rect = { 136, 136, 241 } },
	strength = { emoji = "💪", id = "rbxassetid://71228734697752", rect = { 106, 110, 297 } },
	speed = { emoji = "⚡", id = "rbxassetid://118438032161799", rect = { 107, 102, 298 } },
	friends = { emoji = "👥", id = "rbxassetid://102290997271243", rect = { 126, 132, 260 } },
	sparkle = { emoji = "✨", id = "rbxassetid://119429763135178", rect = { 119, 102, 292 } },
	mount = { emoji = "🐎", id = "rbxassetid://74100474501140", rect = { 27, 45, 442 } },
	lock = { emoji = "🔒", id = "rbxassetid://126492976964348", rect = { 77, 75, 357 } },
	fusion = { emoji = "⚗", id = "rbxassetid://112576170449701", rect = { 39, 38, 434 } },
}

return Icons
