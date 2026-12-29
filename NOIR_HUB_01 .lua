local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local Lighting = game:GetService("Lighting")

local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local W, H = 660, 400
local RING_VALUE, RING_MAX, RING_UNIT = 100, 100, "READY"
local DISCORD = "https://discord.gg/FZ6jSKGuY5"

local env = (getgenv and getgenv()) or _G
if env.NoirHubUnload then pcall(env.NoirHubUnload) end

local C = {
	Bg1 = Color3.fromRGB(28, 26, 44),
	Bg2 = Color3.fromRGB(13, 12, 21),
	Panel = Color3.fromRGB(17, 16, 27),
	Card = Color3.fromRGB(22, 20, 34),
	CardHover = Color3.fromRGB(28, 26, 43),
	Stroke = Color3.fromRGB(50, 46, 72),
	StrokeHi = Color3.fromRGB(105, 94, 160),
	Text = Color3.fromRGB(234, 230, 252),
	Sub = Color3.fromRGB(165, 160, 192),
	Dim = Color3.fromRGB(160, 155, 188),
	Accent = Color3.fromRGB(200, 188, 255),
	Accent2 = Color3.fromRGB(130, 100, 235),
	Select = Color3.fromRGB(74, 70, 104),
	TrackOff = Color3.fromRGB(66, 62, 92),
	TrackOn = Color3.fromRGB(118, 104, 178),
	RingTrack = Color3.fromRGB(46, 43, 66),
	Danger = Color3.fromRGB(255, 120, 140),
}

local conns = {}
local function bind(signal, fn)
	local c = signal:Connect(fn)
	table.insert(conns, c)
	return c
end

local function new(class, props)
	local o = Instance.new(class)
	local parent = props.Parent
	props.Parent = nil
	for k, v in pairs(props) do
		o[k] = v
	end
	o.Parent = parent
	return o
end

local function tween(o, t, p, style, dir)
	local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), p)
	tw:Play()
	return tw
end

local function corner(p, r)
	return new("UICorner", {Parent = p, CornerRadius = r == "full" and UDim.new(1, 0) or UDim.new(0, r)})
end

local function stroke(p, color, th, tr)
	return new("UIStroke", {Parent = p, Color = color, Thickness = th or 1, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
end

local function ns(...)
	local a, k = {...}, {}
	for i = 1, #a, 2 do
		table.insert(k, NumberSequenceKeypoint.new(a[i], a[i + 1]))
	end
	return NumberSequence.new(k)
end

local function label(parent, txt, size, color, font, pos, sz, extra)
	local l = new("TextLabel", {
		Parent = parent,
		BackgroundTransparency = 1,
		Text = txt,
		TextSize = size,
		TextColor3 = color,
		Font = font or Enum.Font.Gotham,
		Position = pos,
		Size = sz,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	if extra then
		for k, v in pairs(extra) do
			l[k] = v
		end
	end
	return l
end

local function shape(parent, list, x, y, w, h, rot, r, color)
	local f = new("Frame", {
		Parent = parent,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(x / 20, y / 20),
		Size = UDim2.fromScale(w / 20, h / 20),
		Rotation = rot or 0,
		BackgroundColor3 = color,
		BorderSizePixel = 0,
	})
	if r then
		corner(f, r)
	end
	table.insert(list, f)
	return f
end

local function box(parent, list, x, y, w, h, th, r, color, rot)
	local f = new("Frame", {
		Parent = parent,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(x / 20, y / 20),
		Size = UDim2.fromScale(w / 20, h / 20),
		Rotation = rot or 0,
		BackgroundTransparency = 1,
	})
	corner(f, r)
	table.insert(list, stroke(f, color, th))
	return f
end

local function ring(parent, list, x, y, d, th, color)
	return box(parent, list, x, y, d, d, th, "full", color)
end

local function line(parent, list, x1, y1, x2, y2, th, color)
	local dx, dy = x2 - x1, y2 - y1
	return shape(parent, list, (x1 + x2) / 2, (y1 + y2) / 2, math.sqrt(dx * dx + dy * dy) + th, th, math.deg(math.atan2(dy, dx)), "full", color)
end

local function arc(parent, list, cx, cy, d, th, color, y0, y1)
	local clip = new("Frame", {
		Parent = parent,
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Position = UDim2.fromScale(-0.2, y0 / 20),
		Size = UDim2.fromScale(1.4, (y1 - y0) / 20),
	})
	local f = new("Frame", {
		Parent = clip,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale((cx + 4) / 28, (cy - y0) / (y1 - y0)),
		Size = UDim2.fromScale(d / 28, d / (y1 - y0)),
	})
	corner(f, "full")
	table.insert(list, stroke(f, color, th))
end

local Icons = {}

Icons.home = function(p, l, c)
	line(p, l, 2.5, 9.5, 10, 3, 1.9, c)
	line(p, l, 10, 3, 17.5, 9.5, 1.9, c)
	box(p, l, 10, 13.2, 10.5, 8, 1.5, 2, c)
	line(p, l, 10, 14.5, 10, 16.5, 1.9, c)
end

Icons.bag = function(p, l, c)
	box(p, l, 10, 12.6, 12, 10, 1.5, 2, c)
	arc(p, l, 10, 7.2, 6, 1.5, c, 1, 7.4)
end

Icons.user = function(p, l, c)
	ring(p, l, 10, 6, 6, 1.5, c)
	arc(p, l, 10, 19.5, 13.5, 1.5, c, 10.5, 18.5)
end

Icons.plane = function(p, l, c)
	line(p, l, 2.5, 9, 17.5, 2.5, 1.9, c)
	line(p, l, 17.5, 2.5, 12, 17.5, 1.9, c)
	line(p, l, 2.5, 9, 8, 11.5, 1.9, c)
	line(p, l, 8, 11.5, 12, 17.5, 1.9, c)
	line(p, l, 8, 11.5, 17.5, 2.5, 1.9, c)
	line(p, l, 8, 11.5, 8, 16, 1.9, c)
end

Icons.compass = function(p, l, c)
	ring(p, l, 10, 10, 15, 1.5, c)
	shape(p, l, 10, 10, 3.2, 9, 45, 1, c)
end

Icons.gauge = function(p, l, c)
	arc(p, l, 10, 11.5, 15, 1.5, c, 1.5, 13.5)
	line(p, l, 10, 11.5, 13.5, 7.5, 1.9, c)
	shape(p, l, 10, 11.5, 3.2, 3.2, 0, "full", c)
end

Icons.gear = function(p, l, c)
	ring(p, l, 10, 10, 11.5, 1.5, c)
	ring(p, l, 10, 10, 4.5, 1.5, c)
	for i = 0, 7 do
		local a = math.rad(i * 45)
		shape(p, l, 10 + math.cos(a) * 7.4, 10 + math.sin(a) * 7.4, 3.2, 3.2, i * 45, 1, c)
	end
end

Icons.minimize = function(p, l, c)
	line(p, l, 3, 10, 17, 10, 2.2, c)
end

Icons.maximize = function(p, l, c)
	for _, s in ipairs({{3, 3, 1, 1}, {17, 3, -1, 1}, {3, 17, 1, -1}, {17, 17, -1, -1}}) do
		line(p, l, s[1], s[2], s[1] + 4.5 * s[3], s[2], 2, c)
		line(p, l, s[1], s[2], s[1], s[2] + 4.5 * s[4], 2, c)
	end
end

Icons.close = function(p, l, c)
	line(p, l, 3.5, 3.5, 16.5, 16.5, 2.2, c)
	line(p, l, 16.5, 3.5, 3.5, 16.5, 2.2, c)
end

Icons.chevron = function(p, l, c)
	line(p, l, 7, 4, 13, 10, 2.4, c)
	line(p, l, 13, 10, 7, 16, 2.4, c)
end

Icons.logo = function(p, l, c)
	line(p, l, 3, 4, 17, 4, 2.6, c)
	line(p, l, 17, 4, 3.5, 16, 2.6, c)
	line(p, l, 3.5, 16, 17, 16, 2.6, c)
	box(p, l, 10, 10, 19, 6.5, 1.4, "full", c, -28)
	shape(p, l, 16.5, 9.5, 2.6, 2.6, 0, "full", c)
end

local function paint(list, color, t)
	for _, o in ipairs(list) do
		if o:IsA("UIStroke") then
			tween(o, t or 0.25, {Color = color})
		else
			tween(o, t or 0.25, {BackgroundColor3 = color})
		end
	end
end

local function iconBox(parent, name, color, size)
	local b = new("Frame", {
		Parent = parent,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
	})
	local list = {}
	Icons[name](b, list, color)
	return b, list
end

local function pressable(btn, amount)
	local s = new("UIScale", {Parent = btn})
	btn.MouseButton1Down:Connect(function()
		tween(s, 0.12, {Scale = amount or 0.95})
	end)
	btn.MouseButton1Up:Connect(function()
		tween(s, 0.4, {Scale = 1}, Enum.EasingStyle.Back)
	end)
	btn.MouseLeave:Connect(function()
		tween(s, 0.3, {Scale = 1})
	end)
	return s
end

local function ripple(btn)
	local m = UserInputService:GetMouseLocation()
	local a, s = btn.AbsolutePosition, btn.AbsoluteSize
	local rx, ry = (m.X - a.X) / s.X, (m.Y - a.Y) / s.Y
	if rx < 0 or rx > 1 or ry < 0 or ry > 1 then
		rx, ry = 0.5, 0.5
	end
	local r = new("Frame", {
		Parent = btn,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(rx, ry),
		Size = UDim2.fromScale(0, 0),
		SizeConstraint = Enum.SizeConstraint.RelativeXX,
		BackgroundColor3 = C.Accent,
		BackgroundTransparency = 0.82,
		BorderSizePixel = 0,
		ZIndex = 0,
	})
	corner(r, "full")
	tween(r, 0.65, {Size = UDim2.fromScale(1.6, 1.6), BackgroundTransparency = 1}, Enum.EasingStyle.Quad)
	task.delay(0.65, function()
		r:Destroy()
	end)
end

local function isMove(input, start)
	if start.UserInputType == Enum.UserInputType.Touch then
		return input == start
	end
	return input.UserInputType == Enum.UserInputType.MouseMovement
end

local function isEnd(input, start)
	if start.UserInputType == Enum.UserInputType.Touch then
		return input == start
	end
	return input.UserInputType == Enum.UserInputType.MouseButton1
end

local function isPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local gui = new("ScreenGui", {
	Name = "NoirHub",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 999,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})

local placed = pcall(function()
	gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
end)
if not placed or not gui.Parent then
	gui.Parent = LP:WaitForChild("PlayerGui")
end

local holder = new("Frame", {
	Parent = gui,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(W, H),
	BackgroundTransparency = 1,
})
local fit = new("UIScale", {Parent = holder})

local wrap = new("Frame", {
	Parent = holder,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Visible = false,
})
local anim = new("UIScale", {Parent = wrap, Scale = 0.9})

local main = new("CanvasGroup", {
	Parent = wrap,
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = C.Bg2,
	BorderSizePixel = 0,
	GroupTransparency = 1,
})
corner(main, 16)

local bg = new("Frame", {Parent = main, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0})
corner(bg, 16)
new("UIGradient", {Parent = bg, Color = ColorSequence.new(C.Bg1, C.Bg2), Rotation = 55})

local border = new("Frame", {Parent = wrap, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 5})
corner(border, 16)
local borderStroke = stroke(border, Color3.fromRGB(72, 66, 104), 1.4, 1)

local top = new("Frame", {Parent = main, Size = UDim2.new(1, 0, 0, 62), BackgroundTransparency = 1})

local logo = iconBox(top, "logo", C.Accent, 26)
logo.Position = UDim2.fromOffset(42, 32)

local function winButton(offset, iconName, hoverColor)
	local b = new("TextButton", {
		Parent = top,
		Text = "",
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -offset, 0, 32),
		Size = UDim2.fromOffset(30, 30),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
	})
	corner(b, 8)
	local _, list = iconBox(b, iconName, C.Text, 15)
	b.MouseEnter:Connect(function()
		tween(b, 0.2, {BackgroundTransparency = 0.92})
		paint(list, hoverColor or C.Accent)
	end)
	b.MouseLeave:Connect(function()
		tween(b, 0.2, {BackgroundTransparency = 1})
		paint(list, C.Text)
	end)
	pressable(b, 0.85)
	return b
end

local closeBtn = winButton(18, "close", C.Danger)
local maxBtn = winButton(54, "maximize")
local minBtn = winButton(90, "minimize")

local side = new("Frame", {
	Parent = main,
	Position = UDim2.fromOffset(0, 62),
	Size = UDim2.new(0, 190, 1, -62),
	BackgroundTransparency = 1,
})

local highlight = new("Frame", {
	Parent = side,
	Position = UDim2.fromOffset(14, 22),
	Size = UDim2.fromOffset(162, 34),
	BackgroundColor3 = C.Select,
	BackgroundTransparency = 0.1,
	BorderSizePixel = 0,
})
corner(highlight, 9)
stroke(highlight, Color3.new(1, 1, 1), 1, 0.93)
new("UIGradient", {Parent = highlight, Transparency = ns(0, 0, 1, 0.35)})

local dot = new("Frame", {
	Parent = side,
	Position = UDim2.fromOffset(4, 35),
	Size = UDim2.fromOffset(7, 7),
	BackgroundColor3 = C.Accent,
	BorderSizePixel = 0,
})
corner(dot, "full")

new("Frame", {
	Parent = side,
	Position = UDim2.new(0, 30, 1, -62),
	Size = UDim2.fromOffset(130, 2),
	BackgroundColor3 = Color3.fromRGB(62, 58, 88),
	BorderSizePixel = 0,
})

local panel = new("Frame", {
	Parent = main,
	Position = UDim2.fromOffset(190, 62),
	Size = UDim2.new(1, -170, 1, -42),
	BackgroundColor3 = C.Panel,
	BorderSizePixel = 0,
})
corner(panel, 16)
stroke(panel, C.Stroke, 1)

local content = new("Frame", {
	Parent = panel,
	Size = UDim2.new(1, -20, 1, -20),
	BackgroundTransparency = 1,
})

local toast = new("Frame", {
	Parent = main,
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 95, 1, 60),
	Size = UDim2.fromOffset(0, 36),
	AutomaticSize = Enum.AutomaticSize.X,
	BackgroundColor3 = Color3.fromRGB(34, 31, 52),
	BorderSizePixel = 0,
	ZIndex = 10,
})
corner(toast, 10)
stroke(toast, C.Accent2, 1, 0.3)
new("UIPadding", {Parent = toast, PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16)})
local toastText = label(toast, "", 13, C.Text, Enum.Font.GothamMedium, UDim2.new(), UDim2.new(0, 0, 1, 0), {
	AutomaticSize = Enum.AutomaticSize.X,
	ZIndex = 11,
	TextTruncate = Enum.TextTruncate.None,
})

local toastId = 0
local function notify(msg)
	toastId += 1
	local id = toastId
	toastText.Text = msg
	tween(toast, 0.5, {Position = UDim2.new(0.5, 95, 1, -16)}, Enum.EasingStyle.Back)
	task.delay(2.2, function()
		if id == toastId then
			tween(toast, 0.35, {Position = UDim2.new(0.5, 95, 1, 60)}, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		end
	end)
end

local order = 0
local function nextOrder()
	order += 1
	return order
end

local pages = {}

local function makePage()
	local cg = new("CanvasGroup", {
		Parent = content,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		GroupTransparency = 1,
	})
	local sc = new("ScrollingFrame", {
		Parent = cg,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = C.Accent,
		ScrollBarImageTransparency = 0.5,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
	})
	new("UIPadding", {
		Parent = sc,
		PaddingTop = UDim.new(0, 16),
		PaddingLeft = UDim.new(0, 18),
		PaddingRight = UDim.new(0, 18),
		PaddingBottom = UDim.new(0, 18),
	})
	new("UIListLayout", {Parent = sc, Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder})
	table.insert(pages, cg)
	return sc
end

local function section(parent, text)
	return label(parent, text, 14, Color3.fromRGB(215, 210, 236), Enum.Font.GothamMedium, UDim2.new(), UDim2.new(1, 0, 0, 20), {
		LayoutOrder = nextOrder(),
	})
end

local function divider(parent)
	local d = new("Frame", {
		Parent = parent,
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = Color3.fromRGB(62, 58, 88),
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(),
	})
	corner(d, "full")
	return d
end

local function cardBase(parent, h)
	local f = new("TextButton", {
		Parent = parent,
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.new(1, 0, 0, h),
		BackgroundColor3 = C.Card,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = nextOrder(),
	})
	corner(f, 10)
	local st = stroke(f, C.Stroke, 1)
	f.MouseEnter:Connect(function()
		tween(f, 0.25, {BackgroundColor3 = C.CardHover})
		tween(st, 0.25, {Color = C.StrokeHi})
	end)
	f.MouseLeave:Connect(function()
		tween(f, 0.25, {BackgroundColor3 = C.Card})
		tween(st, 0.25, {Color = C.Stroke})
	end)
	return f, st
end

local function rowText(f, title, desc, rightPad)
	if desc then
		label(f, title, 15, C.Text, Enum.Font.GothamBold, UDim2.fromOffset(20, 12), UDim2.new(1, -(rightPad + 20), 0, 20))
		label(f, desc, 13, C.Sub, Enum.Font.Gotham, UDim2.fromOffset(20, 32), UDim2.new(1, -(rightPad + 20), 0, 18))
	else
		label(f, title, 15, C.Text, Enum.Font.GothamBold, UDim2.fromOffset(20, 0), UDim2.new(1, -(rightPad + 20), 1, 0))
	end
end

local function toggleRow(parent, title, desc, default, cb)
	local f = cardBase(parent, desc and 62 or 48)
	rowText(f, title, desc, 90)
	local track = new("Frame", {
		Parent = f,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -18, 0.5, 0),
		Size = UDim2.fromOffset(50, 28),
		BackgroundColor3 = C.TrackOff,
		BorderSizePixel = 0,
	})
	corner(track, "full")
	stroke(track, Color3.new(1, 1, 1), 1, 0.92)
	local knob = new("Frame", {
		Parent = track,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 14, 0.5, 0),
		Size = UDim2.fromOffset(20, 20),
		BackgroundColor3 = C.Accent,
		BorderSizePixel = 0,
	})
	corner(knob, "full")
	local state = false
	local function set(v, silent)
		state = v
		tween(track, 0.3, {BackgroundColor3 = v and C.TrackOn or C.TrackOff})
		tween(knob, 0.45, {Position = UDim2.new(0, v and 36 or 14, 0.5, 0)}, Enum.EasingStyle.Back)
		tween(knob, 0.3, {BackgroundColor3 = v and Color3.fromRGB(236, 232, 255) or C.Accent})
		tween(knob, 0.14, {Size = UDim2.fromOffset(26, 20)}).Completed:Connect(function()
			tween(knob, 0.3, {Size = UDim2.fromOffset(20, 20)}, Enum.EasingStyle.Back)
		end)
		if not silent and cb then
			task.spawn(cb, v)
		end
	end
	set(default and true or false, true)
	f.MouseButton1Click:Connect(function()
		ripple(f)
		set(not state)
	end)
	return set
end

local function buttonRow(parent, title, desc, cb)
	local f = cardBase(parent, desc and 62 or 48)
	rowText(f, title, desc, 50)
	local ic, list = iconBox(f, "chevron", C.Sub, 14)
	ic.Position = UDim2.new(1, -28, 0.5, 0)
	pressable(f, 0.98)
	f.MouseEnter:Connect(function()
		tween(ic, 0.3, {Position = UDim2.new(1, -24, 0.5, 0)})
		paint(list, C.Accent)
	end)
	f.MouseLeave:Connect(function()
		tween(ic, 0.3, {Position = UDim2.new(1, -28, 0.5, 0)})
		paint(list, C.Sub)
	end)
	f.MouseButton1Click:Connect(function()
		ripple(f)
		if cb then
			task.spawn(cb)
		end
	end)
	return f
end

local function sliderRow(parent, scroll, title, min, max, default, suffix, cb)
	local f = cardBase(parent, 66)
	label(f, title, 15, C.Text, Enum.Font.GothamBold, UDim2.fromOffset(20, 12), UDim2.new(1, -140, 0, 20))
	local val = label(f, "", 14, C.Accent, Enum.Font.GothamBold, UDim2.new(1, -120, 0, 12), UDim2.fromOffset(100, 20), {
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	local bar = new("Frame", {
		Parent = f,
		Position = UDim2.fromOffset(20, 44),
		Size = UDim2.new(1, -40, 0, 6),
		BackgroundColor3 = C.TrackOff,
		BorderSizePixel = 0,
	})
	corner(bar, "full")
	local fill = new("Frame", {
		Parent = bar,
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
	})
	corner(fill, "full")
	new("UIGradient", {Parent = fill, Color = ColorSequence.new(C.Accent2, C.Accent)})
	local knob = new("Frame", {
		Parent = bar,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(14, 14),
		BackgroundColor3 = Color3.fromRGB(242, 238, 255),
		BorderSizePixel = 0,
	})
	corner(knob, "full")
	stroke(knob, C.Accent2, 2)
	local ks = new("UIScale", {Parent = knob})
	local value
	local function set(v, silent)
		v = math.clamp(math.floor(v + 0.5), min, max)
		if v == value then
			return
		end
		value = v
		local a = (v - min) / (max - min)
		tween(fill, 0.18, {Size = UDim2.fromScale(a, 1)})
		tween(knob, 0.18, {Position = UDim2.fromScale(a, 0.5)})
		val.Text = v .. (suffix or "")
		if not silent and cb then
			task.spawn(cb, v)
		end
	end
	local dragging
	local function update(x)
		local a = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
		set(min + a * (max - min))
	end
	f.InputBegan:Connect(function(input)
		if isPress(input) then
			dragging = input
			scroll.ScrollingEnabled = false
			tween(ks, 0.3, {Scale = 1.35}, Enum.EasingStyle.Back)
			update(input.Position.X)
		end
	end)
	bind(UserInputService.InputChanged, function(input)
		if dragging and isMove(input, dragging) then
			update(input.Position.X)
		end
	end)
	bind(UserInputService.InputEnded, function(input)
		if dragging and isEnd(input, dragging) then
			dragging = nil
			scroll.ScrollingEnabled = true
			tween(ks, 0.3, {Scale = 1})
		end
	end)
	set(default, true)
	return set
end

local function inputRow(parent, title, placeholder, cb)
	local f = cardBase(parent, 84)
	label(f, title, 15, C.Text, Enum.Font.GothamBold, UDim2.fromOffset(20, 12), UDim2.new(1, -40, 0, 20))
	local field = new("Frame", {
		Parent = f,
		Position = UDim2.fromOffset(20, 40),
		Size = UDim2.new(1, -40, 0, 30),
		BackgroundColor3 = Color3.fromRGB(14, 13, 22),
		BorderSizePixel = 0,
	})
	corner(field, 8)
	local st = stroke(field, C.Stroke, 1)
	local tb = new("TextBox", {
		Parent = field,
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -20, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
		PlaceholderText = placeholder,
		PlaceholderColor3 = Color3.fromRGB(110, 105, 135),
		TextColor3 = C.Text,
		TextSize = 13,
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		ClipsDescendants = true,
	})
	tb.Focused:Connect(function()
		tween(st, 0.25, {Color = C.Accent2})
	end)
	tb.FocusLost:Connect(function()
		tween(st, 0.25, {Color = C.Stroke})
		if cb then
			task.spawn(cb, tb.Text)
		end
	end)
	return tb
end

local function statRow(parent, names)
	local row = new("Frame", {
		Parent = parent,
		Size = UDim2.new(1, 0, 0, 70),
		BackgroundTransparency = 1,
		LayoutOrder = nextOrder(),
	})
	new("UIListLayout", {
		Parent = row,
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 10),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
	local n, out = #names, {}
	for i, name in ipairs(names) do
		local c = new("Frame", {
			Parent = row,
			Size = UDim2.new(1 / n, -10 * (n - 1) / n, 1, 0),
			BackgroundColor3 = C.Card,
			BorderSizePixel = 0,
			LayoutOrder = i,
		})
		corner(c, 10)
		local st = stroke(c, C.Stroke, 1)
		c.MouseEnter:Connect(function()
			tween(st, 0.25, {Color = C.StrokeHi})
		end)
		c.MouseLeave:Connect(function()
			tween(st, 0.25, {Color = C.Stroke})
		end)
		label(c, name, 12, C.Sub, Enum.Font.GothamMedium, UDim2.fromOffset(14, 12), UDim2.new(1, -28, 0, 16))
		out[name] = label(c, "...", 20, C.Text, Enum.Font.GothamBold, UDim2.fromOffset(14, 32), UDim2.new(1, -28, 0, 24))
	end
	return out
end

local function say(name)
	return function(v)
		if v == nil then
			notify(name)
		else
			notify(name .. (v and " enabled" or " disabled"))
		end
	end
end

local tabs = {
	{"home", "Main"},
	{"compass", "Zombie / NPC"},
	{"bag", "Rewards"},
	{"user", "Player"},
	{"gauge", "Performance"},
	{"gear", "Settings"},
}

local scrolls = {}
for i = 1, #tabs do
	scrolls[i] = makePage()
end


local GuiService = game:GetService("GuiService")
local VIM
pcall(function() VIM = game:GetService("VirtualInputManager") end)
local PlayerGui = LP:WaitForChild("PlayerGui")

local flags = {punch = false, esp = false, claim = false, bright = false, fx = false}
local punchRange, punchDelay = 7, 0.4

local function copyDiscord()
	local clip = setclipboard or toclipboard
	if clip and pcall(clip, DISCORD) then
		notify("คัดลอกลิงก์ Discord แล้ว")
	else
		notify(DISCORD)
	end
end

-- เฉพาะบอท: โฟลเดอร์ NPC / ซอมบี้ของแมพ ไม่นับตัวผู้เล่น
local function getBots()
	local out = {}
	for _, name in ipairs({"HalfPunchNPCs", "ModeZombie_Zombies"}) do
		local folder = workspace:FindFirstChild(name)
		if folder then
			for _, m in ipairs(folder:GetDescendants()) do
				if m:IsA("Humanoid") and m.Health > 0 then
					local model = m.Parent
					local root = model and (model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart)
					if root and not Players:GetPlayerFromCharacter(model) then
						table.insert(out, {model = model, root = root})
					end
				end
			end
		end
	end
	return out
end

local function botInFront()
	local char = LP.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not root or not hum or hum.Health <= 0 then return false end
	for _, bot in ipairs(getBots()) do
		local d = bot.root.Position - root.Position
		if d.Magnitude <= punchRange and d.Magnitude > 0.1 and Camera.CFrame.LookVector:Dot(d.Unit) > 0.25 then
			return true
		end
	end
	return false
end

local function touchButton(side)
	local gui2 = PlayerGui:FindFirstChild("HalfPunchTouch")
	local b = gui2 and gui2:FindFirstChild("HP_Touch_" .. side, true)
	if gui2 and gui2.Enabled and b and b.Visible and b.AbsoluteSize.X > 0 then return b end
end

local function punch(side)
	if not VIM then return false end
	local b = UserInputService.TouchEnabled and touchButton(side)
	if b then
		local p = b.AbsolutePosition + b.AbsoluteSize / 2 + GuiService:GetGuiInset()
		return pcall(function()
			VIM:SendTouchEvent(71, 0, p.X, p.Y)
			task.wait(0.05)
			VIM:SendTouchEvent(71, 2, p.X, p.Y)
		end)
	end
	local p = Camera.ViewportSize / 2
	local btn = side == "L" and 0 or 1
	return pcall(function()
		VIM:SendMouseButtonEvent(p.X, p.Y, btn, true, game, 0)
		task.wait(0.05)
		VIM:SendMouseButtonEvent(p.X, p.Y, btn, false, game, 0)
	end)
end

-- ESP บอท (Roblox จำกัด Highlight ราว 31 อัน)
local marks = {}
local function clearMarks()
	for model, h in pairs(marks) do
		h:Destroy()
		marks[model] = nil
	end
end
local function updateMarks()
	local alive, n = {}, 0
	for _, bot in ipairs(getBots()) do
		if n >= 30 then break end
		n += 1
		alive[bot.model] = true
		if not marks[bot.model] then
			marks[bot.model] = new("Highlight", {
				Parent = gui,
				Adornee = bot.model,
				FillColor = C.Danger,
				FillTransparency = 0.65,
				OutlineColor = C.Accent,
				DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
			})
		end
	end
	for model, h in pairs(marks) do
		if not alive[model] then
			h:Destroy()
			marks[model] = nil
		end
	end
end

local function pressGui(path)
	local o = PlayerGui
	for _, n in ipairs(path) do
		o = o and o:FindFirstChild(n)
	end
	if not o then return false, "ไม่พบปุ่ม (ลองเปิดหน้านั้นในเกมก่อน)" end
	if not firesignal then return false, "ตัวรันไม่รองรับ firesignal" end
	local signal = o.MouseButton1Click
	if getconnections and #getconnections(signal) == 0 then
		signal = o.Activated
	end
	firesignal(signal)
	return true
end

local function claimDaily()
	return pressGui({"DailyRewardsUI", "Panel", "Claim"})
end
local function claimPass()
	return pressGui({"HollidayPassUI", "Panel", "Design", "Rewards", "ClaimAll"})
end

local oldLight
local function setBright(v)
	if v and not oldLight then
		oldLight = {Lighting.Brightness, Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.FogEnd, Lighting.ClockTime}
	end
	flags.bright = v
	if not v and oldLight then
		Lighting.Brightness, Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.FogEnd, Lighting.ClockTime = table.unpack(oldLight)
		oldLight = nil
	end
end

local disabled = {}
local function setFx(v)
	flags.fx = v
	if v then
		local list = Lighting:GetChildren()
		for _, root in ipairs({workspace:FindFirstChild("AmbienceRain")}) do
			for _, d in ipairs(root:GetDescendants()) do table.insert(list, d) end
		end
		local frost = PlayerGui:FindFirstChild("SnowFrost")
		if frost then table.insert(list, frost) end
		for _, d in ipairs(list) do
			if d:IsA("PostEffect") or d:IsA("ParticleEmitter") or d:IsA("ScreenGui") then
				if d.Enabled then
					disabled[d] = true
					d.Enabled = false
				end
			end
		end
	else
		for d in pairs(disabled) do
			pcall(function() d.Enabled = true end)
			disabled[d] = nil
		end
	end
end

-- บิน / ล็อคเป้าบอท / พุ่งใส่หัวบอท
local flySpeed, lockRange, diveRange, diveSpeed = 50, 40, 35, 90
local flySet, flyForce, flyAtt

local function myParts()
	local char = LP.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if root and hum and hum.Health > 0 then return root, hum end
end

local function nearestHead(range, from)
	local best, bestD
	for _, bot in ipairs(getBots()) do
		local head = bot.model:FindFirstChild("Head") or bot.root
		local d = (head.Position - from).Magnitude
		if d <= range and (not bestD or d < bestD) then best, bestD = head, d end
	end
	return best
end

local function alone()
	return #Players:GetPlayers() == 1
end

local function stopFly()
	flags.fly = false
	if flyForce then flyForce:Destroy() flyForce = nil end
	if flyAtt then flyAtt:Destroy() flyAtt = nil end
end

bind(RunService.Heartbeat, function()
	if not flags.fly then return end
	local root, hum = myParts()
	if not root or not alone() then
		stopFly()
		if flySet then flySet(false, true) end
		notify("ปิดบินแล้ว (ตัวละครตาย หรือมีผู้เล่นอื่นเข้ามา)")
		return
	end
	if not flyForce or flyForce.Parent ~= root then
		stopFly()
		flags.fly = true
		flyAtt = new("Attachment", {Parent = root})
		flyForce = new("LinearVelocity", {
			Parent = root,
			Attachment0 = flyAtt,
			MaxForce = math.huge,
			RelativeTo = Enum.ActuatorRelativeTo.World,
			VectorVelocity = Vector3.zero,
		})
	end
	local move = hum.MoveDirection
	local look = Camera.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	local up = flat.Magnitude > 0 and move:Dot(flat.Unit) * look.Y or 0
	if not UserInputService:GetFocusedTextBox() then
		if hum.Jump or UserInputService:IsKeyDown(Enum.KeyCode.Space) then up += 1 end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then up -= 1 end
	end
	flyForce.VectorVelocity = (move + Vector3.new(0, up, 0)) * flySpeed
end)

local target, lastScan = nil, 0
RunService:BindToRenderStep("NoirLock", Enum.RenderPriority.Camera.Value + 1, function()
	local root = myParts()
	if not flags.lock or wrap.Visible or not root then
		target = nil
		return
	end
	local hum = target and target.Parent and target.Parent:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 or (target.Position - root.Position).Magnitude > lockRange then
		target = nil
		if os.clock() - lastScan > 0.15 then
			lastScan = os.clock()
			target = nearestHead(lockRange, root.Position)
		end
	end
	if target then
		Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, target.Position)
	end
end)

local lastDive = 0
local function hookDive(char)
	local hum = char:WaitForChild("Humanoid", 10)
	if not hum then return end
	bind(hum.StateChanged, function(_, state)
		if state ~= Enum.HumanoidStateType.Jumping or not flags.dive or flags.fly then return end
		local root = myParts()
		if not root or os.clock() - lastDive < 1 then return end
		local head = nearestHead(diveRange, root.Position)
		if not head then return end
		lastDive = os.clock()
		task.wait(0.08)
		if not root.Parent or not head.Parent then return end
		local delta = head.Position + Vector3.new(0, 1, 0) - root.Position
		local t = math.max(delta.Magnitude / diveSpeed, 0.1)
		root.AssemblyLinearVelocity = delta / t + Vector3.new(0, workspace.Gravity * t / 2, 0)
	end)
end
if LP.Character then task.spawn(hookDive, LP.Character) end
bind(LP.CharacterAdded, hookDive)

local mp = scrolls[1]
section(mp, "Dashboard")

local dash = new("Frame", {
	Parent = mp,
	Size = UDim2.new(1, 0, 0, 118),
	BackgroundTransparency = 1,
	LayoutOrder = nextOrder(),
})

local banner = new("CanvasGroup", {
	Parent = dash,
	Size = UDim2.new(0.5, -7, 1, 0),
	BackgroundColor3 = Color3.fromRGB(60, 40, 140),
	BorderSizePixel = 0,
})
corner(banner, 10)

local bannerBg = new("Frame", {Parent = banner, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0})
local bannerGrad = new("UIGradient", {
	Parent = bannerBg,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(40, 24, 100)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(112, 82, 222)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(46, 28, 112)),
	}),
	Rotation = 30,
})

local swirlHolder = new("Frame", {
	Parent = banner,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
})
local swirlScale = new("UIScale", {Parent = swirlHolder})

local swirlColors = {
	Color3.fromRGB(20, 12, 46),
	Color3.fromRGB(138, 108, 240),
	Color3.fromRGB(86, 58, 190),
	Color3.fromRGB(176, 156, 252),
	Color3.fromRGB(34, 22, 82),
	Color3.fromRGB(110, 80, 215),
}

local rnd = Random.new(42)
local swirls = {}
for i = 1, 20 do
	local x, y = rnd:NextNumber(-0.1, 1.1), rnd:NextNumber(-0.25, 1.25)
	local f = new("Frame", {
		Parent = swirlHolder,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(x, y),
		Size = UDim2.fromOffset(rnd:NextInteger(140, 360), rnd:NextInteger(28, 120)),
		Rotation = rnd:NextNumber(0, 180),
		BackgroundTransparency = 1,
	})
	corner(f, "full")
	stroke(f, swirlColors[i % #swirlColors + 1], rnd:NextInteger(5, 14), rnd:NextNumber(0, 0.35))
	table.insert(swirls, {
		f = f,
		base = f.Rotation,
		x = x,
		y = y,
		sp = rnd:NextNumber(0.25, 0.6) * (i % 2 == 0 and 1 or -1),
		ph = rnd:NextNumber(0, math.pi * 2),
	})
end

local shade = new("Frame", {
	Parent = banner,
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.new(0, 0, 0),
	BorderSizePixel = 0,
	ZIndex = 2,
})
new("UIGradient", {Parent = shade, Transparency = ns(0, 0.35, 0.55, 0.85, 1, 1)})

label(banner, "NOIR HUB", 22, Color3.fromRGB(242, 238, 255), Enum.Font.GothamBold, UDim2.fromOffset(16, 14), UDim2.new(1, -32, 0, 26), {ZIndex = 3})
label(banner, "หมัดครึ่งหนึ่ง", 14, Color3.fromRGB(218, 208, 252), Enum.Font.GothamMedium, UDim2.fromOffset(16, 40), UDim2.new(1, -32, 0, 18), {ZIndex = 3})

banner.MouseEnter:Connect(function()
	tween(swirlScale, 0.6, {Scale = 1.12})
end)
banner.MouseLeave:Connect(function()
	tween(swirlScale, 0.6, {Scale = 1})
end)

local ringCard = new("Frame", {
	Parent = dash,
	Position = UDim2.new(0.5, 7, 0, 0),
	Size = UDim2.new(0.5, -7, 1, 0),
	BackgroundColor3 = C.Card,
	BorderSizePixel = 0,
})
corner(ringCard, 10)
local ringStroke = stroke(ringCard, C.Stroke, 1)
ringCard.MouseEnter:Connect(function()
	tween(ringStroke, 0.25, {Color = C.StrokeHi})
end)
ringCard.MouseLeave:Connect(function()
	tween(ringStroke, 0.25, {Color = C.Stroke})
end)

local ringHolder = new("Frame", {
	Parent = ringCard,
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 16, 0.5, 0),
	Size = UDim2.fromOffset(84, 84),
	BackgroundTransparency = 1,
})

local ringTrack = new("Frame", {Parent = ringHolder, Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.RingTrack, BorderSizePixel = 0, ZIndex = 1})
corner(ringTrack, "full")

local ringGrads = {}
for s = 0, 1 do
	local clip = new("Frame", {
		Parent = ringHolder,
		Position = UDim2.fromScale(s * 0.5, 0),
		Size = UDim2.fromScale(0.5, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 2,
	})
	local circ = new("Frame", {
		Parent = clip,
		Position = UDim2.fromScale(-s, 0),
		Size = UDim2.fromScale(2, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
	})
	corner(circ, "full")
	ringGrads[s] = new("UIGradient", {
		Parent = circ,
		Color = ColorSequence.new(Color3.fromRGB(150, 128, 235), C.Accent),
		Transparency = ns(0, 0, 0.499, 0, 0.5, 1, 1, 1),
		Rotation = s == 0 and -180 or 0,
	})
end

local ringMask = new("Frame", {
	Parent = ringHolder,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(68, 68),
	BackgroundColor3 = C.Card,
	BorderSizePixel = 0,
	ZIndex = 3,
})
corner(ringMask, "full")

local ringNum = label(ringMask, "0", 22, C.Text, Enum.Font.GothamBold, UDim2.new(0, 0, 0.5, -17), UDim2.new(1, 0, 0, 24), {
	TextXAlignment = Enum.TextXAlignment.Center,
})
label(ringMask, RING_UNIT, 8, C.Sub, Enum.Font.GothamBold, UDim2.new(0, 0, 0.5, 8), UDim2.new(1, 0, 0, 10), {
	TextXAlignment = Enum.TextXAlignment.Center,
})

label(ringCard, "Discord", 22, C.Text, Enum.Font.GothamBold, UDim2.new(0, 116, 0.5, -24), UDim2.new(1, -128, 0, 26))
label(ringCard, "discord.gg/FZ6jSKGuY5", 14, C.Sub, Enum.Font.GothamMedium, UDim2.new(0, 116, 0.5, 4), UDim2.new(1, -128, 0, 18))

local ringValue = Instance.new("NumberValue")
ringValue.Changed:Connect(function(p)
	ringGrads[1].Rotation = math.clamp(p * 360, 0, 180)
	ringGrads[0].Rotation = math.clamp(p * 360 - 360, -180, 0)
	ringNum.Text = tostring(math.floor(p * RING_MAX + 0.5))
end)

local function playRing()
	ringValue.Value = 0
	tween(ringValue, 1.4, {Value = math.clamp(RING_VALUE / RING_MAX, 0, 1)}, Enum.EasingStyle.Quint)
end

divider(mp)
section(mp, "Community")
buttonRow(mp, "คัดลอกลิงก์ Discord", DISCORD, copyDiscord)

local zp = scrolls[2]
section(zp, "โหมดซอมบี้ / NPC")
toggleRow(zp, "Auto Punch", "ต่อยบอทที่อยู่ตรงหน้า (ทำงานตอนปิดเมนู)", false, function(v)
	if v and not VIM then
		notify("ตัวรันไม่รองรับ VirtualInputManager")
		return
	end
	flags.punch = v
	notify(v and "Auto Punch เปิด ปิดเมนูเพื่อเริ่ม" or "Auto Punch ปิด")
end)
sliderRow(zp, zp, "ระยะต่อย", 4, 14, punchRange, " studs", function(v) punchRange = v end)
sliderRow(zp, zp, "หน่วงต่อหมัด", 2, 10, 4, "00ms", function(v) punchDelay = v / 10 end)
toggleRow(zp, "ESP ซอมบี้ / NPC", "มองเห็นบอทผ่านกำแพง", false, function(v)
	flags.esp = v
	if not v then clearMarks() end
end)

section(zp, "ล็อคเป้า / พุ่งใส่หัว")
toggleRow(zp, "ล็อคเป้าซอมบี้ / NPC", "กล้องล็อคหัวตัวที่ใกล้สุด (ตอนปิดเมนู)", false, function(v) flags.lock = v end)
sliderRow(zp, zp, "ระยะล็อค", 10, 80, lockRange, " studs", function(v) lockRange = v end)
toggleRow(zp, "กระโดดพุ่งใส่หัว", "กระโดดแล้วพุ่งเข้าหาบอทที่ใกล้สุด", false, function(v) flags.dive = v end)
sliderRow(zp, zp, "ระยะพุ่ง", 10, 60, diveRange, " studs", function(v) diveRange = v end)
sliderRow(zp, zp, "ความเร็วพุ่ง", 40, 150, diveSpeed, "", function(v) diveSpeed = v end)

local rp = scrolls[3]
section(rp, "รางวัลของตัวเอง")
buttonRow(rp, "รับรางวัลรายวัน", "กดปุ่มรับของเกมให้", function()
	local ok, why = claimDaily()
	notify(ok and "กดรับรายวันแล้ว" or why)
end)
buttonRow(rp, "รับพาสวันหยุดทั้งหมด", "กดปุ่ม Claim All ให้", function()
	local ok, why = claimPass()
	notify(ok and "กด Claim All แล้ว" or why)
end)
toggleRow(rp, "Auto Claim", "กดรับทั้งสองอย่างทุก 60 วินาที", false, function(v) flags.claim = v end)

local pp = scrolls[4]
section(pp, "Profile")
local prof = cardBase(pp, 76)
local avatar = new("ImageLabel", {
	Parent = prof,
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 16, 0.5, 0),
	Size = UDim2.fromOffset(50, 50),
	BackgroundColor3 = Color3.fromRGB(34, 32, 50),
	BorderSizePixel = 0,
})
corner(avatar, "full")
stroke(avatar, C.Accent2, 1.5, 0.3)
label(prof, LP.DisplayName, 16, C.Text, Enum.Font.GothamBold, UDim2.fromOffset(80, 18), UDim2.new(1, -96, 0, 20))
label(prof, "@" .. LP.Name, 13, C.Sub, Enum.Font.Gotham, UDim2.fromOffset(80, 40), UDim2.new(1, -96, 0, 18))

section(pp, "บิน")
flySet = toggleRow(pp, "บิน", "ใช้ได้ตอนอยู่ในเซิร์ฟคนเดียว", false, function(v)
	if v and not alone() then
		flySet(false, true)
		notify("บินได้เฉพาะตอนไม่มีผู้เล่นอื่นในเซิร์ฟ")
		return
	end
	if v then flags.fly = true else stopFly() end
end)
sliderRow(pp, pp, "ความเร็วบิน", 20, 150, flySpeed, "", function(v) flySpeed = v end)

section(pp, "Camera")
local fovLock
local setFov = sliderRow(pp, pp, "Field of View", 50, 120, math.floor(Camera.FieldOfView + 0.5), "°", function(v)
	fovLock = v
end)
buttonRow(pp, "Reset Camera", "คืนค่ามุมกล้องของเกม", function()
	setFov(70)
	fovLock = nil
	Camera.FieldOfView = 70
	notify("รีเซ็ตกล้องแล้ว")
end)
bind(RunService.RenderStepped, function()
	if fovLock then Camera.FieldOfView = fovLock end
	if flags.bright then
		Lighting.Brightness = 2
		Lighting.Ambient = Color3.fromRGB(170, 170, 170)
		Lighting.OutdoorAmbient = Color3.fromRGB(170, 170, 170)
		Lighting.FogEnd = 100000
		Lighting.ClockTime = 14
	end
end)

local perf = scrolls[5]
section(perf, "Statistics")
local statLabels = statRow(perf, {"FPS", "Ping", "Memory"})
section(perf, "Graphics")
local oldShadows = Lighting.GlobalShadows
toggleRow(perf, "Disable Shadows", "ปิดเงาเพื่อเพิ่ม FPS", false, function(v)
	if v then Lighting.GlobalShadows = false else Lighting.GlobalShadows = oldShadows end
end)
toggleRow(perf, "ปิดเอฟเฟกต์หิมะ / ฝน", "ปิดฝน น้ำค้างแข็ง และ post effect", false, setFx)
toggleRow(perf, "Full Bright", "สว่างทั้งแมพ", false, setBright)

local userScale = 1
local function updateFit()
	local vp = Camera.ViewportSize
	fit.Scale = math.clamp(math.min((vp.X - 110) / W, (vp.Y - 30) / H), 0.45, 1) * userScale
end

local toggle

local st = scrolls[6]
section(st, "Interface")
toggleRow(st, "Floating Button", "ปุ่มเปิดเมนูสำหรับมือถือ", true, function(v)
	if toggle then toggle.Visible = v end
end)
sliderRow(st, st, "UI Scale", 60, 120, 100, "%", function(v)
	userScale = v / 100
	updateFit()
end)
section(st, "Other")
buttonRow(st, "Keybind", "RightControl เปิด/ปิดเมนู", function()
	notify("Keybind: RightControl")
end)

local navs = {}
local current = 0

local function selectTab(i)
	if i == current then
		return
	end
	local nv = navs[i]
	tween(highlight, 0.45, {Position = nv.pos})
	tween(dot, 0.45, {Position = UDim2.new(nv.pos.X.Scale, 4, nv.pos.Y.Scale, nv.pos.Y.Offset + 13)})
	tween(dot, 0.15, {Size = UDim2.fromOffset(7, 11)}).Completed:Connect(function()
		tween(dot, 0.3, {Size = UDim2.fromOffset(7, 7)}, Enum.EasingStyle.Back)
	end)
	for j, n in ipairs(navs) do
		local on = j == i
		paint(n.list, on and C.Text or C.Dim)
		tween(n.text, 0.25, {TextColor3 = on and C.Text or C.Dim})
		tween(n.inner, 0.35, {Position = UDim2.fromOffset(on and 4 or 0, 0)})
	end
	local old = pages[current]
	current = i
	if old then
		local tw = tween(old, 0.2, {GroupTransparency = 1, Position = UDim2.fromOffset(-10, 0)})
		tw.Completed:Connect(function()
			if pages[current] ~= old then
				old.Visible = false
			end
		end)
	end
	local p = pages[i]
	p.Visible = true
	p.GroupTransparency = 1
	p.Position = UDim2.fromOffset(16, 0)
	tween(p, 0.45, {GroupTransparency = 0, Position = UDim2.fromOffset(0, 0)})
	if i == 1 then
		playRing()
	end
end

for i, t in ipairs(tabs) do
	local pos = i == #tabs and UDim2.new(0, 14, 1, -46) or UDim2.fromOffset(14, 22 + (i - 1) * 38)
	local b = new("TextButton", {
		Parent = side,
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Position = pos,
		Size = UDim2.fromOffset(162, 34),
		ZIndex = 2,
	})
	local inner = new("Frame", {Parent = b, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1})
	local ic, list = iconBox(inner, t[1], C.Dim, 17)
	ic.Position = UDim2.fromOffset(22, 17)
	local icScale = new("UIScale", {Parent = ic})
	local txt = label(inner, t[2], 14, C.Dim, Enum.Font.GothamMedium, UDim2.fromOffset(42, 0), UDim2.new(1, -46, 1, 0))
	navs[i] = {btn = b, inner = inner, list = list, text = txt, pos = pos}
	b.MouseEnter:Connect(function()
		tween(icScale, 0.3, {Scale = 1.12}, Enum.EasingStyle.Back)
		if current ~= i then
			tween(inner, 0.3, {Position = UDim2.fromOffset(3, 0)})
			tween(txt, 0.2, {TextColor3 = Color3.fromRGB(208, 202, 235)})
			paint(list, Color3.fromRGB(208, 202, 235))
		end
	end)
	b.MouseLeave:Connect(function()
		tween(icScale, 0.3, {Scale = 1})
		if current ~= i then
			tween(inner, 0.3, {Position = UDim2.fromOffset(0, 0)})
			tween(txt, 0.2, {TextColor3 = C.Dim})
			paint(list, C.Dim)
		end
	end)
	b.MouseButton1Down:Connect(function()
		tween(icScale, 0.1, {Scale = 0.85})
	end)
	b.MouseButton1Up:Connect(function()
		tween(icScale, 0.35, {Scale = 1}, Enum.EasingStyle.Back)
	end)
	b.MouseButton1Click:Connect(function()
		selectTab(i)
	end)
end

local opened = false
local collapsed = false
local maxed = false

local function setOpen(state)
	opened = state
	if state then
		wrap.Visible = true
		tween(anim, 0.55, {Scale = 1}, Enum.EasingStyle.Back)
		tween(main, 0.35, {GroupTransparency = 0})
		tween(borderStroke, 0.35, {Transparency = 0})
		for i, n in ipairs(navs) do
			n.inner.Position = UDim2.fromOffset(-30, 0)
			task.delay(0.04 * i, function()
				tween(n.inner, 0.5, {Position = UDim2.fromOffset(i == current and 4 or 0, 0)}, Enum.EasingStyle.Back)
			end)
		end
		if current == 1 then
			playRing()
		end
	else
		tween(anim, 0.3, {Scale = 0.9}, Enum.EasingStyle.Back, Enum.EasingDirection.In)
		tween(main, 0.28, {GroupTransparency = 1})
		tween(borderStroke, 0.28, {Transparency = 1})
		task.delay(0.3, function()
			if not opened then
				wrap.Visible = false
			end
		end)
	end
end

closeBtn.MouseButton1Click:Connect(function()
	setOpen(false)
end)

minBtn.MouseButton1Click:Connect(function()
	collapsed = not collapsed
	local size = collapsed and UDim2.new(1, 0, 0, 62) or UDim2.fromScale(1, 1)
	tween(main, 0.5, {Size = size})
	tween(border, 0.5, {Size = size})
end)

maxBtn.MouseButton1Click:Connect(function()
	maxed = not maxed
	local vp = Camera.ViewportSize
	local s = fit.Scale
	if maxed then
		tween(holder, 0.55, {
			Size = UDim2.fromOffset(math.floor((vp.X - 40) / s), math.floor((vp.Y - 40) / s)),
			Position = UDim2.fromScale(0.5, 0.5),
		})
	else
		tween(holder, 0.55, {Size = UDim2.fromOffset(W, H)})
	end
end)

toggle = new("TextButton", {
	Parent = gui,
	Text = "",
	AutoButtonColor = false,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0, 50, 0.5, 0),
	Size = UDim2.fromOffset(54, 54),
	BackgroundColor3 = C.Bg1,
	ZIndex = 5,
})
corner(toggle, "full")
stroke(toggle, C.Accent2, 1.5, 0.25)
new("UIGradient", {Parent = toggle, Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(150, 140, 190)), Rotation = 90})
local toggleScale = new("UIScale", {Parent = toggle})

local pulse = new("Frame", {
	Parent = toggle,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(54, 54),
	BackgroundTransparency = 1,
})
corner(pulse, "full")
local pulseStroke = stroke(pulse, C.Accent, 2, 1)

local toggleIcon = iconBox(toggle, "logo", C.Accent, 26)

local tgInput, tgStart, tgPos, tgMoved
toggle.InputBegan:Connect(function(input)
	if isPress(input) then
		tgInput, tgStart, tgPos, tgMoved = input, input.Position, toggle.Position, false
		tween(toggleScale, 0.12, {Scale = 0.88})
	end
end)

local dragInput, dragStart, dragPos
top.InputBegan:Connect(function(input)
	if isPress(input) then
		dragInput, dragStart, dragPos = input, input.Position, holder.Position
	end
end)

bind(UserInputService.InputChanged, function(input)
	if tgInput and isMove(input, tgInput) then
		local d = input.Position - tgStart
		if d.Magnitude > 6 then
			tgMoved = true
		end
		if tgMoved then
			tween(toggle, 0.08, {Position = UDim2.new(tgPos.X.Scale, tgPos.X.Offset + d.X, tgPos.Y.Scale, tgPos.Y.Offset + d.Y)}, Enum.EasingStyle.Linear)
		end
	end
	if dragInput and isMove(input, dragInput) then
		local d = input.Position - dragStart
		tween(holder, 0.12, {Position = UDim2.new(dragPos.X.Scale, dragPos.X.Offset + d.X, dragPos.Y.Scale, dragPos.Y.Offset + d.Y)})
	end
end)

bind(UserInputService.InputEnded, function(input)
	if tgInput and isEnd(input, tgInput) then
		tgInput = nil
		tween(toggleScale, 0.4, {Scale = 1}, Enum.EasingStyle.Back)
		if not tgMoved then
			setOpen(not opened)
			tween(toggleIcon, 0.6, {Rotation = toggleIcon.Rotation + 360}, Enum.EasingStyle.Back)
		end
	end
	if dragInput and isEnd(input, dragInput) then
		dragInput = nil
	end
end)

bind(UserInputService.InputBegan, function(input, gp)
	if not gp and input.KeyCode == Enum.KeyCode.RightControl then
		setOpen(not opened)
	end
end)

buttonRow(st, "Unload UI", "Remove the interface completely", function()
	setOpen(false)
	tween(toggleScale, 0.3, {Scale = 0}, Enum.EasingStyle.Back, Enum.EasingDirection.In)
	task.wait(0.35)
	for _, c in ipairs(conns) do
		c:Disconnect()
	end
	gui:Destroy()
end)

updateFit()
bind(Camera:GetPropertyChangedSignal("ViewportSize"), updateFit)

local frames, clock = 0, 0
bind(RunService.RenderStepped, function(dt)
	frames += 1
	if wrap.Visible and current == 1 then
		clock += dt
		for _, s in ipairs(swirls) do
			s.f.Rotation = s.base + math.sin(clock * s.sp + s.ph) * 22
			s.f.Position = UDim2.fromScale(
				s.x + math.sin(clock * s.sp * 0.7 + s.ph) * 0.05,
				s.y + math.cos(clock * s.sp * 0.6 + s.ph) * 0.08
			)
		end
		bannerGrad.Rotation = (30 + clock * 12) % 360
	end
end)

local function getPing()
	local ok, v = pcall(function()
		return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
	end)
	if ok and v and v > 0 then
		return math.floor(v)
	end
	local ok2, v2 = pcall(function()
		return LP:GetNetworkPing() * 2000
	end)
	return ok2 and math.floor(v2) or 0
end

task.spawn(function()
	while gui.Parent do
		task.wait(1)
		statLabels.FPS.Text = tostring(frames)
		frames = 0
		statLabels.Ping.Text = getPing() .. "ms"
		local ok, mem = pcall(function()
			return Stats:GetTotalMemoryUsageMb()
		end)
		statLabels.Memory.Text = ok and (math.floor(mem) .. "MB") or "N/A"
	end
end)

task.spawn(function()
	while gui.Parent do
		pulse.Size = UDim2.fromOffset(54, 54)
		pulseStroke.Transparency = 0.3
		tween(pulse, 1.6, {Size = UDim2.fromOffset(80, 80)}, Enum.EasingStyle.Quad)
		tween(pulseStroke, 1.6, {Transparency = 1}, Enum.EasingStyle.Quad)
		task.wait(2.4)
	end
end)

task.spawn(function()
	local ok, img = pcall(function()
		return Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
	end)
	if ok then
		avatar.Image = img
	end
end)


-- โลโก้และชื่อ NOIR HUB
label(top, "NOIR HUB", 18, C.Text, Enum.Font.GothamBold, UDim2.fromOffset(70, 20), UDim2.fromOffset(200, 24))

do
	local LOGO = "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAMAAAD04JH5AAAAwFBMVEViYGEcHx8sLy67t8Pg3uacnJwaFhY6MzPBvMmdnKRNSkrnGx7n2tyNcXKqFBc+PEBEOztHMDFfXWGAfoI8Rkd/AH9BP0J8hYfQl6A/Qz8Af39VAAB/fwBBQD94h3iFeYWAgH+7w8HAv7//tsgAAAD9/f0BAQH6Awjp6OuzAgPLyNHV09yPAgPMAgUUFRXb2OJHR0eop6onJic1NTW3trgtAQJ0AgNPAgKIh4oSFhZWVlf///92dXeWlpdoaGn8FBg1fnaIAAAAQHRSTlMZomL+/hLnEP//TP4MHv7/VP///v8C/f8QRAIDAv8RF////w4A/v7+/v7+/v7+/P7+/v7+/v/+/v7Q/gX//v/91nDNtQAAC8FJREFUeNrdm4eWm7oWhgGXsSeTk3ba7c3WyALTwZjm93+ru9UwRYDwTHLWOlrJrImD0cfe/y4SYBz+4GH8mQAMNn40gPGHfb/3zeJ3uPrnZ8P434+8ADqrZVmmaV5RM0zr44+xgCWnTZJLmv4E4wMdzgUYjO8OYF0RTOs4p/OtPV7pjw8pIHz8rgAfTXT56fY6Nm6vgGAV3wngl8PhM0L96c90tD9I0fXzd7JAAZc/vOrzCUab4Zxo+cF4xPwOu+JZBAf88M4AT2B+Nzm90plex6zQ+vdlPh6MxeZPnDR1YBZQ+4fbTUHQRjglc2JcBFA8Q+Bf0tOriDmlEWhodsX4/E4ALzT2nfPr9ACCtENAxVgc/vZGADAjXP1lbnZm9VN6EZhnKcar8WYL0NjTmZ7pIBWGEiFxOyfu85sAjMMLiz129jM18nma4JJwLwhL3G4J+vwmCxRbRGPPuSQhuiTbCF0uYOZB9muc4KALIzg5/JMPNwjINwCA/R0IKPSlsoO8CjAJSAA1MOHlqJGc/I06AfFYgIjhBFCgzAcBCii7UHKjfbU/Ho/4yEdQBXHw29cwoQQS4Sx+BRMkCfs1lcK5fXDUBLMAxtZFYVVXR9XAPmJ2kClYpMITNUHKfrvH7e0EidlYDLBBOcmOYwN8Qf4T/IxSR5aBkxhOgthHyT12bin6OJzPmMz8hrnNj3ODfP0ShoJBZmNqggv94IJOTUTeEnOpC66+bx91RhButwmbURKACZzz6ewgrkNmnvRaLAJ4Mt34qD3sfLv9cnFonhAmoDqUAXmmGCdkDCY0RnPvxgwzfFw01r9R6Z0EQUKd4ED5YGZhYgQZPmlbwAzJsumPOM4jiMtGhwiEwQFgONQEChGMAlgot4/Lx37LjMAG9OcOlQIzSUqT4kUbAOwf3K9M3xPYIxkkamEFyF8M4CQBHPdFCwCKD/JbJ2UA9x9zI/YTHpTQnF8AgBFcKMB5qMIRC1hS/zCj51EbeGtKomeMXcQzNK0fiGeINGHROOxS1QAGCsQVY+x5Nsy8Jh62bfiL2X9McxAfGjeH65ADOJAkXpUiUAOY5dGjs2Dbg/m7A5DmfUHK7QWMQNeJNBSgjvOa4AxSkRLgKQwIGH0wN2E/PKBaY09CjHiF/MxmThgAlCbRIw1EoAQwXX9NZ4cJiRhrjxD+R4LYUpdrJcE6C8EGDtUhYCSOaAwSS8cCzwiaDmKzP+yC8a6MPRwEJPbWNsVgDDA1nR2vR+oDnZqaACguEmAgAkMVhEbIp14Hgf2pJHGWhwiFdY0++X4AQlytCbUEsQEHIsP21DmBapGqAEIxdZoO+WUW4OlgRRRgXQVhFLItCNfP4iwKwzpEblgHeckMwX1BfeWpVYmr8JKyE4jFynkoghENwNm9Umy5uLWsiTCJjQPfBXNkQhWUQxLgYy9X4cpF1Ae8IPGa3G+LRlyQ5UHEp1eURByTzHW/7klZAcWKS3IN+ZKlzHZU4AxaNhqJvF2CmnzrpyKlBTbNlpM72o5V/0Cui/zAtleEI4AaPGqGjiZJLjwA1oeaNCyII4lIzD9ZEHFcZjlYaJ/JBIFFZLSOwThzWXGiJZkB6FhAzO+yglhN90El2KH2RMR6EDngjE4oZCGSfRKNxX5PYihbAe59fvl1NJ12ceYjnwgEmjZsWr06wSgKIvxkXdm0BZ7k/LIe22i2NbIjVBJSeZLAbldN7P3KGwTISudhX6pYKQj3N2eAKwjmCjA42gdPMCPQBOV59/m9PaLV2UkdhQaHABu3Nz+kVITK2R6gimAFFXAjsDzdEOxWOStIqZDADIDZsT8bFMnX6ERwjuoyFgC29AL29rRJS6kSQQIfJ6uhIQQQdqar2Uc6PXIMVpAm8AQBtIngRLZQUkhg0KFxARARYiKZ8A8DnW6sikIi3UARaFNj73k2BoDZjog7QIQ+loYXWbnUaox9d182BDQTEbKLEF+xKFYmhsIAUgDYFYbPRGL0tVpS8FhmN27w6HbGVx6I59NcV8xrgMy/WBoey9KgIwQbPO7GIh6hWK1JEJQ8FZ2HLWEXgCuwqT+4MXze3A6ZFULFSfcVz0rezia7OhIAcysjZgD3HlYiJWCWCpCOELAvj4vIbkdL9YqsdplYHJwn14aGUEDVB6BFwb0TTAkhkMdVNcpg5tWKwN9dxTpTulaz/jq1Oja7BmgAEIqzO4AsUorLr1ueqlG8X60ow2qfhT71wdmhlWhchJuuAtoAKEftod62iEPUlkq4/bRiY5eFId7ScpCiZ2MzbgEuQawE6A1Vn4TbBwCA7aJsFwMA2UNlqVCawlIxdE2jGAO49orQBACqFQBuFwBsEFIHrDLfj2l3/SWJAuJH4fa5fX/X6Ekw1gNA0XoeIEB5uYqhK/RDF3IB5vImISo62u94wD1qAqDB/lXfBdQEiDYqIfSNrS4NB5FpqFxg9j0wDdCO1zEAmpTqb6jf0+F6uxkCFNfBSWcAekJQAPATRKS3fMWr0Cx6AFIC9hKA7qUpAHgnEQ0KSNzatzZkK/o8kMA8AHLJCEDc6iSCYerMtsXABUyD0UKATuJWpSqQYS02uTqrlbDpC4yOButxgNCfEYISoAQjeYPU7a2/mQMLXIcZrgMQHUs1gSxOSoD/wuqReN21O6aLFbfoAfAgCKYA2kVZIQQlAJTRHNvdbSRYKXjbax/gxR1WmT4ATWLjQlAD+GiPu2s12ibjfKCBTasbHgVo9RtDIagBMhS012qYStDzssga1AItABHZSiHYSoAY+Su6Xl3LDU628fkreu5bQBdA9HwqISgBwC6wXmMNMmXwMNtSisyXvgX4knAGoCZ89aMcpatsWUL0DbOlGkgP871PL0b9aljoiTBiYWJH8/npfqIIhTURO61i5zXL76VgURjShTprivMFAPTY/ZrYpNlrhmhWleP5RMQAeMHO9AGoarckWK0JkwImsdt5rEM7FUsA3hQHiwCQ64crTLC98mroCtU9oTnYFhgB4L3QWE4aADTbnaVfRp+irWl1O3NjvCMbA+CeGstJqBfPDOBabKwt2pqmNbYymm9I2gBcCLUWADvqyuYoJu+e80RQ6QGgyJ6WImlvcSFkFk/zj3DMNKVdAC6E2J0HYEnD0nmMx5xuy3sA3Fh2OAfAz6EBMLswie5bNe0S6M8A8P0lY/wO7f0/iuml2cACohcqpwEqHgRaT1KZk4vToQXEjk01CcCytqnzKJf0QTYBUOZ+jyEYkSJpb3JOPtTXskBxHd2goFfb3BjuFmG1FEnTj3AJ/F3rUS5rZIsGdZcMpIOQK6VI2mnI1H2ajvcErhKgszPUQWDrs3oEYNYDqm26bwqAcnh7utuWZ0oAXjQ32gBiq94eAATKO+QdKQYqgGjWA70EYfW3aqe2xVoINHSIOwCQEtQH4IHQbFYP7l0MHpXoZMWoD6BhgH6K/AtqOYEDZNNPa7RFmncBAg0DDHK02Yo5BjC3OSwRmJ/KDoCrYYDhg02tjqPZrtdCcNt5mTShuVkGIO/Z8K5L8waBRGjlZSIVOPtotTF22xTOhvVukdwR7i0CEQKac4Dyzqk5tSE8jZDJAkh46Xb/9QjAP68PETCETDTCdqnnAPW9Y0P37ogCoeRPF/q68488xqPeC9VBiFqLR/PwKIAMBVQuJjgGtmzdrsXjAA2Bj5cjiOX7dXN4A0BDEMaLTeDK+Y23ADRKXOgGed9Id/6Jowz5JEu4IBoC0R6auvNPHfZiNv2Y5tOlTYdgFtrvDUweZ91bTw0pkKYaW+xtpPd408q4v8MWVZMBgaumHbkuem9l5uC7GyCx58EIAw7yez9mFod3BOgYge71/DvuNYh2XPqtbtA0Fr65o3Gwde2tCP28zCoYWZlH3WXZ1TosHYbGAUUfYWRcreLw/gDyLYvZ6c1Hpl/gL8O8Tl78o29OLvheYajt4JrWG95cXfjVDUBc78K7mjD55pETPQTQbGzT95ufjSdjUzx2GW+wwAOvybwzgPgWe8f7XV4b/1O9/P7Q+D/7EVZbmiVcMAAAAABJRU5ErkJggg=="
	local function b64(data)
		local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
		local out, acc, bits = {}, 0, 0
		for ch in data:gmatch("[%w%+/]") do
			acc = acc * 64 + chars:find(ch, 1, true) - 1
			bits += 6
			if bits >= 8 then
				bits -= 8
				table.insert(out, string.char(math.floor(acc / 2 ^ bits)))
				acc %= 2 ^ bits
			end
		end
		return table.concat(out)
	end
	local ok, asset = pcall(function()
		writefile("NoirHub_logo.png", b64(LOGO))
		return (getcustomasset or getsynasset)("NoirHub_logo.png")
	end)
	if ok and asset then
		for _, info in ipairs({{logo, 40}, {toggleIcon, 46}}) do
			local holderFrame, size = info[1], info[2]
			holderFrame:ClearAllChildren()
			holderFrame.Size = UDim2.fromOffset(size, size)
			local img = new("ImageLabel", {
				Parent = holderFrame,
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Color3.new(1, 1, 1),
				Image = asset,
				ZIndex = 6,
			})
			corner(img, "full")
		end
	end
end

local function cleanup()
	flags.punch, flags.claim, flags.esp = false, false, false
	flags.lock, flags.dive = false, false
	stopFly()
	RunService:UnbindFromRenderStep("NoirLock")
	clearMarks()
	setBright(false)
	setFx(false)
	Lighting.GlobalShadows = oldShadows
end
gui.Destroying:Connect(cleanup)
env.NoirHubUnload = function()
	cleanup()
	for _, c in ipairs(conns) do c:Disconnect() end
	gui:Destroy()
end

task.spawn(function()
	local side = "L"
	while gui.Parent do
		task.wait(punchDelay)
		if flags.punch and not wrap.Visible and not UserInputService:GetFocusedTextBox() and botInFront() then
			punch(side)
			side = side == "L" and "R" or "L"
		end
	end
end)

task.spawn(function()
	local lastClaim = 0
	while gui.Parent do
		task.wait(1)
		if flags.esp then updateMarks() end
		if flags.claim and os.clock() - lastClaim >= 60 then
			lastClaim = os.clock()
			pcall(claimDaily)
			pcall(claimPass)
		end
	end
end)

selectTab(1)
