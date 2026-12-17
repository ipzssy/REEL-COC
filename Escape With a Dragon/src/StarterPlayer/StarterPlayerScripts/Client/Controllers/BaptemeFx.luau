--!strict
-- V253 : baptême de l'air, côté joueur (ÉCRIT, NON TESTÉ EN JEU). Le serveur (BaptemeService) décide de tout ; ici :
--  * invite locale « Voler » sur l'habitat du dragon proposé (attribut serveur « BaptemeDispo » = uid) -> intention
--    « commencer » (le conseil « Baptême de l'air » de Tutoriel.luau a aussi un bouton « Voler ! ») ;
--  * décollage automatique une fois en selle (VolFx.demanderDecollage : même chemin que la touche F) ;
--  * panneau : temps restant (attribut « Bapteme » = heure serveur de fin), commandes, alerte hors du village
--    (« BaptemeHorsZone »), bouton « Atterrir » (intention « atterrir ») ;
--  * fondu au noir pendant l'atterrissage automatique (« BaptemeAtterrissage ») ;
--  * le dragon de l'habitat est masqué localement pendant qu'il porte le joueur (évite un dragon en double).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = game.ReplicatedStorage.Shared
local Layout = require(Shared.Config.Layout)
local Bapteme = require(Shared.Logic.Bapteme)
local Net = require(Shared.Net)
local State = require(script.Parent.State)
local VolFx = require(script.Parent.VolFx)
local Kit = require(script.Parent.Parent.UI.Kit)

local BaptemeFx = {}
local lp = Players.LocalPlayer
local dim = Kit.dim

local function envoyer(action: string)
	Net.event("Bapteme"):FireServer(action)
end

-- ===== invite « Voler » sur l'habitat =====
local repere: Attachment? = nil

local function majInvite()
	local uid = lp:GetAttribute("BaptemeDispo")
	local s = State.Current
	local d = if type(uid) == "string" and s and s.dragons then s.dragons[uid] else nil
	local monde = Workspace:FindFirstChild("Monde")
	local base = monde and s and monde:FindFirstChild("Base" .. tostring(s.baseIndex))
	local dalle = if d and d.slot and base then base:FindFirstChild("Perchoir" .. tostring(d.slot)) else nil
	if not dalle or not dalle:IsA("BasePart") or lp:GetAttribute("Monture") ~= nil then
		if repere then
			repere:Destroy()
			repere = nil
		end
		return
	end
	if repere and repere.Parent == dalle then
		return
	end
	if repere then
		repere:Destroy()
	end
	local a = Instance.new("Attachment")
	a.Name = "InviteBapteme"
	a.Position = Vector3.new(0, 6, 0)
	local p = Instance.new("ProximityPrompt")
	p.ActionText = "Voler"
	p.ObjectText = "Baptême de l'air"
	p.KeyboardKeyCode = Enum.KeyCode.R -- F : caresser ; E : œufs et bassins
	p.HoldDuration = 0.3
	p.MaxActivationDistance = 16
	p.RequiresLineOfSight = false
	p.UIOffset = Vector2.new(0, -40) -- au-dessus de l'invite « Caresser »
	p.Triggered:Connect(function()
		envoyer("commencer")
	end)
	p.Parent = a
	a.Parent = dalle
	repere = a
end

-- ===== dragon de l'habitat masqué pendant le baptême =====
local masques: { [Instance]: boolean } = {}

local function masquerHabitat(uid: string)
	local s = State.Current
	local d = s and s.dragons and s.dragons[uid]
	local dossier = Workspace:FindFirstChild("VisuelsLocaux")
	if not d or not d.slot or not dossier or not s then
		return
	end
	local lit = Layout.toWorld(s.baseIndex, Layout.slotLocal(d.slot))
	local mieux, dMin = nil :: Model?, 18
	for _, m in dossier:GetChildren() do
		local racine = m:IsA("Model") and m.PrimaryPart
		local jeu = m:GetAttribute("AnimSet")
		if racine and type(jeu) == "string" and string.sub(jeu, 1, 7) == "Dragon_" then
			local dist = (racine.Position - lit).Magnitude
			if dist < dMin then
				mieux, dMin = m :: Model, dist
			end
		end
	end
	if not mieux then
		return
	end
	for _, o in mieux:GetDescendants() do
		if o:IsA("BasePart") or o:IsA("Decal") then
			(o :: any).LocalTransparencyModifier = 1
			masques[o] = true
		end
	end
end

local function montrerHabitat()
	for o in masques do
		if o.Parent then
			(o :: any).LocalTransparencyModifier = 0
		end
	end
	masques = {}
end

-- ===== interface =====
local gui = Instance.new("ScreenGui")
gui.Name = "BaptemeAir"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 30
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local fondu = Instance.new("Frame")
fondu.Name = "Fondu"
fondu.BackgroundColor3 = Color3.new(0, 0, 0)
fondu.BackgroundTransparency = 1
fondu.BorderSizePixel = 0
fondu.Size = UDim2.fromScale(1, 1)
fondu.ZIndex = 10
fondu.Parent = gui

type Panneau = { cadre: Frame, compte: TextLabel, alerte: TextLabel, rem: number }
local panneau: Panneau? = nil

local function commandes(): string
	if Kit.manette then
		return "A : monter · B : descendre · R2 : élan"
	elseif UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		return "Boutons Monter, Descendre et Élan à droite"
	end
	return "Espace : monter · Ctrl : descendre · Maj : élan"
end

local function construire(): Panneau
	local tel = Kit.tel()
	local cadre = Kit.boite(gui, {
		Name = "Panneau",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = dim(0.5, 0, 0, if tel then 4.5 else 5.5),
		Size = dim(0, if tel then 26 else 24, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	}, { fond = Kit.PAPIER, coin = 1.2, trait = 0.17 })
	Kit.marge(cadre, 1, 0.7)
	Kit.pile(cadre, 0.35)
	local tete = Kit.zone(cadre, { LayoutOrder = 1, Size = dim(1, 0, 0, 2.2) })
	Kit.ligne(tete, 0.6)
	local titre = Kit.titre(tete, "Baptême de l'air", 1.35, { LayoutOrder = 1 }, { ajuste = true })
	Kit.etire(titre)
	local compte = Kit.titre(tete, "0:45", 1.6, { LayoutOrder = 2, Name = "Compte" })
	Kit.texte(cadre, commandes(), { t = 1, couleur = Kit.SOURD, ajuste = true }, { LayoutOrder = 2 })
	local alerte = Kit.texte(
		cadre,
		"Hors du village : fais demi-tour !",
		{ t = 1.1, police = "gras", couleur = Kit.MOINS, ajuste = true },
		{ LayoutOrder = 3, Visible = false, Name = "Alerte" }
	)
	local bas = Kit.zone(cadre, { LayoutOrder = 4, Size = dim(1, 0, 0, if tel then 3.4 else 3.1) })
	Kit.bouton(bas, "Atterrir", { cle = "AtterrirBapteme", c = "rouge", t = 1.15 }, {
		Size = UDim2.fromScale(1, 1),
	}, function()
		envoyer("atterrir")
	end)
	return { cadre = cadre, compte = compte, alerte = alerte, rem = Kit.rem }
end

local function retirerPanneau()
	if panneau then
		panneau.cadre:Destroy()
		panneau = nil
	end
end

local enCours = false
local decollageDemande = false

local function surAtterrissage()
	local noir = lp:GetAttribute("BaptemeAtterrissage") == true
	TweenService:Create(fondu, TweenInfo.new(if noir then 0.35 else 0.5), {
		BackgroundTransparency = if noir then 0 else 1,
	}):Play()
end

local function pas()
	majInvite()
	local fin = lp:GetAttribute("Bapteme")
	if type(fin) ~= "number" then
		if enCours then
			enCours, decollageDemande = false, false
			retirerPanneau()
			montrerHabitat()
		end
		return
	end
	if not enCours then
		enCours, decollageDemande = true, false
		local uid = lp:GetAttribute("BaptemeDragon")
		if type(uid) == "string" then
			masquerHabitat(uid)
		end
	end
	-- décollage automatique dès que le joueur est en selle et que le vol est permis
	if not decollageDemande and lp:GetAttribute("Monture") ~= nil and lp:GetAttribute("VolPermis") == true then
		decollageDemande = true
		task.delay(0.6, VolFx.demanderDecollage)
	end
	if panneau and panneau.rem ~= Kit.rem then
		retirerPanneau() -- écran ou taille d'interface changés : reconstruit net
	end
	local pn = panneau or construire()
	panneau = pn
	pn.compte.Text = Bapteme.compteur(fin - Workspace:GetServerTimeNow())
	pn.alerte.Visible = lp:GetAttribute("BaptemeHorsZone") == true
end

function BaptemeFx.start()
	gui.Parent = lp:WaitForChild("PlayerGui")
	lp:GetAttributeChangedSignal("BaptemeAtterrissage"):Connect(surAtterrissage)
	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc < 0.2 then
			return
		end
		acc = 0
		pas()
	end)
end

return BaptemeFx
