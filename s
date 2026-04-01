-- JOMHUB V2 : MOBILE OPTIMIZED VERSION (BASE UI TEMPLATE)
local Illll1I1I111 = game:GetService("Players")
local l1I1I1llllIl = game:GetService("TweenService")
local I1I1IlIIl1lI = game:GetService("UserInputService")
local Ill111lllII1 = game:GetService("CoreGui")
local Il11lI11Ill1 = game:GetService("RunService")
local llIll1llI1lI = game:GetService("HttpService")
local llll1Il11Ill = game:GetService("ReplicatedStorage")
local III1lI111lIl = game:GetService("Workspace")
local ll1Il11llIl1 = game:GetService("VirtualUser")

local l11I11Il111I = (syn and syn.request) or (http and http.request) or http_request or (fluxus and fluxus.request) or l11I11Il111I

local IIlllllIlll1 = Illll1I1I111.LocalPlayer
while not IIlllllIlll1 do task.wait(); IIlllllIlll1 = Illll1I1I111.LocalPlayer end

IIlllllIlll1.Idled:Connect(function()
    ll1Il11llIl1:CaptureController()
    ll1Il11llIl1:ClickButton2(Vector2.new())
end)

-- Auto Reconnect on Disconnect/Kick
task.spawn(function()
    local IIIllI1IIIl1 = Ill111lllII1:WaitForChild("RobloxPromptGui", 10)
    if IIIllI1IIIl1 then
        local IIIIll1II1I1 = IIIllI1IIIl1:WaitForChild("promptOverlay", 10)
        if IIIIll1II1I1 then
            IIIIll1II1I1.ChildAdded:Connect(function(child)
                if child.Name == "ErrorPrompt" then
                    task.wait(3)
                    game:GetService("TeleportService"):Teleport(game.PlaceId, IIlllllIlll1)
                end
            end)
        end
    end
end)

local IIlIIl1II1l1, ll11Il11l11l

local function ServerHop()
    task.spawn(function()
        math.randomseed(tick())
        
        -- Save state before hopping so settings carry over to the next server
        if ll11Il11l11l then ll11Il11l11l() end
        task.wait(0.5) -- Buffer to ensure config is fully written to disk before network requests
        
        local IIlIIll111I1
        local I11111l111lI = 0
        
        -- More robust server fetching with retries and proxy fallback
        while not IIlIIll111I1 and I11111l111lI < 2 do
            local llll1IIIIIIl = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
            if I11111l111lI == 1 then
                llll1IIIIIIl = "https://games.roproxy.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100" -- Fallback proxy
            end
            
            local Il1l11lII11I, IIl1lllll1ll
            if l11I11Il111I then
                Il1l11lII11I, IIl1lllll1ll = pcall(l11I11Il111I, {Url = llll1IIIIIIl, Method = "GET"})
            elseif game.HttpGet then
                Il1l11lII11I, IIl1lllll1ll = pcall(game.HttpGet, game, llll1IIIIIIl, true)
            else
                break -- No HTTP method available
            end
            
            if Il1l11lII11I and IIl1lllll1ll then
                local ll1l1I1lI1ll = (type(IIl1lllll1ll) == "table") and IIl1lllll1ll.Body or IIl1lllll1ll
                if ll1l1I1lI1ll and type(ll1l1I1lI1ll) == "string" then
                    local III1l1lIIll1, IlIll11IlI1I = pcall(llIll1llI1lI.JSONDecode, llIll1llI1lI, ll1l1I1lI1ll)
                    if III1l1lIIll1 and IlIll11IlI1I and IlIll11IlI1I.data then
                        IIlIIll111I1 = IlIll11IlI1I.data
                    end
                end
            end
            I11111l111lI = I11111l111lI + 1
            if not IIlIIll111I1 then task.wait(0.5) end
        end
        
        if IIlIIll111I1 and #IIlIIll111I1 > 0 then
            local IllIll1I11ll = {}
            for _, server in ipairs(IIlIIll111I1) do
                if type(server) == "table" and server.id ~= game.JobId and server.playing < server.maxPlayers then
                    table.insert(IllIll1I11ll, server)
                end
            end
            
            if #IllIll1I11ll > 0 then
                -- Shuffle the list to ensure randomness
                for i = #IllIll1I11ll, 2, -1 do
                    local III1IIllIIlI = math.random(1, i)
                    IllIll1I11ll[i], IllIll1I11ll[III1IIllIIlI] = IllIll1I11ll[III1IIllIIlI], IllIll1I11ll[i]
                end
                
                -- Try to teleport to the first valid server from the shuffled list
                pcall(function()
                    game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, IllIll1I11ll[1].id, IIlllllIlll1)
                end)
                task.wait(3) -- Give teleport time to process
                return -- Exit function after initiating teleport
            end
        end
        
        print("[JOMHUB] Server Hop failed: Could not retrieve a valid server list.")
    end)
end

_G.JomHub_BossPity = _G.JomHub_BossPity or 0

if readfile and isfile and isfile("JomHUB_Configs/JomHubMobile_Pity.txt") then
    local Ill1I11IIIlI = tonumber(readfile("JomHUB_Configs/JomHubMobile_Pity.txt"))
    if Ill1I11IIIlI then _G.JomHub_BossPity = Ill1I11IIIlI end
end

local lIlllll1Il11 = nil

local function updatePity(val)
    _G.JomHub_BossPity = val
    if lIlllll1Il11 then lIlllll1Il11.Text = "Current Pity: " .. _G.JomHub_BossPity .. "/25" end
    if writefile then if not isfolder("JomHUB_Configs") then pcall(makefolder, "JomHUB_Configs") end; pcall(function() writefile("JomHUB_Configs/JomHubMobile_Pity.txt", tostring(val)) end) end
end

-- STATE & SETTINGS
IIlIIl1II1l1 = {
    AutoLevelActive = false,
    AutoFarmActive = false,
    selectedMob = "None",
    lastPortal = "",
    AutoBossActive = false,
    AutoAllBossActive = false,
    autoHopAllBosses = false,
    selectedBoss = "None",
    farmPos = "Behind",
    farmDistance = 10,
    autoMelee = true,
    autoSword = false,
    autoFruit = false,
    autoSkills = {},
    autoMeleeSkills = {},
    autoSwordSkills = {},
    autoFruitSkills = {},
    lastAutoQuest = "",
    autoDungeon = false,
    dungeonType = "CidDungeon",
    dungeonDiff = "Easy",
    dungeonPos = "Behind",
    autoInfiniteTower = false,
    infiniteTowerPos = "Behind",
    autoFarmTitle = false,
    selectedTitle = "None",
    hopForTitle = false,
    autoSummon = false,
    summonTargets = {},
    summonDiff = "Normal",
    autoFarmItems = false,
    itemFarmDuration = 60,
    farmCommon = {},
    farmRare = {},
    farmEpic = {},
    farmLegendary = {},
    farmMythical = {},
    farmSecret = {},
    pityBuilderBosses = {},
    pitySummonBoss = "None",
    pitySummonDiff = "Normal",
    autoSummonPity = false,
    autoHopPity = false,
    afkModeActive = false,
    afkIslands = {}
}

local I111ll1I111l = {
    ["Starter"] = "StarterIsland", ["Jungle"] = "JungleIsland", ["Desert"] = "DesertIsland",
    ["Snow"] = "SnowIsland", ["Shibuya"] = "ShibuyaStation", ["HollowIsland"] = "HollowIsland",
    ["Shinjuku"] = "ShinjukuIsland", ["Slime"] = "SlimeIsland", ["Academy"] = "AcademyIsland",
    ["Judgement"] = "JudgementIsland", ["SoulDominion"] = "SoulDominionIsland", ["Ninja"] = "NinjaIsland",
    ["Lawless"] = "LawlessIsland", ["Boss"] = "BossIsland", ["Sailor"] = "SailorIsland", ["Valentine"] = "ValentineIsland"
}
    
local function mergeConfig(dst, src)
    for k, v in pairs(src) do
        if type(v) == "table" and type(dst[k]) == "table" then mergeConfig(dst[k], v) else dst[k] = v end
    end
end

if readfile and isfile and isfolder then
    if isfile("JomHUB_Configs/JomHubMobile_Save.json") then
        local Il1l11lII11I, IlIll11IlI1I = pcall(function() return llIll1llI1lI:JSONDecode(readfile("JomHUB_Configs/JomHubMobile_Save.json")) end)
        if Il1l11lII11I and type(IlIll11IlI1I) == "table" then 
            local IIlII1I1lI1I = tonumber(IlIll11IlI1I.lastSavedTime) or 0
            if os.time() - IIlII1I1lI1I < 3600 then -- 1 hour expiry to support long dungeons
                mergeConfig(IIlIIl1II1l1, IlIll11IlI1I)
            else
                if writefile then pcall(writefile, "JomHUB_Configs/JomHubMobile_Save.json", "") end
            end
        end
    end
end

local lII1IIIIII1I = {}
local l11Ill1l1l1I = {}
local l111lI1lIIII = llll1Il11Ill:WaitForChild("Remotes", 5)
local l1111Il1I1I1 = l111lI1lIIII and l111lI1lIIII:FindFirstChild("UpdateInventory")
local I1IlllI1l1ll = l111lI1lIIII and l111lI1lIIII:FindFirstChild("RequestInventory")
local l1lIlIl1I1Il = l111lI1lIIII and l111lI1lIIII:FindFirstChild("GetTitlesData")

if l1111Il1I1I1 then
    l1111Il1I1I1.OnClientEvent:Connect(function(action, IlIll11IlI1I)
        if action == "Items" and type(IlIll11IlI1I) == "table" then
            local lll1IIllI1I1 = {}
            for _, item in ipairs(IlIll11IlI1I) do
                if type(item) == "table" and item.name then
                    lll1IIllI1I1[item.name] = item.quantity or 1
                end
            end
            lII1IIIIII1I = lll1IIllI1I1
        end
    end)
end

task.spawn(function()
    while task.wait(10) do
        if I1IlllI1l1ll then pcall(function() I1IlllI1l1ll:FireServer() end) end
        if l1lIlIl1I1Il and IIlIIl1II1l1.autoFarmTitle then
            pcall(function()
                local ll11III11Il1 = l1lIlIl1I1Il:InvokeServer(false)
                local IlIll11IlI1I = (type(ll11III11Il1) == "table" and type(ll11III11Il1[1]) == "table") and ll11III11Il1[1] or ll11III11Il1
                if type(IlIll11IlI1I) == "table" and IlIll11IlI1I.unlocked then
                    local lll1IIllI1I1 = {}
                    for _, title in ipairs(IlIll11IlI1I.unlocked) do
                        lll1IIllI1I1[title] = true
                    end
                    l11Ill1l1l1I = lll1IIllI1I1
                end
            end)
        end
    end
end)

local function getUiParent()
    local Il1l11lII11I, I1lIlIII1l1l = pcall(function() return gethui() end)
    if not Il1l11lII11I or not I1lIlIII1l1l then Il1l11lII11I, I1lIlIII1l1l = pcall(function() return Ill111lllII1 end) end
    if not Il1l11lII11I or not I1lIlIII1l1l then I1lIlIII1l1l = Illll1I1I111.LocalPlayer:WaitForChild("PlayerGui") end
    return I1lIlIII1l1l
end

local lIlII111I1Il = getUiParent()
if lIlII111I1Il:FindFirstChild("JomHubMobile") then
    lIlII111I1Il.JomHubMobile:Destroy()
end

local IllII11111Il = Instance.new("ScreenGui")
IllII11111Il.Name = "JomHubMobile"
IllII11111Il.ResetOnSpawn = false
IllII11111Il.ZIndexBehavior = Enum.ZIndexBehavior.Global
IllII11111Il.Parent = lIlII111I1Il

-- Mobile Responsive Colors
local IlI1l1llIlIl = {
    BG = Color3.fromRGB(5, 8, 14),
    TopBar = Color3.fromRGB(10, 15, 24),
    TabBG = Color3.fromRGB(8, 12, 18),
    ElementBG = Color3.fromRGB(15, 20, 30),
    ElementHover = Color3.fromRGB(25, 35, 50),
    Accent = Color3.fromRGB(45, 120, 255),
    Text = Color3.fromRGB(220, 230, 255),
    Muted = Color3.fromRGB(100, 120, 150)
}

local function round(I1lIlIII1l1l, radius)
    local Il1I1I1II11l = Instance.new("UICorner")
    Il1I1I1II11l.CornerRadius = UDim.new(0, radius)
    Il1I1I1II11l.Parent = I1lIlIII1l1l
end

local function createLabel(I1lIlIII1l1l, text, align, font, size, color)
    local Il11IIll1Ill = Instance.new("TextLabel")
    Il11IIll1Ill.BackgroundTransparency = 1
    Il11IIll1Ill.Text = text
    Il11IIll1Ill.Font = font
    Il11IIll1Ill.TextSize = size
    Il11IIll1Ill.TextColor3 = color
    Il11IIll1Ill.TextXAlignment = align
    Il11IIll1Ill.Parent = I1lIlIII1l1l
    return Il11IIll1Ill
end

-- Floating Open/Close Button (Touch Friendly)
local l1IIl11I111I = Instance.new("TextButton")
l1IIl11I111I.Size = UDim2.new(0, 50, 0, 50)
l1IIl11I111I.Position = UDim2.new(1, -65, 0.15, 0)
l1IIl11I111I.BackgroundColor3 = IlI1l1llIlIl.TopBar
l1IIl11I111I.Text = "JOM"
l1IIl11I111I.TextColor3 = IlI1l1llIlIl.Accent
l1IIl11I111I.Font = Enum.Font.GothamBold
l1IIl11I111I.TextSize = 14
l1IIl11I111I.BorderSizePixel = 0
l1IIl11I111I.Visible = false
l1IIl11I111I.Parent = IllII11111Il
local IIIlll1III1l = Instance.new("UIStroke")
IIIlll1III1l.Color = IlI1l1llIlIl.Accent
IIIlll1III1l.Thickness = 2
IIIlll1III1l.Parent = l1IIl11I111I

-- Make Open Button Draggable
local l1lllI111111, l1I111I1l1lI, llIIl1I1I1lI
l1IIl11I111I.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        l1lllI111111 = true; l1I111I1l1lI = input.Position; llIIl1I1I1lI = l1IIl11I111I.Position
    end
end)
I1I1IlIIl1lI.InputChanged:Connect(function(input)
    if l1lllI111111 and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local Il1l1lll1l1l = input.Position - l1I111I1l1lI
        l1IIl11I111I.Position = UDim2.new(llIIl1I1I1lI.X.Scale, llIIl1I1I1lI.X.Offset + Il1l1lll1l1l.X, llIIl1I1I1lI.Y.Scale, llIIl1I1I1lI.Y.Offset + Il1l1lll1l1l.Y)
    end
end)
I1I1IlIIl1lI.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then l1lllI111111 = false end
end)

local lIIlIllIl1lI = Instance.new("Frame")
local I1I1Il1I1ll1 = workspace.CurrentCamera
local l1IllI1l1III = I1I1Il1I1ll1 and I1I1Il1I1ll1.ViewportSize or Vector2.new(800, 600)
local Ill1l1I1ll1l = math.min(math.max(l1IllI1l1III.X * 0.75, 300), 560)
local l1lIl11l1ll1 = math.min(math.max(l1IllI1l1III.Y * 0.65, 280), 420)
lIIlIllIl1lI.Size = UDim2.new(0, Ill1l1I1ll1l, 0, l1lIl11l1ll1)
lIIlIllIl1lI.Position = UDim2.new(0.5, 0, 0.5, 0)
lIIlIllIl1lI.AnchorPoint = Vector2.new(0.5, 0.5)
lIIlIllIl1lI.BackgroundColor3 = IlI1l1llIlIl.BG
lIIlIllIl1lI.BackgroundTransparency = 0.15
lIIlIllIl1lI.Visible = false
lIIlIllIl1lI.ClipsDescendants = true
lIIlIllIl1lI.Parent = IllII11111Il

local IIIlllIll1lI = Instance.new("UIStroke")
IIIlllIll1lI.Thickness = 2
IIIlllIll1lI.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
IIIlllIll1lI.Parent = lIIlIllIl1lI

-- Constraints to ensure it doesn't stretch or shrink improperly
local II1I1l1lIlIl = Instance.new("UISizeConstraint")
II1I1l1lIlIl.MinSize = Vector2.new(280, 260)
II1I1l1lIlIl.MaxSize = Vector2.new(560, 420)
II1I1l1lIlIl.Parent = lIIlIllIl1lI

local lllIIllIlII1 = Instance.new("Frame")
lllIIllIlII1.Size = UDim2.new(1, 0, 0, 45)
lllIIllIlII1.BackgroundColor3 = IlI1l1llIlIl.TopBar
lllIIllIlII1.BackgroundTransparency = 0.15
lllIIllIlII1.Parent = lIIlIllIl1lI
local II1IIll11IIl = createLabel(lllIIllIlII1, " [ SYSTEM ] JOMHUB", Enum.TextXAlignment.Left, Enum.Font.GothamBold, 14, IlI1l1llIlIl.Accent)
II1IIll11IIl.Size = UDim2.new(1, -15, 1, 0)
II1IIll11IIl.Position = UDim2.new(0, 15, 0, 0)

_G.ActiveRGBToggles = {}

-- Moves RGB loop under the Title definition so the Title string cycles RGB
task.spawn(function()
    local llIIIlIIl1l1 = 0
    while IllII11111Il.Parent do
        llIIIlIIl1l1 = llIIIlIIl1l1 + 0.005
        if llIIIlIIl1l1 > 1 then llIIIlIIl1l1 = 0 end
        local ll1ll111IIIl = Color3.fromHSV(llIIIlIIl1l1, 1, 1)
        if IIIlllIll1lI.Parent then IIIlllIll1lI.Color = ll1ll111IIIl end
        if IIIlll1III1l.Parent then IIIlll1III1l.Color = ll1ll111IIIl end
        if II1IIll11IIl.Parent then II1IIll11IIl.TextColor3 = ll1ll111IIIl end
        for switchFrame, _ in pairs(_G.ActiveRGBToggles) do
            if switchFrame.Parent then switchFrame.BackgroundColor3 = ll1ll111IIIl
            else _G.ActiveRGBToggles[switchFrame] = nil end
        end
        task.wait(0.03)
    end
end)

local II1lI11l1I11 = Instance.new("ScrollingFrame")
II1lI11l1I11.Size = UDim2.new(1, 0, 0, 40)
II1lI11l1I11.Position = UDim2.new(0, 0, 0, 45)
II1lI11l1I11.BackgroundColor3 = IlI1l1llIlIl.TabBG
II1lI11l1I11.ScrollBarThickness = 0
II1lI11l1I11.CanvasSize = UDim2.new(0, 0, 0, 0)
II1lI11l1I11.AutomaticCanvasSize = Enum.AutomaticSize.X
II1lI11l1I11.Parent = lIIlIllIl1lI

local I1IIl1II11Il = Instance.new("UIListLayout")
I1IIl1II11Il.FillDirection = Enum.FillDirection.Horizontal
I1IIl1II11Il.SortOrder = Enum.SortOrder.LayoutOrder
I1IIl1II11Il.Padding = UDim.new(0, 5)
I1IIl1II11Il.Parent = II1lI11l1I11

local lI1l11I1l1ll = Instance.new("UIPadding")
lI1l11I1l1ll.PaddingLeft = UDim.new(0, 10)
lI1l11I1l1ll.PaddingRight = UDim.new(0, 10)
lI1l11I1l1ll.PaddingTop = UDim.new(0, 5)
lI1l11I1l1ll.PaddingBottom = UDim.new(0, 5)
lI1l11I1l1ll.Parent = II1lI11l1I11

local l11IIlI1I1lI = Instance.new("Frame")
l11IIlI1I1lI.Size = UDim2.new(1, 0, 1, -85)
l11IIlI1I1lI.Position = UDim2.new(0, 0, 0, 85)
l11IIlI1I1lI.BackgroundTransparency = 1
l11IIlI1I1lI.Parent = lIIlIllIl1lI

l1IIl11I111I.Activated:Connect(function()
    lIIlIllIl1lI.Visible = not lIIlIllIl1lI.Visible
    l1IIl11I111I.BackgroundTransparency = lIIlIllIl1lI.Visible and 0.5 or 0
end)

-- Make Topbar Draggable
local IIIlI1II1llI, IlIIlllIIIll, II111l1111I1
lllIIllIlII1.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        IIIlI1II1llI = true; IlIIlllIIIll = input.Position; II111l1111I1 = lIIlIllIl1lI.Position
    end
end)
I1I1IlIIl1lI.InputChanged:Connect(function(input)
    if IIIlI1II1llI and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local Il1l1lll1l1l = input.Position - IlIIlllIIIll
        lIIlIllIl1lI.Position = UDim2.new(II111l1111I1.X.Scale, II111l1111I1.X.Offset + Il1l1lll1l1l.X, II111l1111I1.Y.Scale, II111l1111I1.Y.Offset + Il1l1lll1l1l.Y)
    end
end)
I1I1IlIIl1lI.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then IIIlI1II1llI = false end
end)

lIIlIllIl1lI:GetPropertyChangedSignal("Position"):Connect(function()
    if _G.ActiveDropdownContainer and _G.ActiveDropdownContainer.Visible and _G.ActiveDropdownButton then
        local IlII1l1lIl1I = _G.ActiveDropdownButton
        local II1111lllIIl = _G.ActiveDropdownContainer
        local lI11IIIl1lII = II1111lllIIl.Size.Y.Offset
        local I11I11lIl1Il = IlII1l1lIl1I.AbsolutePosition.X
        local llll11l1I1lI = IlII1l1lIl1I.AbsolutePosition.Y + IlII1l1lIl1I.AbsoluteSize.Y
        if (IlII1l1lIl1I.AbsolutePosition.Y + IlII1l1lIl1I.AbsoluteSize.Y + lI11IIIl1lII) > IllII11111Il.AbsoluteSize.Y then
            llll11l1I1lI = IlII1l1lIl1I.AbsolutePosition.Y - lI11IIIl1lII
        end
        II1111lllIIl.Position = UDim2.new(0, I11I11lIl1Il, 0, llll11l1I1lI)
    end
end)

-- UI Library Setup
local llIIllIllI1l = {}
local l11lI1Illl1I = {}
local I11l1lII11lI = nil
local l111IIIllIII = nil

function llIIllIllI1l:CreateTab(name)
    local lII11lIll1II = Instance.new("TextButton")
    lII11lIll1II.Size = UDim2.new(0, 100, 1, 0)
    lII11lIll1II.BackgroundColor3 = IlI1l1llIlIl.ElementBG
    lII11lIll1II.Text = name
    lII11lIll1II.TextColor3 = IlI1l1llIlIl.Muted
    lII11lIll1II.Font = Enum.Font.GothamSemibold
    lII11lIll1II.TextSize = 13
    lII11lIll1II.AutoButtonColor = false
    lII11lIll1II.Parent = II1lI11l1I11
    round(lII11lIll1II, 6)
    
    -- Auto size tab button to fit text
    lII11lIll1II.Size = UDim2.new(0, lII11lIll1II.TextBounds.X + 24, 1, 0)
    
    local IIl1IIII1lll = Instance.new("ScrollingFrame")
    IIl1IIII1lll.Size = UDim2.new(1, 0, 1, 0)
    IIl1IIII1lll.BackgroundTransparency = 1
    IIl1IIII1lll.ScrollBarThickness = 2
    IIl1IIII1lll.ScrollBarImageColor3 = IlI1l1llIlIl.Accent
    IIl1IIII1lll.CanvasSize = UDim2.new(0, 0, 0, 0)
    IIl1IIII1lll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    IIl1IIII1lll.Visible = false
    IIl1IIII1lll.Parent = l11IIlI1I1lI
    
    local IIlIlII1l1I1 = Instance.new("UIListLayout")
    IIlIlII1l1I1.SortOrder = Enum.SortOrder.LayoutOrder
    IIlIlII1l1I1.Padding = UDim.new(0, 8)
    IIlIlII1l1I1.Parent = IIl1IIII1lll
    
    local l1I1Illl11I1 = Instance.new("UIPadding")
    l1I1Illl11I1.PaddingLeft = UDim.new(0, 12)
    l1I1Illl11I1.PaddingRight = UDim.new(0, 12)
    l1I1Illl11I1.PaddingTop = UDim.new(0, 12)
    l1I1Illl11I1.PaddingBottom = UDim.new(0, 12)
    l1I1Illl11I1.Parent = IIl1IIII1lll
    
    local I1IIl1IlIlI1 = {Btn = lII11lIll1II, Page = IIl1IIII1lll}
    table.insert(l11lI1Illl1I, I1IIl1IlIlI1)
    
    -- Tab switching logic
    lII11lIll1II.Activated:Connect(function()
        if l111IIIllIII then l111IIIllIII.Visible = false; l111IIIllIII = nil end
        for _, v in ipairs(l11lI1Illl1I) do
            v.Btn.TextColor3 = IlI1l1llIlIl.Muted
            v.Btn.BackgroundColor3 = IlI1l1llIlIl.ElementBG
            v.Page.Visible = false
        end
        lII11lIll1II.TextColor3 = IlI1l1llIlIl.Text
        lII11lIll1II.BackgroundColor3 = IlI1l1llIlIl.Accent
        IIl1IIII1lll.Visible = true
        if I1IIl1IlIlI1.OnOpen then
            I1IIl1IlIlI1.OnOpen()
        end
    end)
    
    if #l11lI1Illl1I == 1 then
        lII11lIll1II.TextColor3 = IlI1l1llIlIl.Text
        lII11lIll1II.BackgroundColor3 = IlI1l1llIlIl.Accent
        IIl1IIII1lll.Visible = true
    end
    
    local ll1I1Il111l1 = {}
    
    -- Creates a uniformly aligned Section Header
    function ll1I1Il111l1:CreateSection(title)
        local l1IIIllI1I1l = Instance.new("Frame")
        l1IIIllI1I1l.Size = UDim2.new(1, 0, 0, 25)
        l1IIIllI1I1l.BackgroundTransparency = 1
        l1IIIllI1I1l.Parent = IIl1IIII1lll
        local Il11IIll1Ill = createLabel(l1IIIllI1I1l, title, Enum.TextXAlignment.Left, Enum.Font.GothamBold, 12, IlI1l1llIlIl.Accent)
        Il11IIll1Ill.Size = UDim2.new(1, 0, 1, 0)
    end

    -- 100% Width Mobile Friendly Toggle
    function ll1I1Il111l1:CreateToggle(title, default, callback)
        local ll1l1II1IlIl = default or false
        local l11lll111I1I = Instance.new("TextButton")
        l11lll111I1I.Size = UDim2.new(1, 0, 0, 45) -- Standard touch height
        l11lll111I1I.BackgroundColor3 = IlI1l1llIlIl.ElementBG
        l11lll111I1I.Text = ""
        l11lll111I1I.AutoButtonColor = false
        l11lll111I1I.Parent = IIl1IIII1lll
        
        local Il11IIll1Ill = createLabel(l11lll111I1I, title, Enum.TextXAlignment.Left, Enum.Font.Gotham, 13, IlI1l1llIlIl.Text)
        Il11IIll1Ill.Size = UDim2.new(1, -60, 1, 0); Il11IIll1Ill.Position = UDim2.new(0, 15, 0, 0)
        
        local Il1l11Il1I1l = Instance.new("Frame")
        Il1l11Il1I1l.Size = UDim2.new(0, 40, 0, 22)
        Il1l11Il1I1l.AnchorPoint = Vector2.new(1, 0.5)
        Il1l11Il1I1l.Position = UDim2.new(1, -15, 0.5, 0)
        Il1l11Il1I1l.BackgroundColor3 = ll1l1II1IlIl and IlI1l1llIlIl.Accent or IlI1l1llIlIl.TopBar
        Il1l11Il1I1l.Parent = l11lll111I1I
        
        local IlIll1l1lI11 = Instance.new("Frame")
        IlIll1l1lI11.Size = UDim2.new(0, 16, 0, 16)
        IlIll1l1lI11.AnchorPoint = Vector2.new(0, 0.5)
        IlIll1l1lI11.Position = UDim2.new(0, ll1l1II1IlIl and 21 or 3, 0.5, 0)
        IlIll1l1lI11.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        IlIll1l1lI11.BorderSizePixel = 0
        IlIll1l1lI11.Parent = Il1l11Il1I1l
        
        if ll1l1II1IlIl then _G.ActiveRGBToggles[Il1l11Il1I1l] = true end

        l11lll111I1I.Activated:Connect(function()
            ll1l1II1IlIl = not ll1l1II1IlIl
            if ll1l1II1IlIl then _G.ActiveRGBToggles[Il1l11Il1I1l] = true else _G.ActiveRGBToggles[Il1l11Il1I1l] = nil; l1I1I1llllIl:Create(Il1l11Il1I1l, TweenInfo.new(0.2), {BackgroundColor3 = IlI1l1llIlIl.TopBar}):Play() end
            l1I1I1llllIl:Create(IlIll1l1lI11, TweenInfo.new(0.2), {Position = UDim2.new(0, ll1l1II1IlIl and 21 or 3, 0.5, 0)}):Play()
            if callback then callback(ll1l1II1IlIl) end
        end)
        
        return {
            Set = function(val)
                ll1l1II1IlIl = val
                if ll1l1II1IlIl then _G.ActiveRGBToggles[Il1l11Il1I1l] = true else _G.ActiveRGBToggles[Il1l11Il1I1l] = nil; l1I1I1llllIl:Create(Il1l11Il1I1l, TweenInfo.new(0.2), {BackgroundColor3 = IlI1l1llIlIl.TopBar}):Play() end
                l1I1I1llllIl:Create(IlIll1l1lI11, TweenInfo.new(0.2), {Position = UDim2.new(0, ll1l1II1IlIl and 21 or 3, 0.5, 0)}):Play()
            end
        }
    end
    
    -- 100% Width Mobile Friendly Dropdown
    function ll1I1Il111l1:CreateDropdown(title, list, default, callback)
        list = list or {}
        local IIl11lll1lII = list
        local IIIlllIlll11 = default
        
        local IlII1l1lIl1I = Instance.new("TextButton")
        IlII1l1lIl1I.Size = UDim2.new(1, 0, 0, 45)
        IlII1l1lIl1I.BackgroundColor3 = IlI1l1llIlIl.ElementBG
        IlII1l1lIl1I.Text = ""
        IlII1l1lIl1I.AutoButtonColor = false
        IlII1l1lIl1I.Parent = IIl1IIII1lll
        
        local Il11IIll1Ill = createLabel(IlII1l1lIl1I, title .. ": " .. (default or "None"), Enum.TextXAlignment.Left, Enum.Font.Gotham, 13, IlI1l1llIlIl.Text)
        Il11IIll1Ill.Size = UDim2.new(1, -40, 1, 0); Il11IIll1Ill.Position = UDim2.new(0, 15, 0, 0)
        
        local I11II1I1IIll = createLabel(IlII1l1lIl1I, "+", Enum.TextXAlignment.Right, Enum.Font.GothamBold, 16, IlI1l1llIlIl.Accent)
        I11II1I1IIll.Size = UDim2.new(0, 20, 1, 0); I11II1I1IIll.Position = UDim2.new(1, -25, 0, 0)

        local l111l1ll1l11 = Instance.new("Frame")
        l111l1ll1l11.BackgroundColor3 = IlI1l1llIlIl.ElementBG
        l111l1ll1l11.BorderColor3 = IlI1l1llIlIl.Accent
        l111l1ll1l11.BorderSizePixel = 1
        l111l1ll1l11.Visible = false
        l111l1ll1l11.ClipsDescendants = true
        l111l1ll1l11.ZIndex = 100
        l111l1ll1l11.Parent = IllII11111Il

        local l1IlI1l1l1Il = Instance.new("ScrollingFrame")
        l1IlI1l1l1Il.Size = UDim2.new(1, 0, 1, 0)
        l1IlI1l1l1Il.BackgroundTransparency = 1
        l1IlI1l1l1Il.ScrollBarThickness = 3
        l1IlI1l1l1Il.ScrollBarImageColor3 = IlI1l1llIlIl.Accent
        l1IlI1l1l1Il.ZIndex = 101
        l1IlI1l1l1Il.CanvasSize = UDim2.new(0, 0, 0, 0)
        l1IlI1l1l1Il.AutomaticCanvasSize = Enum.AutomaticSize.Y
        l1IlI1l1l1Il.Parent = l111l1ll1l11
        
        local I11lI1lI1llI = Instance.new("UIListLayout")
        I11lI1lI1llI.SortOrder = Enum.SortOrder.LayoutOrder
        I11lI1lI1llI.Padding = UDim.new(0, 2)
        I11lI1lI1llI.Parent = l1IlI1l1l1Il

        local lI1llI11ll1I = Instance.new("UIPadding"); lI1llI11ll1I.PaddingLeft = UDim.new(0, 2); lI1llI11ll1I.PaddingRight = UDim.new(0, 2); lI1llI11ll1I.PaddingTop = UDim.new(0, 2); lI1llI11ll1I.PaddingBottom = UDim.new(0, 2); lI1llI11ll1I.Parent = l1IlI1l1l1Il

        l111l1ll1l11:GetPropertyChangedSignal("Visible"):Connect(function()
            I11II1I1IIll.Text = l111l1ll1l11.Visible and "-" or "+"
        end)
        
        lIIlIllIl1lI:GetPropertyChangedSignal("Visible"):Connect(function()
            if not lIIlIllIl1lI.Visible and l111l1ll1l11.Visible then
                l111l1ll1l11.Visible = false
                l111IIIllIII = nil
                if _G.ActiveDropdownContainer == l111l1ll1l11 then _G.ActiveDropdownContainer = nil; _G.ActiveDropdownButton = nil end
            end
        end)

        IlII1l1lIl1I.Activated:Connect(function()
            local I1lllI111lI1 = not l111l1ll1l11.Visible
            if l111IIIllIII and l111IIIllIII ~= l111l1ll1l11 then l111IIIllIII.Visible = false end
            
            l111l1ll1l11.Visible = I1lllI111lI1
            l111IIIllIII = I1lllI111lI1 and l111l1ll1l11 or nil

            if I1lllI111lI1 then
                _G.ActiveDropdownButton = IlII1l1lIl1I
                _G.ActiveDropdownContainer = l111l1ll1l11
                local IlI1IIl111II = 35; local llI1llI1lIl1 = 4; local I1Il11I1l1I1 = 150
                local ll1IIlIIII1l = #IIl11lll1lII
                local IlIl1l11l1II = (ll1IIlIIII1l * IlI1IIl111II) + (math.max(0, ll1IIlIIII1l - 1) * I11lI1lI1llI.Padding.Offset) + llI1llI1lIl1
                local lI11IIIl1lII = math.min(IlIl1l11l1II, I1Il11I1l1I1)

                l111l1ll1l11.Size = UDim2.new(0, IlII1l1lIl1I.AbsoluteSize.X, 0, lI11IIIl1lII)
                local I11I11lIl1Il = IlII1l1lIl1I.AbsolutePosition.X
                local llll11l1I1lI = IlII1l1lIl1I.AbsolutePosition.Y + IlII1l1lIl1I.AbsoluteSize.Y
                if (IlII1l1lIl1I.AbsolutePosition.Y + IlII1l1lIl1I.AbsoluteSize.Y + lI11IIIl1lII) > IllII11111Il.AbsoluteSize.Y then
                    llll11l1I1lI = IlII1l1lIl1I.AbsolutePosition.Y - lI11IIIl1lII
                end
                l111l1ll1l11.Position = UDim2.new(0, I11I11lIl1Il, 0, llll11l1I1lI)
            else
                if _G.ActiveDropdownContainer == l111l1ll1l11 then
                    _G.ActiveDropdownContainer = nil; _G.ActiveDropdownButton = nil
                end
            end
        end)
        
        IIl1IIII1lll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
            if l111l1ll1l11.Visible then 
                l111l1ll1l11.Visible = false; l111IIIllIII = nil
                if _G.ActiveDropdownContainer == l111l1ll1l11 then _G.ActiveDropdownContainer = nil; _G.ActiveDropdownButton = nil end
            end
        end)
        
        local function updateItems(newList, newDefault)
            for _, v in ipairs(l1IlI1l1l1Il:GetChildren()) do
                if v:IsA("TextButton") then v:Destroy() end
            end
            
            IIl11lll1lII = newList or {}
            IIIlllIlll11 = newDefault
            
            local llIIll1lIIIl = newDefault and (string.match(newDefault, "^[^%[]+") or newDefault):gsub("%s*$", "") or "None"
            Il11IIll1Ill.Text = title .. ": " .. llIIll1lIIIl

            for _, item in ipairs(IIl11lll1lII) do
                local l1I1IlllIIll = Instance.new("TextButton")
                l1I1IlllIIll.Size = UDim2.new(1, 0, 0, 35)
                l1I1IlllIIll.BackgroundColor3 = IlI1l1llIlIl.ElementBG
                l1I1IlllIIll.Text = "  " .. item
                l1I1IlllIIll.TextColor3 = IlI1l1llIlIl.Muted
                l1I1IlllIIll.Font = Enum.Font.Gotham
                l1I1IlllIIll.TextSize = 13
                l1I1IlllIIll.TextXAlignment = Enum.TextXAlignment.Left
                l1I1IlllIIll.ZIndex = 102
                l1I1IlllIIll.BorderSizePixel = 0
                l1I1IlllIIll.AutoButtonColor = false
                l1I1IlllIIll.Parent = l1IlI1l1l1Il

                l1I1IlllIIll.MouseEnter:Connect(function() l1I1IlllIIll.BackgroundColor3 = IlI1l1llIlIl.ElementHover end)
                l1I1IlllIIll.MouseLeave:Connect(function() l1I1IlllIIll.BackgroundColor3 = IlI1l1llIlIl.ElementBG end)
                
                l1I1IlllIIll.Activated:Connect(function()
                    local lIII1lll1lI1 = (string.match(item, "^[^%[]+") or item):gsub("%s*$", "")
                    if IIIlllIlll11 == lIII1lll1lI1 then IIIlllIlll11 = nil; Il11IIll1Ill.Text = title .. ": None"; if callback then callback(nil) end
                    else IIIlllIlll11 = lIII1lll1lI1; Il11IIll1Ill.Text = title .. ": " .. lIII1lll1lI1; if callback then callback(lIII1lll1lI1) end end
                    l111l1ll1l11.Visible = false
                    l111IIIllIII = nil
                    if _G.ActiveDropdownContainer == l111l1ll1l11 then _G.ActiveDropdownContainer = nil; _G.ActiveDropdownButton = nil end
                end)
            end
        end

        updateItems(list, default)

        return {
            Update = updateItems
        }
    end
    
    function ll1I1Il111l1:CreateSlider(title, min, max, default, callback)
        local l1lllIIIlII1 = min or 0
        local IIIl1111lllI = max or 100
        local IlllIIlIII1l = default or l1lllIIIlII1
        
        local lIll11l1I111 = Instance.new("Frame")
        lIll11l1I111.Size = UDim2.new(1, 0, 0, 60)
        lIll11l1I111.BackgroundColor3 = IlI1l1llIlIl.ElementBG
        lIll11l1I111.Parent = IIl1IIII1lll
        
        local Il11IIll1Ill = createLabel(lIll11l1I111, title .. ": " .. IlllIIlIII1l, Enum.TextXAlignment.Left, Enum.Font.Gotham, 13, IlI1l1llIlIl.Text)
        Il11IIll1Ill.Size = UDim2.new(1, -30, 0, 30); Il11IIll1Ill.Position = UDim2.new(0, 15, 0, 0)
        
        local IIIIl1II1l11 = Instance.new("Frame")
        IIIIl1II1l11.Size = UDim2.new(1, -30, 0, 6)
        IIIIl1II1l11.Position = UDim2.new(0, 15, 0, 38)
        IIIIl1II1l11.BackgroundColor3 = IlI1l1llIlIl.TopBar
        IIIIl1II1l11.Parent = lIll11l1I111
        round(IIIIl1II1l11, 3)
        
        local Illll1I1IIll = Instance.new("Frame")
        local Illl1I11lI1l = 0
        if IIIl1111lllI > l1lllIIIlII1 then
            Illl1I11lI1l = math.clamp((IlllIIlIII1l - l1lllIIIlII1) / (IIIl1111lllI - l1lllIIIlII1), 0, 1)
        end
        Illll1I1IIll.Size = UDim2.new(Illl1I11lI1l, 0, 1, 0)
        Illll1I1IIll.BackgroundColor3 = IlI1l1llIlIl.Accent
        Illll1I1IIll.Parent = IIIIl1II1l11
        round(Illll1I1IIll, 3)
        
        local IlII1l1lIl1I = Instance.new("TextButton")
        IlII1l1lIl1I.Size = UDim2.new(1, 0, 1, 20)
        IlII1l1lIl1I.Position = UDim2.new(0, 0, 0, -10)
        IlII1l1lIl1I.BackgroundTransparency = 1
        IlII1l1lIl1I.Text = ""
        IlII1l1lIl1I.Parent = IIIIl1II1l11
        
        local l1l11Il1lIl1 = false
        IlII1l1lIl1I.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then l1l11Il1lIl1 = true end end)
        I1I1IlIIl1lI.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then l1l11Il1lIl1 = false end end)
        I1I1IlIIl1lI.InputChanged:Connect(function(i)
            if l1l11Il1lIl1 and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                local II111l1lIlll = math.clamp((i.Position.X - IIIIl1II1l11.AbsolutePosition.X) / IIIIl1II1l11.AbsoluteSize.X, 0, 1)
                local ll1I11lll1II = math.floor(l1lllIIIlII1 + (IIIl1111lllI - l1lllIIIlII1) * II111l1lIlll)
                Illll1I1IIll.Size = UDim2.new(II111l1lIlll, 0, 1, 0)
                Il11IIll1Ill.Text = title .. ": " .. ll1I11lll1II
                if callback then callback(ll1I11lll1II) end
            end
        end)
    end
    
    -- 100% Width Mobile Friendly Multi-Dropdown
    function ll1I1Il111l1:CreateMultiDropdown(title, list, defaultDict, callback)
        list = list or {}
        local l1Il1IlllIIl = defaultDict or {}
        
        local IlII1l1lIl1I = Instance.new("TextButton")
        IlII1l1lIl1I.Size = UDim2.new(1, 0, 0, 45)
        IlII1l1lIl1I.BackgroundColor3 = IlI1l1llIlIl.ElementBG
        IlII1l1lIl1I.Text = ""
        IlII1l1lIl1I.AutoButtonColor = false
        IlII1l1lIl1I.Parent = IIl1IIII1lll
        
        local Il11IIll1Ill = createLabel(IlII1l1lIl1I, title, Enum.TextXAlignment.Left, Enum.Font.Gotham, 13, IlI1l1llIlIl.Text)
        Il11IIll1Ill.Size = UDim2.new(1, -40, 1, 0); Il11IIll1Ill.Position = UDim2.new(0, 15, 0, 0)
        
        local I11II1I1IIll = createLabel(IlII1l1lIl1I, "+", Enum.TextXAlignment.Right, Enum.Font.GothamBold, 16, IlI1l1llIlIl.Accent)
        I11II1I1IIll.Size = UDim2.new(0, 20, 1, 0); I11II1I1IIll.Position = UDim2.new(1, -25, 0, 0)

        local l111l1ll1l11 = Instance.new("Frame")
        l111l1ll1l11.BackgroundColor3 = IlI1l1llIlIl.ElementBG
        l111l1ll1l11.BorderColor3 = IlI1l1llIlIl.Accent
        l111l1ll1l11.BorderSizePixel = 1
        l111l1ll1l11.Visible = false
        l111l1ll1l11.ClipsDescendants = true
        l111l1ll1l11.ZIndex = 100
        l111l1ll1l11.Parent = IllII11111Il

        local l1IlI1l1l1Il = Instance.new("ScrollingFrame")
        l1IlI1l1l1Il.Size = UDim2.new(1, 0, 1, 0)
        l1IlI1l1l1Il.BackgroundTransparency = 1
        l1IlI1l1l1Il.ScrollBarThickness = 3
        l1IlI1l1l1Il.ScrollBarImageColor3 = IlI1l1llIlIl.Accent
        l1IlI1l1l1Il.ZIndex = 101
        l1IlI1l1l1Il.CanvasSize = UDim2.new(0, 0, 0, 0)
        l1IlI1l1l1Il.AutomaticCanvasSize = Enum.AutomaticSize.Y
        l1IlI1l1l1Il.Parent = l111l1ll1l11
        
        local I11lI1lI1llI = Instance.new("UIListLayout")
        I11lI1lI1llI.SortOrder = Enum.SortOrder.LayoutOrder
        I11lI1lI1llI.Padding = UDim.new(0, 2)
        I11lI1lI1llI.Parent = l1IlI1l1l1Il

        local lI1llI11ll1I = Instance.new("UIPadding"); lI1llI11ll1I.PaddingLeft = UDim.new(0, 2); lI1llI11ll1I.PaddingRight = UDim.new(0, 2); lI1llI11ll1I.PaddingTop = UDim.new(0, 2); lI1llI11ll1I.PaddingBottom = UDim.new(0, 2); lI1llI11ll1I.Parent = l1IlI1l1l1Il

        l111l1ll1l11:GetPropertyChangedSignal("Visible"):Connect(function()
            I11II1I1IIll.Text = l111l1ll1l11.Visible and "-" or "+"
        end)

        lIIlIllIl1lI:GetPropertyChangedSignal("Visible"):Connect(function()
            if not lIIlIllIl1lI.Visible and l111l1ll1l11.Visible then
                l111l1ll1l11.Visible = false
                l111IIIllIII = nil
                if _G.ActiveDropdownContainer == l111l1ll1l11 then _G.ActiveDropdownContainer = nil; _G.ActiveDropdownButton = nil end
            end
        end)

        IlII1l1lIl1I.Activated:Connect(function()
            local I1lllI111lI1 = not l111l1ll1l11.Visible
            if l111IIIllIII and l111IIIllIII ~= l111l1ll1l11 then l111IIIllIII.Visible = false end
            
            l111l1ll1l11.Visible = I1lllI111lI1
            l111IIIllIII = I1lllI111lI1 and l111l1ll1l11 or nil

            if I1lllI111lI1 then
                _G.ActiveDropdownButton = IlII1l1lIl1I
                _G.ActiveDropdownContainer = l111l1ll1l11
                local IlI1IIl111II = 35; local llI1llI1lIl1 = 4; local I1Il11I1l1I1 = 150
                local ll1IIlIIII1l = #list
                local IlIl1l11l1II = (ll1IIlIIII1l * IlI1IIl111II) + (math.max(0, ll1IIlIIII1l - 1) * I11lI1lI1llI.Padding.Offset) + llI1llI1lIl1
                local lI11IIIl1lII = math.min(IlIl1l11l1II, I1Il11I1l1I1)

                l111l1ll1l11.Size = UDim2.new(0, IlII1l1lIl1I.AbsoluteSize.X, 0, lI11IIIl1lII)
                local I11I11lIl1Il = IlII1l1lIl1I.AbsolutePosition.X
                local llll11l1I1lI = IlII1l1lIl1I.AbsolutePosition.Y + IlII1l1lIl1I.AbsoluteSize.Y
                if (IlII1l1lIl1I.AbsolutePosition.Y + IlII1l1lIl1I.AbsoluteSize.Y + lI11IIIl1lII) > IllII11111Il.AbsoluteSize.Y then
                    llll11l1I1lI = IlII1l1lIl1I.AbsolutePosition.Y - lI11IIIl1lII
                end
                l111l1ll1l11.Position = UDim2.new(0, I11I11lIl1Il, 0, llll11l1I1lI)
            else
                if _G.ActiveDropdownContainer == l111l1ll1l11 then
                    _G.ActiveDropdownContainer = nil; _G.ActiveDropdownButton = nil
                end
            end
        end)
        
        IIl1IIII1lll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
            if l111l1ll1l11.Visible then 
                l111l1ll1l11.Visible = false; l111IIIllIII = nil
                if _G.ActiveDropdownContainer == l111l1ll1l11 then _G.ActiveDropdownContainer = nil; _G.ActiveDropdownButton = nil end
            end
        end)
        
        local function updateLabel()
            local IIlIll1Illl1 = 0; for k, v in pairs(l1Il1IlllIIl) do if v then IIlIll1Illl1 = IIlIll1Illl1 + 1 end end; Il11IIll1Ill.Text = title .. " (" .. IIlIll1Illl1 .. ")"
        end
        
        for _, item in ipairs(list) do
            local l1I1IlllIIll = Instance.new("TextButton")
            l1I1IlllIIll.Size = UDim2.new(1, 0, 0, 35)
            l1I1IlllIIll.BackgroundColor3 = IlI1l1llIlIl.ElementBG
            l1I1IlllIIll.Text = "  " .. item .. (l1Il1IlllIIl[item] and " [ON]" or ""); l1I1IlllIIll.TextColor3 = l1Il1IlllIIl[item] and IlI1l1llIlIl.Accent or IlI1l1llIlIl.Muted; l1I1IlllIIll.Font = Enum.Font.Gotham; l1I1IlllIIll.TextSize = 13; l1I1IlllIIll.TextXAlignment = Enum.TextXAlignment.Left; l1I1IlllIIll.ZIndex = 102; l1I1IlllIIll.BorderSizePixel = 0; l1I1IlllIIll.AutoButtonColor = false; l1I1IlllIIll.Parent = l1IlI1l1l1Il
            l1I1IlllIIll.MouseEnter:Connect(function() l1I1IlllIIll.BackgroundColor3 = IlI1l1llIlIl.ElementHover end)
            l1I1IlllIIll.MouseLeave:Connect(function() l1I1IlllIIll.BackgroundColor3 = IlI1l1llIlIl.ElementBG end)
            
            l1I1IlllIIll.Activated:Connect(function()
                l1Il1IlllIIl[item] = not l1Il1IlllIIl[item]; l1I1IlllIIll.Text = "  " .. item .. (l1Il1IlllIIl[item] and " [ON]" or ""); l1I1IlllIIll.TextColor3 = l1Il1IlllIIl[item] and IlI1l1llIlIl.Accent or IlI1l1llIlIl.Muted; updateLabel(); if callback then callback(l1Il1IlllIIl) end
            end)
        end
        updateLabel()
    end

    function ll1I1Il111l1:CreateTextBox(title, placeholder, callback)
        local IlII1l1lIl1I = Instance.new("Frame")
        IlII1l1lIl1I.Size = UDim2.new(1, 0, 0, 45)
        IlII1l1lIl1I.BackgroundColor3 = IlI1l1llIlIl.ElementBG
        IlII1l1lIl1I.Parent = IIl1IIII1lll
        local Il11IIll1Ill = createLabel(IlII1l1lIl1I, title, Enum.TextXAlignment.Left, Enum.Font.Gotham, 13, IlI1l1llIlIl.Text)
        Il11IIll1Ill.Size = UDim2.new(0.5, -15, 1, 0); Il11IIll1Ill.Position = UDim2.new(0, 15, 0, 0)
        local IlIll1l1lI11 = Instance.new("TextBox")
        IlIll1l1lI11.Size = UDim2.new(0.5, -15, 0.7, 0); IlIll1l1lI11.Position = UDim2.new(0.5, 0, 0.15, 0)
        IlIll1l1lI11.BackgroundColor3 = IlI1l1llIlIl.TopBar; IlIll1l1lI11.TextColor3 = IlI1l1llIlIl.Text; IlIll1l1lI11.PlaceholderText = placeholder
        IlIll1l1lI11.Font = Enum.Font.Gotham; IlIll1l1lI11.TextSize = 13; IlIll1l1lI11.Parent = IlII1l1lIl1I
        round(IlIll1l1lI11, 4)
        IlIll1l1lI11.FocusLost:Connect(function() if callback then callback(IlIll1l1lI11.Text) end end)
        return IlIll1l1lI11
    end

    function ll1I1Il111l1:CreateLabel(title, color)
        local IlII1l1lIl1I = Instance.new("Frame")
        IlII1l1lIl1I.Size = UDim2.new(1, 0, 0, 30)
        IlII1l1lIl1I.BackgroundColor3 = IlI1l1llIlIl.ElementBG
        IlII1l1lIl1I.BackgroundTransparency = 1
        IlII1l1lIl1I.Parent = IIl1IIII1lll
        local Il11IIll1Ill = createLabel(IlII1l1lIl1I, title, Enum.TextXAlignment.Center, Enum.Font.GothamBold, 13, color or IlI1l1llIlIl.Accent)
        Il11IIll1Ill.Size = UDim2.new(1, 0, 1, 0)
        return Il11IIll1Ill
    end

    function ll1I1Il111l1:CreateButton(title, callback)
        local IlII1l1lIl1I = Instance.new("TextButton")
        IlII1l1lIl1I.Size = UDim2.new(1, 0, 0, 45)
        IlII1l1lIl1I.BackgroundColor3 = IlI1l1llIlIl.ElementBG
        IlII1l1lIl1I.Text = ""
        IlII1l1lIl1I.AutoButtonColor = false
        IlII1l1lIl1I.Parent = IIl1IIII1lll
        
        local Il11IIll1Ill = createLabel(IlII1l1lIl1I, title, Enum.TextXAlignment.Center, Enum.Font.GothamBold, 13, IlI1l1llIlIl.Text)
        Il11IIll1Ill.Size = UDim2.new(1, 0, 1, 0)
        
        IlII1l1lIl1I.MouseEnter:Connect(function() IlII1l1lIl1I.BackgroundColor3 = IlI1l1llIlIl.ElementHover end)
        IlII1l1lIl1I.MouseLeave:Connect(function() IlII1l1lIl1I.BackgroundColor3 = IlI1l1llIlIl.ElementBG end)
        
        IlII1l1lIl1I.Activated:Connect(function()
            l1I1I1llllIl:Create(IlII1l1lIl1I, TweenInfo.new(0.1), {BackgroundColor3 = IlI1l1llIlIl.Accent}):Play()
            task.delay(0.1, function() l1I1I1llllIl:Create(IlII1l1lIl1I, TweenInfo.new(0.1), {BackgroundColor3 = IlI1l1llIlIl.ElementHover}):Play() end)
            if callback then callback() end
        end)
        return IlII1l1lIl1I
    end

    return ll1I1Il111l1
end

-- =========================================================
-- START BUILDING YOUR UI HERE
-- =========================================================

local lIIIIIl11lIl = {"AizenBoss", "AlucardBoss", "AnosBoss", "AtomicBoss", "BlessedMaidenBoss", "EscanorBoss", "GilgameshBoss", "GojoBoss", "IchigoBoss", "JinwooBoss", "MadokaBoss", "MoonSlayerBoss", "QinShiBoss", "RagnaBoss", "RimuruBoss", "SaberAlterBoss", "SaberBoss", "ShadowBoss", "ShadowMonarchBoss", "StrongestinHistoryBoss", "StrongestofTodayBoss", "StrongestShinobiBoss", "SukunaBoss", "TrueAizenBoss", "YamatoBoss", "YujiBoss"}

local IIlI1lIIl1l1 = {
    ["Wood"] = "AutoLevel", ["Common Chest"] = "AutoLevel",
    ["Energy Core"] = "YujiBoss", ["Haki Color Reroll"] = "AllBosses", ["Iron"] = "AutoLevel", ["Rare Chest"] = "AutoLevel",
    ["Abyss Edge"] = "JinwooBoss", ["Awakened Cursed Finger"] = "StrongestinHistoryBoss", ["Black Frost"] = "RagnaBoss",
    ["Boss Ticket"] = "AllBosses", ["Broken Sword"] = "AutoLevel", ["Chrysalis Sigil"] = "AllBosses", ["Cursed Finger"] = "SukunaBoss", 
    ["Dark Grail"] = "AllBosses", ["Divine Grail"] = "AllBosses", ["Divine Fragment"] = "MadokaBoss", ["Dungeon Key"] = "AllBosses", ["Epic Chest"] = "AutoLevel", 
    ["Flash Impact"] = "YujiBoss", ["Fusion Ring"] = "TrueAizenBoss", ["Heart"] = "MadokaBoss", ["Illusion Prism"] = "AizenBoss",
    ["Limitless Key"] = "GojoBoss", ["Limitless Ring"] = "GojoBoss", ["Malevolent Key"] = "SukunaBoss", 
    ["Mirage Pen"] = "AizenBoss", ["Monarch Core"] = "ShadowMonarchBoss", ["Morgan Remnant"] = "SaberAlterBoss", ["Obsidian"] = "AutoLevel", 
    ["Race Reroll"] = "AllBosses", ["Reversal Pulse"] = "StrongestofTodayBoss", ["Sage Pulse"] = "RimuruBoss", 
    ["Slime Shard"] = "Slime", ["Soul Fragment"] = "IchigoBoss", ["Tempest Relic"] = "AllBosses", ["Throne Remnant"] = "GilgameshBoss", ["Tide Remnant"] = "BlessedMaidenBoss",
    ["Trait Reroll"] = "AllBosses", ["Umbral Capsule"] = "ShadowBoss", ["Vessel Ring"] = "StrongestinHistoryBoss",
    ["Void Fragment"] = "GojoBoss", ["Worthiness Fragment"] = "Hollow", ["Wyrm Brand"] = "RagnaBoss",
    ["Alter Essence"] = "SaberAlterBoss", ["Ancient Shard"] = "GilgameshBoss", ["Blue Singularity"] = "StrongestofTodayBoss", ["Calamity Seal"] = "AutoLevel", 
    ["Clan Reroll"] = "AutoLevel", ["Cursed Talisman"] = "Curse", ["Dark Ring"] = "JinwooBoss", 
    ["Dismantle Fang"] = "SukunaBoss", ["Divergent Pulse"] = "YujiBoss", ["Divinity Essence"] = "TrueAizenBoss", ["Energy Shard"] = "StrongSorcerer", ["Gale Essence"] = "BlessedMaidenBoss", 
    ["Golden Essence"] = "GilgameshBoss", ["Infinity Core"] = "GojoBoss", ["Jade Tablet"] = "QinShiBoss", 
    ["Legendary Chest"] = "AutoLevel", ["Malevolent Soul"] = "StrongestinHistoryBoss", ["Monarch Essence"] = "ShadowMonarchBoss", 
    ["Mythril"] = "AutoLevel", ["Radiant Core"] = "MadokaBoss", ["Reiatsu Core"] = "AizenBoss", 
    ["Sacred Bow"] = "MadokaBoss", ["Shadow Essence"] = "ShadowMonarchBoss", ["Silver Requiem"] = "RagnaBoss", 
    ["Six Eye"] = "StrongestofTodayBoss", ["Slime Remnant"] = "RimuruBoss", ["Soul Amulet"] = "AlucardBoss", 
    ["Spiritual Core"] = "IchigoBoss", ["Tempest Seal"] = "RimuruBoss", ["Void Seed"] = "ShadowBoss",
    ["Adamantite"] = "Hollow", ["Aero Core"] = "BlessedMaidenBoss", ["Alter Armor"] = "SaberAlterBoss", ["Atomic Core"] = "ShadowBoss", ["Blood Ring"] = "AlucardBoss", 
    ["Casull"] = "AlucardBoss", ["Celestial Mark"] = "BlessedMaidenBoss", ["Conqueror Fragment"] = "AutoLevel", ["Corrupt Crown"] = "SaberAlterBoss", ["Corruption Core"] = "SaberAlterBoss", ["Crimson Heart"] = "SukunaBoss", 
    ["Cursed Flesh"] = "StrongestinHistoryBoss", ["Evolution Fragment"] = "TrueAizenBoss", ["Gilgamesh Armor"] = "GilgameshBoss", ["Hogyoku Fragment"] = "AizenBoss", ["Imperial Seal"] = "QinShiBoss", 
    ["Infinity Essence"] = "StrongestofTodayBoss", ["Kamish Dagger"] = "ShadowMonarchBoss", ["Maiden Outfit"] = "BlessedMaidenBoss", ["Manipulator Outfit"] = "TrueAizenBoss", ["Mythical Chest"] = "AutoLevel", 
    ["Phantasm Core"] = "GilgameshBoss", ["Pink Gem"] = "MadokaBoss", ["Shadow Crystal"] = "ShadowMonarchBoss", 
    ["Shadow Heart"] = "JinwooBoss", ["Slime Core"] = "RimuruBoss", ["Soul Flame"] = "IchigoBoss", ["Transcendent Core"] = "TrueAizenBoss",
    ["Aura Crate"] = {"StrongestShinobiBoss", "YamatoBoss", "MadokaBoss", "AizenBoss", "AlucardBoss", "ArenaFighter", "Ninja", "Quincy"},
    ["Cosmetic Crate"] = {"StrongestShinobiBoss", "YamatoBoss", "MadokaBoss", "AizenBoss", "AlucardBoss", "ArenaFighter", "Ninja", "Quincy"},
    ["Secret Chest"] = "AutoLevel"
}

local II1lI1I1I1lI = {
    ["Collector"] = { type = "ItemDrops", amount = 200 }, ["Hoarder"] = { type = "ItemDrops", amount = 1000 }, ["Treasure Hunter"] = { type = "ItemDrops", amount = 3000 }, ["Golden Tyrant"] = { type = "ItemDrops", amount = 10000 },
    ["Lucky Novice"] = { type = "BossKills", amount = 10 }, ["Fortune Seeker"] = { type = "BossKills", amount = 25 }, ["Lucky Star"] = { type = "BossKills", amount = 75 }, ["Blessed One"] = { type = "BossKills", amount = 250 }, ["The Chosen One"] = { type = "BossKills", amount = 500 }, ["Blessed Sovereign"] = { type = "BossKills", amount = 1250 }, ["Destiny Marked"] = { type = "BossKills", amount = 2500 }, ["Celestial Favor"] = { type = "BossKills", amount = 5000 },
    ["Blade Master"] = { type = "Boss", name = "SaberBoss" }, ["Honored One"] = { type = "Boss", name = "GojoBoss" }, ["Curse King"] = { type = "Boss", name = "SukunaBoss" }, ["Shadow Monarch"] = { type = "Boss", name = "JinwooBoss" }, ["Manipulator"] = { type = "Boss", name = "AizenBoss" }, ["King of Beginning"] = { type = "Boss", name = "QinShiBoss" }, ["Living Weapon"] = { type = "Boss", name = "YujiBoss" }, ["Eminence in Shadow"] = { type = "Boss", name = "ShadowBoss" }, ["Vampire King"] = { type = "Boss", name = "AlucardBoss" }, ["Soul Reaper"] = { type = "Boss", name = "IchigoBoss" }, ["Strongest Sorcerer"] = { type = "Boss", name = "StrongestofTodayBoss" }, ["Disgraced One"] = { type = "Boss", name = "StrongestinHistoryBoss" }, ["Demon Lord"] = { type = "Boss", name = "RimuruBoss" }, ["Golden King"] = { type = "Boss", name = "GilgameshBoss" }, ["Demon King"] = { type = "Boss", name = "ShadowMonarchBoss" }, ["King of Shadows"] = { type = "Boss", name = "ShadowMonarchBoss" },
    ["The One"] = { type = "Boss", name = "EscanorBoss" }, ["Blade Sovereign"] = { type = "Boss", name = "YamatoBoss" }, ["Astral Empress"] = { type = "Boss", name = "BlessedMaidenBoss" }, ["Transcendent Being"] = { type = "Boss", name = "TrueAizenBoss" }, ["Corrupt Tyrant"] = { type = "Boss", name = "SaberAlterBoss" }, ["Battlefield Warlord"] = { type = "Boss", name = "StrongestShinobiBoss" }, ["Eminence Incarnate"] = { type = "Boss", name = "AtomicBoss" },
    ["Void Empress"] = { type = "Dungeon", name = "InfiniteTower" }
}

local l1lllI1IlIlI = {
    ["Blade Master"] = { pityMax = 35, pityKey = "SaberBoss" },
    ["Honored One"] = { pityMax = 35, pityKey = "GojoBoss" },
    ["Curse King"] = { pityMax = 40, pityKey = "SukunaBoss" },
    ["Shadow Monarch"] = { pityMax = 50, pityKey = "JinwooBoss" },
    ["Manipulator"] = { pityMax = 85, pityKey = "AizenBoss" },
    ["King of Beginning"] = { pityMax = 100, pityKey = "QinShiBoss" },
    ["Living Weapon"] = { pityMax = 35, pityKey = "YujiBoss" },
    ["Eminence in Shadow"] = { pityMax = 125, pityKey = "ShadowBoss" },
    ["Vampire King"] = { pityMax = 50, pityKey = "AlucardBoss" },
    ["Soul Reaper"] = { pityMax = 135, pityKey = "IchigoBoss" },
    ["Blade Sovereign"] = { pityMax = 125, pityKey = "YamatoBoss" },
    ["Battlefield Warlord"] = { pityMax = 100, pityKey = "StrongestShinobiBoss" },
    ["Strongest Sorcerer"] = { pityMax = 125, pityKey = "Strongest_StrongestToday" },
    ["Disgraced One"] = { pityMax = 125, pityKey = "Strongest_StrongestHistory" },
    ["Demon Lord"] = { pityMax = 140, pityKey = "Strongest_RimuruBoss" },
    ["Golden King"] = { pityMax = 125, pityKey = "Strongest_GilgameshBoss" },
    ["Demon King"] = { pityMax = 115, pityKey = "Strongest_AnosBoss" },
    ["Astral Empress"] = { pityMax = 140, pityKey = "Strongest_BlessedMaidenBoss" },
    ["Corrupt Tyrant"] = { pityMax = 145, pityKey = "Strongest_SaberAlterBoss" },
    ["Transcendent Being"] = { pityMax = 145, pityKey = "Strongest_TrueAizenBoss" },
    ["Eminence Incarnate"] = { pityMax = 150, pityKey = "Strongest_AtomicBoss" }
}

local lI1ll111lIlI = {
    ["SaberBoss"] = { ["Boss Key"] = 1 }, ["QinShiBoss"] = { ["Boss Key"] = 3 }, ["IchigoBoss"] = { ["Boss Key"] = 5 }, ["GilgameshBoss"] = { ["Divine Grail"] = 1 }, ["RimuruBoss"] = { ["Slime Key"] = 1 }, ["AnosBoss"] = { ["Calamity Seal"] = 1 }, ["StrongestofTodayBoss"] = { ["Limitless Key"] = 1 }, ["StrongestinHistoryBoss"] = { ["Malevolent Key"] = 1 }, ["BlessedMaidenBoss"] = { ["Tempest Relic"] = 1 }, ["TrueAizenBoss"] = { ["Chrysalis Sigil"] = 1 }, ["SaberAlterBoss"] = { ["Dark Grail"] = 1 }, ["AtomicBoss"] = { ["Atomic Omen"] = 1}
}


ll11Il11l11l = function()
    if writefile then
        if not isfolder("JomHUB_Configs") then pcall(makefolder, "JomHUB_Configs") end
        IIlIIl1II1l1.lastSavedTime = os.time()
        local I1l1IllII1lI, Ill111lI11I1 = pcall(function() return llIll1llI1lI:JSONEncode(IIlIIl1II1l1) end)
        if I1l1IllII1lI then 
            pcall(writefile, "JomHUB_Configs/JomHubMobile_Save.json", Ill111lI11I1) 
        end
    end
end

-- Hook Teleport to guarantee saving when entering/exiting dungeons or hopping
IIlllllIlll1.OnTeleport:Connect(function(ll1l1II1IlIl)
    if ll1l1II1IlIl == Enum.TeleportState.Started and ll11Il11l11l then
        ll11Il11l11l()
    end
end)

local II11lllI1I1l = llIIllIllI1l:CreateTab("Main")
II11lllI1I1l:CreateSection("General Settings")
II11lllI1I1l:CreateDropdown("Farm Position", {"Above", "Behind"}, IIlIIl1II1l1.farmPos, function(ll1I11lll1II) IIlIIl1II1l1.farmPos = ll1I11lll1II end)
II11lllI1I1l:CreateSlider("Distance", 0, 10, IIlIIl1II1l1.farmDistance, function(ll1I11lll1II) IIlIIl1II1l1.farmDistance = ll1I11lll1II end)
local lII1IlIlll11 = {"Thief", "ThiefBoss", "Monkey", "MonkeyBoss", "DesertBandit", "DesertBoss", "FrostRogue", "SnowBoss", "Sorcerer", "PandaMiniBoss", "Hollow", "StrongSorcerer", "Curse", "Slime", "AcademyTeacher", "Swordsman", "Quincy", "Ninja", "ArenaFighter"}
II11lllI1I1l:CreateDropdown("Select Mob", lII1IlIlll11, IIlIIl1II1l1.selectedMob, function(ll1I11lll1II) IIlIIl1II1l1.selectedMob = ll1I11lll1II end)
II11lllI1I1l:CreateToggle("Enable Auto Farm Mob", IIlIIl1II1l1.AutoFarmActive, function(ll1I11lll1II) IIlIIl1II1l1.AutoFarmActive = ll1I11lll1II; ll11Il11l11l() end)

II11lllI1I1l:CreateSection("Weapons Setup")
II11lllI1I1l:CreateToggle("Auto Equip Melee", IIlIIl1II1l1.autoMelee, function(ll1I11lll1II) IIlIIl1II1l1.autoMelee = ll1I11lll1II end)
II11lllI1I1l:CreateToggle("Auto Equip Sword", IIlIIl1II1l1.autoSword, function(ll1I11lll1II) IIlIIl1II1l1.autoSword = ll1I11lll1II end)
II11lllI1I1l:CreateToggle("Auto Equip Fruit", IIlIIl1II1l1.autoFruit, function(ll1I11lll1II) IIlIIl1II1l1.autoFruit = ll1I11lll1II end)

local I1I11Illl11I = llIIllIllI1l:CreateTab("COMBO")
I1I11Illl11I:CreateSection("Melee Skills")
I1I11Illl11I:CreateMultiDropdown("Auto Melee Skills", {"Skill Z", "Skill X", "Skill C", "Skill V", "Skill F"}, IIlIIl1II1l1.autoMeleeSkills, function(ll1I11lll1II) IIlIIl1II1l1.autoMeleeSkills = ll1I11lll1II end)
I1I11Illl11I:CreateSection("Sword Skills")
I1I11Illl11I:CreateMultiDropdown("Auto Sword Skills", {"Skill Z", "Skill X", "Skill C", "Skill V", "Skill F"}, IIlIIl1II1l1.autoSwordSkills, function(ll1I11lll1II) IIlIIl1II1l1.autoSwordSkills = ll1I11lll1II end)
I1I11Illl11I:CreateSection("Fruit Skills")
I1I11Illl11I:CreateMultiDropdown("Auto Fruit Skills", {"Skill Z", "Skill X", "Skill C", "Skill V", "Skill F"}, IIlIIl1II1l1.autoFruitSkills, function(ll1I11lll1II) IIlIIl1II1l1.autoFruitSkills = ll1I11lll1II end)

local l11lIIl111ll = llIIllIllI1l:CreateTab("FARM")
l11lIIl111ll:CreateSection("Auto Level")
l11lIIl111ll:CreateToggle("Enable Auto Level", IIlIIl1II1l1.AutoLevelActive, function(ll1I11lll1II) IIlIIl1II1l1.AutoLevelActive = ll1I11lll1II; ll11Il11l11l() end)
l11lIIl111ll:CreateSection("Auto Farm Title")
local l1lIIll1lIIl = {"Collector", "Hoarder", "Treasure Hunter", "Golden Tyrant", "Lucky Novice", "Fortune Seeker", "Lucky Star", "Blessed One", "The Chosen One", "Blessed Sovereign", "Destiny Marked", "Celestial Favor", "Blade Master", "Honored One", "Curse King", "Shadow Monarch", "Manipulator", "King of Beginning", "Living Weapon", "Eminence in Shadow", "Vampire King", "Soul Reaper", "Strongest Sorcerer", "Disgraced One", "Demon Lord", "Golden King", "Demon King", "King of Shadows", "The One", "Blade Sovereign", "Astral Empress", "Transcendent Being", "Corrupt Tyrant", "Battlefield Warlord", "Eminence Incarnate", "Void Empress"}
local lI1llIl1l11l = l11lIIl111ll:CreateDropdown("Select Title", {}, IIlIIl1II1l1.selectedTitle, function(ll1I11lll1II) IIlIIl1II1l1.selectedTitle = ll1I11lll1II end)

local l1I1lII11III = l11lI1Illl1I[#l11lI1Illl1I]
l1I1lII11III.OnOpen = function()
    task.spawn(function()
        if not l1lIlIl1I1Il then return end
        local ll11III11Il1 = l1lIlIl1I1Il:InvokeServer(false)
        local IlIll11IlI1I = (type(ll11III11Il1) == "table" and type(ll11III11Il1[1]) == "table") and ll11III11Il1[1] or ll11III11Il1
        if not (type(IlIll11IlI1I) == "table" and IlIll11IlI1I.unlocked and IlIll11IlI1I.titlePity) then return end

        local IlIIIl1IIIII = {}
        for _, title in ipairs(IlIll11IlI1I.unlocked) do IlIIIl1IIIII[title] = true end

        local llI1IIlIIII1 = {}
        for _, titleName in ipairs(l1lIIll1lIIl) do
            if not IlIIIl1IIIII[titleName] then
                local I1I1Il1lllll = l1lllI1IlIlI[titleName]
                if I1I1Il1lllll and I1I1Il1lllll.pityKey and I1I1Il1lllll.pityMax then
                    local I11lllIIl1Il = IlIll11IlI1I.titlePity[I1I1Il1lllll.pityKey] or 0
                    table.insert(llI1IIlIIII1, string.format("%s [%d/%d]", titleName, I11lllIIl1Il, I1I1Il1lllll.pityMax))
                else
                    table.insert(llI1IIlIIII1, titleName)
                end
            end
        end
        table.sort(llI1IIlIIII1)
        
        lI1llIl1l11l.Update(llI1IIlIIII1, IIlIIl1II1l1.selectedTitle)
    end)
end

local I11ll11I1lI1 = l11lIIl111ll:CreateToggle("Auto Farm Title", IIlIIl1II1l1.autoFarmTitle, function(ll1I11lll1II)
    IIlIIl1II1l1.autoFarmTitle = ll1I11lll1II
    ll11Il11l11l() 
    if ll1I11lll1II and l1lIlIl1I1Il then
        task.spawn(function()
            pcall(function()
                local ll11III11Il1 = l1lIlIl1I1Il:InvokeServer(false)
                local IlIll11IlI1I = (type(ll11III11Il1) == "table" and type(ll11III11Il1[1]) == "table") and ll11III11Il1[1] or ll11III11Il1
                if type(IlIll11IlI1I) == "table" and IlIll11IlI1I.unlocked then
                    local lll1IIllI1I1 = {}
                    for _, title in ipairs(IlIll11IlI1I.unlocked) do
                        lll1IIllI1I1[title] = true
                    end
                    l11Ill1l1l1I = lll1IIllI1I1
                end
            end)
        end)
    end
end)
l11lIIl111ll:CreateToggle("Hop If No Boss", IIlIIl1II1l1.hopForTitle, function(ll1I11lll1II) IIlIIl1II1l1.hopForTitle = ll1I11lll1II; ll11Il11l11l() end)

l11lIIl111ll:CreateSection("Auto Farm Items")
l11lIIl111ll:CreateMultiDropdown("Common", {"Wood", "Common Chest"}, IIlIIl1II1l1.farmCommon, function(ll1I11lll1II) IIlIIl1II1l1.farmCommon = ll1I11lll1II end)
l11lIIl111ll:CreateMultiDropdown("Rare", {"Energy Core", "Iron", "Rare Chest", "Haki Color Reroll"}, IIlIIl1II1l1.farmRare, function(ll1I11lll1II) IIlIIl1II1l1.farmRare = ll1I11lll1II end)
l11lIIl111ll:CreateMultiDropdown("Epic", {"Abyss Edge", "Awakened Cursed Finger", "Black Frost", "Boss Key", "Boss Ticket", "Broken Sword", "Cursed Finger", "Divine Fragment", "Dungeon Key", "Dungeon Token", "Epic Chest", "Flash Impact", "Heart", "Illusion Prism", "Limitless Key", "Limitless Ring", "Malevolent Key", "Mirage Pen", "Monarch Core", "Obsidian", "Race Reroll", "Reversal Pulse", "Sage Pulse", "Slime Shard", "Soul Fragment", "Throne Remnant", "Trait Reroll", "Umbral Capsule", "Vessel Ring", "Void Fragment", "Worthiness Fragment", "Wyrm Brand"}, IIlIIl1II1l1.farmEpic, function(ll1I11lll1II) IIlIIl1II1l1.farmEpic = ll1I11lll1II end)
l11lIIl111ll:CreateMultiDropdown("Legendary", {"Ancient Shard", "Blue Singularity", "Calamity Seal", "Clan Reroll", "Cursed Talisman", "Dark Ring", "Dismantle Fang", "Divergent Pulse", "Energy Shard", "Golden Essence", "Infinity Core", "Jade Tablet", "Legendary Chest", "Malevolent Soul", "Monarch Essence", "Mythril", "Radiant Core", "Reiatsu Core", "Sacred Bow", "Shadow Essence", "Silver Requiem", "Six Eye", "Slime Remnant", "Soul Amulet", "Spiritual Core", "Tempest Seal", "Void Seed"}, IIlIIl1II1l1.farmLegendary, function(ll1I11lll1II) IIlIIl1II1l1.farmLegendary = ll1I11lll1II end)
l11lIIl111ll:CreateMultiDropdown("Mythical", {"Adamantite", "Atomic Core", "Blood Ring", "Casull", "Conqueror Fragment", "Crimson Heart", "Cursed Flesh", "Imperial Seal", "Infinity Essence", "Kamish Dagger", "Mythical Chest", "Phantasm Core", "Pink Gem", "Shadow Crystal", "Shadow Heart", "Slime Core", "Soul Flame"}, IIlIIl1II1l1.farmMythical, function(ll1I11lll1II) IIlIIl1II1l1.farmMythical = ll1I11lll1II end)
l11lIIl111ll:CreateMultiDropdown("Secret", {"Aura Crate", "Cosmetic Crate", "Secret Chest"}, IIlIIl1II1l1.farmSecret, function(ll1I11lll1II) IIlIIl1II1l1.farmSecret = ll1I11lll1II end)
l11lIIl111ll:CreateToggle("Auto Farm Items", IIlIIl1II1l1.autoFarmItems, function(ll1I11lll1II) IIlIIl1II1l1.autoFarmItems = ll1I11lll1II; ll11Il11l11l() end)
l11lIIl111ll:CreateSlider("Switch Time (Sec)", 10, 600, IIlIIl1II1l1.itemFarmDuration, function(ll1I11lll1II) IIlIIl1II1l1.itemFarmDuration = ll1I11lll1II end)

local l1ll11lll11l = llIIllIllI1l:CreateTab("BOSS")
l1ll11lll11l:CreateSection("Boss Hunt")

l1ll11lll11l:CreateDropdown("Select Boss", lIIIIIl11lIl, "None", function(ll1I11lll1II)
    IIlIIl1II1l1.selectedBoss = ll1I11lll1II
    print("Selected Boss:", ll1I11lll1II)
end)

l1ll11lll11l:CreateToggle("Auto Kill Boss", IIlIIl1II1l1.AutoBossActive, function(ll1I11lll1II)
    IIlIIl1II1l1.AutoBossActive = ll1I11lll1II
    print("Auto Boss set to:", ll1I11lll1II)
    ll11Il11l11l()
end)
l1ll11lll11l:CreateToggle("Auto Kill All Bosses", IIlIIl1II1l1.AutoAllBossActive, function(ll1I11lll1II)
    IIlIIl1II1l1.AutoAllBossActive = ll1I11lll1II
    print("Auto All Bosses set to:", ll1I11lll1II)
    ll11Il11l11l()
end)
l1ll11lll11l:CreateToggle("Auto Hop (All Bosses)", IIlIIl1II1l1.autoHopAllBosses, function(ll1I11lll1II)
    IIlIIl1II1l1.autoHopAllBosses = ll1I11lll1II
    ll11Il11l11l()
end)

l1ll11lll11l:CreateSection("Auto Pity System")
local IlIII1I11Il1 = {"AtomicBoss", "TrueAizenBoss", "AnosBoss", "RimuruBoss", "StrongestofTodayBoss", "StrongestinHistoryBoss", "SaberBoss", "QinShiBoss", "IchigoBoss", "GilgameshBoss", "BlessedMaidenBoss", "SaberAlterBoss", "MoonSlayerBoss"}
l1ll11lll11l:CreateMultiDropdown("1. Target Boss:", IlIII1I11Il1, IIlIIl1II1l1.pityBuilderBosses, function(ll1I11lll1II) IIlIIl1II1l1.pityBuilderBosses = ll1I11lll1II end)
l1ll11lll11l:CreateDropdown("2. Pity Target", lIIIIIl11lIl, IIlIIl1II1l1.pitySummonBoss, function(ll1I11lll1II) IIlIIl1II1l1.pitySummonBoss = ll1I11lll1II end)
l1ll11lll11l:CreateDropdown("3. Difficulty", {"Normal", "Medium", "Hard", "Extreme"}, IIlIIl1II1l1.pitySummonDiff, function(ll1I11lll1II) IIlIIl1II1l1.pitySummonDiff = ll1I11lll1II end)
lIlllll1Il11 = l1ll11lll11l:CreateLabel("Current Pity: " .. (_G.JomHub_BossPity or 0) .. "/25", IlI1l1llIlIl.Accent)
l1ll11lll11l:CreateToggle("Start Auto Pity", IIlIIl1II1l1.autoSummonPity, function(ll1I11lll1II) 
    IIlIIl1II1l1.autoSummonPity = ll1I11lll1II 
    ll11Il11l11l()
    if not ll1I11lll1II and not IIlIIl1II1l1.autoHopPity then updatePity(0) end
end)
l1ll11lll11l:CreateToggle("START FULLY AUTOMATED PITY (HOP)", IIlIIl1II1l1.autoHopPity, function(ll1I11lll1II) 
    IIlIIl1II1l1.autoHopPity = ll1I11lll1II 
    ll11Il11l11l()
    if not ll1I11lll1II and not IIlIIl1II1l1.autoSummonPity then updatePity(0) end
end)

local l1I1IIIll1ll = llIIllIllI1l:CreateTab("DUNGEON")
l1I1IIIll1ll:CreateSection("Dungeon Settings")
l1I1IIIll1ll:CreateDropdown("Dungeon Type", {"CidDungeon", "RuneDungeon", "DoubleDungeon", "BossRush"}, IIlIIl1II1l1.dungeonType, function(ll1I11lll1II) IIlIIl1II1l1.dungeonType = ll1I11lll1II end)
l1I1IIIll1ll:CreateDropdown("Difficulty", {"Easy", "Medium", "Hard", "Extreme"}, IIlIIl1II1l1.dungeonDiff, function(ll1I11lll1II) IIlIIl1II1l1.dungeonDiff = ll1I11lll1II end)
l1I1IIIll1ll:CreateDropdown("Dungeon Pos", {"Above", "Behind"}, IIlIIl1II1l1.dungeonPos, function(ll1I11lll1II) IIlIIl1II1l1.dungeonPos = ll1I11lll1II end)
l1I1IIIll1ll:CreateToggle("Auto Dungeon", IIlIIl1II1l1.autoDungeon, function(ll1I11lll1II) 
    IIlIIl1II1l1.autoDungeon = ll1I11lll1II 
    ll11Il11l11l()
end)

l1I1IIIll1ll:CreateSection("Infinite Tower")
l1I1IIIll1ll:CreateDropdown("Tower Pos", {"Above", "Behind"}, IIlIIl1II1l1.infiniteTowerPos, function(ll1I11lll1II) IIlIIl1II1l1.infiniteTowerPos = ll1I11lll1II end)
l1I1IIIll1ll:CreateToggle("Auto Infinite Tower", IIlIIl1II1l1.autoInfiniteTower, function(ll1I11lll1II) 
    IIlIIl1II1l1.autoInfiniteTower = ll1I11lll1II 
    ll11Il11l11l()
end)

local IIll11l11lll = llIIllIllI1l:CreateTab("AFK")
IIll11l11lll:CreateSection("Multi-Island AFK Farm")

local IIII111IlIlI = {}
for name, _ in pairs(I111ll1I111l) do
    table.insert(IIII111IlIlI, name)
end
table.sort(IIII111IlIlI)

IIll11l11lll:CreateMultiDropdown("Select Islands", IIII111IlIlI, IIlIIl1II1l1.afkIslands, function(ll1I11lll1II) IIlIIl1II1l1.afkIslands = ll1I11lll1II end)
IIll11l11lll:CreateToggle("Start AFK Farm", IIlIIl1II1l1.afkModeActive, function(ll1I11lll1II) 
    IIlIIl1II1l1.afkModeActive = ll1I11lll1II
    ll11Il11l11l() 
end)

local I1I1lIIIl11l = llIIllIllI1l:CreateTab("MISC")
I1I1lIIIl11l:CreateSection("Auto Summon")
local IllI1lll1l1I = {
    "SaberBoss", "QinShiBoss", "IchigoBoss", "GilgameshBoss", "GojoBoss",
    "BlessedMaidenBoss", "SaberAlterBoss", "AtomicBoss", "TrueAizenBoss",
    "AnosBoss", "RimuruBoss", "StrongestofTodayBoss", "StrongestinHistoryBoss", "MoonSlayerBoss"
}
I1I1lIIIl11l:CreateMultiDropdown("Summon Targets", IllI1lll1l1I, IIlIIl1II1l1.summonTargets, function(ll1I11lll1II) IIlIIl1II1l1.summonTargets = ll1I11lll1II end)
I1I1lIIIl11l:CreateDropdown("Difficulty", {"Normal", "Medium", "Hard", "Extreme"}, IIlIIl1II1l1.summonDiff, function(ll1I11lll1II) IIlIIl1II1l1.summonDiff = ll1I11lll1II end)
I1I1lIIIl11l:CreateToggle("Auto Summon Boss", IIlIIl1II1l1.autoSummon, function(ll1I11lll1II) 
    IIlIIl1II1l1.autoSummon = ll1I11lll1II 
    ll11Il11l11l()
end)

I1I1lIIIl11l:CreateSection("Config Management")
I1I1lIIIl11l:CreateButton("Clear / Delete Config", function()
    local l1IllII1l1ll = false
    if delfolder then
        local I1l1IllII1lI = pcall(function() delfolder("JomHUB_Configs") end)
        if I1l1IllII1lI then l1IllII1l1ll = true end
    end
    if not l1IllII1l1ll and delfile and listfiles then
        pcall(function()
            for _, file in ipairs(listfiles("JomHUB_Configs")) do
                pcall(delfile, file)
            end
        end)
    end
    
    -- Failsafe to instantly stop auto-loading if delete fails
    if writefile then
        pcall(function()
            writefile("JomHUB_Configs/JomHubMobile_Save.json", "")
        end)
    end
end)

local I1lIl11lIlll = llIIllIllI1l:CreateTab("SETTING")
I1lIl11lIlll:CreateSection("Performance Optimization")
I1lIl11lIlll:CreateButton("Extreme FPS Boost (Map)", function()
    local Illl111IIl11 = game:GetService("Lighting")
    Illl111IIl11.GlobalShadows = false
    Illl111IIl11.FogEnd = 9e9
    pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") then
            v.Material = Enum.Material.SmoothPlastic
            v.Reflectance = 0
        elseif v:IsA("Decal") or v:IsA("Texture") then
            v.Transparency = 1
        elseif v:IsA("ParticleEmitter") or v:IsA("Trail") then
            v.Enabled = false
        end
    end
end)
I1lIl11lIlll:CreateButton("Disable Shadows", function()
    game:GetService("Lighting").GlobalShadows = false
end)
I1lIl11lIlll:CreateButton("Full Bright Mode", function()
    game:GetService("Lighting").Brightness = 2
    game:GetService("Lighting").ClockTime = 14
    game:GetService("Lighting").FogEnd = 100000
    game:GetService("Lighting").GlobalShadows = false
    game:GetService("Lighting").OutdoorAmbient = Color3.fromRGB(128, 128, 128)
end)

-- =========================================================
-- LOADING SCREEN SEQUENCE
-- =========================================================
local I1II1IIlllI1 = Instance.new("Frame")
I1II1IIlllI1.Size = UDim2.new(0, 250, 0, 100)
I1II1IIlllI1.Position = UDim2.new(0.5, 0, 0.5, 0)
I1II1IIlllI1.AnchorPoint = Vector2.new(0.5, 0.5)
I1II1IIlllI1.BackgroundColor3 = IlI1l1llIlIl.BG
I1II1IIlllI1.BorderSizePixel = 0
I1II1IIlllI1.ZIndex = 200
I1II1IIlllI1.Parent = IllII11111Il
round(I1II1IIlllI1, 8)

local lIlI1llII11I = createLabel(I1II1IIlllI1, "JOMHUB", Enum.TextXAlignment.Center, Enum.Font.GothamBold, 24, IlI1l1llIlIl.Accent)
lIlI1llII11I.Size = UDim2.new(1, 0, 0, 30); lIlI1llII11I.Position = UDim2.new(0, 0, 0, 15); lIlI1llII11I.ZIndex = 201

local lIl1IlII111I = createLabel(I1II1IIlllI1, "Initializing...", Enum.TextXAlignment.Center, Enum.Font.Gotham, 12, IlI1l1llIlIl.Text)
lIl1IlII111I.Size = UDim2.new(1, 0, 0, 20); lIl1IlII111I.Position = UDim2.new(0, 0, 0, 45); lIl1IlII111I.ZIndex = 201

local l1II1I1Illll = Instance.new("Frame")
l1II1I1Illll.Size = UDim2.new(0.8, 0, 0, 6); l1II1I1Illll.Position = UDim2.new(0.1, 0, 0, 75); l1II1I1Illll.BackgroundColor3 = IlI1l1llIlIl.TopBar; l1II1I1Illll.BorderSizePixel = 0; l1II1I1Illll.ZIndex = 201; l1II1I1Illll.Parent = I1II1IIlllI1; round(l1II1I1Illll, 3)

local llll11I1I11l = Instance.new("Frame")
llll11I1I11l.Size = UDim2.new(0, 0, 1, 0); llll11I1I11l.BackgroundColor3 = IlI1l1llIlIl.Accent; llll11I1I11l.BorderSizePixel = 0; llll11I1I11l.ZIndex = 202; llll11I1I11l.Parent = l1II1I1Illll; round(llll11I1I11l, 3)

task.spawn(function()
    local l111lI11lll1 = {
        {t = "Hooking Game Engine...", p = 0.3, d = 0.6},
        {t = "LOADING ASSETS...", p = 0.6, d = 0.7},
        {t = "Bypassing Anti-Cheat...", p = 0.85, d = 0.6},
        {t = "Initializing UI...", p = 1, d = 0.5}
    }
    for _, I1l1IllII1lI in ipairs(l111lI11lll1) do
        if lIl1IlII111I then lIl1IlII111I.Text = I1l1IllII1lI.t end
        if llll11I1I11l then l1I1I1llllIl:Create(llll11I1I11l, TweenInfo.new(I1l1IllII1lI.d), {Size = UDim2.new(I1l1IllII1lI.p, 0, 1, 0)}):Play() end
        task.wait(I1l1IllII1lI.d)
    end
    if lIl1IlII111I then lIl1IlII111I.Text = "Completed!" end
    task.wait(0.3)
    if I1II1IIlllI1 then
        l1I1I1llllIl:Create(I1II1IIlllI1, TweenInfo.new(0.5), {BackgroundTransparency = 1}):Play()
        l1I1I1llllIl:Create(lIlI1llII11I, TweenInfo.new(0.5), {TextTransparency = 1}):Play()
        l1I1I1llllIl:Create(lIl1IlII111I, TweenInfo.new(0.5), {TextTransparency = 1}):Play()
        l1I1I1llllIl:Create(l1II1I1Illll, TweenInfo.new(0.5), {BackgroundTransparency = 1}):Play()
        l1I1I1llllIl:Create(llll11I1I11l, TweenInfo.new(0.5), {BackgroundTransparency = 1}):Play()
        task.wait(0.5)
        I1II1IIlllI1:Destroy()
    end
    if l1IIl11I111I then l1IIl11I111I.Visible = true end
end)

-- =========================================================
-- GAME LOGIC & LOOPS (MOBILE ADAPTED)
-- =========================================================
local lI11lIIII1II = {
    { Level = 1, Quest = "QuestNPC1", Mob = "Thief", Portal = "Starter" },
    { Level = 100, Quest = "QuestNPC2", Mob = "ThiefBoss", Portal = "Starter" },
    { Level = 250, Quest = "QuestNPC3", Mob = "Monkey", Portal = "Jungle" },
    { Level = 500, Quest = "QuestNPC4", Mob = "MonkeyBoss", Portal = "Jungle" },
    { Level = 750, Quest = "QuestNPC5", Mob = "DesertBandit", Portal = "Desert" },
    { Level = 1000, Quest = "QuestNPC6", Mob = "DesertBoss", Portal = "Desert" },
    { Level = 1500, Quest = "QuestNPC7", Mob = "FrostRogue", Portal = "Snow" },
    { Level = 2000, Quest = "QuestNPC8", Mob = "SnowBoss", Portal = "Snow" },
    { Level = 3000, Quest = "QuestNPC9", Mob = "Sorcerer", Portal = "Shibuya" },
    { Level = 4000, Quest = "QuestNPC10", Mob = "PandaMiniBoss", Portal = "Shibuya" },
    { Level = 5000, Quest = "QuestNPC11", Mob = "Hollow", Portal = "HollowIsland" },
    { Level = 6250, Quest = "QuestNPC12", Mob = "StrongSorcerer", Portal = "Shinjuku" },
    { Level = 7000, Quest = "QuestNPC13", Mob = "Curse", Portal = "Shinjuku" },
    { Level = 8000, Quest = "QuestNPC14", Mob = "Slime", Portal = "Slime" },
    { Level = 9000, Quest = "QuestNPC15", Mob = "AcademyTeacher", Portal = "Academy" },
    { Level = 10000, Quest = "QuestNPC16", Mob = "Swordsman", Portal = "Judgement" },
    { Level = 10750, Quest = "QuestNPC17", Mob = "Quincy", Portal = "SoulDominion" },
    { Level = 11500, Quest = "QuestNPC18", Mob = "Ninja", Portal = "Ninja" },
    { Level = 12000, Quest = "QuestNPC19", Mob = "ArenaFighter", Portal = "Lawless" }
}

local function parseLevel(ll1I11lll1II)
    if type(ll1I11lll1II) == "number" then return ll1I11lll1II end
    if type(ll1I11lll1II) == "string" then
        local I1IlII1lllI1 = string.match(ll1I11lll1II, "%d+")
        if I1IlII1lllI1 then return tonumber(I1IlII1lllI1) end
    end
    return 1
end

local function getCurrentLevel()
    local IlIll11IlI1I = IIlllllIlll1:FindFirstChild("Data")
    if IlIll11IlI1I and IlIll11IlI1I:FindFirstChild("Level") then return parseLevel(IlIll11IlI1I.Level.Value) end
    local l11l1Il1lI11 = IIlllllIlll1:FindFirstChild("leaderstats")
    if l11l1Il1lI11 and l11l1Il1lI11:FindFirstChild("Level") then return parseLevel(l11l1Il1lI11.Level.Value) end
    if IIlllllIlll1:GetAttribute("Level") then return parseLevel(IIlllllIlll1:GetAttribute("Level")) end
    return 1
end

local l11II1l11l1I = {
    thief = "Starter", thiefboss = "Starter",
    monkey = "Jungle", monkeyboss = "Jungle",
    desertbandit = "Desert", desertboss = "Desert",
    frostrogue = "Snow", snowboss = "Snow", ragna = "Snow", ragnaboss = "Snow",
    jinwooboss = "Sailor", jinwoo = "Sailor", shadowboss = "Sailor", shadowmonarchboss = "Sailor",
    yujiboss = "Shibuya", sukunaboss = "Shibuya", gojoboss = "Shibuya", sorcererstudent = "Shibuya", pandasorcerer = "Shibuya", sorcerer = "Shibuya", pandaminiboss = "Shibuya", strongestoftodayboss = "Shibuya",        
    hollow = "HollowIsland", aizenboss = "HollowIsland", aizen = "HollowIsland",
    trueaizenboss = "SoulDominion",
    curse = "Shinjuku", strongsorcerer = "Shinjuku", strongestinhistoryboss = "Shinjuku", strongestoftodayboss = "Shinjuku",
    slimewarrior = "Slime", slime = "Slime", madokaboss = "Valentine", madoka = "Valentine", rimuruboss = "Slime",
    academyteacher = "Academy", anosboss = "Academy",
    swordsman = "Judgement", yamatoboss = "Judgement", yamato = "Judgement", alucardboss = "Sailor", alucard = "Sailor", qinshiboss = "Boss",
    quincy = "SoulDominion", ichigoboss = "Boss",
    saberboss = "Boss", saber = "Boss", gilgameshboss = "Boss", escanorboss = "Sailor",
    blessedmaidenboss = "Boss", saberalterboss = "Boss", moonslayerboss = "Boss", moonslayer = "Boss", atomicboss = "Lawless", atomic = "Lawless", strongestshinobiboss = "Ninja",
    ninja = "Ninja",
    arenafighter = "Lawless"
}

local l111lI1lIIII = llll1Il11Ill:WaitForChild("Remotes", 5)
local l1l1lI11llII = l111lI1lIIII and l111lI1lIIII:FindFirstChild("TeleportToPortal")
local IlIlII1lIllI = llll1Il11Ill:WaitForChild("CombatSystem", 5)
local I1I11IIIIlII = IlIlII1lIllI and IlIlII1lIllI:FindFirstChild("Remotes") and IlIlII1lIllI.Remotes:FindFirstChild("RequestHit")
local llI11llIIl1l = llll1Il11Ill:FindFirstChild("AbilitySystem")
local IIlIl1lIIl1I = llI11llIIl1l and llI11llIIl1l:FindFirstChild("Remotes") and llI11llIIl1l.Remotes:FindFirstChild("RequestAbility")

local II111II11III = llll1Il11Ill:WaitForChild("RemoteEvents", 5)
local llIII11l11lI = II111II11III and II111II11III:FindFirstChild("QuestAccept")
local I1l11II11lI1 = II111II11III and II111II11III:FindFirstChild("QuestComplete")
local I1I11Il111Il = II111II11III and II111II11III:FindFirstChild("QuestAbandon")

local lI11l11lllll = l111lI1lIIII and l111lI1lIIII:FindFirstChild("RequestDungeonPortal")
local IlI11lIIlIIl = l111lI1lIIII and l111lI1lIIII:FindFirstChild("DungeonWaveVote")

local Il11lI1lI11l = l111lI1lIIII and l111lI1lIIII:FindFirstChild("BossUIShow")
local IIIllllIlll1 = l111lI1lIIII and l111lI1lIIII:FindFirstChild("ShowNotification")
local lI1III1ll1l1 = l111lI1lIIII and l111lI1lIIII:FindFirstChild("OpenInfiniteTowerUI")

if Il11lI1lI11l then
    Il11lI1lI11l.OnClientEvent:Connect(function(IlIll11IlI1I)
        if type(IlIll11IlI1I) == "table" and IlIll11IlI1I.pity ~= nil then
            local llII111IlI1l = tonumber(IlIll11IlI1I.pity) or 0
            if llII111IlI1l > _G.JomHub_BossPity or llII111IlI1l == 0 then updatePity(llII111IlI1l) end 
        end
    end)
end
if IIIllllIlll1 then
    IIIllllIlll1.OnClientEvent:Connect(function(title, IlIll11IlI1I)
        if type(IlIll11IlI1I) == "table" and IlIll11IlI1I.message and IIlIIl1II1l1.autoDungeon and (string.find(IlIll11IlI1I.message, "difficulty") or string.find(IlIll11IlI1I.message, "vote") or string.find(IlIll11IlI1I.message, "normal")) then
            if IlI11lIIlIIl then pcall(function() IlI11lIIlIIl:FireServer(IIlIIl1II1l1.dungeonDiff) end) end
        end
    end)
end
if lI1III1ll1l1 then
    lI1III1ll1l1.OnClientEvent:Connect(function()
        if IIlIIl1II1l1.autoDungeon or IIlIIl1II1l1.autoInfiniteTower then
            if IlI11lIIlIIl then pcall(function() IlI11lIIlIIl:FireServer("start") end) end
            pcall(function()
                local llIl1IIII11l = IIlllllIlll1:FindFirstChild("PlayerGui")
                if llIl1IIII11l then
                    local I1l1lIIllIIl = llIl1IIII11l:FindFirstChild("InfiniteTowerUI") or llIl1IIII11l:FindFirstChild("TowerUI")
                    if I1l1lIIllIIl and I1l1lIIllIIl.Enabled then I1l1lIIllIIl.Enabled = false end
                end
            end)
        end
    end)
end

local l1111IIlI1Il = {"Combat", "Gojo", "Sukuna", "Qin Shi", "Yuji", "Alucard", "Strongest Of Today", "Strongest In History", "Gilgamesh", "Madoka", "Anos", "Blessed Maiden", "Saber Alter", "Strongest Shinobi", "King of heroes", "Curse king", "Limitless sorcerer", "Corrupted Excalibur", "Fists", "Brass Knuckles", "Fighting Style", "Gauntlets", "Dragon Gauntlets"}
local llIl111ll1II = {"Saber", "Katana", "Jinwoo", "Dark Blade", "Ragna", "Aizen", "Shadow", "Ichigo", "Rimuru", "Shadow Monarch", "Escanor", "True Aizen", "Yamato", "Abyssal Empress", "Atomic", "Gryphon", "Excalibur", "Sin of pride", "Solo hunter", "Manipulator", "True Manipulator", "Sword", "KatanaSword", "Cutlass", "Longsword", "Dual Katana"}
local I11ll1lI1I1l = {"Quake", "Invisible", "Flame", "Bomb", "Light"}

local function getWeaponsToUse()
    local lII11I1Il1ll = {}
    local II1I11I11l1l = IIlllllIlll1:FindFirstChild("Backpack")
    local ll11IlI1I1I1 = IIlllllIlll1.Character
    local function checkList(list)
        if ll11IlI1I1I1 then
            for _, tool in ipairs(ll11IlI1I1I1:GetChildren()) do
                if tool:IsA("Tool") then
                    for _, name in ipairs(list) do
                        if string.lower(tool.Name) == string.lower(name) then return tool end
                    end
                end
            end
        end
        if II1I11I11l1l then
            for _, tool in ipairs(II1I11I11l1l:GetChildren()) do
                if tool:IsA("Tool") then
                    for _, name in ipairs(list) do
                        if string.lower(tool.Name) == string.lower(name) then return tool end
                    end
                end
            end
        end
        return nil
    end
    if IIlIIl1II1l1.autoMelee then local I1ll11l1l1l1 = checkList(l1111IIlI1Il); if I1ll11l1l1l1 then table.insert(lII11I1Il1ll, I1ll11l1l1l1) end end
    if IIlIIl1II1l1.autoSword then local I1ll11l1l1l1 = checkList(llIl111ll1II); if I1ll11l1l1l1 then table.insert(lII11I1Il1ll, I1ll11l1l1l1) end end
    if IIlIIl1II1l1.autoFruit then local I1ll11l1l1l1 = checkList(I11ll1lI1I1l); if I1ll11l1l1l1 then table.insert(lII11I1Il1ll, I1ll11l1l1l1) end end
    
    if #lII11I1Il1ll == 0 and II1I11I11l1l then
        local lIllIIIIIIl1 = ll11IlI1I1I1 and ll11IlI1I1I1:FindFirstChildOfClass("Tool") or II1I11I11l1l:FindFirstChildOfClass("Tool")
        if lIllIIIIIIl1 then table.insert(lII11I1Il1ll, lIllIIIIIIl1) end
    end
    return lII11I1Il1ll
end

local function ensureBodyVelocity(hrp, name)
    local lIl1IlI1Illl = hrp:FindFirstChild(name)
    if not lIl1IlI1Illl then
        lIl1IlI1Illl = Instance.new("BodyVelocity")
        lIl1IlI1Illl.Name = name
        lIl1IlI1Illl.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        lIl1IlI1Illl.Velocity = Vector3.zero
        lIl1IlI1Illl.Parent = hrp
    end
    return lIl1IlI1Illl
end

local function triggerBossSummon(bossName, diff)
    local l11III11lIl1 = llll1Il11Ill:FindFirstChild("RemoteEvents")
    local IlIll1I1I1ll = llll1Il11Ill:FindFirstChild("Remotes")
    pcall(function()
        if bossName == "AtomicBoss" and l11III11lIl1 and l11III11lIl1:FindFirstChild("RequestSpawnAtomic") then l11III11lIl1.RequestSpawnAtomic:FireServer(diff)
        elseif bossName == "TrueAizenBoss" and l11III11lIl1 and l11III11lIl1:FindFirstChild("RequestSpawnTrueAizen") then l11III11lIl1.RequestSpawnTrueAizen:FireServer(diff)
        elseif bossName == "AnosBoss" and IlIll1I1I1ll and IlIll1I1I1ll:FindFirstChild("RequestSpawnAnosBoss") then IlIll1I1I1ll.RequestSpawnAnosBoss:FireServer("Anos", diff)
        elseif bossName == "RimuruBoss" and l11III11lIl1 and l11III11lIl1:FindFirstChild("RequestSpawnRimuru") then l11III11lIl1.RequestSpawnRimuru:FireServer(diff)
        elseif bossName == "StrongestofTodayBoss" and IlIll1I1I1ll and IlIll1I1I1ll:FindFirstChild("RequestSpawnStrongestBoss") then IlIll1I1I1ll.RequestSpawnStrongestBoss:FireServer("StrongestToday", diff)
        elseif bossName == "StrongestinHistoryBoss" and IlIll1I1I1ll and IlIll1I1I1ll:FindFirstChild("RequestSpawnStrongestBoss") then IlIll1I1I1ll.RequestSpawnStrongestBoss:FireServer("StrongestHistory", diff)
        elseif bossName == "SaberBoss" and IlIll1I1I1ll and IlIll1I1I1ll:FindFirstChild("RequestSummonBoss") then IlIll1I1I1ll.RequestSummonBoss:FireServer("SaberBoss")
        elseif bossName == "QinShiBoss" and IlIll1I1I1ll and IlIll1I1I1ll:FindFirstChild("RequestSummonBoss") then IlIll1I1I1ll.RequestSummonBoss:FireServer("QinShiBoss")
        elseif bossName == "IchigoBoss" and IlIll1I1I1ll and IlIll1I1I1ll:FindFirstChild("RequestSummonBoss") then IlIll1I1I1ll.RequestSummonBoss:FireServer("IchigoBoss")
        elseif bossName == "GilgameshBoss" and IlIll1I1I1ll and IlIll1I1I1ll:FindFirstChild("RequestSummonBoss") then IlIll1I1I1ll.RequestSummonBoss:FireServer("GilgameshBoss", diff)
        elseif bossName == "BlessedMaidenBoss" and IlIll1I1I1ll and IlIll1I1I1ll:FindFirstChild("RequestSummonBoss") then IlIll1I1I1ll.RequestSummonBoss:FireServer("BlessedMaidenBoss", diff)
        elseif bossName == "SaberAlterBoss" and IlIll1I1I1ll and IlIll1I1I1ll:FindFirstChild("RequestSummonBoss") then IlIll1I1I1ll.RequestSummonBoss:FireServer("SaberAlterBoss", diff)
        elseif bossName == "MoonSlayerBoss" and IlIll1I1I1ll and IlIll1I1I1ll:FindFirstChild("RequestSummonBoss") then IlIll1I1I1ll.RequestSummonBoss:FireServer("MoonSlayerBoss", diff)
        end
    end)
end

local function executeAttacks(targetObj, wep)
    if not targetObj then return end
    if I1I11IIIIlII then pcall(function() I1I11IIIIlII:FireServer(targetObj) end) end

    if IIlIl1lIIl1I then
        local lI1I1I11lllI = {}
        if wep and typeof(wep) == "Instance" then
            local II1I1l111III = string.lower(wep.Name)
            local IlllllllllI1, II1I11II1lll, l11l11I1111l = false, false, false
            for _, v in ipairs(l1111IIlI1Il) do if string.lower(v) == II1I1l111III then IlllllllllI1 = true break end end
            if not IlllllllllI1 then for _, v in ipairs(llIl111ll1II) do if string.lower(v) == II1I1l111III then II1I11II1lll = true break end end end
            if not IlllllllllI1 and not II1I11II1lll then for _, v in ipairs(I11ll1lI1I1l) do if string.lower(v) == II1I1l111III then l11l11I1111l = true break end end end
            
            if IlllllllllI1 then lI1I1I11lllI = IIlIIl1II1l1.autoMeleeSkills or {}
            elseif II1I11II1lll then lI1I1I11lllI = IIlIIl1II1l1.autoSwordSkills or {}
            elseif l11l11I1111l then lI1I1I11lllI = IIlIIl1II1l1.autoFruitSkills or {}
            end
        end

        local ll1I1IIIllll = {Z=1, X=2, C=3, V=4, F=5}
        local Il1lIIl1I1Il = {"Skill Z", "Skill X", "Skill C", "Skill V", "Skill F"}
        
        local II1IlIII11Il = IIlllllIlll1:FindFirstChild("PlayerGui") and IIlllllIlll1.PlayerGui:FindFirstChild("CooldownUI")
        local l1IIl1I1III1 = II1IlIII11Il and II1IlIII11Il:FindFirstChild("MainFrame")

        for _, skillName in ipairs(Il1lIIl1I1Il) do
            if lI1I1I11lllI[skillName] then
                local Il1lI1l1IIll = string.match(skillName, "%s(%w)$")
                local I1lIlII11l11 = ll1I1IIIllll[Il1lI1l1IIll]
                
                if I1lIlII11l11 and wep then
                    local Illll1Illl1I = false
                    if l1IIl1I1III1 then
                        local Ill11IIlll11 = wep.Name:gsub(" ", "")
                        local l1Il11II1l1I = "Cooldown_" .. Ill11IIlll11 .. "_Skill " .. I1lIlII11l11
                        if l1IIl1I1III1:FindFirstChild(l1Il11II1l1I) then Illll1Illl1I = true end
                    end

                    if not Illll1Illl1I then
                        pcall(function() IIlIl1lIIl1I:FireServer(I1lIlII11l11) end)
                        task.wait(0.15) -- Respect global cooldown before trying next skill
                    end
                end
            end
        end
    end
end

local function getPortalForMob(mobName)
    if not mobName or mobName == "" then return nil end
    local lll111IIlIl1 = string.lower(string.gsub(mobName:gsub("%d+$", ""), "%s+", ""))
    return l11II1l11l1I[lll111IIlIl1] or "Starter"
end

local function checkBossAlive(bName)
    local Illl11lI11lI = III1lI111lIl:FindFirstChild("NPCs")
    if Illl11lI11lI then
        local l11l1I1IlIII = string.lower(string.gsub(bName, "%s+", ""))
        local IIII1lIl11Il = string.gsub(l11l1I1IlIII, "boss", "")
        for _, npc in ipairs(Illl11lI11lI:GetChildren()) do
            local IllIlllI1III = npc.Name:gsub("%d+$", "")
            IllIlllI1III = IllIlllI1III:gsub("_.*", "")
            local l11l11lll1Il = string.lower(string.gsub(IllIlllI1III, "%s+", ""))
            if l11l11lll1Il == l11l1I1IlIII then
                local lIIl11II1llI = npc:FindFirstChild("Humanoid")
                if lIIl11II1llI and lIIl11II1llI.Health > 0 then return true end
            elseif l11l11lll1Il == IIII1lIl11Il then
                local lIIl11II1llI = npc:FindFirstChild("Humanoid")
                if lIIl11II1llI and lIIl11II1llI.Health > 0 and lIIl11II1llI.MaxHealth > 5000 then return true end
            end
        end
    end
    return false
end

local function teleportToIsland(portalName, isAFK)
    if not portalName or portalName == "" then return false end
    if not isAFK and IIlIIl1II1l1.lastPortal == portalName then return true end

    -- Save state before teleporting to a new island to preserve settings
    if ll11Il11l11l then 
        ll11Il11l11l() 
        task.wait(0.2) -- Small buffer to let the file save complete safely
    end

    local lIlIIIlllIll = I111ll1I111l[portalName] or (portalName .. "Island")
    
    if l1l1lI11llII then
        pcall(function() l1l1lI11llII:FireServer(portalName) end)
    end

    local II1IIllllI1l = tick()
    local llIIlI11IIll = false
    local IIIl1ll1ll11 = isAFK and 7 or 10
    local I11111111IlI = isAFK and 0.1 or 0.2
    while tick() - II1IIllllI1l < IIIl1ll1ll11 do
        local lIII11l11Ill = III1lI111lIl:FindFirstChild(lIlIIIlllIll)
        if lIII11l11Ill then
            -- Wait for the specific portal part to confirm arrival, this is more reliable
            local I1ll1111I1ll = lIII11l11Ill:FindFirstChild("Portal_" .. portalName)
            if I1ll1111I1ll then
                llIIlI11IIll = true
                break
            end
        end
        task.wait(I11111111IlI)
    end

    if llIIlI11IIll then
        IIlIIl1II1l1.lastPortal = portalName
        task.wait(isAFK and 0.5 or 1) -- buffer after portal renders
        return true
    else
        IIlIIl1II1l1.lastPortal = "" -- Reset if failed
        return false
    end
end

local function getFarmPosition(targetRoot, baseDistance, posType)
    local Ill1lllII1II = targetRoot.Position
    if posType == "Above" then 
        local l1Illll1l1ll = Ill1lllII1II + Vector3.new(0, baseDistance, 0)
        return CFrame.new(l1Illll1l1ll) * CFrame.Angles(math.rad(-90), 0, 0)
    else
        local II1lll1Ill1l = (targetRoot.CFrame * CFrame.new(0, 0, baseDistance)).Position
        return CFrame.lookAt(II1lll1Ill1l, Ill1lllII1II)
    end
end

local function SmartTeleport(targetCFrame)
    local ll11IlI1I1I1 = IIlllllIlll1.Character
    local I1lIIl1111Il = ll11IlI1I1I1 and ll11IlI1I1I1:FindFirstChild("HumanoidRootPart")
    if not I1lIIl1111Il then return end

    local III1llIl1I1I = { [75159314259063] = true, [99684056491472] = true, [123955125827131] = true, [96767841099256] = true }
    local IlIIl111IIl1 = III1llIl1I1I[game.PlaceId]
    local Illll1l1IlI1 = (game.PlaceId == 138368689293913)
    
    local l11IlIIlIllI = 150
    if (IIlIIl1II1l1.autoDungeon and IlIIl111IIl1) or (IIlIIl1II1l1.autoInfiniteTower and Illll1l1IlI1) then
        l11IlIIlIllI = 400 -- Faster tween speed for dungeons
    end

    local I11lllI1l111 = (I1lIIl1111Il.Position - targetCFrame.Position).Magnitude
    if I11lllI1l111 < 50 then 
        I1lIIl1111Il.CFrame = targetCFrame
        pcall(function() I1lIIl1111Il.AssemblyLinearVelocity = Vector3.zero end)
        return 
    end

    local I1111lI11I1I = math.max(0.1, I11lllI1l111 / l11IlIIlIllI)
    
    local lIl1IlI1Illl = ensureBodyVelocity(I1lIIl1111Il, "JomTeleportBV")

    local lIlIIIIII1l1 = TweenInfo.new(I1111lI11I1I, Enum.EasingStyle.Linear)
    local I1l1IIlI11lI = l1I1I1llllIl:Create(I1lIIl1111Il, lIlIIIIII1l1, {CFrame = targetCFrame})
    
    I1l1IIlI11lI:Play()
    
    local II1IIllllI1l = tick()
    while I1l1IIlI11lI.PlaybackState == Enum.PlaybackState.Playing do
        if not (IIlIIl1II1l1.AutoFarmActive or IIlIIl1II1l1.AutoLevelActive or IIlIIl1II1l1.AutoBossActive or IIlIIl1II1l1.AutoAllBossActive or IIlIIl1II1l1.autoSummonPity or IIlIIl1II1l1.autoHopPity or IIlIIl1II1l1.autoDungeon or IIlIIl1II1l1.autoInfiniteTower or IIlIIl1II1l1.autoFarmTitle or IIlIIl1II1l1.autoFarmItems or IIlIIl1II1l1.autoSummon) or (tick() - II1IIllllI1l > I1111lI11I1I + 1) then
            I1l1IIlI11lI:Cancel()
            break
        end
        task.wait()
    end
    
    if lIl1IlI1Illl then lIl1IlI1Illl:Destroy() end
end

task.spawn(function()
    while task.wait() do
        if not IIlIIl1II1l1.afkModeActive then
            local ll11IlI1I1I1 = IIlllllIlll1.Character
            if ll11IlI1I1I1 and ll11IlI1I1I1:FindFirstChild("HumanoidRootPart") then
                local I1llI11Il1II = ll11IlI1I1I1.HumanoidRootPart:FindFirstChild("JomAfkBV")
                if I1llI11Il1II then I1llI11Il1II:Destroy() end
            end
        end

        if IIlIIl1II1l1.afkModeActive then
            local ll11IlI1I1I1 = IIlllllIlll1.Character
            if not ll11IlI1I1I1 then task.wait(1); continue end
            local I1lIIl1111Il = ll11IlI1I1I1:FindFirstChild("HumanoidRootPart")
            local lIIl11II1llI = ll11IlI1I1I1:FindFirstChild("Humanoid")
            if not I1lIIl1111Il or not lIIl11II1llI or lIIl11II1llI.Health <= 0 then continue end

            for _, v in pairs(ll11IlI1I1I1:GetDescendants()) do
                if v:IsA("BasePart") then v.CanCollide = false end
            end

            local I1Ill11IlI1l = {}
            for name, l1Il1IlllIIl in pairs(IIlIIl1II1l1.afkIslands or {}) do
                if l1Il1IlllIIl then table.insert(I1Ill11IlI1l, name) end
            end
            table.sort(I1Ill11IlI1l)

            if #I1Ill11IlI1l == 0 then task.wait(1); continue end

            local l1lllI1l1lll = ll11IlI1I1I1:GetAttribute("AfkIslandIndex") or 1
            if l1lllI1l1lll > #I1Ill11IlI1l then l1lllI1l1lll = 1 end
            local lIlllIl1ll1I = I1Ill11IlI1l[l1lllI1l1lll]

            if IIlIIl1II1l1.lastPortal ~= lIlllIl1ll1I then
                print("[JOMHUB AFK] Switching to island: " .. lIlllIl1ll1I)
                local Il1l11lII11I = teleportToIsland(lIlllIl1ll1I, true)
                if Il1l11lII11I then task.wait(0.5) else task.wait(2) end
                continue
            end

            local Illl11lI11lI = III1lI111lIl:FindFirstChild("NPCs")
            local I11lIlI1lIlI = {}
            local I1Il11ll1III = {}
            if Illl11lI11lI then
                for _, npc in ipairs(Illl11lI11lI:GetChildren()) do
                    local IIl1lll11IlI = npc:FindFirstChild("Humanoid")
                    if IIl1lll11IlI and IIl1lll11IlI.Health > 0 then
                        local IllIlllI1III = npc.Name:gsub("%d+$", "")
                        IllIlllI1III = IllIlllI1III:gsub("_.*", "")
                        local l11l11lll1Il = string.lower(string.gsub(IllIlllI1III, "%s+", ""))
                        local lII11IllIlII = string.gsub(l11l11lll1Il, "boss", "")
                        
                        local lIllII1l1Ill = l11II1l11l1I[l11l11lll1Il] or l11II1l11l1I[lII11IllIlII]
                        if lIllII1l1Ill == lIlllIl1ll1I then
                            if string.find(string.lower(npc.Name), "boss") then
                                table.insert(I11lIlI1lIlI, npc)
                            else
                                table.insert(I1Il11ll1III, npc)
                            end
                        end
                    end
                end
            end
            
            local lIll1IIIll11 = {}
            if #I11lIlI1lIlI > 0 then
                lIll1IIIll11 = I11lIlI1lIlI
            else
                lIll1IIIll11 = I1Il11ll1III
            end

            if #lIll1IIIll11 > 0 then
                local llI1IIlIlII1 = ensureBodyVelocity(I1lIIl1111Il, "JomAfkBV")
                local lII11I1Il1ll = getWeaponsToUse()
                local lII111I1Il11 = #lII11I1Il1ll > 0 and lII11I1Il1ll or {false}

                for _, target in ipairs(lIll1IIIll11) do
                    if not IIlIIl1II1l1.afkModeActive then break end
                    if target and target.Parent and target:FindFirstChild("Humanoid") and target.Humanoid.Health > 0 then
                        local IIllI11ll111 = target:FindFirstChild("HumanoidRootPart") or target:FindFirstChildWhichIsA("BasePart")
                        if IIllI11ll111 then
                            local lI1lI111111I = getFarmPosition(IIllI11ll111, IIlIIl1II1l1.farmDistance, IIlIIl1II1l1.farmPos)
                            
                            if (I1lIIl1111Il.Position - lI1lI111111I.Position).Magnitude > 5 then
                                I1lIIl1111Il.CFrame = lI1lI111111I
                            end
                            I1lIIl1111Il.Velocity = Vector3.zero
                            pcall(function() I1lIIl1111Il.AssemblyLinearVelocity = Vector3.zero end)

                            for _, wep in ipairs(lII111I1Il11) do
                                if wep and typeof(wep) == "Instance" and wep.Parent ~= ll11IlI1I1I1 then
                                    pcall(function() lIIl11II1llI:EquipTool(wep) end)
                                    task.wait(0.05)
                                end
                                executeAttacks(target, wep)
                            end
                            task.wait(0.1)
                        end
                    end
                end
            else
                local llI1IIlIlII1 = I1lIIl1111Il:FindFirstChild("JomAfkBV")
                if llI1IIlIlII1 then llI1IIlIlII1:Destroy() end

                print("[JOMHUB AFK] Island " .. lIlllIl1ll1I .. " cleared. Switching to next.")
                local lllIlI1IlIl1 = l1lllI1l1lll + 1
                if lllIlI1IlIl1 > #I1Ill11IlI1l then lllIlI1IlIl1 = 1 end
                ll11IlI1I1I1:SetAttribute("AfkIslandIndex", lllIlI1IlIl1)
                IIlIIl1II1l1.lastPortal = ""
                task.wait(1)
            end

            task.wait(0.1)
            continue
        end

        local lII11I11ll1l = IIlIIl1II1l1.AutoFarmActive or IIlIIl1II1l1.AutoLevelActive or IIlIIl1II1l1.AutoBossActive or IIlIIl1II1l1.AutoAllBossActive or IIlIIl1II1l1.autoSummonPity or IIlIIl1II1l1.autoHopPity or IIlIIl1II1l1.autoDungeon or IIlIIl1II1l1.autoInfiniteTower or IIlIIl1II1l1.autoFarmTitle or IIlIIl1II1l1.autoFarmItems or IIlIIl1II1l1.autoSummon
        if not lII11I11ll1l then
            IIlIIl1II1l1.lastPortal = "" -- Reset state if toggled off
            local ll11IlI1I1I1 = IIlllllIlll1.Character
            if ll11IlI1I1I1 and ll11IlI1I1I1:FindFirstChild("HumanoidRootPart") then
                local llI1IIlIlII1 = ll11IlI1I1I1.HumanoidRootPart:FindFirstChild("JomFarmBV")
                if llI1IIlIlII1 then llI1IIlIlII1:Destroy() end
            end
            task.wait(1)
            continue
        end
        
        local ll11IlI1I1I1 = IIlllllIlll1.Character
        if not ll11IlI1I1I1 then task.wait(1); continue end

        local III1llIl1I1I = { [75159314259063] = true, [99684056491472] = true, [123955125827131] = true, [96767841099256] = true }
        local IlIIl111IIl1 = III1llIl1I1I[game.PlaceId]

        local Illll1l1IlI1 = (game.PlaceId == 138368689293913)

        if (IIlIIl1II1l1.autoDungeon and not IlIIl111IIl1) or (IIlIIl1II1l1.autoInfiniteTower and not Illll1l1IlI1) then
            task.wait(1) -- Wait for the portal logic to teleport us
            continue
        end

        local IIIllIllIII1 = nil
        local l1I1I1IllI1I = ""
        if IIlIIl1II1l1.AutoLevelActive then
            local IlIlll11ll1I = getCurrentLevel()
            local lll1IlII111l = lI11lIIII1II[1]
            for _, tier in ipairs(lI11lIIII1II) do
                if IlIlll11ll1I >= tier.Level then lll1IlII111l = tier else break end
            end
            IIIllIllIII1 = lll1IlII111l.Mob
            l1I1I1IllI1I = lll1IlII111l.Quest

            local IlIIl1llll11 = IIlllllIlll1:FindFirstChild("PlayerGui") and IIlllllIlll1.PlayerGui:FindFirstChild("QuestUI")
            local Il11II1ll11I = IlIIl1llll11 and IlIIl1llll11:FindFirstChild("Quest") and IlIIl1llll11.Quest.Visible

            if IIlIIl1II1l1.lastAutoQuest ~= l1I1I1IllI1I then
                if I1I11Il111Il and IIlIIl1II1l1.lastAutoQuest ~= "" then
                    pcall(function() I1I11Il111Il:FireServer("repeatable"); I1I11Il111Il:FireServer("Abandon"); I1I11Il111Il:FireServer(IIlIIl1II1l1.lastAutoQuest); I1I11Il111Il:FireServer() end)
                end
                IIlIIl1II1l1.lastAutoQuest = l1I1I1IllI1I
                Il11II1ll11I = false -- Force accept new quest
            end
            
            if not Il11II1ll11I then
                local lI11l11lIl11 = ll11IlI1I1I1:GetAttribute("LastQuestAccept") or 0
                if tick() - lI11l11lIl11 > 1 then
                    ll11IlI1I1I1:SetAttribute("LastQuestAccept", tick())
                    if llIII11l11lI then pcall(function() llIII11l11lI:FireServer(l1I1I1IllI1I) end) end
                end
            end
            
            local l11IIl1lllI1 = ll11IlI1I1I1:GetAttribute("LastQuestComplete") or 0
            if tick() - l11IIl1lllI1 > 2 then
                ll11IlI1I1I1:SetAttribute("LastQuestComplete", tick())
                if I1l11II11lI1 then pcall(function() I1l11II11lI1:FireServer(l1I1I1IllI1I) end) end
            end

        elseif IIlIIl1II1l1.AutoFarmActive then
            IIIllIllIII1 = IIlIIl1II1l1.selectedMob
        elseif IIlIIl1II1l1.AutoBossActive then
            IIIllIllIII1 = IIlIIl1II1l1.selectedBoss
        elseif IIlIIl1II1l1.AutoAllBossActive then
            local Illl11lI11lI = III1lI111lIl:FindFirstChild("NPCs")
            local lII1l1111I1I = false
            
            -- 1. Prioritize ANY physical boss already loaded in workspace.NPCs
            if Illl11lI11lI then
                for _, npc in ipairs(Illl11lI11lI:GetChildren()) do
                    local lIIl11II1llI = npc:FindFirstChild("Humanoid")
                    if lIIl11II1llI and lIIl11II1llI.Health > 0 then
                        local IllIlllI1III = npc.Name:gsub("%d+$", "")
                        IllIlllI1III = IllIlllI1III:gsub("_.*", "")
                        local l11l11lll1Il = string.lower(string.gsub(IllIlllI1III, "%s+", ""))
                        
                        for _, bName in ipairs(lIIIIIl11lIl) do
                            local l11l1I1IlIII = string.lower(string.gsub(bName, "%s+", ""))
                            local IIII1lIl11Il = string.gsub(l11l1I1IlIII, "boss", "")
                            
                            if l11l11lll1Il == l11l1I1IlIII or l11l11lll1Il == IIII1lIl11Il then
                                IIIllIllIII1 = bName
                                lII1l1111I1I = true
                                break
                            end
                        end
                    end
                    if lII1l1111I1I then break end
                end
            end
            
            -- 2. If no physical boss found locally, rely on the remote global state
            if not IIIllIllIII1 then
                for _, bName in ipairs(lIIIIIl11lIl) do
                    if checkBossAlive(bName) then IIIllIllIII1 = bName; break end
                end
            end

            if not IIIllIllIII1 then
                if IIlIIl1II1l1.autoHopAllBosses then
                    if not ll11IlI1I1I1:GetAttribute("HopDelayStarted") then
                        ll11IlI1I1I1:SetAttribute("HopDelayStarted", tick())
                    end
                    if tick() - ll11IlI1I1I1:GetAttribute("HopDelayStarted") > 5 then
                        print("[JOMHUB] All bosses dead. Hopping server...")
                        ServerHop()
                        task.wait(10)
                    end
                end
            else
                ll11IlI1I1I1:SetAttribute("HopDelayStarted", nil)
            end
        elseif IIlIIl1II1l1.autoSummonPity or IIlIIl1II1l1.autoHopPity then
            local lIllll11IIIl = _G.JomHub_BossPity or 0
            local ll1l11lIIIIl = ""
            local II11ll1lIlll = false
            
            if lIllll11IIIl >= 24 then
                if not IIlIIl1II1l1.pitySummonBoss or IIlIIl1II1l1.pitySummonBoss == "None" then
                    ll1l11lIIIIl = "None"
                else
                    ll1l11lIIIIl = IIlIIl1II1l1.pitySummonBoss
                end
            else
                if IIlIIl1II1l1.autoHopPity then
                    local l11IIIIll1ll = {}
                    local IIl1IIIII1Il = {"GojoBoss", "YujiBoss", "YamatoBoss", "AlucardBoss", "StrongestShinobiBoss", "JinwooBoss", "SukunaBoss", "AizenBoss"}
                    for _, b in ipairs(IIl1IIIII1Il) do
                        if checkBossAlive(b) then table.insert(l11IIIIll1ll, b) end
                    end

                    if #l11IIIIll1ll > 0 then
                        local l1Il1IlllIIl = l11IIIIll1ll[1]
                        for _, b in ipairs(l11IIIIll1ll) do
                            if b ~= IIlIIl1II1l1.pitySummonBoss then l1Il1IlllIIl = b; break end
                        end
                        ll1l11lIIIIl = l1Il1IlllIIl
                    else
                        II11ll1lIlll = true
                    end
                else
                    local lII1II11Illl = {}
                    for k, v in pairs(IIlIIl1II1l1.pityBuilderBosses or {}) do if v then table.insert(lII1II11Illl, k) end end
                    table.sort(lII1II11Illl)
                    if #lII1II11Illl == 0 then lII1II11Illl = {"SaberBoss"} end
                    
                    local llIIll1lIlll = false
                    for _, b in ipairs(lII1II11Illl) do
                        if checkBossAlive(b) then 
                            ll1l11lIIIIl = b
                            llIIll1lIlll = true
                            if ll11IlI1I1I1:GetAttribute("SummonWait") then ll11IlI1I1I1:SetAttribute("SummonWait", nil) end
                            break 
                        end
                    end
                    if not llIIll1lIlll then
                        local llI1ll1llIIl = ll11IlI1I1I1:GetAttribute("PityBuilderIdx") or 1
                        if llI1ll1llIIl > #lII1II11Illl then llI1ll1llIIl = 1; ll11IlI1I1I1:SetAttribute("PityBuilderIdx", 1) end
                        
                        local llI11I1I1IlI = ll11IlI1I1I1:GetAttribute("SummonWait")
                        if llI11I1I1IlI then
                            if tick() - llI11I1I1IlI < 4 then
                                ll1l11lIIIIl = lII1II11Illl[llI1ll1llIIl]
                            else
                                ll11IlI1I1I1:SetAttribute("PityBuilderIdx", llI1ll1llIIl + 1)
                                ll11IlI1I1I1:SetAttribute("SummonWait", nil)
                            end
                        else
                            ll1l11lIIIIl = lII1II11Illl[llI1ll1llIIl]
                        end
                    end
                end
            end
            
            IIIllIllIII1 = ll1l11lIIIIl
            
            if II11ll1lIlll then
                if not ll11IlI1I1I1:GetAttribute("PityHopDelay") then ll11IlI1I1I1:SetAttribute("PityHopDelay", tick()) end
                if tick() - ll11IlI1I1I1:GetAttribute("PityHopDelay") > 5 then
                    print("[JOMHUB] AUTO HOP PITY: No world bosses alive. Hopping...")
                    ServerHop()
                    task.wait(10)
                end
                continue
            else
                ll11IlI1I1I1:SetAttribute("PityHopDelay", nil)
            end
        elseif IIlIIl1II1l1.autoFarmItems then
            local l111Il1lIl1I = {}
            for k, v in pairs(IIlIIl1II1l1.farmSecret or {}) do if v then table.insert(l111Il1lIl1I, k) end end
            for k, v in pairs(IIlIIl1II1l1.farmMythical or {}) do if v then table.insert(l111Il1lIl1I, k) end end
            for k, v in pairs(IIlIIl1II1l1.farmLegendary or {}) do if v then table.insert(l111Il1lIl1I, k) end end
            for k, v in pairs(IIlIIl1II1l1.farmEpic or {}) do if v then table.insert(l111Il1lIl1I, k) end end
            for k, v in pairs(IIlIIl1II1l1.farmRare or {}) do if v then table.insert(l111Il1lIl1I, k) end end
            for k, v in pairs(IIlIIl1II1l1.farmCommon or {}) do if v then table.insert(l111Il1lIl1I, k) end end

            table.sort(l111Il1lIl1I)
            if #l111Il1lIl1I > 0 then
                local llI1ll1llIIl = ll11IlI1I1I1:GetAttribute("ItemFarmIdx") or 1
                if llI1ll1llIIl > #l111Il1lIl1I then llI1ll1llIIl = 1; ll11IlI1I1I1:SetAttribute("ItemFarmIdx", llI1ll1llIIl) end
                
                local ll1II1II1l1I = l111Il1lIl1I[llI1ll1llIIl]
                local l1l1llIIllll = IIlI1lIIl1l1[ll1II1II1l1I]
                
                local I1l1llI1l1II = ll11IlI1I1I1:GetAttribute("ItemFarmTime")
                if not I1l1llI1l1II then 
                    I1l1llI1l1II = tick()
                    ll11IlI1I1I1:SetAttribute("ItemFarmTime", I1l1llI1l1II)
                end
                
                if tick() - I1l1llI1l1II >= IIlIIl1II1l1.itemFarmDuration then
                    ll11IlI1I1I1:SetAttribute("ItemFarmIdx", llI1ll1llIIl + 1)
                    ll11IlI1I1I1:SetAttribute("ItemFarmTime", tick())
                    task.wait(1)
                    continue
                end
                
                if type(l1l1llIIllll) == "table" then
                    local l1l111I11ll1 = false
                    -- First, iterate through the list to find an alive boss
                    for _, tName in ipairs(l1l1llIIllll) do
                        if string.find(string.lower(tName), "boss") and checkBossAlive(tName) then
                            IIIllIllIII1 = tName
                            l1l111I11ll1 = true
                            break
                        end
                    end

                    -- If no boss was found, cycle through the non-boss fallback mobs
                    if not l1l111I11ll1 then
                        local lI1lI11IIIl1 = {}
                        for _, tName in ipairs(l1l1llIIllll) do
                            if not string.find(string.lower(tName), "boss") then
                                table.insert(lI1lI11IIIl1, tName)
                            end
                        end

                        if #lI1lI11IIIl1 > 0 then
                            -- Use the main item farm timer to decide which fallback mob to farm
                            local I1lII11II111 = IIlIIl1II1l1.itemFarmDuration / #lI1lI11IIIl1
                            local IIIl11II1IIl = tick() - I1l1llI1l1II
                            local lI11llII1l11 = math.floor(IIIl11II1IIl / I1lII11II111) + 1
                            if lI11llII1l11 > #lI1lI11IIIl1 then lI11llII1l11 = #lI1lI11IIIl1 end
                            
                            IIIllIllIII1 = lI1lI11IIIl1[lI11llII1l11]
                        else
                            -- No bosses and no fallbacks, so switch to the next item immediately
                            ll11IlI1I1I1:SetAttribute("ItemFarmIdx", llI1ll1llIIl + 1)
                            ll11IlI1I1I1:SetAttribute("ItemFarmTime", tick())
                        end
                    end
                elseif l1l1llIIllll == "AutoLevel" then
                    local IlIlll11ll1I = getCurrentLevel()
                    local lll1IlII111l = lI11lIIII1II[1]
                    for _, tier in ipairs(lI11lIIII1II) do
                        if IlIlll11ll1I >= tier.Level then lll1IlII111l = tier else break end
                    end
                    IIIllIllIII1 = lll1IlII111l.Mob
                elseif l1l1llIIllll == "AllBosses" then
                    for _, bName in ipairs(lIIIIIl11lIl) do
                        if checkBossAlive(bName) then IIIllIllIII1 = bName; break end
                    end
                    if not IIIllIllIII1 then ll11IlI1I1I1:SetAttribute("ItemFarmIdx", llI1ll1llIIl + 1); ll11IlI1I1I1:SetAttribute("ItemFarmTime", tick()) end
                else
                    local lll1IIll1I11 = string.find(string.lower(l1l1llIIllll or ""), "boss")
                    if lll1IIll1I11 and not checkBossAlive(l1l1llIIllll) then ll11IlI1I1I1:SetAttribute("ItemFarmIdx", llI1ll1llIIl + 1); ll11IlI1I1I1:SetAttribute("ItemFarmTime", tick())
                    else IIIllIllIII1 = l1l1llIIllll end
                end
            end
        elseif IIlIIl1II1l1.autoFarmTitle and IIlIIl1II1l1.selectedTitle ~= "None" then
            if l11Ill1l1l1I[IIlIIl1II1l1.selectedTitle] then
                print("[JOMHUB] Title '" .. IIlIIl1II1l1.selectedTitle .. "' is already owned! Stopping Auto Farm Title.")
                IIlIIl1II1l1.autoFarmTitle = false
                ll11Il11l11l("AutoFarmTitle", false)
                if I11ll11I1lI1 then I11ll11I1lI1.Set(false) end
                IIIllIllIII1 = nil
                if ll11IlI1I1I1 and ll11IlI1I1I1:FindFirstChild("HumanoidRootPart") then
                    local llI1IIlIlII1 = ll11IlI1I1I1.HumanoidRootPart:FindFirstChild("JomFarmBV")
                    if llI1IIlIlII1 then llI1IIlIlII1:Destroy() end
                end
                task.wait(1)
                continue
            end

            local lIl11lI111l1 = II1lI1I1I1lI[IIlIIl1II1l1.selectedTitle]
            if not lIl11lI111l1 then continue end

            local I1IIl11l1I1l = nil
            if lIl11lI111l1.type == "BossKills" or lIl11lI111l1.type == "ItemDrops" then
                for _, bName in ipairs(lIIIIIl11lIl) do
                    if checkBossAlive(bName) then I1IIl11l1I1l = bName; break end
                end
            elseif lIl11lI111l1.type == "Boss" then
                if checkBossAlive(lIl11lI111l1.name) then
                    I1IIl11l1I1l = lIl11lI111l1.name
                end
            elseif lIl11lI111l1.type == "Dungeon" then
                if lIl11lI111l1.name == "InfiniteTower" then IIlIIl1II1l1.autoInfiniteTower = true end
                IIIllIllIII1 = nil -- Let dungeon logic handle it
                continue
            end

            if not I1IIl11l1I1l then
                if IIlIIl1II1l1.hopForTitle then
                    if not ll11IlI1I1I1:GetAttribute("TitleHopDelay") then ll11IlI1I1I1:SetAttribute("TitleHopDelay", tick()) end
                    if tick() - ll11IlI1I1I1:GetAttribute("TitleHopDelay") > 5 then
                        print("[JOMHUB] No title bosses found. Hopping server...")
                        ServerHop()
                        task.wait(10)
                    end
                end
                continue
            else
                ll11IlI1I1I1:SetAttribute("TitleHopDelay", nil)
                IIIllIllIII1 = I1IIl11l1I1l
            end
        elseif IIlIIl1II1l1.autoDungeon and IlIIl111IIl1 then
            IIIllIllIII1 = "Dungeon Mob" -- Placeholder name for logic
        elseif IIlIIl1II1l1.autoInfiniteTower and Illll1l1IlI1 then
            IIIllIllIII1 = "Tower Mob" -- Placeholder name for logic
        elseif IIlIIl1II1l1.autoSummon then
            local I1111I1l1I1I = {}
            for k, v in pairs(IIlIIl1II1l1.summonTargets or {}) do if v then table.insert(I1111I1l1I1I, k) end end
            table.sort(I1111I1l1I1I)

            if #I1111I1l1I1I > 0 then
                local llI1ll1llIIl = ll11IlI1I1I1:GetAttribute("SummonIdx") or 1
                if llI1ll1llIIl > #I1111I1l1I1I then llI1ll1llIIl = 1; ll11IlI1I1I1:SetAttribute("SummonIdx", 1) end
                
                local II1l1ll11Ill = I1111I1l1I1I[llI1ll1llIIl]

                -- If the boss is already alive, we don't want to attack it.
                -- We just want to move on to the next boss in our summon list.
                if checkBossAlive(II1l1ll11Ill) then
                    ll11IlI1I1I1:SetAttribute("SummonIdx", llI1ll1llIIl + 1)
                else
                    -- It's not alive, so let's check if we have the items to summon it.
                    local lIIlIIIlllII = lI1ll111lIlI[II1l1ll11Ill]
                    local IIIlIII1lIIl = true
                    if lIIlIIIlllII then
                        for item, amount in pairs(lIIlIIIlllII) do
                            if not lII1IIIIII1I[item] or lII1IIIIII1I[item] < amount then IIIlIII1lIIl = false; break end
                        end
                    end

                    if IIIlIII1lIIl then
                        if not ll11IlI1I1I1:GetAttribute("LastMiscSummon") or tick() - ll11IlI1I1I1:GetAttribute("LastMiscSummon") > 8 then
                            ll11IlI1I1I1:SetAttribute("LastMiscSummon", tick())
                            print("[JOMHUB] Auto Summoning " .. II1l1ll11Ill .. "...")
                            
                            local l11III11lIl1 = llll1Il11Ill:FindFirstChild("RemoteEvents")
                            local IlIll1I1I1ll = llll1Il11Ill:FindFirstChild("Remotes")
                            local ll11IlIII111 = IIlIIl1II1l1.summonDiff or "Normal"
                            triggerBossSummon(II1l1ll11Ill, ll11IlIII111)
                        end
                    else
                        -- We don't have the items, so we skip to the next boss.
                        ll11IlI1I1I1:SetAttribute("SummonIdx", llI1ll1llIIl + 1)
                    end
                end
            end
        end

        if not IIIllIllIII1 or IIIllIllIII1 == "None" then 
            if ll11IlI1I1I1 and ll11IlI1I1I1:FindFirstChild("HumanoidRootPart") then
                local llI1IIlIlII1 = ll11IlI1I1I1.HumanoidRootPart:FindFirstChild("JomFarmBV")
                if llI1IIlIlII1 then llI1IIlIlII1:Destroy() end
            end
            task.wait(1)
            continue 
        end

        if not ((IIlIIl1II1l1.autoDungeon and IlIIl111IIl1) or (IIlIIl1II1l1.autoInfiniteTower and Illll1l1IlI1)) then
            local lI1Il11IIIII = getPortalForMob(IIIllIllIII1)
            
            if lI1Il11IIIII and IIlIIl1II1l1.lastPortal ~= lI1Il11IIIII then
                print("[JOMHUB] Attempting to teleport to:", lI1Il11IIIII)
                local Il1l11lII11I = teleportToIsland(lI1Il11IIIII)
                if Il1l11lII11I then
                    print("[JOMHUB] Successfully arrived and confirmed portal:", lI1Il11IIIII)
                    task.wait(1)
                else
                    print("[JOMHUB] Failed to confirm portal loading for:", lI1Il11IIIII)
                    task.wait(2)
                end
                continue
            end
        end
        
        -- Confirmed on the correct island, scan for enemies and tween!
        local I1lIIl1111Il = ll11IlI1I1I1 and ll11IlI1I1I1:FindFirstChild("HumanoidRootPart")
        local lIIl11II1llI = ll11IlI1I1I1 and ll11IlI1I1I1:FindFirstChild("Humanoid")
        if not I1lIIl1111Il or not lIIl11II1llI then task.wait(1); continue end
        
        for _, v in pairs(ll11IlI1I1I1:GetDescendants()) do
            if v:IsA("BasePart") then v.CanCollide = false end
        end

        local Illl11lI11lI = III1lI111lIl:FindFirstChild("NPCs")
        local I1lII11II11l = math.huge
        local IIl111I11IIl = nil
        
        if (IIlIIl1II1l1.autoDungeon and IlIIl111IIl1) or (IIlIIl1II1l1.autoInfiniteTower and Illll1l1IlI1) then
            if Illl11lI11lI then
                for _, npc in ipairs(Illl11lI11lI:GetChildren()) do
                    local IIl1lll11IlI = npc:FindFirstChild("Humanoid")
                    local IIIIl1IlI1l1 = npc:FindFirstChild("HumanoidRootPart")
                    if IIl1lll11IlI and IIl1lll11IlI.Health > 0 and IIIIl1IlI1l1 then
                        local Ill111lI11I1 = (I1lIIl1111Il.Position - IIIIl1IlI1l1.Position).Magnitude
                        if Ill111lI11I1 < I1lII11II11l then I1lII11II11l = Ill111lI11I1; IIl111I11IIl = npc end
                    end
                end
            end
        else
            if Illl11lI11lI then
                local l11l1I1IlIII = string.lower(string.gsub(IIIllIllIII1, "%s+", ""))
                local IIII1lIl11Il = string.gsub(l11l1I1IlIII, "boss", "")
                for _, npc in ipairs(Illl11lI11lI:GetChildren()) do
                    local IllIlllI1III = npc.Name:gsub("%d+$", "")
                    IllIlllI1III = IllIlllI1III:gsub("_.*", "")
                    local l11l11lll1Il = string.lower(string.gsub(IllIlllI1III, "%s+", ""))
                    if l11l11lll1Il == l11l1I1IlIII or (l11l11lll1Il == IIII1lIl11Il and npc:FindFirstChild("Humanoid") and npc.Humanoid.MaxHealth > 5000) then
                        local IIl1lll11IlI = npc:FindFirstChild("Humanoid")
                        local IIIIl1IlI1l1 = npc:FindFirstChild("HumanoidRootPart")
                        if IIl1lll11IlI and IIl1lll11IlI.Health > 0 then
                            if IIIIl1IlI1l1 then
                                local Ill111lI11I1 = (I1lIIl1111Il.Position - IIIIl1IlI1l1.Position).Magnitude
                                if Ill111lI11I1 < I1lII11II11l then I1lII11II11l = Ill111lI11I1; IIl111I11IIl = npc end
                            elseif IIIllIllIII1 == "StrongestofTodayBoss" or IIIllIllIII1 == "StrongestinHistoryBoss" then
                                -- Shinjuku Boss Streaming Bypass
                                local lI11ll1Ill1I = npc:GetPivot().Position
                                local Ill111lI11I1 = (I1lIIl1111Il.Position - lI11ll1Ill1I).Magnitude
                                if Ill111lI11I1 < I1lII11II11l then I1lII11II11l = Ill111lI11I1; IIl111I11IIl = npc end
                            end
                        end
                    end
                end
            end
        end
        
        if IIl111I11IIl then
            if ll11IlI1I1I1 then ll11IlI1I1I1:SetAttribute("BossLoadAttempts", 0) end
            if (IIlIIl1II1l1.autoSummonPity or IIlIIl1II1l1.autoHopPity) and not ll11IlI1I1I1:GetAttribute("TrackingPityFor") then
                ll11IlI1I1I1:SetAttribute("TrackingPityFor", IIl111I11IIl.Name)
                local II1ll1I11lIl = IIl111I11IIl
                
                local l1lIllllIlIl = II1ll1I11lIl:FindFirstChild("Humanoid")
                if l1lIllllIlIl then
                    local llllI1IIl11l; llllI1IIl11l = l1lIllllIlIl.Died:Connect(function()
                        if IIlIIl1II1l1.autoSummonPity or IIlIIl1II1l1.autoHopPity then
                            if _G.JomHub_BossPity >= 24 then updatePity(0)
                            else updatePity(_G.JomHub_BossPity + 1) end
                        end
                        if ll11IlI1I1I1 then ll11IlI1I1I1:SetAttribute("TrackingPityFor", nil) end
                        if llllI1IIl11l then llllI1IIl11l:Disconnect() end
                    end)
                end
            end
            local IIllI11ll111 = IIl111I11IIl:FindFirstChild("HumanoidRootPart") or IIl111I11IIl:FindFirstChildWhichIsA("BasePart")
            local l1lIllllIlIl = IIl111I11IIl:FindFirstChild("Humanoid")
            
            if IIllI11ll111 and l1lIllllIlIl then
                pcall(function() l1lIllllIlIl.WalkSpeed = 0; l1lIllllIlIl.JumpPower = 0; IIllI11ll111.CanCollide = false; IIllI11ll111.Velocity = Vector3.zero end)
                
                local Il1Il11111II = (IIlIIl1II1l1.autoDungeon and IlIIl111IIl1) and IIlIIl1II1l1.dungeonPos or IIlIIl1II1l1.farmPos
                local lI1lI111111I = getFarmPosition(IIllI11ll111, IIlIIl1II1l1.farmDistance, Il1Il11111II)
                if (I1lIIl1111Il.Position - lI1lI111111I.Position).Magnitude > 50 then
                    local llI1IIlIlII1 = I1lIIl1111Il:FindFirstChild("JomFarmBV")
                    if llI1IIlIlII1 then llI1IIlIlII1:Destroy() end
                    SmartTeleport(lI1lI111111I)
                else
                    local llI1IIlIlII1 = ensureBodyVelocity(I1lIIl1111Il, "JomFarmBV")
                    for _, v in ipairs(I1lIIl1111Il:GetChildren()) do
                        if (v:IsA("BodyVelocity") and v.Name ~= "JomFarmBV" and v.Name ~= "JomTeleportBV") or v:IsA("BodyPosition") or v:IsA("LinearVelocity") or v:IsA("AlignPosition") then
                            v:Destroy()
                        end
                    end
                    if (I1lIIl1111Il.Position - lI1lI111111I.Position).Magnitude > 5 then
                        I1lIIl1111Il.CFrame = lI1lI111111I
                    end
                    I1lIIl1111Il.Velocity = Vector3.zero
                    pcall(function() I1lIIl1111Il.AssemblyLinearVelocity = Vector3.zero end)
                    
                    local lII11I1Il1ll = getWeaponsToUse()
                    local lII111I1Il11 = #lII11I1Il1ll > 0 and lII11I1Il1ll or {false}
                    for _, wep in ipairs(lII111I1Il11) do
                        if wep and typeof(wep) == "Instance" and wep.Parent ~= ll11IlI1I1I1 then
                            pcall(function() lIIl11II1llI:EquipTool(wep) end)
                            task.wait(0.05) -- brief delay needed for game to render tool handle locally
                        end
                        executeAttacks(IIl111I11IIl, wep)
                    end
                end
            elseif (IIIllIllIII1 == "StrongestofTodayBoss" or IIIllIllIII1 == "StrongestinHistoryBoss") and l1lIllllIlIl then
                -- Shinjuku bosses might be streamed out, so we tween to their Pivot to force them to load
                local lI11ll1Ill1I = IIl111I11IIl:GetPivot().Position
                pcall(function() IIlllllIlll1:RequestStreamAroundAsync(lI11ll1Ill1I) end)
                if (I1lIIl1111Il.Position - lI11ll1Ill1I).Magnitude > 50 then
                    local llI1IIlIlII1 = I1lIIl1111Il:FindFirstChild("JomFarmBV")
                    if llI1IIlIlII1 then llI1IIlIlII1:Destroy() end
                    SmartTeleport(CFrame.new(lI11ll1Ill1I + Vector3.new(0, 15, 0)))
                end
            end
        else
            local llI1IIlIlII1 = I1lIIl1111Il:FindFirstChild("JomFarmBV")
            if llI1IIlIlII1 then llI1IIlIlII1:Destroy() end
            if ll11IlI1I1I1:GetAttribute("TrackingPityFor") then ll11IlI1I1I1:SetAttribute("TrackingPityFor", nil) end
            
            local lll1IIll1I11 = IIIllIllIII1 and string.find(string.lower(IIIllIllIII1), "boss")
            if lll1IIll1I11 then
                local IIlIl1I1II1I = string.gsub(IIIllIllIII1, "Boss", "")
                local lIl1l1IlI1l1 = "TimedBossSpawn_" .. IIIllIllIII1 .. "_Container"
                local l1Ill1II11II = "TimedBossSpawn_" .. IIlIl1I1II1I .. "_Container"
                local Il1llllI11ll = III1lI111lIl:FindFirstChild(lIl1l1IlI1l1) or III1lI111lIl:FindFirstChild(l1Ill1II11II)
                if not Il1llllI11ll and IIIllIllIII1 == "YamatoBoss" then Il1llllI11ll = III1lI111lIl:FindFirstChild("TimedBossSpawn_Yamato_Container") end
                
                if Il1llllI11ll then
                    local lIll11IlI1Il = Il1llllI11ll:FindFirstChild("TimedBossSpawn_" .. IIIllIllIII1) or Il1llllI11ll
                    local IlIllIlIIl1I = nil
                    if lIll11IlI1Il:IsA("Model") and lIll11IlI1Il.PrimaryPart then IlIllIlIIl1I = lIll11IlI1Il:GetPivot().Position
                    elseif lIll11IlI1Il:IsA("Model") then local l1lIlI1II11I = lIll11IlI1Il:FindFirstChildWhichIsA("BasePart", true); if l1lIlI1II11I then IlIllIlIIl1I = l1lIlI1II11I.Position end
                    elseif lIll11IlI1Il:IsA("BasePart") then IlIllIlIIl1I = lIll11IlI1Il.Position end
                    
                    if IlIllIlIIl1I then
                        pcall(function() IIlllllIlll1:RequestStreamAroundAsync(IlIllIlIIl1I) end)
                        if (I1lIIl1111Il.Position - IlIllIlIIl1I).Magnitude > 50 then 
                            SmartTeleport(CFrame.new(IlIllIlIIl1I + Vector3.new(0, 15, 0))) 
                        else
                            I1lIIl1111Il.Velocity = Vector3.zero
                        end
                    end
                end

                local lI1llIIl11II = {
                    ["AtomicBoss"]=true, ["TrueAizenBoss"]=true, ["AnosBoss"]=true, 
                    ["RimuruBoss"]=true, ["StrongestofTodayBoss"]=true, ["StrongestinHistoryBoss"]=true, 
                    ["SaberBoss"]=true, ["QinShiBoss"]=true, ["IchigoBoss"]=true, 
                    ["GilgameshBoss"]=true, ["BlessedMaidenBoss"]=true, ["SaberAlterBoss"]=true, ["MoonSlayerBoss"]=true
                }
                
                if (IIlIIl1II1l1.autoSummonPity or IIlIIl1II1l1.autoHopPity or IIlIIl1II1l1.autoSummon) and lI1llIIl11II[IIIllIllIII1] then
                        if not ll11IlI1I1I1:GetAttribute("LastPitySummon") or tick() - ll11IlI1I1I1:GetAttribute("LastPitySummon") > 8 then
                            ll11IlI1I1I1:SetAttribute("LastPitySummon", tick())
                            ll11IlI1I1I1:SetAttribute("SummonWait", tick())
                            print("[JOMHUB] Summoning " .. IIIllIllIII1 .. "...")
                            
                            local l11III11lIl1 = llll1Il11Ill:FindFirstChild("RemoteEvents")
                            local IlIll1I1I1ll = llll1Il11Ill:FindFirstChild("Remotes")
                            local ll11IlIII111 = IIlIIl1II1l1.autoSummon and IIlIIl1II1l1.summonDiff or IIlIIl1II1l1.pitySummonDiff or "Normal"
                            triggerBossSummon(IIIllIllIII1, ll11IlIII111)
                        end
                    end
            else
                if not l1I1I1IllI1I or l1I1I1IllI1I == "" then
                    for _, tier in ipairs(lI11lIIII1II) do
                        if tier.Mob == IIIllIllIII1 then
                            l1I1I1IllI1I = tier.Quest
                            break
                        end
                    end
                end

                if l1I1I1IllI1I and l1I1I1IllI1I ~= "" then
                    local llIII1IIl1Il = III1lI111lIl:FindFirstChild(l1I1I1IllI1I) or (III1lI111lIl:FindFirstChild("ServiceNPCs") and III1lI111lIl.ServiceNPCs:FindFirstChild(l1I1I1IllI1I))
                    if llIII1IIl1Il and llIII1IIl1Il:IsA("Model") then
                        local llIIl1Il1lIl = llIII1IIl1Il:GetPivot().Position
                        pcall(function() IIlllllIlll1:RequestStreamAroundAsync(llIIl1Il1lIl) end)
                        if (I1lIIl1111Il.Position - llIIl1Il1lIl).Magnitude > 50 then
                            SmartTeleport(CFrame.new(llIIl1Il1lIl + Vector3.new(0, 15, -20)))
                        else
                            I1lIIl1111Il.Velocity = Vector3.zero
                        end
                    end
                end
            end
            task.wait(0.5) -- Wait briefly for respawns if no targets found
        end
    end
end)

task.spawn(function()
    while task.wait(1) do
        if IIlIIl1II1l1.autoDungeon then
            local ll1Illl1Illl = 77747658251236
            local III1llIl1I1I = {
                [75159314259063] = true, -- Cid
                [99684056491472] = true, -- Rune
                [123955125827131] = true, -- Double
                [96767841099256] = true -- Boss Rush
            }
            if game.PlaceId == ll1Illl1Illl then
                local I1ll11l1IIIl = IIlllllIlll1.Character and IIlllllIlll1.Character:GetAttribute("LastDungeonReq") or 0
                if tick() - I1ll11l1IIIl > 5 then
                    if IIlllllIlll1.Character then IIlllllIlll1.Character:SetAttribute("LastDungeonReq", tick()) end
                    if lI11l11lllll then pcall(function() lI11l11lllll:FireServer(IIlIIl1II1l1.dungeonType) end) end
                end
            elseif III1llIl1I1I[game.PlaceId] then
                if IlI11lIIlIIl then pcall(function() IlI11lIIlIIl:FireServer(IIlIIl1II1l1.dungeonDiff) end) end
            end
        end
        if IIlIIl1II1l1.autoInfiniteTower then
            local ll1Illl1Illl = 77747658251236
            if game.PlaceId == ll1Illl1Illl then
                if lI11l11lllll then pcall(function() lI11l11lllll:FireServer("InfiniteTower") end) end
            elseif game.PlaceId == 138368689293913 then
                if IlI11lIIlIIl then pcall(function() IlI11lIIlIIl:FireServer("start") end) end
                pcall(function()
                    local llIl1IIII11l = IIlllllIlll1:FindFirstChild("PlayerGui")
                    if llIl1IIII11l then
                        local I1l1lIIllIIl = llIl1IIII11l:FindFirstChild("InfiniteTowerUI") or llIl1IIII11l:FindFirstChild("TowerUI")
                        if I1l1lIIllIIl and I1l1lIIllIIl.Enabled then I1l1lIIllIIl.Enabled = false end
                    end
                end)
            end
        end
    end
end)
