--!strict
-- Kit d'interface : boutons colorés arrondis, contours épais (style cartoon premium), adaptation mobile.
local Theme = {}

Theme.Font = Enum.Font.FredokaOne
Theme.Colors = {
	Panel = Color3.fromRGB(44, 36, 84),
	PanelLight = Color3.fromRGB(70, 58, 130),
	Green = Color3.fromRGB(70, 210, 90),
	Blue = Color3.fromRGB(60, 160, 255),
	Orange = Color3.fromRGB(255, 160, 40),
	Pink = Color3.fromRGB(255, 90, 170),
	Purple = Color3.fromRGB(150, 90, 255),
	Red = Color3.fromRGB(240, 70, 70),
	Gold = Color3.fromRGB(255, 210, 60),
	White = Color3.new(1, 1, 1),
}

function Theme.corner(parent: Instance, r: number?)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 12)
	c.Parent = parent
end

function Theme.stroke(parent: Instance, thickness: number?, color: Color3?)
	local s = Instance.new("UIStroke")
	s.Thickness = thickness or 3
	s.Color = color or Color3.fromRGB(20, 14, 40)
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
end

function Theme.gradient(parent: Instance, top: Color3, bottom: Color3)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(top, bottom)
	g.Rotation = 90
	g.Parent = parent
end

function Theme.label(parent: Instance, text: string, size: UDim2, pos: UDim2?, color: Color3?): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = size
	l.Position = pos or UDim2.new()
	l.Font = Theme.Font
	l.Text = text
	l.TextScaled = true
	l.TextColor3 = color or Theme.Colors.White
	local s = Instance.new("UIStroke")
	s.Thickness = 2
	s.Color = Color3.fromRGB(20, 14, 40)
	s.Parent = l
	l.Parent = parent
	return l
end

function Theme.button(
	parent: Instance,
	text: string,
	color: Color3,
	size: UDim2,
	pos: UDim2?,
	onClick: (() -> ())?
): TextButton
	local b = Instance.new("TextButton")
	b.AutoButtonColor = true
	b.Size = size
	b.Position = pos or UDim2.new()
	b.BackgroundColor3 = color
	b.Font = Theme.Font
	b.Text = text
	b.TextScaled = true
	b.TextColor3 = Theme.Colors.White
	b.Selectable = true -- navigation manette
	Theme.corner(b, 10)
	Theme.stroke(b, 3)
	Theme.gradient(b, Color3.new(1, 1, 1), Color3.fromRGB(190, 190, 190))
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0.12, 0)
	pad.PaddingBottom = UDim.new(0.12, 0)
	pad.PaddingLeft = UDim.new(0.05, 0)
	pad.PaddingRight = UDim.new(0.05, 0)
	pad.Parent = b
	local ts = Instance.new("UIStroke")
	ts.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	ts.Thickness = 2
	ts.Color = Color3.fromRGB(20, 14, 40)
	ts.Parent = b
	if onClick then
		b.Activated:Connect(onClick)
	end
	b.Parent = parent
	return b
end

function Theme.panel(parent: Instance, title: string, size: UDim2): (Frame, Frame)
	local f = Instance.new("Frame")
	f.Name = title
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromScale(0.5, 0.5)
	f.Size = size
	f.BackgroundColor3 = Theme.Colors.Panel
	f.Visible = false
	Theme.corner(f, 18)
	Theme.stroke(f, 4)
	Theme.gradient(f, Color3.fromRGB(255, 255, 255), Color3.fromRGB(200, 190, 230))
	local ar = Instance.new("UIAspectRatioConstraint")
	ar.AspectRatio = size.X.Scale / math.max(0.01, size.Y.Scale) * 1.6
	ar.Parent = f
	Theme.label(f, title, UDim2.new(0.7, 0, 0.1, 0), UDim2.fromScale(0.15, 0.015), Theme.Colors.Gold)
	Theme.button(f, "X", Theme.Colors.Red, UDim2.fromScale(0.08, 0.1), UDim2.fromScale(0.905, 0.015), function()
		f.Visible = false
	end)
	local body = Instance.new("ScrollingFrame")
	body.Name = "Body"
	body.BackgroundTransparency = 1
	body.Position = UDim2.fromScale(0.03, 0.14)
	body.Size = UDim2.fromScale(0.94, 0.83)
	body.CanvasSize = UDim2.new()
	body.AutomaticCanvasSize = Enum.AutomaticSize.Y
	body.ScrollBarThickness = 8
	body.BorderSizePixel = 0
	body.Parent = f
	f.Parent = parent
	return f, body :: any
end

return Theme
