--[[
    Fisch - NOIR HUB (based on RVX Hub core.lua)
    Fisch FISCHFEST + Flexozy UI V2 (merged standalone)
]]

local Window = nil

local HttpService      = game:GetService("HttpService")
local RunService       = game:GetService("RunService")
local Players          = game:GetService("Players")
local Workspace        = game:GetService("Workspace")
local Lighting         = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local RS               = game:GetService("ReplicatedStorage")
local VIM              = game:GetService("VirtualInputManager")

local LP = Players.LocalPlayer
local PlayerGui = LP:WaitForChild("PlayerGui")
local EventsFolder = RS:WaitForChild("events")

local SellEverythingFunc = EventsFolder:WaitForChild("selleverything")
local SellSingleFunc     = EventsFolder:FindFirstChild("Sell")

local fishLib = nil
pcall(function()
    fishLib = require(RS.shared.modules.library.fish)
end)

-- ── STATE ──────────────────────────────────────────────────────────────────────
local State = {
    AutoFish       = false,
    AutoCast       = false,
    AutoShake      = false,
    AutoReel       = false,
    AutoEquipRod   = false,
    CastPower      = 100,

    AutoSell       = false,
    SellInterval   = 30,
    SellAllBypass  = false,
    SelectedRarities = { Trash = true, Common = true, Uncommon = true, Unusual = true },

    WalkSpeed      = 16,
    JumpPower      = 50,
    InfJump        = false,
    Noclip         = false,
    WalkOnWater    = false,
    Fullbright     = false,

    SelectedIsland = "Moosewood (ท่าตกปลา Pier)",

    CastDebounce   = false,
    SellDebounce   = false,
}

local conns = {}
local runToken = nil
local waterPlatform = nil

-- ── TELEPORT DATA ──────────────────────────────────────────────────────────────
local IslandData = {
    ["Moosewood (ท่าตกปลา Pier)"]        = { pos = Vector3.new(357.46, 133.68, 238.47), look = Vector3.new(-0.959, 0, -0.281) },
    ["Moosewood (หมู่บ้านเริ่มต้น)"]       = { pos = Vector3.new(495, 150, 230) },
    ["Roslit Bay (อ่าวรอสลิต)"]            = { pos = Vector3.new(-1480, 133, 715) },
    ["Sunstone Island (เกาะซันสโตน)"]      = { pos = Vector3.new(-935, 132, -1125) },
    ["Terrapin Island (เกาะเต่า)"]         = { pos = Vector3.new(-170, 145, 1930) },
    ["Snowcap Island (เกาะหิมะ)"]          = { pos = Vector3.new(2620, 145, 2370) },
    ["Mushgrove Swamp (บึงเห็ด)"]          = { pos = Vector3.new(2430, 135, -680) },
    ["Forsaken Shores (ชายหาดร้าง)"]       = { pos = Vector3.new(-2485, 135, 1560) },
    ["Ancient Isle (เกาะโบราณ)"]           = { pos = Vector3.new(5880, 155, 340) },
    ["Statue of Sovereignty (รูปปั้น)"]    = { pos = Vector3.new(28, 135, -840) },
    ["The Depths (ใต้บาดาล)"]              = { pos = Vector3.new(954, -710, 1218) },
    ["Vertigo (เกาะเวอร์ติโก)"]            = { pos = Vector3.new(-118, -488, 1019) },
    ["Desolate Deep (ห้วงลึก)"]            = { pos = Vector3.new(-1655, -235, -2845) },
    ["Fish Merchant (คนรับซื้อปลา)"]       = { pos = Vector3.new(465, 151, 235) },
    ["Enchant Room (ห้องมนตรา)"]           = { pos = Vector3.new(1316, -401, -44) },
}

local IslandNames = {}
for _, name in ipairs({
    "Moosewood (ท่าตกปลา Pier)", "Moosewood (หมู่บ้านเริ่มต้น)", "Roslit Bay (อ่าวรอสลิต)",
    "Sunstone Island (เกาะซันสโตน)", "Terrapin Island (เกาะเต่า)", "Snowcap Island (เกาะหิมะ)",
    "Mushgrove Swamp (บึงเห็ด)", "Forsaken Shores (ชายหาดร้าง)", "Ancient Isle (เกาะโบราณ)",
    "Statue of Sovereignty (รูปปั้น)", "The Depths (ใต้บาดาล)", "Vertigo (เกาะเวอร์ติโก)",
    "Desolate Deep (ห้วงลึก)",
}) do
    table.insert(IslandNames, name)
end

-- เกาะเพิ่มเติม (พิกัดจากคู่มือแมพบนเว็บ ปี 2026 และก่อนหน้า)
for _, e in ipairs({
    { "Atlantis (ใต้น้ำ)", Vector3.new(-4300,-580,1800) },
    { "Boreal Pines", Vector3.new(21400,135,4123) },
    { "Castaway Cliffs", Vector3.new(690,135,-1693) },
    { "Cursed Isle (เฉพาะช่วง)", Vector3.new(1860,135,1210) },
    { "Drylands (ทะเลทราย)", Vector3.new(-6200,180,-1500) },
    { "Everturn Forest", Vector3.new(2365,130,-2330) },
    { "Grand Reef", Vector3.new(-3530,130,550) },
    { "Lost Jungle", Vector3.new(-2680,154,-2078) },
    { "Mariana's Veil", Vector3.new(-1500,125,530) },
    { "Northern Expedition", Vector3.new(20000,133,5300) },
    { "Scoria Reach", Vector3.new(-4781,138,-1378) },
    { "The Deep (ใต้น้ำ)", Vector3.new(-194,130,-4669) },
    { "Tidefall", Vector3.new(3223,130,850) },
    { "Trade Plaza", Vector3.new(535,82,775) },
    { "Treasure Island", Vector3.new(8582,175,-17304) },
    { "Wrath of Olympus (ใต้น้ำ)", Vector3.new(-4265,-1117,1825) },
    { "The Arch", Vector3.new(1100,130,-1250) },
    { "Harvesters Spike", Vector3.new(-1260,135,1550) },
    { "Birch Cay", Vector3.new(1650,130,-2350) },
    { "Haddock Rock", Vector3.new(-500,125,-505) },
    { "Earmark Island", Vector3.new(1200,130,530) },
}) do
    IslandData[e[1]] = { pos = e[2] }
    table.insert(IslandNames, e[1])
end

local RarityList = { "Trash", "Common", "Uncommon", "Unusual", "Rare", "Legendary", "Mythical", "Exotic", "Secret" }

local function teleportTo(entry)
    pcall(function()
        local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if not hrp or not entry then return end
        if entry.look then
            hrp.CFrame = CFrame.new(entry.pos + Vector3.new(0, 1.5, 0), entry.pos + entry.look)
        else
            hrp.CFrame = CFrame.new(entry.pos + Vector3.new(0, 1.5, 0))
        end
    end)
end

-- ── ROD / FISH HELPERS ─────────────────────────────────────────────────────────
local function isRodTool(tool)
    if not tool or not tool:IsA("Tool") then return false end
    if tool:FindFirstChild("values") and tool.values:FindFirstChild("casted") then return true end
    return string.find(string.lower(tool.Name), "rod") ~= nil
end

local function getRod()
    if LP.Character then
        for _, v in ipairs(LP.Character:GetChildren()) do
            if isRodTool(v) then return v end
        end
    end
    for _, v in ipairs(LP.Backpack:GetChildren()) do
        if isRodTool(v) then return v end
    end
    return nil
end

local function getFishRarity(tool)
    if fishLib and fishLib[tool.Name] and fishLib[tool.Name].Rarity then
        return fishLib[tool.Name].Rarity
    end
    local attr = tool:GetAttribute("Rarity")
    if attr then return tostring(attr) end
    local val = tool:FindFirstChild("Rarity")
    if val and val:IsA("StringValue") then return val.Value end
    return nil
end

local function isRarityAllowed(rarity)
    if not rarity then return false end
    if State.SellAllBypass then return true end
    local sel = State.SelectedRarities
    if type(sel) ~= "table" then return false end
    if sel[rarity] == true then return true end
    for _, v in pairs(sel) do
        if v == rarity then return true end
    end
    return false
end

-- ── SELL ───────────────────────────────────────────────────────────────────────
local function executeSell()
    if State.SellDebounce then return end
    State.SellDebounce = true

    pcall(function()
        if State.SellAllBypass then
            pcall(function() SellEverythingFunc:InvokeServer() end)
            return
        end

        local char = LP.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hum then return end

        local held = char:FindFirstChildOfClass("Tool")
        local items = {}

        local function collect(container)
            if not container then return end
            for _, t in ipairs(container:GetChildren()) do
                if t:IsA("Tool") and not isRodTool(t) and isRarityAllowed(getFishRarity(t)) then
                    table.insert(items, t)
                end
            end
        end
        collect(LP.Backpack)
        collect(char)

        if #items == 0 then return end

        for _, fish in ipairs(items) do
            if fish.Parent then
                pcall(function()
                    hum:EquipTool(fish)
                    task.wait(0.12)
                    if SellSingleFunc then SellSingleFunc:InvokeServer() end
                    task.wait(0.08)
                end)
            end
        end

        if State.AutoEquipRod then
            local target = (held and held.Parent) and held or getRod()
            if target then pcall(function() hum:EquipTool(target) end) end
        end
    end)

    State.SellDebounce = false
end

-- ── REEL CONTROLLER HOOK (ล็อกแถบอัตโนมัติ) ─────────────────────────────────────
pcall(function()
    local rc = require(RS.client.legacyControllers:FindFirstChild("ReelController"))
    if rc and not rc._HookedRVX then
        rc._HookedRVX = true

        local oldIsInBar = rc.IsInBar
        rc.IsInBar = function(self, ...)
            if State.AutoReel then return true end
            return oldIsInBar(self, ...)
        end

        local oldUpdate = rc.Update
        rc.Update = function(self, dt)
            if State.AutoReel then self.barPosition = self.fishPosition end
            local res = oldUpdate(self, dt)
            if State.AutoReel then self.barPosition = self.fishPosition end
            return res
        end
    end
end)

-- ── SHAKE / REEL / CAST ────────────────────────────────────────────────────────
local function handleShake()
    local shakeUI = PlayerGui:FindFirstChild("shakeui")
    local safezone = shakeUI and shakeUI:FindFirstChild("safezone")
    if not safezone then return end

    for _, btn in ipairs(safezone:GetChildren()) do
        if (btn:IsA("ImageButton") or btn:IsA("TextButton")) and btn.Visible then
            pcall(function()
                if firesignal then
                    firesignal(btn.Activated)
                    firesignal(btn.MouseButton1Click)
                end
            end)
        end
    end
end

local function handleReel()
    local reelUI = PlayerGui:FindFirstChild("reel")
    if not reelUI then return end

    pcall(function()
        local rc = require(RS.client.legacyControllers:FindFirstChild("ReelController"))
        if rc and rc.ActiveReel and rc.ActiveReel.fishPosition then
            rc.ActiveReel.barPosition = rc.ActiveReel.fishPosition
        end
    end)

    local bar = reelUI:FindFirstChild("bar")
    local fish = bar and bar:FindFirstChild("fish")
    local playerbar = bar and bar:FindFirstChild("playerbar")
    if fish and playerbar then
        playerbar.Position = UDim2.fromScale(fish.Position.X.Scale, playerbar.Position.Y.Scale)
    end
end

local function handleCast()
    if State.CastDebounce then return end
    if PlayerGui:FindFirstChild("shakeui") or PlayerGui:FindFirstChild("reel") then return end

    local rod = getRod()
    if not rod then return end

    if rod.Parent == LP.Backpack and State.AutoEquipRod and LP.Character then
        local hum = LP.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum:EquipTool(rod) end
        task.wait(0.5)
    end

    if rod.Parent ~= LP.Character then return end
    if rod:FindFirstChild("bobber") then return end
    if rod:FindFirstChild("values") and rod.values:FindFirstChild("casted") and rod.values.casted.Value == true then return end

    State.CastDebounce = true
    task.spawn(function()
        local done = false
        pcall(function()
            local gui = PlayerGui:FindFirstChild("FishButtonMobile")
            local btn = gui and gui:FindFirstChild("Frame") and gui.Frame:FindFirstChild("button")
            if btn and getconnections then
                local began = getconnections(btn.InputBegan)
                local ended = getconnections(btn.InputEnded)
                local mock = { UserInputType = Enum.UserInputType.MouseButton1, KeyCode = Enum.KeyCode.Unknown }
                if began[1] and began[1].Function then
                    task.spawn(began[1].Function, mock)
                    task.wait(math.clamp((State.CastPower / 100) * 0.55, 0.25, 0.6))
                    if ended[1] and ended[1].Function then
                        task.spawn(ended[1].Function, mock)
                    end
                    done = true
                end
            end
        end)

        if not done then
            pcall(function()
                if mouse1press and mouse1release then
                    mouse1press()
                    task.wait(0.4)
                    mouse1release()
                elseif VIM then
                    VIM:SendMouseButtonEvent(150, 500, 0, true, game, 0)
                    task.wait(0.4)
                    VIM:SendMouseButtonEvent(150, 500, 0, false, game, 0)
                end
            end)
        end

        task.wait(2.2)
        State.CastDebounce = false
    end)
end

-- ── MOVEMENT / WATER / VISUALS ─────────────────────────────────────────────────
local function applyBoostFPS()
    pcall(function()
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Beam") then
                v.Enabled = false
            end
        end
    end)
end

local function destroyWaterPlatform()
    if waterPlatform then
        pcall(function() waterPlatform:Destroy() end)
        waterPlatform = nil
    end
end

-- ── LOOPS ──────────────────────────────────────────────────────────────────────
local function startLoops(token)
    local function alive() return runToken == token end

    table.insert(conns, RunService.Stepped:Connect(function()
        if not alive() then return end
        local char = LP.Character
        if not char then return end

        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            if State.WalkSpeed ~= 16 then hum.WalkSpeed = State.WalkSpeed end
            if State.JumpPower ~= 50 then hum.JumpPower = State.JumpPower end
        end

        if State.Noclip then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") and part.CanCollide then part.CanCollide = false end
            end
        end

        if State.WalkOnWater then
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if hrp then
                if not waterPlatform then
                    waterPlatform = Instance.new("Part")
                    waterPlatform.Name = "RVX_WaterWalk"
                    waterPlatform.Size = Vector3.new(24, 1.2, 24)
                    waterPlatform.Anchored = true
                    waterPlatform.CanCollide = true
                    waterPlatform.Transparency = 1
                    waterPlatform.Parent = Workspace
                end
                local p = hrp.Position
                if p.Y > 120 then
                    waterPlatform.CFrame = CFrame.new(p.X, 127.2 - 0.6, p.Z)
                else
                    waterPlatform.CFrame = CFrame.new(p.X, -9999, p.Z)
                end
            end
        else
            destroyWaterPlatform()
        end
    end))

    table.insert(conns, UserInputService.JumpRequest:Connect(function()
        if not alive() or not State.InfJump or not LP.Character then return end
        local hum = LP.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end))

    table.insert(conns, RunService.RenderStepped:Connect(function()
        if not alive() or not State.Fullbright then return end
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.FogEnd = 100000
        Lighting.GlobalShadows = false
        Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
    end))

    task.spawn(function()
        while alive() do
            if State.AutoFish or State.AutoShake then handleShake() end
            if State.AutoFish or State.AutoReel then handleReel() end
            if State.AutoFish or State.AutoCast then handleCast() end
            task.wait(0.06)
        end
    end)

    task.spawn(function()
        while alive() do
            if State.AutoSell then executeSell() end
            task.wait(State.SellInterval)
        end
    end)
end

-- ── SAVED SPOTS (บันทึกตำแหน่งที่ยืน) ─────────────────────────────────────────
local SPOT_FILE = "RVXHUB_FISCH_SPOTS.json"
local spots = {}
local selectedSpot = nil
local spotDropdown = nil
local spotNameValue = ""

local function notify(text)
    pcall(function()
        if Window then
            Window:Notify({ Title = "Fisch", Content = tostring(text), Duration = 3, Force = true })
        end
    end)
end

local function loadSpots()
    pcall(function()
        if isfile and readfile and isfile(SPOT_FILE) then
            local data = HttpService:JSONDecode(readfile(SPOT_FILE))
            if type(data) == "table" then spots = data end
        end
    end)
end

local function saveSpots()
    pcall(function()
        if writefile then
            writefile(SPOT_FILE, HttpService:JSONEncode(spots))
        end
    end)
end

local function spotNames()
    local names = {}
    for _, s in ipairs(spots) do table.insert(names, s.name) end
    return names
end

local function findSpot(name)
    for i, s in ipairs(spots) do
        if s.name == name then return s, i end
    end
    return nil, nil
end

local function refreshSpotDropdown(selectName)
    if not spotDropdown then return end
    pcall(function() spotDropdown.Refresh(spotNames(), true) end)
    if selectName then
        pcall(function() spotDropdown.Set(selectName, true) end)
    end
end

-- ชื่อซ้ำ = อัปเดตตำแหน่งของจุดเดิม
local function saveCurrentSpot()
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then
        return false, "ยังไม่มีตัวละคร"
    end

    local name = spotNameValue
    if name == "" then
        name = "จุดที่ " .. (#spots + 1)
    end

    local p = hrp.Position
    local entry = { name = name, x = p.X, y = p.Y, z = p.Z }
    local _, idx = findSpot(name)
    if idx then
        spots[idx] = entry
    else
        table.insert(spots, entry)
    end

    selectedSpot = name
    saveSpots()
    refreshSpotDropdown(name)
    return true, name
end

local function teleportToSpot(name)
    local s = findSpot(name)
    if not s then return false, "ไม่พบจุดนี้" end
    teleportTo({ pos = Vector3.new(s.x, s.y, s.z) })
    return true, name
end

local function deleteSpot(name)
    local _, idx = findSpot(name)
    if not idx then return false, "ไม่พบจุดนี้" end
    table.remove(spots, idx)
    if selectedSpot == name then selectedSpot = nil end
    saveSpots()
    refreshSpotDropdown(nil)
    return true, name
end


-- ============================================================
-- Fisch controls built with Flexozy UI (replacement for old UI)
-- ============================================================
local Flexozy

local extra = { freeze = false, esp = false, fov = 70, fly = false, flySpeed = 60, gravity = nil, zoom = nil, breathe = false, lava = false, lavaParts = {} }

local function clearEsp()
    for _, p in ipairs(Players:GetPlayers()) do
        local hl = p.Character and p.Character:FindFirstChild("NOIR_ESP")
        if hl then hl:Destroy() end
    end
end

local function restoreLava()
    for part in pairs(extra.lavaParts) do
        if part.Parent then part.CanTouch = true end
    end
    table.clear(extra.lavaParts)
end

local function buildFischUI(W)
    loadSpots()

    local FarmTab = W:Tab({ Title = "ฟาร์มหลัก", Icon = Flexozy.Icons.Zap, Subtitle = "ตกปลาและขายปลาอัตโนมัติ" })
    local Farm = FarmTab:Group("ตกปลาอัตโนมัติ")
    Farm:Toggle({
        Title = "ตกปลาอัตโนมัติ (Auto Fish)",
        Desc = "หยิบคันเบ็ด เหวี่ยง เขย่า และดึงปลาอัตโนมัติ",
        Default = false, Flag = "FISCH_AUTO_FISH",
        Callback = function(v)
            State.AutoFish = v
            State.AutoEquipRod, State.AutoCast, State.AutoShake, State.AutoReel = v, v, v, v
        end,
    })
    Farm:Slider({ Title = "พลังการเหวี่ยงเบ็ด", Min = 20, Max = 100, Step = 1, Default = 100, Suffix = "%", Percent = false, Flag = "FISCH_CAST_POWER", Callback = function(v) State.CastPower = tonumber(v) or 100 end })

    local More = FarmTab:Group("ตกปลาเพิ่มเติม")
    local spot, bites, started = nil, 0, os.clock()
    local reelSince, handled, lastBite = nil, nil, os.clock()
    More:Toggle({ Title = "ดึงปลาทันที", Desc = "ปลากินเบ็ดแล้วดึงขึ้นเลย ไม่ต้องรอแถบ", Default = false, Callback = function(v) extra.instant = v end })
    More:Toggle({ Title = "แก้เบ็ดค้าง", Desc = "ไม่มีปลากินเกิน 45 วิ จะเก็บเบ็ดแล้วเริ่มใหม่", Default = false, Callback = function(v)
        extra.unstuck = v
        lastBite = os.clock()
    end })
    More:Toggle({ Title = "ล็อกจุดตกปลา", Desc = "จำจุดตอนเปิด หลุดไปไกลจะพากลับ", Default = false, Callback = function(v)
        local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        spot = v and hrp and hrp.CFrame or nil
        if v and not spot then notify("ยังไม่พบตัวละคร ปิดแล้วเปิดใหม่") end
    end })
    More:Button({ Title = "ดูสถิติรอบนี้", Callback = function()
        notify(string.format("ปลากินเบ็ด %d ครั้ง ใน %d นาที", bites, math.floor((os.clock() - started) / 60)))
    end })

    table.insert(conns, RunService.Heartbeat:Connect(function()
        local char = LP.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if spot and hrp and (hrp.Position - spot.Position).Magnitude > 8 then hrp.CFrame = spot end

        if extra.instant then handleShake() end

        local reeling = PlayerGui:FindFirstChild("reel") ~= nil
        if reeling then
            lastBite = os.clock()
            if not reelSince then
                reelSince, handled = os.clock(), nil
                bites = bites + 1
            end
            -- สั่งทันทีที่แถบโผล่ และลองซ้ำถ้าเกมยังไม่พร้อม
            if extra.instant and os.clock() >= (handled or 0) then
                handled = os.clock() + 0.15
                local ended = pcall(function()
                    local rc = require(RS.client.legacyControllers:FindFirstChild("ReelController"))
                    rc.ActiveReel:EndMinigame(true)
                end)
                if not ended then
                    local events = RS:FindFirstChild("events")
                    local remote = events and (events:FindFirstChild("reelfinished") or events:FindFirstChild("reelfinished "))
                    if remote then remote:FireServer(100, false) else notify("ข้ามมินิเกมไม่ได้ในเกมเวอร์ชันนี้") end
                end
            end
        else
            reelSince = nil
        end

        if extra.unstuck and State.AutoFish and os.clock() - lastBite > 45 then
            lastBite = os.clock()
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum then hum:UnequipTools() end
        end
    end))

    local Sell = FarmTab:Group("ขายปลาอัตโนมัติ")
    Sell:Toggle({ Title = "ขายปลาอัตโนมัติตามเวลา (Auto Sell)", Desc = "ขายปลาตามระดับที่เลือกทุกช่วงเวลาที่ตั้งไว้", Default = false, Flag = "FISCH_AUTO_SELL", Callback = function(v) State.AutoSell = v end })
    Sell:Toggle({ Title = "ขายปลาทั้งหมดไม่สนระดับ", Default = false, Flag = "FISCH_SELL_ALL", Callback = function(v) State.SellAllBypass = v end })
    Sell:Dropdown({ Title = "ระดับปลาที่ต้องการขาย", Options = RarityList, Multi = true, Default = { "Trash", "Common", "Uncommon", "Unusual" }, Flag = "FISCH_RARITIES", Callback = function(v)
        local set = {}
        if type(v) == "table" then for _, name in ipairs(v) do set[name] = true end end
        State.SelectedRarities = set
    end })
    Sell:Slider({ Title = "ความถี่ในการขาย", Min = 10, Max = 300, Step = 1, Default = 30, Suffix = "วินาที", Percent = false, Flag = "FISCH_SELL_INTERVAL", Callback = function(v) State.SellInterval = tonumber(v) or 30 end })
    Sell:Button({ Title = "ขายปลาตามเงื่อนไขทันที", Callback = function() executeSell() end })

    local TpTab = W:Tab({ Title = "เทเลพอร์ตเกาะ", Icon = Flexozy.Icons.Teleport, Subtitle = "เดินทางไปยังเกาะและจุดที่บันทึกไว้" })
    local Islands = TpTab:Group("เกาะต่างๆ")
    Islands:Dropdown({ Title = "เลือกเกาะปลายทาง", Options = IslandNames, Default = State.SelectedIsland, Flag = "FISCH_ISLAND", Callback = function(v) if type(v) == "string" then State.SelectedIsland = v end end })
    Islands:Button({ Title = "วาร์ปไปยังเกาะที่เลือก", Callback = function() teleportTo(IslandData[State.SelectedIsland]) end })
    local Destinations = TpTab:Group("จุดสำคัญ")
    Destinations:Button({ Title = "วาร์ปไปหาคนรับซื้อปลา", Callback = function() teleportTo(IslandData["Fish Merchant (คนรับซื้อปลา)"]) end })
    Destinations:Button({ Title = "วาร์ปไปห้องมนตรา", Callback = function() teleportTo(IslandData["Enchant Room (ห้องมนตรา)"]) end })
    local Saved = TpTab:Group("จุดที่บันทึกไว้ (Saved Spots)")
    Saved:Input({ Title = "ชื่อจุดที่จะบันทึก", Desc = "เว้นว่างได้ ระบบจะตั้งชื่อให้เอง", Placeholder = "เช่น ท่าตกประจำ", Default = "", Callback = function(v) spotNameValue = tostring(v or "") end })
    Saved:Button({ Title = "บันทึกตำแหน่งปัจจุบัน", Callback = function()
        local ok, result = saveCurrentSpot()
        notify(ok and ("บันทึกแล้ว: " .. result) or result)
    end })
    spotDropdown = Saved:Dropdown({ Title = "เลือกจุดที่บันทึก", Options = spotNames(), Callback = function(v) if type(v) == "string" then selectedSpot = v end end })
    Saved:Button({ Title = "วาร์ปไปจุดที่เลือก", Callback = function()
        if not selectedSpot then return notify("ยังไม่ได้เลือกจุด") end
        local ok, result = teleportToSpot(selectedSpot)
        if not ok then notify(result) end
    end })
    Saved:Button({ Title = "ลบจุดที่เลือก", Callback = function()
        if not selectedSpot then return notify("ยังไม่ได้เลือกจุด") end
        local ok, result = deleteSpot(selectedSpot)
        notify(ok and ("ลบแล้ว: " .. result) or result)
    end })

    local PlayerTab = W:Tab({ Title = "ผู้เล่น & ความเร็ว", Icon = Flexozy.Icons.Sword, Subtitle = "ปรับการเคลื่อนที่และการแสดงผล" })
    local Movement = PlayerTab:Group("การเคลื่อนที่")
    Movement:Slider({ Title = "ความเร็วเดิน (WalkSpeed)", Min = 16, Max = 120, Step = 1, Default = 16, Percent = false, Flag = "FISCH_WALKSPEED", Callback = function(v) State.WalkSpeed = tonumber(v) or 16 end })
    Movement:Slider({ Title = "พลังการกระโดด (JumpPower)", Min = 50, Max = 200, Step = 1, Default = 50, Percent = false, Flag = "FISCH_JUMPPOWER", Callback = function(v) State.JumpPower = tonumber(v) or 50 end })
    Movement:Toggle({ Title = "กระโดดไม่จำกัด (Infinite Jump)", Default = false, Flag = "FISCH_INFJUMP", Callback = function(v) State.InfJump = v end })
    Movement:Toggle({ Title = "เดินทะลุกำแพง (Noclip)", Default = false, Flag = "FISCH_NOCLIP", Callback = function(v) State.Noclip = v end })
    Movement:Toggle({ Title = "เดินบนผิวน้ำ (Walk on Water)", Desc = "สร้างแท่นล่องหนบนผิวน้ำ", Default = false, Flag = "FISCH_WATERWALK", Callback = function(v) State.WalkOnWater = v end })
    local Visual = PlayerTab:Group("การแสดงผล")
    Visual:Toggle({ Title = "สว่างชัดทั้งแมพ (Fullbright)", Default = false, Flag = "FISCH_FULLBRIGHT", Callback = function(v) State.Fullbright = v end })
    Visual:Button({ Title = "ลดเงาและเอฟเฟกต์ (Boost FPS)", Desc = "ปิดเงา อนุภาค และหมอก เพื่อเพิ่มเฟรมเรต", Callback = function() applyBoostFPS() end })

    -- ── แท็บอื่นๆ ──
    local MiscTab = W:Tab({ Title = "อื่นๆ", Icon = Flexozy.Icons.Zap, Subtitle = "ฟังก์ชันเสริม" })
    local Extra = MiscTab:Group("ตัวละครและกล้อง")
    Extra:Toggle({ Title = "ยืนนิ่งกับที่ (Freeze)", Desc = "กันตัวไหลหรือโดนชนตอนตกปลา", Default = false, Callback = function(v)
        extra.freeze = v
        local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if hrp and not v then hrp.Anchored = false end
    end })
    Extra:Slider({ Title = "มุมมองกล้อง (FOV)", Min = 70, Max = 120, Step = 1, Default = 70, Percent = false, Flag = "NOIR_FOV", Callback = function(v)
        extra.fov = tonumber(v) or 70
        if Workspace.CurrentCamera then Workspace.CurrentCamera.FieldOfView = extra.fov end
    end })
    Extra:Toggle({ Title = "มองเห็นผู้เล่น (ESP)", Default = false, Flag = "NOIR_ESP", Callback = function(v)
        extra.esp = v
        if not v then clearEsp() end
    end })

    local function otherNames()
        local t = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP then table.insert(t, p.Name) end
        end
        return t
    end
    local Friends = MiscTab:Group("ผู้เล่นและเซิร์ฟเวอร์")
    local target = nil
    local list = Friends:Dropdown({ Title = "เลือกผู้เล่น", Options = otherNames(), Callback = function(v) if type(v) == "string" then target = v end end })
    Friends:Button({ Title = "รีเฟรชรายชื่อ", Callback = function() list.Refresh(otherNames(), true) end })
    Friends:Button({ Title = "วาร์ปไปหาผู้เล่น", Callback = function()
        local p = target and Players:FindFirstChild(target)
        local there = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        if not there then return notify("ไม่พบตัวละครของผู้เล่นนี้") end
        teleportTo({ pos = there.Position })
    end })
    Friends:Button({ Title = "เข้าเกมใหม่ (Rejoin)", Callback = function()
        game:GetService("TeleportService"):Teleport(game.PlaceId, LP)
    end })

    local Char = MiscTab:Group("ตัวละครเพิ่มเติม")
    Char:Toggle({ Title = "บิน (Fly)", Desc = "เดินไปทางที่มอง เงยกล้องเพื่อขึ้น ก้มเพื่อลง", Default = false, Callback = function(v)
        extra.fly = v
    end })
    Char:Slider({ Title = "ความเร็วบิน", Min = 20, Max = 200, Step = 5, Default = 60, Percent = false, Flag = "NOIR_FLYSPEED", Callback = function(v) extra.flySpeed = tonumber(v) or 60 end })
    Char:Toggle({ Title = "แรงโน้มถ่วงต่ำ", Default = false, Callback = function(v)
        if v and not extra.gravity then
            extra.gravity = Workspace.Gravity
            Workspace.Gravity = 60
        elseif not v and extra.gravity then
            Workspace.Gravity = extra.gravity
            extra.gravity = nil
        end
    end })
    Char:Toggle({ Title = "ซูมกล้องได้ไกล", Default = false, Callback = function(v)
        if v and not extra.zoom then
            extra.zoom = LP.CameraMaxZoomDistance
            LP.CameraMaxZoomDistance = 1000
        elseif not v and extra.zoom then
            LP.CameraMaxZoomDistance = extra.zoom
            extra.zoom = nil
        end
    end })
    Char:Button({ Title = "รีเซ็ตตัวละคร", Desc = "ใช้ตอนตัวติดหรือค้าง", Callback = function()
        local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.Health = 0 end
    end })

    table.insert(conns, RunService.Heartbeat:Connect(function()
        if not extra.fly then return end
        local char, cam = LP.Character, Workspace.CurrentCamera
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not (hrp and hum and cam) then return end
        local move = hum.MoveDirection
        local flat = cam.CFrame.LookVector * Vector3.new(1, 0, 1)
        local climb = 0
        if flat.Magnitude > 0.01 then climb = cam.CFrame.LookVector.Y * move:Dot(flat.Unit) end
        hrp.AssemblyLinearVelocity = (move + Vector3.new(0, climb, 0)) * extra.flySpeed
    end))

    local Safe = MiscTab:Group("เอาชีวิตรอด")
    local disabled, hazardScripts = {}, { "oxygen", "gas", "temperature" }
    local function scanSafe()
        if not (extra.breathe and LP.Character) then return end
        for _, d in ipairs(LP.Character:GetDescendants()) do
            if d:IsA("LocalScript") and not d.Disabled then
                local name = d.Name:lower()
                for _, key in ipairs(hazardScripts) do
                    if name:find(key, 1, true) then
                        d.Disabled = true
                        disabled[d] = true
                        break
                    end
                end
            end
        end
    end
    Safe:Toggle({ Title = "หายใจใต้น้ำ / กันแก๊ส-อุณหภูมิ", Default = false, Callback = function(v)
        extra.breathe = v
        if v then
            scanSafe()
        else
            for d in pairs(disabled) do if d.Parent then d.Disabled = false end end
            table.clear(disabled)
        end
    end })

    local function setLava(part)
        local name = part.Name:lower()
        if part:IsA("BasePart") and part.CanTouch and (name:find("lava") or name:find("magma")) then
            part.CanTouch = false
            extra.lavaParts[part] = true
        end
    end
    Safe:Toggle({ Title = "กันลาวา", Default = false, Callback = function(v)
        extra.lava = v
        if v then
            for _, d in ipairs(Workspace:GetDescendants()) do setLava(d) end
        else
            restoreLava()
        end
    end })
    table.insert(conns, Workspace.DescendantAdded:Connect(function(d)
        if extra.lava then setLava(d) end
    end))
    local nextSafe = 0
    table.insert(conns, RunService.Heartbeat:Connect(function()
        if os.clock() < nextSafe then return end
        nextSafe = os.clock() + 1
        scanSafe()
    end))

    local ShopTab = W:Tab({ Title = "Shop", Icon = Flexozy.Icons.Zap, Subtitle = "ซื้อเหยื่อและเบ็ด" })
    local Shop = ShopTab:Group("ร้านค้า")
    local goods = {
        ["Bait Crate"] = "fish", ["Quality Bait Crate"] = "fish",
        ["Plastic Rod"] = "Rod", ["Carbon Rod"] = "Rod", ["Fast Rod"] = "Rod",
        ["Lucky Rod"] = "Rod", ["Long Rod"] = "Rod", ["Magnet Rod"] = "Rod",
    }
    local names = {}
    for name in pairs(goods) do table.insert(names, name) end
    table.sort(names)
    local item, amount = nil, 1
    Shop:Dropdown({ Title = "เลือกสินค้า", Options = names, Callback = function(v) if goods[v] then item = v end end })
    Shop:Slider({ Title = "จำนวน (ใช้กับลังเหยื่อ)", Min = 1, Max = 50, Step = 1, Default = 1, Percent = false, Callback = function(v) amount = tonumber(v) or 1 end })
    Shop:Button({ Title = "ซื้อ", Desc = "ใช้เงินจริงในเกม", Callback = function()
        if not item then return notify("เลือกสินค้าก่อน") end
        local events = game:GetService("ReplicatedStorage"):FindFirstChild("events")
        local remote = events and events:FindFirstChild("purchase")
        if not remote then return notify("ไม่พบระบบซื้อ เกมอาจอัปเดตแล้ว") end
        remote:FireServer(item, goods[item], nil, goods[item] == "Rod" and 1 or amount)
        notify("ส่งคำสั่งซื้อ " .. item .. " แล้ว เช็กกระเป๋าอีกที")
    end })

    local nextEsp = 0
    table.insert(conns, RunService.Heartbeat:Connect(function()
        local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if extra.freeze and hrp then hrp.Anchored = true end
        if extra.fov ~= 70 and Workspace.CurrentCamera then Workspace.CurrentCamera.FieldOfView = extra.fov end
        if not extra.esp or os.clock() < nextEsp then return end
        nextEsp = os.clock() + 1
        for _, p in ipairs(Players:GetPlayers()) do
            local char = p ~= LP and p.Character
            if char and not char:FindFirstChild("NOIR_ESP") then
                local hl = Instance.new("Highlight")
                hl.Name = "NOIR_ESP"
                hl.FillTransparency = 0.7
                hl.OutlineColor = Color3.new(1, 1, 1)
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.Parent = char
            end
        end
    end))
end

Flexozy = (function()
local TweenService = game:GetService("TweenService")
local UIS          = game:GetService("UserInputService")
local RunService   = game:GetService("RunService")
local Players      = game:GetService("Players")
local CoreGui      = game:GetService("CoreGui")
local Stats        = game:GetService("Stats")
local Market       = game:GetService("MarketplaceService")
local HttpService  = game:GetService("HttpService")
local SoundService = game:GetService("SoundService")
local Debris       = game:GetService("Debris")
local LP           = Players.LocalPlayer
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
local function C(r, g, b) return Color3.fromRGB(r, g, b) end

local Flexozy = {
    Version = "3.5.0",
    Icons = {
        Grid     = "rbxassetid://10709752035",
        Sword    = "rbxassetid://10709818534",
        Skull    = "rbxassetid://10734962068",
        Zap      = "rbxassetid://10709791882",
        Server   = "rbxassetid://10734963400",
        Eye      = "rbxassetid://10747375132",
        Settings = "rbxassetid://10734950309",
        Refresh  = "rbxassetid://10734933222",
        Teleport = "rbxassetid://10723404337",
    },
    Accents = {
        Silver = C(236, 236, 240),
        Violet = C(139, 92, 246),
        Blue   = C(59, 130, 246),
        Cyan   = C(6, 182, 212),
        Green  = C(34, 197, 94),
        Yellow = C(234, 179, 8),
        Orange = C(249, 115, 22),
        Red    = C(239, 68, 68),
        Pink   = C(236, 72, 153),
    },
    AccentNames = { "Silver", "Violet", "Blue", "Cyan", "Green", "Yellow", "Orange", "Red", "Pink" },
}
local T = {
    Window = C(16, 16, 19),
    Panel  = C(20, 20, 24),
    Card   = C(25, 25, 29),
    Card2  = C(37, 37, 42),
    Stroke = C(68, 68, 76),
    Text   = C(250, 250, 252),
    Dim    = C(192, 192, 200),
    Muted  = C(152, 152, 160),
    Accent = Flexozy.Accents.Silver,
    Danger = C(239, 68, 68),
    Warn   = C(245, 158, 11),
    Ok     = C(34, 197, 94),
}

-- ============================================================
-- Sounds (same click + notify sound as the key system)
-- ============================================================
local CLICK_URL = "https://gitlab.com/PrismSoftworks/novoline/-/raw/main/assets/click.mp3"
local CLICK_FILE = "Flexozy/flexozy_click.mp3"
local CLICK_FALLBACK = "rbxassetid://6895079853"
local clickId, clickSound, clickLoading

local function loadClick()
    if clickId then return end
    if clickLoading then
        local n = 0
        while clickLoading and n < 80 do
            n += 1
            task.wait(0.05)
        end
        return
    end
    clickLoading = true
    pcall(function()
        if type(getcustomasset) == "function" then
            local ok, out = pcall(getcustomasset, CLICK_URL)
            if ok and type(out) == "string" and out ~= "" then clickId = out end
        end
    end)
    if not clickId then
        pcall(function()
            if isfolder and not isfolder("Flexozy") and makefolder then makefolder("Flexozy") end
            if not (isfile and isfile(CLICK_FILE)) then
                local body = game:HttpGet(CLICK_URL)
                if body and #body > 64 then writefile(CLICK_FILE, body) end
            end
            if isfile and isfile(CLICK_FILE) and getcustomasset then
                local ok, out = pcall(getcustomasset, CLICK_FILE)
                if ok and type(out) == "string" and out ~= "" then clickId = out end
            end
        end)
    end
    clickLoading = false
end
task.spawn(loadClick)

local function playClick()
    if not (clickSound and clickSound.Parent) then
        clickSound = Instance.new("Sound")
        clickSound.Name = "FlexozyClick"
        clickSound.Volume = 0.65
        pcall(function() clickSound.Parent = SoundService end)
    end
    clickSound.SoundId = clickId or CLICK_FALLBACK
    clickSound.TimePosition = 0
    pcall(function() clickSound:Play() end)
    if not clickId and not clickLoading then task.spawn(loadClick) end
end

local function playNotify(vol)
    local snd = Instance.new("Sound")
    snd.Name = "FlexozyNotify"
    snd.SoundId = "rbxassetid://255881176"
    snd.Volume = vol or 0.5
    snd.RollOffMaxDistance = 0
    pcall(function() snd.Parent = SoundService end)
    pcall(function() snd:Play() end)
    Debris:AddItem(snd, 4)
end
Flexozy.PlayClick = playClick
Flexozy.PlayNotify = playNotify

-- ============================================================
-- Helpers
-- ============================================================
local function IsLight(c) return (c.R * 0.299 + c.G * 0.587 + c.B * 0.114) > 0.62 end
local function Ink(c) return IsLight(c) and C(14, 14, 16) or WHITE end

local function New(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    o.Parent = parent
    return o
end
local function Round(o, r)
    return New("UICorner", { CornerRadius = UDim.new(0, r) }, o)
end
-- soft glass rim: normal strokes get a top-lit fade
local function Stroke(o, col, th, tr)
    col = col or T.Stroke
    local s = New("UIStroke", {
        Color = col, Thickness = th or 1, Transparency = tr or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, o)
    if col == T.Stroke then
        New("UIGradient", {
            Rotation = 90,
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0),
                NumberSequenceKeypoint.new(0.5, 0.55),
                NumberSequenceKeypoint.new(1, 0.15),
            }),
        }, s)
    end
    return s
end
-- white glass rim (same look as the key system)
local function Rim(obj, keys)
    local s = New("UIStroke", { Color = WHITE, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, obj)
    pcall(function() s.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
    local seq = {}
    for _, k in ipairs(keys or { { 0, 0.8 }, { 0.5, 0.92 }, { 1, 0.76 } }) do
        seq[#seq + 1] = NumberSequenceKeypoint.new(k[1], k[2])
    end
    New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(seq) }, s)
    return s
end
local function Label(parent, props)
    local d = {
        BackgroundTransparency = 1, BorderSizePixel = 0,
        Font = Enum.Font.GothamMedium, TextSize = 12.5, TextColor3 = T.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }
    for k, v in pairs(props) do d[k] = v end
    return New("TextLabel", d, parent)
end
local function Tween(o, t, props, style, dir)
    local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quart, dir or Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end
local function Hex(c)
    return string.format("#%02x%02x%02x", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end
local function Opts(names, ...)
    local first = ...
    if type(first) == "table" then return first end
    local pack = table.pack(...)
    local o = {}
    for i, n in ipairs(names) do o[n] = pack[i] end
    return o
end
local function Press(obj, depth)
    local s = obj:FindFirstChildOfClass("UIScale") or New("UIScale", {}, obj)
    Tween(s, 0.07, { Scale = depth or 0.96 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    task.delay(0.07, function()
        if s.Parent then Tween(s, 0.3, { Scale = 1 }, Enum.EasingStyle.Back) end
    end)
end
local function Interact(btn, noRipple)
    btn.InputBegan:Connect(function(i)
        if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
        playClick()
        Press(btn)
        if noRipple then return end
        btn.ClipsDescendants = true
        local ab, sz = btn.AbsolutePosition, btn.AbsoluteSize
        local rx = math.clamp((i.Position.X - ab.X) / math.max(sz.X, 1), 0, 1)
        local ry = math.clamp((i.Position.Y - ab.Y) / math.max(sz.Y, 1), 0, 1)
        local r = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(rx, ry), Size = UDim2.fromScale(0, 0),
            BackgroundColor3 = WHITE, BackgroundTransparency = 0.9, BorderSizePixel = 0, ZIndex = btn.ZIndex + 5,
        }, btn)
        Round(r, 999)
        New("UIAspectRatioConstraint", { AspectRatio = 1, DominantAxis = Enum.DominantAxis.Width }, r)
        local tw = Tween(r, 0.55, { Size = UDim2.fromScale(2.2, 2.2), BackgroundTransparency = 1 })
        tw.Completed:Connect(function() r:Destroy() end)
    end)
end
local function GuiParent()
    local ok, p = pcall(function() return (gethui and gethui()) or CoreGui end)
    return (ok and p) or LP:WaitForChild("PlayerGui")
end
local function MakeDraggable(handle, target, conn, can)
    local dragging, startIn, startPos, moved = false, nil, nil, false
    conn(handle.InputBegan, function(i)
        if can and not can() then return end
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, moved = true, false
            startIn, startPos = i.Position, target.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    conn(UIS.InputChanged, function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - startIn
            if d.Magnitude > 4 then moved = true end
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    return function() return moved end
end
local function NormLang(l)
    l = tostring(l or "EN"):upper()
    if l == "TH" or l == "THAI" or l == "ไทย" then return "TH" end
    return "EN"
end

local function NormScope(sc)
    if sc == "Tabs" or sc == "Functions" then return sc end
    return "All"
end

local function NormIcon(ic)
    if ic == nil or ic == "" then return Flexozy.Icons.Grid end
    if type(ic) == "number" then return "rbxassetid://" .. tostring(math.floor(ic)) end
    ic = tostring(ic)
    if ic:match("^%d+$") then return "rbxassetid://" .. ic end
    return ic
end

-- tiny drawn icons for toasts (same style as the key system)
local function IBar(parent, cx, cy, w, h, color, rot)
    local f = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = color, BorderSizePixel = 0,
        Position = UDim2.fromOffset(cx, cy), Size = UDim2.fromOffset(w, h), Rotation = rot or 0,
    }, parent)
    Round(f, math.min(w, h) / 2)
    return f
end
local function IRing(parent, x, y, w, h, r, color, th)
    local f = New("Frame", {
        BackgroundTransparency = 1, BorderSizePixel = 0,
        Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
    }, parent)
    Round(f, r)
    New("UIStroke", { Color = color, Thickness = th }, f)
    return f
end
local function ToastIcon(parent, name, s, x, y, color)
    local root = New("Frame", {
        BackgroundTransparency = 1, BorderSizePixel = 0,
        Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(s, s),
    }, parent)
    local th = math.max(1.4, s / 11)
    if name == "check" then
        IBar(root, s * 0.34, s * 0.62, s * 0.34, th * 1.3, color, 45)
        IBar(root, s * 0.60, s * 0.5, s * 0.64, th * 1.3, color, -50)
    elseif name == "warn" then
        IRing(root, 0, 0, s, s, s / 2, color, th)
        IBar(root, s / 2, s * 0.38, th * 1.3, s * 0.3, color)
        IBar(root, s / 2, s * 0.7, th * 1.6, th * 1.6, color)
    else
        IRing(root, 0, 0, s, s, s / 2, color, th)
        IBar(root, s / 2, s * 0.32, th * 1.6, th * 1.6, color)
        IBar(root, s / 2, s * 0.62, th * 1.3, s * 0.3, color)
    end
    return root
end

local DefaultDict = {
    ["Home"] = "หน้าหลัก", ["Main"] = "หลัก", ["Settings"] = "ตั้งค่า",
    ["Good morning"] = "สวัสดีตอนเช้า", ["Good afternoon"] = "สวัสดีตอนบ่าย", ["Good evening"] = "สวัสดีตอนเย็น",
    ["Players"] = "ผู้เล่น", ["Session time"] = "เวลาที่เล่น", ["Performance (FPS)"] = "ประสิทธิภาพ (FPS)", ["Avg"] = "เฉลี่ย",
    ["None"] = "ไม่มี",
    ["Appearance"] = "หน้าตา", ["Language"] = "ภาษา", ["About"] = "เกี่ยวกับ", ["Interface"] = "อินเทอร์เฟซ",
    ["Protection"] = "การป้องกัน", ["Config"] = "คอนฟิก",
    ["UI Size"] = "ขนาด UI", ["Quick size"] = "ขนาดด่วน",
    ["Auto-fit to screen"] = "ปรับให้พอดีหน้าจอ", ["Shrink UI automatically on small screens"] = "ย่อ UI อัตโนมัติเมื่อจอเล็ก",
    ["Accent color"] = "สีธีม", ["Window opacity"] = "ความทึบของหน้าต่าง",
    ["Silver"] = "เงิน", ["Violet"] = "ม่วง", ["Blue"] = "น้ำเงิน", ["Cyan"] = "ฟ้า", ["Green"] = "เขียว",
    ["Yellow"] = "เหลือง", ["Orange"] = "ส้ม", ["Red"] = "แดง", ["Pink"] = "ชมพู",
    ["Language scope"] = "ขอบเขตการแปล", ["All"] = "ทั้งหมด", ["Tabs"] = "แท็บ", ["Functions"] = "ฟังก์ชัน",
    ["All = everything, Tabs = tab names only, Functions = features only"] = "ทั้งหมด = ทุกอย่าง, แท็บ = เฉพาะชื่อแท็บ, ฟังก์ชัน = เฉพาะตัวเลือกฟีเจอร์",
    ["Toggle key"] = "ปุ่มซ่อน/แสดง",
    ["Show FPS / MS pill"] = "แสดงแถบ FPS / MS", ["FPS and ping bar at the top of the screen (click it to open/close the menu)"] = "แถบ FPS และ Ping ด้านบนจอ (กดเพื่อเปิด/ปิดเมนู)",
    ["Open"] = "เปิด", ["Update available"] = "มีเวอร์ชันใหม่",
    ["Notifications"] = "การแจ้งเตือน", ["Toggle UI key"] = "ปุ่มซ่อน/แสดง UI",
    ["Unload UI"] = "ปิด UI", ["Close and disconnect everything"] = "ปิดและตัดการเชื่อมต่อทั้งหมด",
    ["Anti-AFK"] = "กันหลุด (Anti-AFK)", ["Prevents the 20-minute idle kick"] = "กันโดนเตะเมื่อไม่ขยับ 20 นาที",
    ["Simulates input so Roblox does not kick you for idling"] = "จำลองการกดเพื่อไม่ให้ Roblox เตะเมื่อไม่ขยับ",
    ["Auto rejoin"] = "เข้าเกมใหม่อัตโนมัติ", ["Rejoin automatically if disconnected or kicked"] = "เข้าเกมใหม่เองเมื่อหลุดหรือโดนเตะ",
    ["Auto-save"] = "เซฟอัตโนมัติ", ["Save settings automatically"] = "เซฟค่าที่ตั้งให้อัตโนมัติ",
    ["Config name"] = "ชื่อคอนฟิก",
    ["Saved configs"] = "คอนฟิกที่บันทึกไว้", ["Refresh list"] = "รีเฟรชรายการ", ["Reload saved configs"] = "โหลดรายชื่อคอนฟิกใหม่",
    ["Hide"] = "ซ่อน",
    ["Save config"] = "บันทึกคอนฟิก", ["Save all values to a file"] = "บันทึกค่าทั้งหมดลงไฟล์",
    ["Load config"] = "โหลดคอนฟิก", ["Load values from the file"] = "โหลดค่าจากไฟล์",
    ["Reset UI settings"] = "รีเซ็ตการตั้งค่า UI", ["Restore UI options to default"] = "คืนค่าหมวด UI เป็นค่าเริ่มต้น",
    ["Saved"] = "บันทึกแล้ว", ["Loaded"] = "โหลดแล้ว", ["UI settings reset"] = "รีเซ็ตการตั้งค่าแล้ว",
    ["Profile"] = "โปรไฟล์", ["User ID"] = "ไอดีผู้ใช้", ["Account age"] = "อายุบัญชี", ["Created"] = "สร้างเมื่อ",
    ["Membership"] = "สมาชิก", ["Executor"] = "Executor", ["Place ID"] = "ไอดีแมพ", ["days"] = "วัน",
    ["Copy User ID"] = "คัดลอก User ID", ["Copied"] = "คัดลอกแล้ว", ["Unknown"] = "ไม่ทราบ",
    ["Search..."] = "ค้นหา...", ["No results"] = "ไม่พบผลลัพธ์", ["results"] = "รายการ", ["Copy"] = "คัดลอก",
}

local function Greeting()
    local h = tonumber(os.date("%H")) or 12
    if h < 12 then return "Good morning" elseif h < 18 then return "Good afternoon" end
    return "Good evening"
end
local function ToColor(c)
    if type(c) == "string" then return Flexozy.Accents[c], c end
    if typeof(c) == "Color3" then return c, nil end
    return nil
end
function Flexozy:CreateWindow(cfg)
    cfg = cfg or {}
    local title  = cfg.Title or "Flexozy"
    local sub    = cfg.SubTitle or "Script Hub"
    local mono   = cfg.Monogram or "FX"
    local size   = cfg.Size or Vector2.new(720, 520)
    local HEADER = 66
    local startAccent, startName = ToColor(cfg.Accent or "Silver")
    T.Accent = startAccent or Flexozy.Accents.Silver
    local W = {
        Tabs = {}, Conns = {}, Updaters = {}, ThemeFns = {},
        Flags = {}, Setters = {}, Defaults = {},
        Key = cfg.ToggleKey or Enum.KeyCode.RightControl,
        UserScale = 1, AutoFit = true, AutoSave = cfg.AutoSave ~= false,
        ConfigName = cfg.ConfigName or "default", Folder = cfg.Folder or "Flexozy",
        NotifyEnabled = true, AccentName = startName or "Silver",
        Lang = NormLang(cfg.Language), LangScope = NormScope(cfg.LanguageScope), LangFns = {}, Dict = { EN = {}, TH = {} },
        Shown = true, Listening = false, Version = Flexozy.Version, Maximized = false,
        Index = {}, Tips = {},
    }
    local function Conn(sig, fn)
        local c = sig:Connect(fn)
        table.insert(W.Conns, c)
        return c
    end
    local function Themed(fn)
        fn()
        table.insert(W.ThemeFns, fn)
        return fn
    end
    W.Themed = Themed
    local function AccentGrad(obj, rot)
        obj.BackgroundColor3 = WHITE
        local g = New("UIGradient", { Rotation = rot or 90 }, obj)
        Themed(function()
            g.Color = ColorSequence.new(T.Accent:Lerp(WHITE, 0.18), T.Accent:Lerp(BLACK, 0.22))
        end)
        return g
    end
    -- running light border (same as the original)
    local function GlowBorder(obj, thick, speed, base)
        local st = New("UIStroke", {
            Color = WHITE, Thickness = thick or 1.6, ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        }, obj)
        local g = New("UIGradient", {
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, base or 0.9), NumberSequenceKeypoint.new(0.3, base or 0.9),
                NumberSequenceKeypoint.new(0.5, 0),
                NumberSequenceKeypoint.new(0.7, base or 0.9), NumberSequenceKeypoint.new(1, base or 0.9),
            }),
        }, st)
        Themed(function() g.Color = ColorSequence.new(T.Accent:Lerp(WHITE, 0.3)) end)
        local rot = 0
        Conn(RunService.Heartbeat, function(dt)
            if not W.Shown or W.Unloaded then return end
            rot = (rot + dt * (speed or 70)) % 360
            g.Rotation = rot
        end)
        return st
    end
    local function Tr(raw, kind)
        local sc = W.LangScope
        local on = sc == "All" or (sc == "Tabs" and kind == "tab") or (sc == "Functions" and kind == "func")
        if type(raw) == "table" then
            if on then return raw[W.Lang] or raw.EN or raw.TH or "" end
            return raw.EN or raw.TH or ""
        end
        raw = tostring(raw == nil and "" or raw)
        if on then
            local d = W.Dict[W.Lang]
            return (d and d[raw]) or raw
        end
        return raw
    end

    local function Loc(raw, kind, apply)
        local function run() apply(Tr(raw, kind)) end
        run()
        table.insert(W.LangFns, run)
        return function(newRaw)
            if newRaw ~= nil then raw = newRaw end
            run()
        end
    end

    local function Relang()
        for _, fn in ipairs(W.LangFns) do pcall(fn) end
    end

    function W:AddTranslations(map)
        for en, th in pairs(map or {}) do
            W.Dict.TH[en] = th
            W.Dict.EN[th] = en
        end
        Relang()
    end
    W:AddTranslations(DefaultDict)

    function W:SetLanguage(l)
        W.Lang = NormLang(l)
        local st = W.Setters["UI.Lang"]
        if st then pcall(st, W.Lang == "TH" and "ไทย" or "English", true) end
        Relang()
    end

    function W:SetLanguageScope(sc)
        W.LangScope = NormScope(sc)
        local st = W.Setters["UI.LangScope"]
        if st then pcall(st, W.LangScope, true) end
        Relang()
    end

    local afkConn, rejoinConn
    function W:SetAntiAfk(on)
        W.AntiAfk = on == true
        if afkConn then afkConn:Disconnect() afkConn = nil end
        if W.AntiAfk then
            afkConn = LP.Idled:Connect(function()
                pcall(function()
                    local vu = game:GetService("VirtualUser")
                    vu:CaptureController()
                    vu:ClickButton2(Vector2.new(0, 0))
                end)
            end)
        end
        local st = W.Setters["UI.AntiAfk"]
        if st then pcall(st, W.AntiAfk, true) end
    end

    function W:SetAutoRejoin(on)
        W.AutoRejoin = on == true
        if rejoinConn then rejoinConn:Disconnect() rejoinConn = nil end
        if W.AutoRejoin then
            task.spawn(function()
                local ok, overlay = pcall(function()
                    return CoreGui:WaitForChild("RobloxPromptGui", 10):WaitForChild("promptOverlay", 10)
                end)
                if not ok or not overlay or not W.AutoRejoin or W.Unloaded then return end
                if rejoinConn then rejoinConn:Disconnect() end
                rejoinConn = overlay.ChildAdded:Connect(function(c)
                    if c.Name == "ErrorPrompt" then
                        task.wait(1.5)
                        pcall(function() game:GetService("TeleportService"):Teleport(game.PlaceId, LP) end)
                    end
                end)
            end)
        end
        local st = W.Setters["UI.AutoRejoin"]
        if st then pcall(st, W.AutoRejoin, true) end
    end

    local function FlagSet(flag, v)
        if flag then
            W.Flags[flag] = v
            W:_queueSave()
        end
    end
    local function FlagReg(flag, v, setter)
        if flag then
            W.Flags[flag] = v
            W.Setters[flag] = setter
            W.Defaults[flag] = v
        end
    end
    local function fsOk()
        return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
    end
    local function cfgPath(name) return W.Folder .. "/" .. (name or W.ConfigName) .. ".json" end
    local saveTok = 0
    function W:_queueSave()
        if not (W.AutoSave and W._canSave) or W._loading then return end
        saveTok += 1
        local t = saveTok
        task.delay(1.2, function()
            if t == saveTok and not W.Unloaded then W:SaveConfig() end
        end)
    end
    function W:SaveConfig(name)
        if not fsOk() then return false, "executor ไม่รองรับ writefile" end
        local ok, err = pcall(function()
            if makefolder and isfolder and not isfolder(W.Folder) then makefolder(W.Folder) end
            writefile(cfgPath(name), HttpService:JSONEncode({ Version = Flexozy.Version, Flags = W.Flags }))
        end)
        return ok, err
    end
    function W:LoadConfig(name)
        W._canSave = true
        if not fsOk() then return false, "executor ไม่รองรับ readfile" end
        local p = cfgPath(name)
        local okE, exists = pcall(isfile, p)
        if not (okE and exists) then return false, "ไม่พบไฟล์คอนฟิก" end
        local ok, data = pcall(function() return HttpService:JSONDecode(readfile(p)) end)
        if not ok or type(data) ~= "table" or type(data.Flags) ~= "table" then return false, "ไฟล์คอนฟิกเสีย" end
        W._loading = true
        for k, v in pairs(data.Flags) do
            local s = W.Setters[k]
            if s then pcall(s, v, false) end
        end
        W._loading = false
        return true
    end
    function W:ResetSettings()
        W._loading = true
        for k, v in pairs(W.Defaults) do
            if k:sub(1, 3) == "UI." and W.Setters[k] then pcall(W.Setters[k], v, false) end
        end
        W._loading = false
        W:_queueSave()
    end
    function W:ListConfigs()
        local out, seen = {}, {}
        if type(listfiles) ~= "function" then return out end
        pcall(function()
            for _, p in ipairs(listfiles(W.Folder)) do
                local s = tostring(p):gsub("\\", "/")
                local n = s:match("([^/]+)%.json$")
                if n and not seen[n] and n:sub(1, 5) ~= "logo_" then
                    seen[n] = true
                    out[#out + 1] = n
                end
            end
        end)
        table.sort(out)
        return out
    end
    local parent = GuiParent()
    pcall(function() local o = parent:FindFirstChild("Flexozy_UI") if o then o:Destroy() end end)
    local Gui = New("ScreenGui", {
        Name = "Flexozy_UI", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true
    }, parent)
    W.Gui = Gui
    local Main = New("Frame", {
        Name = "Main", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(size.X, size.Y), BackgroundColor3 = T.Window,
        BackgroundTransparency = 0.03, BorderSizePixel = 0,
    }, Gui)
    local mainCorner = Round(Main, 28)
    GlowBorder(Main, 1.6, 55, 0.6)
    New("UIGradient", { Color = ColorSequence.new(WHITE, C(208, 208, 220)), Rotation = 90 }, Main)
    W.Main = Main
    local sheen = New("Frame", {
        Size = UDim2.new(1, 0, 0, 140), BackgroundColor3 = WHITE, BorderSizePixel = 0, Active = false,
    }, Main)
    Round(sheen, 28)
    New("UIGradient", {
        Rotation = 90,
        Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.93), NumberSequenceKeypoint.new(1, 1) }),
    }, sheen)
    local Scale = New("UIScale", {}, Main)
    local function TargetScale()
        if W.Maximized then return 1 end
        local s = W.UserScale
        if W.AutoFit then
            local cam = workspace.CurrentCamera
            if cam then
                local vp = cam.ViewportSize
                s = math.min(s, vp.X * 0.94 / size.X, vp.Y * 0.92 / size.Y)
            end
        end
        return math.clamp(s, 0.2, 3)
    end
    function W:Rescale()
        if W.Shown then
            Scale.Scale = TargetScale()
            if W.Maximized then
                local cam = workspace.CurrentCamera
                if cam then Main.Size = UDim2.fromOffset(cam.ViewportSize.X, cam.ViewportSize.Y) end
            end
        end
    end
    Scale.Scale = TargetScale()
    if workspace.CurrentCamera then
        Conn(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), function() W:Rescale() end)
    end
    local function ResolveLogo(src, cb)
        if src == nil or src == "" then return end
        if type(src) == "number" then cb("rbxassetid://" .. tostring(src)) return end
        src = tostring(src)
        if src:match("^%d+$") then cb("rbxassetid://" .. src) return end
        if src:match("^rbxassetid://") or src:match("^rbxthumb://") or src:match("^rbxasset://") then cb(src) return end
        task.spawn(function()
            local ok, asset = pcall(function()
                if not getcustomasset then error("no getcustomasset") end
                if src:match("^https?://") then
                    if not (writefile and isfile) then error("no fs") end
                    local key = (src:gsub("[^%w]", "")):sub(-24)
                    local path = W.Folder .. "/logo_" .. key .. ".png"
                    if makefolder and isfolder and not isfolder(W.Folder) then makefolder(W.Folder) end
                    if not isfile(path) then writefile(path, game:HttpGet(src)) end
                    return getcustomasset(path)
                end
                return getcustomasset(src)
            end)
            if ok and asset then cb(asset) end
        end)
    end

    local function ApplyLogo(host, onLoaded, src, inset)
        ResolveLogo(src, function(img)
            if not host.Parent then return end
            local il = New("ImageLabel", {
                Position = UDim2.fromOffset(inset, inset), Size = UDim2.new(1, -inset * 2, 1, -inset * 2),
                BackgroundTransparency = 1, Image = img, ScaleType = Enum.ScaleType.Fit,
            }, host)
            Round(il, 999)
            onLoaded()
        end)
    end

    local Header = New("Frame", { Size = UDim2.new(1, 0, 0, HEADER), BackgroundTransparency = 1 }, Main)
    MakeDraggable(Header, Main, Conn, function() return not W.Maximized end)
    local Logo = New("Frame", {
        Size = UDim2.fromOffset(40, 40), Position = UDim2.fromOffset(18, 13), BorderSizePixel = 0
    }, Header)
    Round(Logo, 20)
    Logo.BackgroundColor3 = BLACK
    New("UIStroke", { Color = WHITE, Thickness = 1, Transparency = 0.5 }, Logo)
    local logoText = Label(Logo, {
        Size = UDim2.fromScale(1, 1), Text = mono, Font = Enum.Font.GothamBold, TextSize = 14,
        TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Center
    })
    logoText.TextSize = 20
    ApplyLogo(Logo, function()
        logoText.Visible = false
        Logo.BackgroundTransparency = 1
    end, cfg.Logo, 0)
    Label(Header, {
        Position = UDim2.fromOffset(68, 14), Size = UDim2.new(1, -250, 0, 18), Text = title,
        Font = Enum.Font.GothamBold, TextSize = 15
    })
    Label(Header, {
        Position = UDim2.fromOffset(68, 34), Size = UDim2.new(1, -250, 0, 14), Text = sub, TextSize = 12,
        TextColor3 = T.Muted
    })
    local function HeaderButton(xFromRight)
        local b = New("TextButton", {
            Size = UDim2.fromOffset(32, 32), Position = UDim2.new(1, xFromRight, 0, 17),
            BackgroundColor3 = T.Card, Text = "", AutoButtonColor = false,
        }, Header)
        Round(b, 16)
        Stroke(b, T.Stroke, 1)
        Interact(b)
        b.MouseEnter:Connect(function() Tween(b, 0.15, { BackgroundColor3 = T.Card2 }) end)
        b.MouseLeave:Connect(function() Tween(b, 0.15, { BackgroundColor3 = T.Card }) end)
        return b
    end
    local BtnMin = HeaderButton(-124)
    local dash = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(14, 3), BackgroundColor3 = T.Text, BorderSizePixel = 0
    }, BtnMin)
    Round(dash, 1)
    local BtnMax = HeaderButton(-86)
    local sq = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(12, 12), BackgroundTransparency = 1
    }, BtnMax)
    Round(sq, 3)
    Stroke(sq, T.Text, 1.5)
    local BtnClose = HeaderButton(-48)
    Label(BtnClose, {
        Size = UDim2.fromScale(1, 1), Text = "X", Font = Enum.Font.GothamBold, TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Center
    })
    local hl = New("Frame", {
        Size = UDim2.new(1, -24, 0, 1), Position = UDim2.new(0, 12, 0, HEADER - 1), BackgroundColor3 = WHITE,
        BorderSizePixel = 0
    }, Main)
    New("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.75),
            NumberSequenceKeypoint.new(1, 1)
        })
    }, hl)
    local Body = New("Frame", {
        Position = UDim2.fromOffset(0, HEADER), Size = UDim2.new(1, 0, 1, -HEADER), BackgroundTransparency = 1
    }, Main)
    local Sidebar = New("Frame", {
        Position = UDim2.fromOffset(10, 8), Size = UDim2.new(0, 190, 1, -18), BackgroundColor3 = T.Panel,
        BackgroundTransparency = 0.1, BorderSizePixel = 0
    }, Body)
    Round(Sidebar, 22)
    Stroke(Sidebar, T.Stroke, 1, 0.3)
    local SEARCH_H = 38
    local Nav = New("ScrollingFrame", {
        Position = UDim2.fromOffset(6, 6 + SEARCH_H), Size = UDim2.new(1, -12, 1, -78 - SEARCH_H),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2,
        ScrollBarImageColor3 = T.Stroke, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
    }, Sidebar)
    New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }, Nav)
    local navOrder = 0
    local function NextNav() navOrder += 1 return navOrder end
    local UserCard = New("TextButton", {
        AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 8, 1, -8), Size = UDim2.new(1, -16, 0, 56),
        BackgroundColor3 = T.Card, BorderSizePixel = 0, Text = "", AutoButtonColor = false,
    }, Sidebar)
    Round(UserCard, 20)
    GlowBorder(UserCard, 1.6, 70)
    Interact(UserCard)
    local Avatar = New("ImageLabel", {
        Size = UDim2.fromOffset(36, 36), Position = UDim2.fromOffset(10, 10), BackgroundColor3 = T.Card2,
        Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(LP.UserId) .. "&w=150&h=150",
    }, UserCard)
    Round(Avatar, 18)
    local Dot = New("Frame", {
        Size = UDim2.fromOffset(10, 10), Position = UDim2.fromOffset(38, 37), BackgroundColor3 = T.Ok,
        BorderSizePixel = 0
    }, UserCard)
    Round(Dot, 5)
    Stroke(Dot, T.Card, 2)
    Label(UserCard, {
        Position = UDim2.fromOffset(54, 12), Size = UDim2.new(1, -60, 0, 16), Text = LP.DisplayName,
        Font = Enum.Font.GothamBold, TextSize = 13
    })
    Label(UserCard, {
        Position = UDim2.fromOffset(54, 29), Size = UDim2.new(1, -60, 0, 14), Text = "@" .. LP.Name,
        TextSize = 11.5, TextColor3 = T.Muted
    })

    local Pop = New("Frame", {
        Name = "ProfilePopup", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 18, 1, -82),
        Size = UDim2.fromOffset(250, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = C(20, 20, 23), BorderSizePixel = 0, Visible = false, ZIndex = 30,
    }, Main)
    Round(Pop, 22)
    Rim(Pop)
    New("UIPadding", {
        PaddingTop = UDim.new(0, 14), PaddingBottom = UDim.new(0, 14), PaddingLeft = UDim.new(0, 16),
        PaddingRight = UDim.new(0, 16)
    }, Pop)
    New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }, Pop)
    local PopScale = New("UIScale", {}, Pop)

    local ph = New("Frame", {
        Size = UDim2.new(1, 0, 0, 52), BackgroundTransparency = 1, LayoutOrder = 1
    }, Pop)
    local pav = New("ImageLabel", {
        Size = UDim2.fromOffset(48, 48), BackgroundColor3 = T.Card2,
        Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(LP.UserId) .. "&w=150&h=150"
    }, ph)
    Round(pav, 24)
    Label(ph, {
        Position = UDim2.fromOffset(58, 6), Size = UDim2.new(1, -58, 0, 18), Text = LP.DisplayName,
        Font = Enum.Font.GothamBold, TextSize = 13
    })
    Label(ph, {
        Position = UDim2.fromOffset(58, 26), Size = UDim2.new(1, -58, 0, 14), Text = "@" .. LP.Name,
        TextSize = 11.5, TextColor3 = T.Muted
    })
    New("Frame", {
        Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 0.9,
        BorderSizePixel = 0, LayoutOrder = 2
    }, Pop)

    local function InfoRow(order, key, getVal)
        local r = New("Frame", {
            Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, LayoutOrder = order
        }, Pop)
        local k = Label(r, { Size = UDim2.new(0.42, 0, 1, 0), Text = "", TextSize = 11.5, TextColor3 = T.Dim })
        Loc(key, "ui", function(t) k.Text = t end)
        local v = Label(r, {
            AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0),
            Size = UDim2.new(0.58, 0, 1, 0), Text = "", TextXAlignment = Enum.TextXAlignment.Right,
            Font = Enum.Font.GothamSemibold, TextSize = 11.5
        })
        local function upd() v.Text = getVal() end
        upd()
        table.insert(W.LangFns, upd)
    end
    local function createdText()
        local ok, s = pcall(os.date, "%d/%m/%Y", os.time() - LP.AccountAge * 86400)
        return ok and s or "-"
    end
    local function execText()
        local ok, n = pcall(function() return identifyexecutor and (identifyexecutor()) end)
        return (ok and n) and tostring(n) or Tr("Unknown", "ui")
    end
    InfoRow(3, "User ID", function() return tostring(LP.UserId) end)
    InfoRow(4, "Account age", function() return tostring(LP.AccountAge) .. " " .. Tr("days", "ui") end)
    InfoRow(5, "Created", createdText)
    InfoRow(6, "Membership", function() return Tr(LP.MembershipType.Name, "ui") end)
    InfoRow(7, "Place ID", function() return tostring(game.PlaceId) end)
    InfoRow(8, "Executor", execText)

    local popOpen, popTok = false, 0
    local function SetProfile(on)
        if on == popOpen then return end
        popOpen = on
        popTok += 1
        local tok = popTok
        if on then
            Pop.Visible = true
            PopScale.Scale = 0.9
            Tween(PopScale, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
        else
            Tween(PopScale, 0.15, { Scale = 0.92 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            task.delay(0.15, function() if popTok == tok then Pop.Visible = false end end)
        end
    end
    UserCard.MouseButton1Click:Connect(function() SetProfile(not popOpen) end)
    Conn(UIS.InputBegan, function(i)
        if not popOpen then return end
        if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
        local p = i.Position
        local function inside(o)
            local a, s = o.AbsolutePosition, o.AbsoluteSize
            return p.X >= a.X and p.X <= a.X + s.X and p.Y >= a.Y and p.Y <= a.Y + s.Y
        end
        if inside(Pop) or inside(UserCard) then return end
        SetProfile(false)
    end)

    local Footer
    local function GetFooter()
        if not Footer then
            Footer = New("Frame", {
                AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 6, 1, -70),
                Size = UDim2.new(1, -12, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1
            }, Sidebar)
            New("UIListLayout", {
                SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4),
                VerticalAlignment = Enum.VerticalAlignment.Bottom
            }, Footer)
            Nav.Size = UDim2.new(1, -12, 1, -124 - SEARCH_H)
        end
        return Footer
    end
    local Content = New("Frame", {
        Position = UDim2.fromOffset(210, 8), Size = UDim2.new(1, -220, 1, -18), BackgroundTransparency = 1
    }, Body)

    local SearchBox = New("TextBox", {
        Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 0, 30), BackgroundColor3 = T.Card2,
        Text = "", PlaceholderText = "", PlaceholderColor3 = T.Muted, Font = Enum.Font.GothamMedium, TextSize = 12.5,
        TextColor3 = T.Text, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
    }, Sidebar)
    Round(SearchBox, 15)
    local sbStroke = Stroke(SearchBox, T.Stroke, 1, 0.3)
    New("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 12) }, SearchBox)
    Loc("Search...", "ui", function(t) SearchBox.PlaceholderText = t end)
    SearchBox.Focused:Connect(function() Tween(sbStroke, 0.15, { Color = T.Accent, Transparency = 0 }) end)
    SearchBox.FocusLost:Connect(function() Tween(sbStroke, 0.15, {
        Color = T.Stroke, Transparency = 0.3
    }) end)

    local SearchPage = New("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false,
        ScrollBarThickness = 2, ScrollBarImageColor3 = T.Stroke, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
    }, Content)
    New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }, SearchPage)
    New("UIPadding", { PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 12) }, SearchPage)
    local sHead = Label(SearchPage, {
        Size = UDim2.new(1, 0, 0, 28), Text = "", Font = Enum.Font.GothamBold, TextSize = 16, LayoutOrder = 0
    })

    local function Texts(raw)
        local out = {}
        if type(raw) == "table" then
            if raw.EN then out[#out + 1] = tostring(raw.EN) end
            if raw.TH then out[#out + 1] = tostring(raw.TH) end
        else
            raw = tostring(raw == nil and "" or raw)
            out[1] = raw
            local th, en = W.Dict.TH[raw], W.Dict.EN[raw]
            if th then out[#out + 1] = th end
            if en then out[#out + 1] = en end
        end
        return out
    end

    local function Flash(inst)
        if not inst or not inst.Parent then return end
        local st = New("UIStroke", {
            Color = T.Accent, Thickness = 2, Transparency = 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        }, inst)
        local tw = Tween(st, 1.4, { Transparency = 1 }, Enum.EasingStyle.Quad)
        tw.Completed:Connect(function() st:Destroy() end)
    end

    local function GoTo(e)
        e.tab:Activate()
        if e.group and e.group.SetCollapsed then e.group:SetCollapsed(false) end
        task.delay(0.35, function()
            local page, inst = e.tab.Content, e.inst
            if W.Unloaded or not inst or not inst.Parent then return end
            local y = (inst.AbsolutePosition.Y - page.AbsolutePosition.Y) / math.max(Scale.Scale, 0.01) + page.CanvasPosition.Y - 8
            Tween(page, 0.25, { CanvasPosition = Vector2.new(0, math.max(y, 0)) })
            Flash(inst)
        end)
    end

    local function Render(q)
        for _, c in ipairs(SearchPage:GetChildren()) do
            if c:IsA("TextButton") then c:Destroy() end
        end
        local total, shown = 0, 0
        for _, e in ipairs(W.Index) do
            if e.inst and e.inst.Parent then
                local hit = false
                for _, s in ipairs(Texts(e.raw)) do
                    if s ~= "" and s:lower():find(q, 1, true) then hit = true break end
                end
                if hit then
                    total += 1
                    if shown < 40 then
                        shown += 1
                        local b = New("TextButton", {
                            Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = T.Card, Text = "",
                            AutoButtonColor = false, LayoutOrder = shown
                        }, SearchPage)
                        Round(b, 18)
                        Stroke(b, T.Stroke, 1, 0.3)
                        Interact(b)
                        Label(b, {
                            Position = UDim2.fromOffset(16, 6), Size = UDim2.new(1, -32, 0, 16),
                            Text = Tr(e.raw, "func"), Font = Enum.Font.GothamBold, TextSize = 12.5
                        })
                        local path = Tr(e.tab.Title, "tab")
                        if e.groupTitle then path = path .. "  >  " .. Tr(e.groupTitle, "func") end
                        Label(b, {
                            Position = UDim2.fromOffset(16, 25), Size = UDim2.new(1, -32, 0, 14), Text = path,
                            TextSize = 11, TextColor3 = T.Muted
                        })
                        b.MouseButton1Click:Connect(function() GoTo(e) end)
                    end
                end
            end
        end
        sHead.Text = total > 0 and (tostring(total) .. " " .. Tr("results", "ui")) or Tr("No results", "ui")
    end

    SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        local q = (SearchBox.Text or ""):lower():match("^%s*(.-)%s*$")
        if q == "" then
            SearchPage.Visible = false
            if W.ActiveTab then W.ActiveTab.Content.Visible = true end
        else
            if W.ActiveTab then W.ActiveTab.Content.Visible = false end
            SearchPage.Visible = true
            SearchPage.CanvasPosition = Vector2.new(0, 0)
            Render(q)
        end
    end)
    function W.ClearSearch()
        if SearchBox.Text ~= "" then SearchBox.Text = "" end
    end

    local Tip = New("Frame", {
        Size = UDim2.fromOffset(0, 0), AutomaticSize = Enum.AutomaticSize.XY, BackgroundColor3 = C(14, 14, 17),
        BorderSizePixel = 0, Visible = false, ZIndex = 80,
    }, Gui)
    Round(Tip, 14)
    Rim(Tip)
    New("UIPadding", {
        PaddingTop = UDim.new(0, 7), PaddingBottom = UDim.new(0, 7), PaddingLeft = UDim.new(0, 11),
        PaddingRight = UDim.new(0, 11)
    }, Tip)
    local tipLbl = Label(Tip, {
        Size = UDim2.fromOffset(0, 0), AutomaticSize = Enum.AutomaticSize.XY, Text = "", TextSize = 11.5,
        TextWrapped = true, TextTruncate = Enum.TextTruncate.None, ZIndex = 81,
    })
    New("UISizeConstraint", { MaxSize = Vector2.new(224, math.huge) }, tipLbl)

    function W:Tooltip(inst, raw)
        if inst and raw and raw ~= "" then table.insert(W.Tips, { inst = inst, raw = raw }) end
    end

    local mousePos, hoverTip, hoverT = Vector2.new(-1, -1), nil, 0
    local function Within(o, p)
        local a, s = o.AbsolutePosition, o.AbsoluteSize
        return p.X >= a.X and p.X <= a.X + s.X and p.Y >= a.Y and p.Y <= a.Y + s.Y
    end
    local function Reachable(o, p)
        local x = o
        while x and x ~= Gui do
            if x:IsA("GuiObject") and not x.Visible then return false end
            if x:IsA("ScrollingFrame") and not Within(x, p) then return false end
            x = x.Parent
        end
        return x == Gui
    end
    local function FindTip(p)
        for i = #W.Tips, 1, -1 do
            local t = W.Tips[i]
            if t.inst.Parent and Within(t.inst, p) and Reachable(t.inst, p) then return t end
        end
    end
    local function PlaceTip()
        local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
        local s = Tip.AbsoluteSize
        local x = math.clamp(mousePos.X + 14, 4, math.max(vp.X - s.X - 4, 4))
        local y = mousePos.Y + 20
        if y + s.Y > vp.Y - 4 then y = mousePos.Y - s.Y - 10 end
        Tip.Position = UDim2.fromOffset(x, math.max(y, 4))
    end
    Conn(UIS.InputChanged, function(i)
        if i.UserInputType ~= Enum.UserInputType.MouseMovement then return end
        mousePos = Vector2.new(i.Position.X, i.Position.Y)
        local t = FindTip(mousePos)
        if t ~= hoverTip then
            hoverTip, hoverT = t, tick()
            Tip.Visible = false
        end
        if Tip.Visible then PlaceTip() end
    end)
    Conn(RunService.Heartbeat, function()
        if hoverTip then
            if not Tip.Visible and tick() - hoverT > 0.45 then
                tipLbl.Text = Tr(hoverTip.raw, "func")
                Tip.Visible = true
                PlaceTip()
            elseif Tip.Visible and not Reachable(hoverTip.inst, mousePos) then
                hoverTip = nil
                Tip.Visible = false
            end
        elseif Tip.Visible then
            Tip.Visible = false
        end
    end)

    function W:Section(name)
        local f = New("Frame", {
            Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, LayoutOrder = NextNav()
        }, Nav)
        local sl = Label(f, {
            Position = UDim2.fromOffset(12, 4), Size = UDim2.new(1, -12, 1, -4), Text = "",
            Font = Enum.Font.GothamSemibold, TextSize = 11, TextColor3 = T.Muted
        })
        Loc(name, "tab", function(t) sl.Text = string.upper(t) end)
    end
    function W:Tab(tcfg)
        if type(tcfg) == "string" then tcfg = { Title = tcfg } end
        tcfg = tcfg or {}
        local Tab = {
            Title = type(tcfg.Title) == "table" and (tcfg.Title.EN or tcfg.Title.TH) or tcfg.Title or "Tab",
            _o = 0
        }
        function Tab:_ord() self._o += 1 return self._o end
        local active = false
        local btn = New("TextButton", {
            Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = T.Card2, BackgroundTransparency = 1,
            Text = "", AutoButtonColor = false, LayoutOrder = NextNav(),
        }, tcfg.Bottom and GetFooter() or Nav)
        Round(btn, 20)
        local bStroke = Stroke(btn, T.Stroke, 1, 1)
        Interact(btn)
        local bar = New("Frame", {
            Size = UDim2.fromOffset(3, 16), Position = UDim2.new(0, 8, 0.5, -8), BackgroundColor3 = T.Accent,
            BorderSizePixel = 0, Visible = false
        }, btn)
        Round(bar, 2)
        local icon = New("ImageLabel", {
            Size = UDim2.fromOffset(16, 16), Position = UDim2.new(0, 20, 0.5, -8), BackgroundTransparency = 1,
            Image = NormIcon(tcfg.Icon), ImageColor3 = T.Dim
        }, btn)
        local name = Label(btn, {
            Position = UDim2.fromOffset(48, 0), Size = UDim2.new(1, -54, 1, 0), Text = "", TextColor3 = T.Dim,
            TextSize = 13, Font = Enum.Font.GothamSemibold
        })
        Loc(tcfg.Title or "Tab", "tab", function(t) name.Text = t end)
        local Page = New("ScrollingFrame", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false,
            ScrollBarThickness = 2, ScrollBarImageColor3 = T.Stroke, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
        }, Content)
        New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10) }, Page)
        New("UIPadding", { PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 12) }, Page)
        local head = New("Frame", {
            Size = UDim2.new(1, 0, 0, 52), BackgroundTransparency = 1, LayoutOrder = 0
        }, Page)
        local hT = Label(head, {
            Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, 0, 0, 24), Text = "",
            Font = Enum.Font.GothamBold, TextSize = 20
        })
        Loc(tcfg.Title or "Tab", "tab", function(t) hT.Text = t end)
        local hS = Label(head, {
            Position = UDim2.fromOffset(2, 27), Size = UDim2.new(1, 0, 0, 14), Text = "", TextSize = 12,
            TextColor3 = T.Dim
        })
        Loc(tcfg.Subtitle or "", "tab", function(t) hS.Text = t end)
        local ul = New("Frame", {
            Position = UDim2.fromOffset(2, 46), Size = UDim2.fromOffset(34, 3), BorderSizePixel = 0
        }, head)
        Round(ul, 2)
        AccentGrad(ul, 0)
        Tab.Content = Page
        Tab.Button = btn
        Themed(function()
            bar.BackgroundColor3 = T.Accent
            if active then
                bStroke.Color = T.Accent
                icon.ImageColor3 = T.Accent
            end
        end)
        local function SetActive(on)
            active = on
            Page.Visible = on
            bar.Visible = on
            Tween(btn, 0.18, { BackgroundTransparency = on and 0 or 1 })
            Tween(bStroke, 0.18, { Transparency = on and 0.35 or 1, Color = on and T.Accent or T.Stroke })
            Tween(name, 0.18, { TextColor3 = on and T.Text or T.Dim })
            Tween(icon, 0.18, { ImageColor3 = on and T.Accent or T.Dim })
        end
        Tab.SetActive = SetActive
        function Tab:Activate()
            if W.ClearSearch then W.ClearSearch() end
            for _, t in ipairs(W.Tabs) do if t ~= self then t.SetActive(false) end end
            W.ActiveTab = self
            SetActive(true)
            Page.CanvasPosition = Vector2.new(0, 0)
            Page.Position = UDim2.fromOffset(0, 12)
            Tween(Page, 0.3, { Position = UDim2.fromOffset(0, 0) })
        end
        btn.MouseEnter:Connect(function()
            if W.ActiveTab ~= Tab then Tween(btn, 0.15, { BackgroundTransparency = 0.6 }) end
        end)
        btn.MouseLeave:Connect(function()
            if W.ActiveTab ~= Tab then Tween(btn, 0.15, { BackgroundTransparency = 1 }) end
        end)
        btn.MouseButton1Click:Connect(function() Tab:Activate() end)
        function Tab:Group(gtitle, side, gopts)
            if type(side) == "table" then gopts, side = side, side.Side end
            gopts = gopts or {}
            local host = Page
            if side == "Left" or side == "Right" then
                if not self._cols then
                    local cols = New("Frame", {
                        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                        BackgroundTransparency = 1, LayoutOrder = self:_ord()
                    }, Page)
                    local l = New("Frame", {
                        Size = UDim2.new(0.5, -5, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                        BackgroundTransparency = 1
                    }, cols)
                    local r = New("Frame", {
                        Position = UDim2.new(0.5, 5, 0, 0), Size = UDim2.new(0.5, -5, 0, 0),
                        AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1
                    }, cols)
                    for _, f in ipairs({ l, r }) do
                        New("UIListLayout", {
                            SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10)
                        }, f)
                    end
                    self._cols = { Left = l, Right = r }
                end
                host = self._cols[side]
            end
            local card = New("Frame", {
                Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = T.Card, BackgroundTransparency = 0.08, BorderSizePixel = 0, LayoutOrder = self:_ord(),
            }, host)
            Round(card, 22)
            Stroke(card, T.Stroke, 1, 0.3)
            New("UIPadding", {
                PaddingTop = UDim.new(0, 14), PaddingBottom = UDim.new(0, 14), PaddingLeft = UDim.new(0, 16),
                PaddingRight = UDim.new(0, 16)
            }, card)
            New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10) }, card)
            local n = 0
            local function ord() n += 1 return n end
            local gh
            local collapsible = gtitle ~= nil and gopts.Collapsible == true
            if gtitle then
                gh = New(collapsible and "TextButton" or "Frame",
                    collapsible
                        and {
                            Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, LayoutOrder = 0,
                            Text = "", AutoButtonColor = false
                        }
                        or { Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, LayoutOrder = 0 },
                    card)
                local gb = New("Frame", {
                    Position = UDim2.fromOffset(0, 2), Size = UDim2.fromOffset(3, 12), BorderSizePixel = 0
                }, gh)
                Round(gb, 2)
                AccentGrad(gb, 90)
                local gl = Label(gh, {
                    Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -30, 1, 0), Text = "",
                    Font = Enum.Font.GothamBold, TextSize = 13
                })
                Loc(gtitle, "func", function(t) gl.Text = t end)
            end
            local G = { Card = card }
            local collapsed = false
            if collapsible then
                local arrow = Label(gh, {
                    AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(16, 16),
                    Text = "v", TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = T.Dim, Font = Enum.Font.GothamBold, TextSize = 12.5,
                })
                function G:SetCollapsed(v)
                    collapsed = v == true
                    for _, c in ipairs(card:GetChildren()) do
                        if c:IsA("GuiObject") and c ~= gh then c.Visible = not collapsed end
                    end
                    arrow.Text = collapsed and ">" or "v"
                end
                card.ChildAdded:Connect(function(c)
                    if collapsed and c:IsA("GuiObject") and c ~= gh then c.Visible = false end
                end)
                gh.MouseButton1Click:Connect(function() playClick() G:SetCollapsed(not collapsed) end)
                if gopts.Collapsed then G:SetCollapsed(true) end
            end
            function G:IsCollapsed() return collapsed end
            function G:Label(text)
                local l = Label(card, {
                    Size = UDim2.new(1, 0, 0, 14), AutomaticSize = Enum.AutomaticSize.Y, Text = "",
                    TextColor3 = T.Dim, TextSize = 12, TextWrapped = true,
                    TextTruncate = Enum.TextTruncate.None, LayoutOrder = ord(),
                })
                local setL = Loc(text or "", "func", function(t) l.Text = t end)
                return { Instance = l, Set = function(t) setL(t) end }
            end
            function G:Divider()
                New("Frame", {
                    Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 0.92,
                    BorderSizePixel = 0, LayoutOrder = ord()
                }, card)
            end
            function G:Toggle(...)
                local o = Opts({ "Title", "Desc", "Default", "Callback", "Flag" }, ...)
                local cb = o.Callback or function() end
                local state = o.Default == true
                local desc = o.Desc
                local row = New("Frame", {
                    Size = UDim2.new(1, 0, 0, desc and 38 or 24), BackgroundTransparency = 1,
                    LayoutOrder = ord()
                }, card)
                local hit = New("TextButton", {
                    Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = ""
                }, row)
                local tl = Label(row, {
                    Size = UDim2.new(1, -52, 0, 16), Text = "", Font = Enum.Font.GothamSemibold, TextSize = 13
                })
                Loc(o.Title or "Toggle", "func", function(t) tl.Text = t end)
                if desc then
                    local dl = Label(row, {
                        Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, -52, 0, 14), Text = "",
                        TextSize = 11, TextColor3 = T.Dim
                    })
                    Loc(desc, "func", function(t) dl.Text = t end)
                end
                local pill = New("TextButton", {
                    AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(40, 20), BackgroundColor3 = C(58, 58, 62), Text = "",
                    AutoButtonColor = false
                }, row)
                Round(pill, 10)
                Stroke(pill, T.Stroke, 1, 0.5)
                Interact(pill, true)
                local knob = New("Frame", {
                    Size = UDim2.fromOffset(14, 14), Position = UDim2.new(0, 3, 0.5, -7),
                    BackgroundColor3 = C(200, 200, 205), BorderSizePixel = 0
                }, pill)
                Round(knob, 7)
                local function paint(animate)
                    local pos = state and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
                    local col = state and T.Accent or C(58, 58, 62)
                    local kcol = state and Ink(T.Accent) or C(200, 200, 205)
                    if animate then
                        Tween(pill, 0.2, { BackgroundColor3 = col })
                        Tween(knob, 0.2, { Position = pos, BackgroundColor3 = kcol }, Enum.EasingStyle.Quint)
                    else
                        pill.BackgroundColor3 = col
                        knob.Position = pos
                        knob.BackgroundColor3 = kcol
                    end
                end
                Themed(function() paint(false) end)
                local function set(v, silent)
                    state = v == true
                    paint(true)
                    FlagSet(o.Flag, state)
                    if not silent then task.spawn(cb, state) end
                end
                pill.MouseButton1Click:Connect(function() set(not state) end)
                hit.MouseButton1Click:Connect(function() playClick() set(not state) end)
                FlagReg(o.Flag, state, set)
                return { Set = set, Get = function() return state end, Instance = row }
            end
            function G:Slider(...)
                local o = Opts({
                    "Title", "Min", "Max", "Default", "Suffix", "Callback", "Step", "Flag", "OnRelease"
                }, ...)
                local cb = o.Callback or function() end
                local min, max = o.Min or 0, o.Max or 100
                local step = (o.Step and o.Step > 0) and o.Step or 1
                local dec = 0
                if step % 1 ~= 0 then dec = #((tostring(step)):match("%.(%d+)") or "") end
                local fmt = "%." .. dec .. "f"
                local suffix = o.Suffix or ""
                local function snap(v)
                    v = math.clamp(v, min, max)
                    v = min + math.floor((v - min) / step + 0.5) * step
                    return tonumber(string.format(fmt, math.clamp(v, min, max)))
                end
                local val = snap(o.Default or min)
                local row = New("Frame", {
                    Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, LayoutOrder = ord()
                }, card)
                local tl = Label(row, {
                    Size = UDim2.new(1, -80, 0, 16), Text = "", Font = Enum.Font.GothamSemibold, TextSize = 13
                })
                Loc(o.Title or "Slider", "func", function(t) tl.Text = t end)
                local vl = Label(row, {
                    Position = UDim2.new(1, -80, 0, 0), Size = UDim2.fromOffset(80, 16),
                    TextXAlignment = Enum.TextXAlignment.Right, Font = Enum.Font.GothamBold, TextSize = 12,
                    TextColor3 = T.Accent
                })
                local track = New("Frame", {
                    Position = UDim2.fromOffset(0, 26), Size = UDim2.new(1, 0, 0, 6),
                    BackgroundColor3 = T.Card2, BorderSizePixel = 0
                }, row)
                Round(track, 3)
                local fill = New("Frame", { Size = UDim2.fromScale(0, 1), BorderSizePixel = 0 }, track)
                Round(fill, 3)
                AccentGrad(fill, 0)
                local knob = New("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5),
                    Size = UDim2.fromOffset(12, 12), BackgroundColor3 = WHITE, BorderSizePixel = 0
                }, track)
                Round(knob, 6)
                New("UIStroke", { Color = BLACK, Thickness = 2, Transparency = 0.75 }, knob)
                Themed(function() vl.TextColor3 = T.Accent end)
                local dragging, pending = false, false
                local function visual()
                    local r = (val - min) / math.max(max - min, 1e-9)
                    fill.Size = UDim2.fromScale(r, 1)
                    knob.Position = UDim2.fromScale(r, 0.5)
                    vl.Text = string.format(fmt, val) .. (suffix ~= "" and (" " .. suffix) or "")
                end
                visual()
                local function set(v, silent)
                    val = snap(tonumber(v) or val)
                    visual()
                    FlagSet(o.Flag, val)
                    if not silent then
                        if o.OnRelease and dragging then pending = true else task.spawn(cb, val) end
                    end
                end
                FlagReg(o.Flag, val, set)
                local hit = New("TextButton", {
                    Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, 0, 0, 22),
                    BackgroundTransparency = 1, Text = ""
                }, row)
                local function fromX(x)
                    local r = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
                    set(min + (max - min) * r)
                end
                hit.InputBegan:Connect(function(i)
                    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                        dragging = true
                        Page.ScrollingEnabled = false
                        Tween(knob, 0.15, { Size = UDim2.fromOffset(17, 17) }, Enum.EasingStyle.Back)
                        fromX(i.Position.X)
                    end
                end)
                Conn(UIS.InputChanged, function(i)
                    if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                        fromX(i.Position.X)
                    end
                end)
                Conn(UIS.InputEnded, function(i)
                    if (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) and dragging then
                        dragging = false
                        Page.ScrollingEnabled = true
                        Tween(knob, 0.2, { Size = UDim2.fromOffset(12, 12) }, Enum.EasingStyle.Back)
                        if pending then
                            pending = false
                            task.spawn(cb, val)
                        end
                    end
                end)
                return { Set = set, Get = function() return val end, Instance = row }
            end
            function G:Dropdown(...)
                local o = Opts({ "Title", "Options", "Default", "Callback", "Flag", "Multi" }, ...)
                local cb = o.Callback or function() end
                local options = o.Options or {}
                local multi = o.Multi == true
                local sel, chosen = nil, {}
                if multi then
                    for _, v in ipairs(type(o.Default) == "table" and o.Default or {}) do chosen[v] = true end
                else
                    sel = o.Default
                    if sel == nil then sel = options[1] end
                end
                local open = false
                local CLOSED, ITEM, MAXV = 54, 30, 6
                local function listH() return math.min(#options, MAXV) * ITEM end
                local row = New("Frame", {
                    Size = UDim2.new(1, 0, 0, CLOSED), BackgroundTransparency = 1, ClipsDescendants = true,
                    LayoutOrder = ord()
                }, card)
                local tl = Label(row, {
                    Size = UDim2.new(1, 0, 0, 14), Text = "", TextSize = 12, TextColor3 = T.Dim
                })
                Loc(o.Title or "Dropdown", "func", function(t) tl.Text = t end)
                local box = New("TextButton", {
                    Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, 0, 0, 32),
                    BackgroundColor3 = T.Card2, Text = "", AutoButtonColor = false
                }, row)
                Round(box, 16)
                Stroke(box, T.Stroke, 1, 0.3)
                Interact(box)
                local vl = Label(box, {
                    Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -38, 1, 0), Text = "",
                    Font = Enum.Font.GothamSemibold, TextSize = 12.5
                })
                local arrow = Label(box, {
                    Position = UDim2.new(1, -28, 0, 0), Size = UDim2.fromOffset(20, 32), Text = "v",
                    TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = T.Dim,
                    Font = Enum.Font.GothamBold
                })
                local list = New("ScrollingFrame", {
                    Position = UDim2.fromOffset(0, 56), Size = UDim2.new(1, 0, 0, listH()), BackgroundTransparency = 1, BorderSizePixel = 0,
                    ScrollBarThickness = 2, ScrollBarImageColor3 = T.Stroke, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
                }, row)
                New("UIListLayout", { Padding = UDim.new(0, 2) }, list)
                local entries = {}
                local function arr()
                    local t = {}
                    for _, v in ipairs(options) do if chosen[v] then t[#t + 1] = v end end
                    return t
                end
                local function display()
                    if multi then
                        local t = arr()
                        for i, v in ipairs(t) do t[i] = Tr(v, "func") end
                        return #t > 0 and table.concat(t, ", ") or Tr("None", "func")
                    end
                    return sel ~= nil and Tr(sel, "func") or Tr("None", "func")
                end
                local function paint()
                    for _, e in ipairs(entries) do
                        local on = (multi and chosen[e.opt]) or (not multi and sel == e.opt)
                        e.lbl.TextColor3 = on and T.Text or T.Dim
                        e.mark.Visible = on and true or false
                        e.mark.BackgroundColor3 = T.Accent
                    end
                    vl.Text = display()
                end
                Themed(paint)
                local function setOpen(v)
                    open = v
                    if v then
                        if W._ddOpen and W._ddOpen ~= setOpen then pcall(W._ddOpen, false) end
                        W._ddOpen = setOpen
                    elseif W._ddOpen == setOpen then
                        W._ddOpen = nil
                    end
                    Tween(row, 0.2, { Size = UDim2.new(1, 0, 0, v and (CLOSED + 4 + listH()) or CLOSED) })
                    arrow.Text = v and "^" or "v"
                end
                box.MouseButton1Click:Connect(function() setOpen(not open) end)
                local function emit()
                    local v = multi and arr() or sel
                    FlagSet(o.Flag, v)
                    return v
                end
                local function build()
                    for _, c in ipairs(list:GetChildren()) do
                        if c:IsA("TextButton") then c:Destroy() end
                    end
                    table.clear(entries)
                    for _, opt in ipairs(options) do
                        local ob = New("TextButton", {
                            Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = T.Card2,
                            BackgroundTransparency = 0.4, Text = "", AutoButtonColor = false
                        }, list)
                        Round(ob, 14)
                        Interact(ob)
                        local lbl = Label(ob, {
                            Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -34, 1, 0),
                            Text = Tr(opt, "func"), TextSize = 12, TextColor3 = T.Dim
                        })
                        local mark = New("Frame", {
                            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
                            Size = UDim2.fromOffset(6, 6), BackgroundColor3 = T.Accent, BorderSizePixel = 0,
                            Visible = false
                        }, ob)
                        Round(mark, 3)
                        table.insert(entries, { opt = opt, lbl = lbl, mark = mark })
                        ob.MouseEnter:Connect(function() Tween(ob, 0.12, { BackgroundTransparency = 0 }) end)
                        ob.MouseLeave:Connect(function() Tween(ob, 0.12, {
                            BackgroundTransparency = 0.4
                        }) end)
                        ob.MouseButton1Click:Connect(function()
                            if multi then
                                chosen[opt] = (not chosen[opt]) or nil
                                paint()
                                task.spawn(cb, emit())
                            else
                                sel = opt
                                paint()
                                setOpen(false)
                                task.spawn(cb, emit())
                            end
                        end)
                    end
                    list.Size = UDim2.new(1, 0, 0, listH())
                    if open then row.Size = UDim2.new(1, 0, 0, CLOSED + 4 + listH()) end
                    paint()
                end
                build()
                table.insert(W.LangFns, function()
                    for _, e in ipairs(entries) do e.lbl.Text = Tr(e.opt, "func") end
                    paint()
                end)
                local function set(v, silent)
                    if multi then
                        chosen = {}
                        for _, x in ipairs(type(v) == "table" and v or {}) do chosen[x] = true end
                    else
                        sel = v
                    end
                    paint()
                    local out = emit()
                    if not silent then task.spawn(cb, out) end
                end
                FlagReg(o.Flag, multi and arr() or sel, set)
                local D = { Instance = row, Set = set }
                function D.Get() return multi and arr() or sel end
                function D.Refresh(newOptions, keep)
                    options = newOptions or {}
                    if keep == false then
                        chosen = {}
                        sel = (not multi) and options[1] or nil
                    elseif multi then
                        local nc = {}
                        for _, v in ipairs(options) do if chosen[v] then nc[v] = true end end
                        chosen = nc
                    else
                        local found = false
                        for _, v in ipairs(options) do if v == sel then found = true break end end
                        if not found then sel = options[1] end
                    end
                    build()
                end
                return D
            end
            function G:Button(...)
                local o = Opts({ "Title", "Desc", "Callback" }, ...)
                local cb = o.Callback or function() end
                local desc = o.Desc
                local h = desc and 46 or 36
                local b = New("TextButton", {
                    Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = T.Card2, Text = "",
                    AutoButtonColor = false, LayoutOrder = ord()
                }, card)
                Round(b, desc and 18 or 18)
                local bs = Stroke(b, T.Stroke, 1, 0.3)
                Interact(b)
                local tl = Label(b, {
                    Position = UDim2.fromOffset(16, desc and 6 or 0),
                    Size = UDim2.new(1, -46, 0, desc and 16 or h), Text = "", Font = Enum.Font.GothamBold,
                    TextSize = 12.5
                })
                local setTl = Loc(o.Title or "Button", "func", function(t) tl.Text = t end)
                local dl, setDl
                if desc then
                    dl = Label(b, {
                        Position = UDim2.fromOffset(16, 24), Size = UDim2.new(1, -46, 0, 14), Text = "",
                        TextSize = 10.5, TextColor3 = T.Dim
                    })
                    setDl = Loc(desc, "func", function(t) dl.Text = t end)
                end
                local chev = Label(b, {
                    Position = UDim2.new(1, -30, 0, 0), Size = UDim2.fromOffset(16, h), Text = ">",
                    TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = T.Dim,
                    Font = Enum.Font.GothamBold
                })
                b.MouseEnter:Connect(function()
                    Tween(b, 0.18, { BackgroundColor3 = T.Card2:Lerp(WHITE, 0.07) })
                    Tween(bs, 0.18, { Color = WHITE, Transparency = 0.6 })
                    Tween(chev, 0.18, { TextColor3 = T.Text })
                end)
                b.MouseLeave:Connect(function()
                    Tween(b, 0.18, { BackgroundColor3 = T.Card2 })
                    Tween(bs, 0.18, { Color = T.Stroke, Transparency = 0.3 })
                    Tween(chev, 0.18, { TextColor3 = T.Dim })
                end)
                b.MouseButton1Click:Connect(function() task.spawn(cb) end)
                return {
                    Instance = b,
                    SetTitle = function(t) setTl(t) end,
                    SetDesc = function(t) if setDl then setDl(t) end end,
                }
            end
            function G:Input(...)
                local o = Opts({ "Title", "Placeholder", "Default", "Callback", "Flag" }, ...)
                local cb = o.Callback
                local row = New("Frame", {
                    Size = UDim2.new(1, 0, 0, 54), BackgroundTransparency = 1, LayoutOrder = ord()
                }, card)
                local tl = Label(row, {
                    Size = UDim2.new(1, 0, 0, 14), Text = "", TextSize = 12, TextColor3 = T.Dim
                })
                Loc(o.Title or "Input", "func", function(t) tl.Text = t end)
                local tb = New("TextBox", {
                    Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = T.Card2,
                    Text = o.Default or "", PlaceholderText = "", PlaceholderColor3 = T.Muted,
                    Font = Enum.Font.GothamMedium, TextSize = 12.5, TextColor3 = T.Text, ClearTextOnFocus = false,
                    TextXAlignment = Enum.TextXAlignment.Left,
                }, row)
                Round(tb, 16)
                local ts = Stroke(tb, T.Stroke, 1, 0.3)
                New("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }, tb)
                Loc(o.Placeholder or "", "func", function(t) tb.PlaceholderText = t end)
                tb.Focused:Connect(function() Tween(ts, 0.15, { Color = T.Accent, Transparency = 0 }) end)
                tb.FocusLost:Connect(function()
                    Tween(ts, 0.15, { Color = T.Stroke, Transparency = 0.3 })
                    FlagSet(o.Flag, tb.Text)
                    if cb then task.spawn(cb, tb.Text) end
                end)
                local function set(v, silent)
                    tb.Text = tostring(v or "")
                    FlagSet(o.Flag, tb.Text)
                    if not silent and cb then task.spawn(cb, tb.Text) end
                end
                FlagReg(o.Flag, tb.Text, set)
                return { Instance = row, Set = set, Get = function() return tb.Text end }
            end
            function G:Keybind(...)
                local o = Opts({ "Title", "Default", "Callback", "Changed", "Flag" }, ...)
                local key = o.Default or Enum.KeyCode.Unknown
                local listening = false
                local row = New("Frame", {
                    Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, LayoutOrder = ord()
                }, card)
                local tl = Label(row, {
                    Size = UDim2.new(1, -100, 1, 0), Text = "", Font = Enum.Font.GothamSemibold, TextSize = 13
                })
                Loc(o.Title or "Keybind", "func", function(t) tl.Text = t end)
                local kb = New("TextButton", {
                    AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(92, 26), BackgroundColor3 = T.Card2, Text = "",
                    AutoButtonColor = false
                }, row)
                Round(kb, 13)
                local ks = Stroke(kb, T.Stroke, 1, 0.3)
                Interact(kb)
                local kl = Label(kb, {
                    Size = UDim2.fromScale(1, 1), Text = "", TextXAlignment = Enum.TextXAlignment.Center,
                    Font = Enum.Font.GothamBold, TextSize = 11.5
                })
                local function show()
                    kl.Text = key == Enum.KeyCode.Unknown and Tr("None", "func") or key.Name
                    kl.TextColor3 = T.Text
                    ks.Color = T.Stroke
                end
                show()
                table.insert(W.LangFns, function() if not listening then show() end end)
                local function set(k, silent)
                    if type(k) == "string" then
                        local ok, kc = pcall(function() return Enum.KeyCode[k] end)
                        k = ok and kc or Enum.KeyCode.Unknown
                    end
                    if typeof(k) ~= "EnumItem" then k = Enum.KeyCode.Unknown end
                    key = k
                    show()
                    FlagSet(o.Flag, key.Name)
                    if not silent and o.Changed then task.spawn(o.Changed, key) end
                end
                FlagReg(o.Flag, key.Name, set)
                kb.MouseButton1Click:Connect(function()
                    listening = true
                    W.Listening = true
                    kl.Text = "..."
                    kl.TextColor3 = T.Accent
                    ks.Color = T.Accent
                end)
                Conn(UIS.InputBegan, function(i, gpe)
                    if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
                    if listening then
                        listening = false
                        task.defer(function() W.Listening = false end)
                        if i.KeyCode == Enum.KeyCode.Escape then show()
                        elseif i.KeyCode == Enum.KeyCode.Backspace then set(Enum.KeyCode.Unknown)
                        else set(i.KeyCode) end
                        return
                    end
                    if not gpe and not W.Listening and key ~= Enum.KeyCode.Unknown and i.KeyCode == key and o.Callback then
                        task.spawn(o.Callback, key)
                    end
                end)
                return { Instance = row, Set = set, Get = function() return key end }
            end

            function G:Paragraph(...)
                local o = Opts({ "Title", "Content" }, ...)
                local row = New("Frame", {
                    Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1, LayoutOrder = ord()
                }, card)
                New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }, row)
                if o.Title then
                    local tl = Label(row, {
                        Size = UDim2.new(1, 0, 0, 16), Text = "", Font = Enum.Font.GothamBold,
                        TextSize = 13, LayoutOrder = 1
                    })
                    Loc(o.Title, "func", function(t) tl.Text = t end)
                end
                local bl = Label(row, {
                    Size = UDim2.new(1, 0, 0, 14), AutomaticSize = Enum.AutomaticSize.Y, Text = "", TextColor3 = T.Dim,
                    TextSize = 12, TextWrapped = true, TextTruncate = Enum.TextTruncate.None, LayoutOrder = 2,
                })
                local setC = Loc(o.Content or "", "func", function(t) bl.Text = t end)
                return { Instance = row, Set = function(t) setC(t) end }
            end

            function G:Code(...)
                local o = Opts({ "Title", "Content" }, ...)
                local box = New("Frame", {
                    Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundColor3 = C(14, 14, 17), BorderSizePixel = 0, LayoutOrder = ord()
                }, card)
                Round(box, 16)
                Stroke(box, T.Stroke, 1, 0.3)
                New("UIPadding", {
                    PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 12),
                    PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12)
                }, box)
                New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }, box)
                local bar = New("Frame", {
                    Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, LayoutOrder = 1
                }, box)
                local tl = Label(bar, {
                    Size = UDim2.new(1, -64, 1, 0), Text = "", Font = Enum.Font.GothamBold, TextSize = 12,
                    TextColor3 = T.Dim
                })
                Loc(o.Title or "", "func", function(t) tl.Text = t end)
                local cbtn = New("TextButton", {
                    AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0),
                    Size = UDim2.fromOffset(62, 22), BackgroundColor3 = T.Card2, Text = "",
                    AutoButtonColor = false
                }, bar)
                Round(cbtn, 11)
                Stroke(cbtn, T.Stroke, 1, 0.3)
                Interact(cbtn)
                local cl = Label(cbtn, {
                    Size = UDim2.fromScale(1, 1), Text = "", TextXAlignment = Enum.TextXAlignment.Center,
                    Font = Enum.Font.GothamBold, TextSize = 11
                })
                local copied = false
                local function copyText() cl.Text = Tr(copied and "Copied" or "Copy", "func") end
                copyText()
                table.insert(W.LangFns, copyText)
                local body = Label(box, {
                    Size = UDim2.new(1, 0, 0, 14), AutomaticSize = Enum.AutomaticSize.Y, Text = "", TextColor3 = T.Text,
                    Font = o.Font or Enum.Font.Code, TextSize = 12, TextWrapped = true,
                    TextTruncate = Enum.TextTruncate.None, LayoutOrder = 2,
                })
                local current = ""
                local setC = Loc(o.Content or "", "func", function(t) current = t body.Text = t end)
                cbtn.MouseButton1Click:Connect(function()
                    local fn = setclipboard or toclipboard
                    if fn and pcall(fn, current) then
                        copied = true
                        copyText()
                        task.delay(1.2, function() copied = false if cbtn.Parent then copyText() end end)
                    else
                        W:Notify({
                            Title = "Copy", Content = "executor ไม่รองรับ setclipboard", Type = "Error",
                            Force = true
                        })
                    end
                end)
                return { Instance = box, Set = function(t) setC(t) end, Get = function() return current end }
            end

            function G:Progress(...)
                local o = Opts({ "Title", "Min", "Max", "Default", "Suffix", "Percent" }, ...)
                local min, max = o.Min or 0, o.Max or 100
                local val = math.clamp(o.Default or min, min, max)
                local row = New("Frame", {
                    Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, LayoutOrder = ord()
                }, card)
                local tl = Label(row, {
                    Size = UDim2.new(1, -90, 0, 16), Text = "", Font = Enum.Font.GothamSemibold, TextSize = 13
                })
                local setTl = Loc(o.Title or "Progress", "func", function(t) tl.Text = t end)
                local vl = Label(row, {
                    Position = UDim2.new(1, -90, 0, 0), Size = UDim2.fromOffset(90, 16),
                    TextXAlignment = Enum.TextXAlignment.Right, Font = Enum.Font.GothamBold, TextSize = 12,
                    TextColor3 = T.Accent
                })
                Themed(function() vl.TextColor3 = T.Accent end)
                local track = New("Frame", {
                    Position = UDim2.fromOffset(0, 24), Size = UDim2.new(1, 0, 0, 8),
                    BackgroundColor3 = T.Card2, BorderSizePixel = 0
                }, row)
                Round(track, 4)
                local fill = New("Frame", { Size = UDim2.fromScale(0, 1), BorderSizePixel = 0 }, track)
                Round(fill, 4)
                AccentGrad(fill, 0)
                local function ratio() return (val - min) / math.max(max - min, 1e-9) end
                local function text()
                    if o.Percent == false then
                        return string.format("%g", val) .. ((o.Suffix and o.Suffix ~= "") and (" " .. o.Suffix) or "")
                    end
                    return string.format("%d%%", math.floor(ratio() * 100 + 0.5))
                end
                fill.Size = UDim2.fromScale(ratio(), 1)
                vl.Text = text()
                local function set(v)
                    val = math.clamp(tonumber(v) or val, min, max)
                    Tween(fill, 0.25, { Size = UDim2.fromScale(ratio(), 1) })
                    vl.Text = text()
                end
                return {
                    Instance = row, Set = set, Get = function() return val end,
                    SetTitle = function(t) setTl(t) end
                }
            end

            for _, nm in ipairs({
                "Toggle", "Slider", "Dropdown", "Button", "Input", "Keybind", "Paragraph", "Code", "Progress"
            }) do
                local orig = G[nm]
                G[nm] = function(self, ...)
                    local r = orig(self, ...)
                    local first = ...
                    local opt = type(first) == "table" and first or {}
                    local raw = type(first) == "table" and first.Title or first
                    if type(r) == "table" and r.Instance then
                        if raw ~= nil and raw ~= "" then
                            table.insert(W.Index, {
                                raw = raw, inst = r.Instance, tab = Tab, group = G, groupTitle = gtitle
                            })
                        end
                        if opt.Tooltip then W:Tooltip(r.Instance, opt.Tooltip) end
                    end
                    return r
                end
            end
            return G
        end
        table.insert(W.Tabs, Tab)
        if #W.Tabs == 1 then Tab:Activate() end
        return Tab
    end
    function W:Select(titleOrTab)
        for _, t in ipairs(W.Tabs) do
            if t == titleOrTab or t.Title == titleOrTab then t:Activate() return end
        end
    end
    function W:BuildHome(tab)
        local page = tab.Content
        local startTime = tick()
        local gc = New("Frame", {
            Size = UDim2.new(1, 0, 0, 80), BackgroundColor3 = T.Card, BackgroundTransparency = 0.08, BorderSizePixel = 0,
            LayoutOrder = tab:_ord()
        }, page)
        Round(gc, 22)
        Stroke(gc, T.Stroke, 1, 0.3)
        local gbar = New("Frame", {
            Position = UDim2.fromOffset(0, 16), Size = UDim2.fromOffset(4, 48), BorderSizePixel = 0
        }, gc)
        Round(gbar, 2)
        AccentGrad(gbar, 90)
        local greet = Label(gc, {
            Position = UDim2.fromOffset(20, 16), Size = UDim2.new(0.5, 0, 0, 14), Text = Greeting(),
            TextSize = 12, TextColor3 = T.Muted
        })
        Label(gc, {
            Position = UDim2.fromOffset(20, 34), Size = UDim2.new(0.5, 0, 0, 28), Text = LP.DisplayName,
            Font = Enum.Font.GothamBold, TextSize = 18
        })
        local clock = Label(gc, {
            AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20, 0, 14),
            Size = UDim2.fromOffset(160, 26), TextXAlignment = Enum.TextXAlignment.Right,
            Font = Enum.Font.GothamBold, TextSize = 21
        })
        local date = Label(gc, {
            AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20, 0, 46),
            Size = UDim2.fromOffset(160, 14), TextXAlignment = Enum.TextXAlignment.Right, TextSize = 11.5,
            TextColor3 = T.Muted
        })
        local game_ = New("Frame", {
            Size = UDim2.new(1, 0, 0, 130), BackgroundColor3 = T.Card, BackgroundTransparency = 0.08, BorderSizePixel = 0,
            ClipsDescendants = true, LayoutOrder = tab:_ord()
        }, page)
        Round(game_, 24)
        Stroke(game_, T.Stroke, 1, 0.3)
        local iconUrl = "rbxthumb://type=GameIcon&id=" .. tostring(game.GameId) .. "&w=150&h=150"
        local banner = New("ImageLabel", {
            AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.fromScale(0.7, 1),
            BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Crop, Image = iconUrl,
            ImageTransparency = 0.78
        }, game_)
        New("UIGradient", {
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0)
            })
        }, banner)
        local thumb = New("ImageLabel", {
            Position = UDim2.fromOffset(18, 22), Size = UDim2.fromOffset(86, 86), BackgroundColor3 = T.Card2,
            ScaleType = Enum.ScaleType.Crop, Image = iconUrl
        }, game_)
        Round(thumb, 22)
        local gName = Label(game_, {
            Position = UDim2.fromOffset(120, 28), Size = UDim2.new(1, -136, 0, 22), Text = "Loading...",
            Font = Enum.Font.GothamBold, TextSize = 15
        })
        local gBy = Label(game_, {
            Position = UDim2.fromOffset(120, 52), Size = UDim2.new(1, -136, 0, 14), Text = "", TextSize = 11.5,
            TextColor3 = T.Muted
        })
        local function Pill(x, w, text)
            local p = New("Frame", {
                Position = UDim2.fromOffset(x, 80), Size = UDim2.fromOffset(w, 24),
                BackgroundColor3 = T.Card2, BackgroundTransparency = 0.2, BorderSizePixel = 0
            }, game_)
            Round(p, 12)
            Stroke(p, T.Stroke, 1, 0.3)
            return Label(p, {
                Size = UDim2.fromScale(1, 1), Text = text, TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = T.Dim
            })
        end
        Pill(120, 124, "ID " .. tostring(game.PlaceId))
        local pillPl = Pill(252, 96, "Players 0/0")
        task.spawn(function()
            local ok, info = pcall(function() return Market:GetProductInfo(game.PlaceId) end)
            if ok and info and gName.Parent then
                gName.Text = info.Name or gName.Text
                gBy.Text = "by " .. ((info.Creator and info.Creator.Name) or "Roblox")
            end
        end)
        local grid = New("Frame", {
            Size = UDim2.new(1, 0, 0, 144), BackgroundTransparency = 1, LayoutOrder = tab:_ord()
        }, page)
        New("UIGridLayout", {
            CellSize = UDim2.new(0.5, -5, 0, 67), CellPadding = UDim2.fromOffset(10, 10),
            SortOrder = Enum.SortOrder.LayoutOrder
        }, grid)
        local function Stat(label, idx)
            local c = New("Frame", {
                BackgroundColor3 = T.Card, BackgroundTransparency = 0.08, BorderSizePixel = 0, LayoutOrder = idx
            }, grid)
            Round(c, 20)
            Stroke(c, T.Stroke, 1, 0.3)
            local b = New("Frame", {
                Position = UDim2.fromOffset(12, 12), Size = UDim2.fromOffset(3, 42), BorderSizePixel = 0
            }, c)
            Round(b, 2)
            AccentGrad(b, 90)
            local sn = Label(c, {
                Position = UDim2.fromOffset(24, 12), Size = UDim2.new(1, -32, 0, 14), Text = "",
                TextSize = 11.5, TextColor3 = T.Muted
            })
            Loc(label, "ui", function(t) sn.Text = t end)
            return Label(c, {
                Position = UDim2.fromOffset(24, 32), Size = UDim2.new(1, -32, 0, 22), Text = "-",
                Font = Enum.Font.GothamBold, TextSize = 14
            })
        end
        local sPlayers = Stat("Players", 1)
        local sTime    = Stat("Session time", 2)
        local sFps     = Stat("FPS", 3)
        local sPing    = Stat("Ping", 4)
        local perf = New("Frame", {
            Size = UDim2.new(1, 0, 0, 124), BackgroundColor3 = T.Card, BackgroundTransparency = 0.08, BorderSizePixel = 0,
            LayoutOrder = tab:_ord()
        }, page)
        Round(perf, 22)
        Stroke(perf, T.Stroke, 1, 0.3)
        local pt = Label(perf, {
            Position = UDim2.fromOffset(18, 12), Size = UDim2.new(0.6, 0, 0, 14), Text = "",
            Font = Enum.Font.GothamBold, TextSize = 12
        })
        Loc("Performance (FPS)", "ui", function(t) pt.Text = t end)
        local avgLbl = Label(perf, {
            AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -18, 0, 12),
            Size = UDim2.fromOffset(140, 14), TextXAlignment = Enum.TextXAlignment.Right, Text = "Avg - FPS",
            TextSize = 11.5, TextColor3 = T.Dim
        })
        local chart = New("Frame", {
            Position = UDim2.fromOffset(18, 38), Size = UDim2.new(1, -36, 0, 72), BackgroundTransparency = 1,
            ClipsDescendants = true
        }, perf)
        local N = 36
        local bars, hist = {}, {}
        for i = 1, N do
            hist[i] = 0
            local b = New("Frame", {
                AnchorPoint = Vector2.new(0, 1), Position = UDim2.new((i - 1) / N, 1, 1, 0),
                Size = UDim2.new(1 / N, -2, 0.05, 0), BackgroundColor3 = T.Accent, BorderSizePixel = 0
            }, chart)
            Round(b, 2)
            bars[i] = b
        end
        Themed(function()
            for _, b in ipairs(bars) do b.BackgroundColor3 = T.Accent end
        end)
        table.insert(W.Updaters, function(fps, ping)
            greet.Text = Tr(Greeting(), "ui")
            clock.Text = os.date("%H:%M")
            date.Text = os.date("%d / %m / %Y")
            local cnt, mx = #Players:GetPlayers(), Players.MaxPlayers
            sPlayers.Text = tostring(cnt)
            pillPl.Text = (Tr("Players", "ui") .. " %d/%d"):format(cnt, mx)
            local e = math.floor(tick() - startTime)
            sTime.Text = ("%02d:%02d:%02d"):format(math.floor(e / 3600), math.floor(e / 60) % 60, e % 60)
            sFps.Text = tostring(fps)
            sFps.TextColor3 = fps < 25 and T.Danger or T.Accent
            sPing.Text = ping and (tostring(ping) .. " ms") or "-"
            sPing.TextColor3 = (ping and ping > 150) and T.Danger or T.Accent
            sTime.TextColor3 = T.Text
            sPlayers.TextColor3 = T.Text
            table.remove(hist, 1)
            table.insert(hist, fps)
            local sum, mxv = 0, 60
            for _, v in ipairs(hist) do sum += v if v > mxv then mxv = v end end
            avgLbl.Text = (Tr("Avg", "ui") .. " %d FPS"):format(math.floor(sum / N + 0.5))
            for i, b in ipairs(bars) do
                b.Size = UDim2.new(1 / N, -2, math.clamp(hist[i] / mxv, 0.04, 1), 0)
            end
        end)
    end
    function W:BuildDiscord(tab, dcfg)
        if type(dcfg) == "string" then dcfg = { Invite = dcfg } end
        dcfg = dcfg or {}
        local code = tostring(dcfg.Invite or ""):match("([%w%-_]+)/*$")
        if not code then return end
        local interval = math.max(tonumber(dcfg.Refresh) or 60, 30)
        local link = "https://discord.gg/" .. code
        W:AddTranslations({
            ["Online"] = "ออนไลน์", ["Offline"] = "ออฟไลน์", ["Members"] = "สมาชิก", ["Join"] = "เข้าร่วม",
            ["Updated"] = "อัปเดต", ["Discord unavailable"] = "ดึงข้อมูล Discord ไม่ได้",
            ["Invite link copied"] = "คัดลอกลิงก์เชิญแล้ว", ["Opening in Discord"] = "กำลังเปิดใน Discord",
        })

        local card = New("Frame", {
            Size = UDim2.new(1, 0, 0, 134), BackgroundColor3 = T.Card, BackgroundTransparency = 0.08, BorderSizePixel = 0,
            ClipsDescendants = true, LayoutOrder = tab:_ord(),
        }, tab.Content)
        Round(card, 24)
        Stroke(card, T.Stroke, 1, 0.3)

        local iconHost = New("Frame", {
            Position = UDim2.fromOffset(18, 16), Size = UDim2.fromOffset(60, 60), BackgroundColor3 = T.Card2,
            BorderSizePixel = 0
        }, card)
        Round(iconHost, 30)
        local initial = Label(iconHost, {
            Size = UDim2.fromScale(1, 1), Text = "D", Font = Enum.Font.GothamBold, TextSize = 22,
            TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = T.Dim
        })
        local nameL = Label(card, {
            Position = UDim2.fromOffset(92, 22), Size = UDim2.new(1, -204, 0, 20), Text = "Discord",
            Font = Enum.Font.GothamBold, TextSize = 14
        })
        Label(card, {
            Position = UDim2.fromOffset(92, 44), Size = UDim2.new(1, -204, 0, 14),
            Text = "discord.gg/" .. code, TextSize = 11.5, TextColor3 = T.Muted
        })

        local joinB = New("TextButton", {
            AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -18, 0, 18), Size = UDim2.fromOffset(88, 30),
            BorderSizePixel = 0, Text = "", AutoButtonColor = false,
        }, card)
        Round(joinB, 15)
        AccentGrad(joinB, 90)
        Interact(joinB)
        local jl = Label(joinB, {
            Size = UDim2.fromScale(1, 1), Text = "", TextXAlignment = Enum.TextXAlignment.Center,
            Font = Enum.Font.GothamBold, TextSize = 12.5, TextColor3 = WHITE
        })
        Themed(function() jl.TextColor3 = Ink(T.Accent) end)
        Loc("Join", "func", function(t) jl.Text = t end)

        local row = New("Frame", {
            Position = UDim2.fromOffset(18, 88), Size = UDim2.new(1, -36, 0, 16), BackgroundTransparency = 1
        }, card)
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 16),
            VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder
        }, row)
        local function stat(order)
            return Label(row, {
                Size = UDim2.fromOffset(0, 16), AutomaticSize = Enum.AutomaticSize.X, Text = "", RichText = true,
                TextSize = 12, TextColor3 = T.Dim, TextTruncate = Enum.TextTruncate.None, LayoutOrder = order,
            })
        end
        local lOn, lOff, lAll = stat(1), stat(2), stat(3)
        local lUp = Label(card, {
            AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -18, 0, 88),
            Size = UDim2.fromOffset(90, 16), TextXAlignment = Enum.TextXAlignment.Right, Text = "",
            TextSize = 10.5, TextColor3 = T.Muted
        })

        local track = New("Frame", {
            Position = UDim2.fromOffset(18, 114), Size = UDim2.new(1, -36, 0, 6), BackgroundColor3 = T.Card2,
            BorderSizePixel = 0
        }, card)
        Round(track, 3)
        local fill = New("Frame", {
            Size = UDim2.fromScale(0, 1), BackgroundColor3 = T.Ok, BorderSizePixel = 0
        }, track)
        Round(fill, 3)

        local info, failed, iconShown = nil, false, nil
        local function fmt(n)
            local s = tostring(math.floor(tonumber(n) or 0))
            local r = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
            return (r:gsub("^,", ""))
        end
        local function render()
            if info then
                local ok, off, dim = Hex(T.Ok), Hex(T.Muted), Hex(T.Dim)
                lOn.Text  = ('<font color="%s">●</font> %s <b>%s</b>'):format(ok, Tr("Online", "func"), fmt(info.online))
                lOff.Text = ('<font color="%s">●</font> %s <b>%s</b>'):format(off, Tr("Offline", "func"), fmt(math.max(info.total - info.online, 0)))
                lAll.Text = ('<font color="%s">●</font> %s <b>%s</b>'):format(dim, Tr("Members", "func"), fmt(info.total))
                lUp.Text = Tr("Updated", "func") .. " " .. info.at
                nameL.Text = info.name
                local r = info.total > 0 and math.clamp(info.online / info.total, 0, 1) or 0
                Tween(fill, 0.5, { Size = UDim2.fromScale(r, 1) })
            elseif failed then
                lOn.Text, lOff.Text, lAll.Text, lUp.Text = Tr("Discord unavailable", "func"), "", "", ""
            else
                lOn.Text, lOff.Text, lAll.Text, lUp.Text = "Loading...", "", "", ""
            end
        end
        render()
        table.insert(W.LangFns, render)
        Themed(function() Tween(fill, 0.01, { BackgroundColor3 = T.Ok }) end)

        local function httpGet(url)
            local ok, body = pcall(function() return game:HttpGet(url) end)
            if ok and type(body) == "string" and body ~= "" then return body end
            local req = (syn and syn.request) or http_request or request or (fluxus and fluxus.request)
            if req then
                local ok2, res = pcall(req, { Url = url, Method = "GET" })
                if ok2 and type(res) == "table" and res.Body and (res.StatusCode or 200) < 400 then return res.Body end
            end
        end
        local function refresh()
            local body = httpGet("https://discord.com/api/v10/invites/" .. code .. "?with_counts=true")
            local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
            if ok and type(data) == "table" and type(data.guild) == "table" then
                local g, p = data.guild, (type(data.profile) == "table" and data.profile or {})
                info = {
                    name = g.name or "Discord",
                    online = tonumber(data.approximate_presence_count) or tonumber(p.online_count) or 0,
                    total = tonumber(data.approximate_member_count) or tonumber(p.member_count) or 0,
                    at = os.date("%H:%M"),
                }
                failed = false
                if g.id and g.icon and iconShown ~= g.icon then
                    iconShown = g.icon
                    ApplyLogo(iconHost, function() initial.Visible = false end,
                        ("https://cdn.discordapp.com/icons/%s/%s.png?size=128"):format(g.id, g.icon), 0)
                end
            else
                failed = info == nil
            end
        end
        task.spawn(function()
            while card.Parent and not W.Unloaded do
                refresh()
                render()
                task.wait(failed and 15 or interval)
            end
        end)

        joinB.MouseButton1Click:Connect(function()
            task.spawn(function()
                local req = (syn and syn.request) or http_request or request or (fluxus and fluxus.request)
                local opened = false
                if req then
                    opened = pcall(function()
                        local r = req({
                            Url = "http://127.0.0.1:6463/rpc?v=1", Method = "POST",
                            Headers = {
                                ["Content-Type"] = "application/json", Origin = "https://discord.com"
                            },
                            Body = HttpService:JSONEncode({
                                cmd = "INVITE_BROWSER", args = { code = code },
                                nonce = HttpService:GenerateGUID(false)
                            }),
                        })
                        if type(r) == "table" and r.StatusCode and r.StatusCode >= 400 then error("rpc failed") end
                    end)
                end
                if opened then
                    W:Notify({
                        Title = "Discord", Content = "Opening in Discord", Type = "Success", Force = true
                    })
                    return
                end
                local fn = setclipboard or toclipboard
                if fn and pcall(fn, link) then
                    W:Notify({
                        Title = "Discord", Content = "Invite link copied", Type = "Success", Force = true
                    })
                else
                    W:Notify({ Title = "Discord", Content = link, Force = true, Duration = 6 })
                end
            end)
        end)
    end
    function W:BuildSettings(tab)
        local ap = tab:Group("Appearance", "Left")
        ap:Slider({
            Title = "UI Size", Min = 25, Max = 200, Step = 5, Default = 100, Suffix = "%",
            Flag = "UI.Scale", OnRelease = true,
            Callback = function(v) W:SetUIScale(v / 100) end,
        })
        ap:Dropdown({
            Title = "Quick size", Options = {
                "25%", "50%", "75%", "100%", "125%", "150%", "200%"
            }, Default = "100%",
            Callback = function(v) W:SetUIScale(tonumber((v:gsub("%%", ""))) / 100) end,
        })
        ap:Toggle({
            Title = "Auto-fit to screen", Desc = "Shrink UI automatically on small screens", Default = true, Flag = "UI.AutoFit",
            Callback = function(v) W.AutoFit = v W:Rescale() end,
        })
        ap:Dropdown({
            Title = "Accent color", Options = Flexozy.AccentNames, Default = W.AccentName, Flag = "UI.Accent",
            Callback = function(v) W:SetAccent(v) end,
        })
        ap:Slider({
            Title = "Window opacity", Min = 40, Max = 100, Step = 1, Default = 97, Suffix = "%", Flag = "UI.Opacity",
            Callback = function(v) W:SetOpacity(v / 100) end,
        })

        local lg = tab:Group("Language", "Left")
        lg:Dropdown({
            Title = "Language", Options = { "English", "ไทย" }, Default = W.Lang == "TH" and "ไทย" or "English", Flag = "UI.Lang",
            Callback = function(v) W:SetLanguage(v) end,
        })
        lg:Dropdown({
            Title = "Language scope", Options = { "All", "Tabs", "Functions" }, Default = W.LangScope, Flag = "UI.LangScope",
            Callback = function(v) W:SetLanguageScope(v) end,
        })
        lg:Label("All = everything, Tabs = tab names only, Functions = features only")

        local ab = tab:Group("About", "Left")
        ab:Label("Flexozy UI v" .. Flexozy.Version)
        local function keyText()
            return Tr("Toggle key", "func") .. ": " .. (W.Key == Enum.KeyCode.Unknown and Tr("None", "func") or W.Key.Name)
        end
        local keyLbl = ab:Label(keyText())
        table.insert(W.LangFns, function() keyLbl.Set(keyText()) end)

        local it = tab:Group("Interface", "Right")
        it:Toggle({
            Title = "Show FPS / MS pill", Desc = "FPS and ping bar at the top of the screen (click it to open/close the menu)", Default = W._pillPref, Flag = "UI.StatsPill",
            Callback = function(v) W:SetPillVisible(v) end,
        })
        it:Toggle({
            Title = "Notifications", Default = true, Flag = "UI.Notify",
            Callback = function(v) W.NotifyEnabled = v end,
        })
        it:Keybind({
            Title = "Toggle UI key", Default = W.Key, Flag = "UI.ToggleKey",
            Changed = function(k)
                W.Key = k
                keyLbl.Set(keyText())
            end,
        })
        it:Button({
            Title = "Unload UI", Desc = "Close and disconnect everything",
            Callback = function() W:Unload() end
        })

        local pr = tab:Group("Protection", "Right")
        pr:Toggle({
            Title = "Anti-AFK", Desc = "Prevents the 20-minute idle kick", Default = true, Flag = "UI.AntiAfk",
            Tooltip = "Simulates input so Roblox does not kick you for idling",
            Callback = function(v) W:SetAntiAfk(v) end,
        })
        pr:Toggle({
            Title = "Auto rejoin", Desc = "Rejoin automatically if disconnected or kicked", Default = false, Flag = "UI.AutoRejoin",
            Callback = function(v) W:SetAutoRejoin(v) end,
        })
        W:SetAntiAfk(true)

        local cf = tab:Group("Config", "Right", { Collapsible = true })
        cf:Toggle({
            Title = "Auto-save", Desc = "Save settings automatically", Default = W.AutoSave, Flag = "UI.AutoSave",
            Callback = function(v) W.AutoSave = v end,
        })
        local cfgDD, cfgInput
        local function refreshCfgs()
            local list = W:ListConfigs()
            cfgDD.Refresh(list, true)
            if table.find(list, W.ConfigName) then cfgDD.Set(W.ConfigName, true) end
            return list
        end
        local initialCfgs = W:ListConfigs()
        cfgDD = cf:Dropdown({
            Title = "Saved configs", Options = initialCfgs,
            Default = table.find(initialCfgs, W.ConfigName) and W.ConfigName or nil,
            Callback = function(v)
                if v and v ~= "" then
                    W.ConfigName = v
                    if cfgInput then cfgInput.Set(v, true) end
                end
            end,
        })
        cf:Button({
            Title = "Refresh list", Desc = "Reload saved configs",
            Callback = function()
                local list = refreshCfgs()
                W:Notify({
                    Title = "Config", Content = Tr("Saved configs", "ui") .. ": " .. tostring(#list), Force = true
                })
            end,
        })
        cfgInput = cf:Input({
            Title = "Config name", Placeholder = "default", Default = W.ConfigName,
            Callback = function(t)
                t = tostring(t):gsub("[^%w_%-]", "")
                if t == "" then t = "default" end
                W.ConfigName = t
                refreshCfgs()
            end,
        })
        cf:Button({
            Title = "Save config", Desc = "Save all values to a file",
            Callback = function()
                local ok, err = W:SaveConfig()
                if ok then refreshCfgs() end
                W:Notify({
                    Title = "Config",
                    Content = ok and (Tr("Saved", "ui") .. ": " .. W.ConfigName) or tostring(err),
                    Type = ok and "Success" or "Error", Force = true
                })
            end,
        })
        cf:Button({
            Title = "Load config", Desc = "Load values from the file",
            Callback = function()
                local ok, err = W:LoadConfig()
                W:Notify({
                    Title = "Config",
                    Content = ok and (Tr("Loaded", "ui") .. ": " .. W.ConfigName) or tostring(err),
                    Type = ok and "Success" or "Error", Force = true
                })
            end,
        })
        cf:Button({
            Title = "Reset UI settings", Desc = "Restore UI options to default",
            Callback = function()
                W:ResetSettings()
                W:Notify({ Title = "Config", Content = "UI settings reset", Force = true })
            end,
        })
    end

    -- toasts: bottom-center glass cards, same as the key system
    local toastHost = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -28),
        Size = UDim2.fromOffset(320, 400), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 50,
    }, Gui)
    New("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8),
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
    }, toastHost)
    local toastN, toasts = 0, {}
    function W:Notify(n)
        n = n or {}
        if not W.NotifyEnabled and not n.Force then return end
        local kind = n.Type
        local ink = kind == "Warning" and C(255, 214, 150) or (kind == "Error" and C(255, 140, 140) or T.Text)
        local ic = (kind == "Warning" or kind == "Error") and "warn" or (kind == "Success" and "check" or "info")
        local dur = n.Duration or 3
        playNotify(0.4)
        toastN += 1
        while #toasts >= 4 do
            local old = table.remove(toasts, 1)
            pcall(function() old:Destroy() end)
        end
        local slot = New("Frame", {
            Size = UDim2.fromOffset(300, 56), BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = toastN
        }, toastHost)
        table.insert(toasts, slot)
        local cg = New("CanvasGroup", {
            Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(0, 26),
            BackgroundColor3 = C(18, 18, 21), BackgroundTransparency = 0.06, BorderSizePixel = 0,
            GroupTransparency = 1,
        }, slot)
        Round(cg, 28)
        Rim(cg, { { 0, 0.78 }, { 0.5, 0.9 }, { 1, 0.74 } })
        local badge = New("Frame", {
            Position = UDim2.fromOffset(12, 12), Size = UDim2.fromOffset(32, 32),
            BackgroundColor3 = ink, BackgroundTransparency = 0.86, BorderSizePixel = 0,
        }, cg)
        Round(badge, 16)
        ToastIcon(badge, ic, 16, 8, 8, ink)
        Label(cg, {
            Position = UDim2.fromOffset(54, 10), Size = UDim2.fromOffset(232, 18),
            Text = Tr(n.Title or "Notice", "ui"), Font = Enum.Font.GothamBold, TextSize = 13
        })
        Label(cg, {
            Position = UDim2.fromOffset(54, 29), Size = UDim2.fromOffset(232, 16),
            Text = Tr(n.Content or "", "ui"), TextSize = 12, TextColor3 = T.Dim
        })
        Tween(cg, 0.42, { Position = UDim2.fromOffset(0, 0), GroupTransparency = 0 }, Enum.EasingStyle.Quint)
        task.delay(dur, function()
            if not (slot and slot.Parent) then return end
            local tw = Tween(cg, 0.35, {
                Position = UDim2.fromOffset(0, 14), GroupTransparency = 1
            }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
            tw.Completed:Connect(function()
                local idx = table.find(toasts, slot)
                if idx then table.remove(toasts, idx) end
                slot:Destroy()
            end)
        end)
    end
    function W:SetUIScale(p)
        p = math.clamp(tonumber(p) or 1, 0.25, 3)
        W.UserScale = p
        local s = W.Setters["UI.Scale"]
        if s then pcall(s, p * 100, true) end
        if W.Shown then
            Tween(Scale, 0.18, { Scale = TargetScale() }, Enum.EasingStyle.Quad)
        else
            Scale.Scale = TargetScale()
        end
    end
    function W:SetAccent(c)
        local col, nm = ToColor(c)
        if not col then return end
        T.Accent = col
        W.AccentName = nm or "Custom"
        for _, fn in ipairs(W.ThemeFns) do pcall(fn) end
        if nm and W.Setters["UI.Accent"] then pcall(W.Setters["UI.Accent"], nm, true) end
    end
    function W:SetOpacity(o)
        o = math.clamp(tonumber(o) or 1, 0.2, 1)
        Main.BackgroundTransparency = 1 - o
    end
    function W:Toggle(show)
        if show == nil then show = not W.Shown end
        if show == W.Shown then return end
        W.Shown = show
        if W._syncPill then W._syncPill() end
        local target = TargetScale()
        W._tok = (W._tok or 0) + 1
        local tok = W._tok
        if show then
            Scale.Scale = target * 0.88
            Main.Visible = true
            Tween(Scale, 0.32, { Scale = target }, Enum.EasingStyle.Back)
        else
            SetProfile(false)
            W._ddOpen = nil
            Tip.Visible = false
            Tween(Scale, 0.18, { Scale = target * 0.88 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            task.delay(0.18, function()
                if W._tok == tok and Gui.Parent then
                    Main.Visible = false
                    Scale.Scale = target
                end
            end)
        end
    end
    do
        local t = Scale.Scale
        Scale.Scale = t * 0.88
        Tween(Scale, 0.4, { Scale = t }, Enum.EasingStyle.Back)
    end

    local collapsed, savedPos = false, nil
    local function VP()
        local cam = workspace.CurrentCamera
        return cam and cam.ViewportSize or Vector2.new(size.X, size.Y)
    end
    local function Apply()
        local full = W.Maximized == true
        local w, h
        if full then local v = VP() w, h = v.X, v.Y else w, h = size.X, size.Y end
        if collapsed then h = HEADER end
        local goal = { Size = UDim2.fromOffset(w, h) }
        if full then
            goal.Position = UDim2.fromScale(0.5, 0.5)
        elseif savedPos then
            goal.Position = savedPos
            savedPos = nil
        end
        Tween(Main, 0.28, goal)
        Tween(Scale, 0.28, { Scale = TargetScale() }, Enum.EasingStyle.Quad)
        Tween(mainCorner, 0.28, { CornerRadius = UDim.new(0, full and 0 or 28) })
    end
    BtnMax.MouseButton1Click:Connect(function()
        local on = not W.Maximized
        if on then
            savedPos = Main.Position
            if collapsed then collapsed = false Body.Visible = true end
        end
        W.Maximized = on
        Apply()
    end)
    BtnMin.MouseButton1Click:Connect(function() W:Toggle(false) end)
    BtnClose.MouseButton1Click:Connect(function() W:Toggle(false) end)
    function W:Unload()
        if W.Unloaded then return end
        W.Unloaded = true
        if afkConn then pcall(function() afkConn:Disconnect() end) end
        if rejoinConn then pcall(function() rejoinConn:Disconnect() end) end
        for _, c in ipairs(W.Conns) do pcall(function() c:Disconnect() end) end
        table.clear(W.Conns)
        table.clear(W.Updaters)
        table.clear(W.ThemeFns)
        table.clear(W.Index)
        table.clear(W.Tips)
        if cfg.OnUnload then pcall(cfg.OnUnload) end
        if Gui then Gui:Destroy() end
    end
    W.Destroy = W.Unload
    -- top stats pill: status dot | FPS | MS | Hide/Open chip
    local PILL_W, PILL_H = 240, 40
    local MID = PILL_H / 2
    local pill = New("TextButton", {
        AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 14),
        Size = UDim2.fromOffset(PILL_W, PILL_H), BackgroundColor3 = C(16, 16, 19), BackgroundTransparency = 0.05,
        BorderSizePixel = 0, Text = "", AutoButtonColor = false, ClipsDescendants = true, ZIndex = 50,
    }, Gui)
    Round(pill, 20)
    local pillStroke = Rim(pill, { { 0, 0.6 }, { 0.5, 0.85 }, { 1, 0.58 } })
    Interact(pill, true)
    local pSheen = New("Frame", {
        Size = UDim2.new(1, 0, 0.6, 0), BackgroundColor3 = WHITE, BorderSizePixel = 0, Active = false, ZIndex = 50,
    }, pill)
    Round(pSheen, 20)
    New("UIGradient", {
        Rotation = 90,
        Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(1, 1) }),
    }, pSheen)
    pill.MouseEnter:Connect(function() Tween(pill, 0.2, { BackgroundColor3 = C(26, 26, 31) }) end)
    pill.MouseLeave:Connect(function() Tween(pill, 0.2, { BackgroundColor3 = C(16, 16, 19) }) end)

    local dotHalo = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(21, MID), Size = UDim2.fromOffset(8, 8),
        BackgroundColor3 = T.Ok, BackgroundTransparency = 0.6, BorderSizePixel = 0, ZIndex = 51,
    }, pill)
    Round(dotHalo, 999)
    local dot = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(21, MID), Size = UDim2.fromOffset(8, 8),
        BackgroundColor3 = T.Ok, BorderSizePixel = 0, ZIndex = 52,
    }, pill)
    Round(dot, 999)
    local function PillText(x, w)
        return Label(pill, {
            Position = UDim2.fromOffset(x, 0), Size = UDim2.fromOffset(w, PILL_H), RichText = true,
            TextSize = 14, Font = Enum.Font.GothamSemibold, TextTruncate = Enum.TextTruncate.None,
            Text = "", ZIndex = 52,
        })
    end
    local fpsTxt = PillText(38, 62)
    New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(106, MID), Size = UDim2.fromOffset(1, 16),
        BackgroundColor3 = WHITE, BackgroundTransparency = 0.84, BorderSizePixel = 0, ZIndex = 52,
    }, pill)
    local msTxt = PillText(118, 56)

    local chip = New("Frame", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(60, PILL_H - 12),
        BorderSizePixel = 0, ZIndex = 52,
    }, pill)
    Round(chip, 14)
    AccentGrad(chip, 90)
    local chipTxt = Label(chip, {
        Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.GothamBold,
        TextSize = 12.5, TextColor3 = WHITE, TextTruncate = Enum.TextTruncate.None, Text = "", ZIndex = 53,
    })
    local function chipText() chipTxt.Text = Tr(W.Shown and "Hide" or "Open", "func") end
    chipText()
    table.insert(W.LangFns, chipText)
    local function chipStyle(animate)
        local hidden = not W.Shown
        local bg = hidden and 0 or 0.86
        local col = hidden and Ink(T.Accent) or T.Text
        if animate then
            Tween(chip, 0.25, { BackgroundTransparency = bg })
            Tween(chipTxt, 0.25, { TextColor3 = col })
        else
            chip.BackgroundTransparency = bg
            chipTxt.TextColor3 = col
        end
    end
    Themed(function()
        chipStyle(false)
        pillStroke.Color = W.Shown and WHITE or T.Accent
    end)
    Conn(RunService.Heartbeat, function()
        if not pill.Visible then return end
        local ph = (tick() % 1.8) / 1.8
        local s = 8 + 10 * ph
        dotHalo.Size = UDim2.fromOffset(s, s)
        dotHalo.BackgroundTransparency = 0.55 + 0.45 * ph
    end)
    W.StatsPill = pill
    W._pillPref = cfg.StatsPill ~= false
    function W:SetPillVisible(v) W._pillPref = v and true or false W._syncPill() end
    function W._syncPill()
        local hidden = not W.Shown
        pill.Visible = W._pillPref or hidden
        pillStroke.Color = hidden and T.Accent or WHITE
        chipText()
        chipStyle(true)
    end
    local pillMoved = MakeDraggable(pill, pill, Conn)
    pill.MouseButton1Click:Connect(function()
        if pillMoved() then return end
        W:Toggle()
    end)
    W._syncPill()
    local frames, acc = 0, 0
    Conn(RunService.Heartbeat, function(dt)
        frames += 1
        acc += dt
        if acc >= 0.25 then
            local fps = math.floor(frames / acc + 0.5)
            frames, acc = 0, 0
            local ok, ping = pcall(function() return math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
            ping = ok and ping or nil
            local base = T.Accent:Lerp(WHITE, 0.3)
            local fpsCol = fps < 25 and T.Danger or (fps < 45 and T.Warn or base)
            local pingCol = (not ping) and base or (ping > 150 and T.Danger or (ping > 90 and T.Warn or base))
            local hx, hp = Hex(fpsCol), Hex(pingCol)
            fpsTxt.Text = ('<font color="%s"><b>%d</b></font> <font color="#9a9eab" size="11">FPS</font>'):format(hx, fps)
            msTxt.Text = ('<font color="%s"><b>%s</b></font> <font color="#9a9eab" size="11">MS</font>'):format(hp, ping and tostring(ping) or "-")
            local health = (fps < 25 or (ping and ping > 150)) and T.Danger
                or ((fps < 45 or (ping and ping > 90)) and T.Warn or T.Ok)
            dot.BackgroundColor3 = health
            dotHalo.BackgroundColor3 = health
            for _, fn in ipairs(W.Updaters) do pcall(fn, fps, ping) end
        end
    end)
    function W:CheckUpdate(url, current)
        url = url or cfg.UpdateUrl
        if not url or url == "" then return end
        task.spawn(function()
            local ok, body = pcall(function() return game:HttpGet(url) end)
            if not ok or type(body) ~= "string" then return end
            local latest = body:match("%d+%.%d+%.%d+")
            current = current or cfg.ScriptVersion or Flexozy.Version
            if not latest or W.Unloaded then return end
            local function num(v)
                local a, b, c = v:match("(%d+)%.(%d+)%.(%d+)")
                return (tonumber(a) or 0) * 1e6 + (tonumber(b) or 0) * 1e3 + (tonumber(c) or 0)
            end
            if num(latest) > num(current) then
                W:Notify({
                    Title = "Update available", Content = "v" .. current .. " -> v" .. latest,
                    Force = true, Duration = 8,
                })
            end
        end)
    end
    if cfg.UpdateUrl then W:CheckUpdate(cfg.UpdateUrl) end
    Conn(UIS.InputBegan, function(i, gpe)
        if gpe or W.Listening then return end
        if i.UserInputType == Enum.UserInputType.Keyboard and W.Key ~= Enum.KeyCode.Unknown and i.KeyCode == W.Key then
            W:Toggle()
        end
    end)
    return W
end
pcall(function() if getgenv then getgenv().Flexozy = Flexozy end end)
return Flexozy

end)()

local function onWindowUnload()
    runToken = nil
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    table.clear(conns)
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if hrp and extra.freeze then hrp.Anchored = false end
    if extra.fov ~= 70 and Workspace.CurrentCamera then Workspace.CurrentCamera.FieldOfView = 70 end
    if extra.gravity then Workspace.Gravity = extra.gravity end
    if extra.zoom then LP.CameraMaxZoomDistance = extra.zoom end
    extra.gravity, extra.zoom, extra.fly = nil, nil, false
    extra.breathe, extra.lava = false, false
    extra.instant, extra.unstuck = false, false
    restoreLava()
    local char = LP.Character
    for _, d in ipairs(char and char:GetDescendants() or {}) do
        local n = d.Name:lower()
        if d:IsA("LocalScript") and (n:find("oxygen") or n:find("gas") or n:find("temperature")) then d.Disabled = false end
    end
    extra.freeze, extra.esp, extra.fov = false, false, 70
    clearEsp()
    destroyWaterPlatform()
    State.AutoFish, State.AutoCast, State.AutoShake = false, false, false
    State.AutoReel, State.AutoEquipRod, State.AutoSell = false, false, false
    State.InfJump, State.Noclip, State.WalkOnWater, State.Fullbright = false, false, false, false
end

-- โลโก้ NOIR HUB (PNG 128x128 เข้ารหัส base64)
local NOIR_LOGO_B64 = [[
iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAAo0klEQVR42u1deXwURfb/VnXPTE6SkBDkSIAESDhilCPcwgIrCCri
ASIgKm5U9LM/L0BcNV6wCgKyrru4iquIKIpyCC5+QAQhoAGRAHKoEbkiIRBIQo6Znun3+8Ou3p5OzySThDCBrc+nP4GZ6e6q9771
3rdeVb1iaIQlKyuLb9q0iW/evJkAeMTnkiQhMjISZ8+ebbZ3797EHTt2JB87diz53LlzCSUlJS0rKyuvKC4udqiqGsMYC3W73WCM
QZIkEFEF5/xsdHS0U5blkxEREfmxsbHH2rRpk9e3b9+81NTUozExMYWlpaXweDzG6kgDBw5kgwYNUp977jm1scmSNSalP/fccxyA
W3xmt9vhdDqjPv744845OTk9Tpw40bOgoKBzYWFh4vnz52PPnz/PKyoqoCgKXC4XiKjG77PZbLDb7QgPD0dkZKQaHh5+Jj4+/mjL
li33JyUl7ejXr9/OoUOH7nc4HMUul8t4q5yVldVowMAaQf0krZcTAISFhWHhwoVdv/rqq6G//vrrkIKCgp5FRUXNS0tLUVZWZr5f
FfcBAGOMGf+aC2kIIW+kMADc+LuIiAhER0cjLi6uoFWrVjs6der05ejRozcMGzZs3/nz5/X7Bg4cKG3atMnDGCP8rwRUuKZ4AIDD
4cAjjzySPmjQoGfat2//bXx8vCckJIQ05ZKmaAWAwhjzcM5Vxhhpgq/TJZ6jPdMj3mMAF4WFhVHr1q09PXv2/HbixInPfPLJJ+lh
YWFebiIrK4v/T60BKJ4xhqysrLi0tLTMxMTEr6OiolRJkozKURhjbsaYWlNFC2X6uwIBhgYKtwYIAkB2u51atmypdu/e/euxY8dm
lpSUxBkMjmS2Jv8rForv0aNH1+bNm8+PjIwskGXZrHQPY0ytRjEkSRLJskySJJEkSQEp13i/eEZ192tA9BjBEBISQgkJCQX9+/ef
P3PmzK6yLAcdEFgQvJ8LJh8eHn6lqqqPqao6zul02rTfeAxCq4oczsEYA2MMqqpCVX1zL0mS4HA44HA4YLfbIUkSVFWFoihwOp1w
Op1QFMVvhSVJ0t9FRJbEUuvxHu07iXOO6OhoJS4u7oOUlJS5a9eu3aPVUzLzlMsJAJJB8WmVlZWPE9E4VVWF4t3ab5hZuIwxcM7h
8XiqKCAyMhKJiYlo3749UlNTkZycjBYtWiAuLg7R0dGIjIyE3W6HzWaDLMteACgvL0dpaSkKCwtRUFCAo0eP4scff0ReXh5++eUX
/Pbbb5aAAKADwgIMREQeALJGYpVmzZp9kJGR8cry5cv3CpAYh7OXOgC4gaHHM8b+whi7T1VVh6HHc3PdOOfgnMPtdns9LCEhAT17
9kTv3r3Rs2dPdOjQAS1atADn9Wthi4uL8euvvyI3Nxfbtm3DN998gx9++MGrPv7AoAFBFZYsIiLC2axZszeGDRs2c+HChadMcrlk
i2xQ6GRJko4b/KjbyKyFP5ckiTjnXp9169aNnnrqKfr666+ptLSUrIqiKORyucjlcpGiKOR2u/XL4/FUuYzfm+/1eDxVnq+qKh04
cID+9a9/0Y033kjR0dFenECWZV+8QdXaSowxioyMPJ6YmDhZgMcoo0up6GNpu93eSZblL4zEzpfijZ917tyZsrKyaNeuXT6VLZTl
8XhIVdV6vQRIBDBUVfWqw4kTJ2jx4sV0/fXXk8Ph0OttBrDF0JU45xQZGflFmzZtOhmsJLtUlP9faMvyQwBKquvxxl40atQo+uyz
z6iystKr9xkVXt/KruklAKEoihcYDhw4QM888wy1bdu2pkBwa+0tCQ0NfchKdo3d5McxxpYbTKLbLAij4sPCwigzM5Nyc3O9BOty
uXQTfrGU7s9CiPqJUlxcTIsWLaL09HSvdvpwDbpbsNlsyyMiIuIau0uQtV4/AMDPvsw951zvGXa7ne677z46dOiQLkThk4NR6dVZ
BiNwFy9eTF26dLEEvNktaEGpnwEMaIwgEPF7cM7vMwRGFHODjUGeW265xavHC+LWWJTuzyqIUlFRQa+++ipdccUVXkErCyAo2veK
LMv3GdxB0PMCI3l52YBqj7nXCzPYuXNnWr16dRUz35gVbwUEI0/Iz8+nzMxMy45guDwARJj7ZV8TU8GmfGGu3vdl8kVjGWP0xBNP
0Pnz5y+ZHh+oRfjyyy8pLS2tSqewcgmSJL1vcAU8WJUfDmC1VnmXmeEL5aemptLGjRu9zP2lrHh/QCgtLaUHH3ywOm4gZLlak3FQ
gUBUJArANl/KF+ieMGECnT17Vjf3jYnc1fdldAuffvopxcbG+nMJLk2O2zRZBwUIhM8PA7DdiuwJksMYo3nz5ln2+mAd2jW0NTh0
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
RU5ErkJggg==]]

local function noirLogo()
    if not (writefile and getcustomasset) then return nil end
    local abc = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local out, acc, bits = {}, 0, 0
    for ch in NOIR_LOGO_B64:gmatch("[%w%+/]") do
        acc = acc * 64 + (abc:find(ch, 1, true) - 1)
        bits = bits + 6
        if bits >= 8 then
            bits = bits - 8
            local div = 2 ^ bits
            table.insert(out, string.char(math.floor(acc / div)))
            acc = acc % div
        end
    end
    local ok = pcall(writefile, "noirhub_logo.png", table.concat(out))
    return ok and "noirhub_logo.png" or nil
end

Window = Flexozy:CreateWindow({
    Title = "NOIR HUB",
    SubTitle = "Fisch Script",
    Monogram = "N",
    Logo = noirLogo(),
    Accent = "Silver",
    Language = "TH",
    Size = Vector2.new(720, 520),
    ToggleKey = Enum.KeyCode.RightControl,
    Folder = "FischFlexozy",
    OnUnload = onWindowUnload,
})

buildFischUI(Window)
runToken = HttpService:GenerateGUID(false)
startLoops(runToken)
