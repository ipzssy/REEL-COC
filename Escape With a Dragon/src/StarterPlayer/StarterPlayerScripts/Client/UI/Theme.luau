--!strict
-- Kit d'interface fidèle aux maquettes (REFERENCES/ANALYSE_MAQUETTES.md) :
-- panneaux bleu nuit → violet à bord doré, boutons-pilules saturés à dégradé, texte blanc épais à contour sombre,
-- pastilles rouges de notification. Icônes : images originales (Shared/Config/Icons, blender/icones) ; emoji de repli
-- tant que l'image n'est pas importée dans Roblox (upload depuis le compte du créateur).
local Icons = require(game:GetService("ReplicatedStorage").Shared.Config.Icons)

local Theme = {}

-- Emoji en tête de texte -> image importée (Shared/Config/Icons). Renvoie l'id et le texte sans l'emoji.
local function leadingIcon(text: string): (string?, string, { number }?)
	for _, icon in Icons do
		if icon.id ~= "" and string.sub(text, 1, #icon.emoji) == icon.emoji then
			local rest = string.sub(text, #icon.emoji + 1)
			rest = string.gsub(rest, "^%s+", "")
			return icon.id, rest, icon.rect
		end
	end
	return nil, text, nil
end

-- Remplace l'emoji de tête par une ImageLabel (à gauche, carrée) ; suit les changements de Text ultérieurs.
-- Sans id renseigné dans Icons, ne fait rien (emoji de repli).
function Theme.iconize(l: TextLabel | TextButton)
	local busy = false
	local function refresh()
		if busy then
			return
		end
		local id, rest, rect = leadingIcon(l.Text)
		local img = l:FindFirstChild("Icone") :: ImageLabel?
		if not id then
			return
		end
		busy = true
		(l :: any).Text = rest
		busy = false
		if not img then
			local i = Instance.new("ImageLabel")
			i.Name = "Icone"
			i.BackgroundTransparency = 1
			i.ScaleType = Enum.ScaleType.Fit
			i.AnchorPoint = Vector2.new(0, 0.5)
			local ar = Instance.new("UIAspectRatioConstraint")
			ar.Parent = i
			i.Parent = l
			img = i
		end
		local im = img :: ImageLabel
		im.Image = id
		if rect then
			im.ImageRectOffset = Vector2.new(rect[1], rect[2])
			im.ImageRectSize = Vector2.new(rect[3], rect[3])
		end
		if rest == "" then
			-- icône seule : occupe toute l'étiquette
			im.AnchorPoint = Vector2.new(0.5, 0.5)
			im.Position = UDim2.fromScale(0.5, 0.5)
			im.Size = UDim2.fromScale(1, 1.15)
		else
			-- le UIPadding décale aussi les enfants : l'icône est repositionnée en décalage absolu dans fit()
			-- un seul UIPadding est pris en compte : réutiliser celui du bouton s'il existe
			local p = l:FindFirstChildOfClass("UIPadding")
			if not p then
				local np = Instance.new("UIPadding")
				np.Parent = l
				p = np
			end
			local pad = p :: UIPadding
			if pad:GetAttribute("IconeOk") == nil then
				pad:SetAttribute("IconeOk", true)
				local function fit()
					-- icône bornée à 28 % de la largeur : sur écran étroit (tablette, téléphone) le texte garde sa place
					local h = math.min(l.AbsoluteSize.Y, l.AbsoluteSize.X * 0.28)
					pad.PaddingLeft = UDim.new(0, h + 6)
					local ic = l:FindFirstChild("Icone") :: ImageLabel?
					if ic then
						local sz = math.floor(h * 1.1)
						ic.Size = UDim2.fromOffset(sz, sz)
						-- annule le décalage du padding (+ un léger débord à gauche, comme les maquettes)
						ic.Position = UDim2.new(0, -(h + 6) + 2, 0.5, 0)
					end
				end
				l:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
				fit()
			else
				local h = math.min(l.AbsoluteSize.Y, l.AbsoluteSize.X * 0.28)
				local sz = math.floor(h * 1.1)
				im.Size = UDim2.fromOffset(sz, sz)
				im.Position = UDim2.new(0, -(h + 6) + 2, 0.5, 0)
			end
		end
	end
	l:GetPropertyChangedSignal("Text"):Connect(refresh)
	refresh()
end

Theme.Font = Enum.Font.FredokaOne
Theme.Colors = {
	PanelTop = Color3.fromRGB(45, 34, 134), -- #2D2286
	PanelBottom = Color3.fromRGB(119, 38, 171), -- #7726AB
	PanelLight = Color3.fromRGB(78, 60, 170),
	Border = Color3.fromRGB(255, 201, 60), -- liseré doré
	Outline = Color3.fromRGB(20, 14, 48),
	BlueTop = Color3.fromRGB(29, 194, 251), -- ACCUEIL
	BlueBottom = Color3.fromRGB(20, 75, 163),
	GreenTop = Color3.fromRGB(72, 231, 12), -- SAUVAGE
	GreenBottom = Color3.fromRGB(24, 110, 20),
	Orange = Color3.fromRGB(255, 160, 40),
	Pink = Color3.fromRGB(255, 90, 170),
	Purple = Color3.fromRGB(150, 90, 255),
	Red = Color3.fromRGB(240, 60, 70),
	Gold = Color3.fromRGB(255, 210, 60),
	White = Color3.new(1, 1, 1),
	Grey = Color3.fromRGB(110, 110, 130),
}
local C = Theme.Colors

function Theme.corner(parent: Instance, r: number?)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 12)
	c.Parent = parent
end

function Theme.stroke(parent: Instance, thickness: number?, color: Color3?)
	local s = Instance.new("UIStroke")
	s.Thickness = thickness or 3
	s.Color = color or C.Outline
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
end

function Theme.gradient(parent: Instance, top: Color3, bottom: Color3)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(top, bottom)
	g.Rotation = 90
	g.Parent = parent
end

-- Version plus claire/sombre d'une couleur (dégradé des boutons)
function Theme.shade(c: Color3, k: number): Color3
	return if k > 0 then c:Lerp(Color3.new(1, 1, 1), k) else c:Lerp(Color3.new(0, 0, 0), -k)
end

function Theme.label(parent: Instance, text: string, size: UDim2, pos: UDim2?, color: Color3?): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = size
	l.Position = pos or UDim2.new()
	l.Font = Theme.Font
	l.Text = text
	l.TextScaled = true
	l.TextColor3 = color or C.White
	local s = Instance.new("UIStroke")
	s.Thickness = 2
	s.Color = C.Outline
	s.Parent = l
	l.Parent = parent
	Theme.iconize(l)
	return l
end

-- Pilule colorée à dégradé (couleur unique ou paire haut/bas).
function Theme.button(
	parent: Instance,
	text: string,
	color: Color3,
	size: UDim2,
	pos: UDim2?,
	onClick: (() -> ())?,
	bottom: Color3?
): TextButton
	local b = Instance.new("TextButton")
	b.AutoButtonColor = true
	b.Size = size
	b.Position = pos or UDim2.new()
	b.BackgroundColor3 = Color3.new(1, 1, 1)
	b.Font = Theme.Font
	b.Text = text
	b.TextScaled = true
	b.TextColor3 = C.White
	b.Selectable = true -- navigation manette
	Theme.corner(b, 12)
	Theme.stroke(b, 3)
	Theme.gradient(b, Theme.shade(color, 0.15), bottom or Theme.shade(color, -0.35))
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0.14, 0)
	pad.PaddingBottom = UDim.new(0.14, 0)
	pad.PaddingLeft = UDim.new(0.06, 0)
	pad.PaddingRight = UDim.new(0.06, 0)
	pad.Parent = b
	local ts = Instance.new("UIStroke")
	ts.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	ts.Thickness = 2
	ts.Color = C.Outline
	ts.Parent = b
	if onClick then
		b.Activated:Connect(onClick)
	end
	b.Parent = parent
	Theme.iconize(b)
	return b
end

-- Bouton carré icône + libellé (colonnes gauche/droite et barre rapide des maquettes 03/04).
function Theme.iconButton(parent: Instance, icon: string, text: string, size: UDim2, onClick: () -> ()): TextButton
	local b = Instance.new("TextButton")
	b.Size = size
	b.Text = ""
	b.AutoButtonColor = true
	b.Selectable = true
	b.BackgroundColor3 = Color3.new(1, 1, 1)
	Theme.corner(b, 14)
	Theme.stroke(b, 3, C.Outline)
	Theme.gradient(b, C.PanelLight, C.PanelTop)
	local ar = Instance.new("UIAspectRatioConstraint")
	ar.AspectRatio = 1
	ar.Parent = b
	Theme.label(b, icon, UDim2.fromScale(0.7, 0.55), UDim2.fromScale(0.15, 0.06))
	Theme.label(b, text, UDim2.fromScale(0.94, 0.3), UDim2.fromScale(0.03, 0.66))
	b.Activated:Connect(onClick)
	b.Parent = parent
	return b
end

-- Pastille rouge « ! » (notification), masquée par défaut.
function Theme.badge(parent: Instance): TextLabel
	local d = Theme.label(parent, "!", UDim2.fromScale(0.32, 0.32), UDim2.fromScale(0.78, -0.1))
	d.BackgroundTransparency = 0
	d.BackgroundColor3 = C.Red
	d.ZIndex = 5
	local ar = Instance.new("UIAspectRatioConstraint")
	ar.Parent = d
	Theme.corner(d, 100)
	d.Visible = false
	return d
end

-- Pilule d'information (monnaie, jour/nuit, sac).
function Theme.pill(parent: Instance, text: string, size: UDim2, pos: UDim2?): (Frame, TextLabel)
	local f = Instance.new("Frame")
	f.Size = size
	f.Position = pos or UDim2.new()
	f.BackgroundColor3 = Color3.new(1, 1, 1)
	Theme.corner(f, 100)
	Theme.stroke(f, 3)
	Theme.gradient(f, C.PanelLight, C.PanelTop)
	local l = Theme.label(f, text, UDim2.fromScale(0.88, 0.72), UDim2.fromScale(0.06, 0.14))
	f.Parent = parent
	return f, l
end

function Theme.panel(parent: Instance, title: string, size: UDim2): (Frame, ScrollingFrame)
	local f = Instance.new("Frame")
	f.Name = title
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromScale(0.5, 0.52)
	f.Size = size
	f.BackgroundColor3 = Color3.new(1, 1, 1)
	f.Visible = false
	f.ZIndex = 10
	Theme.corner(f, 22)
	Theme.stroke(f, 5, C.Border)
	Theme.gradient(f, C.PanelTop, C.PanelBottom)
	local titleBar = Instance.new("Frame")
	titleBar.Size = UDim2.fromScale(0.6, 0.11)
	titleBar.Position = UDim2.fromScale(0.2, -0.045)
	titleBar.BackgroundColor3 = Color3.new(1, 1, 1)
	Theme.corner(titleBar, 100)
	Theme.stroke(titleBar, 4, C.Border)
	Theme.gradient(titleBar, C.Purple, C.PanelBottom)
	titleBar.Parent = f
	Theme.label(titleBar, title, UDim2.fromScale(0.9, 0.8), UDim2.fromScale(0.05, 0.1), C.Gold)
	local close = Theme.button(f, "X", C.Red, UDim2.fromScale(0.07, 0.1), UDim2.fromScale(0.915, 0.02), function()
		f.Visible = false
	end)
	close.Name = "Fermer"
	local ar = Instance.new("UIAspectRatioConstraint")
	ar.Parent = close
	local body = Instance.new("ScrollingFrame")
	body.Name = "Body"
	body.BackgroundTransparency = 1
	body.Position = UDim2.fromScale(0.03, 0.13)
	body.Size = UDim2.fromScale(0.94, 0.84)
	body.CanvasSize = UDim2.new()
	body.AutomaticCanvasSize = Enum.AutomaticSize.Y
	body.ScrollBarThickness = 8
	body.ScrollBarImageColor3 = C.Gold
	body.BorderSizePixel = 0
	body.Parent = f
	f.Parent = parent
	return f, body
end

return Theme
