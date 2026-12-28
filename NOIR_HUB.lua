--[[
    NOIR HUB
    Target: place 128516664027669 (throw / pets game), built from its GUI dump.
    Menu: RightControl or the round logo button.

    Logo: put noirhub_logo.png in the executor's "workspace" folder,
    or upload it to Roblox and set CFG.LogoAssetId.
]]

local CFG = {
    LogoAssetId = "",            -- "rbxassetid://123456"
    LogoFile = "noirhub_logo.png",

    FlySpeed = 100,
    ExtraSpeed = 50,             -- added on top of WalkSpeed
    SellInterval = 30,           -- seconds between Auto Sell runs
    PromptRange = 12,
}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local VirtualUser = game:GetService("VirtualUser")

local TweenService = game:GetService("TweenService")
local Stats = game:GetService("Stats")
local UserInputService = UIS
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local env = (getgenv and getgenv()) or _G
if env.NOIR_UNLOAD then pcall(env.NOIR_UNLOAD) end

local alive = true
local S = {}                     -- feature states
local conns = {}

local function connect(signal, fn)
    local c = signal:Connect(fn)
    table.insert(conns, c)
    return c
end

local function loop(interval, fn)
    task.spawn(function()
        while alive do
            local ok, err = pcall(fn)
            if not ok then warn("[NOIR HUB] " .. tostring(err)) end
            task.wait(interval)
        end
    end)
end

local function getChar()
    local c = LP.Character
    if not c then return nil end
    local hrp = c:FindFirstChild("HumanoidRootPart")
    local hum = c:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return nil end
    return c, hrp, hum
end

local bind = connect

---------------------------------------------------------------- game GUI

-- Paths come from the StarterGui dump; at runtime the copies live in PlayerGui.
local PlayerGui = LP:WaitForChild("PlayerGui")

local function find(path, root)
    local node = root or PlayerGui
    for name in string.gmatch(path, "[^/]+") do
        node = node:FindFirstChild(name)
        if not node then return nil end
    end
    return node
end

local function isShown(o)
    while o and o ~= PlayerGui do
        if o:IsA("GuiObject") and not o.Visible then return false end
        if o:IsA("ScreenGui") and not o.Enabled then return false end
        o = o.Parent
    end
    return o ~= nil
end

local warned = false

-- Fires only the first signal that has listeners, so a toggle is not hit twice.
local function press(b)
    if not b then return false end
    if getconnections then
        for _, name in ipairs({ "Activated", "MouseButton1Click", "MouseButton1Down" }) do
            local list = getconnections(b[name])
            if #list > 0 then
                for _, c in ipairs(list) do pcall(function() c:Fire() end) end
                return true
            end
        end
        return false
    end
    if firesignal then firesignal(b.Activated) return true end
    if not warned then
        warned = true
        warn("[NOIR HUB] executor has no getconnections/firesignal; auto buttons will not work")
    end
    return false
end

-- press while the toggle is on; onlyShown = wait for the popup to be on screen
local function auto(key, path, interval, onlyShown)
    loop(interval, function()
        if not S[key] then return end
        local b = find(path)
        if b and (not onlyShown or isShown(b)) then press(b) end
    end)
end

local UP = "TossMenus/Upgrades/Body/"

auto("AutoThrow", "TossHud/Idle/TossHolder/Toss", 0.5, true)
auto("UpStrength", UP .. "Strength/Buy", 1)
auto("UpLuck", UP .. "List/Luck/Buy", 1)
auto("UpGrip", UP .. "List/Grip/Buy", 1)
auto("UpSize", UP .. "List/Size/Buy", 1)
auto("UpLamp", UP .. "List/Lamp/Buy", 1)
auto("UpNest", UP .. "List/Boost/Buy", 1)
auto("EquipBest", "TossSide/ActivePets/EquipBest", 10)
auto("ClaimQuests", "TossMenus/Quests/Body/Head/ClaimAll", 15)
auto("ClaimPopup", "TossQuestDone/QuestDone/Claim", 1, true)
auto("FreeGift", "TossMenus/Free Gift!/Body/Claim", 30)
auto("Welcome", "TossWelcome/Welcome/Claim", 2, true)
auto("IndexReward", "TossMenus/Pet Index/RewardBox/Action", 20)
auto("IndexReward", "TossMenus/Pet Index/Well/EventsPage/KingReward/Progress/ClaimButton", 20)
auto("ClosePopups", "TossAdBoost/Spot/Holder/Card/Close", 1, true)
auto("ClosePopups", "TossMail/Dim/Card/Ok", 1, true)
auto("ClosePopups", "TossAutoRecap/AutoRecap/Nice", 1, true)

loop(1, function()
    if not S.Rebirth then return end
    local frame = find(UP .. "List/Rebirth")
    if frame and frame.Visible then press(frame:FindFirstChild("Buy")) end
end)

loop(3, function()
    if not S.HatchAll then return end
    local b = find("TossSide/GrowingEggs/Header/HatchAll")
    if b and b.Visible then press(b) end
end)

loop(1, function()
    if not S.AutoSell then return end
    press(find("TossMenus/Sell Pets/Body/SellAll"))
    task.wait(0.5)
    if not S.AutoSell then return end
    local yes = find("TossMenus/Sell Pets/Body/AreYouSure/Box/Yes")
    if yes and yes.Parent.Parent.Visible then press(yes) end
    task.wait(CFG.SellInterval)
end)

loop(0.4, function()
    if not S.Presents then return end
    local screen = find("TossPresents")
    if not screen then return end
    for _, present in ipairs(screen:GetChildren()) do
        local b = find("Front/Button", present)
        if b and isShown(b) then press(b) end
    end
end)

-- Strength training: hold your weight, this clicks it.
loop(0.15, function()
    if not S.AutoTrain then return end
    local c = getChar()
    local tool = c and c:FindFirstChildOfClass("Tool")
    if not tool then return end
    tool:Activate()
    VirtualUser:CaptureController()
    VirtualUser:ClickButton1(Vector2.new(850, 160))
end)

loop(0.5, function()
    if not S.AutoPrompt or not fireproximityprompt then return end
    local _, hrp = getChar()
    if not hrp then return end
    for _, o in ipairs(workspace:GetDescendants()) do
        if o:IsA("ProximityPrompt") and o.Enabled then
            local part = o.Parent
            if part and part:IsA("Attachment") then part = part.Parent end
            if part and part:IsA("BasePart")
                and (part.Position - hrp.Position).Magnitude <= CFG.PromptRange then
                fireproximityprompt(o)
            end
        end
    end
end)

---------------------------------------------------------------- movement

local collideBackup = {}

local function setNoclip(on)
    if on then
        local c = LP.Character
        if not c then return end
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") and p.CanCollide then
                collideBackup[p] = true
                p.CanCollide = false
            end
        end
    else
        for p in pairs(collideBackup) do
            if p.Parent then p.CanCollide = true end
        end
        table.clear(collideBackup)
    end
end

connect(RunService.Stepped, function()
    if S.Noclip then setNoclip(true) end
end)

connect(RunService.Heartbeat, function(dt)
    local c, hrp, hum = getChar()
    if not c then return end
    if S.Fly then
        local cam = workspace.CurrentCamera
        local md = hum.MoveDirection
        local look, right = cam.CFrame.LookVector, cam.CFrame.RightVector
        local flat = Vector3.new(look.X, 0, look.Z)
        local dir = Vector3.zero
        if flat.Magnitude > 0.01 then
            dir = look * md:Dot(flat.Unit) + right * md:Dot(right)
        end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.yAxis end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.yAxis end
        if dir.Magnitude > 1 then dir = dir.Unit end
        hrp.AssemblyLinearVelocity = dir * CFG.FlySpeed
    elseif S.Speed and hum.MoveDirection.Magnitude > 0 then
        hrp.CFrame = hrp.CFrame + hum.MoveDirection * CFG.ExtraSpeed * dt
    end
end)

connect(UIS.JumpRequest, function()
    local c, hrp, hum = getChar()
    if not c or not S.InfJump then return end
    local v = hrp.AssemblyLinearVelocity
    hum:ChangeState(Enum.HumanoidStateType.Jumping)
    hrp.AssemblyLinearVelocity = Vector3.new(v.X, 60, v.Z)
end)

local function posOf(o)
    if o:IsA("BasePart") then return o.Position end
    if o:IsA("Model") then return o:GetPivot().Position end
    local h = o:FindFirstChildWhichIsA("BasePart", true)
    return h and h.Position or nil
end

-- teleport to the workspace object, or to the nearest child if it is a folder
local function goTo(name)
    local c, hrp = getChar()
    local target = workspace:FindFirstChild(name)
    if not c or not target then return false end
    local list = target:IsA("Folder") and target:GetChildren() or { target }
    local best, bestDist = nil, math.huge
    for _, o in ipairs(list) do
        local p = posOf(o)
        if p and (p - hrp.Position).Magnitude < bestDist then
            best, bestDist = p, (p - hrp.Position).Magnitude
        end
    end
    if not best then return false end
    hrp.CFrame = CFrame.new(best + Vector3.new(0, 6, 0))
    hrp.AssemblyLinearVelocity = Vector3.zero
    return true
end

---------------------------------------------------------------- UI (from free_UI)

local W, H = 660, 400
local RING_MAX, RING_UNIT = 28, "ACTIVE"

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
	ring(p, l, 10, 10, 19, 1.6, c)
	line(p, l, 6, 14.5, 6, 5.5, 2.4, c)
	line(p, l, 6, 5.5, 14, 14.5, 2.4, c)
	line(p, l, 14, 14.5, 14, 5.5, 2.4, c)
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

local function logoImage()
	if CFG.LogoAssetId ~= "" then return CFG.LogoAssetId end
	if getcustomasset and isfile and isfile(CFG.LogoFile) then
		return getcustomasset(CFG.LogoFile)
	end
	return nil
end

-- the NOIR HUB image if available, otherwise the drawn "N"
local function logoWidget(parent, size)
	local img = logoImage()
	if not img then
		return (iconBox(parent, "logo", C.Accent, size))
	end
	local o = new("ImageLabel", {
		Parent = parent,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(size, size),
		BackgroundColor3 = Color3.new(1, 1, 1),
		Image = img,
	})
	corner(o, "full")
	return o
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

local logo = logoWidget(top, 38)
logo.Position = UDim2.fromOffset(42, 32)
label(top, "NOIR HUB", 20, C.Text, Enum.Font.GothamBlack, UDim2.fromOffset(72, 20), UDim2.fromOffset(200, 24))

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

---------------------------------------------------------------- visuals

local espFolder = Instance.new("Folder")
espFolder.Parent = gui
local esp = {}                   -- [object] = BillboardGui

loop(0.4, function()
    local _, myHrp = getChar()
    local origin = myHrp and myHrp.Position or workspace.CurrentCamera.CFrame.Position
    local seen = {}

    local function mark(o, pos, text, color)
        if not pos then return end
        seen[o] = true
        local b = esp[o]
        if not b then
            b = Instance.new("BillboardGui")
            b.Size = UDim2.fromOffset(220, 30)
            b.AlwaysOnTop = true
            local l = Instance.new("TextLabel")
            l.Name = "L"
            l.Size = UDim2.fromScale(1, 1)
            l.BackgroundTransparency = 1
            l.Font = Enum.Font.GothamBold
            l.TextSize = 13
            l.TextStrokeTransparency = 0.3
            l.Parent = b
            b.Parent = espFolder
            esp[o] = b
        end
        b.Adornee = o
        b.L.TextColor3 = color
        b.L.Text = string.format("%s [%dm]", text, (pos - origin).Magnitude)
    end

    if S.EspPlayers then
        for _, p in ipairs(Players:GetPlayers()) do
            local m = p.Character
            local hrp = m and m:FindFirstChild("HumanoidRootPart")
            if p ~= LP and hrp then
                mark(m, hrp.Position, p.DisplayName, Color3.fromRGB(80, 200, 255))
            end
        end
    end
    if S.EspEggs then
        for _, name in ipairs({ "FreeEggs", "MechaEggs" }) do
            local f = workspace:FindFirstChild(name)
            for _, o in ipairs(f and f:GetChildren() or {}) do
                if o:IsA("Model") or o:IsA("BasePart") then
                    mark(o, posOf(o), o.Name, Color3.fromRGB(255, 220, 60))
                end
            end
        end
    end

    for o, b in pairs(esp) do
        if not seen[o] then b:Destroy() esp[o] = nil end
    end
end)

local lightBackup = nil

local function restoreLight()
    if not lightBackup then return end
    for k, v in pairs(lightBackup) do Lighting[k] = v end
    lightBackup = nil
end

connect(RunService.RenderStepped, function()
    if S.FullBright then
        lightBackup = lightBackup or {
            Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime,
            Ambient = Lighting.Ambient, GlobalShadows = Lighting.GlobalShadows,
        }
        Lighting.Brightness, Lighting.ClockTime = 2, 14
        Lighting.Ambient, Lighting.GlobalShadows = Color3.new(1, 1, 1), false
    else
        restoreLight()
    end
end)

connect(LP.Idled, function()
    if not S.AntiAfk then return end
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new())
end)

---------------------------------------------------------------- pages

local tabs = {
	{"home", "Main"},
	{"compass", "Farm"},
	{"gauge", "Upgrade"},
	{"bag", "Claim"},
	{"user", "Player"},
	{"plane", "World"},
	{"gear", "Settings"},
}

local scrolls = {}
for i = 1, #tabs do
	scrolls[i] = makePage()
end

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
label(banner, "29 functions ready", 14, Color3.fromRGB(218, 208, 252), Enum.Font.GothamMedium, UDim2.fromOffset(16, 40), UDim2.new(1, -32, 0, 18), {ZIndex = 3})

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

label(ringCard, "Features", 22, C.Text, Enum.Font.GothamBold, UDim2.new(0, 116, 0.5, -24), UDim2.new(1, -128, 0, 26))
label(ringCard, "running now", 14, C.Sub, Enum.Font.GothamMedium, UDim2.new(0, 116, 0.5, 4), UDim2.new(1, -128, 0, 18))

local ringValue = Instance.new("NumberValue")
ringValue.Changed:Connect(function(p)
	ringGrads[1].Rotation = math.clamp(p * 360, 0, 180)
	ringGrads[0].Rotation = math.clamp(p * 360 - 360, -180, 0)
	ringNum.Text = tostring(math.floor(p * RING_MAX + 0.5))
end)

local setters = {}

local function activeCount()
	local n = 0
	for key in pairs(setters) do
		if S[key] then n += 1 end
	end
	return n
end

local function refreshRing()
	tween(ringValue, 0.6, {Value = activeCount() / RING_MAX})
end

local function playRing()
	ringValue.Value = 0
	tween(ringValue, 1.4, {Value = activeCount() / RING_MAX})
end

local function feature(page, key, title, desc, onChange)
	setters[key] = toggleRow(page, title, desc, false, function(v)
		S[key] = v
		if onChange then onChange(v) end
		refreshRing()
		notify(title .. (v and " enabled" or " disabled"))
	end)
end

divider(mp)
section(mp, "Quick Actions")
buttonRow(mp, "Stop All", "Turn every feature off", function()
	for key, set in pairs(setters) do
		if S[key] then set(false) end
	end
end)
section(mp, "Statistics")
local statLabels = statRow(mp, {"FPS", "Ping", "Memory"})

local fp = scrolls[2]
section(fp, "Farm")
feature(fp, "AutoThrow", "Auto Throw", "Press THROW whenever it is on screen")
feature(fp, "AutoTrain", "Auto Train", "Hold your weight, it clicks for you")
feature(fp, "AutoSell", "Auto Sell All Pets", "Lock the pets you want to keep first")
feature(fp, "EquipBest", "Auto Equip Best", "Keep your best pets equipped")
feature(fp, "HatchAll", "Auto Hatch All", "Hatch eggs that are ready")
feature(fp, "AutoPrompt", "Auto Interact", "Use prompts near you")
sliderRow(fp, fp, "Sell Interval", 5, 120, CFG.SellInterval, "s", function(v)
	CFG.SellInterval = v
end)

local up = scrolls[3]
section(up, "Upgrades (in-game cash)")
feature(up, "UpStrength", "Auto Strength", "Buy strength upgrades")
feature(up, "UpLuck", "Auto Lucky Charm", "Buy luck upgrades")
feature(up, "UpGrip", "Auto Sticky Hands", "Buy grip upgrades")
feature(up, "UpSize", "Auto Size", "Buy size upgrades")
feature(up, "UpLamp", "Auto Warm Lamp", "Buy lamp upgrades")
feature(up, "UpNest", "Auto Cozy Nest", "Buy nest upgrades")
feature(up, "Rebirth", "Auto Rebirth", "Rebirth when the option appears")

local cl = scrolls[4]
section(cl, "Rewards")
feature(cl, "ClaimQuests", "Auto Claim Quests", "Claim all finished quests")
feature(cl, "ClaimPopup", "Auto Quest Popup", "Claim the quest done popup")
feature(cl, "FreeGift", "Auto Free Gift", "Claim the free gift")
feature(cl, "Welcome", "Auto Offline Cash", "Claim the welcome back reward")
feature(cl, "Presents", "Auto Presents", "Tap presents that show up")
feature(cl, "IndexReward", "Auto Index Reward", "Claim pet index rewards")
feature(cl, "ClosePopups", "Auto Close Popups", "Close ad, mail and recap popups")

local pp = scrolls[5]
section(pp, "Movement")
feature(pp, "Fly", "Fly", "Space up, LeftControl down")
sliderRow(pp, pp, "Fly Speed", 20, 300, CFG.FlySpeed, "", function(v)
	CFG.FlySpeed = v
end)
feature(pp, "Speed", "Speed", "Move faster")
sliderRow(pp, pp, "Extra Speed", 10, 200, CFG.ExtraSpeed, "", function(v)
	CFG.ExtraSpeed = v
end)
feature(pp, "Noclip", "Noclip", "Walk through walls", function(on)
	if not on then setNoclip(false) end
end)
feature(pp, "InfJump", "Infinite Jump", "Jump again in mid air")
feature(pp, "AntiAfk", "Anti AFK", "Stop the idle kick")

local wd = scrolls[6]
section(wd, "Visuals")
feature(wd, "EspPlayers", "ESP Players", "Name and distance")
feature(wd, "EspEggs", "ESP Eggs", "Free eggs and mecha eggs")
feature(wd, "FullBright", "FullBright", "No darkness or shadows")
section(wd, "Teleport")
buttonRow(wd, "My Pen", "Uses the game's Home button", function()
	press(find("TossHud/Idle/TopControls/Home"))
end)
for _, name in ipairs({"FreeEggs", "MechaEggs", "WishIsland", "WishIce",
	"OfflineClaimPad", "TrailStall", "UpgradeBoards", "LikeGoal"}) do
	buttonRow(wd, name, "Teleport to the nearest one", function()
		notify(goTo(name) and ("Teleported to " .. name) or (name .. " not found"))
	end)
end

local userScale = 1
local function updateFit()
	local vp = Camera.ViewportSize
	fit.Scale = math.clamp(math.min((vp.X - 110) / W, (vp.Y - 30) / H), 0.45, 1) * userScale
end

local toggle

local st = scrolls[7]
section(st, "Interface")
toggleRow(st, "Floating Button", "Show the mobile toggle button", true, function(v)
	if toggle then
		toggle.Visible = v
	end
end)
sliderRow(st, st, "UI Scale", 60, 120, 100, "%", function(v)
	userScale = v / 100
	updateFit()
end)
section(st, "Other")
buttonRow(st, "Keybind", "Press RightControl to toggle the UI", function()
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

local toggleIcon = logoWidget(toggle, 40)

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

local function unload()
	if not alive then return end
	alive = false
	table.clear(S)
	for _, c in ipairs(conns) do c:Disconnect() end
	setNoclip(false)
	restoreLight()
	gui:Destroy()
	env.NOIR_UNLOAD = nil
end
env.NOIR_UNLOAD = unload

buttonRow(st, "Unload UI", "Turn everything off and remove the menu", unload)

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

selectTab(1)
setOpen(true)