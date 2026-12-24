---open source

RunService = game:GetService("RunService")
HttpService = game:GetService("HttpService")
Players = game:GetService("Players")
ReplicatedStorage = game:GetService("ReplicatedStorage")
Workspace = game:GetService("Workspace")
UIS = game:GetService("UserInputService")
LocalPlayer = Players.LocalPlayer
CONFIG_FILE = "RJR_NEW_C.json"

-- Runtime owner: stop the previous optimized Nidal Hub instance before starting
-- another one. Rejoin once when moving from an older untracked build to clear it.
local RuntimeEnv = _G
if typeof(getgenv) == "function" then
    local ok, env = pcall(getgenv)
    if ok and type(env) == "table" then RuntimeEnv = env end
end
local previousRuntime = RuntimeEnv.__NidalHubRuntime
if type(previousRuntime) == "table" and type(previousRuntime.Stop) == "function" then
    pcall(function() previousRuntime:Stop() end)
end
local rawTaskSpawn = task.spawn
local Runtime = { Active = true, Threads = {}, Connections = {}, Cleanup = nil }
function Runtime:Stop()
    if not self.Active then return end
    self.Active = false
    for connection in pairs(self.Connections) do
        pcall(function() connection:Disconnect() end)
    end
    table.clear(self.Connections)
    for thread in pairs(self.Threads) do
        pcall(function() task.cancel(thread) end)
    end
    table.clear(self.Threads)
    if type(self.Cleanup) == "function" then pcall(self.Cleanup) end
end
RuntimeEnv.__NidalHubRuntime = Runtime
local function RuntimeAlive()
    return Runtime.Active and RuntimeEnv.__NidalHubRuntime == Runtime
end
local function SpawnTracked(callback, ...)
    local args = table.pack(...)
    local thread
    local finished = false
    thread = rawTaskSpawn(function()
        local ok, err = pcall(function()
            if RuntimeAlive() then
                callback(table.unpack(args, 1, args.n))
            end
        end)
        finished = true
        if thread then Runtime.Threads[thread] = nil end
        if not ok then warn("[Nidal Hub] Background task error: " .. tostring(err)) end
    end)
    if not finished then Runtime.Threads[thread] = true end
    return thread
end
local function ConnectTracked(signal, callback)
    local connection
    connection = signal:Connect(function(...)
        if RuntimeAlive() then
            return callback(...)
        end
    end)
    Runtime.Connections[connection] = true
    return connection
end

local World1 = game.PlaceId == 2753915549 or game.PlaceId == 85211729168715
local World2 = game.PlaceId == 4442272183 or game.PlaceId == 79091703265657
local World3 = game.PlaceId == 7449423635 or game.PlaceId == 100117331123089


local ConfigTransient = {
    SelectPly    = true,
    TeleportPly  = true,
    SpectatePlys = true,
}

local Defaults = {
    FastAttackMode          = "Mode 2 (fails on some accounts)",
    FastAttackMobs          = true,
    FastAttackPlayers       = true,
    AutoBonbon              = false,
    GunM1Mobs               = false,
    GunM1Players            = false,
    M1FireInterval          = 0.2,
    FruitM1                 = false,
    VoidFruitM1             = false,
    AutoHaki                = false,
    AutoKen                 = false,
    AutoV3                  = false,
    AutoV4                  = false,
    AutoFlee                = false,
    AutoFleeHP              = 30,
    RaidChip                = "Flame",
    RaidAutoBuyChip         = false,
    RaidAutoComplete        = false,
    RaidInstantKill45       = false,
    RaidAutoUnstoreBelow1m  = false,
    RaidAutoAwaken          = false,
    AutoBone                = false,
    AutoRandomBone           = false,
    SeaEventAutoBoat        = false,
    SeaEventAutoBuyBoat     = false,
    SeaEventBoatType        = "Guardian",
    SeaEventRouteDistance   = 8000,
    SeaEventFightEvents     = {},
    SeaEventSkipEvents      = {},
    SeaEventAutoFight       = false,
    SeaEventCombatStyle     = "Auto",
    SeaEventSkills          = {"Z", "X", "C", "V", "F"},
    AutoSoru                = false,

    translateSpeed          = 50,
    translateAccel          = false,
    jumpHeight              = 50,
    jumpEnabled             = false,
    InfiniteJump            = false,
    Fly                     = false,
    FlySpeed                = 50,
    Noclip                  = false,
    BoatNoclip              = false,
    DashLengthEnabled       = false,
    DashLength              = 5,
    DodgeNoCooldown         = false,
    WalkOnWater             = false,
    RemoveWater             = false,

    ESPEnabled              = true,
    ESP_Name                = true,
    ESP_Level               = true,
    ESP_Bounty              = true,
    ESP_Fruit               = true,
    ESP_Distance            = true,
    ESP_HP                  = true,
    ESP_TextSize            = 14,
    ESP_Highlight           = false,
    ESP_HighlightColor      = "FF0000",
    ESP_Layout              = "Classic",
    ESP_Avatar              = false,
    ESP_AvatarSide          = "Right",
    ESP_NameColor           = "FFFF00",
    ESP_LevelColor          = "00FF00",
    ESP_BountyColor         = "FFD700",
    ESP_FruitColor          = "FF69B4",
    ESP_DistanceColor       = "00FFFF",
    ESP_HPColor             = "FF5555",

    currentZoom             = 0,
    RemoveLava              = false,
    RemoveFog               = false,
    ClickJump               = false,
    BoneBringMobs           = false,

    TeleportOffsetX         = 0,
    TeleportOffsetY         = 0,
    TeleportOffsetZ         = 0,
    SelectPly               = "",
    TeleportPly             = false,
    SpectatePlys            = false,
    Lock2                   = false,
    TweenNearest            = false,
    TweenSpeed              = 180,
    LockHotkey              = false,
    LockHotkeyKey           = "H",

    SilentAimM1R            = false,
    SilentAimSkill          = false,
    SilentAimSkills         = {"Z", "X", "C", "V", "F"},
    SilentAimShowFOV        = false,
    SilentAimFOV            = 100,
    SilentAimPart           = "Head",
    SilentAimFOVThickness   = 2,
    SilentAimFOVTransparency = 1,
    SilentAimTargetPlayers  = false,
    SilentAimTargetMobs     = false,
    SilentAimShowLine       = false,
    SilentAimFOVMode        = "Follow Mouse",
    SilentAimTeamCheck      = false,
    SilentAimExcludePVP     = false,
    SilentAimExcludeSafeZone = false,
    SilentAimMethod         = "Closest to Mouse",
    SilentAim360            = false,
    SilentAimPredict        = false,

    ServerRegion            = "Singapore",
    HopPlayerRange          = "1-12",
    HopBountyRange          = ">3M",
    HopMinPlayers           = 1,
    HopMaxPlayers           = 12,
    HopMinBounty            = 3000001,
    HopMaxBounty            = 999999999,
    Theme                   = "Nidal",
    ToggleHotkeys           = {},
}

for key, defaultValue in pairs(Defaults) do
    if _G[key] == nil then
        _G[key] = defaultValue
    end
end

-- Retire the legacy Misc Bring Mob flag; the new zone-based toggle lives in Bone.
_G.BringMobs = false

-- Retire the Bone-category Bring NPC feature. This also asks a previous
-- script instance to exit its old loop and clean up its active movers.
_G["BoneBringNPCs"] = false

local ConfigKeys = {}
for key in pairs(Defaults) do
    if not ConfigTransient[key] then
        ConfigKeys[#ConfigKeys + 1] = key
    end
end
table.sort(ConfigKeys)

local ConfigDirty = false
local ConfigSaving = false
local ConfigReady = false
local ConfigLoadedData = {}

local function EnsureConfigFolder()
    if typeof(isfolder) == "function" and typeof(makefolder) == "function" then
        local dir = CONFIG_FILE:match("^(.-)/[^/]+$")
        if dir and not isfolder(dir) then
            makefolder(dir)
        end
        return true
    end
    return false
end

local function DeepCopy(value)
    if type(value) ~= "table" then
        return value
    end
    local copy = {}
    for k, v in pairs(value) do
        copy[k] = DeepCopy(v)
    end
    return copy
end

local function CollectConfig()
    local data = {}
    for _, key in ipairs(ConfigKeys) do
        local value = _G[key]
        if value ~= nil then
            data[key] = DeepCopy(value)
        end
    end
    return data
end

local function ApplyConfigData(data)
    if type(data) ~= "table" then
        return
    end
    for _, key in ipairs(ConfigKeys) do
        if data[key] ~= nil then
            _G[key] = DeepCopy(data[key])
        end
    end
end

local function SaveConfig(force)
    if ConfigSaving then
        return false
    end
    if not force and not ConfigDirty then
        return false
    end
    if typeof(writefile) ~= "function" then
        return false
    end
    ConfigSaving = true
    local ok = pcall(function()
        EnsureConfigFolder()
        local payload = CollectConfig()
        writefile(CONFIG_FILE, HttpService:JSONEncode(payload))
    end)
    if ok then
        ConfigDirty = false
    end
    ConfigSaving = false
    return ok
end

local function QueueSaveConfig()
    if not ConfigReady then
        return
    end
    ConfigDirty = true
end

local function SaveConfiguration()
    QueueSaveConfig()
end

local function MigrateLegacyKeys(data)
    local migrated = false
    for _, key in ipairs(ConfigKeys) do
        if data[key] == nil then
            local legacy = data["G_" .. key]
            if legacy ~= nil then
                data[key] = legacy
                migrated = true
            end
        end
    end
    if migrated then
        for _, key in ipairs(ConfigKeys) do
            data["G_" .. key] = nil
        end
    end
    return migrated
end

local function MigrateAuraKeys(data)
    local migrated = false
    local function ReadOld(name)
        local v = data[name]
        if v == nil then v = data["G_" .. name] end
        return v
    end
    local function Seed(newKey, value)
        if data[newKey] == nil and value ~= nil then
            data[newKey] = value
            migrated = true
        end
    end

    local oldMobs = ReadOld("AttackMobs")
    local oldPlayers = ReadOld("AttackPlayers")
    local fastMobs, fastPlayers = oldMobs, oldPlayers
    if ReadOld("FastAttack") == false then
        fastMobs, fastPlayers = false, false
    end
    local gunMobs, gunPlayers = oldMobs, oldPlayers
    if ReadOld("DragonGunM1") == false then
        gunMobs, gunPlayers = false, false
    end

    Seed("FastAttackMobs", fastMobs)
    Seed("FastAttackPlayers", fastPlayers)
    Seed("GunM1Mobs", gunMobs)
    Seed("GunM1Players", gunPlayers)
    for _, name in ipairs({ "FastAttack", "AttackMobs", "AttackPlayers", "DragonGunM1" }) do
        if data[name] ~= nil then data[name] = nil migrated = true end
        if data["G_" .. name] ~= nil then data["G_" .. name] = nil migrated = true end
    end
    return migrated
end


local function MigrateLegacyLocalizedValues(data)
    local migrated = false
    local legacyValues = {
        FastAttackMode = {
            [utf8.char(27169,24335,49)] = "Mode 1",
            [utf8.char(27169,24335,50,40,37096,20998,36134,21495,22833,25928,29992,41)] = "Mode 2 (fails on some accounts)",
        },
        ESP_Layout = {
            [utf8.char(32463,20856)] = "Classic",
            [utf8.char(34880,26465,26679,24335)] = "HP Bar Style",
            [utf8.char(34880,26465)] = "HP Bar",
            [utf8.char(22810,34892)] = "Multi-line",
            [utf8.char(21333,34892)] = "Single-line",
            [utf8.char(21452,34892)] = "Double-line",
            [utf8.char(26041,26694)] = "Box",
        },
        ESP_AvatarSide = {
            [utf8.char(24038,36793)] = "Left",
            [utf8.char(21491,36793)] = "Right",
        },
        SilentAimFOVMode = {
            [utf8.char(36319,38543,40736,26631)] = "Follow Mouse",
            [utf8.char(23631,24149,20013,24515)] = "Screen Center",
        },
        SilentAimMethod = {
            [utf8.char(40736,26631,26368,36817,30340,29609,23478)] = "Closest to Mouse",
            [utf8.char(26368,36817,30340,29609,23478)] = "Closest Player",
            [utf8.char(36873,25321,29609,23478)] = "Selected Player",
        },
        HopBountyRange = {
            [utf8.char(22823,20110,51,109)] = ">3M",
            [utf8.char(22823,20110,53,109)] = ">5M",
            [utf8.char(22823,20110,49,48,109)] = ">10M",
            [utf8.char(22823,20110,49,53,109)] = ">15M",
            [utf8.char(22823,20110,50,53,109)] = ">25M",
            [utf8.char(22823,20110,51,53,109)] = ">35M",
            [utf8.char(22823,20110,53,48,109)] = ">50M",
        },
    }
    for key, valueMap in pairs(legacyValues) do
        local current = data[key]
        if type(current) == "string" and valueMap[current] ~= nil then
            data[key] = valueMap[current]
            migrated = true
        end
    end
    return migrated
end

local function LoadConfig()
    if typeof(readfile) ~= "function" or typeof(isfile) ~= "function" then
        return false
    end
    if not isfile(CONFIG_FILE) then
        return false
    end
    local ok, data = pcall(function()
        return HttpService:JSONDecode(readfile(CONFIG_FILE))
    end)
    if not ok or type(data) ~= "table" then
        return false
    end
    local migrated = MigrateLegacyKeys(data)
    if MigrateAuraKeys(data) then migrated = true end
    if MigrateLegacyLocalizedValues(data) then migrated = true end
    if migrated then
        ConfigDirty = true
    end
    ConfigLoadedData = data
    ApplyConfigData(data)
    return true
end

LoadConfig()
ConfigReady = true
if type(_G.ToggleHotkeys) ~= "table" then
    _G.ToggleHotkeys = {}
end

SpawnTracked(function()
    local lastRaw = nil
    while task.wait(1) do
        if not ConfigReady then
            continue
        end
        local ok, raw = pcall(function()
            return HttpService:JSONEncode(CollectConfig())
        end)
        if ok and raw then
            if raw ~= lastRaw then
                lastRaw = raw
                ConfigDirty = true
            end
        end
        if ConfigDirty then
            SaveConfig(true)
        end
    end
end)

-- English-only labels keep the UI and saved dropdown values consistent.
local function L(text)
    return text
end

function LDropdown(opts)
    return opts
end
_G.FOVMode = _G.SilentAimFOVMode or "Follow Mouse"
local WindUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/ldindkeksox-hash/UI/refs/heads/main/ui.lua"))()

-- Nidal Hub: thème sombre bleu nuit avec accents violet/cyan.
-- Le thème est ajouté à WindUI pour conserver le sélecteur de thèmes existant.
WindUI:AddTheme({
    Name = "Nidal",
    Dark = true,
    Glass = Color3.fromRGB(10, 13, 28),
    Accent = Color3.fromRGB(151, 105, 255),
    Accent2 = Color3.fromRGB(30, 211, 235),
    Outline = Color3.fromRGB(103, 119, 164),
    Text = Color3.fromRGB(241, 245, 255),
    Placeholder = Color3.fromRGB(139, 151, 181),
})

local availableThemesCheck = WindUI:GetThemes()
-- Les anciennes configurations en thème Dark passent sur le nouveau thème Nidal.
if _G.Theme == "Dark" or not availableThemesCheck[_G.Theme] then
    _G.Theme = "Nidal"
end
WindUI:SetTheme(_G.Theme)

local Window = WindUI:CreateWindow({
    Title = "Nidal Hub",
    -- Author volontairement absent : aucun lien Discord/site n'est affiché dans l'en-tête.
    Folder = "WindUI",
    Size = UDim2.fromOffset(760, 560),
    MinSize = Vector2.new(620, 460),
    MaxSize = Vector2.new(1100, 820),
    SideBarWidth = 184,
    Radius = 22,
    Theme = _G.Theme,
    Font = "BuilderSans",
    HideSearchBar = false,
    ShowTabTitle = true,
    Resizable = true,
    Transparent = true,
    Topbar = {
        ButtonsType = "Mac",
    },
    Icon = "sparkles",
    IconThemed = true,
    OpenButton = {
        Title = "Nidal Hub",
        Icon = "sparkles",
        CornerRadius = UDim.new(0, 14),
        StrokeThickness = 2,
        -- Le bouton flottant permanent est créé séparément juste après la fenêtre.
        Enabled = false,
        OnlyMobile = false,
        Draggable = false,
        OnlyIcon = false,
        Color = ColorSequence.new(
            Color3.fromRGB(151, 105, 255),
            Color3.fromRGB(30, 211, 235)
        ),
    },
    ToggleKey = Enum.KeyCode.G,
})

-- Bouton Nidal Hub permanent : reste visible lorsque la fenêtre est ouverte
-- ou masquée et permet de basculer son affichage sans arrêter les fonctions.
do
    local playerGui = LocalPlayer:WaitForChild("PlayerGui")
    local previousGui = playerGui:FindFirstChild("NidalHubPersistentToggle")
    if previousGui then
        previousGui:Destroy()
    end

    local TweenService = game:GetService("TweenService")
    local toggleGui = Instance.new("ScreenGui")
    toggleGui.Name = "NidalHubPersistentToggle"
    toggleGui.ResetOnSpawn = false
    toggleGui.IgnoreGuiInset = true
    toggleGui.DisplayOrder = 10006
    toggleGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    toggleGui.Parent = playerGui

    local toggleButton = Instance.new("TextButton")
    toggleButton.Name = "NidalHubToggleButton"
    toggleButton.AnchorPoint = Vector2.new(0.5, 0)
    toggleButton.Position = UDim2.new(0.5, 0, 0, 9)
    toggleButton.Size = UDim2.fromOffset(154, 40)
    toggleButton.BackgroundColor3 = Color3.fromRGB(15, 19, 38)
    toggleButton.BackgroundTransparency = 0.06
    toggleButton.BorderSizePixel = 0
    toggleButton.AutoButtonColor = false
    toggleButton.Text = "✦  Nidal Hub"
    toggleButton.TextColor3 = Color3.fromRGB(244, 247, 255)
    toggleButton.Font = Enum.Font.GothamBold
    toggleButton.TextSize = 14
    toggleButton.ZIndex = 20
    toggleButton.Parent = toggleGui

    local buttonCorner = Instance.new("UICorner")
    buttonCorner.CornerRadius = UDim.new(0, 13)
    buttonCorner.Parent = toggleButton

    local buttonStroke = Instance.new("UIStroke")
    buttonStroke.Thickness = 1.8
    buttonStroke.Transparency = 0.08
    buttonStroke.Color = Color3.fromRGB(151, 105, 255)
    buttonStroke.Parent = toggleButton

    local strokeGradient = Instance.new("UIGradient")
    strokeGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(151, 105, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(30, 211, 235)),
    })
    strokeGradient.Parent = buttonStroke

    local backgroundGradient = Instance.new("UIGradient")
    backgroundGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(24, 22, 52)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 31, 48)),
    })
    backgroundGradient.Rotation = 0
    backgroundGradient.Parent = toggleButton

    local buttonScale = Instance.new("UIScale")
    buttonScale.Scale = 1
    buttonScale.Parent = toggleButton

    local function animateScale(scale)
        TweenService:Create(
            buttonScale,
            TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            { Scale = scale }
        ):Play()
    end

    toggleButton.MouseEnter:Connect(function()
        animateScale(1.045)
        TweenService:Create(buttonStroke, TweenInfo.new(0.16), { Transparency = 0 }):Play()
    end)

    toggleButton.MouseLeave:Connect(function()
        animateScale(1)
        TweenService:Create(buttonStroke, TweenInfo.new(0.16), { Transparency = 0.08 }):Play()
    end)

    toggleButton.Activated:Connect(function()
        animateScale(0.96)
        task.delay(0.08, function()
            if buttonScale and buttonScale.Parent then
                animateScale(1)
            end
        end)
        Window:Toggle()
    end)
end

-- Petite signature visuelle dans la barre supérieure.
Window:Tag({ Title = "NIDAL", Icon = "sparkles", Color = Color3.fromRGB(30, 211, 235) })

Runtime.Cleanup = function()
    pcall(function() if Window and Window.Destroy then Window:Destroy() end end)
end

local RJR = {
    [L("Main")] = Window:Tab({ Title = L("Main"), Icon = "zap" }),
    [L("Aura")] = Window:Tab({ Title = L("Aura"), Icon = "flame" }),
    ["Raid"] = Window:Tab({ Title = "Raid", Icon = "swords" }),
    ["Bone"] = Window:Tab({ Title = "Bone", Icon = "skull" }),
    ["Sea Event"] = Window:Tab({ Title = "Sea Event", Icon = "sailboat" }),
    ["ESP"]     = Window:Tab({ Title = "ESP", Icon = "eye" }),
    [L("ESP Draw")]     = Window:Tab({ Title = L("ESP Draw"), Icon = "target" }),
    [L("Teleport")]     = Window:Tab({ Title = L("Teleport"), Icon = "map-pin" }),
    [L("Misc")]     = Window:Tab({ Title = L("Misc"), Icon = "sliders-horizontal" }),
    [L("Shop")]     = Window:Tab({ Title = L("Shop"), Icon = "shopping-bag" }),
    [L("Server")]   = Window:Tab({ Title = L("Server"), Icon = "server" }),
    [L("Settings")]     = Window:Tab({ Title = L("Settings"), Icon = "settings" }),
    ["Christmas"] = Window:Tab({ Title = "Christmas", Icon = "gift" }),
}

local function ConfigGet(key)
    return _G[key]
end

local function Bind(key, hook)
    return function(value)
        _G[key] = value
        if type(hook) == "function" then
            hook(value)
        elseif type(hook) == "table" then
            if value then
                if hook.Start then hook.Start() end
            else
                if hook.Stop then hook.Stop() end
            end
        end
        SaveConfiguration()
    end
end

local ToggleHotkeyBindings = {}
local ActiveToggleHotkeyCapture = nil

local function ToggleHotkeyLabel(keyName)
    if type(keyName) ~= "string" or keyName == "" then
        return "—"
    end
    return keyName
end

local function CreateToggleWithHotkey(host, options, hotkeyId)
    local toggle = host:Toggle(options)
    if not toggle or not toggle.ElementFrame then
        return toggle
    end

    hotkeyId = tostring(hotkeyId or options.HotkeyId or options.Title or "Toggle")
    local savedKey = _G.ToggleHotkeys[hotkeyId]
    if type(savedKey) ~= "string" then
        savedKey = ""
    end

    local header = toggle.ElementFrame:FindFirstChild("Header")
    local inner = header and header:FindFirstChild("Inner")
    local labels = inner and inner:FindFirstChild("Labels")
    local control = header and header:FindFirstChild("Control")
    if not control then
        return toggle
    end

    -- Make room for a compact key square immediately before the existing toggle switch.
    control.Size = UDim2.new(0, 100, 0, 28)
    if labels then
        labels.Size = UDim2.new(
            labels.Size.X.Scale,
            labels.Size.X.Offset - 52,
            labels.Size.Y.Scale,
            labels.Size.Y.Offset
        )
    end

    local keyButton = Instance.new("TextButton")
    keyButton.Name = "ToggleHotkeyButton"
    keyButton.AnchorPoint = Vector2.new(1, 0.5)
    keyButton.Position = UDim2.new(1, -52, 0.5, 0)
    keyButton.Size = UDim2.fromOffset(38, 26)
    keyButton.BackgroundColor3 = Color3.fromRGB(34, 38, 49)
    keyButton.BorderSizePixel = 0
    keyButton.AutoButtonColor = false
    keyButton.Text = ToggleHotkeyLabel(savedKey)
    keyButton.TextColor3 = Color3.fromRGB(235, 239, 248)
    keyButton.Font = Enum.Font.GothamSemibold
    keyButton.TextSize = 12
    keyButton.TextTruncate = Enum.TextTruncate.AtEnd
    keyButton.ZIndex = 10
    keyButton.Parent = control

    local keyCorner = Instance.new("UICorner")
    keyCorner.CornerRadius = UDim.new(0, 7)
    keyCorner.Parent = keyButton

    local keyStroke = Instance.new("UIStroke")
    keyStroke.Color = Color3.fromRGB(105, 113, 137)
    keyStroke.Thickness = 1
    keyStroke.Transparency = 0.2
    keyStroke.Parent = keyButton

    local binding = {
        Id = hotkeyId,
        Key = savedKey,
        Toggle = toggle,
        Button = keyButton,
    }
    table.insert(ToggleHotkeyBindings, binding)

    keyButton.MouseButton1Click:Connect(function()
        if ActiveToggleHotkeyCapture then
            ActiveToggleHotkeyCapture.Button.Text = ToggleHotkeyLabel(ActiveToggleHotkeyCapture.Key)
            ActiveToggleHotkeyCapture.Button.BackgroundColor3 = Color3.fromRGB(34, 38, 49)
        end
        ActiveToggleHotkeyCapture = binding
        keyButton.Text = "..."
        keyButton.BackgroundColor3 = Color3.fromRGB(65, 78, 112)
    end)

    return toggle
end

ConnectTracked(UIS.InputBegan, function(input)
    if ActiveToggleHotkeyCapture then
        if input.UserInputType ~= Enum.UserInputType.Keyboard then
            return
        end

        local selectedKey = input.KeyCode.Name
        local binding = ActiveToggleHotkeyCapture
        ActiveToggleHotkeyCapture = nil

        if selectedKey == "Escape" then
            binding.Button.Text = ToggleHotkeyLabel(binding.Key)
            binding.Button.BackgroundColor3 = Color3.fromRGB(34, 38, 49)
            return
        end

        if selectedKey == "Backspace" or selectedKey == "Delete" then
            selectedKey = ""
        end

        binding.Key = selectedKey
        _G.ToggleHotkeys[binding.Id] = selectedKey
        binding.Button.Text = ToggleHotkeyLabel(selectedKey)
        binding.Button.BackgroundColor3 = Color3.fromRGB(34, 38, 49)
        SaveConfiguration()
        return
    end

    if UIS:GetFocusedTextBox() then
        return
    end
    if input.UserInputType ~= Enum.UserInputType.Keyboard then
        return
    end

    local pressedKey = input.KeyCode.Name
    if pressedKey == "Unknown" then
        return
    end

    for _, binding in ipairs(ToggleHotkeyBindings) do
        if binding.Key == pressedKey and binding.Toggle and binding.Toggle.ElementFrame
            and binding.Toggle.ElementFrame.Parent then
            binding.Toggle:Set(not binding.Toggle.Value)
        end
    end
end)

local M1_RANGE = 500
local Net = ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Net")
local RegisterAttack = Net:WaitForChild("RE/RegisterAttack")
local RegisterHit = Net:WaitForChild("RE/RegisterHit")
local RemoteSeed = Net:FindFirstChild("seed")
local State = { FoundRemote = nil, FoundRemoteId = nil, LastAttack = 0 }

-- Christmas event: one simple Auto Bonbon switch.
RJR["Christmas"]:Toggle({
    Title = "Auto Bonbon",
    Desc = "Boucle les livraisons : Santa, cheminées, dialogues, combat dans la maison, sortie. Continue aussi à farmer les Elf.",
    Value = ConfigGet("AutoBonbon"),
    Callback = Bind("AutoBonbon")
})

local function GetChristmasObjectiveText()
    local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local objective = playerGui and playerGui:FindFirstChild("ChristmasObjective")
    local frame = objective and objective:FindFirstChild("Frame")
    local holder = frame and frame:FindFirstChild("Objective")
    if not holder then return "" end
    local face = holder:FindFirstChild("Face")
    local under = holder:FindFirstChild("Under")
    return string.lower(
        tostring(face and face.Text or "") .. " " ..
        tostring(under and under.Text or "")
    )
end

local function NormalizeChristmasObjectiveText(value)
    local text = string.lower(tostring(value or ""))
    local replacements = {
        { "é", "e" }, { "è", "e" }, { "ê", "e" }, { "ë", "e" },
        { "à", "a" }, { "â", "a" }, { "ä", "a" },
        { "î", "i" }, { "ï", "i" }, { "ô", "o" }, { "ö", "o" },
        { "ù", "u" }, { "û", "u" }, { "ü", "u" }, { "ç", "c" },
        { "’", "'" }
    }
    for _, pair in ipairs(replacements) do
        text = string.gsub(text, pair[1], pair[2])
    end
    return text
end

local function HasActiveChristmasCombatObjective()
    local text = NormalizeChristmasObjectiveText(GetChristmasObjectiveText())
    if text == "" then return false end

    if string.find(text, "all done here", 1, true)
        or string.find(text, "head back up the chimney", 1, true)
        or string.find(text, "tout est termin", 1, true)
        or string.find(text, "remonte par la cheminee", 1, true) then
        return false
    end

    local combatVerbs = {
        "defeat ", "kill ", "eliminate ", "destroy ", "slay ",
        "vaincs ", "vaincre ", "tue ", "tuez ", "eliminer ",
        "elimine ", "eliminez ", "detruis ", "detruisez "
    }
    for _, verb in ipairs(combatVerbs) do
        if string.find(text, verb, 1, true) then return true end
    end
    return false
end

local cachedChristmasObjectiveText = nil
local cachedChristmasObjectiveWords = {}

local function GetChristmasObjectiveTargetWords()
    local text = NormalizeChristmasObjectiveText(GetChristmasObjectiveText())
    if text == cachedChristmasObjectiveText then
        return cachedChristmasObjectiveWords
    end

    cachedChristmasObjectiveText = text
    cachedChristmasObjectiveWords = {}

    local combatVerbs = {
        "defeat ", "kill ", "eliminate ", "destroy ", "slay ",
        "vaincs ", "vaincre ", "tue ", "tuez ", "eliminer ",
        "elimine ", "eliminez ", "detruis ", "detruisez "
    }

    local targetPhrase = nil
    for _, verb in ipairs(combatVerbs) do
        local startAt = string.find(text, verb, 1, true)
        if startAt then
            local afterVerb = string.sub(text, startAt + #verb)
            local stopAt = string.find(afterVerb, ":", 1, true)
                or string.find(afterVerb, "!", 1, true)
                or string.find(afterVerb, ".", 1, true)
            targetPhrase = stopAt and string.sub(afterVerb, 1, stopAt - 1) or afterVerb
            break
        end
    end

    if not targetPhrase then return cachedChristmasObjectiveWords end

    targetPhrase = string.gsub(targetPhrase, "^%s+", "")
    local articles = {
        "the ", "a ", "an ", "les ", "des ", "du ", "de la ",
        "de l ", "le ", "la ", "un ", "une ", "l "
    }
    local changed = true
    while changed do
        changed = false
        for _, article in ipairs(articles) do
            if string.sub(targetPhrase, 1, #article) == article then
                targetPhrase = string.sub(targetPhrase, #article + 1)
                changed = true
                break
            end
        end
    end

    local ignored = {
        enemy = true, enemies = true, ennemi = true, ennemis = true,
        monster = true, monsters = true, monstres = true,
        target = true, targets = true, all = true, them = true
    }
    local seen = {}
    local function addWord(word)
        if #word >= 3 and not ignored[word] and not seen[word] then
            seen[word] = true
            table.insert(cachedChristmasObjectiveWords, word)
        end
    end

    for word in string.gmatch(targetPhrase, "[%a]+") do
        addWord(word)
        if word == "snowmen" then
            addWord("snowman")
        elseif word == "elves" then
            addWord("elf")
        elseif string.sub(word, -1) == "s" and #word > 4 then
            addWord(string.sub(word, 1, -2))
        end
    end

    if string.find(targetPhrase, "bonshommes de neige", 1, true)
        or string.find(targetPhrase, "bonhommes de neige", 1, true) then
        addWord("snowman")
        addWord("snowmen")
    end

    return cachedChristmasObjectiveWords
end

local function IsChristmasObjectiveEnemy(model)
    if not model or not model:IsA("Model") then return false end
    local words = GetChristmasObjectiveTargetWords()
    if #words == 0 then return false end

    local humanoid = model:FindFirstChildOfClass("Humanoid")
    local displayName = humanoid and tostring(humanoid.DisplayName or "") or ""
    local modelName = NormalizeChristmasObjectiveText(tostring(model.Name or "") .. " " .. displayName)

    for _, word in ipairs(words) do
        if string.find(modelName, word, 1, true) then return true end
    end
    return false
end

local function GetWorldPosition(instance)
    if not instance then return nil end
    if instance:IsA("BasePart") then return instance.Position end
    if instance:IsA("Attachment") then return instance.WorldPosition end
    if instance:IsA("Model") then
        local ok, boxCFrame = pcall(function()
            local cf = instance:GetBoundingBox()
            return cf
        end)
        if ok and boxCFrame then return boxCFrame.Position end
    end
    return nil
end

local function IsNearChristmasHandoff()
    local character = LocalPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then return false end
    local handoff = Workspace:FindFirstChild("ChristmasHandoff")
    local sack = handoff and handoff:FindFirstChild("GiftSack")
    local position = GetWorldPosition(sack)
    return position ~= nil and (position - root.Position).Magnitude <= 120
end


local function IsSantaDialogueOpen()
    local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local dialogue = playerGui and playerGui:FindFirstChild("DialogueGui")
    local window = dialogue and dialogue:FindFirstChild("DialogueWindow")
    if not window or not window.Visible then return false end
    local title = window:FindFirstChild("Title")
    local text = string.lower(tostring(title and title.Text or ""))
    return string.find(text, "santa claus", 1, true) ~= nil
        or string.find(text, "santa", 1, true) ~= nil
end

local ChristmasSantaDialogueSeen = false

local function IsInChristmasDeliveryRoomContext()
    local character = LocalPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root or root.Position.Y >= -1000 then return false end

    local handoff = Workspace:FindFirstChild("ChristmasHandoff")
    local giftSack = handoff and handoff:FindFirstChild("GiftSack")
    return giftSack ~= nil or HasActiveChristmasCombatObjective()
end

local function TryActivateChristmasButton(button, verifyDialogueChange)
    if not button or not button:IsA("GuiButton") then return false end
    if not button.Visible or not button.Active then return false end

    local function captureDialogueState()
        local window = button
        while window and window.Name ~= "DialogueWindow" do
            window = window.Parent
        end
        if not window then return nil end
        local parts = {}
        for _, item in ipairs(window:GetDescendants()) do
            if item:IsA("TextLabel") or item:IsA("TextButton") then
                local visible = true
                pcall(function() visible = item.Visible end)
                local value = tostring(item.Text or "")
                if visible and value ~= "" then
                    table.insert(parts, item.Name .. "=" .. value)
                end
            end
        end
        table.sort(parts)
        return table.concat(parts, "|")
    end

    local beforeState = verifyDialogueChange and captureDialogueState() or nil
    if type(firesignal) == "function" then
        local fired = pcall(function() firesignal(button.Activated) end)
        if fired then
            if not verifyDialogueChange then return true end
            task.wait(0.3)
            local afterState = captureDialogueState()
            if not button.Parent or not button.Visible or not button.Active
                or (beforeState ~= nil and afterState ~= nil and afterState ~= beforeState) then
                return true
            end
            -- A successful firesignal call is not proof that the game accepted
            -- the click. Fall through to a real input event if the UI did not move.
        end
    end

    local ok, input = pcall(function()
        return game:GetService("VirtualInputManager")
    end)
    if not ok or not input then return false end
    local x = button.AbsolutePosition.X + button.AbsoluteSize.X / 2
    local y = button.AbsolutePosition.Y + button.AbsoluteSize.Y / 2
    local clicked = pcall(function()
        input:SendMouseButtonEvent(x, y, 0, true, game, 0)
        task.wait(0.05)
        input:SendMouseButtonEvent(x, y, 0, false, game, 0)
    end)
    return clicked
end

local function FindFirstChristmasOption(scroller)
    if not scroller then return nil end

    -- The V3 diagnostic confirms that the actual response is Option1.Button.
    -- Its label is rendered as separate character objects, so do not inspect text.
    local option1 = scroller:FindFirstChild("Option1")
    if option1 then
        local button = option1:IsA("GuiButton") and option1 or option1:FindFirstChild("Button", true)
        if button and button:IsA("GuiButton") and button.Visible then
            return button
        end
    end

    -- Fallback for layouts with more than one numbered response.
    local options = {}
    for _, option in ipairs(scroller:GetChildren()) do
        local index = tonumber(string.match(option.Name, "^Option(%d+)$"))
        if index then
            local button = option:IsA("GuiButton") and option or option:FindFirstChild("Button", true)
            if button and button:IsA("GuiButton") and button.Visible then
                table.insert(options, { Index = index, Button = button })
            end
        end
    end
    table.sort(options, function(a, b) return a.Index < b.Index end)
    return options[1] and options[1].Button or nil
end

local function GetChristmasDialogueSignature(window)
    local parts = {}
    for _, item in ipairs(window:GetDescendants()) do
        if item:IsA("TextLabel") or item:IsA("TextButton") then
            local okVisible, visible = pcall(function() return item.Visible end)
            local value = tostring(item.Text or "")
            if okVisible and visible and value ~= "" then
                table.insert(parts, item.Name .. "=" .. value)
            end
        end
    end
    table.sort(parts)
    return table.concat(parts, "|")
end

-- Dialogue automation: continue every page and prefer affirmative / accept choices.
-- It only runs while Auto Bonbon is active in the Christmas event flow.
SpawnTracked(function()
    local lastActionAt = 0
    local lastActionSignature = nil
    while RuntimeAlive() do
        if not _G.AutoBonbon then
            lastActionSignature = nil
            task.wait(0.35)
            continue
        end

        if IsSantaDialogueOpen() then
            ChristmasSantaDialogueSeen = true
        end

        local deliveryActive = IsNearChristmasHandoff()
            or HasActiveChristmasCombatObjective()
            or IsSantaDialogueOpen()
            or IsInChristmasDeliveryRoomContext()
        if not deliveryActive then
            lastActionSignature = nil
            task.wait(0.3)
            continue
        end

        local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        local dialogue = playerGui and playerGui:FindFirstChild("DialogueGui")
        local window = dialogue and dialogue:FindFirstChild("DialogueWindow")
        if not window or not window.Visible then
            lastActionSignature = nil
            task.wait(0.2)
            continue
        end

        local signature = GetChristmasDialogueSignature(window)
        local pageButton = window:FindFirstChild("PageButton")
        local optionsList = window:FindFirstChild("OptionsList")
        local scroller = optionsList and optionsList:FindFirstChild("Scroller")
        local responseButton = FindFirstChristmasOption(scroller)

        if os.clock() - lastActionAt >= 0.65
            and (lastActionSignature ~= signature or os.clock() - lastActionAt >= 2.5) then
            local clicked = false
            if responseButton and responseButton.Active then
                clicked = TryActivateChristmasButton(responseButton, true)
            elseif pageButton and pageButton.Visible and pageButton.Active then
                clicked = TryActivateChristmasButton(pageButton, true)
            end

            if clicked then
                lastActionAt = os.clock()
                lastActionSignature = signature
                task.wait(0.7)
            else
                task.wait(0.15)
            end
        else
            task.wait(0.15)
        end
    end
end)


local function GetActiveRaidIsland()
    local worldOrigin = Workspace:FindFirstChild("_WorldOrigin")
    local locations = worldOrigin and worldOrigin:FindFirstChild("Locations")
    if not locations then return nil, nil end

    -- Raid islands are exposed progressively as each wave is cleared. The
    -- highest numbered marker currently present is the newly unlocked island.
    -- Do NOT choose by player distance: Auto Raid hovers over the previous
    -- island, so distance-based detection can remain stuck there forever.
    for index = 5, 1, -1 do
        local island = locations:FindFirstChild("Island " .. tostring(index))
        if island then
            return index, island
        end
    end
    return nil, nil
end

local IsRaidCurrentlyActive

local function RaidAttackEnabled()
    -- Keep raid attacks tied to the live raid session, not stale Island markers.
    -- The timer is authoritative once its GUI has replicated.
    local raidIsActive = IsRaidCurrentlyActive == nil or IsRaidCurrentlyActive()
    if not raidIsActive then return false end
    if _G.RaidAutoComplete == true then return true end
    local islandIndex = GetActiveRaidIsland()
    return _G.RaidInstantKill45 == true and (islandIndex == 4 or islandIndex == 5)
end

SpawnTracked(function()
    local folders = { ReplicatedStorage:FindFirstChild("Util"), ReplicatedStorage:FindFirstChild("Common"), ReplicatedStorage:FindFirstChild("Remotes"), ReplicatedStorage:FindFirstChild("Assets"), ReplicatedStorage:FindFirstChild("FX") }
    local function checkChild(child)
        if child:IsA("RemoteEvent") and child:GetAttribute("Id") then
            State.FoundRemoteId = child:GetAttribute("Id")
            State.FoundRemote = child
        end
    end
    for _, folder in ipairs(folders) do
        if folder then
            for _, child in ipairs(folder:GetChildren()) do checkChild(child) end
            ConnectTracked(folder.ChildAdded, checkChild)
        end
    end
end)

-- Haunted Castle targets for Bone farming. The in-game enemy spelling is "Posessed Mummy".
-- Ghosts are included because the Gravestone can spawn hostile Ghost enemies there.
local HauntedCastleEnemyNames = {
    ["Reborn Skeleton"] = true,
    ["Living Zombie"] = true,
    ["Demonic Soul"] = true,
    ["Posessed Mummy"] = true,
    ["Posessed Mummies"] = true,
    ["Possessed Mummy"] = true,
    ["Possessed Mummies"] = true,
    ["Ghost"] = true,
}

local function IsHauntedCastleEnemy(modelOrName)
    local name = typeof(modelOrName) == "Instance" and modelOrName.Name or tostring(modelOrName or "")
    if HauntedCastleEnemyNames[name] then return true end
    local lower = string.lower(name)
    return lower:find("reborn skeleton", 1, true) ~= nil
        or lower:find("living zombie", 1, true) ~= nil
        or lower:find("demonic soul", 1, true) ~= nil
        or lower:find("posessed mummy", 1, true) ~= nil
        or lower:find("possessed mummy", 1, true) ~= nil
end

local function HasElfMarker(instance)
    if not instance then return false end
    local ok, attributes = pcall(function() return instance:GetAttributes() end)
    if ok and type(attributes) == "table" then
        for key, value in pairs(attributes) do
            local keyText = string.lower(tostring(key))
            local valueText = type(value) == "string" and string.lower(value) or ""
            if (keyText == "elf" or string.find(keyText, "elf", 1, true)) and
                (value == true or value == 1 or valueText == "true" or
                 valueText == "elf" or valueText == "christmaself") then
                return true
            end
            if valueText == "elf" or valueText == "christmaself" then
                return true
            end
        end
    end

    local tagsOk, tags = pcall(function()
        return game:GetService("CollectionService"):GetTags(instance)
    end)
    if tagsOk and type(tags) == "table" then
        for _, tag in ipairs(tags) do
            if string.lower(tostring(tag)) == "elf" then return true end
        end
    end
    return false
end

local function IsElfCandyTarget(model)
    if not model then return false end
    local name = string.lower(tostring(model.Name or ""))
    local marked = name == "elf" or string.find(name, "[elf]", 1, true) ~= nil
        or HasElfMarker(model)
    if not marked then
        local humanoid = model:FindFirstChildOfClass("Humanoid")
        marked = humanoid and HasElfMarker(humanoid) or false
    end
    if not marked then return false end

    -- Candy drops are limited to NPCs close to the player's level.
    local data = LocalPlayer:FindFirstChild("Data")
    local levelObject = data and data:FindFirstChild("Level")
    local playerLevel = tonumber(levelObject and levelObject.Value)
    local npcLevel = tonumber(string.match(name, "%[lv%.%s*(%d+)%]"))
        or tonumber(string.match(name, "%[level%s*(%d+)%]"))
    if playerLevel and npcLevel and math.abs(playerLevel - npcLevel) > 100 then
        return false
    end
    return true
end

local function IsChristmasCandyTarget(model, deliveryCombatObjective)
    if not model then return false end
    if IsElfCandyTarget(model) then return true end

    local name = NormalizeChristmasObjectiveText(tostring(model.Name or ""))
    if string.find(name, "krampus", 1, true) then return true end

    if deliveryCombatObjective == true then
        -- This predicate is used for Workspace.Enemies and _WorldOrigin.Enemies:
        -- every live model in those folders is a hostile enemy, regardless of type.
        return true
    end
    return false
end

local function GetTargets()
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return {} end

    local targets = {}
    local myPos = root.Position
    local seenTargets = {}
    local seaEventOnly = _G.SeaEventAutoFight == true
    local autoBonbonOnly = _G.AutoBonbon == true
    local deliveryCombatObjective = autoBonbonOnly and HasActiveChristmasCombatObjective()

    local function collect(container, include, boneOnly, seaEventOnly, christmasOnly)
        if not container or not include then return end
        -- Blox Fruits keeps active enemy models as direct children of these
        -- containers. Avoid recursive scans of every body part/accessory.
        for _, model in ipairs(container:GetChildren()) do
            if not model:IsA("Model") or seenTargets[model] or model == char then
                continue
            end
            if boneOnly and not IsHauntedCastleEnemy(model) then continue end
            if seaEventOnly and not (Runtime.IsSeaEventFightSelected
                and Runtime.IsSeaEventFightSelected(model)) then continue end
            if christmasOnly and not IsChristmasCandyTarget(model, deliveryCombatObjective) then
                continue
            end
            seenTargets[model] = true
            local tRoot = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
            local tHum = model:FindFirstChildOfClass("Humanoid")
            if tRoot and tHum and tHum.Health > 0 then
                if (tRoot.Position - myPos).Magnitude < M1_RANGE then
                    table.insert(targets, {
                        Model = model,
                        Root = tRoot,
                        Head = model:FindFirstChild("Head") or tRoot
                    })
                end
            end
        end
    end

    local boneOnly = _G.AutoBone == true and not (_G.FastAttackMobs == true or RaidAttackEnabled())
    local enemiesFolder = Workspace:FindFirstChild("Enemies")
    local otherMobsWanted = not seaEventOnly and not autoBonbonOnly
        and (_G.FastAttackMobs or RaidAttackEnabled() or _G.AutoBone)
    collect(enemiesFolder, otherMobsWanted, boneOnly)
    local worldOrigin = Workspace:FindFirstChild("_WorldOrigin")
    local worldEnemies = worldOrigin and worldOrigin:FindFirstChild("Enemies")
    collect(worldEnemies, otherMobsWanted, boneOnly)
    if _G.AutoBonbon == true then
        collect(enemiesFolder, true, false, false, true)
        collect(worldEnemies, true, false, false, true)

        if deliveryCombatObjective then
            local map = Workspace:FindFirstChild("Map")
            local rooms = map and map:FindFirstChild("ChristmasChimneyRooms")
            if rooms then
                for _, model in ipairs(rooms:GetDescendants()) do
                    if model:IsA("Model") and not seenTargets[model]
                        and IsChristmasObjectiveEnemy(model) then
                        seenTargets[model] = true
                        local targetRoot = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
                        local humanoid = model:FindFirstChildOfClass("Humanoid")
                        if targetRoot and humanoid and humanoid.Health > 0
                            and (targetRoot.Position - myPos).Magnitude < M1_RANGE then
                            table.insert(targets, {
                                Model = model,
                                Root = targetRoot,
                                Head = model:FindFirstChild("Head") or targetRoot
                            })
                        end
                    end
                end
            end
        end
    end
    if RaidAttackEnabled() then
        collect(Workspace:FindFirstChild("RaidEnemies"), true, false)
        collect(worldOrigin and worldOrigin:FindFirstChild("RaidEnemies"), true, false)
    end
    if _G.SeaEventAutoFight == true then
        collect(enemiesFolder, true, false, true)
        collect(worldEnemies, true, false, true)
        collect(Workspace:FindFirstChild("SeaEvents"), true, false, true)
    end
    collect(Workspace:FindFirstChild("Characters"), _G.FastAttackPlayers and not autoBonbonOnly)
    return targets
end
local lastBonbonEquipAttempt = 0
local lastBonbonWeaponNotice = 0
local function EnsureAutoBonbonWeapon()
    if not _G.AutoBonbon or not HasActiveChristmasCombatObjective() then return false end
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not character or not humanoid or humanoid.Health <= 0 then return false end
    if character:FindFirstChildOfClass("Tool") or character:FindFirstChild("EquippedWeapon") then
        return true
    end
    if os.clock() - lastBonbonEquipAttempt < 1.5 then return false end
    lastBonbonEquipAttempt = os.clock()

    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
    local preferred = {"Melee", "Sword", "Blox Fruit", "Gun"}
    for _, wanted in ipairs(preferred) do
        if backpack then
            for _, tool in ipairs(backpack:GetChildren()) do
                if tool:IsA("Tool") and tostring(tool.ToolTip) == wanted then
                    local ok = pcall(function() humanoid:EquipTool(tool) end)
                    if ok and tool.Parent == character then
                        return true
                    end
                end
            end
        end
    end

    if os.clock() - lastBonbonWeaponNotice >= 12 then
        lastBonbonWeaponNotice = os.clock()
        pcall(function()
            WindUI:Notify({
                Title = "Nidal Hub | Auto Bonbon",
                Content = "Aucune arme de combat détectée dans le sac. Ajoute un style de combat, une épée, un fruit ou un fusil.",
                Duration = 5
            })
        end)
    end
    return false
end

local function PerformAttack(useEncryptedChannel)
    local char = LocalPlayer.Character
    if not char then return end
    local hasTool = char:FindFirstChildOfClass("Tool") or char:FindFirstChild("EquippedWeapon")
    if not hasTool then return end
    local targets = GetTargets()
    if #targets == 0 then return end
    local mainTarget = targets[1]
    local hitList = {}
    for i, target in ipairs(targets) do table.insert(hitList, {target.Model, target.Root}) end
    pcall(function()
        RegisterAttack:FireServer(0)
        RegisterHit:FireServer(mainTarget.Head, hitList)
    end)
    if useEncryptedChannel and State.FoundRemote and State.FoundRemoteId then
        pcall(function()
            local seedValue = RemoteSeed and RemoteSeed:InvokeServer() or 1
            local encryptedId = bit32.bxor(State.FoundRemoteId + 909090, seedValue * 2)
            local rawName = "RE/RegisterHit"
            local timestamp = math.floor(workspace:GetServerTimeNow() / 10 % 10) + 1
            local encryptedName = string.gsub(rawName, ".", function(c) return string.char(bit32.bxor(string.byte(c), timestamp)) end)
            State.FoundRemote:FireServer(encryptedName, encryptedId, mainTarget.Head, hitList)
        end)
    end
end
SpawnTracked(function()
    while RuntimeAlive() do
        if not (_G.FastAttackMobs or _G.FastAttackPlayers or RaidAttackEnabled() or _G.AutoBone or _G.SeaEventAutoFight or _G.AutoBonbon) then
            task.wait(0.3)
            continue
        end
        local startTime = tick()
        if _G.AutoBonbon and HasActiveChristmasCombatObjective() then
            pcall(EnsureAutoBonbonWeapon)
        end
        pcall(PerformAttack, _G.FastAttackMode ~= "Mode 1")
        local elapsed = tick() - startTime
        task.wait(math.max(0.075 - elapsed, 0.001))
    end
end)
RJR[L("Aura")]:Dropdown(LDropdown({
    Title = L("Fast Attack Mode"),
    Values = {"Mode 1", "Mode 2 (fails on some accounts)"},
    Value = ConfigGet("FastAttackMode"),
    Callback = Bind("FastAttackMode")
}))
CreateToggleWithHotkey(RJR[L("Aura")], {
    Title = L("Fast Attack Mobs"),
    Value = ConfigGet("FastAttackMobs"),
    Callback = Bind("FastAttackMobs")
}, "FastAttackMobs")
CreateToggleWithHotkey(RJR[L("Aura")], {
    Title = L("Fast Attack Players"),
    Value = ConfigGet("FastAttackPlayers"),
    Callback = Bind("FastAttackPlayers")
}, "FastAttackPlayers")
SpawnTracked(function()
    local Players = game:GetService("Players")
    local RepStorage = game:GetService("ReplicatedStorage")
    local WS = workspace
    local player = Players.LocalPlayer

    local Net = RepStorage:WaitForChild("Modules"):WaitForChild("Net")
    local ShootGunEvent = Net:WaitForChild("RE/ShootGunEvent")
    local Validator2 = RepStorage:WaitForChild("Remotes"):WaitForChild("Validator2")

    local shootFunc, idx, dragonReady = nil, {}, false
    local LIMB_PARTS = {
        "Head", "UpperTorso", "LowerTorso",
        "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm",
        "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg",
        "HumanoidRootPart"
    }

    local VALID_SEA_ENEMIES = {
        "Terrorshark", "Shark", "Piranha",
        "Fish Crew Member", "Haunted Crew Member",
        "FishBoat", "PirateBrigade", "PirateGrandBrigade"
    }

    local function getRandomLimb(character)
        if not character then return nil end
        local available = {}
        for _, name in ipairs(LIMB_PARTS) do
            local part = character:FindFirstChild(name)
            if part and part:IsA("BasePart") then
                available[#available + 1] = part
            end
        end
        if #available == 0 then return character:FindFirstChild("HumanoidRootPart") end
        return available[math.random(1, #available)]
    end

    local function initDragon()
        if dragonReady then return end
        local success = pcall(function()
            local cc = require(RepStorage:WaitForChild("Controllers"):WaitForChild("CombatController"))
            for _, v in ipairs(debug.getupvalues(cc.Attack)) do
                if type(v) == "function" then
                    for i, uv in ipairs(debug.getupvalues(v)) do
                        if uv == 727595 then
                            shootFunc = v
                            idx = { u25 = i-3, u21 = i-2, u24 = i-1, u20 = i, u22 = i+1, u23 = i+2, u26 = i+3 }
                            break
                        end
                    end
                    if shootFunc then break end
                end
            end
        end)
        if success and shootFunc then dragonReady = true end
    end

    local function fireShot(pos, hit)
        if not shootFunc then return end
        local u20 = debug.getupvalue(shootFunc, idx.u20)
        local u21 = debug.getupvalue(shootFunc, idx.u21)
        local u22 = debug.getupvalue(shootFunc, idx.u22)
        local u23 = debug.getupvalue(shootFunc, idx.u23)
        local u24 = debug.getupvalue(shootFunc, idx.u24)
        local u25 = debug.getupvalue(shootFunc, idx.u25)
        local u26 = debug.getupvalue(shootFunc, idx.u26)
        local u79 = u25 * u21
        local u80 = (u24 * u21 + u25 * u20) % u22
        u80 = (u80 * u22 + u79) % u23
        u24 = math.floor(u80 / u22)
        u25 = u80 - u24 * u22
        u26 = u26 + 1
        debug.setupvalue(shootFunc, idx.u24, u24)
        debug.setupvalue(shootFunc, idx.u25, u25)
        debug.setupvalue(shootFunc, idx.u26, u26)
        Validator2:FireServer(math.floor(u80 / u23 * 16777215), u26)
        ShootGunEvent:FireServer(pos, { hit })
    end

    local function getAllPlayerBoatModels()
        local models = {}
        local boats = WS:FindFirstChild("Boats")
        if boats then
            for _, v in ipairs(boats:GetChildren()) do
                local owner = v:FindFirstChild("Owner")
                if owner and owner.Value and tostring(owner.Value) ~= "" then
                    models[v.Name] = true
                end
            end
        end
        return models
    end

    local function IsSilentAimEnemy(target)
        if not target or target == player then return false end
        local main = player:FindFirstChild("PlayerGui") and player.PlayerGui:FindFirstChild("Main")
        local frame = main and main:FindFirstChild("Allies")
            and main.Allies:FindFirstChild("Container")
            and main.Allies.Container:FindFirstChild("Allies")
            and main.Allies.Container.Allies:FindFirstChild("ScrollingFrame")
            and main.Allies.Container.Allies.ScrollingFrame:FindFirstChild("Frame")
        if frame and frame:FindFirstChild(target.Name) then return false end
        local myTeam = player.Team
        local targetTeam = target.Team
        if myTeam and targetTeam and myTeam.Name == "Marines" and targetTeam.Name == "Marines" then return false end
        return true
    end

    local function IsRubberTarget(target)
        local isRubber = false
        pcall(function()
            local fruit = target.Data.DevilFruit.Value
            if typeof(fruit) == "string" and fruit:find("Rubber") then
                isRubber = true
            end
        end)
        return isRubber
    end

    local AttackRange = 450

    local function getClosestSeaTarget()
        local char = player.Character
        if not char then return nil end
        local myHRP = char:FindFirstChild("HumanoidRootPart")
        if not myHRP then return nil end

        local best, bestDist = nil, AttackRange
        local playerBoats = getAllPlayerBoatModels()

        if _G.GunM1Mobs then
            local seaBeasts = WS:FindFirstChild("SeaBeasts")
            if seaBeasts then
                for _, e in ipairs(seaBeasts:GetChildren()) do
                    local hrp = e:FindFirstChild("HumanoidRootPart")
                    local hp = e:FindFirstChild("Health")
                    if hrp and hp and hp:IsA("ValueBase") and hp.Value > 0 then
                        local segment = e:FindFirstChild("Leviathan Segment")
                        if segment then
                            local dist = (segment.Position - myHRP.Position).Magnitude
                            if dist < bestDist then
                                bestDist = dist
                                best = segment
                            end
                        end
                        local dist = (hrp.Position - myHRP.Position).Magnitude
                        if dist < bestDist then
                            bestDist = dist
                            best = getRandomLimb(e) or hrp
                        end
                    end
                end
            end

            local enemies = WS:FindFirstChild("Enemies")
            if enemies then
                for _, e in ipairs(enemies:GetChildren()) do
                    if not table.find(VALID_SEA_ENEMIES, e.Name) then continue end
                    if playerBoats[e.Name] then continue end

                    local engine = e:FindFirstChild("Engine")
                    local isBoat = engine and e:FindFirstChild("VehicleSeat")
                    if isBoat then
                        local hp = e:FindFirstChild("Health")
                        if hp and hp:IsA("ValueBase") and hp.Value > 0 then
                            local dist = (engine.Position - myHRP.Position).Magnitude
                            if dist < bestDist then
                                bestDist = dist
                                best = engine
                            end
                        end
                    else
                        local hrp = e:FindFirstChild("HumanoidRootPart")
                        local hum = e:FindFirstChildOfClass("Humanoid")
                        if hrp and hum and hum.Health > 0 then
                            local dist = (hrp.Position - myHRP.Position).Magnitude
                            if dist < bestDist then
                                bestDist = dist
                                best = getRandomLimb(e) or hrp
                            end
                        end
                    end
                end
            end

            local function scanNPC(node, depth)
                if not node then return end
                for _, enemy in node:GetChildren() do
                    local eHum = enemy:FindFirstChildOfClass("Humanoid")
                    local eRoot = enemy:FindFirstChild("HumanoidRootPart")
                    if eRoot and eHum and eHum.Health > 0 then
                        local dist = (eRoot.Position - myHRP.Position).Magnitude
                        if dist < bestDist then
                            bestDist = dist
                            best = getRandomLimb(enemy) or eRoot
                        end
                    elseif depth < 3 and not enemy:IsA("BasePart") then
                        scanNPC(enemy, depth + 1)
                    end
                end
            end
            scanNPC(WS:FindFirstChild("Enemies"), 0)
            scanNPC(WS:FindFirstChild("SeaEvents"), 0)
        end

        if _G.GunM1Players then
            for _, p in ipairs(Players:GetPlayers()) do
                if p == player then continue end
                if p:GetAttribute("PvpDisabled") == true then continue end
                if IsRubberTarget(p) then continue end
                if not IsSilentAimEnemy(p) then continue end
                local pChar = p.Character
                local pHRP = pChar and pChar:FindFirstChild("HumanoidRootPart")
                local pHum = pChar and pChar:FindFirstChildOfClass("Humanoid")
                if pHRP and pHum and pHum.Health > 0 then
                    local dist = (pHRP.Position - myHRP.Position).Magnitude
                    if dist < bestDist then
                        bestDist = dist
                        best = pHRP
                    end
                end
            end
        end

        return best
    end

    SpawnTracked(function()
        while RuntimeAlive() and not dragonReady do initDragon() task.wait(1) end
        print("[Sea Events] Dragonstorm ready")
        while RuntimeAlive() do
            if not (_G.GunM1Mobs or _G.GunM1Players) then task.wait(0.3) continue end
            task.wait()
            local char = player.Character
            if not char then continue end
            local tool = char:FindFirstChildOfClass("Tool")
            if not tool or tool.Name ~= "Dragonstorm" then continue end
            local target = getClosestSeaTarget()
            if target then
                fireShot(target.Position, target)
            end
        end
    end)
end)
CreateToggleWithHotkey(RJR[L("Aura")], {
    Title = L("Gun M1 Mobs"),
    Value = ConfigGet("GunM1Mobs"),
    Callback = Bind("GunM1Mobs")
}, "GunM1Mobs")
CreateToggleWithHotkey(RJR[L("Aura")], {
    Title = L("Gun M1 Players"),
    Value = ConfigGet("GunM1Players"),
    Callback = Bind("GunM1Players")
}, "GunM1Players")
do
    local FruitAttackConnection = nil
    local FruitAttack = false

    local function GetPlayerFruit()
        local char = LocalPlayer.Character
        if not char then return nil end
        for _, tool in pairs(char:GetChildren()) do
            if tool:IsA("Tool") and tool.ToolTip == "Blox Fruit" then
                return tool
            end
        end
        local backpack = LocalPlayer:FindFirstChild("Backpack")
        if backpack then
            for _, tool in pairs(backpack:GetChildren()) do
                if tool:IsA("Tool") and tool.ToolTip == "Blox Fruit" then
                    return tool
                end
            end
        end
        return nil
    end

    local function GetMaxCombo(tool)
        if not tool then return 5 end
        local n = tool.Name
        if n == "T-Rex-T-Rex" then return 4 end
        if n == "Blade-Blade" then return 2 end
        if n == "Pain-Pain" then return 4 end
        if n == "Control-Control" then return 4 end
        if n == "Gas-Gas" then return 5 end
        if n == "Dragon-Dragon" then
            local char = LocalPlayer.Character
            return (char and char:FindFirstChild("DragonHybrid")) and 5 or 3
        end
        return 5
    end

    local function SetFruitM1Enabled(enabled)
        FruitAttack = enabled
        if enabled then
            if FruitAttackConnection then
                task.cancel(FruitAttackConnection)
            end
            FruitAttackConnection = SpawnTracked(function()
                while FruitAttack do
                    task.wait(0.1)
                    local fruit = GetPlayerFruit()
                    if not fruit then continue end
                    local remote = fruit:FindFirstChild("LeftClickRemote")
                    if not remote then continue end
                    local char = LocalPlayer.Character
                    local myHRP = char and char:FindFirstChild("HumanoidRootPart")
                    if not myHRP then continue end
                    for _, player in pairs(Players:GetPlayers()) do
                        if player ~= LocalPlayer and player.Character then
                            local targetHRP = player.Character:FindFirstChild("HumanoidRootPart")
                            local hum       = player.Character:FindFirstChild("Humanoid")
                            if targetHRP and hum and hum.Health > 0
                                and (targetHRP.Position - myHRP.Position).Magnitude < 500 then
                                local dir = (targetHRP.Position - myHRP.Position).Unit
                                pcall(function() remote:FireServer(Vector3.new(dir.X, dir.Y, dir.Z), 1, true) end)
                            end
                        end
                    end
                    local enemiesFolder = Workspace:FindFirstChild("Enemies")
                    if enemiesFolder then
                        for _, npc in pairs(enemiesFolder:GetChildren()) do
                            local targetHRP = npc:FindFirstChild("HumanoidRootPart")
                            local hum       = npc:FindFirstChild("Humanoid")
                            if targetHRP and hum and hum.Health > 0
                                and (targetHRP.Position - myHRP.Position).Magnitude < 500 then
                                local dir = (targetHRP.Position - myHRP.Position).Unit
                                pcall(function() remote:FireServer(Vector3.new(dir.X, dir.Y, dir.Z), 1, true) end)
                            end
                        end
                    end
                end
            end)
        else
            if FruitAttackConnection then
                task.cancel(FruitAttackConnection)
                FruitAttackConnection = nil
            end
        end
    end

    if _G.FruitM1 then
        SetFruitM1Enabled(true)
    end
    CreateToggleWithHotkey(RJR[L("Aura")], {
        Title = L("Fruit M1"),
        Value = _G.FruitM1,
        Callback = function(vatt)
            _G.FruitM1 = vatt
            SetFruitM1Enabled(vatt)
            SaveConfiguration()
        end
    }, "FruitM1")

    local VoidFruitM1Thread = nil
    local voidVec = Vector3.new(9e30, 9e30, 9e30)

    local function SetVoidFruitM1Enabled(enabled)
        if VoidFruitM1Thread then
            task.cancel(VoidFruitM1Thread)
            VoidFruitM1Thread = nil
        end
        if not enabled then return end
        VoidFruitM1Thread = SpawnTracked(function()
            while RuntimeAlive() and _G.VoidFruitM1 do
                task.wait(0.3)
                local fruit = GetPlayerFruit()
                local remote = fruit and fruit:FindFirstChild("LeftClickRemote")
                if not remote then continue end
                local maxCombo = GetMaxCombo(fruit)
                pcall(function() remote:FireServer(voidVec, maxCombo, true) end)
            end
        end)
    end

    if _G.VoidFruitM1 then
        SetVoidFruitM1Enabled(true)
    end
    CreateToggleWithHotkey(RJR[L("Aura")], {
        Title = L("Void Fruit M1"),
        Value = _G.VoidFruitM1,
        Callback = function(vatt)
            _G.VoidFruitM1 = vatt
            SetVoidFruitM1Enabled(vatt)
            SaveConfiguration()
        end
    }, "VoidFruitM1")
end
local function startAutoHakiLoop()
    SpawnTracked(function()
        local ReplicatedStorage = game:GetService("ReplicatedStorage")
        local remotes = ReplicatedStorage:WaitForChild("Remotes", 5)
        local commF = remotes and remotes:WaitForChild("CommF_", 5)
        while RuntimeAlive() do
            task.wait(2)
            if _G.AutoHaki and commF then
                local Character = LocalPlayer.Character
                if Character and not Character:FindFirstChild("HasBuso") then
                    pcall(function()
                        commF:InvokeServer("Buso")
                    end)
                end
            end
        end
    end)
end
do
local function TurnOnV4()
    local char = LocalPlayer.Character
    if not char then return end
    local energy = char:FindFirstChild("RaceEnergy")
    local transformed = char:FindFirstChild("RaceTransformed")
    if not energy or energy.Value < 1 or not transformed or transformed.Value then
        return
    end
    local awakening = (LocalPlayer.Backpack and LocalPlayer.Backpack:FindFirstChild("Awakening"))
        or char:FindFirstChild("Awakening")
    if awakening then
        pcall(function() awakening.RemoteFunction:InvokeServer(true) end)
    end
end

local function TurnOnV3()
    local CommE = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("CommE")
    if CommE then
        pcall(function() CommE:FireServer("ActivateAbility") end)
    end
end

local function handleAbility(abilityType)
    SpawnTracked(function()
        while RuntimeAlive() do
            if _G["Auto"..abilityType] then
                if abilityType == "V4" then
                    pcall(TurnOnV4)
                    task.wait(1)
                elseif abilityType == "V3" then
                    pcall(TurnOnV3)
                    task.wait(2)
                else
                    task.wait(1)
                end
            else
                task.wait(1)
            end
        end
    end)
end
handleAbility("V3")
handleAbility("V4")
end

startAutoHakiLoop()

do
    local CollectionService = game:GetService("CollectionService")
    local Lighting = game:GetService("Lighting")

    local function kenAttr(name)
        local value = LocalPlayer:GetAttribute(name)
        if value ~= nil then return value end
        local char = LocalPlayer.Character
        if char then return char:GetAttribute(name) end
        return nil
    end

    local function isKenActive()
        local active = kenAttr("KenActive")
        if active ~= nil then return active == true end
        local blur = Lighting:FindFirstChild("Blur")
        return blur ~= nil and blur.Enabled == true
    end

    local lastKenAt = 0
    SpawnTracked(function()
        while RuntimeAlive() do
            task.wait(1)
            if _G.AutoKen and tick() - lastKenAt >= 2 then
                pcall(function()
                    local char = LocalPlayer.Character
                    local hum = char and char:FindFirstChildOfClass("Humanoid")
                    if not (char and hum and hum.Health > 0) then return end
                    if char:FindFirstChild("KenDisabled") then return end
                    if not CollectionService:HasTag(char, "Ken") then return end
                    if isKenActive() then return end
                    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
                    local CommE = remotes and remotes:FindFirstChild("CommE")
                    if not (CommE and CommE:IsA("RemoteEvent")) then return end
                    lastKenAt = tick()
                    CommE:FireServer("Ken", true)
                end)
            end
        end
    end)
end

local RAID_FRUIT_MAX_PRICE = 1000000

local function GetCommF()
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    return remotes and remotes:FindFirstChild("CommF_")
end

local function IsRaidChip(tool)
    if not tool or not tool:IsA("Tool") then return false end
    local n = string.lower(tool.Name)
    return string.find(n, "chip", 1, true) ~= nil
        or string.find(n, "micro", 1, true) ~= nil
end

local function HasRaidChip()
    local containers = { LocalPlayer.Character, LocalPlayer:FindFirstChild("Backpack") }
    for _, cont in ipairs(containers) do
        if cont then
            for _, t in ipairs(cont:GetChildren()) do
                if IsRaidChip(t) then return true end
            end
        end
    end
    return false
end

local function EquipRaidPaymentFruit(tool)
    if not tool or not tool:IsA("Tool") then return false end
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not (character and humanoid and humanoid.Health > 0) then return false end
    if tool.Parent ~= character then
        pcall(function() humanoid:EquipTool(tool) end)
    end
    local deadline = os.clock() + 2
    repeat
        if tool.Parent == character then return true end
        task.wait(0.1)
    until os.clock() >= deadline
    return tool.Parent == character
end

-- Reads the player's stored-fruit inventory (not the general fruit shop list),
-- then uses the shop catalogue only to look up each fruit's Beli value.
local function NormalizeFruitName(name)
    local value = string.lower(tostring(name or ""))
    value = value:gsub("%s*fruit%s*$", "")
    value = value:gsub("[^%w]", "")
    if #value > 0 and #value % 2 == 0 then
        local half = #value / 2
        if value:sub(1, half) == value:sub(half + 1) then
            value = value:sub(1, half)
        end
    end
    return value
end

-- Fallback dealer prices are used only when the server's GetFruits catalogue
-- does not contain a matching row. Values are Beli prices, not trade values.
local RAID_FRUIT_FALLBACK_PRICES = {
    rocket = 5000, spin = 7500, blade = 30000, spring = 60000,
    bomb = 80000, smoke = 100000, spike = 180000, flame = 250000,
    ice = 350000, sand = 420000, dark = 500000, eagle = 550000,
    diamond = 600000, light = 650000, rubber = 750000,
    ghost = 940000, magma = 960000,
}

local function FruitNamesMatch(a, b)
    local na, nb = NormalizeFruitName(a), NormalizeFruitName(b)
    return na ~= "" and nb ~= "" and (na == nb)
end

-- Snapshot existing physical fruit tools so an already-held fruit is NEVER
-- mistaken for a newly un-stored fruit.
local function SnapshotPhysicalFruitTools()
    local snapshot = {}
    local containers = { LocalPlayer.Character, LocalPlayer:FindFirstChild("Backpack") }
    for _, cont in ipairs(containers) do
        if cont then
            for _, tool in ipairs(cont:GetChildren()) do
                if tool:IsA("Tool") then
                    snapshot[tool] = true
                end
            end
        end
    end
    return snapshot
end

local function FindNewPhysicalFruitTool(expectedName, snapshot)
    local containers = { LocalPlayer.Character, LocalPlayer:FindFirstChild("Backpack") }
    local newFruitTools = {}
    for _, cont in ipairs(containers) do
        if cont then
            for _, tool in ipairs(cont:GetChildren()) do
                if tool:IsA("Tool") and not snapshot[tool] then
                    local tooltip = string.lower(tostring(tool.ToolTip or ""))
                    local toolName = tool.Name
                    local originalName = tool:GetAttribute("OriginalName")
                    local looksLikeFruit = tooltip:find("fruit", 1, true) ~= nil
                        or string.lower(toolName):find("fruit", 1, true) ~= nil
                        or (type(originalName) == "string" and originalName ~= "")
                    if looksLikeFruit then
                        newFruitTools[#newFruitTools + 1] = tool
                        if FruitNamesMatch(toolName, expectedName)
                            or (type(originalName) == "string" and FruitNamesMatch(originalName, expectedName)) then
                            return tool
                        end
                    end
                end
            end
        end
    end
    -- Some game versions rename the physical tool after loading. Because the
    -- snapshot was taken immediately before LoadFruit, a single newly-added
    -- fruit tool is still unambiguous.
    if #newFruitTools == 1 then return newFruitTools[1] end
    return nil
end

local function LoadCheapestRaidFruit()
    local commF = GetCommF()
    if not commF then
        WindUI:Notify({ Title = "Raid Chip", Content = "CommF_ remote unavailable.", Duration = 5 })
        return false
    end

    -- Some game versions currently return nil from getInventoryFruits.
    -- In that case, use GetFruits only as a CATALOGUE of names/prices, then
    -- ask LoadFruit for each candidate in ascending price order. The server
    -- itself decides whether that fruit is actually stored on this account.
    local storedOk, stored = pcall(function()
        return commF:InvokeServer("getInventoryFruits")
    end)

    local priceByName = {}
    local candidatesByName = {}

    local function AddCandidate(name, price)
        if type(name) ~= "string" or name == "" then return end
        price = tonumber(price)
        if not price or price >= RAID_FRUIT_MAX_PRICE then return end
        local key = NormalizeFruitName(name)
        if key == "" then return end
        local current = candidatesByName[key]
        if not current or price < current.Price then
            candidatesByName[key] = { Name = name, Price = price }
        end
    end

    -- First choice: authoritative stored-inventory rows, if the endpoint
    -- returns a table on this game server.
    if storedOk and type(stored) == "table" then
        for _, item in pairs(stored) do
            if type(item) == "table" then
                local name = item.Name or item.name or item.FruitName
                local price = tonumber(item.Price or item.price)
                if type(name) == "string" and name ~= "" then
                    local normalized = NormalizeFruitName(name)
                    price = price or RAID_FRUIT_FALLBACK_PRICES[normalized]
                    AddCandidate(name, price)
                end
            end
        end
    end

    -- Fallback: GetFruits is a public catalogue, NOT proof of ownership.
    -- We never assume the player owns these rows; LoadFruit is tested one by
    -- one and only a newly-created fruit Tool counts as success.
    local catalogue
    for _, args in ipairs({ { "GetFruits", false }, { "GetFruits" } }) do
        local ok, result = pcall(function()
            return commF:InvokeServer(unpack(args))
        end)
        if ok and type(result) == "table" and next(result) ~= nil then
            catalogue = result
            break
        end
    end

    if type(catalogue) == "table" then
        for _, item in pairs(catalogue) do
            if type(item) == "table" and type(item.Name) == "string" then
                local price = tonumber(item.Price)
                if price then
                    priceByName[NormalizeFruitName(item.Name)] = price
                    AddCandidate(item.Name, price)
                end
            end
        end
    end

    -- Keep a small price catalogue as a last resort if GetFruits is also
    -- unavailable. These names are still validated by LoadFruit on the server.
    local fallbackDisplayNames = {
        rocket = "Rocket", spin = "Spin", blade = "Blade", spring = "Spring",
        bomb = "Bomb", smoke = "Smoke", spike = "Spike", flame = "Flame",
        ice = "Ice", sand = "Sand", dark = "Dark", eagle = "Eagle",
        diamond = "Diamond", light = "Light", rubber = "Rubber",
        ghost = "Ghost", magma = "Magma",
    }
    for key, price in pairs(RAID_FRUIT_FALLBACK_PRICES) do
        AddCandidate(fallbackDisplayNames[key] or key, price)
    end

    local candidates = {}
    for _, candidate in pairs(candidatesByName) do
        candidates[#candidates + 1] = candidate
    end
    table.sort(candidates, function(a, b)
        if a.Price == b.Price then return a.Name < b.Name end
        return a.Price < b.Price
    end)

    if #candidates == 0 then
        local why = (not storedOk and ("getInventoryFruits error: " .. tostring(stored)))
            or (storedOk and type(stored) ~= "table" and ("getInventoryFruits returned " .. typeof(stored)))
            or "no fruit candidates available"
        WindUI:Notify({ Title = "Raid Chip", Content = why .. ". GetFruits catalogue was empty too.", Duration = 7 })
        return false
    end

    local tried = 0
    for _, candidate in ipairs(candidates) do
        tried += 1
        local beforeTools = SnapshotPhysicalFruitTools()
        local okLoad, response = pcall(function()
            return commF:InvokeServer("LoadFruit", candidate.Name)
        end)

        if not okLoad then
            -- A transport error should not cause another request to be sent
            -- immediately; wait briefly, then try the next catalogue name.
            task.wait(0.25)
        else
            -- LoadFruit may return nil on some versions, so tool creation is
            -- the decisive signal. Existing equipped/backpack tools are ignored.
            local waitUntil = os.clock() + ((response == true) and 5 or 1.1)
            repeat
                local newTool = FindNewPhysicalFruitTool(candidate.Name, beforeTools)
                if newTool then
                    WindUI:Notify({
                        Title = "Raid Chip",
                        Content = "Unstored " .. candidate.Name .. " (" .. tostring(candidate.Price) .. ").",
                        Duration = 4
                    })
                    return true, newTool
                end
                task.wait(0.15)
            until os.clock() >= waitUntil

            -- If the server explicitly accepted the request but no new Tool
            -- appeared, stop rather than risk loading a second fruit blindly.
            if response == true then
                WindUI:Notify({
                    Title = "Raid Unstore Diagnostic",
                    Content = "LoadFruit accepted " .. candidate.Name .. ", but no new fruit Tool appeared. No other fruit was requested.",
                    Duration = 7
                })
                return false
            end
            task.wait(0.12)
        end
    end

    local sourceNote = (storedOk and type(stored) == "table")
        and ("stored inventory had " .. tostring(#candidates) .. " candidates")
        or "getInventoryFruits returned nil; tested the fruit catalogue"
    WindUI:Notify({
        Title = "Raid Unstore Diagnostic",
        Content = "No LoadFruit candidate succeeded. " .. sourceNote .. ". Tried " .. tostring(tried) .. " names, from cheapest upward.",
        Duration = 8
    })
    return false
end

-- Chip purchase/unstore must wait until the current raid ends.
local raidChipRequestBusy = false
-- Short grace period after pressing the summon button, before the raid timer/islands replicate.
local raidChipHoldUntil = 0
local function EnsureRaidChip(allowUnstore)
    if HasRaidChip() then return true end
    if Runtime.RaidLaunchPending == true or Runtime.RaidSessionSeen == true
        or (IsRaidCurrentlyActive and IsRaidCurrentlyActive())
        or os.clock() < raidChipHoldUntil then
        return false
    end
    if raidChipRequestBusy then return false end

    local commF = GetCommF()
    if not commF then return false end

    if allowUnstore == nil then allowUnstore = (_G.RaidAutoUnstoreBelow1m == true) end
    local paymentFruit
    if allowUnstore then
        -- Always select from the STORED inventory. Never reuse a physical fruit
        -- already held/equipped or sitting in the Backpack.
        local loaded, loadedTool = false, nil
        local okLoad = pcall(function()
            loaded, loadedTool = LoadCheapestRaidFruit()
        end)
        if not okLoad or not loaded or not loadedTool then return false end
        paymentFruit = loadedTool
        -- Only the fresh tool produced by LoadFruit may be equipped for payment.
        if not EquipRaidPaymentFruit(paymentFruit) then return false end
    end

    raidChipRequestBusy = true
    local invokeOk, response = pcall(function()
        return commF:InvokeServer("RaidsNpc", "Select", _G.RaidChip)
    end)
    local deadline = os.clock() + 3
    repeat
        if HasRaidChip() then
            raidChipRequestBusy = false
            return true
        end
        task.wait(0.15)
    until os.clock() >= deadline
    raidChipRequestBusy = false

    if allowUnstore then
        -- Never retry through the Beli path. If the fruit remains, keep it and
        -- wait for the user/game interaction; if it was consumed, the next
        -- scheduled pass may unstore exactly one next-cheapest fruit.
        if paymentFruit and paymentFruit.Parent then
            WindUI:Notify({
                Title = "Raid Chip",
                Content = "Fruit trade was not accepted; no Beli fallback was used.",
                Duration = 4
            })
        end
        return false
    end
    return invokeOk and HasRaidChip() or false
end

-- Find the raid activator by its object name instead of relying only on the
-- old fixed CircleIsland path. The Second Sea raid room was moved in Update 29,
-- so that legacy path may no longer exist on current maps.
local function FindRaidActivator(root)
    if not root then return nil, nil end

    -- Prefer the exact current Castle on the Sea / Hot and Cold hierarchy.
    -- Several other map objects can contain generic ClickDetectors, so a broad
    -- first-match scan can otherwise select an unrelated interaction.
    local preferredSummons = {}
    if World3 then
        local castle = root:FindFirstChild("Boat Castle", true)
            or root:FindFirstChild("Castle on the Sea", true)
        if castle then
            local summon = castle:FindFirstChild("RaidSummon2", true)
                or castle:FindFirstChild("RaidSummon", true)
            if summon then preferredSummons[#preferredSummons + 1] = summon end
        end
    elseif World2 then
        for _, areaName in ipairs({"Hot and Cold", "HotAndCold", "Laboratory", "CircleIsland"}) do
            local area = root:FindFirstChild(areaName, true)
            local summon = area and (area:FindFirstChild("RaidSummon2", true)
                or area:FindFirstChild("RaidSummon", true))
            if summon then preferredSummons[#preferredSummons + 1] = summon end
        end
    end

    local function getInteraction(summon)
        if not summon then return nil, nil end
        local button = summon:FindFirstChild("Button", true) or summon
        local main = button:FindFirstChild("Main", true) or button
        local detector = main:FindFirstChildWhichIsA("ClickDetector", true)
            or summon:FindFirstChildWhichIsA("ClickDetector", true)
        local prompt = main:FindFirstChildWhichIsA("ProximityPrompt", true)
            or summon:FindFirstChildWhichIsA("ProximityPrompt", true)
        return detector, prompt
    end

    for _, summon in ipairs(preferredSummons) do
        local detector, prompt = getInteraction(summon)
        if detector or prompt then return detector, prompt end
    end

    local candidates = {}
    if root.Name == "RaidSummon2" or root.Name == "RaidSummon" or root.Name == "RaidSummonButton" then
        candidates[#candidates + 1] = root
    end
    for _, obj in ipairs(root:GetDescendants()) do
        if obj.Name == "RaidSummon2" or obj.Name == "RaidSummon" or obj.Name == "RaidSummonButton" then
            candidates[#candidates + 1] = obj
        end
    end
    table.sort(candidates, function(a, b)
        local function rank(obj)
            if obj.Name == "RaidSummon2" then return 1 end
            if obj.Name == "RaidSummon" then return 2 end
            return 3
        end
        return rank(a) < rank(b)
    end)
    for _, summon in ipairs(candidates) do
        local detector, prompt = getInteraction(summon)
        if detector or prompt then return detector, prompt end
    end
    return nil, nil
end

local function FindThirdSeaRaidPlatform(map, detector)
    local castle = map and (map:FindFirstChild("Boat Castle", true)
        or map:FindFirstChild("Castle on the Sea", true))
    if not castle then return nil end

    local character = LocalPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then return nil end

    local buttonPart = detector and detector.Parent
        and detector.Parent:FindFirstChildWhichIsA("BasePart", true)
    local buttonPosition = buttonPart and buttonPart.Position or root.Position
    local best, bestDistance = nil, math.huge

    for _, part in ipairs(castle:GetDescendants()) do
        if part:IsA("BasePart") and part.Transparency < 0.95
            and part.Size.Y <= 8 and (part.Size.X * part.Size.Z) >= 64 then
            local color = part.Color
            local yellow = color.R >= 0.65 and color.G >= 0.55 and color.B <= 0.45
            local namedPlatform = string.find(string.lower(part.Name), "platform", 1, true) ~= nil
            if yellow or namedPlatform then
                local distanceToButton = (part.Position - buttonPosition).Magnitude
                local distanceToPlayer = (part.Position - root.Position).Magnitude
                if distanceToButton <= 160 then
                    local score = distanceToPlayer + distanceToButton * 0.15
                    if score < bestDistance then
                        best, bestDistance = part, score
                    end
                end
            end
        end
    end
    return best
end

local function PositionOnThirdSeaRaidPlatform(map, detector)
    if not World3 then return true end
    local character = LocalPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then return false end

    local platform = FindThirdSeaRaidPlatform(map, detector)
    if not platform then return false end

    local topPosition = platform.Position + Vector3.new(0, platform.Size.Y * 0.5 + 3, 0)
    local localPosition = platform.CFrame:PointToObjectSpace(root.Position)
    local alreadyOnPlatform = math.abs(localPosition.X) <= platform.Size.X * 0.5
        and math.abs(localPosition.Z) <= platform.Size.Z * 0.5
        and math.abs(localPosition.Y - platform.Size.Y * 0.5) <= 8

    if not alreadyOnPlatform then
        root.CFrame = CFrame.new(topPosition, topPosition + root.CFrame.LookVector)
        task.wait(0.45)
    end

    -- Confirm the character actually replicated onto the pad before activating
    -- the server-side raid button. A successful local teleport alone is not enough.
    local verifyLocal = platform.CFrame:PointToObjectSpace(root.Position)
    return math.abs(verifyLocal.X) <= platform.Size.X * 0.5
        and math.abs(verifyLocal.Z) <= platform.Size.Z * 0.5
        and math.abs(verifyLocal.Y - platform.Size.Y * 0.5) <= 10
end

local function TriggerRaid()
    local map = Workspace:FindFirstChild("Map")
    if not map then
        local ok, loadedMap = pcall(function()
            return Workspace:WaitForChild("Map", 4)
        end)
        if ok then map = loadedMap end
    end
    if not map then return "nobutton" end

    -- Try likely sea-specific containers first, then scan the whole Map. This
    -- handles the relocated Hot and Cold raid room as well as Castle on the Sea.
    local preferredNames = {}
    if World3 then
        preferredNames = { "Boat Castle", "Castle on the Sea" }
    elseif World2 then
        preferredNames = { "Hot and Cold", "HotAndCold", "Laboratory", "Raid Room", "RaidRoom", "CircleIsland" }
    else
        preferredNames = { "Boat Castle", "Castle on the Sea", "Hot and Cold", "HotAndCold", "Laboratory", "Raid Room", "RaidRoom", "CircleIsland" }
    end

    local roots, seen = {}, {}
    for _, name in ipairs(preferredNames) do
        local area = map:FindFirstChild(name, true)
        if area and not seen[area] then
            seen[area] = true
            roots[#roots + 1] = area
        end
    end
    if not seen[map] then
        roots[#roots + 1] = map
    end

    local detector, prompt
    for _, root in ipairs(roots) do
        detector, prompt = FindRaidActivator(root)
        if detector or prompt then break end
    end

    if not detector and not prompt then
        -- Some map versions parent the interaction outside Workspace.Map.
        detector, prompt = FindRaidActivator(Workspace)
    end

    if World3 and not PositionOnThirdSeaRaidPlatform(map, detector) then
        return "platformmissing"
    end

    -- The raid chip must be unequipped before pressing the summon button.
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        pcall(function() humanoid:UnequipTools() end)
        task.wait(0.2)
    end

    -- Verify the chip is in the Backpack, not still equipped. The game rejects
    -- the start interaction if the host is holding the microchip.
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    local chipInBackpack = false
    if backpack then
        for _, item in ipairs(backpack:GetChildren()) do
            if IsRaidChip(item) then chipInBackpack = true break end
        end
    end
    if not chipInBackpack then return "chipequipped" end

    if detector and type(fireclickdetector) == "function" then
        -- Capture the platform position BEFORE the click, in case the server
        -- teleports the character immediately while the interaction returns.
        local launchCharacter = LocalPlayer.Character
        local launchRoot = launchCharacter and launchCharacter:FindFirstChild("HumanoidRootPart")
        local launchOrigin = launchRoot and launchRoot.Position or nil
        -- Try the normal ClickDetector interaction first, then the explicit
        -- zero-distance executor form as a compatibility fallback.
        local ok = pcall(fireclickdetector, detector)
        if not ok then
            ok = pcall(fireclickdetector, detector, 0)
        end
        if ok then
            Runtime.RaidLaunchOrigin = launchOrigin
            Runtime.RaidLaunchRequestedAt = os.clock()
            Runtime.RaidLaunchPending = true
            return true
        end
    end

    if prompt and type(fireproximityprompt) == "function" then
        local launchCharacter = LocalPlayer.Character
        local launchRoot = launchCharacter and launchCharacter:FindFirstChild("HumanoidRootPart")
        local launchOrigin = launchRoot and launchRoot.Position or nil
        local ok = pcall(fireproximityprompt, prompt)
        if ok then
            Runtime.RaidLaunchOrigin = launchOrigin
            Runtime.RaidLaunchRequestedAt = os.clock()
            Runtime.RaidLaunchPending = true
            return true
        end
    end

    if World1 and not World2 and not World3 then
        return "wrongsea"
    end
    if (detector and type(fireclickdetector) ~= "function")
        or (prompt and type(fireproximityprompt) ~= "function") then
        return "noexecutor"
    end
    return "nobutton"
end

-- Auto-launch: while Auto Complete Raid is enabled, start a new raid whenever
-- no raid is running and a Special Microchip is available. The separate
-- Auto Buy Chip / Auto Unstore loop remains responsible for obtaining chips.
local autoRaidLaunchThread = nil

IsRaidCurrentlyActive = function()
    local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
    local mainGui = playerGui and playerGui:FindFirstChild("Main")
    -- Some UI versions nest Timer one level deeper; search descendants.
    local timer = mainGui and mainGui:FindFirstChild("Timer", true)
    local timerVisible = timer and timer:IsA("GuiObject") and timer.Visible == true
    local character = LocalPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local now = os.clock()

    -- A visible raid timer is the strongest signal. If the hub launched the
    -- raid, remember the Castle pad so we can detect the return even if the
    -- timer briefly disappears during a wave transition.
    if timerVisible then
        if Runtime.RaidLaunchPending == true and Runtime.RaidLaunchOrigin then
            Runtime.RaidSessionOrigin = Runtime.RaidLaunchOrigin
            Runtime.RaidLaunchPending = false
            Runtime.RaidLaunchOrigin = nil
            Runtime.RaidLaunchRequestedAt = nil
        end
        Runtime.RaidSessionSeen = true
        Runtime.RaidLastActiveAt = now
        return true
    end

    -- Confirm entry from the actual server teleport, without requiring island
    -- markers to replicate first. This also protects the chip/fruit purchase loop.
    if Runtime.RaidLaunchPending == true and Runtime.RaidLaunchOrigin and root then
        local launchDistance = (root.Position - Runtime.RaidLaunchOrigin).Magnitude
        local launchAge = Runtime.RaidLaunchRequestedAt
            and (now - Runtime.RaidLaunchRequestedAt) or 0
        if launchDistance >= 80 and (launchAge == 0 or launchAge <= 90) then
            Runtime.RaidSessionOrigin = Runtime.RaidLaunchOrigin
            Runtime.RaidSessionSeen = true
            Runtime.RaidLastActiveAt = now
            Runtime.RaidLaunchPending = false
            Runtime.RaidLaunchOrigin = nil
            Runtime.RaidLaunchRequestedAt = nil
            return true
        end
    end

    -- Once the server has moved us away from the Castle summon point, keep the
    -- session active until the server returns us near that same point.
    if Runtime.RaidSessionSeen == true and Runtime.RaidSessionOrigin and root then
        local distanceFromSummonPad = (root.Position - Runtime.RaidSessionOrigin).Magnitude
        if distanceFromSummonPad > 75 then
            Runtime.RaidLastActiveAt = now
            return true
        end

        -- Returned to the summon point with no visible timer: the raid ended.
        Runtime.RaidSessionSeen = false
        Runtime.RaidLastActiveAt = nil
        Runtime.RaidSessionOrigin = nil
        Runtime.RaidLaunchPending = false
        Runtime.RaidLaunchOrigin = nil
        Runtime.RaidLaunchRequestedAt = nil
        return false
    end

    -- During wave transitions, use all loaded island markers. The marker may
    -- stream out briefly, so retain the last confirmation for a short grace.
    local worldOrigin = Workspace:FindFirstChild("_WorldOrigin")
    local locations = worldOrigin and worldOrigin:FindFirstChild("Locations")
    local nearestDistance = math.huge
    if locations and root then
        for index = 1, 5 do
            local island = locations:FindFirstChild("Island " .. tostring(index))
            if island then
                local ok, islandCFrame = pcall(function()
                    if island:IsA("BasePart") then return island.CFrame end
                    if island:IsA("Model") then return island:GetPivot() end
                    local part = island:FindFirstChildWhichIsA("BasePart", true)
                    return part and part.CFrame or nil
                end)
                if ok and islandCFrame then
                    local distance = (root.Position - islandCFrame.Position).Magnitude
                    if distance < nearestDistance then
                        nearestDistance = distance
                    end
                end
            end
        end
    end

    if nearestDistance <= 1800 then
        -- While waiting for a summon teleport, stale island markers are not
        -- proof that this character has entered the raid. The launch branch
        -- above must first confirm real displacement (or the visible timer).
        if Runtime.RaidLaunchPending ~= true then
            Runtime.RaidSessionSeen = true
            Runtime.RaidLastActiveAt = now
            return true
        end
    end

    -- Some raid versions expose a dedicated RaidEnemies folder even when
    -- Locations has not replicated yet. Trust nearby living NPCs in that folder.
    local raidContainers = {}
    local workspaceRaidEnemies = Workspace:FindFirstChild("RaidEnemies")
    local originRaidEnemies = worldOrigin and worldOrigin:FindFirstChild("RaidEnemies")
    if workspaceRaidEnemies then table.insert(raidContainers, workspaceRaidEnemies) end
    if originRaidEnemies and originRaidEnemies ~= workspaceRaidEnemies then
        table.insert(raidContainers, originRaidEnemies)
    end
    local hasNearbyRaidNPC = false
    if root then
        for _, container in ipairs(raidContainers) do
            for _, model in ipairs(container:GetChildren()) do
                if model:IsA("Model") then
                    local enemyHumanoid = model:FindFirstChildOfClass("Humanoid")
                    local enemyRoot = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
                    if enemyHumanoid and enemyHumanoid.Health > 0
                        and enemyRoot and enemyRoot:IsA("BasePart")
                        and (enemyRoot.Position - root.Position).Magnitude <= 1800 then
                        hasNearbyRaidNPC = true
                        break
                    end
                end
            end
            if hasNearbyRaidNPC then break end
        end
    end
    if hasNearbyRaidNPC and Runtime.RaidLaunchPending ~= true then
        Runtime.RaidSessionSeen = true
        Runtime.RaidLastActiveAt = now
        return true
    end

    if Runtime.RaidSessionSeen == true and Runtime.RaidLastActiveAt
        and now - Runtime.RaidLastActiveAt <= 3 then
        return true
    end

    Runtime.RaidSessionSeen = false
    Runtime.RaidLastActiveAt = nil
    Runtime.RaidSessionOrigin = nil
    return false
end

local function StartAutoRaidLaunchLoop()
    if autoRaidLaunchThread then
        local ok, status = pcall(coroutine.status, autoRaidLaunchThread)
        if ok and status ~= "dead" then return end
    end

    autoRaidLaunchThread = SpawnTracked(function()
        local nextAttemptAt = 0
        local warnedNoChipOption = false
        local pendingConfirmationUntil = 0

        while RuntimeAlive() and _G.RaidAutoComplete do
            if IsRaidCurrentlyActive() then
                -- A raid is underway. Do not click the summon button or prepare another chip.
                raidChipHoldUntil = 0
                pendingConfirmationUntil = 0
                nextAttemptAt = 0
                warnedNoChipOption = false
                task.wait(1)
            elseif pendingConfirmationUntil > 0 and os.clock() >= pendingConfirmationUntil then
                pendingConfirmationUntil = 0
                raidChipHoldUntil = 0
                Runtime.RaidLaunchPending = false
                Runtime.RaidLaunchOrigin = nil
                Runtime.RaidLaunchRequestedAt = nil
                Runtime.RaidSessionOrigin = nil
                Runtime.RaidSessionSeen = false
                Runtime.RaidLastActiveAt = nil
                nextAttemptAt = os.clock() + 2
                RaidNotifyLimited("raid-launch-not-confirmed",
                    "Raid not confirmed after 30 seconds. No second fruit is used until this confirmation window expires.", 6)
                task.wait(0.5)
            elseif Runtime.RaidLaunchPending == true then
                -- The chip may still be visible in Backpack while the server is
                -- processing the summon. Never click a second time during this phase.
                task.wait(0.5)
            elseif HasRaidChip() then
                warnedNoChipOption = false
                if os.clock() >= nextAttemptAt then
                    -- Cooldown prevents repeated clicks while the raid instance
                    -- and timer are still loading after the summon interaction.
                    nextAttemptAt = os.clock() + 12
                    local result = TriggerRaid()
                    if result == true then
                        raidChipHoldUntil = os.clock() + 35
                        pendingConfirmationUntil = os.clock() + 30
                        WindUI:Notify({
                            Title = "Raid",
                            Content = "Summon button pressed. Verifying that the raid actually starts...",
                            Duration = 4
                        })
                    elseif result == "nobutton" then
                        WindUI:Notify({
                            Title = "Raid",
                            Content = "Button introuvable. Sea 2: ouvre le Laboratory de Hot and Cold avec Red-Blue-Green-Blue (mains vides), puis entre dans la salle de raid. Sea 3: va au Castle on the Sea. Le bouton n’est détectable que lorsque la salle est chargée.",
                            Duration = 7
                        })
                    elseif result == "platformmissing" then
                        WindUI:Notify({
                            Title = "Raid",
                            Content = "Could not identify the yellow raid platform at Castle on the Sea. Stand on one of the yellow platforms and retry.",
                            Duration = 7
                        })
                    elseif result == "chipequipped" then
                        WindUI:Notify({
                            Title = "Raid",
                            Content = "The raid chip is still equipped. It must be in your Backpack before the start button can be activated.",
                            Duration = 6
                        })
                    elseif result == "wrongsea" then
                        WindUI:Notify({
                            Title = "Raid",
                            Content = "Raids can only be started in Sea 2 or Sea 3.",
                            Duration = 6
                        })
                    elseif result == "noexecutor" then
                        WindUI:Notify({
                            Title = "Raid",
                            Content = "Your executor does not expose a ClickDetector/ProximityPrompt trigger.",
                            Duration = 6
                        })
                    else
                        WindUI:Notify({
                            Title = "Raid",
                            Content = "Could not activate the raid summon button. Retrying shortly.",
                            Duration = 5
                        })
                    end
                end
                task.wait(0.5)
            else
                -- Do not purchase or unstore here: the existing Auto Buy Chip
                -- worker owns that process and preserves the working Fix 4 logic.
                if not (_G.RaidAutoBuyChip == true or _G.RaidAutoUnstoreBelow1m == true)
                    and not warnedNoChipOption then
                    WindUI:Notify({
                        Title = "Raid",
                        Content = "Waiting for a Special Microchip. Enable Auto Buy Chip or obtain one first.",
                        Duration = 6
                    })
                    warnedNoChipOption = true
                end
                task.wait(1)
            end
        end

        autoRaidLaunchThread = nil
    end)
end

local function GetRaidIslandCFrame(island)
    if not island then return nil end
    if island:IsA("BasePart") then return island.CFrame end
    if island:IsA("Model") then
        local ok, cf = pcall(function() return island:GetPivot() end)
        if ok then return cf end
    end
    local part = island:FindFirstChildWhichIsA("BasePart", true)
    return part and part.CFrame or nil
end

-- Auto Raid movement: uses the original Nidal_Hub_Raid_AutoFlight BodyPosition/BodyGyro technique,
-- wait for the attack loop to defeat it, then acquire the next NPC on the current island.
local raidFarmThread = nil
local raidFlightRoot = nil
local raidFlightAttachment = nil
local raidFlightPosition = nil
local raidFlightOrientation = nil
local raidNoticeAt = {}

-- Shared character noclip manager. Raid and the manual Noclip toggle must
-- not independently restore CanCollide, otherwise one can undo the other.
local CharacterNoclipManager = {
    owners = {},
    saved = setmetatable({}, { __mode = "k" }),
    character = nil,
    descendantConn = nil,
    characterConn = nil,
    simulationConn = nil,
}

local function CharacterNoclipIsActive()
    return next(CharacterNoclipManager.owners) ~= nil
end

local function CharacterNoclipApply(part)
    if not (part and part:IsA("BasePart")) then return end
    if CharacterNoclipManager.saved[part] == nil then
        CharacterNoclipManager.saved[part] = part.CanCollide
    end
    if part.CanCollide then
        pcall(function() part.CanCollide = false end)
    end
end

local function CharacterNoclipRestore()
    for part, previous in pairs(CharacterNoclipManager.saved) do
        pcall(function()
            if part.Parent then part.CanCollide = previous end
        end)
    end
    CharacterNoclipManager.saved = setmetatable({}, { __mode = "k" })
end

local function CharacterNoclipBind(char)
    if CharacterNoclipManager.descendantConn then
        CharacterNoclipManager.descendantConn:Disconnect()
        CharacterNoclipManager.descendantConn = nil
    end

    -- Restore the previous avatar before binding a respawned character.
    CharacterNoclipRestore()
    CharacterNoclipManager.character = char
    if not char then return end

    for _, descendant in ipairs(char:GetDescendants()) do
        CharacterNoclipApply(descendant)
    end
    CharacterNoclipManager.descendantConn = ConnectTracked(char.DescendantAdded, CharacterNoclipApply)
end

local function CharacterNoclipEnforce()
    if not CharacterNoclipIsActive() then return end
    local char = LocalPlayer.Character
    if char ~= CharacterNoclipManager.character then
        CharacterNoclipBind(char)
    end
    if not char then return end

    -- Re-apply immediately before every physics step. PreSimulation is the
    -- current Roblox event for physics-affecting changes; Stepped is fallback.
    for part in pairs(CharacterNoclipManager.saved) do
        if part.Parent and part.CanCollide then
            pcall(function() part.CanCollide = false end)
        end
    end
end

local function CharacterNoclipStartMonitor()
    if CharacterNoclipManager.simulationConn then return end
    CharacterNoclipBind(LocalPlayer.Character)
    local ok, connection = pcall(function()
        if RunService.PreSimulation then
            return ConnectTracked(RunService.PreSimulation, CharacterNoclipEnforce)
        end
        return ConnectTracked(RunService.Stepped, CharacterNoclipEnforce)
    end)
    if ok then
        CharacterNoclipManager.simulationConn = connection
    else
        warn("[Nidal Hub] Could not start character noclip monitor: " .. tostring(connection))
    end

    CharacterNoclipManager.characterConn = ConnectTracked(LocalPlayer.CharacterAdded, function(char)
        if CharacterNoclipIsActive() then
            CharacterNoclipBind(char)
        end
    end)
end

local function CharacterNoclipStopMonitor()
    if CharacterNoclipManager.simulationConn then
        CharacterNoclipManager.simulationConn:Disconnect()
        CharacterNoclipManager.simulationConn = nil
    end
    if CharacterNoclipManager.characterConn then
        CharacterNoclipManager.characterConn:Disconnect()
        CharacterNoclipManager.characterConn = nil
    end
    if CharacterNoclipManager.descendantConn then
        CharacterNoclipManager.descendantConn:Disconnect()
        CharacterNoclipManager.descendantConn = nil
    end
    CharacterNoclipRestore()
    CharacterNoclipManager.character = nil
end

local function CharacterNoclipAcquire(owner)
    CharacterNoclipManager.owners[owner] = true
    CharacterNoclipStartMonitor()
    CharacterNoclipEnforce()
end

local function CharacterNoclipRelease(owner)
    CharacterNoclipManager.owners[owner] = nil
    if not CharacterNoclipIsActive() then
        CharacterNoclipStopMonitor()
    end
end

local RaidNoclip = { enabled = false }

local function StartRaidNoclip()
    if RaidNoclip.enabled then return end
    RaidNoclip.enabled = true
    CharacterNoclipAcquire("Raid")
end

local function StopRaidNoclip()
    if not RaidNoclip.enabled then return end
    RaidNoclip.enabled = false
    CharacterNoclipRelease("Raid")
end

local function UpdateRaidNoclip()
    if _G.RaidAutoComplete == true or _G.RaidInstantKill45 == true then
        StartRaidNoclip()
    else
        StopRaidNoclip()
    end
end

local BoneNoclipEnabled = false
local function UpdateBoneNoclip()
    local wanted = _G.AutoBone == true
    if wanted and not BoneNoclipEnabled then
        BoneNoclipEnabled = true
        CharacterNoclipAcquire("BoneFarm")
    elseif not wanted and BoneNoclipEnabled then
        BoneNoclipEnabled = false
        CharacterNoclipRelease("BoneFarm")
    end
end

local function RaidNotifyLimited(key, message, interval)
    interval = interval or 8
    local now = os.clock()
    if raidNoticeAt[key] and now - raidNoticeAt[key] < interval then return end
    raidNoticeAt[key] = now
    pcall(function()
        WindUI:Notify({ Title = "Nidal Hub | Raid", Content = message, Duration = 5 })
    end)
end

local raidFlightHumanoid = nil
local raidFlightOriginalAutoRotate = nil
local raidFlightTargetModel = nil
local raidFlightAnchor = nil

local function ClearRaidFlight()
    if Runtime.ClearRaidTween then pcall(Runtime.ClearRaidTween) end
    if raidFlightPosition then pcall(function() raidFlightPosition:Destroy() end) end
    if raidFlightOrientation then pcall(function() raidFlightOrientation:Destroy() end) end
    if raidFlightAttachment then pcall(function() raidFlightAttachment:Destroy() end) end
    if raidFlightHumanoid and raidFlightHumanoid.Parent and raidFlightOriginalAutoRotate ~= nil then
        pcall(function() raidFlightHumanoid.AutoRotate = raidFlightOriginalAutoRotate end)
    end
    raidFlightPosition, raidFlightOrientation, raidFlightAttachment, raidFlightRoot = nil, nil, nil, nil
    raidFlightHumanoid, raidFlightOriginalAutoRotate = nil, nil
    raidFlightTargetModel, raidFlightAnchor = nil, nil
end

-- Use modern mover constraints instead of the deprecated BodyPosition/BodyGyro pair.
local function EnsureRaidFlight(root)
    if not root or not root.Parent then return nil, nil end
    if raidFlightRoot == root
        and raidFlightAttachment and raidFlightAttachment.Parent
        and raidFlightPosition and raidFlightPosition.Parent
        and raidFlightOrientation and raidFlightOrientation.Parent then
        return raidFlightPosition, raidFlightOrientation
    end

    ClearRaidFlight()
    local ok, attachment, position, orientation = pcall(function()
        local att = Instance.new("Attachment")
        att.Name = "NidalRaidFlightAttachment"
        att.Parent = root

        local alignPosition = Instance.new("AlignPosition")
        alignPosition.Name = "NidalRaidAlignPosition"
        alignPosition.Mode = Enum.PositionAlignmentMode.OneAttachment
        alignPosition.Attachment0 = att
        alignPosition.Position = root.Position
        alignPosition.MaxForce = 1000000000
        -- Apply lift at the assembly center so weapon animations do not add
        -- off-center torque to the character's root.
        alignPosition.ApplyAtCenterOfMass = true
        -- Keep rigidity off: MaxVelocity and Responsiveness then control
        -- smooth travel instead of letting the solver snap to each new target.
        alignPosition.MaxVelocity = 115
        alignPosition.Responsiveness = 42
        alignPosition.RigidityEnabled = false
        alignPosition.Parent = root

        local alignOrientation = Instance.new("AlignOrientation")
        alignOrientation.Name = "NidalRaidAlignOrientation"
        alignOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
        alignOrientation.Attachment0 = att
        alignOrientation.CFrame = root.CFrame
        alignOrientation.MaxTorque = 1000000000
        alignOrientation.MaxAngularVelocity = 28
        alignOrientation.Responsiveness = 32
        -- Use bounded angular speed so heading changes remain smooth.
        alignOrientation.RigidityEnabled = false
        alignOrientation.Parent = root
        return att, alignPosition, alignOrientation
    end)
    if not ok then
        RaidNotifyLimited("flight-constraint-error", "Impossible de créer les contraintes de vol : " .. tostring(attachment), 10)
        return nil, nil
    end

    raidFlightRoot = root
    raidFlightAttachment = attachment
    raidFlightPosition = position
    raidFlightOrientation = orientation
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        raidFlightHumanoid = humanoid
        raidFlightOriginalAutoRotate = humanoid.AutoRotate
        humanoid.AutoRotate = false
    end
    return position, orientation
end

-- Hold a stable overhead point for each target while smoothly following meaningful movement.
-- Face the target on the horizontal plane so the character never pitches downward.
local function SetRaidFlightTarget(root, targetModel, targetRoot, height, fallbackPosition)
    local positionMover, orientationMover = EnsureRaidFlight(root)
    if not (positionMover and orientationMover) then return nil, nil end

    -- Combat approaches should be controlled and steady; island transfers can
    -- use a higher but still capped cruise speed. Rigidity must remain false
    -- for these MaxVelocity/Responsiveness limits to take effect.
    positionMover.RigidityEnabled = false
    if targetRoot and targetRoot.Parent then
        -- Faster combat approach without enabling rigid solver snapping.
        positionMover.MaxVelocity = 115
        positionMover.Responsiveness = 42
    else
        -- Higher cruise cap for travelling between raid islands.
        positionMover.MaxVelocity = 170
        positionMover.Responsiveness = 46
    end
    orientationMover.RigidityEnabled = false
    orientationMover.MaxAngularVelocity = 28
    orientationMover.Responsiveness = 32

    if targetRoot and targetRoot.Parent then
        local desiredAnchor = fallbackPosition or (targetRoot.Position + Vector3.new(0, height or 26, 0))
        if raidFlightTargetModel ~= targetModel or not raidFlightAnchor then
            raidFlightTargetModel = targetModel
            raidFlightAnchor = desiredAnchor
        else
            -- Follow small NPC/Bring movements smoothly instead of leaving the
            -- player hovering over an old position or snapping every scan.
            local anchorDelta = desiredAnchor - raidFlightAnchor
            if anchorDelta.Magnitude > 0.75 then
                raidFlightAnchor = raidFlightAnchor:Lerp(desiredAnchor, 0.28)
            end
        end
        positionMover.Position = raidFlightAnchor
        local flatTarget = Vector3.new(targetRoot.Position.X, root.Position.Y, targetRoot.Position.Z)
        if (flatTarget - root.Position).Magnitude > 0.05 then
            orientationMover.CFrame = CFrame.lookAt(root.Position, flatTarget)
        else
            local look = root.CFrame.LookVector
            local flatLook = Vector3.new(look.X, 0, look.Z)
            if flatLook.Magnitude > 0.05 then
                orientationMover.CFrame = CFrame.lookAt(root.Position, root.Position + flatLook)
            end
        end
        -- Remove pitch/roll momentum but preserve yaw so the character stays
        -- upright without fighting the smooth turn toward the next target.
        local angularVelocity = root.AssemblyAngularVelocity
        root.AssemblyAngularVelocity = Vector3.new(0, angularVelocity.Y, 0)
    else
        local desiredAnchor = fallbackPosition or (root.Position + Vector3.new(0, 8, 0))
        if raidFlightTargetModel ~= targetModel or not raidFlightAnchor then
            raidFlightTargetModel = targetModel
            raidFlightAnchor = desiredAnchor
        else
            local anchorDelta = desiredAnchor - raidFlightAnchor
            if anchorDelta.Magnitude > 0.75 then
                raidFlightAnchor = raidFlightAnchor:Lerp(desiredAnchor, 0.28)
            end
        end
        positionMover.Position = raidFlightAnchor
        local look = root.CFrame.LookVector
        local flatLook = Vector3.new(look.X, 0, look.Z)
        if flatLook.Magnitude > 0.05 then
            orientationMover.CFrame = CFrame.lookAt(root.Position, root.Position + flatLook)
        end
    end
    return positionMover, orientationMover
end


-- Tween-based flight adapted from the public RaidPos/topos pattern.
-- A single cancellable tween is maintained; it is refreshed only when the target moves.
do
    local TweenService = game:GetService("TweenService")
    local activeTween = nil
    local activeRoot = nil
    local activeHumanoid = nil
    local originalAutoRotate = nil
    local activeDestination = nil

    local function ClearTweenFlight()
        if activeTween then
            pcall(function() activeTween:Cancel() end)
        end
        if activeRoot and activeRoot.Parent then
            pcall(function()
                activeRoot.AssemblyLinearVelocity = Vector3.zero
                activeRoot.AssemblyAngularVelocity = Vector3.zero
            end)
        end
        if activeHumanoid and activeHumanoid.Parent and originalAutoRotate ~= nil then
            pcall(function() activeHumanoid.AutoRotate = originalAutoRotate end)
        end
        activeTween = nil
        activeRoot = nil
        activeHumanoid = nil
        originalAutoRotate = nil
        activeDestination = nil
    end

    Runtime.ClearRaidTween = ClearTweenFlight

    Runtime.SetRaidTweenPosition = function(root, targetPosition, lookAtPosition)
        if not (root and root.Parent) or typeof(targetPosition) ~= "Vector3" then
            return false
        end

        if activeRoot ~= root then
            ClearTweenFlight()
            -- Remove any leftover Align movers from an earlier execution.
            ClearRaidFlight()
            activeRoot = root
            local character = LocalPlayer.Character
            activeHumanoid = character and character:FindFirstChildOfClass("Humanoid")
            if activeHumanoid then
                originalAutoRotate = activeHumanoid.AutoRotate
                activeHumanoid.AutoRotate = false
            end
        end

        local flatLook
        if typeof(lookAtPosition) == "Vector3" then
            flatLook = Vector3.new(
                lookAtPosition.X - targetPosition.X,
                0,
                lookAtPosition.Z - targetPosition.Z
            )
        end
        if not flatLook or flatLook.Magnitude < 0.05 then
            local look = root.CFrame.LookVector
            flatLook = Vector3.new(look.X, 0, look.Z)
        end

        local goalCFrame = targetPosition
        if flatLook.Magnitude >= 0.05 then
            goalCFrame = CFrame.lookAt(targetPosition, targetPosition + flatLook)
        else
            goalCFrame = CFrame.new(targetPosition)
        end

        local distance = (root.Position - targetPosition).Magnitude
        if distance <= 2.5 then
            if activeTween then
                pcall(function() activeTween:Cancel() end)
                activeTween = nil
            end
            activeDestination = targetPosition
            pcall(function()
                root.AssemblyLinearVelocity = Vector3.zero
                root.AssemblyAngularVelocity = Vector3.zero
            end)
            return true
        end

        local destinationChanged = not activeDestination
            or (targetPosition - activeDestination).Magnitude >= 6
        local tweenPlaying = activeTween
            and activeTween.PlaybackState == Enum.PlaybackState.Playing
        if tweenPlaying and not destinationChanged then
            return true
        end

        if activeTween then
            pcall(function() activeTween:Cancel() end)
            activeTween = nil
        end

        -- Linear travel speeds based on the distance tiers used by public topos systems.
        local speed = 300
        if distance < 25 then
            speed = 180
        elseif distance < 50 then
            speed = 220
        elseif distance < 150 then
            speed = 260
        elseif distance < 500 then
            speed = 300
        elseif distance < 1000 then
            speed = 275
        else
            speed = 250
        end
        local duration = math.max(distance / speed, 0.12)

        local ok, tween = pcall(function()
            return TweenService:Create(
                root,
                TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
                { CFrame = goalCFrame }
            )
        end)
        if not ok or not tween then
            RaidNotifyLimited("raid-tween-error",
                "Impossible de créer le déplacement aérien Tween : " .. tostring(tween), 8)
            return false
        end

        activeTween = tween
        activeDestination = targetPosition
        tween.Completed:Connect(function()
            if activeTween == tween and activeRoot == root and root.Parent then
                activeTween = nil
                pcall(function()
                    root.AssemblyLinearVelocity = Vector3.zero
                    root.AssemblyAngularVelocity = Vector3.zero
                end)
            end
        end)
        tween:Play()
        return true
    end
end

local function GetRaidIslandByIndex(index)
    local worldOrigin = Workspace:FindFirstChild("_WorldOrigin")
    local locations = worldOrigin and worldOrigin:FindFirstChild("Locations")
    if not locations or not index or index < 1 or index > 5 then return nil end
    return locations:FindFirstChild("Island " .. tostring(index))
end

local function GetRaidIslandIndexAtPosition(position)
    local worldOrigin = Workspace:FindFirstChild("_WorldOrigin")
    local locations = worldOrigin and worldOrigin:FindFirstChild("Locations")
    if not (locations and position) then return nil end

    local bestIndex, bestDistance = nil, math.huge
    for index = 1, 5 do
        local island = locations:FindFirstChild("Island " .. tostring(index))
        local cf = GetRaidIslandCFrame(island)
        if cf then
            local distance = (position - cf.Position).Magnitude
            if distance < bestDistance then
                bestIndex, bestDistance = index, distance
            end
        end
    end
    return bestIndex
end

local function GetNearestRaidEnemy(root, activeIslandIndex)
    if not (root and root.Parent) then return nil end
    local containers, seenContainers = {}, {}
    local function addContainer(container)
        if container and not seenContainers[container] then
            seenContainers[container] = true
            containers[#containers + 1] = container
        end
    end
    addContainer(Workspace:FindFirstChild("Enemies"))
    addContainer(Workspace:FindFirstChild("RaidEnemies"))
    local worldOrigin = Workspace:FindFirstChild("_WorldOrigin")
    if worldOrigin then
        addContainer(worldOrigin:FindFirstChild("Enemies"))
        addContainer(worldOrigin:FindFirstChild("RaidEnemies"))
    end

    local nearest, nearestDistance = nil, math.huge
    local seenModels = {}
    for _, container in ipairs(containers) do
        for _, model in ipairs(container:GetChildren()) do
            if model:IsA("Model") and not seenModels[model] then
                seenModels[model] = true
                local humanoid = model:FindFirstChildOfClass("Humanoid")
                local enemyRoot = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
                if humanoid and humanoid.Health > 0 and enemyRoot and enemyRoot:IsA("BasePart") then
                    -- Only attack NPCs assigned to the newest unlocked raid
                    -- island. Without this check, a surviving/streamed NPC from
                    -- Island 1 can keep the farm anchored there after progress.
                    local enemyIslandIndex = GetRaidIslandIndexAtPosition(enemyRoot.Position)
                    -- If Locations is momentarily absent, enemyIslandIndex is nil;
                    -- allow the normal target scan while the island marker cache is used.
                    local belongsToActiveIsland = activeIslandIndex == nil
                        or enemyIslandIndex == nil
                        or enemyIslandIndex == activeIslandIndex
                    if belongsToActiveIsland then
                        local distance = (enemyRoot.Position - root.Position).Magnitude
                        if distance <= 6000 and distance < nearestDistance then
                            nearestDistance = distance
                            nearest = { Model = model, Humanoid = humanoid, Root = enemyRoot }
                        end
                    end
                end
            end
        end
    end
    return nearest
end

-- Search only the hostile NPCs that belong to Haunted Castle.
local function GetHauntedCastleEnemies()
    local containers = {}
    local enemies = Workspace:FindFirstChild("Enemies")
    if enemies then containers[#containers + 1] = enemies end
    local worldOrigin = Workspace:FindFirstChild("_WorldOrigin")
    local worldEnemies = worldOrigin and worldOrigin:FindFirstChild("Enemies")
    if worldEnemies and worldEnemies ~= enemies then containers[#containers + 1] = worldEnemies end

    local result, seenModels = {}, {}
    for _, container in ipairs(containers) do
        for _, candidate in ipairs(container:GetChildren()) do
            if candidate:IsA("Model") and not seenModels[candidate] and IsHauntedCastleEnemy(candidate) then
                seenModels[candidate] = true
                local hum = candidate:FindFirstChildOfClass("Humanoid")
                local mobRoot = candidate:FindFirstChild("HumanoidRootPart") or candidate.PrimaryPart
                if hum and hum.Health > 0 and mobRoot and mobRoot:IsA("BasePart") then
                    result[#result + 1] = { Model = candidate, Humanoid = hum, Root = mobRoot }
                end
            end
        end
    end
    return result
end

local function GetNearestBoneEnemy(root)
    if not (root and root.Parent) then return nil end
    local nearest, nearestDistance = nil, math.huge
    for _, enemy in ipairs(GetHauntedCastleEnemies()) do
        local distance = (enemy.Root.Position - root.Position).Magnitude
        if distance < nearestDistance then
            nearest, nearestDistance = enemy, distance
        end
    end
    return nearest, nearestDistance
end

-- Shared target so the Bone Bring Mob follows the exact zone Auto Bone is farming,
-- instead of mistaking an older pulled NPC at a previous anchor for the current zone.
local CurrentBoneFarmTarget = nil

local BoneFarmThread = nil

local function StartAutoBoneLoop()
    if BoneFarmThread then
        local ok, status = pcall(coroutine.status, BoneFarmThread)
        if ok and status ~= "dead" then return end
    end
    BoneFarmThread = SpawnTracked(function()
        while RuntimeAlive() and _G.AutoBone do
            if not World3 then
                RaidNotifyLimited("bone-third-sea", "Auto Bone fonctionne uniquement dans la Third Sea, au Château hanté.", 12)
                task.wait(2)
            elseif _G.RaidAutoComplete or _G.RaidInstantKill45 then
                RaidNotifyLimited("bone-raid-conflict", "Désactive Auto Raid avant d'utiliser Auto Bone : les deux déplacements partagent le même personnage.", 12)
                task.wait(1)
            else
                local char = LocalPlayer.Character
                local root = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if not (root and hum and hum.Health > 0) then
                    CurrentBoneFarmTarget = nil
                    task.wait(0.5)
                else
                    if type(SetRaidFlightTarget) == "function" then
                        local target = GetNearestBoneEnemy(root)
                        CurrentBoneFarmTarget = target
                        if target then
                            -- Auto Bone uses the same steady tween hover as Auto Raid.
                            -- The Bring system keeps the rest of the group clustered below.
                            SetRaidFlightTarget(
                                root,
                                target.Model,
                                target.Root,
                                25,
                                target.Root.Position + Vector3.new(0, 25, 0)
                            )
                            local tool = char:FindFirstChildOfClass("Tool") or char:FindFirstChild("EquippedWeapon")
                            if not tool then
                                RaidNotifyLimited("bone-no-tool", "NPC détectés, mais aucune arme ou style de combat n'est équipé.", 12)
                            end
                            RaidNotifyLimited("bone-target", "Auto Bone : zone " .. target.Model.Name, 5)
                        else
                            CurrentBoneFarmTarget = nil
                            SetRaidFlightTarget(root, nil, nil, 25, root.Position)
                            RaidNotifyLimited("bone-no-target", "Aucun ennemi du Château hanté détecté. Attente du respawn.", 12)
                        end
                    end
                    task.wait(0.16)
                end
            end
        end
        CurrentBoneFarmTarget = nil
        if not (_G.RaidAutoComplete or _G.RaidInstantKill45) then ClearRaidFlight() end
        BoneFarmThread = nil
    end)
end

local function StopAutoBoneLoop()
    _G.AutoBone = false
    CurrentBoneFarmTarget = nil
    if not (_G.RaidAutoComplete or _G.RaidInstantKill45) then ClearRaidFlight() end
end

local function StartRaidFarmLoop()
    if raidFarmThread then
        local ok, status = pcall(coroutine.status, raidFarmThread)
        if ok and status ~= "dead" then return end
    end

    raidFarmThread = SpawnTracked(function()
        local lastTargetName = nil
        local lastIslandIndex = nil
        local raidProgressIndex = 0
        local lastKnownRaidIslandIndex = nil
        local lastKnownRaidIslandCFrame = nil
        local hadActiveRaid = false
        local raidEndDampUntil = 0
        local raidOrbitOffsets = {
            Vector3.new(0, 25, 0),
            Vector3.new(0, 25, -40),
            Vector3.new(40, 25, 0),
            Vector3.new(0, 25, 40),
            Vector3.new(-40, 25, 0),
        }
        local raidOrbitIndex = 0
        local raidOrbitNextAt = 0

        while RuntimeAlive() and (_G.RaidAutoComplete or _G.RaidInstantKill45) do
            local stepOk, stepError = pcall(function()
                local char = LocalPlayer.Character
                local root = char and char:FindFirstChild("HumanoidRootPart")
                local humanoid = char and char:FindFirstChildOfClass("Humanoid")
                local detectedIndex, detectedIsland = GetActiveRaidIsland()
                if detectedIndex then
                    raidProgressIndex = math.max(raidProgressIndex, detectedIndex)
                end
                -- Never regress to an older marker if Roblox briefly replicates
                -- an incomplete Locations folder during an island transition.
                local highestSeenIndex = math.max(detectedIndex or 0, raidProgressIndex)
                local islandIndex = highestSeenIndex > 0 and highestSeenIndex or nil
                local island = islandIndex and GetRaidIslandByIndex(islandIndex) or nil
                if detectedIsland and detectedIndex == islandIndex then
                    island = detectedIsland
                end
                local islandCFrame = GetRaidIslandCFrame(island)
                if islandCFrame then
                    lastKnownRaidIslandIndex = islandIndex
                    lastKnownRaidIslandCFrame = islandCFrame
                elseif lastKnownRaidIslandIndex == islandIndex then
                    islandCFrame = lastKnownRaidIslandCFrame
                end
                local shouldMove = _G.RaidAutoComplete == true
                    or (_G.RaidInstantKill45 == true and (islandIndex == 4 or islandIndex == 5))

                if not (root and humanoid and humanoid.Health > 0 and shouldMove) then
                    ClearRaidFlight()
                    lastTargetName = nil
                    task.wait(0.2)
                    return
                end

                if _G.Fly == true then
                    ClearRaidFlight()
                    RaidNotifyLimited("manual-fly-conflict", "Désactive d'abord l'option Fly normale : elle utilise le même HumanoidRootPart et peut bloquer le vol Auto Raid.", 12)
                    task.wait(0.3)
                    return
                end

                -- Clicking the summon pad only requests a raid. The timer or
                -- island markers can appear before the server moves the player.
                -- Stay still until a real character position change confirms arrival.
                if Runtime.RaidLaunchPending == true then
                    -- This recognizes a real server teleport even when the island
                    -- marker or Timer GUI has not replicated yet.
                    IsRaidCurrentlyActive()
                end

                if Runtime.RaidLaunchPending == true then
                    local launchOrigin = Runtime.RaidLaunchOrigin
                    local teleportedDistance = launchOrigin and (root.Position - launchOrigin).Magnitude or 0
                    local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
                    local mainGui = playerGui and playerGui:FindFirstChild("Main")
                    local raidTimer = playerGui and playerGui:FindFirstChild("Timer", true)
                    local timerVisible = raidTimer and raidTimer:IsA("GuiObject") and raidTimer.Visible
                    -- The first island can be relatively close to the summon point.
                    -- Confirm arrival from actual displacement before trusting markers.
                    local nearestRaidIslandDistance = math.huge
                    for islandNumber = 1, 5 do
                        local raidIsland = GetRaidIslandByIndex(islandNumber)
                        local raidIslandCFrame = GetRaidIslandCFrame(raidIsland)
                        if raidIslandCFrame then
                            local distance = (root.Position - raidIslandCFrame.Position).Magnitude
                            if distance < nearestRaidIslandDistance then
                                nearestRaidIslandDistance = distance
                            end
                        end
                    end
                    local launchElapsed = Runtime.RaidLaunchRequestedAt
                        and (os.clock() - Runtime.RaidLaunchRequestedAt) or 0
                    local arrivedNearRaidIsland = nearestRaidIslandDistance <= 900
                    local arrivedInRaid = (teleportedDistance >= 80 and launchElapsed >= 0.6)
                        or (timerVisible == true and teleportedDistance >= 30)
                        or (arrivedNearRaidIsland and teleportedDistance >= 30 and launchElapsed >= 0.8)

                    if arrivedInRaid then
                        Runtime.RaidSessionOrigin = launchOrigin
                        Runtime.RaidSessionSeen = true
                        Runtime.RaidLastActiveAt = os.clock()
                        Runtime.RaidLaunchPending = false
                        Runtime.RaidLaunchOrigin = nil
                        Runtime.RaidLaunchRequestedAt = nil
                        RaidNotifyLimited("raid-teleport-confirmed",
                            "Raid teleport confirmed. Starting constraint-based aerial Auto Raid.", 5)
                    else
                        ClearRaidFlight()
                        -- Do not let residual physics carry the character away
                        -- while the game is preparing the raid teleport.
                        root.AssemblyLinearVelocity = Vector3.zero
                        root.AssemblyAngularVelocity = Vector3.zero
                        RaidNotifyLimited("raid-teleport-pending",
                            "Raid accepted. Waiting for the game to teleport your character before starting Auto Raid.", 8)
                        task.wait(0.25)
                        return
                    end
                end

                local raidIsActive = IsRaidCurrentlyActive()
                if raidIsActive then
                    hadActiveRaid = true
                end

                if not raidIsActive then
                    ClearRaidFlight()
                    if hadActiveRaid then
                        hadActiveRaid = false
                        raidEndDampUntil = os.clock() + 1.25
                        if Runtime.StopRaidBring then
                            pcall(Runtime.StopRaidBring)
                        end
                        RaidNotifyLimited("raid-complete-stop",
                            "Raid terminé : vol et regroupement des PNJ arrêtés. Le personnage reste immobile.", 5)
                    end

                    -- Briefly damp residual mover momentum after the server
                    -- returns the player to Castle on the Sea.
                    if os.clock() < raidEndDampUntil and root and root.Parent then
                        pcall(function()
                            root.AssemblyLinearVelocity = Vector3.zero
                            root.AssemblyAngularVelocity = Vector3.zero
                            if humanoid and humanoid.Parent then
                                humanoid:Move(Vector3.zero, false)
                            end
                        end)
                    end

                    lastTargetName = nil
                    lastIslandIndex = nil
                    raidProgressIndex = 0
                    lastKnownRaidIslandIndex = nil
                    lastKnownRaidIslandCFrame = nil
                    RaidNotifyLimited("waiting-raid", "Auto Raid est activé, mais aucun raid n'est détecté. Entre dans la salle et démarre le raid ; en Second Sea, la porte du Laboratory doit être ouverte.", 12)
                    task.wait(0.4)
                    return
                end

                if type(SetRaidFlightTarget) ~= "function" then
                    task.wait(0.3)
                    return
                end

                if os.clock() >= raidOrbitNextAt then
                    raidOrbitIndex = (raidOrbitIndex % #raidOrbitOffsets) + 1
                    raidOrbitNextAt = os.clock() + 0.9
                end
                local raidOrbitOffset = raidOrbitOffsets[raidOrbitIndex]

                if islandIndex and islandIndex ~= lastIslandIndex then
                    lastIslandIndex = islandIndex
                    RaidNotifyLimited("active-island-" .. tostring(islandIndex), "Île active détectée : " .. tostring(islandIndex) .. "/5. Recherche des ennemis...", 1)
                end

                local target = GetNearestRaidEnemy(root, islandIndex)
                if target then
                    local targetIslandIndex = GetRaidIslandIndexAtPosition(target.Root.Position)

                    local tool = char:FindFirstChildOfClass("Tool") or char:FindFirstChild("EquippedWeapon")
                    if not tool then
                        RaidNotifyLimited("no-weapon", "NPC détecté, mais aucune arme/outils n'est équipé. Équipe un style de combat, une épée ou un fruit pour que Fast Attack puisse frapper.", 12)
                    end

                    if lastTargetName ~= target.Model.Name then
                        lastTargetName = target.Model.Name
                        RaidNotifyLimited("target-acquired", "Cible détectée : " .. tostring(target.Model.Name)
                            .. (targetIslandIndex and (" | Île " .. tostring(targetIslandIndex)) or ""), 4)
                    end

                    -- Hover above the active NPC group and cycle through five
                    -- nearby positions so incoming attacks do not target one fixed point.
                    local hoverPosition = target.Root.Position + raidOrbitOffset
                    SetRaidFlightTarget(root, target.Model, target.Root, 25, hoverPosition)
                    task.wait(0.10)
                else
                    lastTargetName = nil

                    -- The game reveals the next island marker only after the
                    -- current wave has been cleared. Wait over the CURRENT
                    -- highest marker; never guess Island N+1, because it may not
                    -- exist yet and guessing caused the previous stuck behavior.
                    if islandIndex and islandCFrame then
                        -- Stay above the unlocked island using the same five-point
                        -- overhead pattern while the next wave is loading.
                        local islandWaypoint = islandCFrame:PointToWorldSpace(raidOrbitOffset)
                        SetRaidFlightTarget(root, nil, nil, 25, islandWaypoint)
                        RaidNotifyLimited("waiting-wave-" .. tostring(islandIndex), "Île " .. tostring(islandIndex) .. " nettoyée. En attente du déblocage de l'île suivante...", 8)
                    elseif islandIndex then
                        SetRaidFlightTarget(root, nil, nil, 25, root.Position)
                        RaidNotifyLimited("island-position-missing", "Marqueur de l'île " .. tostring(islandIndex) .. " détecté, mais son point de déplacement est introuvable.", 8)
                    elseif raidProgressIndex > 0 and raidProgressIndex < 5 then
                        SetRaidFlightTarget(root, nil, nil, 25, root.Position)
                        RaidNotifyLimited("waiting-island-marker", "En attente du marqueur de l'île suivante après l'île " .. tostring(raidProgressIndex) .. "...", 8)
                    else
                        SetRaidFlightTarget(root, nil, nil, 25, root.Position)
                        RaidNotifyLimited("waiting-first-island", "En attente du chargement du premier marqueur d'île du raid...", 8)
                    end
                    task.wait(0.3)
                end
            end)

            if not stepOk then
                ClearRaidFlight()
                warn("[Nidal Hub] Auto Raid movement error: " .. tostring(stepError))
                RaidNotifyLimited("movement-error", "Erreur du déplacement Auto Raid : " .. tostring(stepError), 10)
                task.wait(0.4)
            end
        end

        ClearRaidFlight()
        raidFarmThread = nil
    end)
end

-- Watchdog: restart the movement worker after respawns or raid transitions.
SpawnTracked(function()
    while RuntimeAlive() do
        if _G.RaidAutoComplete then
            StartRaidFarmLoop()
        end
        task.wait(1)
    end
end)

-- Keep buying chips separate from Auto Complete Raid. Auto Unstore only affects this path.
SpawnTracked(function()
    while RuntimeAlive() do
        -- Auto Unstore implies Auto Buy Chip. This also survives a stale toggle
        -- callback/config state where the visual switch is on but its global is false.
        local autoUnstore = (_G.RaidAutoUnstoreBelow1m == true)
        local autoBuy = (_G.RaidAutoBuyChip == true) or autoUnstore
        -- Never buy a second chip or unstore another fruit while a raid is active.
        -- After the raid timer/island instance disappears, the next cycle can prepare
        -- exactly one chip for the next raid.
        local raidActive = IsRaidCurrentlyActive()
        local launchProtected = Runtime.RaidLaunchPending == true or Runtime.RaidSessionSeen == true
        if raidActive then
            raidChipHoldUntil = 0
            launchProtected = true
        end
        local launchGrace = os.clock() < raidChipHoldUntil
        if autoBuy and not raidActive and not launchProtected and not launchGrace and not HasRaidChip() then
            EnsureRaidChip(autoUnstore)
            task.wait(autoUnstore and 15 or 10)
        else
            task.wait(0.8)
        end
    end
end)

-- Auto-awaken uses the game's Awakener remote at a restrained interval.
SpawnTracked(function()
    while RuntimeAlive() do
        task.wait(2)
        if _G.RaidAutoAwaken then
            local commF = GetCommF()
            if commF then
                pcall(function() commF:InvokeServer("Awakener", "Check") end)
                pcall(function() commF:InvokeServer("Awakener", "Awaken") end)
            end
        end
    end
end)

local fleeConnection = nil
local fleeTriggered = false

local function AutoFleeLoopAlive()
    if not fleeConnection then return false end
    local ok, status = pcall(coroutine.status, fleeConnection)
    if not ok then return false end
    return status ~= "dead"
end

local function StartAutoFlee()
    if AutoFleeLoopAlive() then return end

    fleeConnection = SpawnTracked(function()
        pcall(EnsureRaidChip)

        while RuntimeAlive() and _G.AutoFlee do
            task.wait(0.2)
            pcall(function()
                if not _G.AutoFlee then return end
                local char = LocalPlayer.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if not hum or hum.Health <= 0 then return end

                local hpPercent = (hum.Health / hum.MaxHealth) * 100

                if hpPercent <= _G.AutoFleeHP then
                    if not fleeTriggered then
                        fleeTriggered = true
                        local hasChip = HasRaidChip()
                        if not hasChip then
                            hasChip = EnsureRaidChip()
                        end
                        local result = "nochip"
                        if hasChip then
                            result = TriggerRaid()
                        end
                        if result == true then
                            raidChipHoldUntil = os.clock() + 40
                            WindUI:Notify({ Title = L("Auto Flee / Raid"), Content = L("Raid: summoning"), Duration = 3 })
                            SpawnTracked(function()
                                task.wait(8)
                                if _G.AutoFlee then
                                    pcall(EnsureRaidChip)
                                end
                            end)
                        elseif result == "nobutton" then
                            WindUI:Notify({ Title = L("Auto Flee / Raid"), Content = L("Raid: summon button not found"), Duration = 3 })
                        elseif result == "nochip" then
                            WindUI:Notify({ Title = L("Auto Flee / Raid"), Content = L("Raid: no raid chip"), Duration = 3 })
                        else
                            WindUI:Notify({ Title = L("Auto Flee / Raid"), Content = L("Raid: summon failed"), Duration = 3 })
                        end
                    end
                else
                    fleeTriggered = false
                end
            end)
        end
        fleeConnection = nil
        fleeTriggered = false
    end)
end

local function StopAutoFlee()
    if fleeConnection then
        pcall(task.cancel, fleeConnection)
        fleeConnection = nil
    end
    fleeTriggered = false
end

ConnectTracked(LocalPlayer.CharacterAdded, function()
    if _G.AutoFlee then
        task.wait(0.5)
        pcall(StartAutoFlee)
    end
end)

if _G.AutoFlee then StartAutoFlee() end

-- Raid category matching the requested Raid Menu layout.
-- Auto Unstore requires Auto Buy Chip, so keep both the UI and globals in sync.
if _G.RaidAutoUnstoreBelow1m == true then
    _G.RaidAutoBuyChip = true
end
local RaidAutoBuyChipToggle
local RaidAutoUnstoreToggle

RJR["Raid"]:Dropdown({
    Title = "Raid Chip",
    Values = { "Flame", "Ice", "Sand", "Dark", "Light", "Magma", "Quake", "Buddha", "Spider", "Phoenix", "Rumble", "Dough" },
    Value = ConfigGet("RaidChip") or "Flame",
    Callback = Bind("RaidChip")
})
RaidAutoBuyChipToggle = CreateToggleWithHotkey(RJR["Raid"], {
    Title = "Auto Buy Chip",
    Value = ConfigGet("RaidAutoBuyChip"),
    Callback = function(v)
        _G.RaidAutoBuyChip = v
        if not v and _G.RaidAutoUnstoreBelow1m then
            _G.RaidAutoUnstoreBelow1m = false
            if RaidAutoUnstoreToggle then
                pcall(function() RaidAutoUnstoreToggle:Set(false) end)
            end
        end
        SaveConfiguration()
    end
}, "RaidAutoBuyChip")
CreateToggleWithHotkey(RJR["Raid"], {
    Title = "Auto Complete Raid",
    Value = ConfigGet("RaidAutoComplete"),
    Callback = function(v)
        _G.RaidAutoComplete = v
        if not v then
            Runtime.RaidLaunchPending = false
            Runtime.RaidLaunchOrigin = nil
            Runtime.RaidLaunchRequestedAt = nil
            Runtime.RaidSessionOrigin = nil
            Runtime.RaidSessionSeen = false
            Runtime.RaidLastActiveAt = nil
            if Runtime.StopRaidBring then Runtime.StopRaidBring() end
        end
        UpdateRaidNoclip()
        if v then
            StartRaidFarmLoop()
            StartAutoRaidLaunchLoop()
            RaidNotifyLimited("auto-complete-enabled", "Auto Complete enabled. Raid Bring Mob and Raid Fast Attack will activate automatically after you enter the raid. Equip a weapon and disable normal Fly.", 4)
        end
        SaveConfiguration()
    end
}, "RaidAutoComplete")
CreateToggleWithHotkey(RJR["Raid"], {
    Title = "Instant Kill Islands 4-5",
    Value = ConfigGet("RaidInstantKill45"),
    Callback = function(v)
        _G.RaidInstantKill45 = v
        UpdateRaidNoclip()
        if v then StartRaidFarmLoop() end
        SaveConfiguration()
    end
}, "RaidInstantKill45")
RaidAutoUnstoreToggle = CreateToggleWithHotkey(RJR["Raid"], {
    Title = "Auto Unstore Below 1m Fruit",
    Description = "Uses the cheapest stored fruit below 1m for chip payment; skips skins.",
    Value = ConfigGet("RaidAutoUnstoreBelow1m"),
    Callback = function(v)
        _G.RaidAutoUnstoreBelow1m = v
        if v then
            -- Enabling this option automatically enables its required parent option.
            _G.RaidAutoBuyChip = true
            if RaidAutoBuyChipToggle then
                pcall(function() RaidAutoBuyChipToggle:Set(true) end)
            end
            WindUI:Notify({
                Title = "Raid",
                Content = "Auto Unstore enabled. Auto Buy Chip is ON.",
                Duration = 4
            })
        end
        SaveConfiguration()
    end
}, "RaidAutoUnstoreBelow1m")
CreateToggleWithHotkey(RJR["Raid"], {
    Title = "Auto Awaken",
    Value = ConfigGet("RaidAutoAwaken"),
    Callback = Bind("RaidAutoAwaken")
}, "RaidAutoAwaken")

-- Haunted Castle zone-based Bring Mob.
-- Inspired by the event/tag architecture used in public Blox Fruits automation:
-- cache one anchor per enemy type, mark only nearby models of that type, and
-- create one mover worker when a model receives the private CollectionService tag.
do
    local CollectionService = game:GetService("CollectionService")
    local BoneBringTag = "NidalBoneBringActiveV2"
    local BoneBringMoverName = "NidalBoneBringPositionV2"
    local BoneBringRange = 475
    local BoneBringZoneRadius = 520
    local BoneBringMaxPerZone = 10
    local BoneBringScanDelay = 0.30
    local BoneBringTagDelay = 0.10

    local BoneBringGroups = {}
    local BoneBringWorkers = {}
    local BoneBringEnemyNames = {
        ["Reborn Skeleton"] = true,
        ["Living Zombie"] = true,
        ["Demonic Soul"] = true,
        ["Posessed Mummy"] = true,
        ["Posessed Mummies"] = true,
        ["Possessed Mummy"] = true,
        ["Possessed Mummies"] = true,
        ["Ghost"] = true,
    }
    local BoneBringAnchors = {}
    local BoneBringEnabled = false
    local BoneBringThread = nil
    local BoneBringGeneration = 0
    local BoneBringLastSimulationUpdate = 0
    local BoneBringFolders = {}

    local function GetBoneBringRoot(model)
        return model and (model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart)
    end

    local function GetBoneBringHumanoid(model)
        return model and model:FindFirstChildOfClass("Humanoid")
    end

    local function RegisterBoneBringModel(model)
        if not (model and model:IsA("Model") and BoneBringEnemyNames[model.Name]) then return end
        local group = BoneBringGroups[model.Name]
        if not group then
            group = {}
            BoneBringGroups[model.Name] = group
        end
        if not table.find(group, model) then
            group[#group + 1] = model
        end
    end

    local function UnregisterBoneBringModel(model)
        local group = model and BoneBringGroups[model.Name]
        if group then
            local index = table.find(group, model)
            if index then table.remove(group, index) end
        end
        local job = model and BoneBringWorkers[model]
        if job then
            job.Done = true
        end
    end

    local function AddBoneBringFolder(folder)
        if not folder or BoneBringFolders[folder] then return end
        BoneBringFolders[folder] = true
        for _, child in ipairs(folder:GetChildren()) do
            RegisterBoneBringModel(child)
        end
        ConnectTracked(folder.ChildAdded, RegisterBoneBringModel)
        ConnectTracked(folder.ChildRemoved, UnregisterBoneBringModel)
    end

    -- Build a small name-indexed registry once; ChildAdded/ChildRemoved maintain it.
    AddBoneBringFolder(Workspace:FindFirstChild("Enemies"))
    local worldOrigin = Workspace:FindFirstChild("_WorldOrigin")
    AddBoneBringFolder(worldOrigin and worldOrigin:FindFirstChild("Enemies"))

    -- Clean stale movers left by the former Bring Mob implementation in both
    -- containers used by Blox Fruits for live enemy models.
    for folder in pairs(BoneBringFolders) do
        for _, model in ipairs(folder:GetChildren()) do
            local root = GetBoneBringRoot(model)
            local staleMover = root and root:FindFirstChild("BringBodyPos")
            if staleMover then pcall(function() staleMover:Destroy() end) end
        end
    end
    for _, model in ipairs(CollectionService:GetTagged(BoneBringTag)) do
        pcall(function() CollectionService:RemoveTag(model, BoneBringTag) end)
    end

    local function CleanupBoneBringJob(model, job)
        if not job or job.Cleaned then return end
        job.Cleaned = true
        job.Done = true
        pcall(function()
            if job.Mover and job.Mover.Parent then job.Mover:Destroy() end
        end)
        pcall(function()
            if job.Root and job.Root.Parent then
                job.Root.CanCollide = job.OriginalCanCollide
            end
        end)
        pcall(function()
            if model and CollectionService:HasTag(model, BoneBringTag) then
                CollectionService:RemoveTag(model, BoneBringTag)
            end
        end)
        if model and BoneBringWorkers[model] == job then
            BoneBringWorkers[model] = nil
        end
    end

    local function StartBoneBringWorker(model)
        if BoneBringWorkers[model] or not BoneBringEnabled or not _G.BoneBringMobs then return end
        if not IsHauntedCastleEnemy(model) then return end

        local root = GetBoneBringRoot(model)
        local humanoid = GetBoneBringHumanoid(model)
        local anchor = BoneBringAnchors[model.Name]
        if not (root and humanoid and humanoid.Health > 0 and anchor) then
            pcall(function() CollectionService:RemoveTag(model, BoneBringTag) end)
            return
        end

        local previousMover = root:FindFirstChild(BoneBringMoverName)
        if previousMover then pcall(function() previousMover:Destroy() end) end

        local mover = Instance.new("BodyPosition")
        mover.Name = BoneBringMoverName
        mover.MaxForce = Vector3.new(1000000000, 1000000000, 1000000000)
        mover.P = 30000
        mover.D = 3000
        mover.Position = anchor.Position
        mover.Parent = root

        local job = {
            Root = root,
            Humanoid = humanoid,
            Mover = mover,
            OriginalCanCollide = root.CanCollide,
            LastSnap = nil,
            Done = false,
            Name = model.Name,
        }
        BoneBringWorkers[model] = job
        pcall(function() root.CanCollide = false end)

        SpawnTracked(function()
            while RuntimeAlive()
                and BoneBringEnabled
                and _G.BoneBringMobs
                and not job.Done
                and model.Parent
                and root.Parent
                and humanoid.Parent
                and humanoid.Health > 0
                and CollectionService:HasTag(model, BoneBringTag) do

                local destination = BoneBringAnchors[job.Name]
                if destination then
                    local distance = (root.Position - destination.Position).Magnitude
                    mover.Position = destination.Position
                    if distance <= 225 then
                        if not job.LastSnap or (job.LastSnap - destination.Position).Magnitude > 2 then
                            -- One final snap after the mover has brought the NPC close;
                            -- do not rewrite CFrame every frame.
                            root.CFrame = destination
                            job.LastSnap = destination.Position
                        end
                    end
                    if root.CanCollide then root.CanCollide = false end
                end
                task.wait(BoneBringTagDelay)
            end
            CleanupBoneBringJob(model, job)
        end)
    end

    -- CollectionService dispatches one worker per newly tagged NPC, instead of
    -- running a separate full-world scan for every mob.
    ConnectTracked(CollectionService:GetInstanceAddedSignal(BoneBringTag), StartBoneBringWorker)

    local function SetBoneBringAnchor(target)
        if not target or not target.Model or not target.Root then return end
        local name = target.Model.Name
        local targetCFrame = target.Root.CFrame
        local previous = BoneBringAnchors[name]
        if not previous or (previous.Position - targetCFrame.Position).Magnitude > 25 then
            BoneBringAnchors[name] = targetCFrame
        end
    end

    local function CountBoneBringGroup(name)
        local count = 0
        for model, job in pairs(BoneBringWorkers) do
            if job.Name == name and not job.Done and model.Parent then
                local humanoid = GetBoneBringHumanoid(model)
                if humanoid and humanoid.Health > 0 then count = count + 1 end
            end
        end
        return count
    end

    local function UpdateBoneBringSimulationRadius()
        local now = os.clock()
        if now - BoneBringLastSimulationUpdate < 3 then return end
        BoneBringLastSimulationUpdate = now
        if type(sethiddenproperty) == "function" then
            pcall(function()
                -- Same network-simulation-radius approach seen in public Blox Fruits hubs.
                sethiddenproperty(LocalPlayer, "SimulationRadius", 112412400000)
                sethiddenproperty(LocalPlayer, "MaxSimulationRadius", 112412400000)
            end)
        end
    end

    local function GetClosestBoneBringTarget(playerRoot)
        if not (playerRoot and playerRoot.Parent) then return nil end
        local nearest, nearestDistance = nil, math.huge
        -- Only inspect the four Haunted Castle bone-farming NPC groups registered
        -- through Enemies.ChildAdded; no repeated recursive Workspace scan.
        for name, group in pairs(BoneBringGroups) do
            if BoneBringEnemyNames[name] then
                for _, model in ipairs(group) do
                    if model.Parent then
                        local humanoid = GetBoneBringHumanoid(model)
                        local root = GetBoneBringRoot(model)
                        if humanoid and humanoid.Health > 0 and root then
                            local distance = (root.Position - playerRoot.Position).Magnitude
                            if distance < nearestDistance then
                                nearestDistance = distance
                                nearest = { Model = model, Root = root, Humanoid = humanoid }
                            end
                        end
                    end
                end
            end
        end
        return nearest, nearestDistance
    end

    local function ScanBoneBringCurrentZone()
        UpdateBoneBringSimulationRadius()
        local char = LocalPlayer.Character
        local playerRoot = char and char:FindFirstChild("HumanoidRootPart")
        local playerHumanoid = char and char:FindFirstChildOfClass("Humanoid")
        if not (playerRoot and playerHumanoid and playerHumanoid.Health > 0) then return end

        local target
        if _G.AutoBone and CurrentBoneFarmTarget then
            local currentModel = CurrentBoneFarmTarget.Model
            local currentRoot = currentModel and GetBoneBringRoot(currentModel)
            local currentHumanoid = currentModel and GetBoneBringHumanoid(currentModel)
            if currentModel and currentModel.Parent and currentRoot
                and currentHumanoid and currentHumanoid.Health > 0
                and BoneBringEnemyNames[currentModel.Name] then
                target = {
                    Model = currentModel,
                    Root = currentRoot,
                    Humanoid = currentHumanoid,
                }
            end
        end
        if not target then
            target = GetClosestBoneBringTarget(playerRoot)
        end
        if not target then return end
        SetBoneBringAnchor(target)

        local name = target.Model.Name
        local anchor = BoneBringAnchors[name]
        local group = BoneBringGroups[name]
        if not (anchor and group) then return end

        local activeInZone = CountBoneBringGroup(name)
        if activeInZone >= BoneBringMaxPerZone then return end

        local candidates = {}
        local playerPosition = playerRoot.Position
        for _, model in ipairs(group) do
            if model.Parent and not BoneBringWorkers[model] and not CollectionService:HasTag(model, BoneBringTag) then
                local humanoid = GetBoneBringHumanoid(model)
                local root = GetBoneBringRoot(model)
                if humanoid and humanoid.Health > 0 and root then
                    local fromPlayer = (root.Position - playerPosition).Magnitude
                    local fromZoneAnchor = (root.Position - anchor.Position).Magnitude
                    if fromPlayer <= BoneBringRange and fromZoneAnchor <= BoneBringZoneRadius then
                        candidates[#candidates + 1] = { Model = model, Distance = fromZoneAnchor }
                    end
                end
            end
        end

        table.sort(candidates, function(a, b) return a.Distance < b.Distance end)
        local slots = BoneBringMaxPerZone - activeInZone
        for index = 1, math.min(slots, #candidates) do
            pcall(function() CollectionService:AddTag(candidates[index].Model, BoneBringTag) end)
        end
    end

    local function ClearBoneBringWorkers()
        for model, job in pairs(BoneBringWorkers) do
            CleanupBoneBringJob(model, job)
        end
        for _, model in ipairs(CollectionService:GetTagged(BoneBringTag)) do
            pcall(function() CollectionService:RemoveTag(model, BoneBringTag) end)
        end
    end

    local function StartBoneZoneBring()
        if BoneBringEnabled then return end
        BoneBringEnabled = true
        _G.BoneBringMobs = true
        BoneBringGeneration = BoneBringGeneration + 1
        UpdateBoneBringSimulationRadius()
        local generation = BoneBringGeneration
        BoneBringThread = SpawnTracked(function()
            while RuntimeAlive() and BoneBringEnabled and BoneBringGeneration == generation and _G.BoneBringMobs do
                pcall(ScanBoneBringCurrentZone)
                task.wait(BoneBringScanDelay)
            end
            if BoneBringGeneration == generation then
                BoneBringEnabled = false
                BoneBringThread = nil
                ClearBoneBringWorkers()
            end
        end)
    end

    local function StopBoneZoneBring()
        BoneBringEnabled = false
        _G.BoneBringMobs = false
        BoneBringGeneration = BoneBringGeneration + 1
        BoneBringThread = nil
        ClearBoneBringWorkers()
    end

    -- A new runtime can stop the old one; make sure tagged movers are cleaned as well.
    local previousCleanup = Runtime.Cleanup
    Runtime.Cleanup = function()
        StopBoneZoneBring()
        if type(previousCleanup) == "function" then pcall(previousCleanup) end
    end

    CreateToggleWithHotkey(RJR["Bone"], {
        Title = "Bring Mob",
        Description = "Regroupe les ennemis de la zone Haunted Castle active, par type de NPC, avec un mover dédié par ennemi.",
        Value = ConfigGet("BoneBringMobs"),
        Callback = function(value)
            _G.BoneBringMobs = value
            if value then
                StartBoneZoneBring()
                RaidNotifyLimited("bone-bring-enabled", "Bring Mob activé : regroupement par zone et par type d'ennemi.", 3)
            else
                StopBoneZoneBring()
            end
            SaveConfiguration()
        end
    }, "BoneBringMobs")

    if _G.BoneBringMobs then StartBoneZoneBring() end
end

-- Raid Bring Mob: automatically groups nearby NPCs from the current raid island.
-- This is intentionally separate from the Haunted Castle Bone Bring Mob system.
do
    local RaidBringMoverName = "NidalRaidBringPosition"
    local RaidBringMaxMobs = 12
    -- Slightly larger than the original Bone zone scan so the current raid
    -- island's wave can be gathered without reaching neighboring islands.
    local RaidBringPlayerRange = 650
    local RaidBringAnchorRange = 600
    local RaidBringScanDelay = 0.25
    local RaidBringWorkerDelay = 0.12

    local RaidBringWorkers = {}
    local RaidBringEnabled = false
    local RaidBringIslandIndex = nil
    local RaidBringAnchorModel = nil
    local RaidBringAnchorCFrame = nil
    local RaidBringLastSimulationUpdate = 0

    local function GetRaidBringContainers()
        local result, seen = {}, {}
        local function add(container)
            if container and not seen[container] then
                seen[container] = true
                result[#result + 1] = container
            end
        end
        add(Workspace:FindFirstChild("Enemies"))
        add(Workspace:FindFirstChild("RaidEnemies"))
        local worldOrigin = Workspace:FindFirstChild("_WorldOrigin")
        if worldOrigin then
            add(worldOrigin:FindFirstChild("Enemies"))
            add(worldOrigin:FindFirstChild("RaidEnemies"))
        end
        return result
    end

    local function CleanupRaidBringJob(model, job)
        if not job or job.Cleaned then return end
        job.Cleaned = true
        job.Done = true
        pcall(function()
            if job.Mover and job.Mover.Parent then job.Mover:Destroy() end
        end)
        pcall(function()
            if job.Root and job.Root.Parent then
                job.Root.CanCollide = job.OriginalCanCollide
            end
        end)
        if model and RaidBringWorkers[model] == job then
            RaidBringWorkers[model] = nil
        end
    end

    local function ClearRaidBringWorkers()
        for model, job in pairs(RaidBringWorkers) do
            CleanupRaidBringJob(model, job)
        end
    end

    local function UpdateRaidBringSimulationRadius()
        local now = os.clock()
        if now - RaidBringLastSimulationUpdate < 3 then return end
        RaidBringLastSimulationUpdate = now
        if type(sethiddenproperty) == "function" then
            pcall(function()
                sethiddenproperty(LocalPlayer, "SimulationRadius", 112412400000)
                sethiddenproperty(LocalPlayer, "MaxSimulationRadius", 112412400000)
            end)
        end
    end

    local function GetRaidBringCandidates(playerRoot, anchorPosition, activeIslandIndex, anchorModel)
        local candidates, seen = {}, {}
        for _, container in ipairs(GetRaidBringContainers()) do
            for _, model in ipairs(container:GetChildren()) do
                if model:IsA("Model") and model ~= anchorModel and not seen[model]
                    and not RaidBringWorkers[model] then
                    seen[model] = true
                    local humanoid = model:FindFirstChildOfClass("Humanoid")
                    local mobRoot = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
                    if humanoid and humanoid.Health > 0 and mobRoot and mobRoot:IsA("BasePart") then
                        -- Check distance first; only nearby candidates need the
                        -- more expensive nearest-raid-island position lookup.
                        local fromPlayer = (mobRoot.Position - playerRoot.Position).Magnitude
                        local fromAnchor = (mobRoot.Position - anchorPosition).Magnitude
                        if fromPlayer <= RaidBringPlayerRange and fromAnchor <= RaidBringAnchorRange then
                            -- Never pull NPCs from a different raid island or
                            -- nearby overworld areas into the current raid wave.
                            local mobIslandIndex = GetRaidIslandIndexAtPosition(mobRoot.Position)
                            -- A nil island index can occur while a marker is
                            -- streaming in; allow it only inside the tight player
                            -- and anchor radii above. Explicit other-island matches
                            -- remain excluded.
                            if mobIslandIndex == activeIslandIndex or mobIslandIndex == nil then
                                candidates[#candidates + 1] = {
                                    Model = model,
                                    Root = mobRoot,
                                    Humanoid = humanoid,
                                    Distance = fromAnchor,
                                }
                            end
                        end
                    end
                end
            end
        end
        table.sort(candidates, function(a, b)
            return a.Distance < b.Distance
        end)
        return candidates
    end

    local function GetRaidBringOffset(slot)
        local angle = ((slot - 1) % 8) * (math.pi * 2 / 8)
        local ring = 4 + math.floor((slot - 1) / 8) * 2
        return Vector3.new(math.cos(angle) * ring, 0, math.sin(angle) * ring)
    end

    local function StartRaidBringWorker(candidate, slot, islandIndex)
        local model = candidate.Model
        local root = candidate.Root
        local humanoid = candidate.Humanoid
        if RaidBringWorkers[model] or not (model.Parent and root.Parent and humanoid.Health > 0) then
            return false
        end

        local mover
        local createOK = pcall(function()
            local staleMover = root:FindFirstChild(RaidBringMoverName)
            if staleMover then staleMover:Destroy() end

            mover = Instance.new("BodyPosition")
            mover.Name = RaidBringMoverName
            mover.MaxForce = Vector3.new(1000000000, 1000000000, 1000000000)
            mover.P = 30000
            mover.D = 3000
            mover.Position = root.Position
            mover.Parent = root
        end)
        if not createOK or not mover then
            if mover then pcall(function() mover:Destroy() end) end
            return false
        end

        local job = {
            Root = root,
            Humanoid = humanoid,
            Mover = mover,
            OriginalCanCollide = root.CanCollide,
            Offset = GetRaidBringOffset(slot),
            IslandIndex = islandIndex,
            LastSnap = nil,
            Done = false,
            Cleaned = false,
        }
        RaidBringWorkers[model] = job
        pcall(function() root.CanCollide = false end)

        SpawnTracked(function()
            while RuntimeAlive()
                and RaidBringEnabled
                and _G.RaidAutoComplete == true
                and Runtime.RaidLaunchPending ~= true
                and RaidBringIslandIndex == job.IslandIndex
                and not job.Done
                and model.Parent
                and root.Parent
                and humanoid.Parent
                and humanoid.Health > 0 do

                local anchorCFrame = RaidBringAnchorCFrame
                if anchorCFrame then
                    local destination = anchorCFrame.Position + job.Offset
                    mover.Position = destination
                    local distance = (root.Position - destination).Magnitude
                    if distance <= 35 and (not job.LastSnap or (job.LastSnap - destination).Magnitude > 12) then
                        -- One final correction once the NPC is already close.
                        -- The mover handles the long approach; this avoids
                        -- repeatedly rewriting the NPC's CFrame every frame.
                        root.CFrame = CFrame.new(destination) * root.CFrame.Rotation
                        job.LastSnap = destination
                    end
                    if root.CanCollide then root.CanCollide = false end
                end
                task.wait(RaidBringWorkerDelay)
            end
            CleanupRaidBringJob(model, job)
        end)
        return true
    end

    Runtime.StopRaidBring = function()
        RaidBringEnabled = false
        RaidBringIslandIndex = nil
        RaidBringAnchorModel = nil
        RaidBringAnchorCFrame = nil
        ClearRaidBringWorkers()
    end

    Runtime.RaidBringIsActive = function()
        return RaidBringEnabled
    end

    -- The controller is passive until Auto Complete Raid is enabled AND the
    -- player is actually inside an active raid (not merely standing at summon).
    SpawnTracked(function()
        while RuntimeAlive() do
            local character = LocalPlayer.Character
            local playerRoot = character and character:FindFirstChild("HumanoidRootPart")
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            local activeIslandIndex = GetActiveRaidIsland()
            local shouldRun = _G.RaidAutoComplete == true
                and Runtime.RaidLaunchPending ~= true
                and IsRaidCurrentlyActive()
                and _G.Fly ~= true
                and playerRoot and humanoid and humanoid.Health > 0
                and activeIslandIndex ~= nil

            if shouldRun then
                RaidBringEnabled = true
                UpdateRaidBringSimulationRadius()

                if RaidBringIslandIndex ~= activeIslandIndex then
                    ClearRaidBringWorkers()
                    RaidBringIslandIndex = activeIslandIndex
                    RaidBringAnchorModel = nil
                    RaidBringAnchorCFrame = nil
                end

                -- Keep the same living anchor while it remains on this island.
                -- Otherwise, after NPCs have been grouped, the nearest-target
                -- search could keep switching between clustered NPCs and make
                -- the entire group drift in small circles.
                local target
                local anchorModel = RaidBringAnchorModel
                if anchorModel and anchorModel.Parent then
                    local anchorHumanoid = anchorModel:FindFirstChildOfClass("Humanoid")
                    local anchorRoot = anchorModel:FindFirstChild("HumanoidRootPart") or anchorModel.PrimaryPart
                    if anchorHumanoid and anchorHumanoid.Health > 0 and anchorRoot
                        and GetRaidIslandIndexAtPosition(anchorRoot.Position) == activeIslandIndex then
                        target = {
                            Model = anchorModel,
                            Root = anchorRoot,
                            Humanoid = anchorHumanoid,
                        }
                    end
                end
                if not target then
                    target = GetNearestRaidEnemy(playerRoot, activeIslandIndex)
                end
                if target and target.Root and target.Root.Parent then
                    if RaidBringAnchorModel ~= target.Model or not RaidBringAnchorCFrame
                        or (RaidBringAnchorCFrame.Position - target.Root.Position).Magnitude > 25 then
                        RaidBringAnchorModel = target.Model
                        RaidBringAnchorCFrame = target.Root.CFrame
                        -- Existing NPC workers read the shared anchor and follow
                        -- it smoothly if the selected raid target changes.
                    end

                    local candidates = GetRaidBringCandidates(
                        playerRoot,
                        RaidBringAnchorCFrame.Position,
                        activeIslandIndex,
                        target.Model
                    )
                    local workerCount = 0
                    for model, job in pairs(RaidBringWorkers) do
                        if job and not job.Done and model.Parent then
                            workerCount = workerCount + 1
                        end
                    end

                    for index, candidate in ipairs(candidates) do
                        if workerCount >= RaidBringMaxMobs then break end
                        if StartRaidBringWorker(candidate, workerCount + 1, activeIslandIndex) then
                            workerCount = workerCount + 1
                        end
                    end
                else
                    -- No living target on this island: release all movers until
                    -- the next wave or island marker becomes available.
                    ClearRaidBringWorkers()
                    RaidBringAnchorModel = nil
                    RaidBringAnchorCFrame = nil
                end
            else
                if RaidBringEnabled or next(RaidBringWorkers) ~= nil then
                    RaidBringEnabled = false
                    ClearRaidBringWorkers()
                    RaidBringIslandIndex = nil
                    RaidBringAnchorModel = nil
                    RaidBringAnchorCFrame = nil
                end
            end
            task.wait(RaidBringScanDelay)
        end

        Runtime.StopRaidBring()
    end)

    local previousCleanup = Runtime.Cleanup
    Runtime.Cleanup = function()
        Runtime.StopRaidBring()
        if type(previousCleanup) == "function" then pcall(previousCleanup) end
    end
end

-- Haunted Castle Bone farm: independent from Raid settings.
CreateToggleWithHotkey(RJR["Bone"], {
    Title = "Auto Bone",
    Description = "Vole vers les ennemis du Château hanté et les attaque automatiquement.",
    Value = ConfigGet("AutoBone"),
    Callback = function(v)
        _G.AutoBone = v
        UpdateBoneNoclip()
        if v then StartAutoBoneLoop() else StopAutoBoneLoop() end
        SaveConfiguration()
    end
}, "AutoBone")
-- Auto Random Bone: spend 50 Bones at the Death King for one Random Surprise.
-- The server limits this to 10 purchases per 2 hours. We verify the replicated
-- Bones value after each request and back off if the server rejects the roll.
do
    local autoRandomBoneThread = nil

    local function FindPlayerBonesValue()
        local data = LocalPlayer:FindFirstChild("Data")
        if not data then return nil end
        local value = data:FindFirstChild("Bones") or data:FindFirstChild("Bones", true)
        if value and value:IsA("ValueBase") then
            local count = tonumber(value.Value)
            if count ~= nil then return value end
        end
        return nil
    end

    local function StartAutoRandomBoneLoop()
        if autoRandomBoneThread then
            local ok, status = pcall(coroutine.status, autoRandomBoneThread)
            if ok and status ~= "dead" then return end
        end

        autoRandomBoneThread = SpawnTracked(function()
            local nextAttemptAt = 0
            while RuntimeAlive() and _G.AutoRandomBone do
                if not World3 then
                    RaidNotifyLimited("auto-random-bone-third-sea", "Auto Random Bone : rends-toi dans la Third Sea, au Château hanté.", 15)
                    task.wait(5)
                elseif os.clock() < nextAttemptAt then
                    task.wait(0.25)
                else
                    local bonesValue = FindPlayerBonesValue()
                    local bonesBefore = bonesValue and tonumber(bonesValue.Value) or nil
                    if bonesBefore ~= nil and bonesBefore < 50 then
                        RaidNotifyLimited("auto-random-bone-low", "Auto Random Bone : il faut 50 Bones pour un Random Surprise. Bones actuels : " .. tostring(bonesBefore), 15)
                        nextAttemptAt = os.clock() + 8
                        task.wait(1)
                    else
                        local commF = GetCommF()
                        if not commF then
                            RaidNotifyLimited("auto-random-bone-remote", "Auto Random Bone : ReplicatedStorage.Remotes.CommF_ est introuvable.", 12)
                            nextAttemptAt = os.clock() + 8
                            task.wait(1)
                        else
                            -- This is the Death King Random Surprise request used by
                            -- current public Blox Fruits scripts. Let the server decide
                            -- whether the player is close enough, has bones, and is under
                            -- the 10-rolls / 2-hours limit.
                            local callOK, result = pcall(function()
                                return commF:InvokeServer("Bones", "Buy", 1, 1)
                            end)

                            -- Allow replicated Data.Bones time to update, then report both
                            -- the server response and currency delta instead of silently
                            -- treating a missing local value as a failed purchase.
                            local deadline = os.clock() + 3
                            local bonesAfter = bonesBefore
                            repeat
                                task.wait(0.2)
                                local refreshed = FindPlayerBonesValue()
                                if refreshed then bonesAfter = tonumber(refreshed.Value) or bonesAfter end
                            until os.clock() >= deadline or not _G.AutoRandomBone

                            if callOK and bonesBefore ~= nil and bonesAfter ~= nil and (bonesBefore - bonesAfter) >= 50 then
                                RaidNotifyLimited("auto-random-bone-success", "Random Surprise acheté : 50 Bones dépensés. Réponse serveur : " .. tostring(result), 3)
                                nextAttemptAt = os.clock() + 5
                            elseif not callOK then
                                RaidNotifyLimited("auto-random-bone-error", "Échec de CommF_ : " .. tostring(result), 12)
                                nextAttemptAt = os.clock() + 15
                            else
                                local deltaText = "compteur Bones indisponible"
                                if bonesBefore ~= nil and bonesAfter ~= nil then
                                    deltaText = "Bones avant/après : " .. tostring(bonesBefore) .. "/" .. tostring(bonesAfter)
                                end
                                RaidNotifyLimited("auto-random-bone-unconfirmed", "Demande envoyée mais achat non confirmé. " .. deltaText .. ". Réponse : " .. tostring(result) .. ". Vérifie la proximité du Death King et la limite de 10 tirages / 2 h.", 15)
                                -- Avoid hammering the remote when the server declines the roll.
                                nextAttemptAt = os.clock() + 15
                            end
                        end
                    end
                end
            end
            autoRandomBoneThread = nil
        end)
    end

    CreateToggleWithHotkey(RJR["Bone"], {
        Title = "Auto Random Bone",
        Description = "Achète un Random Surprise au Death King pour 50 Bones (maximum serveur : 10 achats toutes les 2 heures).",
        Value = ConfigGet("AutoRandomBone"),
        Callback = function(v)
            _G.AutoRandomBone = v
            if v then
                StartAutoRandomBoneLoop()
            end
            SaveConfiguration()
        end
    }, "AutoRandomBone")

    if _G.AutoRandomBone then
        StartAutoRandomBoneLoop()
    end
end


-- Sea Event automation: normal boat controls + selective event engagement.
-- The boat remains nearby during fights; only selected, non-skipped events
-- interrupt the route. Flight reuses the existing Raid/Bone movement constraints.
SpawnTracked(function()
    local EventOptions = {
        "Sea Beast", "Rumbling Waters", "Terrorshark", "Shark", "Piranha",
        "Fish Crew Member", "Haunted Ship Raid", "Ship Raid"
    }
    local FightOptions = {
        "Sea Beast", "Rumbling Waters", "Terrorshark", "Shark", "Piranha",
        "Fish Crew Member", "Haunted Ship Raid", "Ship Raid"
    }
    local SkillOptions = {"Z", "X", "C", "V", "F"}
    local BoatOptions = {"Guardian", "Beast Hunter", "Enforcer", "Speed Boat", "Dinghy", "Sleigh"}

    Runtime.SeaEventGetCategory = function(model)
        if not model then return nil end
        local name = typeof(model) == "Instance" and model.Name or tostring(model)
        local parent = typeof(model) == "Instance" and model.Parent or nil
        if parent and parent.Name == "SeaBeasts" then
            local count = #parent:GetChildren()
            return count >= 3 and "Rumbling Waters" or "Sea Beast"
        end
        if name == "Terrorshark" then return "Terrorshark" end
        if name == "Shark" then return "Shark" end
        if name == "Piranha" then return "Piranha" end
        if name == "Fish Crew Member" then return "Fish Crew Member" end
        if name == "Haunted Crew Member" or name == "HauntedShip" or name == "Haunted Ship" then
            return "Haunted Ship Raid"
        end
        if name == "PirateBrigade" or name == "PirateGrandBrigade" or name == "FishBoat" then
            return "Ship Raid"
        end
        return nil
    end

    local function HasChoice(list, choice)
        if type(list) ~= "table" then return false end
        for _, item in ipairs(list) do
            if item == choice then return true end
        end
        return false
    end

    Runtime.IsSeaEventFightSelected = function(model)
        local category = Runtime.SeaEventGetCategory(model)
        if not category then return false end
        -- Skip has priority if the same event appears in both lists.
        if HasChoice(_G.SeaEventSkipEvents, category) then return false end
        return HasChoice(_G.SeaEventFightEvents, category)
    end

    local function SeaEventNotify(title, message, duration)
        pcall(function()
            WindUI:Notify({ Title = title or "Nidal Hub | Sea Event", Content = message, Duration = duration or 4 })
        end)
    end

    local VIM
    pcall(function() VIM = game:GetService("VirtualInputManager") end)
    local BoatKeys = {}

    local function SetBoatKey(keyName, pressed)
        if not VIM then return false end
        if BoatKeys[keyName] == pressed then return true end
        local keyCode = Enum.KeyCode[keyName]
        if not keyCode then return false end
        local ok = pcall(function()
            VIM:SendKeyEvent(pressed, keyCode, false, game)
        end)
        if ok then
            BoatKeys[keyName] = pressed
        end
        return ok
    end

    local function ReleaseBoatKeys()
        for keyName, pressed in pairs(BoatKeys) do
            if pressed then SetBoatKey(keyName, false) end
        end
    end

    local function FindOwnedBoat()
        local boats = Workspace:FindFirstChild("Boats")
        if not boats then return nil end
        for _, boat in ipairs(boats:GetChildren()) do
            local owner = boat:FindFirstChild("Owner")
            local ownerValue = owner and owner.Value
            local isMine = ownerValue == LocalPlayer
                or ownerValue == LocalPlayer.Name
                or (typeof(ownerValue) == "Instance" and ownerValue.Name == LocalPlayer.Name)
                or tostring(ownerValue) == LocalPlayer.Name
            if isMine then
                local seat = boat:FindFirstChild("VehicleSeat", true)
                local root = boat.PrimaryPart or seat or boat:FindFirstChild("Engine", true)
                if seat and root then return boat, seat, root end
            end
        end
        return nil
    end

    local function BuySelectedBoat()
        local commF = GetCommF()
        if not (commF and commF:IsA("RemoteFunction")) then
            SeaEventNotify("Sea Event", "Remote CommF_ indisponible : achat du bateau impossible.", 5)
            return false
        end
        local boatName = tostring(_G.SeaEventBoatType or "Guardian")
        local ok, result = pcall(function()
            return commF:InvokeServer("BuyBoat", boatName)
        end)
        if ok then
            SeaEventNotify("Sea Event", "Demande d'achat envoyée : " .. boatName .. ". Réponse serveur : " .. tostring(result), 5)
        else
            SeaEventNotify("Sea Event", "Échec de l'achat : " .. tostring(result) .. ". Place-toi près d'un Shipwright.", 6)
        end
        return ok
    end

    local function GetNearestIslandPosition(origin)
        local map = Workspace:FindFirstChild("Map")
        if not map then return nil end
        local nearest, bestDistance = nil, math.huge
        for _, item in ipairs(map:GetChildren()) do
            if item:IsA("Model") then
                local name = string.lower(item.Name)
                local looksLikeIsland = name:find("island", 1, true)
                    or name:find("outpost", 1, true)
                    or name:find("town", 1, true)
                    or name:find("castle", 1, true)
                if looksLikeIsland then
                    local ok, position = pcall(function() return item:GetPivot().Position end)
                    if ok and position then
                        local distance = (position - origin).Magnitude
                        if distance < bestDistance then
                            nearest, bestDistance = position, distance
                        end
                    end
                end
            end
        end
        return nearest, bestDistance
    end

    local function GetOutwardDirection(boatRoot, seat)
        local position = boatRoot.Position
        local islandPosition, islandDistance = GetNearestIslandPosition(position)
        local direction
        if islandPosition and islandDistance and islandDistance < 12000 then
            direction = position - islandPosition
        end
        if not direction or Vector3.new(direction.X, 0, direction.Z).Magnitude < 0.1 then
            direction = seat.CFrame.LookVector
        end
        direction = Vector3.new(direction.X, 0, direction.Z)
        if direction.Magnitude < 0.1 then
            direction = Vector3.new(0, 0, -1)
        end
        return direction.Unit
    end

    local function GetSeaEventTargets()
        local containers = {}
        local enemies = Workspace:FindFirstChild("Enemies")
        if enemies then containers[#containers + 1] = enemies end
        local worldOrigin = Workspace:FindFirstChild("_WorldOrigin")
        local worldEnemies = worldOrigin and worldOrigin:FindFirstChild("Enemies")
        if worldEnemies and worldEnemies ~= enemies then containers[#containers + 1] = worldEnemies end
        local seaEvents = Workspace:FindFirstChild("SeaEvents")
        if seaEvents then containers[#containers + 1] = seaEvents end
        local seaBeasts = Workspace:FindFirstChild("SeaBeasts")
        if seaBeasts then containers[#containers + 1] = seaBeasts end

        local char = LocalPlayer.Character
        local playerRoot = char and char:FindFirstChild("HumanoidRootPart")
        if not playerRoot then return {} end

        local targets, seen = {}, {}
        for _, container in ipairs(containers) do
            for _, model in ipairs(container:GetChildren()) do
                if model:IsA("Model") and not seen[model] then
                    seen[model] = true
                    if Runtime.IsSeaEventFightSelected(model) then
                        local humanoid = model:FindFirstChildOfClass("Humanoid")
                        local healthValue = model:FindFirstChild("Health")
                        local health = humanoid and humanoid.Health
                            or (healthValue and healthValue:IsA("ValueBase") and tonumber(healthValue.Value))
                        local targetRoot = model:FindFirstChild("HumanoidRootPart")
                            or model:FindFirstChild("Leviathan Segment")
                            or model:FindFirstChild("Engine")
                            or model.PrimaryPart
                        if targetRoot and targetRoot:IsA("BasePart") and health and health > 0 then
                            local distance = (targetRoot.Position - playerRoot.Position).Magnitude
                            if distance <= 5000 then
                                targets[#targets + 1] = {
                                    Model = model,
                                    Root = targetRoot,
                                    Humanoid = humanoid,
                                    Category = Runtime.SeaEventGetCategory(model),
                                    Distance = distance,
                                }
                            end
                        end
                    end
                end
            end
        end
        table.sort(targets, function(a, b) return a.Distance < b.Distance end)
        return targets
    end

    local function EquipSeaEventStyle(character, humanoid)
        local style = tostring(_G.SeaEventCombatStyle or "Auto")
        local containers = { character, LocalPlayer:FindFirstChild("Backpack") }
        local current = character and character:FindFirstChildOfClass("Tool")
        if style == "Auto" and current then return current end
        local preferred = style == "Auto"
            and {"Melee", "Sword", "Blox Fruit", "Gun"}
            or {style}
        for _, wanted in ipairs(preferred) do
            for _, container in ipairs(containers) do
                if container then
                    for _, tool in ipairs(container:GetChildren()) do
                        if tool:IsA("Tool") and tostring(tool.ToolTip) == wanted then
                            if tool.Parent ~= character then
                                pcall(function() humanoid:EquipTool(tool) end)
                            end
                            return tool
                        end
                    end
                end
            end
        end
        return current
    end

    local function TapSkill(keyName)
        if not VIM then return false end
        Runtime.SeaEventCurrentSkill = keyName
        local keyCode = Enum.KeyCode[keyName]
        if not keyCode then return false end
        local ok = pcall(function()
            VIM:SendKeyEvent(true, keyCode, false, game)
            task.wait(0.055)
            VIM:SendKeyEvent(false, keyCode, false, game)
        end)
        return ok
    end

    local controllerRunning = false
    local controllerGeneration = 0
    local seaNoclipActive = false
    local lastConflictNotice = 0
    local lastTargetNotice = 0
    local lastTargetNoticeName = nil
    local lastInputWarningAt = 0

    local function ReleaseSeaFlight()
        Runtime.SeaEventAimTarget = nil
        if seaNoclipActive then
            seaNoclipActive = false
            CharacterNoclipRelease("SeaEvent")
        end
        if not (_G.AutoBone or _G.RaidAutoComplete or _G.RaidInstantKill45) then
            ClearRaidFlight()
        end
    end

    local function StartSeaEventController()
        if controllerRunning then return end
        controllerRunning = true
        controllerGeneration = controllerGeneration + 1
        local generation = controllerGeneration
        SpawnTracked(function()
            local ownedBoat, boatSeat, boatRoot
            local routeDirection, routeOrigin
            local lastBuyAttempt = 0
            local lastSkillAt = 0
            local skillIndex = 0
            local lastStyleEquip = 0
            while RuntimeAlive() and controllerGeneration == generation
                and (_G.SeaEventAutoBoat == true or _G.SeaEventAutoFight == true) do

                local targets = {}
                if _G.SeaEventAutoFight == true then
                    local conflict = _G.AutoBone == true or _G.RaidAutoComplete == true
                        or _G.RaidInstantKill45 == true or _G.Fly == true
                    if conflict then
                        ReleaseBoatKeys()
                        ReleaseSeaFlight()
                        if os.clock() - lastConflictNotice >= 10 then
                            lastConflictNotice = os.clock()
                            SeaEventNotify("Sea Event", "Désactive Auto Bone, Auto Raid et Fly normal avant Auto Fight : ces fonctions partagent le déplacement du personnage.", 10)
                        end
                    else
                        targets = GetSeaEventTargets()
                    end
                end
                local target = targets[1]

                if target and _G.SeaEventAutoFight == true then
                    ReleaseBoatKeys()
                    local char = LocalPlayer.Character
                    local humanoid = char and char:FindFirstChildOfClass("Humanoid")
                    local root = char and char:FindFirstChild("HumanoidRootPart")
                    if humanoid and root and humanoid.Health > 0 then
                        if humanoid.SeatPart then
                            humanoid.Sit = false
                            task.wait(0.12)
                        end
                        local positionMover, orientationMover = EnsureRaidFlight(root)
                        if positionMover and orientationMover then
                            if not seaNoclipActive then
                                seaNoclipActive = true
                                CharacterNoclipAcquire("SeaEvent")
                            end
                            Runtime.SeaEventAimTarget = target.Root
                            SetRaidFlightTarget(root, target.Model, target.Root, 24)
                            local distance = (target.Root.Position - root.Position).Magnitude
                            if distance <= 80 then
                                if os.clock() - lastStyleEquip >= 1 then
                                    EquipSeaEventStyle(char, humanoid)
                                    lastStyleEquip = os.clock()
                                end
                                local selectedSkills = _G.SeaEventSkills
                                if type(selectedSkills) == "table" and #selectedSkills > 0
                                    and os.clock() - lastSkillAt >= 0.38 then
                                    skillIndex = (skillIndex % #selectedSkills) + 1
                                    local keyName = selectedSkills[skillIndex]
                                    if TapSkill(keyName) then
                                        lastSkillAt = os.clock()
                                    else
                                        if os.clock() - lastInputWarningAt >= 10 then
                                            lastInputWarningAt = os.clock()
                                            SeaEventNotify("Sea Event", "L'envoi des touches de compétence n'est pas disponible dans cet executor.", 10)
                                        end
                                        lastSkillAt = os.clock() + 2
                                    end
                                end
                            end
                        end
                    end
                    local targetLabel = tostring(target.Category) .. " | " .. tostring(target.Model.Name)
                    if targetLabel ~= lastTargetNoticeName or os.clock() - lastTargetNotice >= 8 then
                        lastTargetNoticeName = targetLabel
                        lastTargetNotice = os.clock()
                        SeaEventNotify("Sea Event", "Combat automatique : " .. targetLabel, 6)
                    end
                else
                    lastTargetNoticeName = nil
                    ReleaseSeaFlight()
                    if _G.SeaEventAutoBoat == true then
                        local char = LocalPlayer.Character
                        local humanoid = char and char:FindFirstChildOfClass("Humanoid")
                        local root = char and char:FindFirstChild("HumanoidRootPart")
                        local foundBoat, foundSeat, foundRoot = FindOwnedBoat()
                        if foundBoat ~= ownedBoat then
                            ReleaseBoatKeys()
                            ownedBoat, boatSeat, boatRoot = foundBoat, foundSeat, foundRoot
                            routeDirection, routeOrigin = nil, nil
                        end

                        if not ownedBoat then
                            ReleaseBoatKeys()
                            if _G.SeaEventAutoBuyBoat == true and os.clock() - lastBuyAttempt >= 25 then
                                lastBuyAttempt = os.clock()
                                BuySelectedBoat()
                            elseif os.clock() - lastBuyAttempt >= 20 then
                                SeaEventNotify("Sea Event", "Aucun bateau à ton nom. Utilise Buy Boat ou active Auto Buy Boat (près d'un Shipwright).", 12)
                                lastBuyAttempt = os.clock()
                            end
                        elseif humanoid and root and boatSeat and boatRoot then
                            if humanoid.SeatPart ~= boatSeat then
                                ReleaseBoatKeys()
                                local distance = (boatSeat.Position - root.Position).Magnitude
                                if distance > 12 then
                                    humanoid:MoveTo(boatSeat.Position)
                                else
                                    pcall(function() boatSeat:Sit(humanoid) end)
                                    if not humanoid.SeatPart then humanoid.Sit = true end
                                end
                            else
                                if not routeDirection then
                                    routeDirection = GetOutwardDirection(boatRoot, boatSeat)
                                    routeOrigin = boatRoot.Position
                                end
                                if not VIM then
                                    ReleaseBoatKeys()
                                    if os.clock() - lastInputWarningAt >= 10 then
                                        lastInputWarningAt = os.clock()
                                        SeaEventNotify("Sea Event", "VirtualInputManager indisponible : Auto Boat ne peut pas piloter le siège avec les touches normales.", 12)
                                    end
                                else
                                    SetBoatKey("W", true)
                                    local look = boatSeat.CFrame.LookVector
                                    local crossY = look:Cross(routeDirection).Y
                                    if crossY < -0.075 then
                                        SetBoatKey("D", true)
                                        SetBoatKey("A", false)
                                    elseif crossY > 0.075 then
                                        SetBoatKey("A", true)
                                        SetBoatKey("D", false)
                                    else
                                        SetBoatKey("A", false)
                                        SetBoatKey("D", false)
                                    end
                                    local routeDistance = tonumber(_G.SeaEventRouteDistance) or 8000
                                    if routeOrigin and (boatRoot.Position - routeOrigin).Magnitude >= routeDistance then
                                        routeOrigin = boatRoot.Position
                                        routeDirection = GetOutwardDirection(boatRoot, boatSeat)
                                    end
                                end
                            end
                        end
                    else
                        ReleaseBoatKeys()
                        ownedBoat, boatSeat, boatRoot = nil, nil, nil
                        routeDirection, routeOrigin = nil, nil
                    end
                end
                task.wait(0.15)
            end

            ReleaseBoatKeys()
            ReleaseSeaFlight()
            controllerRunning = false
        end)
    end

    local previousCleanup = Runtime.Cleanup
    Runtime.Cleanup = function()
        _G.SeaEventAutoBoat = false
        _G.SeaEventAutoFight = false
        controllerGeneration = controllerGeneration + 1
        ReleaseBoatKeys()
        ReleaseSeaFlight()
        -- Always cancel an active raid/Bone tween when the hub is reloaded.
        pcall(ClearRaidFlight)
        if type(previousCleanup) == "function" then pcall(previousCleanup) end
    end

    RJR["Sea Event"]:Section({ Title = "Boat" })
    RJR["Sea Event"]:Dropdown({
        Title = "Boat Type",
        Values = BoatOptions,
        Value = _G.SeaEventBoatType or "Guardian",
        Callback = function(value)
            _G.SeaEventBoatType = value
            SaveConfiguration()
        end
    })
    RJR["Sea Event"]:Button({
        Title = "Buy Boat",
        Callback = function()
            BuySelectedBoat()
        end
    })
    CreateToggleWithHotkey(RJR["Sea Event"], {
        Title = "Auto Buy Boat if Missing",
        Value = ConfigGet("SeaEventAutoBuyBoat"),
        Callback = function(value)
            _G.SeaEventAutoBuyBoat = value
            SaveConfiguration()
        end
    }, "SeaEventAutoBuyBoat")
    CreateToggleWithHotkey(RJR["Sea Event"], {
        Title = "Auto Boat",
        Description = "Rejoint le bateau possédé puis navigue à pleine accélération vers le large, en s'écartant de l'île la plus proche.",
        Value = ConfigGet("SeaEventAutoBoat"),
        Callback = function(value)
            _G.SeaEventAutoBoat = value
            if value then StartSeaEventController() else ReleaseBoatKeys() end
            SaveConfiguration()
        end
    }, "SeaEventAutoBoat")
    RJR["Sea Event"]:Slider({
        Title = "Route refresh distance",
        Min = 1000,
        Max = 15000,
        Default = tonumber(ConfigGet("SeaEventRouteDistance")) or 8000,
        Step = 500,
        Callback = function(value)
            _G.SeaEventRouteDistance = value
            SaveConfiguration()
        end
    })

    RJR["Sea Event"]:Divider()
    RJR["Sea Event"]:Section({ Title = "Event Selection" })
    RJR["Sea Event"]:Dropdown({
        Title = "Skip Events",
        Description = "Ignorer ces cibles marines ; Skip est prioritaire si un type est également sélectionné dans Fight Events.",
        Values = EventOptions,
        Value = type(ConfigGet("SeaEventSkipEvents")) == "table" and table.clone(ConfigGet("SeaEventSkipEvents")) or {},
        Multi = true,
        Callback = function(value)
            _G.SeaEventSkipEvents = value
            SaveConfiguration()
        end
    })
    RJR["Sea Event"]:Dropdown({
        Title = "Fight Events",
        Description = "Le bateau s'arrête pour ces événements détectés et le personnage les attaque en vol. Skip Events est prioritaire.",
        Values = FightOptions,
        Value = type(ConfigGet("SeaEventFightEvents")) == "table" and table.clone(ConfigGet("SeaEventFightEvents")) or {},
        Multi = true,
        Callback = function(value)
            _G.SeaEventFightEvents = value
            SaveConfiguration()
        end
    })

    RJR["Sea Event"]:Divider()
    RJR["Sea Event"]:Section({ Title = "Auto Combat" })
    CreateToggleWithHotkey(RJR["Sea Event"], {
        Title = "Auto Fight Selected Events",
        Description = "Vole vers les cibles marines sélectionnées, équipe le style choisi et envoie les compétences sélectionnées.",
        Value = ConfigGet("SeaEventAutoFight"),
        Callback = function(value)
            _G.SeaEventAutoFight = value
            if value then
                if _G.AutoBone or _G.RaidAutoComplete or _G.RaidInstantKill45 or _G.Fly then
                    SeaEventNotify("Sea Event", "Désactive Auto Bone, Auto Raid et Fly normal avant Auto Fight.", 8)
                end
                StartSeaEventController()
            else
                Runtime.SeaEventAimTarget = nil
                ReleaseSeaFlight()
            end
            SaveConfiguration()
        end
    }, "SeaEventAutoFight")
    RJR["Sea Event"]:Dropdown({
        Title = "Combat Style",
        Values = {"Auto", "Melee", "Sword", "Blox Fruit", "Gun"},
        Value = ConfigGet("SeaEventCombatStyle") or "Auto",
        Callback = function(value)
            _G.SeaEventCombatStyle = value
            SaveConfiguration()
        end
    })
    RJR["Sea Event"]:Dropdown({
        Title = "Skills",
        Values = SkillOptions,
        Value = type(ConfigGet("SeaEventSkills")) == "table" and table.clone(ConfigGet("SeaEventSkills")) or {"Z", "X", "C", "V", "F"},
        Multi = true,
        Callback = function(value)
            _G.SeaEventSkills = value
            SaveConfiguration()
        end
    })

    if _G.SeaEventAutoBoat or _G.SeaEventAutoFight then
        StartSeaEventController()
    end
end)

-- Reprendre automatiquement le farm si les options étaient activées dans la config.
UpdateRaidNoclip()
if _G.RaidAutoComplete or _G.RaidInstantKill45 then
    StartRaidFarmLoop()
end
if _G.RaidAutoComplete then
    StartAutoRaidLaunchLoop()
end
UpdateBoneNoclip()
if _G.AutoBone then StartAutoBoneLoop() end

CreateToggleWithHotkey(RJR[L("Main")], {
    Title = L("Auto Haki"),
    Value = ConfigGet("AutoHaki"),
    Callback = Bind("AutoHaki")
}, "AutoHaki")
CreateToggleWithHotkey(RJR[L("Main")], {
    Title = L("Auto Ken (Silent)"),
    Value = ConfigGet("AutoKen"),
    Callback = Bind("AutoKen")
}, "AutoKen")
CreateToggleWithHotkey(RJR[L("Main")], {
    Title = L("Auto V3"),
    Value = ConfigGet("AutoV3"),
    Callback = Bind("AutoV3")
}, "AutoV3")
CreateToggleWithHotkey(RJR[L("Main")], {
    Title = L("Auto V4"),
    Value = ConfigGet("AutoV4"),
    Callback = Bind("AutoV4")
}, "AutoV4")
CreateToggleWithHotkey(RJR[L("Main")], {
    Title = L("Auto Flee / Raid"),
    Value = ConfigGet("AutoFlee"),
    Callback = Bind("AutoFlee", { Start = StartAutoFlee, Stop = StopAutoFlee })
}, "AutoFlee")
RJR[L("Main")]:Slider({
    Title = L("Flee HP Threshold (%)"),
    Value = {
        Min = 1,
        Max = 100,
        Default = ConfigGet("AutoFleeHP") or 30
    },
    Callback = Bind("AutoFleeHP")
})
local LastSkillPressed = "Z"
ConnectTracked(UIS.InputBegan, function(input)
    if UIS:GetFocusedTextBox() then return end
    if input.KeyCode == Enum.KeyCode.Z then
        LastSkillPressed = "Z"
    elseif input.KeyCode == Enum.KeyCode.X then
        LastSkillPressed = "X"
    elseif input.KeyCode == Enum.KeyCode.C then
        LastSkillPressed = "C"
    elseif input.KeyCode == Enum.KeyCode.V then
        LastSkillPressed = "V"
    elseif input.KeyCode == Enum.KeyCode.F then
        LastSkillPressed = "F"
    end
end)
local function IsSkillSelected(skillName)
    local skills = _G.SilentAimSkills
    if not skills then return true end
    if type(skills) == "table" then
        if next(skills) == nil then return false end
        if skills[skillName] ~= nil then
            return skills[skillName] == true
        end
        for _, v in pairs(skills) do
            if v == skillName then return true end
        end
        return false
    end
    return true
end
local function IsCurrentSkillEnabled()
    if _G.SeaEventAutoFight == true then
        local activeSkill = Runtime.SeaEventCurrentSkill or LastSkillPressed
        local selected = _G.SeaEventSkills
        if type(selected) == "table" then
            for _, skill in ipairs(selected) do
                if skill == activeSkill then return true end
            end
            return false
        end
    end
    return IsSkillSelected(LastSkillPressed)
end
local mt = getrawmetatable(game)
local oldNamecall = mt.__namecall
setreadonly(mt, false)
local _FIRESERVER = "FireServer"
local _INVOKESERVER = "InvokeServer"
SkillAimHookActive = false
mt.__namecall = newcclosure(function(self, ...)
    if not SkillAimHookActive then
        return oldNamecall(self, ...)
    end
    local method = getnamecallmethod()
    if method ~= _FIRESERVER and method ~= _INVOKESERVER then
        return oldNamecall(self, ...)
    end
    if not IsCurrentSkillEnabled() or not _G.SilentAimTargetPos then
        return oldNamecall(self, ...)
    end
    local sName = tostring(self)
    if sName ~= "RemoteEvent" and sName ~= "CommE" and sName ~= "RemoteFunction" then
        return oldNamecall(self, ...)
    end
    local args = {...}
    for i, v in pairs(args) do
        if typeof(v) == "Vector3" then
            args[i] = _G.SilentAimTargetPos
        end
    end
    return oldNamecall(self, unpack(args))
end)
setreadonly(mt, true)
local translateConnection
local translateWalkSpeedConn = nil
local function ApplyTranslateWalkSpeed(humanoid)
    if not humanoid then return end
    if _G.translateAccel then
        humanoid.WalkSpeed = math.clamp(_G.translateSpeed, 1, 2000)
    end
end
local function StartTranslateAccel()
    if translateConnection then return end
    local function bind(char)
        local humanoid = char:WaitForChild("Humanoid", 5)
        if not humanoid then return end
        ApplyTranslateWalkSpeed(humanoid)
        if translateWalkSpeedConn then
            translateWalkSpeedConn:Disconnect()
            translateWalkSpeedConn = nil
        end
        translateWalkSpeedConn = ConnectTracked(humanoid:GetPropertyChangedSignal("WalkSpeed"), function()
            if _G.translateAccel and humanoid.Health > 0 then
                humanoid.WalkSpeed = math.clamp(_G.translateSpeed, 1, 2000)
            end
        end)
    end
    translateConnection = ConnectTracked(LocalPlayer.CharacterAdded, bind)
    if LocalPlayer.Character then
        bind(LocalPlayer.Character)
    end
end
local function StopTranslateAccel()
    if translateConnection then
        translateConnection:Disconnect()
        translateConnection = nil
    end
    if translateWalkSpeedConn then
        translateWalkSpeedConn:Disconnect()
        translateWalkSpeedConn = nil
    end
    local char = LocalPlayer.Character
    local humanoid = char and char:FindFirstChild("Humanoid")
    if humanoid then
        humanoid.WalkSpeed = 16
    end
end
local stateConn
local function updateJumpPower(humanoid)
    if not humanoid then return end
    if humanoid.UseJumpPower then
        humanoid.JumpPower = _G.jumpEnabled and _G.jumpHeight or 50
    else
        humanoid.JumpHeight = _G.jumpEnabled and _G.jumpHeight or 7.2
    end
end
local function bindHumanoid(humanoid)
    if stateConn then
        stateConn:Disconnect()
        stateConn = nil
    end
    local prop = humanoid.UseJumpPower and "JumpPower" or "JumpHeight"
    stateConn = ConnectTracked(humanoid:GetPropertyChangedSignal(prop), function()
        if _G.jumpEnabled then
            updateJumpPower(humanoid)
        end
    end)
    updateJumpPower(humanoid)
end
ConnectTracked(LocalPlayer.CharacterAdded, function(character)
    local humanoid = character:WaitForChild("Humanoid", 5)
    if humanoid then
        bindHumanoid(humanoid)
    end
end)
if LocalPlayer.Character then
    local humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")
    if humanoid then
        bindHumanoid(humanoid)
    end
end
if _G.translateAccel then
    StartTranslateAccel()
end
local ESPRunning = false
local espObjects = {}
local espUpdateConnection = nil
local function getTeamInfo(player)
    if not player.Team then
        return "Unknown", Color3.fromRGB(255,255,255)
    end
    if player.Team.Name == "Marines" then
        return L("Marine"), Color3.fromRGB(0,170,255)
    else
        return L("Pirate"), Color3.fromRGB(255,70,70)
    end
end
local function hexToColor3(hex)
    local r = tonumber(hex:sub(1,2), 16) / 255 or 0
    local g = tonumber(hex:sub(3,4), 16) / 255 or 1
    local b = tonumber(hex:sub(5,6), 16) / 255 or 0
    return Color3.new(r, g, b)
end
local function color3ToRGBString(color3)
    return string.format("rgb(%d,%d,%d)",
        math.floor(color3.R * 255 + 0.5),
        math.floor(color3.G * 255 + 0.5),
        math.floor(color3.B * 255 + 0.5))
end
local function NormalizeLayout(l)
    l = l or "Classic"
    if l == "HP Bar" then return "HP Bar Style" end
    if l == "Multi-line" or l == "Single-line" or l == "Double-line" or l == "Box" then return "Classic" end
    return l
end
local function FormatBounty(amount)
    if amount >= 1000000 then
        return string.format("%.1f", amount / 1000000) .. "M"
    else
        return string.format("%.1f", amount / 1000) .. "K"
    end
end
local function removeESP(player)
    if espObjects[player] then
        pcall(function()
            espObjects[player].gui:Destroy()
            if espObjects[player].highlight then
                espObjects[player].highlight:Destroy()
            end
        end)
        espObjects[player] = nil
    end
end
local function createESP(player)
    if player:GetAttribute("IsAuthor") or
       player.Name == "Mas_Yes" or
       player.Name == "sjqgduf" or
       player.Name == "huha123444" or
       player.Name == "ksxrcm111" or
       player.Name == "Dddyy5" then
        return
    end
    if player == LocalPlayer then return end
    local char = player.Character
    if not char then return end
    local head = char:FindFirstChild("Head")
    if not head then return end
    local team, color = getTeamInfo(player)
    local billboard = Instance.new("BillboardGui")
    billboard.AutoLocalize = false -- Disable Roblox auto-localization to avoid repeated translation lookups.
    billboard.Adornee = head
    billboard.Size = UDim2.new(0,220,0,150)
    billboard.StudsOffset = Vector3.new(0,3,0)
    billboard.AlwaysOnTop = true
    local text = Instance.new("TextLabel")
    text.AutoLocalize = false
    text.Size = UDim2.new(1,0,1,0)
    text.BackgroundTransparency = 1
    text.TextScaled = false
    text.TextSize = _G.ESP_TextSize
    text.RichText = true
    text.Font = Enum.Font.SourceSansBold
    text.TextStrokeTransparency = 0
    text.TextColor3 = color
    text.Parent = billboard
    local hpBar = Instance.new("Frame")
    hpBar.Name = "ESP_HPBar"
    hpBar.Size = UDim2.new(1, -60, 0, 6)
    hpBar.Position = UDim2.new(0.5, 0, 1, -8)
    hpBar.AnchorPoint = Vector2.new(0.5, 1)
    hpBar.BackgroundColor3 = Color3.fromRGB(25,25,25)
    hpBar.BorderSizePixel = 1
    hpBar.BorderColor3 = Color3.fromRGB(0,0,0)
    hpBar.Visible = false
    local hpFill = Instance.new("Frame")
    hpFill.Size = UDim2.new(1, 0, 1, 0)
    hpFill.Position = UDim2.new(0, 0, 0.5, 0)
    hpFill.AnchorPoint = Vector2.new(0, 0.5)
    hpFill.BackgroundColor3 = Color3.fromRGB(0,255,0)
    hpFill.BorderSizePixel = 0
    hpFill.Parent = hpBar
    hpBar.Parent = billboard
    local avatar = Instance.new("ImageLabel")
    avatar.Name = "ESP_Avatar"
    avatar.Size = UDim2.new(0, 42, 0, 42)
    avatar.AnchorPoint = Vector2.new(0, 0.5)
    avatar.Position = UDim2.new(0, 4, 0.5, 0)
    avatar.BackgroundColor3 = Color3.fromRGB(0,0,0)
    avatar.BackgroundTransparency = 0.2
    avatar.BorderSizePixel = 1
    avatar.BorderColor3 = color
    avatar.Image = ""
    avatar.ScaleType = Enum.ScaleType.Crop
    avatar.Visible = false
    avatar.Parent = billboard
    SpawnTracked(function()
        pcall(function()
            local url = "https://www.roblox.com/headshot-thumbnail/image?userId=" .. player.UserId .. "&width=420&height=420&format=png"
            pcall(function()
                game:GetService("ContentProvider"):Preload(url)
            end)
            avatar.Image = url
        end)
    end)
    billboard.Parent = head
    local highlight = nil
    if _G.ESP_Highlight then
        local hlColor = hexToColor3(_G.ESP_HighlightColor)
        highlight = Instance.new("Highlight")
        highlight.Name = "ESP_PlayerHighlight"
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.FillColor = hlColor
        highlight.FillTransparency = 0.5
        highlight.OutlineColor = hlColor
        highlight.OutlineTransparency = 0
        highlight.Parent = char
    end
    espObjects[player] = {
        gui = billboard,
        label = text,
        hpBar = hpBar,
        hpFill = hpFill,
        avatar = avatar,
        char = char,
        highlight = highlight
    }
end
local lastESPUpdate = 0
local ESP_UPDATE_INTERVAL = 0.2
local playerCache = {}
local function getPlayerData(player)
    if not playerCache[player] then
        playerCache[player] = {
            level = "?",
            fruit = "None",
            bounty = 0,
            team = "Unknown",
            color = Color3.fromRGB(255, 255, 255),
            lastUpdate = 0
        }
    end
    local data = playerCache[player]
    local now = tick()
    if now - data.lastUpdate > 5 then
        pcall(function() data.level = player.Data.Level.Value end)
        pcall(function() data.fruit = player.Data.DevilFruit.Value end)
        pcall(function() data.bounty = player.leaderstats["Bounty/Honor"].Value end)
        data.team, data.color = getTeamInfo(player)
        data.lastUpdate = now
    end
    return data
end
local function updateESP()
    local now = tick()
    if now - lastESPUpdate < ESP_UPDATE_INTERVAL then return end
    lastESPUpdate = now
    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end
    local myPos = myRoot.Position
    for _,player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            if player:GetAttribute("IsAuthor") or
               player.Name == "Mas_Yes" or
               player.Name == "sjqgdu6" or
               player.Name == "huha124444" or
               player.Name == "ksxrcn111" or
               player.Name == "Dddyy5" then
                if espObjects[player] then
                    removeESP(player)
                end
                continue
            end
            local char = player.Character
            local head = char and char:FindFirstChild("Head")
            local data = espObjects[player]
            if char and head then
                if not data or data.char ~= char or not data.gui.Parent then
                    removeESP(player)
                    createESP(player)
                    data = espObjects[player]
                end
            else
                if data then
                    removeESP(player)
                end
                continue
            end
            if not data then continue end
            if char then
                local hum = char:FindFirstChild("Humanoid")
                local root = char:FindFirstChild("HumanoidRootPart")
                if hum and root then
                    local distance = math.floor((root.Position - myPos).Magnitude)
                    local hp = math.floor((hum.Health/hum.MaxHealth)*100)
                    local pData = getPlayerData(player)
                    local level = pData.level
                    local fruit = pData.fruit
                    local bounty = pData.bounty
                    local team = pData.team
                    local color = pData.color
                    local warnTag = ""
                    if bounty > 10000000 then
                        warnTag = "⚠ "
                    end
                    local pvpState = L("⚔ PvP On ")
                    local pvpIcon = "🔴 "
                    local isPvpDisabled = false
                    if player:GetAttribute("PvpDisabled") == true then
                        pvpState = L("PvP Off ")
                        pvpIcon = "🟢 "
                        isPvpDisabled = true
                    end
                    if data.label.TextColor3 ~= color then
                        data.label.TextColor3 = color
                    end
                    local layout = NormalizeLayout(_G.ESP_Layout)
                    local ts = _G.ESP_TextSize
                    if data.label.TextSize ~= ts then
                        data.label.TextSize = ts
                    end
                    local showAvatar = _G.ESP_Avatar and data.avatar.Image ~= ""
                    local avatarLeft = _G.ESP_AvatarSide == "Left"
                    local layoutKey = showAvatar and (avatarLeft and 1 or 2) or 0
                    if data.layoutKey == layoutKey then
                    elseif showAvatar then
                        data.layoutKey = layoutKey
                        data.avatar.Visible = true
                        pcall(function()
                            if avatarLeft then
                                data.avatar.AnchorPoint = Vector2.new(0, 0.5)
                                data.avatar.Position = UDim2.new(0, 4, 0.5, 0)
                                data.label.AnchorPoint = Vector2.new(0.5, 0.5)
                                data.label.Position = UDim2.new(0.5, 18, 0.5, 0)
                                data.label.Size = UDim2.new(1, -56, 1, 0)
                            else
                                data.avatar.AnchorPoint = Vector2.new(1, 0.5)
                                data.avatar.Position = UDim2.new(1, -4, 0.5, 0)
                                data.label.AnchorPoint = Vector2.new(0.5, 0.5)
                                data.label.Position = UDim2.new(0.5, -18, 0.5, 0)
                                data.label.Size = UDim2.new(1, -56, 1, 0)
                            end
                        end)
                    else
                        data.layoutKey = layoutKey
                        data.avatar.Visible = false
                        pcall(function()
                            data.label.AnchorPoint = Vector2.new(0, 0)
                            data.label.Position = UDim2.new(0, 0, 0, 0)
                            data.label.Size = UDim2.new(1, 0, 1, 0)
                        end)
                    end
                    local namePart, levelPart, fruitPart, bountyPart, distPart, hpPart
                    if _G.ESP_Name then
                        namePart = warnTag .. "[" .. team .. "] <font color=\"" .. color3ToRGBString(hexToColor3(_G.ESP_NameColor)) .. "\">" .. player.Name .. "</font>"
                    end
                    if _G.ESP_Level then
                        levelPart = "<font color=\"" .. color3ToRGBString(hexToColor3(_G.ESP_LevelColor)) .. "\">Lv." .. level .. "</font>"
                    end
                    local pvpPart
                    if isPvpDisabled then
                        pvpPart = "<font color=\"rgb(0,255,0)\">" .. pvpIcon .. pvpState .. "</font>"
                    else
                        pvpPart = pvpIcon .. pvpState
                    end
                    if _G.ESP_Fruit then
                        fruitPart = "<font color=\"" .. color3ToRGBString(hexToColor3(_G.ESP_FruitColor)) .. "\">" .. L("Fruit: ") .. fruit .. "</font>"
                    end
                    if _G.ESP_Bounty then
                        bountyPart = "<font color=\"" .. color3ToRGBString(hexToColor3(_G.ESP_BountyColor)) .. "\">" .. L("Bounty: ") .. FormatBounty(bounty) .. "</font>"
                    end
                    if _G.ESP_Distance then
                        distPart = "<font color=\"" .. color3ToRGBString(hexToColor3(_G.ESP_DistanceColor)) .. "\">" .. distance .. L("m") .. "</font>"
                    end
                    if _G.ESP_HP and layout ~= "HP Bar Style" then
                        hpPart = "<font color=\"" .. color3ToRGBString(hexToColor3(_G.ESP_HPColor)) .. "\">" .. L("HP ") .. hp .. "%</font>"
                    end
                    local hpBarVisible = layout == "HP Bar Style"
                    if data.hpBar.Visible ~= hpBarVisible then
                        data.hpBar.Visible = hpBarVisible
                    end
                    if hpBarVisible then
                        pcall(function()
                            data.hpFill.Size = UDim2.new(math.clamp(hp / 100, 0, 1), 0, 1, 0)
                            if hp > 50 then
                                data.hpFill.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
                            elseif hp > 25 then
                                data.hpFill.BackgroundColor3 = Color3.fromRGB(255, 200, 0)
                            else
                                data.hpFill.BackgroundColor3 = Color3.fromRGB(255, 40, 40)
                            end
                        end)
                    end
                    data.label.Visible = true
                    local parts = {}
                    if namePart then parts[#parts+1] = namePart end
                    if levelPart then parts[#parts+1] = levelPart end
                    if pvpPart then parts[#parts+1] = pvpPart end
                    if fruitPart then parts[#parts+1] = fruitPart end
                    if bountyPart then parts[#parts+1] = bountyPart end
                    if distPart then parts[#parts+1] = distPart end
                    if hpPart then parts[#parts+1] = hpPart end
                    local newText = table.concat(parts, "\n")
                    if data.lastText ~= newText then
                        data.lastText = newText
                        data.label.Text = newText
                    end

                    if _G.ESP_Highlight then
                        local hlColor = hexToColor3(_G.ESP_HighlightColor)
                        pcall(function()
                            for _, child in ipairs(char:GetChildren()) do
                                if child:IsA("Highlight") and child.Name ~= "ESP_PlayerHighlight" then
                                    child.FillColor = hlColor
                                    child.OutlineColor = hlColor
                                    child.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                                end
                            end
                        end)
                        if not data.highlight or not data.highlight.Parent then
                            local hl = Instance.new("Highlight")
                            hl.Name = "ESP_PlayerHighlight"
                            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                            hl.FillColor = hlColor
                            hl.FillTransparency = 0.5
                            hl.OutlineColor = hlColor
                            hl.OutlineTransparency = 0
                            hl.Parent = char
                            data.highlight = hl
                        else
                            data.highlight.FillColor = hlColor
                            data.highlight.OutlineColor = hlColor
                            data.highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                        end
                    else
                        if data.highlight then
                            data.highlight:Destroy()
                            data.highlight = nil
                        end
                    end
                end
            end
        end
    end
end
function EnableESP()
    if ESPRunning then return end
    ESPRunning = true
    for _, player in ipairs(Players:GetPlayers()) do
        createESP(player)
    end
    espUpdateConnection = SpawnTracked(function()
        while ESPRunning do
            pcall(updateESP)
            task.wait(ESP_UPDATE_INTERVAL)
        end
    end)
end
function DisableESP()
    ESPRunning = false
    espUpdateConnection = nil
    for player, _ in pairs(espObjects) do
        removeESP(player)
    end
    espObjects = {}
end
if not _G.ESP_Initialized then
    _G.ESP_Initialized = true
    ConnectTracked(Players.PlayerRemoving, function(player)
        removeESP(player)
        playerCache[player] = nil
    end)
end
SpawnTracked(function()
    task.wait(1)
    if _G.ESPEnabled then
        EnableESP()
    end
end)

RJR[L("Main")]:Input({
    Title = L("Move Speed"),
    Value = tostring(_G.translateSpeed),
    Placeholder = "1 - 2000",
    Callback = function(text)
        local v = tonumber(text)
        if v then
            _G.translateSpeed = math.clamp(v, 1, 2000)
            if _G.translateAccel and LocalPlayer.Character then
                local humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")
                if humanoid then
                    humanoid.WalkSpeed = _G.translateSpeed
                end
            end
            SaveConfiguration()
        end
    end
})

CreateToggleWithHotkey(RJR[L("Main")], {
    Title = L("Speed Boost"),
    Value = _G.translateAccel,
    Callback = function(state)
        _G.translateAccel = state
        if state then
            StartTranslateAccel()
        else
            StopTranslateAccel()
        end
        SaveConfiguration()
    end
}, "translateAccel")

RJR[L("Main")]:Input({
    Title = L("Jump Height"),
    Value = tostring(_G.jumpHeight),
    Placeholder = "50 - 500",
    Callback = function(text)
        local v = tonumber(text)
        if v then
            _G.jumpHeight = math.clamp(v, 50, 500)
            if _G.jumpEnabled and LocalPlayer.Character then
                updateJumpPower(LocalPlayer.Character:FindFirstChild("Humanoid"))
            end
            SaveConfiguration()
        end
    end
})

CreateToggleWithHotkey(RJR[L("Main")], {
    Title = L("High Jump"),
    Value = _G.jumpEnabled,
    Callback = function(state)
        _G.jumpEnabled = state
        if LocalPlayer.Character then
            local humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")
            if humanoid then
                if state then
                    bindHumanoid(humanoid)
                else
                    if humanoid.UseJumpPower then
                        humanoid.JumpPower = 50
                    else
                        humanoid.JumpHeight = 7.2
                    end
                    if stateConn then
                        stateConn:Disconnect()
                        stateConn = nil
                    end
                end
            end
        end
        SaveConfiguration()
    end
}, "jumpEnabled")
local Skyjump = { running = false, last = 0 }
function Skyjump.Reset(char)
    if not (char and getgc and getupvalues and setupvalue) then return end
    local sky = char:FindFirstChild("Skyjump")
    if not sky then return end
    if Skyjump.fnsSky ~= sky or #Skyjump.fns == 0 then
        Skyjump.fnsSky = sky
        Skyjump.fns = {}
        Skyjump.jumped = nil
        Skyjump.lastUseTbl = nil
        for _, fn in next, getgc() do
            if typeof(fn) == "function" then
                local ok, env = pcall(getfenv, fn)
                if ok and env and env.script == sky then
                    table.insert(Skyjump.fns, fn)
                end
            end
        end
    end
    for _, fn in ipairs(Skyjump.fns) do
        local hasLastUse = false
        for i, uv in next, getupvalues(fn) do
            if type(uv) == "table" and uv.LastUse ~= nil then
                uv.LastUse = 0
                Skyjump.lastUseTbl = uv
                hasLastUse = true
            elseif type(uv) == "number" and uv >= 5 and uv <= 100 then
                pcall(setupvalue, fn, i, 0)
            end
        end
        if hasLastUse and not Skyjump.jumped then
            Skyjump.jumped = fn
        end
    end
end
function Skyjump.DoJump()
    if not _G.InfiniteJump then return end
    local now = tick()
    if now - Skyjump.last < 0.05 then return end
    Skyjump.last = now
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp or hum.Health <= 0 or hum.Sit then return end
    Skyjump.Reset(char)
    pcall(function()
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
    end)
    if Skyjump.jumped then
        local before = Skyjump.lastUseTbl and Skyjump.lastUseTbl.LastUse
        pcall(Skyjump.jumped, { UserInputState = Enum.UserInputState.Begin })
        if Skyjump.lastUseTbl and before ~= Skyjump.lastUseTbl.LastUse then
            return
        end
    end
    local mult = 1.5
    pcall(function()
        local race = LocalPlayer:FindFirstChild("Data") and LocalPlayer.Data:FindFirstChild("Race")
        if race and race.Value == "Skypiea" then mult = 1.4 end
    end)
    local jp = 50
    if hum.UseJumpPower then
        jp = hum.JumpPower
    else
        jp = math.sqrt(math.max(hum.JumpHeight or 7.2, 0) * 2 * workspace.Gravity)
    end
    local vel = hrp.AssemblyLinearVelocity
    hrp.AssemblyLinearVelocity = Vector3.new(vel.X, math.max(jp * mult, 50), vel.Z)
    pcall(function()
        local energy = char:FindFirstChild("Energy")
        local cost = 15
        if energy and energy.Value >= cost then
            local remotes = ReplicatedStorage:FindFirstChild("Remotes")
            local commE = remotes and remotes:FindFirstChild("CommE")
            if commE then
                commE:FireServer("Dodge", "Geppo", cost, nil, workspace:GetServerTimeNow())
            end
            local skyEv = ReplicatedStorage:FindFirstChild("PlayerSkyJumped")
            if skyEv then skyEv:Fire() end
        end
    end)
end
ConnectTracked(UIS.JumpRequest, Skyjump.DoJump)
function Skyjump.StartLoop()
    if Skyjump.running then return end
    Skyjump.running = true
    SpawnTracked(function()
        while RuntimeAlive() and _G.InfiniteJump do
            pcall(Skyjump.Reset, LocalPlayer.Character)
            task.wait(0.1)
        end
        Skyjump.running = false
    end)
end
if _G.InfiniteJump then Skyjump.StartLoop() end
ConnectTracked(LocalPlayer.CharacterAdded, function()
    if _G.InfiniteJump then
        task.wait(1)
        Skyjump.StartLoop()
    end
end)
CreateToggleWithHotkey(RJR[L("Main")], {
    Title = L("Infinite Jump"),
    Value = _G.InfiniteJump,
    Callback = function(v)
        _G.InfiniteJump = v
        if v then Skyjump.StartLoop() end
        SaveConfiguration()
    end
}, "InfiniteJump")

local Noclip = {}
Noclip.conn = nil

function Noclip.Start()
    if Noclip.conn then return end
    Noclip.conn = true
    CharacterNoclipAcquire("Manual")
end

function Noclip.Stop()
    if not Noclip.conn then return end
    Noclip.conn = nil
    CharacterNoclipRelease("Manual")
end

if _G.Noclip then Noclip.Start() end
CreateToggleWithHotkey(RJR[L("Main")], {
    Title = L("Noclip"),
    Value = ConfigGet("Noclip"),
    Callback = Bind("Noclip", { Start = Noclip.Start, Stop = Noclip.Stop })
}, "Noclip")

local BoatNoclip = {}
BoatNoclip.gen = 0
BoatNoclip.boat = nil
BoatNoclip.saved = setmetatable({}, { __mode = "k" })

local function BoatNoclipStrip(part)
    if part:IsA("BasePart") and part.CanCollide then
        BoatNoclip.saved[part] = true
        part.CanCollide = false
    end
end

local function BoatNoclipClear()
    for part in pairs(BoatNoclip.saved) do
        BoatNoclip.saved[part] = nil
        if part.Parent then
            pcall(function()
                part.CanCollide = true
            end)
        end
    end
    BoatNoclip.boat = nil
end

local function BoatNoclipRiding()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local seat = hum and hum.SeatPart
    if not seat then return nil end
    local boats = Workspace:FindFirstChild("Boats")
    if not boats then return nil end
    for _, boat in ipairs(boats:GetChildren()) do
        if seat:IsDescendantOf(boat) then return boat end
    end
    return nil
end

local function BoatNoclipTick()
    local boat = BoatNoclipRiding()
    if boat ~= BoatNoclip.boat then
        BoatNoclipClear()
        BoatNoclip.boat = boat
    end
    if not boat then return end
    for _, d in ipairs(boat:GetDescendants()) do
        BoatNoclipStrip(d)
    end
    local char = LocalPlayer.Character
    if char then
        for _, d in ipairs(char:GetDescendants()) do
            BoatNoclipStrip(d)
        end
    end
end

function BoatNoclip.Start()
    BoatNoclip.gen = BoatNoclip.gen + 1
    local gen = BoatNoclip.gen
    SpawnTracked(function()
        while BoatNoclip.gen == gen do
            pcall(BoatNoclipTick)
            task.wait(0.1)
        end
    end)
end

function BoatNoclip.Stop()
    BoatNoclip.gen = BoatNoclip.gen + 1
    BoatNoclipClear()
end

if _G.BoatNoclip then BoatNoclip.Start() end
CreateToggleWithHotkey(RJR[L("Main")], {
    Title = L("Boat Noclip"),
    Value = ConfigGet("BoatNoclip"),
    Callback = Bind("BoatNoclip", { Start = BoatNoclip.Start, Stop = BoatNoclip.Stop })
}, "BoatNoclip")
do
    local FLY_MIN_SPEED, FLY_MAX_SPEED = 1, 10000
    local flySpeed = 50
    local FlyOn = false
    local FlyLoopConn = nil
    local FlyHoldConn = nil
    local FlyPanel = nil
    local FlySpeedBox = nil
    local FlyStartBtn = nil
    local FlyToggleWidget = nil
    local FlyControls = nil
    local flyAttachment, flyLv, flyAo
    local flyCharacter, flyHumanoid, flyRoot
    local flyLockedTracks, flyAnimateScript = {}, nil
    local FlyHidePanel

    local function FlyClampSpeed(v)
        v = math.floor(tonumber(v) or 50)
        if v < FLY_MIN_SPEED then v = FLY_MIN_SPEED end
        if v > FLY_MAX_SPEED then v = FLY_MAX_SPEED end
        return v
    end

    flySpeed = FlyClampSpeed(_G.FlySpeed)
    _G.FlySpeed = flySpeed

    local function FlyGetControls()
        if FlyControls then return FlyControls end
        pcall(function()
            local PlayerModule = require(LocalPlayer.PlayerScripts:WaitForChild("PlayerModule", 5))
            FlyControls = PlayerModule:GetControls()
        end)
        return FlyControls
    end

    local function FlySetSpeed(v)
        flySpeed = FlyClampSpeed(v)
        _G.FlySpeed = flySpeed
        if FlySpeedBox then FlySpeedBox.Text = tostring(flySpeed) end
        SaveConfiguration()
    end

    local function FlyStopHold()
        if FlyHoldConn then
            FlyHoldConn:Disconnect()
            FlyHoldConn = nil
        end
    end

    local function FlyClearPhysics()
        if flyAttachment then
            flyAttachment:Destroy()
            flyAttachment = nil
        end
        flyLv, flyAo = nil, nil
    end

    local function FlyLockPose()
        if not flyHumanoid or not flyCharacter then return end
        flyAnimateScript = flyCharacter:FindFirstChild("Animate")
        if flyAnimateScript then
            flyAnimateScript.Disabled = true
        end
        flyLockedTracks = {}
        for _, track in ipairs(flyHumanoid:GetPlayingAnimationTracks()) do
            track:AdjustSpeed(0)
            table.insert(flyLockedTracks, track)
        end
    end

    local function FlyUnlockPose()
        for _, track in ipairs(flyLockedTracks) do
            if track then
                pcall(function() track:AdjustSpeed(1) end)
            end
        end
        flyLockedTracks = {}
        if flyAnimateScript then
            flyAnimateScript.Disabled = false
            flyAnimateScript = nil
        elseif flyCharacter then
            local a = flyCharacter:FindFirstChild("Animate")
            if a then a.Disabled = false end
        end
    end

    local function FlyKeepPoseLocked()
        if not FlyOn or not flyHumanoid then return end
        for _, track in ipairs(flyHumanoid:GetPlayingAnimationTracks()) do
            if track.Speed ~= 0 then
                track:AdjustSpeed(0)
            end
        end
    end

    local function FlySetupPhysics()
        flyCharacter = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        flyHumanoid = flyCharacter:WaitForChild("Humanoid")
        flyRoot = flyCharacter:WaitForChild("HumanoidRootPart")

        FlyClearPhysics()
        if not FlyOn then return end

        FlyLockPose()
        flyHumanoid.PlatformStand = true

        flyAttachment = Instance.new("Attachment")
        flyAttachment.Parent = flyRoot

        flyLv = Instance.new("LinearVelocity")
        flyLv.MaxForce = 9e9
        flyLv.VectorVelocity = Vector3.zero
        flyLv.Attachment0 = flyAttachment
        flyLv.RelativeTo = Enum.ActuatorRelativeTo.World
        flyLv.Parent = flyAttachment

        flyAo = Instance.new("AlignOrientation")
        flyAo.MaxTorque = 9e9
        flyAo.Responsiveness = 200
        flyAo.Mode = Enum.OrientationAlignmentMode.OneAttachment
        flyAo.Attachment0 = flyAttachment
        flyAo.Parent = flyAttachment
    end

    local function FlyBindLoop()
        if FlyLoopConn then return end
        local controls = FlyGetControls()
        if not controls then return end
        FlyLoopConn = ConnectTracked(RunService.RenderStepped, function()
    if not RuntimeAlive() then return end
            if not FlyOn or not flyRoot or not flyLv or not flyAo or not workspace.CurrentCamera then
                return
            end
            FlyKeepPoseLocked()

            local cam = workspace.CurrentCamera
            local moveVector = controls:GetMoveVector()
            local direction = Vector3.zero

            if moveVector.Magnitude > 0 then
                local rawDirection = (cam.CFrame.LookVector * -moveVector.Z) + (cam.CFrame.RightVector * moveVector.X)
                if rawDirection.Magnitude > 0.001 then
                    direction = rawDirection.Unit
                end
            end

            if direction.Magnitude > 0 then
                local exactSpeed = math.floor(flySpeed * 1000) / 1000
                local targetVelocity = direction * exactSpeed
                flyLv.VectorVelocity = targetVelocity
                flyRoot.AssemblyLinearVelocity = targetVelocity
            else
                flyLv.VectorVelocity = Vector3.zero
                flyRoot.AssemblyLinearVelocity = Vector3.zero
            end

            flyAo.CFrame = cam.CFrame
        end)
    end

    local function FlySyncButtonText()
        if FlyStartBtn then
            FlyStartBtn.Text = FlyOn and L("Stop") or L("Start")
        end
    end

    local function FlyStart()
        if FlyOn then return end
        FlyOn = true
        FlySetupPhysics()
        FlyBindLoop()
        FlySyncButtonText()
    end

    local function FlyStop()
        if not FlyOn then return end
        FlyOn = false
        if FlyLoopConn then
            FlyLoopConn:Disconnect()
            FlyLoopConn = nil
        end
        if flyHumanoid then
            pcall(function() flyHumanoid.PlatformStand = false end)
        end
        FlyClearPhysics()
        FlyUnlockPose()
        FlySyncButtonText()
    end

    local function FlyDestroyPanel()
        FlyStopHold()
        if FlyPanel then
            FlyPanel:Destroy()
            FlyPanel = nil
        end
        FlySpeedBox = nil
        FlyStartBtn = nil
    end

    function FlyBuildPanel()
        if FlyPanel then return end
        local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
        local existing = PlayerGui:FindFirstChild("RJRFly")
        if existing then existing:Destroy() end

        local m = Instance.new("ScreenGui")
        local f = Instance.new("Frame")
        local u = Instance.new("TextButton")
        local d = Instance.new("TextButton")
        local o = Instance.new("TextButton")
        local t = Instance.new("TextLabel")
        local p = Instance.new("TextButton")
        local s = Instance.new("TextBox")
        local n = Instance.new("TextButton")
        local c = Instance.new("TextButton")
        local h = Instance.new("TextButton")
        local h2 = Instance.new("TextButton")

        m.Name = "RJRFly"
        m.Parent = PlayerGui
        m.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        m.ResetOnSpawn = false

        f.Parent = m
        f.BackgroundColor3 = Color3.fromRGB(163, 255, 137)
        f.BorderColor3 = Color3.fromRGB(103, 221, 213)
        f.Position = UDim2.new(0.100320168, 0, 0.379746825, 0)
        f.Size = UDim2.new(0, 190, 0, 57)
        f.Active = true
        f.Draggable = true

        local function b(x, y, z, q)
            x.Name = y
            x.Parent = f
            x.Position = z
            x.Size = q
            x.Font = Enum.Font.SourceSans
            x.Text = y
            x.TextColor3 = Color3.fromRGB(0, 0, 0)
            x.TextSize = 14
            x.TextScaled = true
            x.TextWrapped = true
        end

        b(u, "↑", UDim2.new(0, 0, 0, 0), UDim2.new(0, 44, 0, 28))
        u.BackgroundColor3 = Color3.fromRGB(79, 255, 152)
        u.Text = L("Speed Up")

        b(d, "↓", UDim2.new(0, 0, 0.491228074, 0), UDim2.new(0, 44, 0, 28))
        d.BackgroundColor3 = Color3.fromRGB(215, 255, 121)
        d.Text = L("Slow Down")

        o.Name = "onoff"
        o.Parent = f
        o.BackgroundColor3 = Color3.fromRGB(255, 249, 74)
        o.Position = UDim2.new(0.702823281, 0, 0.491228074, 0)
        o.Size = UDim2.new(0, 56, 0, 28)
        o.Font = Enum.Font.SourceSans
        o.Text = L("Start")
        o.TextColor3 = Color3.fromRGB(0, 0, 0)
        o.TextScaled = true
        o.TextSize = 14
        o.TextWrapped = true

        b(p, "plus", UDim2.new(0.231578946, 0, 0, 0), UDim2.new(0, 45, 0, 28))
        p.BackgroundColor3 = Color3.fromRGB(133, 145, 255)
        p.Text = "+5"

        s.Parent = f
        s.Name = "speed"
        s.BackgroundColor3 = Color3.fromRGB(255, 85, 0)
        s.Position = UDim2.new(0.468421042, 0, 0.491228074, 0)
        s.Size = UDim2.new(0, 44, 0, 28)
        s.Font = Enum.Font.SourceSans
        s.Text = tostring(flySpeed)
        s.TextColor3 = Color3.fromRGB(0, 0, 0)
        s.TextScaled = true
        s.TextSize = 14
        s.TextWrapped = true
        s.ClearTextOnFocus = false
        s.TextEditable = true
        s.PlaceholderText = "1-10000"

        b(n, "mine", UDim2.new(0.231578946, 0, 0.491228074, 0), UDim2.new(0, 45, 0, 29))
        n.BackgroundColor3 = Color3.fromRGB(123, 255, 247)
        n.Text = "-5"

        t.Parent = f
        t.BackgroundColor3 = Color3.fromRGB(242, 60, 255)
        t.Position = UDim2.new(0.469327301, 0, 0, 0)
        t.Size = UDim2.new(0, 100, 0, 28)
        t.Font = Enum.Font.SourceSans
        t.Text = "NIDAL FLY"
        t.TextColor3 = Color3.fromRGB(0, 0, 0)
        t.TextScaled = true
        t.TextSize = 14
        t.TextWrapped = true

        c.Name = "Close"
        c.Parent = f
        c.BackgroundColor3 = Color3.fromRGB(225, 25, 0)
        c.Font = Enum.Font.SourceSans
        c.Size = UDim2.new(0, 45, 0, 28)
        c.Text = L("Close")
        c.TextSize = 30
        c.Position = UDim2.new(0, 0, -1, 27)

        h.Name = "minimize"
        h.Parent = f
        h.BackgroundColor3 = Color3.fromRGB(192, 150, 230)
        h.Font = Enum.Font.SourceSans
        h.Size = UDim2.new(0, 45, 0, 28)
        h.Text = L("Hide")
        h.TextSize = 30
        h.Position = UDim2.new(0, 44, -1, 27)

        h2.Name = "minimize2"
        h2.Parent = f
        h2.BackgroundColor3 = Color3.fromRGB(192, 150, 230)
        h2.Font = Enum.Font.SourceSans
        h2.Size = UDim2.new(0, 45, 0, 28)
        h2.Text = L("Show")
        h2.TextSize = 30
        h2.Position = UDim2.new(0, 44, -1, 57)
        h2.Visible = false

        FlyPanel, FlySpeedBox, FlyStartBtn = m, s, o
        FlySyncButtonText()

        o.MouseButton1Click:Connect(function()
            if FlyOn then
                FlyStop()
            else
                FlyStart()
            end
        end)

        p.MouseButton1Click:Connect(function()
            FlySetSpeed(flySpeed + 5)
        end)

        n.MouseButton1Click:Connect(function()
            FlySetSpeed(flySpeed - 5)
        end)

        local function startHold(delta)
            FlyStopHold()
            FlySetSpeed(flySpeed + delta)
            FlyHoldConn = ConnectTracked(RunService.Heartbeat, function()
                FlySetSpeed(flySpeed + delta)
            end)
        end

        u.MouseButton1Down:Connect(function() startHold(1) end)
        u.MouseButton1Up:Connect(FlyStopHold)
        u.MouseLeave:Connect(FlyStopHold)

        d.MouseButton1Down:Connect(function() startHold(-1) end)
        d.MouseButton1Up:Connect(FlyStopHold)
        d.MouseLeave:Connect(FlyStopHold)

        s.FocusLost:Connect(function()
            if s.Text == "" then
                s.Text = tostring(flySpeed)
                return
            end
            local ns = tonumber(s.Text)
            if ns then
                FlySetSpeed(ns)
            else
                s.Text = tostring(flySpeed)
            end
        end)

        c.MouseButton1Click:Connect(function()
            if FlyToggleWidget and FlyToggleWidget.Set then
                pcall(function() FlyToggleWidget:Set(false) end)
            else
                FlyHidePanel()
            end
        end)

        h.MouseButton1Click:Connect(function()
            u.Visible = false
            d.Visible = false
            o.Visible = false
            p.Visible = false
            s.Visible = false
            n.Visible = false
            h.Visible = false
            h2.Visible = true
            f.BackgroundTransparency = 1
            c.Position = UDim2.new(0, 0, -1, 57)
        end)

        h2.MouseButton1Click:Connect(function()
            u.Visible = true
            d.Visible = true
            o.Visible = true
            p.Visible = true
            s.Visible = true
            n.Visible = true
            h.Visible = true
            h2.Visible = false
            f.BackgroundTransparency = 0
            c.Position = UDim2.new(0, 0, -1, 27)
        end)
    end

    local function FlyShowPanel()
        FlyBuildPanel()
    end

    function FlyHidePanel()
        FlyStop()
        FlyDestroyPanel()
    end

    ConnectTracked(LocalPlayer.CharacterAdded, function()
        task.wait(0.15)
        flyCharacter = LocalPlayer.Character
        flyHumanoid = flyCharacter and flyCharacter:FindFirstChildOfClass("Humanoid")
        flyRoot = flyCharacter and flyCharacter:FindFirstChild("HumanoidRootPart")
        if FlyOn then
            FlySetupPhysics()
        end
    end)

    FlyToggleWidget = CreateToggleWithHotkey(RJR[L("Main")], {
        Title = L("Fly"),
        Icon = "wind",
        Value = ConfigGet("Fly"),
        Callback = Bind("Fly", { Start = FlyShowPanel, Stop = FlyHidePanel })
    }, "Fly")
    if _G.Fly then
        FlyShowPanel()
    end
end
CreateToggleWithHotkey(RJR["ESP"], {
    Title = L("ESP Toggle"),
    Value = ConfigGet("ESPEnabled"),
    Callback = Bind("ESPEnabled", { Start = EnableESP, Stop = DisableESP })
}, "ESPEnabled")
CreateToggleWithHotkey(RJR["ESP"], {
    Title = L("Show Player Name"),
    Value = ConfigGet("ESP_Name"),
    Callback = Bind("ESP_Name")
}, "ESP_Name")
CreateToggleWithHotkey(RJR["ESP"], {
    Title = L("Show Player Level"),
    Value = ConfigGet("ESP_Level"),
    Callback = Bind("ESP_Level")
}, "ESP_Level")
CreateToggleWithHotkey(RJR["ESP"], {
    Title = L("Show Bounty"),
    Value = ConfigGet("ESP_Bounty"),
    Callback = Bind("ESP_Bounty")
}, "ESP_Bounty")
CreateToggleWithHotkey(RJR["ESP"], {
    Title = L("Show Fruit"),
    Value = ConfigGet("ESP_Fruit"),
    Callback = Bind("ESP_Fruit")
}, "ESP_Fruit")
CreateToggleWithHotkey(RJR["ESP"], {
    Title = L("Show Distance"),
    Value = ConfigGet("ESP_Distance"),
    Callback = Bind("ESP_Distance")
}, "ESP_Distance")
CreateToggleWithHotkey(RJR["ESP"], {
    Title = L("Show HP"),
    Value = ConfigGet("ESP_HP"),
    Callback = Bind("ESP_HP")
}, "ESP_HP")
CreateToggleWithHotkey(RJR["ESP"], {
    Title = L("Highlight Players"),
    Value = ConfigGet("ESP_Highlight"),
    Callback = Bind("ESP_Highlight")
}, "ESP_Highlight")
local function SaveHexColor(key, color)
    _G[key] = string.format("%02X%02X%02X",
        math.floor(color.R * 255 + 0.5),
        math.floor(color.G * 255 + 0.5),
        math.floor(color.B * 255 + 0.5))
    SaveConfiguration()
end
RJR["ESP"]:Colorpicker({
    Title = L("Highlight Color"),
    Default = hexToColor3(_G.ESP_HighlightColor),
    Transparency = 0,
    Callback = function(color)
        SaveHexColor("ESP_HighlightColor", color)
    end
})
RJR["ESP"]:Divider()
RJR["ESP"]:Dropdown(LDropdown({
    Title = L("ESP Layout"),
    Values = {"Classic", "HP Bar Style"},
    Value = NormalizeLayout(ConfigGet("ESP_Layout")),
    Callback = Bind("ESP_Layout")
}))
CreateToggleWithHotkey(RJR["ESP"], {
    Title = L("Show Player Avatar"),
    Value = ConfigGet("ESP_Avatar"),
    Callback = Bind("ESP_Avatar")
}, "ESP_Avatar")
RJR["ESP"]:Dropdown(LDropdown({
    Title = L("Avatar Position"),
    Values = {"Left", "Right"},
    Value = ConfigGet("ESP_AvatarSide"),
    Callback = Bind("ESP_AvatarSide")
}))
RJR["ESP"]:Colorpicker({
    Title = L("Name Color"),
    Default = hexToColor3(_G.ESP_NameColor),
    Callback = function(color)
        SaveHexColor("ESP_NameColor", color)
    end
})
RJR["ESP"]:Colorpicker({
    Title = L("Level Color"),
    Default = hexToColor3(_G.ESP_LevelColor),
    Callback = function(color)
        SaveHexColor("ESP_LevelColor", color)
    end
})
RJR["ESP"]:Colorpicker({
    Title = L("Bounty Color"),
    Default = hexToColor3(_G.ESP_BountyColor),
    Callback = function(color)
        SaveHexColor("ESP_BountyColor", color)
    end
})
RJR["ESP"]:Colorpicker({
    Title = L("Fruit Color"),
    Default = hexToColor3(_G.ESP_FruitColor),
    Callback = function(color)
        SaveHexColor("ESP_FruitColor", color)
    end
})
RJR["ESP"]:Colorpicker({
    Title = L("Distance Color"),
    Default = hexToColor3(_G.ESP_DistanceColor),
    Callback = function(color)
        SaveHexColor("ESP_DistanceColor", color)
    end
})
RJR["ESP"]:Colorpicker({
    Title = L("HP Color"),
    Default = hexToColor3(_G.ESP_HPColor),
    Callback = function(color)
        SaveHexColor("ESP_HPColor", color)
    end
})
RJR["ESP"]:Slider({
    Title = L("ESP Text Size"),
    Value = {
        Min = 8,
        Max = 32,
        Default = ConfigGet("ESP_TextSize")
    },
    Callback = Bind("ESP_TextSize")
})

local function ApplyCameraZoom()
    if _G.currentZoom and _G.currentZoom > 0 then
        LocalPlayer.CameraMaxZoomDistance = _G.currentZoom
        LocalPlayer.CameraMinZoomDistance = 0.5
    else
        LocalPlayer.CameraMaxZoomDistance = 128
        LocalPlayer.CameraMinZoomDistance = 0.5
    end
end

ConnectTracked(LocalPlayer.CharacterAdded, function()
    task.wait(1)
    ApplyCameraZoom()
end)

SpawnTracked(function()
    task.wait(0.5)
    ApplyCameraZoom()
end)

local DodgeNoCooldownRunning = false
local function DodgeNoCooldown()
    if _G.DodgeNoCooldown and not DodgeNoCooldownRunning then
        DodgeNoCooldownRunning = true
        SpawnTracked(function()
            if not getgc or not getupvalues or not setupvalue then DodgeNoCooldownRunning = false; return end

            for i,v in next, getgc() do
                local char = LocalPlayer.Character
                if char and char:FindFirstChild("Dodge") then
                    if typeof(v) == "function" and getfenv(v).script == char.Dodge then
                        for i2,v2 in next, getupvalues(v) do
                            if tostring(v2) == "0.4" then
                                SpawnTracked(function()
                                    repeat
                                        setupvalue(v,i2,0)
                                        task.wait(0.1)
                                    until not _G.DodgeNoCooldown
                                    DodgeNoCooldownRunning = false
                                end)
                            end
                        end
                    end
                end
            end
        end)
    end
end

if _G.DodgeNoCooldown then DodgeNoCooldown() end

ConnectTracked(LocalPlayer.CharacterAdded, function()
    if _G.DodgeNoCooldown then
        task.wait(1)
        DodgeNoCooldown()
    end
end)

local DashConnection = nil
local function ManageDashLength()
    if _G.DashLengthEnabled then
        if DashConnection then task.cancel(DashConnection) end
        DashConnection = SpawnTracked(function()
            while RuntimeAlive() and _G.DashLengthEnabled do
                task.wait(0.1)
                local character = LocalPlayer.Character
                if character then
                    local currentValue = character:GetAttribute("DashLength")
                    if currentValue ~= _G.DashLength then
                        character:SetAttribute("DashLength", _G.DashLength)
                        character:SetAttribute("DashLengthAir", _G.DashLength)
                    end
                end
            end
        end)
    else
        if DashConnection then
            local character = LocalPlayer.Character
            if character then
                character:SetAttribute("DashLength", 1)
                character:SetAttribute("DashLengthAir", 1)
            end
            task.cancel(DashConnection)
            DashConnection = nil
        end
    end
end
if _G.DashLengthEnabled then ManageDashLength() end

local lavaConnection = nil

local function CheckAndDestroyLava(v)
    if not v then return end
    local name = v.Name
    if name == "Lava" then
        pcall(function() v:Destroy() end)
    elseif name == "LavaParts" then
        local parent = v.Parent
        if parent then
            local pName = parent.Name
            if (pName == "CircleIsland" or pName == "GhostShipInterior") then
                 local grandParent = parent.Parent
                 if grandParent and grandParent.Name == "Map" then
                     pcall(function() v:Destroy() end)
                 end
            end
        end
    end
end

local function StartRemoveLava()
    -- Scan across multiple frames to avoid blocking startup while traversing the Workspace.
    SpawnTracked(function()
        for _, root in ipairs({ Workspace, ReplicatedStorage }) do
            local ok, list = pcall(function() return root:GetDescendants() end)
            if ok then
                for i = 1, #list do
                    local v = list[i]
                    local n = v.Name
                    if n == "Lava" or n == "LavaParts" then
                        CheckAndDestroyLava(v)
                    end
                    if i % 4000 == 0 then task.wait() end
                end
            end
            task.wait()
        end
    end)
end

local function StopRemoveLava()
    if lavaConnection then
        lavaConnection:Disconnect()
        lavaConnection = nil
    end
end

local function DoRemoveFog()
    pcall(function()
        local lightingService = game:GetService("Lighting")
        if lightingService:FindFirstChild("LightingLayers") then lightingService.LightingLayers:Destroy() end
        if lightingService:FindFirstChild("Sky") then lightingService.Sky:Destroy() end
        lightingService.FogEnd = 9000000000
    end)
end

if _G.RemoveLava then StartRemoveLava() end
if _G.RemoveFog then DoRemoveFog() end

local walkOnWaterConn = nil
local function StartWalkOnWater()
    if walkOnWaterConn then return end
    walkOnWaterConn = SpawnTracked(function()
        while RuntimeAlive() do
            task.wait(0.2)
            if not _G.WalkOnWater then break end
            pcall(function()
                local waterBase = Workspace:FindFirstChild("Map") and Workspace.Map:FindFirstChild("WaterBase-Plane")
                if waterBase then
                    waterBase.Size = Vector3.new(1000, 112, 1000)
                end
            end)
        end
    end)
end

local function StopWalkOnWater()
    _G.WalkOnWater = false
    pcall(function()
        local waterBase = Workspace:FindFirstChild("Map") and Workspace.Map:FindFirstChild("WaterBase-Plane")
        if waterBase then
            waterBase.Size = Vector3.new(1000, 80, 1000)
        end
    end)
end

if _G.WalkOnWater then StartWalkOnWater() end

local waterRemoverConn = nil

local function WaterRemoveTick()
    pcall(function()
        local map = Workspace:FindFirstChild("Map")
        local waterBase = map and map:FindFirstChild("WaterBase-Plane")
        if waterBase then
            waterBase:Destroy()
        end
    end)
end

local function StartRemoveWater()
    if waterRemoverConn then return end
    WaterRemoveTick()
    waterRemoverConn = SpawnTracked(function()
        while RuntimeAlive() and _G.RemoveWater do
            task.wait(5)
            if not _G.RemoveWater then break end
            WaterRemoveTick()
        end
        waterRemoverConn = nil
    end)
end

local function StopRemoveWater()
    _G.RemoveWater = false
end

if _G.RemoveWater then StartRemoveWater() end

local CLICK_JUMP_DISTANCE = 300
local clickJumpConn = nil

local function ClickJumpDo()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return end

    local cam = Workspace.CurrentCamera
    if not cam then return end

    local ok, ray = pcall(function()
        return cam:ViewportPointToRay(UIS:GetMouseLocation().X, UIS:GetMouseLocation().Y)
    end)
    if not ok or not ray then return end

    local dir = ray.Direction
    if dir.Magnitude < 0.0001 then return end
    dir = dir.Unit

    pcall(function()
        for _, part in ipairs(char:GetChildren()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end)

    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    hrp.CFrame = CFrame.new(hrp.Position + dir * CLICK_JUMP_DISTANCE)
end

local function StartClickJump()
    if clickJumpConn then return end
    clickJumpConn = ConnectTracked(UIS.InputBegan, function(input, gameProcessed)
        if gameProcessed then return end
        if not _G.ClickJump then return end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
        pcall(ClickJumpDo)
    end)
end

local function StopClickJump()
    if clickJumpConn then
        clickJumpConn:Disconnect()
        clickJumpConn = nil
    end
end

if _G.ClickJump then StartClickJump() end


RJR[L("Misc")]:Slider({
    Title = L("Camera Zoom"),
    Value = {
        Min = 1,
        Max = 10000,
        Default = _G.currentZoom or 128
    },
    Callback = function(value)
        _G.currentZoom = value
        ApplyCameraZoom()
        SaveConfiguration()
    end
})

CreateToggleWithHotkey(RJR[L("Misc")], {
    Title = L("Dodge No Cooldown"),
    Value = _G.DodgeNoCooldown,
    Callback = function(v)
        _G.DodgeNoCooldown = v
        if v then DodgeNoCooldown() end
        SaveConfiguration()
    end
}, "DodgeNoCooldown")

CreateToggleWithHotkey(RJR[L("Misc")], {
    Title = L("Dash Length Toggle"),
    Value = _G.DashLengthEnabled,
    Callback = function(state)
        _G.DashLengthEnabled = state
        ManageDashLength()
        SaveConfiguration()
    end
}, "DashLengthEnabled")

RJR[L("Misc")]:Slider({
    Title = L("Dash Length"),
    Value = {
        Min = 20,
        Max = 300,
        Default = _G.DashLength or 50
    },
    Callback = function(value)
        _G.DashLength = value
        if _G.DashLengthEnabled then ManageDashLength() end
        SaveConfiguration()
    end
})

RJR[L("Misc")]:Button({
    Title = L("Reduce Graphics"),
    Icon = "monitor",
    Callback = function()
        pcall(function()
            for _, descendant in pairs(game:GetDescendants()) do
                if descendant:IsA("Part") or descendant:IsA("Union") or descendant:IsA("CornerWedgePart") or descendant:IsA("TrussPart") then
                    descendant.Material = "Plastic"
                    descendant.Reflectance = 0
                elseif descendant:IsA("Decal") or descendant:IsA("Texture") then
                    descendant.Transparency = 1
                elseif descendant:IsA("ParticleEmitter") or descendant:IsA("Trail") then
                    descendant.Lifetime = NumberRange.new(0)
                elseif descendant:IsA("Explosion") then
                    descendant.BlastPressure = 1
                    descendant.BlastRadius = 1
                elseif descendant:IsA("Fire") or descendant:IsA("SpotLight") or descendant:IsA("Smoke") then
                    descendant.Enabled = false
                end
            end
        end)
    end
})

CreateToggleWithHotkey(RJR[L("Misc")], {
    Title = L("Remove Lava (rejoin to restore)"),
    Value = ConfigGet("RemoveLava"),
    Callback = Bind("RemoveLava", { Start = StartRemoveLava, Stop = StopRemoveLava })
}, "RemoveLava")

CreateToggleWithHotkey(RJR[L("Misc")], {
    Title = L("Remove Fog (rejoin to restore)"),
    Value = ConfigGet("RemoveFog"),
    Callback = Bind("RemoveFog", function(v)
        if v then DoRemoveFog() end
    end)
}, "RemoveFog")

CreateToggleWithHotkey(RJR[L("Misc")], {
    Title = L("Walk on Water"),
    Value = ConfigGet("WalkOnWater"),
    Callback = Bind("WalkOnWater", { Start = StartWalkOnWater, Stop = StopWalkOnWater })
}, "WalkOnWater")

CreateToggleWithHotkey(RJR[L("Misc")], {
    Title = L("Remove Water Surface"),
    Value = ConfigGet("RemoveWater"),
    Callback = Bind("RemoveWater", { Start = StartRemoveWater, Stop = StopRemoveWater })
}, "RemoveWater")

CreateToggleWithHotkey(RJR[L("Misc")], {
    Title = L("Unlock FPS (PC only)"),
    Value = false,
    Callback = function(v)
        if v and setfpscap then
            setfpscap(999)
        end
    end
}, "UnlockFPS")

CreateToggleWithHotkey(RJR[L("Misc")], {
    Title = L("Left-Click Dash"),
    Value = ConfigGet("ClickJump"),
    Callback = Bind("ClickJump", { Start = StartClickJump, Stop = StopClickJump })
}, "ClickJump")

RJR[L("Shop")]:Button({
    Title = L("Reset Stats"),
    Icon = "refresh-cw",
    Callback = function()
        local args = {
            "BlackbeardReward",
            "Refund",
            "2"
        }
        game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(args))
    end
})
RJR[L("Shop")]:Button({
    Title = L("Reroll Race"),
    Icon = "shuffle",
    Callback = function()
        local args = {
            "BlackbeardReward",
            "Reroll",
            "2"
        }
        game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(args))
    end
})
RJR[L("Shop")]:Button({
    Title = L("Join Pirates"),
    Icon = "anchor",
    Callback = function()
        local args = {
            "SetTeam",
            "Pirates"
        }
        game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(args))
    end
})
RJR[L("Shop")]:Button({
    Title = L("Join Marines"),
    Icon = "shield",
    Callback = function()
        local args = {
            "SetTeam",
            "Marines"
        }
        game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(args))
    end
})
RJR[L("Shop")]:Button({
    Title = L("Change to Ghoul"),
    Icon = "moon",
    Callback = function()
        local args = {"Ectoplasm", "Change", 4}
        game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(args))
    end
})
RJR[L("Shop")]:Button({
    Title = L("Change to Cyborg"),
    Icon = "cpu",
    Callback = function()
        local args = {"CyborgTrainer", "Buy"}
        game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(args))
    end
})

pcall(function() Window:SelectTab(RJR[L("Main")].Index) end)



RJR[L("Server")]:Button({
    Title = L("Rejoin Server"),
    Callback = function()
        local args = {
            "teleport",
            game.JobId
        }
        game:GetService("ReplicatedStorage"):WaitForChild("__ServerBrowser"):InvokeServer(unpack(args))
    end
})

local function FormatNumber(n)
    local s = tostring(math.floor(tonumber(n) or 0))
    local left, num, right = s:match("^([^%d]*%d)(%d*)(.-)$")
    return left .. (num:reverse():gsub("(%d%d%d)", "%1,"):reverse()) .. right
end

local function ApplyPlayerRange(label)
    _G.HopPlayerRange = label
    local minPlayers, maxPlayers = label:match("(%d+)%-(%d+)")
    if minPlayers and maxPlayers then
        _G.HopMinPlayers = tonumber(minPlayers)
        _G.HopMaxPlayers = tonumber(maxPlayers)
        return
    end
    _G.HopMinPlayers = 1
    _G.HopMaxPlayers = 12
end

local function ApplyBountyRange(label)
    _G.HopBountyRange = label
    local minOnly = label:match("^>([%d%.]+[Mm]?)$")
    if minOnly then
        local num, unit = minOnly:match("([%d%.]+)([Mm]?)")
        local value = tonumber(num) or 0
        if unit and unit:lower() == "m" then value = value * 1000000 end
        _G.HopMinBounty = value + 1
        _G.HopMaxBounty = 999999999
        return
    end
    _G.HopMinBounty = 0
    _G.HopMaxBounty = 999999999
end

local function ParseServerInfo(text)
    if type(text) ~= "string" or text == "" then return nil end
    local region = text:match("Region:%s*(.-)%s*%-%s*Players:")
    local cur, max = text:match("Players:%s*(%d+)%s*/%s*(%d+)")
    local bt = text:match("Bounty:%s*([%d,]+)")
    if not cur or not max or not bt then return nil end
    local bounty = tonumber((bt:gsub(",", "")))
    if not bounty then return nil end
    return { Region = region or "Unknown", Players = tonumber(cur), MaxPlayers = tonumber(max), Bounty = bounty }
end

local function IsServerAllowed(info)
    if not info then return false end
    if info.Players < _G.HopMinPlayers or info.Players > _G.HopMaxPlayers then return false end
    if info.Bounty < _G.HopMinBounty or info.Bounty > _G.HopMaxBounty then return false end
    return true
end

ApplyPlayerRange(_G.HopPlayerRange)
ApplyBountyRange(_G.HopBountyRange)

local ServerHopCache = { List = nil, Fetching = false }

local function FetchServerList(timeout)
    local browser = ReplicatedStorage:FindFirstChild("__ServerBrowser")
    if not browser then return nil end
    local servers = {}
    local pending = 0
    for page = 1, 100 do
        pending = pending + 1
        task.delay(page * 0.02, function()
            local ok, result = pcall(function()
                return browser:InvokeServer(page)
            end)
            if not ok then
                local tries = 0
                repeat
                    task.wait(0.5)
                    tries = tries + 1
                    ok, result = pcall(function()
                        return browser:InvokeServer(page)
                    end)
                until ok or tries >= 2
            end
            if ok and type(result) == "table" then
                for job, info in pairs(result) do
                    if type(info) == "table" then
                        servers[job] = {
                            Region = tostring(info.Region or "Unknown"),
                            Count = tonumber(info.Count) or 0,
                            Bounty = tonumber(info.Bounty) or 0,
                        }
                    end
                end
            end
            pending = pending - 1
        end)
    end
    local deadline = tick() + (timeout or 20)
    while pending > 0 and tick() < deadline do
        task.wait(0.1)
    end
    return servers
end

local function GetServerList()
    if ServerHopCache.List then
        return ServerHopCache.List
    end
    if ServerHopCache.Fetching then
        local deadline = tick() + 25
        while ServerHopCache.Fetching and tick() < deadline do
            task.wait(0.1)
        end
        return ServerHopCache.List
    end
    ServerHopCache.Fetching = true
    local ok, servers = pcall(FetchServerList, 20)
    ServerHopCache.Fetching = false
    if ok and type(servers) == "table" and next(servers) ~= nil then
        ServerHopCache.List = servers
    end
    return ServerHopCache.List
end

local function MatchServerInfo(info)
    if not info then return false end
    local regionFilter = tostring(_G.ServerRegion or ""):lower()
    if regionFilter ~= "" then
        local region = tostring(info.Region or ""):lower()
        if not region:find(regionFilter, 1, true) then return false end
    end
    local count = tonumber(info.Count) or 0
    if count < _G.HopMinPlayers or count > _G.HopMaxPlayers then return false end
    local bounty = tonumber(info.Bounty) or 0
    if bounty < _G.HopMinBounty or bounty > _G.HopMaxBounty then return false end
    return true
end

local function PickServer(servers)
    if type(servers) ~= "table" then return nil end
    local currentJob = game.JobId
    local matches = {}
    for job, info in pairs(servers) do
        if job ~= currentJob and MatchServerInfo(info) then
            table.insert(matches, {
                Job = job,
                Region = info.Region,
                Count = info.Count,
                Bounty = info.Bounty,
            })
        end
    end
    if #matches == 0 then return nil end
    return matches[math.random(1, #matches)]
end

local function LegacyServerHop()
    local PlayerGui = LocalPlayer.PlayerGui
    if not PlayerGui:FindFirstChild("ServerBrowser") then return false end

    PlayerGui.ServerBrowser.Enabled = true
    task.wait(0.1)

    local Filters = PlayerGui.ServerBrowser.Frame:FindFirstChild("Filters")
    local SearchRegion = Filters and Filters:FindFirstChild("SearchRegion")
    local TextBox = SearchRegion and SearchRegion:FindFirstChild("TextBox")
    if not TextBox then return false end

    TextBox.Text = _G.ServerRegion

    local Full = Filters and Filters:FindFirstChild("Full")
    local FullCheck = Full and Full:FindFirstChild("Check")
    if FullCheck then
        FullCheck.Text = "\226\156\148\239\184\143"
        task.wait(0.1)
    end

    local ScrollingFrame = PlayerGui.ServerBrowser.Frame.ScrollingFrame
    local FakeScroll = PlayerGui.ServerBrowser.Frame.FakeScroll
    local Inside = FakeScroll.Inside

    SpawnTracked(function()
        while getgenv().IsServerHopping do
            ScrollingFrame.CanvasPosition = Vector2.new(0, math.random(100, 7000))
            task.wait(0.3)
        end
    end)

    task.wait()

    local currentJobId = game.JobId
    local ServerBrowserRemote = ReplicatedStorage:WaitForChild("__ServerBrowser")
    local passes = 0

    while getgenv().IsServerHopping and passes < 6 do
        passes = passes + 1
        for _, template in ipairs(Inside:GetChildren()) do
            if template.Name == "Template" then
                local joinButton = template:FindFirstChild("Join")
                local textLabel = template:FindFirstChild("TextLabel")
                local info = textLabel and ParseServerInfo(textLabel.Text)

                if joinButton and info and IsServerAllowed(info) then
                    local job = joinButton:GetAttribute("Job")
                    if job and tostring(job):find("-", 1, true) then
                        job = tostring(job)
                        if job ~= currentJobId then
                            WindUI:Notify({
                                Title = L("Matched Server"),
                                Content = L("Region: ") .. tostring(info.Region) .. "\n"
                                    .. L("Players: ") .. info.Players .. "/" .. info.MaxPlayers .. "\n"
                                    .. L("Bounty: ") .. FormatNumber(info.Bounty),
                                Icon = "wind",
                                Duration = 5
                            })

                            local success = pcall(function()
                                ServerBrowserRemote:InvokeServer("teleport", job)
                            end)
                            if not success then
                                pcall(function()
                                    ServerBrowserRemote:InvokeServer("teleport", job)
                                end)
                            end
                            task.wait(0.3)
                            return true
                        end
                    end
                end
            end
        end
        task.wait(3)
    end
    return false
end

RJR[L("Server")]:Dropdown({
    Title = L("Select Server Region"),
    Desc = L("Server region used when hopping"),
    Values = {"Oregon", "Florida", "Texas", "California", "Hong Kong", "Germany", "Brazil", "Singapore"},
    Value = _G.ServerRegion,
    Callback = function(v)
        _G.ServerRegion = v
        SaveConfiguration()
        WindUI:Notify({ Title = L("Region Settings"), Content = L("Switched to: ") .. v, Duration = 2 })
    end
})

RJR[L("Server")]:Dropdown({
    Title = L("Select Players"),
    Desc = L("Player-count range filter when hopping"),
    Values = {"1-12", "3-12", "5-12", "7-12", "9-12"},
    Value = _G.HopPlayerRange,
    Callback = function(v)
        ApplyPlayerRange(v)
        SaveConfiguration()
        WindUI:Notify({ Title = L("Players Setting"), Content = v .. " (" .. _G.HopMinPlayers .. "-" .. _G.HopMaxPlayers .. ")", Duration = 2 })
    end
})

RJR[L("Server")]:Dropdown(LDropdown({
    Title = L("Select Bounty"),
    Desc = L("Bounty range filter when hopping"),
    Values = {">3M", ">5M", ">10M", ">15M", ">25M", ">35M", ">50M"},
    Value = _G.HopBountyRange,
    Callback = function(v)
        ApplyBountyRange(v)
        SaveConfiguration()
        WindUI:Notify({ Title = L("Bounty Setting"), Content = L(v) .. " (" .. FormatNumber(_G.HopMinBounty) .. " - " .. FormatNumber(_G.HopMaxBounty) .. ")", Duration = 2 })
    end
}))

RJR[L("Server")]:Button({
    Title = L("Server Hop"),
    Icon = "wind",
    Callback = function()
        if getgenv().IsServerHopping == true then return end

        getgenv().IsServerHopping = true
        getgenv().ShuttingDown = true

        WindUI:Notify({
            Title = L("Auto Server Hop"),
            Content = L("Preparing server hop...") .. "\n\n"
                .. L("Region set to: ") .. _G.ServerRegion .. "\n"
                .. L("Players: ") .. _G.HopPlayerRange .. "\n"
                .. L("Bounty: ") .. _G.HopBountyRange,
            Icon = "wind",
            Duration = 10
        })

        SpawnTracked(function()
            local servers = GetServerList()
            local total = 0
            if type(servers) == "table" then
                for _ in pairs(servers) do total = total + 1 end
            end

            local target = PickServer(servers)

            if not target then
                if total > 0 then
                    getgenv().IsServerHopping = false
                    WindUI:Notify({
                        Title = L("Auto Server Hop"),
                        Content = L("No matching server found"),
                        Icon = "wind",
                        Duration = 10
                    })
                    return
                end

                if LegacyServerHop() then return end

                getgenv().IsServerHopping = false
                WindUI:Notify({
                    Title = L("Auto Server Hop"),
                    Content = L("Server hop failed") .. "\n\n" .. L("Please rejoin the game"),
                    Icon = "wind",
                    Duration = 10
                })
                return
            end

            WindUI:Notify({
                Title = L("Matched Server"),
                Content = L("Region: ") .. tostring(target.Region) .. "\n"
                    .. L("Players: ") .. target.Count .. "/" .. Players.MaxPlayers .. "\n"
                    .. L("Bounty: ") .. FormatNumber(target.Bounty),
                Icon = "wind",
                Duration = 5
            })

            local browser = ReplicatedStorage:FindFirstChild("__ServerBrowser")
            local ok = false
            if browser then
                ok = pcall(function()
                    browser:InvokeServer("teleport", target.Job)
                end)
            end
            if not ok then
                getgenv().IsServerHopping = false
                WindUI:Notify({
                    Title = L("Auto Server Hop"),
                    Content = L("Server hop failed") .. "\n\n" .. L("Please rejoin the game"),
                    Icon = "wind",
                    Duration = 10
                })
                return
            end
            task.wait(0.3)
        end)
    end
})

RJR[L("Server")]:Paragraph({
    Title = L("Server ID"),
    Desc = game.JobId,
    Buttons = {{
        Title = "Copy",
        Callback = function()
            setclipboard(game.JobId)
            WindUI:Notify({ Title = L("Copied"), Content = L("Current server ID copied"), Duration = 2 })
        end
    }}
})

RJR[L("Server")]:Input({
    Title = L("Enter Server ID"),
    Value = _G.JobId,
    Callback = function(value)
        _G.JobId = value
        SaveConfiguration()
    end
})

RJR[L("Server")]:Button({
    Title = L("Join Server ID"),
    Callback = function()
        if not _G.JobId or _G.JobId == "" then
            WindUI:Notify({ Title = L("Operation Failed"), Content = L("Please enter server ID first"), Duration = 2 })
            return
        end
        local args = {
            "teleport",
            _G.JobId
        }
        pcall(function()
            game:GetService("ReplicatedStorage"):WaitForChild("__ServerBrowser"):InvokeServer(unpack(args))
        end)
    end
})

local currentThemeName = WindUI:GetCurrentTheme()
local availableThemes = WindUI:GetThemes()
local themeList = {}
for themeName, _ in pairs(availableThemes) do
    table.insert(themeList, themeName)
end

RJR[L("Settings")]:Keybind({
    Title = L("Toggle Window Key"),
    Desc = L("Toggle window visibility"),
    Value = "G",
    Callback = function(v)
        Window:SetToggleKey(Enum.KeyCode[v])
    end
})

local function GetPlayerList()
    local playerList = {}
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            table.insert(playerList, player.Name)
        end
    end
    table.sort(playerList)
    return playerList
end

local MovementCollisionSnapshot = setmetatable({}, { __mode = "k" })

local function SetCollide()
    local character = LocalPlayer.Character
    if not character then return end
    for _, part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            local original = MovementCollisionSnapshot[part]
            if original ~= nil then
                part.CanCollide = original.CanCollide
                part.CanTouch = original.CanTouch
                part.CanQuery = original.CanQuery
                MovementCollisionSnapshot[part] = nil
            end
        end
    end
end

local function SetNoCollide()
    local character = LocalPlayer.Character
    if not character then return end
    for _, part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            if MovementCollisionSnapshot[part] == nil then
                MovementCollisionSnapshot[part] = {
                    CanCollide = part.CanCollide,
                    CanTouch = part.CanTouch,
                    CanQuery = part.CanQuery
                }
            end
            part.CanCollide = false
            part.CanTouch = true
            part.CanQuery = true
        end
    end
end

local ActiveTween = nil

local function GetTweenSpeed()
    local v = tonumber(_G.TweenSpeed)
    if not v then return 180 end
    if v < 0 then v = 0 end
    if v > 500 then v = 500 end
    return v
end

local function topos(Pos, Speed)
    if not LocalPlayer or not LocalPlayer.Character then return end
    local HRP = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    local Humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")
    if not HRP or not Humanoid then return end

    HRP.AssemblyLinearVelocity  = Vector3.zero
    HRP.AssemblyAngularVelocity = Vector3.zero
    Humanoid:ChangeState(Enum.HumanoidStateType.Physics)

    local Distance = (Pos.Position - HRP.Position).Magnitude

    Speed = tonumber(Speed) or 300
    if Speed < 1 then Speed = 1 end

    if ActiveTween then ActiveTween:Cancel() end

    local tween = game:GetService("TweenService"):Create(
        HRP,
        TweenInfo.new(math.max(Distance / Speed, 0.05), Enum.EasingStyle.Linear),
        {CFrame = Pos}
    )
    ActiveTween = tween

    local isActive = true
    SetNoCollide()
    tween.Completed:Connect(function()
        isActive = false
        if ActiveTween == tween and Humanoid and Humanoid.Parent then
            SetCollide()
            Humanoid:ChangeState(Enum.HumanoidStateType.Running)
        end
    end)

    tween:Play()
    SpawnTracked(function()
        while RuntimeAlive() and isActive and tween.PlaybackState == Enum.PlaybackState.Playing do
            SetNoCollide()
            task.wait(0.01)
        end
    end)

    task.delay(0.05, function()
        if ActiveTween == tween and tween.PlaybackState == Enum.PlaybackState.Playing
            and Humanoid and Humanoid.Parent then
            Humanoid:ChangeState(Enum.HumanoidStateType.Running)
        end
    end)
end

local function StopTween()
    if ActiveTween then
        ActiveTween:Cancel()
        ActiveTween = nil
    end
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local bodyClip = LocalPlayer.Character.HumanoidRootPart:FindFirstChild("BodyClip")
        if bodyClip then bodyClip:Destroy() end
    end
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Highlight") then
        LocalPlayer.Character.Highlight:Destroy()
    end
end

-- Auto Bonbon movement: approach only a clearly identified candy target nearby.
local BONBON_COMBAT_APPROACH_RANGE = 35
local BonbonRouteBusy = false
local function FindNearestBonbonTarget()
    local character = LocalPlayer.Character
    local myRoot = character and character:FindFirstChild("HumanoidRootPart")
    if not myRoot then return nil, nil, math.huge end

    local deliveryCombatObjective = HasActiveChristmasCombatObjective()
    local containers = {}
    local enemiesFolder = Workspace:FindFirstChild("Enemies")
    if enemiesFolder then table.insert(containers, enemiesFolder) end
    local worldOrigin = Workspace:FindFirstChild("_WorldOrigin")
    local worldEnemies = worldOrigin and worldOrigin:FindFirstChild("Enemies")
    if worldEnemies then table.insert(containers, worldEnemies) end
    local seen = {}
    local bestModel, bestRoot, bestDistance = nil, nil, math.huge

    local function considerModel(model, requireObjectiveMatch)
        if not model or not model:IsA("Model") or model == character or seen[model] then return end
        local validTarget
        if requireObjectiveMatch then
            validTarget = deliveryCombatObjective and IsChristmasObjectiveEnemy(model)
        else
            validTarget = IsChristmasCandyTarget(model, deliveryCombatObjective)
        end
        if not validTarget then return end

        seen[model] = true
        local humanoid = model:FindFirstChildOfClass("Humanoid")
        local targetRoot = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
        if humanoid and humanoid.Health > 0 and targetRoot then
            local distance = (targetRoot.Position - myRoot.Position).Magnitude
            if distance < bestDistance then
                bestModel, bestRoot, bestDistance = model, targetRoot, distance
            end
        end
    end

    for _, container in ipairs(containers) do
        for _, model in ipairs(container:GetChildren()) do
            considerModel(model, false)
        end
    end

    if deliveryCombatObjective then
        local map = Workspace:FindFirstChild("Map")
        local rooms = map and map:FindFirstChild("ChristmasChimneyRooms")
        if rooms then
            for _, model in ipairs(rooms:GetDescendants()) do
                considerModel(model, true)
            end
        end
    end

    return bestModel, bestRoot, bestDistance
end

SpawnTracked(function()
    local ownedTween = nil
    while RuntimeAlive() do
        if not _G.AutoBonbon then
            if ownedTween and ActiveTween == ownedTween then
                StopTween()
            end
            ownedTween = nil
            task.wait(0.5)
            continue
        end

        if BonbonRouteBusy and not (_G.AutoBonbon == true and HasActiveChristmasCombatObjective()) then
            task.wait(0.35)
            continue
        end

        local activeTween = ActiveTween
        if activeTween and activeTween.PlaybackState == Enum.PlaybackState.Playing
            and activeTween ~= ownedTween then
            task.wait(0.5)
            continue
        end

        local _, targetRoot, distance = FindNearestBonbonTarget()
        local approachLimit = HasActiveChristmasCombatObjective() and 2500 or 1200
        if targetRoot and distance > BONBON_COMBAT_APPROACH_RANGE and distance <= approachLimit then
            if not activeTween or activeTween.PlaybackState ~= Enum.PlaybackState.Playing then
                local destination = targetRoot.CFrame * CFrame.new(0, 0, 3)
                topos(destination, math.min(GetTweenSpeed(), 220))
                ownedTween = ActiveTween
            end
        else
            if ownedTween and ActiveTween == ownedTween
                and ActiveTween.PlaybackState == Enum.PlaybackState.Playing then
                StopTween()
            end
            ownedTween = nil
        end
        task.wait(1)
    end
end)


-- Auto Bonbon V5: long-running chimney delivery state machine.
-- It uses live map objects and UI state rather than guessed chimney coordinates.
SpawnTracked(function()
    local visitedHouses = {}
    -- Track each resident instance for the current chimney room so the route
    -- can move on after a dialogue has completed instead of selecting the same
    -- closest NPC on every loop.
    local visitedResidents = setmetatable({}, { __mode = "k" })
    local residentRetryAfter = setmetatable({}, { __mode = "k" })
    local activeResident = nil
    local activeResidentDialogueSeen = false
    local activeResidentAttemptAt = 0
    local lastChosenHouseKey = nil
    local routeRandom = Random.new()
    local currentChimney = nil
    local currentAttemptAt = 0
    local currentEnteredRoom = false
    local currentObjectiveCompleted = false
    local currentExitStartedAt = 0
    local santaAskedThisBatch = false
    local santaLastInteraction = 0
    local santaDialogueSeen = false
    local santaInteractionAttempted = false
    local compassLastPressed = 0
    local completedThisBatch = 0
    local nextBatchAt = 0
    local lastRoomInteract = 0
    local lastRouteNotice = 0
    local activeRouteTween = nil
    local santaMoveTween = nil

    local function PlayerRoot()
        local character = LocalPlayer.Character
        return character and character:FindFirstChild("HumanoidRootPart")
    end

    local function ResetResidentTracking()
        table.clear(visitedResidents)
        table.clear(residentRetryAfter)
        activeResident = nil
        activeResidentDialogueSeen = false
        activeResidentAttemptAt = 0
    end

    local function FindHumanoidOwnedByModel(model)
        if not model then return nil end

        local directHumanoid = model:FindFirstChildOfClass("Humanoid")
        if directHumanoid then return directHumanoid end

        -- A room/container Model must not inherit the Humanoid of one of its
        -- child NPC Models. Only accept a nested Humanoid if its nearest Model
        -- ancestor is this exact candidate.
        for _, descendant in ipairs(model:GetDescendants()) do
            if descendant:IsA("Humanoid") then
                local owner = descendant.Parent
                while owner and owner ~= model and not owner:IsA("Model") do
                    owner = owner.Parent
                end
                if owner == model then
                    return descendant
                end
            end
        end
        return nil
    end

    local function HasNestedCharacterModel(model)
        if not model then return false end
        for _, descendant in ipairs(model:GetDescendants()) do
            if descendant:IsA("Model")
                and descendant:FindFirstChildWhichIsA("Humanoid", true) then
                return true
            end
        end
        return false
    end

    local function FullPath(instance)
        local ok, path = pcall(function() return instance:GetFullName() end)
        return ok and path or tostring(instance)
    end

    local function HasVisibleObjective()
        local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        local objective = playerGui and playerGui:FindFirstChild("ChristmasObjective")
        local frame = objective and objective:FindFirstChild("Frame")
        local holder = frame and frame:FindFirstChild("Objective")
        local face = holder and holder:FindFirstChild("Face")
        local under = holder and holder:FindFirstChild("Under")
        return (face and face.Visible) or (under and under.Visible) or false
    end

    local function IsObjectiveComplete()
        local text = GetChristmasObjectiveText()
        return string.find(text, "all done here", 1, true) ~= nil
            or string.find(text, "head back up the chimney", 1, true) ~= nil
            or string.find(text, "remonte par la cheminee", 1, true) ~= nil
            or string.find(text, "remonte par la cheminée", 1, true) ~= nil
            or string.find(text, "tout est termin", 1, true) ~= nil
    end

    local function IsDialogueVisible()
        local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        local dialogue = playerGui and playerGui:FindFirstChild("DialogueGui")
        local window = dialogue and dialogue:FindFirstChild("DialogueWindow")
        return window ~= nil and window.Visible == true
    end

    local function IsInsideDeliveryRoom()
        local root = PlayerRoot()
        if not root then return false end
        if IsNearChristmasHandoff() then return true end

        -- Once a chimney has been selected, the delivery room is identified
        -- by the player's arrival in its underground area. Do not wait for
        -- the dialogue/objective UI: reaching the resident is what opens it.
        if currentChimney and currentAttemptAt > 0 and root.Position.Y < -1000 then
            return true
        end

        -- Fallback for a delivery room entered without an active route.
        return root.Position.Y < -1000 and
            (HasVisibleObjective() or IsDialogueVisible())
    end

    local function TapKey(keyCode)
        local virtualInput = game:GetService("VirtualInputManager")
        local ok = pcall(function()
            virtualInput:SendKeyEvent(true, keyCode, false, game)
            task.wait(0.08)
            virtualInput:SendKeyEvent(false, keyCode, false, game)
        end)
        return ok
    end

    local function TapInteract()
        return TapKey(Enum.KeyCode.E)
    end

    local function GetCandyCaneMap()
        local map = Workspace:FindFirstChild("Map")
        return map and map:FindFirstChild("CandyCane") or nil
    end

    local function GetChimneyData(instance, mapRoot)
        local center, size
        if instance:IsA("BasePart") then
            center, size = instance.CFrame, instance.Size
        elseif instance:IsA("Model") then
            local ok, cf, bounds = pcall(function()
                local boxCFrame, boxSize = instance:GetBoundingBox()
                return boxCFrame, boxSize
            end)
            if ok then center, size = cf, bounds end
        end
        if not center or not size then return nil end

        local position = center.Position
        -- Group the chimney under its containing house, not just the chimney part.
        local houseRoot = instance
        while houseRoot.Parent and houseRoot.Parent ~= mapRoot do
            houseRoot = houseRoot.Parent
        end
        local houseKey = string.lower(houseRoot.Name) .. ":"
            .. tostring(math.floor(position.X / 5 + 0.5)) .. ":"
            .. tostring(math.floor(position.Y / 5 + 0.5)) .. ":"
            .. tostring(math.floor(position.Z / 5 + 0.5))

        -- Stop on the chimney roof. Do not calculate or target an interior drop point.
        local topPosition = position + Vector3.new(0, math.max(5, size.Y * 0.5 + 4), 0)
        return {
            Instance = instance,
            Key = FullPath(instance),
            HouseKey = houseKey,
            HouseName = houseRoot.Name,
            Position = position,
            Top = CFrame.new(topPosition),
        }
    end

    local function GetChimneyCandidates()
        local candyCane = GetCandyCaneMap()
        if not candyCane then return {} end

        local found = {}
        local root = PlayerRoot()
        local myPosition = root and root.Position or Vector3.zero
        local all = { candyCane }
        for _, item in ipairs(candyCane:GetDescendants()) do
            table.insert(all, item)
        end

        for _, item in ipairs(all) do
            if item:IsA("Model") or item:IsA("BasePart") then
                local name = string.lower(item.Name)
                local isChimney = name == "chimney" or name == "christmaschimney"
                if isChimney then
                    local path = FullPath(item)
                    if string.find(path, "ChristmasChimneyRooms", 1, true) == nil then
                        local data = GetChimneyData(item, candyCane)
                        if data then
                            local duplicate = false
                            for _, prior in ipairs(found) do
                                if (prior.Position - data.Position).Magnitude < 3 then
                                    duplicate = true
                                    break
                                end
                            end
                            if not duplicate then
                                data.Distance = (data.Position - myPosition).Magnitude
                                table.insert(found, data)
                            end
                        end
                    end
                end
            end
        end

        table.sort(found, function(a, b) return a.Distance < b.Distance end)
        return found
    end

    local function FindSanta()
        local npcs = Workspace:FindFirstChild("NPCs")
        if not npcs then return nil end
        local direct = npcs:FindFirstChild("Santa Claus")
        if direct then return direct end
        for _, item in ipairs(npcs:GetDescendants()) do
            if item:IsA("Model") and string.lower(item.Name) == "santa claus" then
                return item
            end
        end
        return nil
    end

    local function FindModelRoot(model)
        if not model then return nil end
        -- Character rigs can be nested below decorative/variant model wrappers.
        local humanoid = model:FindFirstChildWhichIsA("Humanoid", true)
        if humanoid and humanoid.RootPart and humanoid.RootPart:IsA("BasePart") then
            return humanoid.RootPart
        end
        return model:FindFirstChild("HumanoidRootPart", true)
            or model:FindFirstChild("RootPart", true)
            or model:FindFirstChild("Torso", true)
            or model:FindFirstChild("UpperTorso", true)
            or model:FindFirstChild("LowerTorso", true)
            or model.PrimaryPart
            or model:FindFirstChildWhichIsA("BasePart", true)
    end

    local function TryModelInteraction(model)
        if not model then return false end
        local attempted = false
        local playerRoot = PlayerRoot()
        local bestPrompt, bestPromptDistance, bestPromptPriority = nil, math.huge, math.huge
        local bestClick, bestClickDistance = nil, math.huge

        for _, item in ipairs(model:GetDescendants()) do
            if item:IsA("ProximityPrompt") and item.Enabled then
                local position = GetWorldPosition(item.Parent)
                local distance = position and playerRoot
                    and (position - playerRoot.Position).Magnitude or math.huge
                local action = string.lower(tostring(item.ActionText or "") .. " " .. tostring(item.ObjectText or ""))
                local priority = (string.find(action, "talk", 1, true)
                    or string.find(action, "parler", 1, true)
                    or string.find(action, "interact", 1, true)
                    or string.find(action, "deliver", 1, true)
                    or string.find(action, "gift", 1, true)) and 0 or 1
                if priority < bestPromptPriority
                    or (priority == bestPromptPriority and distance < bestPromptDistance) then
                    bestPrompt = item
                    bestPromptDistance = distance
                    bestPromptPriority = priority
                end
            elseif item:IsA("ClickDetector") then
                local position = GetWorldPosition(item.Parent)
                local distance = position and playerRoot
                    and (position - playerRoot.Position).Magnitude or math.huge
                if distance < bestClickDistance then
                    bestClick = item
                    bestClickDistance = distance
                end
            end
        end

        if bestPrompt then
            attempted = true
            if type(fireproximityprompt) == "function" then
                pcall(function()
                    fireproximityprompt(bestPrompt, math.max(0, bestPrompt.HoldDuration))
                end)
            end
            task.wait(0.18)
            if not IsDialogueVisible() then
                pcall(function()
                    bestPrompt:InputHoldBegin()
                    task.wait(math.max(0.1, tonumber(bestPrompt.HoldDuration) or 0) + 0.08)
                    bestPrompt:InputHoldEnd()
                end)
            end
        end

        if not IsDialogueVisible() and bestClick then
            attempted = true
            if type(fireclickdetector) == "function" then
                pcall(function() fireclickdetector(bestClick) end)
            end
            task.wait(0.15)
        end

        if not IsDialogueVisible() then
            TapInteract()
            task.wait(0.12)
            TapInteract()
        end
        return attempted
    end

    local function GetChristmasCompassButton()
        local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        local hud = playerGui and playerGui:FindFirstChild("HUDRoot")
        local root = hud and hud:FindFirstChild("Root")
        local hudFrame = root and root:FindFirstChild("HUD")
        local core = hudFrame and hudFrame:FindFirstChild("CoreSafeArea")
        local compass = core and core:FindFirstChild("Compass")
        local dial = compass and compass:FindFirstChild("Dial")
        local events = dial and dial:FindFirstChild("Events")
        if not events then return nil end
        local button = events:FindFirstChild("Event_Christmas Event")
        if button and button:IsA("GuiButton") then return button end
        for _, item in ipairs(events:GetDescendants()) do
            if item:IsA("GuiButton") and string.find(string.lower(item.Name), "christmas", 1, true) then
                return item
            end
        end
        return nil
    end

    local function FindNearbyTalkRing()
        local root = PlayerRoot()
        if not root then return nil end
        local rings = Workspace:FindFirstChild("ChristmasTalkRings")
        if not rings then return nil end
        local best, bestDistance = nil, math.huge
        for _, item in ipairs(rings:GetDescendants()) do
            local position = GetWorldPosition(item)
            if position then
                local distance = (position - root.Position).Magnitude
                if distance < bestDistance then
                    best, bestDistance = item, distance
                end
            end
        end
        if best and bestDistance <= 180 then return best, bestDistance end
        return nil
    end

    local function FindNearbyRoomResident()
        local root = PlayerRoot()
        if not root then return nil, nil, math.huge end

        local map = Workspace:FindFirstChild("Map")
        local rooms = map and map:FindFirstChild("ChristmasChimneyRooms")
        local npcFolder = Workspace:FindFirstChild("NPCs")
        local containers = {}
        if rooms then table.insert(containers, rooms) end
        if npcFolder then table.insert(containers, npcFolder) end
        if #containers == 0 then return nil, nil, math.huge end

        local best, bestRoot, bestDistance, bestInteractionPosition, bestActivationDistance = nil, nil, math.huge, nil, 10
        local maximumDistance = 1800
        local seen = {}

        local function GetInteractionAnchor(model)
            local bestPosition, bestRange, bestPriority, bestDistanceToPlayer = nil, 10, math.huge, math.huge
            local foundInteraction = false
            for _, descendant in ipairs(model:GetDescendants()) do
                if descendant:IsA("ProximityPrompt") and descendant.Enabled then
                    foundInteraction = true
                    local position = GetWorldPosition(descendant.Parent)
                    local distance = position and (position - root.Position).Magnitude or math.huge
                    local action = string.lower(tostring(descendant.ActionText or "") .. " " .. tostring(descendant.ObjectText or ""))
                    local priority = (string.find(action, "talk", 1, true)
                        or string.find(action, "parler", 1, true)
                        or string.find(action, "interact", 1, true)
                        or string.find(action, "deliver", 1, true)
                        or string.find(action, "gift", 1, true)) and 0 or 1
                    if priority < bestPriority or (priority == bestPriority and distance < bestDistanceToPlayer) then
                        bestPosition = position
                        bestRange = math.max(2, tonumber(descendant.MaxActivationDistance) or 10)
                        bestPriority = priority
                        bestDistanceToPlayer = distance
                    end
                elseif descendant:IsA("ClickDetector") then
                    foundInteraction = true
                    local position = GetWorldPosition(descendant.Parent)
                    local distance = position and (position - root.Position).Magnitude or math.huge
                    if bestPriority > 2 or (bestPriority == 2 and distance < bestDistanceToPlayer) then
                        bestPosition = position
                        bestRange = math.max(2, tonumber(descendant.MaxActivationDistance) or 32)
                        bestPriority = 2
                        bestDistanceToPlayer = distance
                    end
                end
            end
            return bestPosition, bestRange, foundInteraction
        end

        for _, container in ipairs(containers) do
            for _, item in ipairs(container:GetDescendants()) do
                if item:IsA("Model") and item ~= LocalPlayer.Character and not seen[item] then
                    seen[item] = true
                    -- Select the Model that actually owns the rig. The outer
                    -- ChimneyRoom Model contains several NPCs, so recursively
                    -- taking its first Humanoid locks the route onto one NPC.
                    local humanoid = FindHumanoidOwnedByModel(item)
                    local hasNestedCharacter = HasNestedCharacterModel(item)
                    local targetRoot = humanoid and humanoid.RootPart
                    if not targetRoot then
                        targetRoot = FindModelRoot(item)
                    end
                    local activeObjectiveEnemy = HasActiveChristmasCombatObjective()
                        and IsChristmasObjectiveEnemy(item)
                    local interactionPosition, activationDistance, hasInteraction = GetInteractionAnchor(item)
                    local candidatePosition = interactionPosition or (targetRoot and targetRoot.Position)
                    local alive = humanoid == nil or humanoid.Health > 0
                    local retryAt = residentRetryAfter[item] or 0
                    local residentAvailable = not visitedResidents[item] and retryAt <= os.clock()

                    if targetRoot and candidatePosition and alive
                        and (humanoid ~= nil or hasInteraction)
                        and not hasNestedCharacter
                        and residentAvailable
                        and not activeObjectiveEnemy
                        and math.abs(candidatePosition.Y - root.Position.Y) <= 55 then
                        local distance = (candidatePosition - root.Position).Magnitude
                        if distance < bestDistance and distance <= maximumDistance then
                            best = item
                            bestRoot = targetRoot
                            bestDistance = distance
                            bestInteractionPosition = candidatePosition
                            bestActivationDistance = activationDistance or 10
                        end
                    end
                end
            end
        end

        if best then
            return best, bestRoot, bestDistance, bestInteractionPosition, bestActivationDistance
        end
        return nil, nil, math.huge, nil, 10
    end

    local function SetRouteNotice(message)
        if os.clock() - lastRouteNotice < 4 then return end
        lastRouteNotice = os.clock()
        WindUI:Notify({
            Title = "Nidal Hub | Auto Bonbon",
            Content = message,
            Duration = 3
        })
    end

    local function StartOwnedMove(destination, speed)
        local root = PlayerRoot()
        if not root then return false end
        topos(destination, speed or 180)
        activeRouteTween = ActiveTween
        return activeRouteTween ~= nil
    end

    local function PerformMiniChimneyJump()
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health <= 0 then return false end

        local originalUseJumpPower = humanoid.UseJumpPower
        local originalJumpPower = humanoid.JumpPower
        local originalJumpHeight = humanoid.JumpHeight

        local ok = pcall(function()
            humanoid.UseJumpPower = true
            humanoid.JumpPower = 18
            humanoid.Jump = true
            task.wait(0.12)
            humanoid.Jump = false
            task.wait(0.18)
        end)

        pcall(function()
            humanoid.Jump = false
            humanoid.UseJumpPower = originalUseJumpPower
            humanoid.JumpPower = originalJumpPower
            humanoid.JumpHeight = originalJumpHeight
        end)

        return ok
    end

    local function WaitForOwnedMove(maxSeconds)
        local tween = activeRouteTween
        local started = os.clock()
        while RuntimeAlive() and _G.AutoBonbon and tween
            and tween.PlaybackState == Enum.PlaybackState.Playing
            and os.clock() - started < (maxSeconds or 12) do
            task.wait(0.1)
        end
        return tween ~= nil and tween.PlaybackState == Enum.PlaybackState.Completed
    end

    local function ClearCurrentChimney(success)
        if currentChimney then
            visitedHouses[currentChimney.HouseKey] = true
        end
        if success then
            completedThisBatch = completedThisBatch + 1
            SetRouteNotice("Livraison terminée : " .. tostring(completedThisBatch) .. "/8")
        end
        currentChimney = nil
        currentAttemptAt = 0
        currentEnteredRoom = false
        currentObjectiveCompleted = false
        currentExitStartedAt = 0
        activeRouteTween = nil
        ResetResidentTracking()
        BonbonRouteBusy = false
    end

    while RuntimeAlive() do
        if not _G.AutoBonbon then
            if activeRouteTween and ActiveTween == activeRouteTween
                and ActiveTween.PlaybackState == Enum.PlaybackState.Playing then
                StopTween()
            end
            currentChimney = nil
            currentEnteredRoom = false
            currentObjectiveCompleted = false
            activeRouteTween = nil
            BonbonRouteBusy = false
            santaAskedThisBatch = false
            santaDialogueSeen = false
            santaInteractionAttempted = false
            santaLastInteraction = 0
            ChristmasSantaDialogueSeen = false
            completedThisBatch = 0
            nextBatchAt = 0
            table.clear(visitedHouses)
            ResetResidentTracking()
            task.wait(0.5)
            continue
        end

        local root = PlayerRoot()
        if not root then
            BonbonRouteBusy = false
            task.wait(0.5)
            continue
        end

        local now = os.clock()
        local insideRoom = IsInsideDeliveryRoom()

        if insideRoom then
            BonbonRouteBusy = true
            if currentChimney then currentEnteredRoom = true end

            -- A resident is marked as visited only after its dialogue has
            -- actually appeared and then closed. If no dialogue appears, put
            -- that resident on a short retry cooldown and try another one.
            if activeResident then
                if IsDialogueVisible() then
                    activeResidentDialogueSeen = true
                elseif activeResidentDialogueSeen then
                    visitedResidents[activeResident] = true
                    residentRetryAfter[activeResident] = nil
                    activeResident = nil
                    activeResidentDialogueSeen = false
                    activeResidentAttemptAt = 0
                    SetRouteNotice("Dialogue terminé : recherche du prochain habitant.")
                elseif activeResidentAttemptAt > 0 and now - activeResidentAttemptAt >= 8 then
                    residentRetryAfter[activeResident] = now + 5
                    activeResident = nil
                    activeResidentDialogueSeen = false
                    activeResidentAttemptAt = 0
                    SetRouteNotice("Interaction non détectée : essai avec un autre habitant.")
                end
            end

            if IsObjectiveComplete() then
                currentObjectiveCompleted = true
                local pointer = Workspace:FindFirstChild("ChimneyPointer")
                if pointer and pointer:IsA("BasePart") then
                    if currentExitStartedAt == 0 then
                        SetRouteNotice("Livraison validée : entre dans le feu de cheminée...")
                        currentExitStartedAt = now
                        -- Aller directement dans l'ouverture indiquée, sans monter au-dessus.
                        StartOwnedMove(CFrame.new(pointer.Position), 95)
                    elseif now - currentExitStartedAt >= 1.5 and root.Position.Y < -1000 then
                        -- Réessayer le même point d'entrée au lieu d'ajouter une hauteur.
                        currentExitStartedAt = now
                        StartOwnedMove(CFrame.new(pointer.Position), 85)
                    end
                else
                    if now - lastRoomInteract >= 2 then
                        lastRoomInteract = now
                        TapInteract()
                    end
                end
            elseif not IsDialogueVisible() and not HasActiveChristmasCombatObjective() then
                -- The resident is the primary target. A talk-ring marker is only
                -- a fallback because it may not be positioned beside the NPC.
                local resident, residentRoot, residentDistance, interactionPosition, activationDistance = FindNearbyRoomResident()
                if resident and residentRoot then
                    local targetPosition = interactionPosition or residentRoot.Position
                    local stopDistance = math.max(1.8, math.min(5, (activationDistance or 10) * 0.45))
                    if residentDistance > stopDistance + 0.75 then
                        if not activeRouteTween or activeRouteTween.PlaybackState ~= Enum.PlaybackState.Playing then
                            local offset = root.Position - targetPosition
                            local flatOffset = Vector3.new(offset.X, 0, offset.Z)
                            if flatOffset.Magnitude < 0.1 then
                                flatOffset = -residentRoot.CFrame.LookVector
                            end
                            local standPosition = targetPosition + flatOffset.Unit * stopDistance
                            local faceNpc = CFrame.lookAt(standPosition, targetPosition)
                            StartOwnedMove(faceNpc, 130)
                        end
                        task.wait(0.5)
                    else
                    -- Stop any residual approach tween before interacting.
                    if activeRouteTween and ActiveTween == activeRouteTween
                        and ActiveTween.PlaybackState == Enum.PlaybackState.Playing then
                        StopTween()
                    end
                    activeRouteTween = nil
                    if now - lastRoomInteract >= 0.65 then
                        lastRoomInteract = now
                        if activeResident ~= resident then
                            activeResident = resident
                            activeResidentDialogueSeen = false
                            activeResidentAttemptAt = now
                        end
                        TryModelInteraction(resident)
                    end
                    end
                else
                    local ring, ringDistance = FindNearbyTalkRing()
                    if ring and ringDistance > 7 then
                        local position = GetWorldPosition(ring)
                        if position and (not activeRouteTween or activeRouteTween.PlaybackState ~= Enum.PlaybackState.Playing) then
                            StartOwnedMove(CFrame.new(position + Vector3.new(0, 2, 0)), 120)
                        end
                        task.wait(0.5)
                    elseif now - lastRoomInteract >= 1.5 then
                        lastRoomInteract = now
                        TapInteract()
                    end
                end
            end

            task.wait(0.35)
            continue
        end

        if currentChimney and currentEnteredRoom then
            ClearCurrentChimney(currentObjectiveCompleted)
            if not currentObjectiveCompleted then
                SetRouteNotice("Retour sans validation : je passe à la cheminée suivante.")
            end
            task.wait(0.4)
            continue
        end

        local attemptLimit = HasActiveChristmasCombatObjective() and 180 or 90
        if currentChimney and currentAttemptAt > 0 and now - currentAttemptAt > attemptLimit then
            SetRouteNotice("Maison bloquée trop longtemps : essai d'une autre cheminée.")
            ClearCurrentChimney(false)
            task.wait(0.4)
            continue
        end

        if completedThisBatch >= 8 then
            if nextBatchAt == 0 then
                nextBatchAt = now + 1800
                santaAskedThisBatch = false
                santaDialogueSeen = false
                santaInteractionAttempted = false
                santaLastInteraction = 0
                ChristmasSantaDialogueSeen = false
                BonbonRouteBusy = false
                SetRouteNotice("Les 8 cadeaux sont livrés. En attendant le prochain lot, le farm Elf continue.")
            end
            if now < nextBatchAt then
                BonbonRouteBusy = false
                task.wait(2)
                continue
            end
            completedThisBatch = 0
            nextBatchAt = 0
            santaAskedThisBatch = false
            santaDialogueSeen = false
            santaInteractionAttempted = false
            santaLastInteraction = 0
            ChristmasSantaDialogueSeen = false
            table.clear(visitedHouses)
        end

        local candyCane = GetCandyCaneMap()
        local candidates = candyCane and GetChimneyCandidates() or {}
        local nearestDistance = candidates[1] and candidates[1].Distance or math.huge

        if not candyCane or nearestDistance > 1800 then
            BonbonRouteBusy = false
            if now - compassLastPressed >= 20 then
                local compassButton = GetChristmasCompassButton()
                if compassButton and TryActivateChristmasButton(compassButton) then
                    compassLastPressed = now
                    SetRouteNotice("Trajet vers le Pôle Nord...")
                end
            end
            task.wait(1.5)
            continue
        end

        if not santaAskedThisBatch then
            if IsSantaDialogueOpen() or ChristmasSantaDialogueSeen then
                santaDialogueSeen = true
            end
            if santaInteractionAttempted and IsDialogueVisible() then
                santaDialogueSeen = true
            end

            if santaDialogueSeen then
                if not IsDialogueVisible() then
                    santaAskedThisBatch = true
                    santaDialogueSeen = false
                    santaInteractionAttempted = false
                    santaLastInteraction = 0
                    ChristmasSantaDialogueSeen = false
                    SetRouteNotice("Dialogue de Santa terminé : début des livraisons.")
                else
                    BonbonRouteBusy = true
                    task.wait(0.25)
                end
                continue
            end

            local santa = FindSanta()
            local santaRoot = FindModelRoot(santa)
            if santa and santaRoot then
                local distance = (santaRoot.Position - root.Position).Magnitude
                if distance > 10 then
                    BonbonRouteBusy = true
                    if not santaMoveTween or santaMoveTween.PlaybackState ~= Enum.PlaybackState.Playing then
                        StartOwnedMove(santaRoot.CFrame * CFrame.new(0, 0, 5), 180)
                        santaMoveTween = activeRouteTween
                    end
                    task.wait(0.35)
                elseif now - santaLastInteraction >= 3 then
                    BonbonRouteBusy = true
                    santaMoveTween = nil
                    santaLastInteraction = now
                    santaInteractionAttempted = true
                    TryModelInteraction(santa)
                    task.wait(0.4)
                else
                    task.wait(0.3)
                end

                if santaInteractionAttempted and IsDialogueVisible() then
                    santaDialogueSeen = true
                end
                if HasVisibleObjective() and GetChristmasObjectiveText() ~= "" then
                    santaAskedThisBatch = true
                    santaDialogueSeen = false
                    santaInteractionAttempted = false
                    santaLastInteraction = 0
                    ChristmasSantaDialogueSeen = false
                end
            else
                -- Santa may stream in after the player reaches the North Pole.
                BonbonRouteBusy = false
                task.wait(1.5)
            end
            continue
        end

        if not currentChimney then
            if #candidates == 0 then
                BonbonRouteBusy = false
                table.clear(visitedHouses)
                task.wait(3)
                continue
            end

            -- Randomly choose a nearby house that has not been visited in this rotation.
            local randomCandidates = {}
            for _, candidate in ipairs(candidates) do
                if candidate.Distance <= 1800 and not visitedHouses[candidate.HouseKey] then
                    table.insert(randomCandidates, candidate)
                end
            end

            -- Once every nearby house has been tried, start a fresh rotation.
            if #randomCandidates == 0 then
                for _, candidate in ipairs(candidates) do
                    if candidate.Distance <= 1800 then
                        table.insert(randomCandidates, candidate)
                    end
                end
                if #randomCandidates > 0 then
                    table.clear(visitedHouses)
                end
            end

            if #randomCandidates == 0 then
                BonbonRouteBusy = false
                task.wait(1)
                continue
            end

            -- Avoid selecting the same house twice in a row at rotation boundaries.
            if #randomCandidates > 1 then
                local alternatives = {}
                for _, candidate in ipairs(randomCandidates) do
                    if candidate.HouseKey ~= lastChosenHouseKey then
                        table.insert(alternatives, candidate)
                    end
                end
                if #alternatives > 0 then
                    randomCandidates = alternatives
                end
            end

            currentChimney = randomCandidates[routeRandom:NextInteger(1, #randomCandidates)]
            lastChosenHouseKey = currentChimney.HouseKey
            currentAttemptAt = now
            currentEnteredRoom = false
            currentObjectiveCompleted = false
            currentExitStartedAt = 0
            BonbonRouteBusy = true
            SetRouteNotice("Maison choisie au hasard : " .. currentChimney.HouseName)
            StartOwnedMove(currentChimney.Top, 180)
            local reachedRoof = WaitForOwnedMove(12)

            if RuntimeAlive() and _G.AutoBonbon and currentChimney and reachedRoof then
                -- A short jump helps the character enter through the chimney opening.
                task.wait(0.15)
                PerformMiniChimneyJump()
                task.wait(0.45)
            end
        else
            BonbonRouteBusy = true
            task.wait(0.45)
        end
    end
end)


local function validateOffset(val)
    local num = tonumber(val)
    if not num then return 0 end
    return math.clamp(num, -3000, 3000)
end

local PlayerDropdown = RJR[L("Teleport")]:Dropdown({
    Title = L("Select Target Player"),
    Values = GetPlayerList(),
    Value = _G.SelectPly,
    Callback = function(selectedValue)
        if selectedValue and selectedValue ~= "" then
            _G.SelectPly = selectedValue
            WindUI:Notify({ Title = L("Select Target Player"), Content = L("Set to") .. selectedValue, Duration = 2 })
        else
            _G.SelectPly = ""
        end
    end
})

RJR[L("Teleport")]:Button({
    Title = L("Refresh Player List"),
    Callback = function()
        local newPlayerList = GetPlayerList()
        if PlayerDropdown and PlayerDropdown.Refresh then
            PlayerDropdown:Refresh(newPlayerList, true)
        end
        if _G.SelectPly ~= "" and PlayerDropdown and PlayerDropdown.SetValue then
            for _, name in ipairs(newPlayerList) do
                if name == _G.SelectPly then
                    pcall(function() PlayerDropdown:SetValue(_G.SelectPly) end)
                    break
                end
            end
        end
        WindUI:Notify({ Title = L("Refresh Player List"), Content = L("Loaded"), Duration = 2 })
    end
})

getgenv().Key = "1"
getgenv().Key2 = "test"
getgenv().test = "hello"
CreateToggleWithHotkey(RJR[L("Teleport")], {
    Title = L("Spectate Player"),
    Value = _G.SpectatePlys,
    Callback = function(value)
        _G.SpectatePlys = value
        if value and _G.SelectPly == "" then
            WindUI:Notify({ Title = L("Operation Failed"), Content = L("Select target player first"), Duration = 2 })
            _G.SpectatePlys = false
            return
        end
        SpawnTracked(function()
            local Camera = workspace.CurrentCamera
            repeat
                task.wait(0.1)
                local TargetPlr = Players:FindFirstChild(_G.SelectPly)
                if not TargetPlr or not TargetPlr.Character or not TargetPlr.Character:FindFirstChildOfClass("Humanoid") then
                    WindUI:Notify({ Title = L("Spectate Interrupted"), Content = L("Target player not found"), Duration = 2 })
                    _G.SpectatePlys = false
                    break
                end
                Camera.CameraSubject = TargetPlr.Character.Humanoid
            until _G.SpectatePlys == false
            if LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
                Camera.CameraSubject = LocalPlayer.Character.Humanoid
                WindUI:Notify({ Title = L("Spectate Ended"), Content = L("Camera restored"), Duration = 2 })
            end
        end)
    end
}, "SpectatePlys")

local TeleportPlyConnection

CreateToggleWithHotkey(RJR[L("Teleport")], {
    Title = L("Tween TP to Player"),
    Value = _G.TeleportPly,
    Callback = function(value)
        _G.TeleportPly = value
        if value and _G.SelectPly == "" then
            WindUI:Notify({ Title = L("Operation Failed"), Content = L("Select target player first"), Duration = 2 })
            _G.TeleportPly = false
            return
        end

        if TeleportPlyConnection then
            TeleportPlyConnection:Disconnect()
            TeleportPlyConnection = nil
        end

        if value then
            WindUI:Notify({
                Title = L("Teleport Started"),
                Content = L("Started teleporting player (offset X:")..(_G.TeleportOffsetX).." Y:"..(_G.TeleportOffsetY).." Z:"..(_G.TeleportOffsetZ).."）",
                Duration = 2
            })

            TeleportPlyConnection = ConnectTracked(RunService.Stepped, function()
                if not _G.TeleportPly then
                    if TeleportPlyConnection then
                        TeleportPlyConnection:Disconnect()
                        TeleportPlyConnection = nil
                    end
                    return
                end

                local TargetPlr = Players:FindFirstChild(_G.SelectPly)
                if not TargetPlr or not TargetPlr.Character or not TargetPlr.Character:FindFirstChild("HumanoidRootPart") then
                    return
                end

                local targetCFrame = TargetPlr.Character.HumanoidRootPart.CFrame + Vector3.new(_G.TeleportOffsetX, _G.TeleportOffsetY, _G.TeleportOffsetZ)
                topos(targetCFrame, GetTweenSpeed())
            end)
        else
            if TeleportPlyConnection then
                TeleportPlyConnection:Disconnect()
                TeleportPlyConnection = nil
            end
            StopTween()
            WindUI:Notify({ Title = L("Teleport Stopped"), Content = L("Stopped teleporting to target"), Duration = 2 })
        end
    end
}, "TeleportPly")

local ChaseAPI = {
    Start = nil,
    Stop = nil,
    HotkeyTarget = nil,
    Config = {
        snapDist = 70,
        snapInterval = 0.01,
        predictLead = 0.18,
        sampleInterval = 0.08,
    },
    Active = nil,
    Connection = nil,
    LastSnap = 0,
    Sample = nil,
}

do

function ChaseAPI.Stop()
    if ChaseAPI.Connection then
        ChaseAPI.Connection:Disconnect()
        ChaseAPI.Connection = nil
    end
    StopTween()
    ChaseAPI.Active = nil
    ChaseAPI.Sample = nil
end

function ChaseAPI.Start(mode)
    ChaseAPI.Stop()
    ChaseAPI.Active = mode
    ChaseAPI.Connection = ConnectTracked(RunService.Stepped, function()
        if not ChaseAPI.Active then return end
        local myChar = LocalPlayer.Character
        local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
        local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
        if not myHRP or not myHum or myHum.Health <= 0 then
            return
        end

        local tH = nil
        if ChaseAPI.Active == "player" then
            local tPlr = Players:FindFirstChild(_G.SelectPly)
            tH = tPlr and tPlr.Character and tPlr.Character:FindFirstChild("HumanoidRootPart")
        elseif ChaseAPI.Active == "hotkey" then
            local tPlr = ChaseAPI.HotkeyTarget
            tH = tPlr and tPlr.Parent and tPlr.Character and tPlr.Character:FindFirstChild("HumanoidRootPart")
        elseif ChaseAPI.Active == "nearest" then
            local bestDist = math.huge
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer then
                    local c = p.Character
                    local h = c and c:FindFirstChild("HumanoidRootPart")
                    local hum = c and c:FindFirstChildOfClass("Humanoid")
                    if h and hum and hum.Health > 0 then
                        local d = (h.Position - myHRP.Position).Magnitude
                        if d < bestDist then bestDist, tH = d, h end
                    end
                end
            end
        end
        if not tH then return end

        local targetPos = tH.Position
        local myPos = myHRP.Position
        local dist = (myPos - targetPos).Magnitude

        local vel = Vector3.zero
        local now = tick()
        if ChaseAPI.Sample then
            local dt = now - ChaseAPI.Sample.t
            if dt > 0 and dt < 1 and (targetPos - ChaseAPI.Sample.pos).Magnitude <= 500 then
                vel = (targetPos - ChaseAPI.Sample.pos) / dt
            end
        end
        if not ChaseAPI.Sample or now - ChaseAPI.Sample.t >= ChaseAPI.Config.sampleInterval then
            ChaseAPI.Sample = { pos = targetPos, t = now }
        end

        local off = Vector3.new(_G.TeleportOffsetX, _G.TeleportOffsetY, _G.TeleportOffsetZ)

        if dist <= ChaseAPI.Config.snapDist then
            StopTween()
            myHRP.AssemblyLinearVelocity = Vector3.zero
            if now - ChaseAPI.LastSnap >= ChaseAPI.Config.snapInterval then
                ChaseAPI.LastSnap = now
                pcall(function() myHRP.CFrame = tH.CFrame + vel * ChaseAPI.Config.predictLead + off end)
            end
        else
            topos(tH.CFrame + off, GetTweenSpeed())
        end
    end)
end

ChaseAPI.Lock2Toggle = CreateToggleWithHotkey(RJR[L("Teleport")], {
    Title = L("Lock 2"),
    Value = _G.Lock2,
    Callback = function(value)
        _G.Lock2 = value
        if value then
            if _G.SelectPly == "" then
                WindUI:Notify({ Title = L("Operation Failed"), Content = L("Select target player first"), Duration = 2 })
                _G.Lock2 = false
                return
            end
            _G.TweenNearest = false
            ChaseAPI.Start("player")
            WindUI:Notify({ Title = L("Lock 2 Started"), Content = L("Smooth chase, auto lock when close"), Duration = 2 })
        else
            ChaseAPI.Stop()
            WindUI:Notify({ Title = L("Lock 2 Stopped"), Content = L("Stopped locking target"), Duration = 2 })
        end
        SaveConfiguration()
    end
}, "Lock2")

ChaseAPI.NearestToggle = CreateToggleWithHotkey(RJR[L("Teleport")], {
    Title = L("TP to Nearest Player"),
    Value = _G.TweenNearest,
    Callback = function(value)
        _G.TweenNearest = value
        if value then
            _G.Lock2 = false
            ChaseAPI.Start("nearest")
            WindUI:Notify({ Title = L("Nearest TP Started"), Content = L("Smoothly chases the nearest player"), Duration = 2 })
        else
            ChaseAPI.Stop()
            WindUI:Notify({ Title = L("Nearest TP Stopped"), Content = L("Stopped locking target"), Duration = 2 })
        end
        SaveConfiguration()
    end
}, "TweenNearest")

pcall(function()
    if ChaseAPI.Lock2Toggle and ChaseAPI.Lock2Toggle.Unlock then
        ChaseAPI.Lock2Toggle:Unlock()
    end
    if ChaseAPI.NearestToggle and ChaseAPI.NearestToggle.Unlock then
        ChaseAPI.NearestToggle:Unlock()
    end
end)
ChaseAPI.Lock2Toggle = nil
ChaseAPI.NearestToggle = nil

if _G.Lock2 and _G.SelectPly ~= "" then
    ChaseAPI.Start("player")
elseif _G.TweenNearest then
    ChaseAPI.Start("nearest")
end
end

RJR[L("Teleport")]:Slider({
    Title = L("Tween Speed"),
    Value = {
        Min = 0,
        Max = 500,
        Default = ConfigGet("TweenSpeed") or 180
    },
    Callback = Bind("TweenSpeed")
})

RJR[L("Teleport")]:Divider()

RJR[L("Teleport")]:Input({
    Title = L("X Offset"),
    Value = tostring(_G.TeleportOffsetX),
    Placeholder = "-3000 - 3000",
    Callback = function(inputVal)
        _G.TeleportOffsetX = validateOffset(inputVal)
        SaveConfiguration()
    end
})

RJR[L("Teleport")]:Input({
    Title = L("Y Offset"),
    Value = tostring(_G.TeleportOffsetY),
    Placeholder = "-3000 - 3000",
    Callback = function(inputVal)
        _G.TeleportOffsetY = validateOffset(inputVal)
        SaveConfiguration()
    end
})

RJR[L("Teleport")]:Input({
    Title = L("Z Offset"),
    Value = tostring(_G.TeleportOffsetZ),
    Placeholder = "-3000 - 3000",
    Callback = function(inputVal)
        _G.TeleportOffsetZ = validateOffset(inputVal)
        SaveConfiguration()
    end
})

RJR[L("Settings")]:Dropdown({
    Title = L("Select Theme"),
    Values = themeList,
    Value = _G.Theme,
    Callback = function(v)
        _G.Theme = v
        WindUI:SetTheme(v)
    end
})

RJR[L("Settings")]:Button({
    Title = L("Save Config"),
    Callback = function()
        SaveConfig(true)
        WindUI:Notify({ Title = L("Save Config"), Content = L("Loaded"), Duration = 2 })
    end
})

RJR[L("Settings")]:Button({
    Title = L("Load Config"),
    Callback = function()
        LoadConfig()
        WindUI:Notify({ Title = L("Load Config"), Content = L("Loaded"), Duration = 2 })
    end
})

-- Keep the Silent Aim, lock-hotkey and final settings UI in a separate
-- function prototype. The main chunk already contains many feature locals;
-- this avoids Luau's 200-local-register limit without changing feature logic.
SpawnTracked(function()
local c = Drawing.new("Circle")
c.Visible = false
c.Color = Color3.fromRGB(255, 0, 0)
c.Radius = 150
c.Thickness = 2
c.Filled = false
if _G.SilentAimShowFOV then c.Visible = true end
if _G.SilentAimFOV then c.Radius = _G.SilentAimFOV end

local GetClosestTargetToMouse

do
local Line = Drawing.new("Line")
Line.Thickness = 2
Line.Color = Color3.fromRGB(255, 0, 0)
Line.Transparency = 1
Line.Visible = false

local Camera = workspace.CurrentCamera
ConnectTracked(workspace:GetPropertyChangedSignal("CurrentCamera"), function()
    Camera = workspace.CurrentCamera or Camera
end)

local function IsAlive(character)
    if not character then return false end
    local hum = character:FindFirstChildOfClass("Humanoid")
    return hum ~= nil and hum.Health > 0
end

local function GetAimOrigin()
    local vs = Camera.ViewportSize
    if _G.FOVMode == "Screen Center" then
        return Vector2.new(vs.X / 2, vs.Y / 2)
    end
    local p = UIS:GetMouseLocation()
    if p.X <= 0 or p.Y <= 0 then
        return Vector2.new(vs.X / 2, vs.Y / 2)
    end
    return p
end

ConnectTracked(RunService.RenderStepped, function()
    if not RuntimeAlive() then return end
    if c.Visible then
        c.Position = GetAimOrigin()
    end
end)

local currentSilentAimTarget = nil

local allyFrame, allyFrameCheckAt = nil, 0
local function GetAllyFrame()
    if allyFrame and allyFrame.Parent then return allyFrame end
    local now = os.clock()
    if now - allyFrameCheckAt < 1 then return nil end
    allyFrameCheckAt = now
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    local f = pg and pg:FindFirstChild("Main")
    f = f and f:FindFirstChild("Allies")
    f = f and f:FindFirstChild("Container")
    f = f and f:FindFirstChild("Allies")
    f = f and f:FindFirstChild("ScrollingFrame")
    f = f and f:FindFirstChild("Frame")
    allyFrame = f
    return f
end

local function IsSilentAimEnemy(player)
    if not player or player == LocalPlayer then return false end
    local frame = GetAllyFrame()
    if frame and frame:FindFirstChild(player.Name) then return false end
    local myTeam, targetTeam = LocalPlayer.Team, player.Team
    if myTeam and targetTeam and myTeam.Name == "Marines" and targetTeam.Name == "Marines" then
        return false
    end
    return true
end

local SafeZonePositions = {
    World1 = {
        { pos = Vector3.new(-3000, 250, 2057), radius = 700 },
        { pos = Vector3.new(1101, 16, 1446), radius = 400 },
    },
    World2 = {
        { pos = Vector3.new(-12, 29, 2840), radius = 200 },
        { pos = Vector3.new(-376, 149, 307), radius = 150 },
        { pos = Vector3.new(-6437, 306, -4730), radius = 150 },
    },
    World3 = {
        { pos = Vector3.new(-338, 21, 5539), radius = 200 },
        { pos = Vector3.new(-12550, 337, -7506), radius = 400 },
        { pos = Vector3.new(-5046, 315, -2993), radius = 300 },
        { pos = Vector3.new(-16228, 9, 443), radius = 300 },
        { pos = Vector3.new(28695, 14959, -81), radius = 10000 },
        { pos = Vector3.new(9637, -1989, 9618), radius = 10000 },
    },
}

local function IsInSafeZone(plr)
    if plr:GetAttribute("SafeZone") == true or plr:GetAttribute("InSafeZone") == true then
        return true
    end
    local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end
    local zones = (World1 and SafeZonePositions.World1)
        or (World2 and SafeZonePositions.World2)
        or (World3 and SafeZonePositions.World3)
    if not zones then return false end
    local pos = hrp.Position
    for _, zone in ipairs(zones) do
        if (pos - zone.pos).Magnitude <= zone.radius then
            return true
        end
    end
    return false
end

local function PlayerPassesFilters(player)
    if player == LocalPlayer then return false end
    if _G.SilentAimTeamCheck and not IsSilentAimEnemy(player) then return false end
    if _G.SilentAimExcludePVP and player:GetAttribute("PvpDisabled") == true then return false end
    if _G.SilentAimExcludeSafeZone and IsInSafeZone(player) then return false end
    return true
end

local function GetAimPart(character)
    return character:FindFirstChild(_G.SilentAimPart) or character:FindFirstChild("HumanoidRootPart")
end

-- Returns whether a part is in front of the camera and inside the viewport.
local function IsOnScreen(part)
    local _, onScreen = Camera:WorldToViewportPoint(part.Position)
    return onScreen
end

local function FindTarget()
    if _G.SeaEventAutoFight == true then
        local seaTarget = Runtime.SeaEventAimTarget
        if seaTarget and seaTarget.Parent then return seaTarget end
        return nil
    end
    local method = _G.SilentAimMethod or "Closest to Mouse"
    local allow360 = _G.SilentAim360 == true

    if method == "Selected Player" then
        if not _G.SilentAimTargetPlayers then return nil end
        local name = _G.SilentAimSelectedPlayer
        if not name or name == "" then return nil end
        local player = Players:FindFirstChild(name)
        if not player or not PlayerPassesFilters(player) then return nil end
        local character = player.Character
        if not IsAlive(character) then return nil end
        local part = GetAimPart(character)
        if part and not allow360 and not IsOnScreen(part) then return nil end
        return part
    end

    if method == "Closest Player" then
        local myChar = LocalPlayer.Character
        local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
        if not myRoot then return nil end
        local myPos = myRoot.Position
        local closest, shortest = nil, math.huge

        local function checkNearest(character)
            if not IsAlive(character) then return end
            local part = GetAimPart(character)
            if not part then return end
            local d = (part.Position - myPos).Magnitude
            if d >= shortest then return end
            if not allow360 and not IsOnScreen(part) then return end
            closest, shortest = part, d
        end

        if _G.SilentAimTargetPlayers then
            for _, player in ipairs(Players:GetPlayers()) do
                if PlayerPassesFilters(player) then
                    checkNearest(player.Character)
                end
            end
        end
        if _G.SilentAimTargetMobs then
            local enemies = workspace:FindFirstChild("Enemies")
            if enemies then
                for _, enemy in ipairs(enemies:GetChildren()) do
                    checkNearest(enemy)
                end
            end
        end
        return closest
    end

    local origin = GetAimOrigin()
    local fov = _G.SilentAimFOV or 150
    local closest, shortest = nil, math.huge

    local function check(character)
        if not IsAlive(character) then return end
        local part = GetAimPart(character)
        if not part then return end
        local pos, onScreen = Camera:WorldToViewportPoint(part.Position)
        if onScreen then
            local dist = (Vector2.new(pos.X, pos.Y) - origin).Magnitude
            if dist <= fov and dist < shortest then closest, shortest = part, dist end
        end
    end

    if _G.SilentAimTargetPlayers then
        for _, player in ipairs(Players:GetPlayers()) do
            if PlayerPassesFilters(player) then
                check(player.Character)
            end
        end
    end
    if _G.SilentAimTargetMobs then
        local enemies = workspace:FindFirstChild("Enemies")
        if enemies then
            for _, enemy in ipairs(enemies:GetChildren()) do
                check(enemy)
            end
        end
    end
    return closest
end
GetClosestTargetToMouse = FindTarget

-- Aim prediction estimates velocity from recent position samples because scripted movement can make AssemblyLinearVelocity unreliable.
local PREDICT_WINDOW = 0.2        -- Position sampling window, in seconds.
local PREDICT_BASE = 0.1          -- Fixed lead time, in seconds.
local PREDICT_PROJECTILE = 800    -- Estimated skill projectile speed, in studs per second.
local PREDICT_MAX_TIME = 0.6      -- Maximum prediction time, in seconds.
local PREDICT_MAX_LEAD = 150      -- Maximum prediction distance, in studs.
local PREDICT_JUMP = 60           -- A larger one-frame jump resets the sample history.
local predictRoot, predictSamples = nil, {}
local aimPos, aimPosTarget = nil, nil

local function GetPredictedPosition(target)
    local pos = target.Position
    local root = target.Parent and target.Parent:FindFirstChild("HumanoidRootPart") or target
    local now, rootPos = os.clock(), root.Position
    local count = #predictSamples
    if root ~= predictRoot or (count > 0 and (rootPos - predictSamples[count].p).Magnitude > PREDICT_JUMP) then
        predictRoot = root
        table.clear(predictSamples)
    end
    predictSamples[#predictSamples + 1] = { t = now, p = rootPos }
    while #predictSamples > 2 and now - predictSamples[1].t > PREDICT_WINDOW do
        table.remove(predictSamples, 1)
    end
    local first = predictSamples[1]
    local dt = now - first.t
    if dt < 0.05 then return pos end
    local velocity = (rootPos - first.p) / dt
    local speed = velocity.Magnitude
    if speed < 1 then return pos end

    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    local dist = myRoot and (pos - myRoot.Position).Magnitude or 0
    local lead = math.min(PREDICT_BASE + LocalPlayer:GetNetworkPing() + dist / PREDICT_PROJECTILE, PREDICT_MAX_TIME)
    return pos + velocity * math.min(lead, PREDICT_MAX_LEAD / speed)
end

-- Prediction applies to skills only; remember the last skill key or M1/R action.
local SKILL_KEYS = {
    [Enum.KeyCode.Z] = true, [Enum.KeyCode.X] = true, [Enum.KeyCode.C] = true,
    [Enum.KeyCode.V] = true, [Enum.KeyCode.F] = true,
}
local lastAction, heldSkills = nil, {}
ConnectTracked(UIS.InputBegan, function(input)
    if UIS:GetFocusedTextBox() then return end
    if SKILL_KEYS[input.KeyCode] then
        heldSkills[input.KeyCode] = true
        lastAction = "skill"
    elseif (input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.R)
        and next(heldSkills) == nil then
        lastAction = "m1r"
    end
end)
ConnectTracked(UIS.InputEnded, function(input)
    heldSkills[input.KeyCode] = nil
end)
ConnectTracked(UIS.WindowFocusReleased, function()
    table.clear(heldSkills)
end)

-- Use the target's live position when prediction is off, the target changes, or M1/R is active.
local function GetAimPosition(target)
    if lastAction ~= "m1r" and aimPos and aimPosTarget == target then return aimPos end
    return target.Position
end

local MouseModuleInstance = ReplicatedStorage:FindFirstChild("Mouse")
local MouseModule = nil
if MouseModuleInstance then
    pcall(function() MouseModule = require(MouseModuleInstance) end)
end
local skillAimOn = false
if MouseModule and typeof(MouseModule) == "table" then
    pcall(function()
        local realStore = { Hit = rawget(MouseModule, "Hit"), Target = rawget(MouseModule, "Target") }
        local mmt = getrawmetatable(MouseModule)
        if mmt then setreadonly(mmt, false) else mmt = {}; setmetatable(MouseModule, mmt) end
        rawset(MouseModule, "Hit", nil); rawset(MouseModule, "Target", nil)
        mmt.__index = function(self, key)
            if key == "Hit" then
                if skillAimOn and currentSilentAimTarget and IsCurrentSkillEnabled() then return CFrame.new(GetAimPosition(currentSilentAimTarget)) end
                return realStore.Hit
            elseif key == "Target" then
                if skillAimOn and currentSilentAimTarget and IsCurrentSkillEnabled() then return currentSilentAimTarget end
                return realStore.Target
            end
        end
        mmt.__newindex = function(self, key, value)
            if key == "Hit" or key == "Target" then realStore[key] = value else rawset(self, key, value) end
        end
        setreadonly(mmt, true)
    end)
end

-- The __index hook is a hot path; return immediately when aiming is inactive.
local mouse = LocalPlayer:GetMouse()
local m1AimOn = false
local oldIndex
pcall(function()
    oldIndex = hookmetamethod(game, "__index", function(self, key)
        if not m1AimOn or self ~= mouse then
            return oldIndex(self, key)
        end
        local target = currentSilentAimTarget
        if not target or checkcaller() or not IsCurrentSkillEnabled() then
            return oldIndex(self, key)
        end
        if key == "Hit" then
            return CFrame.new(lastAction == "skill" and GetAimPosition(target) or target.Position)
        elseif key == "Target" then
            return target
        elseif key == "UnitRay" or key == "Origin" or key == "Direction" then
            local tp = lastAction == "skill" and GetAimPosition(target) or target.Position
            local cp = Camera.CFrame.Position
            if key == "Origin" then return cp end
            local dir = (tp - cp).Unit
            if key == "Direction" then return dir end
            return Ray.new(cp, dir)
        end
        return oldIndex(self, key)
    end)
end)

-- For off-screen targets, point the tracer toward the corresponding screen edge.
local function GetLineEnd(worldPos)
    local pos, onScreen = Camera:WorldToViewportPoint(worldPos)
    if onScreen then
        return Vector2.new(pos.X, pos.Y)
    end
    local rel = Camera.CFrame:PointToObjectSpace(worldPos)
    local dir = Vector2.new(rel.X, -rel.Y)
    if dir.Magnitude < 1e-3 then dir = Vector2.new(0, 1) end
    dir = dir.Unit
    local vs = Camera.ViewportSize
    local center = Vector2.new(vs.X / 2, vs.Y / 2)
    local margin = 20
    local sx = dir.X ~= 0 and (vs.X / 2 - margin) / math.abs(dir.X) or math.huge
    local sy = dir.Y ~= 0 and (vs.Y / 2 - margin) / math.abs(dir.Y) or math.huge
    return center + dir * math.min(sx, sy)
end

local TARGET_SCAN_INTERVAL = 0.05
local lastScanAt = 0
ConnectTracked(RunService.RenderStepped, function()
    if not RuntimeAlive() then return end
    local wantAim = _G.SilentAimM1R or _G.SilentAimSkill or _G.SeaEventAutoFight
    if not wantAim and not _G.SilentAimShowLine then
        currentSilentAimTarget = nil
        aimPos, aimPosTarget, predictRoot = nil, nil, nil
        m1AimOn, skillAimOn = false, false
        SkillAimHookActive = false
        if Line.Visible then Line.Visible = false end
        return
    end

    if wantAim then
        local now = os.clock()
        local cur = currentSilentAimTarget
        if now - lastScanAt >= TARGET_SCAN_INTERVAL or (cur and not cur.Parent) then
            lastScanAt = now
            currentSilentAimTarget = FindTarget()
        end
    else
        currentSilentAimTarget = nil
    end
    m1AimOn = _G.SilentAimM1R == true and currentSilentAimTarget ~= nil
    skillAimOn = _G.SilentAimSkill == true or _G.SeaEventAutoFight == true
    SkillAimHookActive = skillAimOn and _G.SilentAimTargetPos ~= nil

    local target = currentSilentAimTarget
    if target and target.Parent and _G.SilentAimPredict then
        aimPos, aimPosTarget = GetPredictedPosition(target), target
    else
        aimPos, aimPosTarget = nil, nil
        predictRoot = nil
    end
    if _G.SilentAimShowLine and target and target.Parent then
        local origin = GetAimOrigin()
        Line.From = origin
        Line.To = GetLineEnd(GetAimPosition(target))
        Line.Visible = true
    elseif Line.Visible then
        Line.Visible = false
    end
end)
end

local LockHotkey = {
    gui = nil,
    panel = nil,
    title = nil,
    status = nil,
    info = nil,
    btn = nil,
    conns = {},
    conn = nil,
    active = false,
    target = nil,
    distance = 0,
    uiTick = 0,
}

local function GetLockHotkeyName()
    local hotkey = _G.LockHotkeyKey or "H"
    if type(hotkey) ~= "string" then hotkey = "H" end
    hotkey = tostring(hotkey):upper()
    if hotkey == "" or hotkey == "NONE" then hotkey = "H" end
    return hotkey
end

local function DestroyLockHotkeyGui()
    for _, conn in pairs(LockHotkey.conns) do
        pcall(function() conn:Disconnect() end)
    end
    table.clear(LockHotkey.conns)
    if LockHotkey.gui then
        pcall(function() LockHotkey.gui:Destroy() end)
    end
    LockHotkey.gui = nil
    LockHotkey.panel = nil
    LockHotkey.title = nil
    LockHotkey.status = nil
    LockHotkey.info = nil
    LockHotkey.btn = nil
end

local function LockHotkeyUpdateUI()
    local status = LockHotkey.status
    local info = LockHotkey.info
    local btn = LockHotkey.btn
    local title = LockHotkey.title
    if not status or not info or not btn then return end
    local hotkeyText = GetLockHotkeyName()
    if title then
        title.Text = L("Quick Hotkey Lock")
    end
    if LockHotkey.active and LockHotkey.target then
        status.Text = L("Locking: ") .. LockHotkey.target.Name
        status.TextColor3 = Color3.fromRGB(90, 255, 140)
        info.Text = L("Distance: ") .. math.floor(LockHotkey.distance) .. L("m") .. "  |  " .. L("Hotkey: ") .. hotkeyText
        btn.Text = L("Unlock")
        btn.BackgroundColor3 = Color3.fromRGB(160, 50, 50)
    elseif LockHotkey.active then
        status.Text = L("Locking...")
        status.TextColor3 = Color3.fromRGB(255, 200, 70)
        info.Text = L("Hotkey: ") .. hotkeyText
        btn.Text = L("Unlock")
        btn.BackgroundColor3 = Color3.fromRGB(160, 50, 50)
    else
        status.Text = L("Not Locked")
        status.TextColor3 = Color3.fromRGB(255, 95, 95)
        info.Text = L("Hotkey: ") .. hotkeyText .. "  |  " .. L("Press the key to lock")
        btn.Text = L("Start Lock")
        btn.BackgroundColor3 = Color3.fromRGB(45, 120, 70)
    end
end

local function LockHotkeyStopLoop()
    LockHotkey.active = false
    ChaseAPI.HotkeyTarget = nil
    if ChaseAPI.Stop then ChaseAPI.Stop() end
    StopTween()
    LockHotkey.target = nil
    LockHotkey.distance = 0
    LockHotkeyUpdateUI()
end

local function LockHotkeyStartLoop()
    if LockHotkey.active then return end

    local firstTarget = GetClosestTargetToMouse()
    local targetPlayer = nil
    if firstTarget then
        local tc = firstTarget.Parent
        if tc and tc:IsA("Model") then
            targetPlayer = Players:GetPlayerFromCharacter(tc)
        end
    end
    if not targetPlayer then
        WindUI:Notify({ Title = L("Quick Hotkey Lock"), Content = L("Select target player first"), Duration = 1.5 })
        return
    end

    LockHotkey.target = targetPlayer
    LockHotkey.active = true
    LockHotkey.uiTick = 0
    LockHotkeyUpdateUI()

    ChaseAPI.HotkeyTarget = targetPlayer
    ChaseAPI.Start("hotkey")

    SpawnTracked(function()
        while RuntimeAlive() and LockHotkey.active do
            task.wait(0.1)
            local tPlayer = LockHotkey.target
            if not tPlayer or not tPlayer.Parent or not tPlayer.Character then
                LockHotkeyStopLoop()
                break
            end
            local tHum = tPlayer.Character:FindFirstChildOfClass("Humanoid")
            local tHRP = tPlayer.Character:FindFirstChild("HumanoidRootPart")
            if not tHRP or (tHum and tHum.Health <= 0) then
                LockHotkeyStopLoop()
                break
            end
            local myChar = LocalPlayer.Character
            local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
            if myHRP then
                LockHotkey.distance = (tHRP.Position - myHRP.Position).Magnitude
            end
            LockHotkeyUpdateUI()
        end
    end)
end

local function CreateLockHotkeyGui()
    DestroyLockHotkeyGui()

    local parentGui
    pcall(function()
        if gethui then
            parentGui = gethui()
        end
    end)
    if not parentGui then
        pcall(function()
            parentGui = game:GetService("CoreGui")
        end)
    end
    if not parentGui then
        parentGui = LocalPlayer:FindFirstChild("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui")
    end

    local sgui = Instance.new("ScreenGui")
    sgui.Name = "LockHotkeyGui"
    sgui.ResetOnSpawn = false
    sgui.IgnoreGuiInset = true
    sgui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    sgui.DisplayOrder = 999
    sgui.DescendantAdded:Connect(function(d)
        if d:IsA("GuiBase2d") then d.AutoLocalize = false end
    end)
    sgui.AutoLocalize = false
    sgui.Parent = parentGui
    pcall(function()
        if syn and syn.protect_gui then
            syn.protect_gui(sgui)
        elseif protect_gui then
            protect_gui(sgui)
        end
    end)

    local panel = Instance.new("Frame")
    panel.Name = "Panel"
    panel.AnchorPoint = Vector2.new(0, 1)
    panel.Position = UDim2.new(0, 14, 1, -18)
    panel.Size = UDim2.new(0, 250, 0, 112)
    panel.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
    panel.BackgroundTransparency = 0.12
    panel.BorderSizePixel = 0
    panel.Active = true
    panel.Parent = sgui

    local panelCorner = Instance.new("UICorner")
    panelCorner.CornerRadius = UDim.new(0, 10)
    panelCorner.Parent = panel

    local panelStroke = Instance.new("UIStroke")
    panelStroke.Color = Color3.fromRGB(255, 150, 55)
    panelStroke.Thickness = 1.2
    panelStroke.Transparency = 0.15
    panelStroke.Parent = panel

    local titleBar = Instance.new("Frame")
    titleBar.Name = "TitleBar"
    titleBar.Size = UDim2.new(1, 0, 0, 28)
    titleBar.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
    titleBar.BackgroundTransparency = 0.15
    titleBar.BorderSizePixel = 0
    titleBar.Active = true
    titleBar.Parent = panel

    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(0, 10)
    titleCorner.Parent = titleBar

    local titleFix = Instance.new("Frame")
    titleFix.Size = UDim2.new(1, 0, 0, 12)
    titleFix.Position = UDim2.new(0, 0, 1, -12)
    titleFix.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
    titleFix.BackgroundTransparency = 0.15
    titleFix.BorderSizePixel = 0
    titleFix.Parent = titleBar

    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.BackgroundTransparency = 1
    title.Size = UDim2.new(1, -12, 1, 0)
    title.Position = UDim2.new(0, 10, 0, 0)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 14
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextColor3 = Color3.fromRGB(255, 190, 95)
    title.Text = L("Quick Hotkey Lock")
    title.Parent = titleBar

    local status = Instance.new("TextLabel")
    status.Name = "Status"
    status.BackgroundTransparency = 1
    status.Position = UDim2.new(0, 12, 0, 36)
    status.Size = UDim2.new(1, -24, 0, 20)
    status.Font = Enum.Font.GothamBold
    status.TextSize = 14
    status.TextXAlignment = Enum.TextXAlignment.Left
    status.TextColor3 = Color3.fromRGB(255, 95, 95)
    status.Text = L("Not Locked")
    status.Parent = panel

    local info = Instance.new("TextLabel")
    info.Name = "Info"
    info.BackgroundTransparency = 1
    info.Position = UDim2.new(0, 12, 0, 56)
    info.Size = UDim2.new(1, -24, 0, 16)
    info.Font = Enum.Font.Gotham
    info.TextSize = 12
    info.TextXAlignment = Enum.TextXAlignment.Left
    info.TextColor3 = Color3.fromRGB(190, 190, 200)
    info.Text = ""
    info.Parent = panel

    local btn = Instance.new("TextButton")
    btn.Name = "ToggleBtn"
    btn.Position = UDim2.new(0, 12, 1, -32)
    btn.Size = UDim2.new(1, -24, 0, 24)
    btn.BackgroundColor3 = Color3.fromRGB(45, 120, 70)
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = true
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Text = L("Start Lock")
    btn.Parent = panel

    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 6)
    btnCorner.Parent = btn

    LockHotkey.gui = sgui
    LockHotkey.panel = panel
    LockHotkey.title = title
    LockHotkey.status = status
    LockHotkey.info = info
    LockHotkey.btn = btn

    LockHotkey.conns.btn = btn.MouseButton1Click:Connect(function()
        if LockHotkey.active then
            LockHotkeyStopLoop()
        else
            LockHotkeyStartLoop()
        end
    end)

    local dragging = false
    local dragStart = Vector2.zero
    local startPos = UDim2.new()
    LockHotkey.conns.dragBegin = titleBar.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        dragging = true
        dragStart = Vector2.new(input.Position.X, input.Position.Y)
        startPos = panel.Position
        local ended
        ended = input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
                if ended then ended:Disconnect() end
            end
        end)
    end)
    LockHotkey.conns.dragMove = ConnectTracked(UIS.InputChanged, function(input)
        if not dragging then return end
        if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStart
        panel.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end)

    LockHotkeyUpdateUI()
end

local function StartLockHotkey()
    if not LockHotkey.gui or not LockHotkey.gui.Parent then
        CreateLockHotkeyGui()
    else
        LockHotkeyUpdateUI()
    end

    if LockHotkey.conn then return end
    LockHotkey.conn = ConnectTracked(UIS.InputBegan, function(input)
        if not _G.LockHotkey then return end
        if UIS:GetFocusedTextBox() then return end
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if input.KeyCode.Name:upper() ~= GetLockHotkeyName() then return end
        if LockHotkey.active then
            LockHotkeyStopLoop()
        else
            LockHotkeyStartLoop()
        end
    end)
end

local function StopLockHotkey()
    LockHotkeyStopLoop()
    if LockHotkey.conn then
        LockHotkey.conn:Disconnect()
        LockHotkey.conn = nil
    end
    DestroyLockHotkeyGui()
end

RJR[L("ESP Draw")]:Divider()
do
local FOVSection = RJR[L("ESP Draw")]:Section({ Title = L("Aimbot Range Settings") })

CreateToggleWithHotkey(FOVSection, {
    Title = L("Show FOV Range"),
    Value = _G.SilentAimShowFOV,
    Callback = function(v)
        c.Visible = v
        _G.SilentAimShowFOV = v
        SaveConfiguration()
    end
}, "SilentAimShowFOV")

FOVSection:Dropdown(LDropdown({
    Title = L("FOV Position"),
    Values = {"Follow Mouse", "Screen Center"},
    Value = _G.FOVMode,
    Callback = function(v)
        _G.FOVMode = v
        _G.SilentAimFOVMode = v
        SaveConfiguration()
    end
}))

FOVSection:Slider({
    Title = L("FOV Radius"),
    Value = {
        Min = 10,
        Max = 1500,
        Default = _G.SilentAimFOV or 150
    },
    Callback = function(value)
        c.Radius = value
        _G.SilentAimFOV = value
        SaveConfiguration()
    end
})

FOVSection:Colorpicker({
    Title = L("FOV Range Color"),
    Default = Color3.fromRGB(255, 0, 0),
    Callback = function(v)
        c.Color = v
    end
})

RJR[L("ESP Draw")]:Divider()

local AimSection = RJR[L("ESP Draw")]:Section({ Title = L("Aimbot Settings") })

CreateToggleWithHotkey(AimSection, {
    Title = L("M1 R Aimbot"),
    Value = ConfigGet("SilentAimM1R"),
    Callback = Bind("SilentAimM1R")
}, "SilentAimM1R")

CreateToggleWithHotkey(AimSection, {
    Title = L("Skill Aimbot"),
    Value = ConfigGet("SilentAimSkill"),
    Callback = Bind("SilentAimSkill")
}, "SilentAimSkill")

AimSection:Dropdown({
    Title = L("Aimbot Skills"),
    Values = {"Z", "X", "C", "V", "F"},
    Value = ConfigGet("SilentAimSkills"),
    Multi = true,
    Callback = Bind("SilentAimSkills")
})

AimSection:Dropdown(LDropdown({
    Title = L("Silent Aim Method"),
    Values = {"Closest to Mouse", "Closest Player", "Selected Player"},
    Value = ConfigGet("SilentAimMethod") or "Closest to Mouse",
    Callback = Bind("SilentAimMethod")
}))

CreateToggleWithHotkey(AimSection, {
    Title = L("360° Aim"),
    Desc = L("On: Nearest/Selected mode can lock off-screen targets. Off: on-screen only"),
    Value = ConfigGet("SilentAim360"),
    Callback = Bind("SilentAim360")
}, "SilentAim360")

CreateToggleWithHotkey(AimSection, {
    Title = L("Aim Prediction"),
    Desc = L("Leads moving targets automatically based on speed, distance and ping (skills only)"),
    Value = ConfigGet("SilentAimPredict"),
    Callback = Bind("SilentAimPredict")
}, "SilentAimPredict")

CreateToggleWithHotkey(AimSection, {
    Title = L("Target Players"),
    Value = ConfigGet("SilentAimTargetPlayers"),
    Callback = Bind("SilentAimTargetPlayers")
}, "SilentAimTargetPlayers")

CreateToggleWithHotkey(AimSection, {
    Title = L("Target NPCs"),
    Value = ConfigGet("SilentAimTargetMobs"),
    Callback = Bind("SilentAimTargetMobs")
}, "SilentAimTargetMobs")

CreateToggleWithHotkey(AimSection, {
    Title = L("Team Check"),
    Value = ConfigGet("SilentAimTeamCheck"),
    Callback = Bind("SilentAimTeamCheck")
}, "SilentAimTeamCheck")

CreateToggleWithHotkey(AimSection, {
    Title = L("Exclude PvP Disabled"),
    Value = ConfigGet("SilentAimExcludePVP"),
    Callback = Bind("SilentAimExcludePVP")
}, "SilentAimExcludePVP")

CreateToggleWithHotkey(AimSection, {
    Title = L("Exclude Safe Zone"),
    Value = ConfigGet("SilentAimExcludeSafeZone"),
    Callback = Bind("SilentAimExcludeSafeZone")
}, "SilentAimExcludeSafeZone")

CreateToggleWithHotkey(AimSection, {
    Title = L("Show Lock Line"),
    Value = ConfigGet("SilentAimShowLine"),
    Callback = Bind("SilentAimShowLine")
}, "SilentAimShowLine")

AimSection:Dropdown({
    Title = L("Target Part"),
    Values = {"HumanoidRootPart", "Head", "Torso", "UpperTorso", "LowerTorso"},
    Value = ConfigGet("SilentAimPart"),
    Callback = Bind("SilentAimPart")
})

RJR[L("ESP Draw")]:Divider()

local SilentAimPlayerDropdown = RJR[L("ESP Draw")]:Dropdown({
    Title = L("Select Aimbot Player"),
    Values = GetPlayerList(),
    Value = _G.SilentAimSelectedPlayer,
    Callback = function(v)
        _G.SilentAimSelectedPlayer = v or ""
        SaveConfiguration()
    end
})

RJR[L("ESP Draw")]:Button({
    Title = L("Refresh Player List"),
    Callback = function()
        local newPlayerList = GetPlayerList()
        if SilentAimPlayerDropdown and SilentAimPlayerDropdown.Refresh then
            SilentAimPlayerDropdown:Refresh(newPlayerList, true)
        end
        if _G.SilentAimSelectedPlayer ~= "" and SilentAimPlayerDropdown and SilentAimPlayerDropdown.SetValue then
            for _, name in ipairs(newPlayerList) do
                if name == _G.SilentAimSelectedPlayer then
                    pcall(function() SilentAimPlayerDropdown:SetValue(_G.SilentAimSelectedPlayer) end)
                    break
                end
            end
        end
    end
})
end

CreateToggleWithHotkey(RJR[L("ESP Draw")], {
    Title = L("Hotkey Lock"),
    Value = _G.LockHotkey,
    Callback = function(v)
        _G.LockHotkey = v
        if v then
            StartLockHotkey()
        else
            StopLockHotkey()
        end
        SaveConfiguration()
    end
}, "LockHotkey")

RJR[L("ESP Draw")]:Keybind({
    Title = L("Lock Hotkey"),
    Value = _G.LockHotkeyKey or "H",
    Callback = function(v)
        _G.LockHotkeyKey = v
        LockHotkeyUpdateUI()
        SaveConfiguration()
    end
})

if _G.LockHotkey then StartLockHotkey() end

RJR[L("ESP Draw")]:Divider()

do
    local autoSoruConn = nil

    local function soruTo(targetPosition)
        local Character = LocalPlayer.Character
        if not Character then return end

        local HumanoidRootPart = Character:FindFirstChild("HumanoidRootPart")
        local Humanoid = Character:FindFirstChild("Humanoid")
        if not HumanoidRootPart or not Humanoid or Humanoid.Health <= 0 then return end

        local startCFrame = HumanoidRootPart.CFrame
        local finalCFrame = (startCFrame - startCFrame.Position) + targetPosition + Vector3.new(0, HumanoidRootPart.Size.Y * 1.5, 0)

        ReplicatedStorage.Remotes.CommE:FireServer(
            "Soru",
            startCFrame,
            finalCFrame,
            workspace:GetServerTimeNow(),
            math.random(1, 999999999)
        )
    end

    local function soruToClosestPlayer()
        local closestPlayer, shortestDistance = nil, math.huge
        local Character = LocalPlayer.Character
        local myRoot = Character and Character:FindFirstChild("HumanoidRootPart")
        if not myRoot then return end
        local myPos = myRoot.Position

        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                local otherChar = player.Character
                local otherHum = otherChar and otherChar:FindFirstChild("Humanoid")
                local otherRoot = otherChar and otherChar:FindFirstChild("HumanoidRootPart")
                if otherHum and otherRoot and otherHum.Health > 0 then
                    local distance = (otherRoot.Position - myPos).Magnitude
                    if distance < shortestDistance then
                        shortestDistance = distance
                        closestPlayer = player
                    end
                end
            end
        end

        local targetChar = closestPlayer and closestPlayer.Character
        local targetRoot = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
        if targetRoot then
            soruTo((targetRoot.CFrame * CFrame.new(0, 0, 3)).Position)
        end
    end

    local function startAutoSoru()
        if autoSoruConn then return end
        autoSoruConn = SpawnTracked(function()
            while RuntimeAlive() and _G.AutoSoru do
                pcall(soruToClosestPlayer)
                task.wait(1)
            end
            autoSoruConn = nil
        end)
    end

    local function stopAutoSoru()
        _G.AutoSoru = false
        autoSoruConn = nil
    end

    CreateToggleWithHotkey(RJR[L("ESP Draw")], {
        Title = L("Auto Soru"),
        Desc = "",
        Value = _G.AutoSoru,
        Callback = function(v)
            _G.AutoSoru = v
            if v then
                startAutoSoru()
            else
                stopAutoSoru()
            end
            SaveConfiguration()
        end
    }, "AutoSoru")

    if _G.AutoSoru then startAutoSoru() end
end

task.defer(function()
    SaveConfig(true)
    WindUI:Notify({ Title = L("Save Config"), Content = L("Auto Save On"), Duration = 3 })
end)
end)
