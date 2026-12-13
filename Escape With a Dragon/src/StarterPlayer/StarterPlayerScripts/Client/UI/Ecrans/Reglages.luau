--!strict
-- Écran 14 : réglages (effets, affichage, commandes, tutoriel). Chaque choix est validé et gardé par le serveur.
local UI = script.Parent.Parent
local Tutorial = require(game.ReplicatedStorage.Shared.Logic.Tutorial)
local Commun = require(UI.Commun)
local Fenetre = require(UI.Fenetre)
local Kit = require(UI.Kit)
local dim, en, creer = Kit.dim, Kit.en, Kit.creer

local Ecran = {
	titre = "Réglages",
	icone = "settings",
	couleur = "parametres",
	taille = { PC = { 68, 43 }, Tablet = { 68, 43 }, Phone = { 74, 34 }, Console = { 68, 43 } },
}
local PAGES = {
	{ "effets", "sparkle", "Effets" },
	{ "affichage", "day", "Affichage" },
	{ "son", "sparkle", "Son" },
	{ "commandes", "mount", "Commandes" },
	{ "tutoriel", "index", "Tutoriel" },
} :: { { string } }

-- réglages lus au même endroit partout ; l'ancien « Réduire les effets » devient « Légers »
function Ecran.lire(settings: { [string]: any }): { [string]: any }
	return {
		reduceMotion = settings.reduceMotion == true,
		effects = settings.effects or (if settings.reducedEffects then "legers" else "complets"),
		shake = settings.shake ~= false,
		skipCutscenes = settings.skipCutscenes == true,
		hideOthers = settings.hideOthers == true,
		uiScale = settings.uiScale or 1,
		graphics = settings.graphics or "auto",
		volAmbiance = settings.volAmbiance or 0.5,
		volEffets = settings.volEffets or 1,
	}
end

function Ecran.droite(_ctx: Fenetre.Ctx, _p: Frame) end

function Ecran.signature(s: { [string]: any }, etat: { [string]: any }): string
	local l = { etat.page or "effets" }
	for k, v in Ecran.lire(s.settings or {}) do
		table.insert(l, k .. tostring(v))
	end
	table.sort(l)
	local t = s.tutorial
	return table.concat(l, "|") .. (if t then t.step .. tostring(t.paused) .. tostring(t.skipped) else "")
end

function Ecran.construire(ctx: Fenetre.Ctx)
	local s, etat, c = ctx.s, ctx.etat, ctx.corps
	local tel = Kit.tel()
	etat.page = etat.page or "effets"
	local lg = 17
	for i, x in PAGES do
		local a = x[1] == etat.page
		local b = creer("TextButton", nil, {
			Text = "",
			Position = dim(0, 0, 0, (i - 1) * 4.4),
			Size = dim(0, lg, 0, 3.8),
			BackgroundColor3 = if a then Color3.fromHex("ffcf4d") else Kit.BLANC,
		})
		Kit.coin(b, 1)
		Kit.contour(b, 0.17, if a then nil else Kit.TRAIT)
		Kit.icone(b, x[2], 2.2, { Position = dim(0, 0.9, 0.5, -1.1) })
		Kit.titre(b, x[3], 1.25, { Position = dim(0, 3.8, 0, 0), Size = dim(1, -4.4, 1, 0) }, { ajuste = true })
		Kit.cliquable(b, "Page_" .. x[1], function()
			etat.page = x[1]
			ctx.refaire()
		end)
		b.Parent = c
	end
	local x0, ld = lg + 1.1, ctx.l - lg - 1.1
	local r = Ecran.lire(s.settings or {})
	local h = if tel then 5.2 else 6.2
	local function ligne(i: number, titre: string, sous: string): Frame
		local f = Kit.bande(c, en(x0, (i - 1) * (h + 0.7), ld, h))
		Kit.texte(
			f,
			titre,
			{ t = 1.2, police = "gras", ajuste = true },
			{ Position = dim(0, 1.1, 0.5, -1.9), Size = dim(1, -20.5, 0, 1.8) }
		)
		Kit.texte(
			f,
			sous,
			{ t = 0.95, couleur = Kit.SOURD, ajuste = true },
			{ Position = dim(0, 1.1, 0.5, 0.1), Size = dim(1, -20.5, 0, 1.5) }
		)
		return f
	end
	local function regler(cle: string, v: any)
		ctx.envoyer("SetSetting", cle, v)
	end
	local droite = { AnchorPoint = Vector2.new(1, 0.5), Position = dim(1, -1, 0.5, 0) }
	local function bascule(i: number, cle: string, titre: string, sous: string)
		Kit.interrupteur(ligne(i, titre, sous), "Regler_" .. cle, r[cle], droite, function()
			regler(cle, not r[cle])
		end)
	end
	local function choix(i: number, cle: string, titre: string, sous: string, options: { { any } })
		Kit.segments(ligne(i, titre, sous), "Regler_" .. cle, options, r[cle], droite, function(v)
			regler(cle, v)
		end)
	end
	if etat.page == "effets" then
		bascule(1, "reduceMotion", "Réduire les animations", "Les menus s'ouvrent sans rebond.")
		choix(2, "effects", "Effets visuels", "Particules, halos des mutations, traînées de vol.", {
			{ "aucun", "Aucun" },
			{ "legers", "Légers" },
			{ "complets", "Complets" },
		})
		bascule(3, "shake", "Secousses de caméra", "Réveil du gardien, capture, éclosion.")
		choix(4, "skipCutscenes", "Cinématiques", "Éclosion et fusion.", { { false, "Voir" }, { true, "Passer" } })
	elseif etat.page == "affichage" then
		choix(1, "hideOthers", "Dragons des autres joueurs", "Les masquer améliore la fluidité.", {
			{ false, "Visibles" },
			{ true, "Masqués" },
		})
		choix(2, "uiScale", "Taille de l'interface", "S'applique tout de suite.", {
			{ 0.85, "Petite" },
			{ 1, "Normale" },
			{ 1.15, "Grande" },
		})
		choix(3, "graphics", "Qualité graphique", "Auto : s'adapte à ton appareil et à la fluidité.", {
			{ "auto", "Auto" },
			{ "faible", "Faible" },
			{ "moyen", "Moyen" },
			{ "eleve", "Élevé" },
			{ "ultra", "Ultra" },
		})
	elseif etat.page == "son" then
		choix(
			1,
			"volAmbiance",
			"Ambiance des biomes",
			"Vent, eau, lave, résonances… (%).",
			{ { 0, "0" }, { 0.25, "25" }, { 0.5, "50" }, { 0.75, "75" }, { 1, "100" } }
		)
		choix(
			2,
			"volEffets",
			"Effets sonores",
			"Gardiens, éclosion, fusion (%).",
			{ { 0, "0" }, { 0.25, "25" }, { 0.5, "50" }, { 0.75, "75" }, { 1, "100" } }
		)
	elseif etat.page == "commandes" then
		local console = Kit.manette or Kit.format == "Console"
		local aide: { { string } } = if console
			then {
				{ "LB", "Choisir un menu, puis changer d'onglet avec RB" },
				{ "A", "Valider et sauter" },
				{ "B", "Fermer le menu" },
				{ "X", "Agir près d'un objet, filtrer dans un menu" },
				{ "Y", "Monter sur ta monture, action rapide dans un menu" },
			}
			elseif Kit.tel() or Kit.format == "Tablet" then {
				{ "", "Joystick à gauche pour marcher, bouton à droite pour sauter" },
				{ "", "Touche l'invite près d'un objet pour agir" },
				{ "", "Touche ton argent pour voir tes statistiques" },
				{ "", "Touche à côté d'un menu pour le fermer" },
			}
			else {
				{ "E", "Agir : voler un œuf, récolter, incuber, améliorer" },
				{ "G", "Monter ou descendre de ta monture" },
				{ "Espace", "Sauter, et planer en monture si ta selle le permet" },
				{ "Échap", "Menu Roblox : volume, qualité graphique" },
			}
		local ha = math.min(if tel then 4.4 else 5.2, ctx.h / #aide - 0.6)
		for i, a in aide :: { { string } } do
			local f = Kit.bande(c, en(x0, (i - 1) * (ha + 0.6), ld, ha))
			local x = 1.1
			if a[1] ~= "" then
				x = 6.4
				if console then
					local z = Kit.zone(f, { Position = dim(0, 1.1, 0.5, -1.2), Size = dim(0, 4.6, 0, 2.4) })
					Kit.ligne(z, 0, Enum.HorizontalAlignment.Center)
					Kit.touche(z, a[1], 1, 2.3)
				else
					local z = Kit.zone(f, { Position = dim(0, 0.8, 0.5, -1.3), Size = dim(0, 5, 0, 2.6) })
					Kit.ligne(z, 0, Enum.HorizontalAlignment.Center)
					Kit.plaque(z, a[1], Kit.ENCRE, Kit.BLANC, 1.15)
				end
			end
			Kit.texte(f, a[2], { t = 1.15, ajuste = true }, { Position = dim(0, x, 0, 0), Size = dim(1, -x - 1, 1, 0) })
		end
	else
		local t = s.tutorial or { step = Tutorial.Finished, count = 0, paused = false, skipped = false }
		local n = #Tutorial.Steps
		local fini = Tutorial.isFinished(t)
		local faites = math.min(n, t.step - 1)
		local f = Kit.bande(c, en(x0, 0, ld, 8.4))
		Kit.titre(
			f,
			if fini
				then "Tutoriel terminé"
				elseif t.skipped then "Tutoriel passé"
				elseif t.paused then "Tutoriel en pause"
				else "Tutoriel en cours",
			1.5,
			{ Name = "EtatTutoriel", Position = dim(0, 1.1, 0, 0.8) }
		)
		Kit.texte(
			f,
			string.format(
				"%d étape%s faite%s sur %d",
				faites,
				if faites > 1 then "s" else "",
				if faites > 1 then "s" else "",
				n
			),
			{ t = 1.05, couleur = Kit.SOURD },
			{ Position = dim(0, 1.1, 0, 3) }
		)
		Kit.jauge(f, faites / n, Kit.BOUTONS.vert[1], { Position = dim(0, 1.1, 0, 5.6), Size = dim(1, -2.2, 0, 1.1) })
		local y = 9.3
		if fini then
			Kit.texte(
				c,
				"Tu connais toutes les bases. L'Index te propose toujours un prochain objectif.",
				{ t = 1.15, multi = true },
				{ Position = dim(0, x0, 0, y), Size = dim(0, ld, 0, 0) }
			)
			return
		end
		local arrete = t.paused or t.skipped
		Kit.bouton(
			c,
			if arrete then "Reprendre le tutoriel" else "Mettre en pause",
			{
				cle = "Reprendre",
				c = if arrete then "vert" else "bleu",
				gros = true,
				t = 1.35,
			},
			en(x0, y, ld, 4.2),
			function()
				ctx.envoyer("Tutorial", if arrete then "resume" else "pause")
				if arrete then
					ctx.fermer()
				end
			end
		)
		if not t.skipped then
			Kit.bouton(
				c,
				"Passer le tutoriel",
				{ cle = "Passer", c = "blanc", t = 1.2 },
				en(x0, y + 5, ld, 3.6),
				function()
					Commun.confirmer(
						ctx,
						"Passer le tutoriel ?",
						"parametres",
						"Les flèches disparaissent. Tu pourras le reprendre ici, à la même étape.",
						"Passer",
						"jaune",
						function()
							ctx.envoyer("Tutorial", "skip")
						end
					)
				end
			)
		end
	end
end

return Ecran
