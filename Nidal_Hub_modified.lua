---open source

RunService = game:GetService("RunService")
HttpService = game:GetService("HttpService")
Players = game:GetService("Players")
ReplicatedStorage = game:GetService("ReplicatedStorage")
Workspace = game:GetService("Workspace")
UIS = game:GetService("UserInputService")
LocalPlayer = Players.LocalPlayer
CONFIG_FILE = "RJR_NEW_C.json"

local World1 = game.PlaceId == 2753915549 or game.PlaceId == 85211729168715
local World2 = game.PlaceId == 4442272183 or game.PlaceId == 79091703265657
local World3 = game.PlaceId == 7449423635 or game.PlaceId == 100117331123089


local ConfigTransient = {
    SelectPly    = true,
    TeleportPly  = true,
    SpectatePlys = true,
}

local Defaults = {
    FastAttackMode          = "模式2(部分账号失效用)",
    FastAttackMobs          = true,
    FastAttackPlayers       = true,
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
    BoneBringNPCs            = false,
    AutoRandomBone           = false,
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
    ESP_Layout              = "经典",
    ESP_Avatar              = false,
    ESP_AvatarSide          = "右边",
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
    BringMobs               = false,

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
    SilentAimFOVMode        = "跟随鼠标",
    SilentAimTeamCheck      = false,
    SilentAimExcludePVP     = false,
    SilentAimExcludeSafeZone = false,
    SilentAimMethod         = "鼠标最近的玩家",
    SilentAim360            = false,
    SilentAimPredict        = false,

    ServerRegion            = "Singapore",
    HopPlayerRange          = "1-12",
    HopBountyRange          = "大于3m",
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

task.spawn(function()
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

local Translations = {
    ["人挤人中心"] = "Nidal Hub",
    ["主要功能"] = "Main",
    ["杀戮光环"] = "Aura",
    ["ESP"] = "ESP",
    ["FOV"] = "ESP Draw",
    ["绘制"] = "ESP Draw",
    ["传送"] = "Teleport",
    ["杂项"] = "Misc",
    ["服务器"] = "Server",
    ["设置"] = "Settings",
    ["商店"] = "Shop",

    ["快速攻击模式"] = "Fast Attack Mode",
    ["快速攻击攻击怪物"] = "Fast Attack Mobs",
    ["快速攻击攻击玩家"] = "Fast Attack Players",
    ["枪械m1攻击怪物"] = "Gun M1 Mobs",
    ["枪械m1攻击玩家"] = "Gun M1 Players",
    ["枪械 m1 发射间隔"] = "Gun M1 Fire Interval",
    ["果实m1"] = "Fruit M1",
    ["虚空果实m1"] = "Void Fruit M1",
    ["模式1"] = "Mode 1",
    ["模式2(部分账号失效用)"] = "Mode 2 (fails on some accounts)",
    ["聚怪"] = "Mob Gather",

    ["移动速度"] = "Move Speed",
    ["加速开关"] = "Speed Boost",
    ["跳跃高度"] = "Jump Height",
    ["高跳开启"] = "High Jump",
    ["无限跳跃"] = "Infinite Jump",
    ["穿墙"] = "Noclip",
    ["船穿墙"] = "Boat Noclip",
    ["飞行"] = "Fly",
    ["飞行速度"] = "Fly Speed",
    ["自动武装色"] = "Auto Haki",
    ["自动开启见闻色(静默)"] = "Auto Ken (Silent)",
    ["自动 V3"] = "Auto V3",
    ["自动 V4"] = "Auto V4",
    ["自动瞬步"] = "Auto Soru",
    ["逃跑血量阈值(%)"] = "Flee HP Threshold (%)",

    ["ESP 开关"] = "ESP Toggle",
    ["显示玩家名字"] = "Show Player Name",
    ["显示玩家等级"] = "Show Player Level",
    ["显示玩家赏金"] = "Show Bounty",
    ["显示恶魔果实"] = "Show Fruit",
    ["显示距离"] = "Show Distance",
    ["显示血量"] = "Show HP",
    ["高亮显示玩家"] = "Highlight Players",
    ["高亮颜色"] = "Highlight Color",
    ["ESP 字体大小"] = "ESP Text Size",
    ["ESP 排版"] = "ESP Layout",
    ["经典"] = "Classic",
    ["血条样式"] = "HP Bar Style",
    ["名字颜色"] = "Name Color",
    ["等级颜色"] = "Level Color",
    ["赏金颜色"] = "Bounty Color",
    ["果实颜色"] = "Fruit Color",
    ["距离颜色"] = "Distance Color",
    ["血量颜色"] = "HP Color",
    ["显示玩家头像"] = "Show Player Avatar",
    ["头像位置"] = "Avatar Position",
    ["左边"] = "Left",
    ["右边"] = "Right",

    ["视角缩放距离"] = "Camera Zoom",
    ["冲刺无冷却"] = "Dodge No Cooldown",
    ["冲刺距离修改开关"] = "Dash Length Toggle",
    ["冲刺距离"] = "Dash Length",
    ["减画质"] = "Reduce Graphics",
    ["移除岩浆 (需重进恢复)"] = "Remove Lava (rejoin to restore)",
    ["移除雾 (需重进恢复)"] = "Remove Fog (rejoin to restore)",
    ["水上行走"] = "Walk on Water",
    ["删除水面"] = "Remove Water Surface",
    ["解帧数限制 (仅电脑)"] = "Unlock FPS (PC only)",
    ["左键位移"] = "Left-Click Dash",

    ["选择目标玩家"] = "Select Target Player",
    ["刷新玩家列表"] = "Refresh Player List",
    ["观战玩家"] = "Spectate Player",
    ["平滑传送至玩家"] = "Tween TP to Player",
    ["统一传送速度"] = "Tween Speed",
    ["锁人2"] = "Lock 2",
    ["传送至最近玩家"] = "TP to Nearest Player",
    ["锁人2开启"] = "Lock 2 Started",
    ["锁人2关闭"] = "Lock 2 Stopped",
    ["最近玩家传送开启"] = "Nearest TP Started",
    ["最近玩家传送关闭"] = "Nearest TP Stopped",
    ["已停止锁定目标"] = "Stopped locking target",
    ["平滑追踪目标，近距离自动锁定"] = "Smooth chase, auto lock when close",
    ["平滑追踪最近的玩家"] = "Smoothly chases the nearest player",
    ["X轴偏移"] = "X Offset",
    ["Y轴偏移"] = "Y Offset",
    ["Z轴偏移"] = "Z Offset",
    ["豪宅"] = "Mansion",
    ["天鹅房间"] = "Swan Room",
    ["鬼船"] = "Ship Inside",
    ["僵尸岛"] = "Ship Outside",
    ["海洋城堡"] = "Castle of the Sea",
    ["海龟豪宅"] = "Turtle Mansion",
    ["司法"] = "Justice",
    ["九头蛇"] = "Hydra",

    ["自瞄范围设置"] = "Aimbot Range Settings",
    ["显示 FOV 范围"] = "Show FOV Range",
    ["FOV 位置"] = "FOV Position",
    ["FOV 半径大小"] = "FOV Radius",
    ["FOV 范围颜色"] = "FOV Range Color",
    ["自瞄设置"] = "Aimbot Settings",
    ["M1 自瞄"] = "M1 Aimbot",
    ["技能自瞄"] = "Skill Aimbot",
    ["指定技能自瞄"] = "Aimbot Skills",
    ["瞄准玩家"] = "Target Players",
    ["瞄准 NPC"] = "Target NPCs",
    ["团队检测"] = "Team Check",
    ["排除未开启pvp"] = "Exclude PvP Disabled",
    ["排除安全区"] = "Exclude Safe Zone",
    ["显示锁定红线"] = "Show Lock Line",
    ["360°瞄准"] = "360° Aim",
    ["自瞄预判"] = "Aim Prediction",
    ["根据目标移动速度、距离和延迟, 自动瞄准目标前方 (只对技能生效)"] = "Leads moving targets automatically based on speed, distance and ping (skills only)",
    ["开启后「最近的玩家/选择玩家」可锁屏幕外目标, 关闭只锁视野内"] = "On: Nearest/Selected mode can lock off-screen targets. Off: on-screen only",
    ["瞄准部位"] = "Target Part",
    ["静默瞄准方法"] = "Silent Aim Method",
    ["鼠标最近的玩家"] = "Closest to Mouse",
    ["最近的玩家"] = "Closest Player",
    ["选择玩家"] = "Selected Player",
    ["跟随鼠标"] = "Follow Mouse",
    ["屏幕中心"] = "Screen Center",

    ["快捷键锁人"] = "Hotkey Lock",
    ["锁人快捷键"] = "Lock Hotkey",
    ["快捷锁人"] = "Quick Hotkey Lock",
    ["未锁定"] = "Not Locked",
    ["距离: "] = "Distance: ",
    ["米"] = "m",
    ["快捷键: "] = "Hotkey: ",
    ["按下按键开始锁定"] = "Press the key to lock",
    ["解除锁定"] = "Unlock",
    ["开始锁定"] = "Start Lock",
    ["正在锁人: "] = "Locking: ",
    ["正在锁人..."] = "Locking...",
    ["环绕锁人"] = "Orbit Lock",
    ["M1 R 自瞄"] = "M1 R Aimbot",
    ["选择瞄准玩家"] = "Select Aimbot Player",

    ["重置数据"] = "Reset Stats",
    ["重置种族"] = "Reroll Race",
    ["切换海盗"] = "Join Pirates",
    ["切换海军"] = "Join Marines",
    ["更换吸血鬼"] = "Change to Ghoul",
    ["更换机器人"] = "Change to Cyborg",

    ["重进服务器"] = "Rejoin Server",
    ["选择服务器区域"] = "Select Server Region",
    ["跳服时搜索的服务器区域"] = "Server region used when hopping",
    ["跳服时过滤人数范围"] = "Player-count range filter when hopping",
    ["跳服时过滤赏金范围"] = "Bounty range filter when hopping",
    ["选择人数"] = "Select Players",
    ["人数设置"] = "Players Setting",
    ["选择赏金"] = "Select Bounty",
    ["赏金设置"] = "Bounty Setting",
    ["跳服"] = "Server Hop",
    ["服务器id"] = "Server ID",
    ["输入服务器id"] = "Enter Server ID",
    ["加入服务器 id"] = "Join Server ID",
    ["自动跳服"] = "Auto Server Hop",
    ["准备跳服..."] = "Preparing server hop...",
    ["设置区域为: "] = "Region set to: ",
    ["区域设置"] = "Region Settings",
    ["已切换为: "] = "Switched to: ",
    ["跳服失败"] = "Server hop failed",
    ["请重新加入游戏"] = "Please rejoin the game",
    ["匹配到服务器"] = "Matched Server",
    ["未找到匹配的服务器"] = "No matching server found",
    ["地区: "] = "Region: ",
    ["人数: "] = "Players: ",
    ["赏金: "] = "Bounty: ",
    ["大于3m"] = ">3M",
    ["大于5m"] = ">5M",
    ["大于10m"] = ">10M",
    ["大于15m"] = ">15M",
    ["大于25m"] = ">25M",
    ["大于35m"] = ">35M",
    ["大于50m"] = ">50M",

    ["窗口切换键"] = "Toggle Window Key",
    ["切换窗口显示状态"] = "Toggle window visibility",
    ["选择主题"] = "Select Theme",
    ["保存配置"] = "Save Config",
    ["加载配置"] = "Load Config",
    ["加载完成"] = "Loaded",
    ["自动保存已开启"] = "Auto Save On",


    ["自动逃跑/袭击"] = "Auto Flee / Raid",
    ["取出果实: 已取出 "] = "Unstore fruit: took out ",
    ["取出果实: 取出失败"] = "Unstore fruit: failed to take one out",
    ["副本: 召唤袭击"] = "Raid: summoning",
    ["副本: 未找到袭击按钮"] = "Raid: summon button not found",
    ["副本: 召唤失败"] = "Raid: summon failed",
    ["副本: 没有袭击芯片"] = "Raid: no raid chip",

    ["复制成功"] = "Copied",
    ["已复制当前服务器ID"] = "Current server ID copied",
    ["操作失败"] = "Operation Failed",
    ["请先输入服务器ID"] = "Please enter server ID first",
    ["请先选择目标玩家"] = "Select target player first",
    ["已设置为"] = "Set to",
    ["未授权"] = "Unauthorized",
    ["该功能仅限授权用户"] = "Authorized users only",
    ["观战中断"] = "Spectate Interrupted",
    ["观战结束"] = "Spectate Ended",
    ["目标玩家不存在/角色消失"] = "Target player not found",
    ["已恢复本地视角"] = "Camera restored",
    ["传送开启"] = "Teleport Started",
    ["传送关闭"] = "Teleport Stopped",
    ["已开始传送玩家（偏移X:"] = "Started teleporting player (offset X:",
    ["已停止传送目标玩家"] = "Stopped teleporting to target",

    ["开始"] = "Start",
    ["停止"] = "Stop",
    ["加速"] = "Speed Up",
    ["减速"] = "Slow Down",
    ["关闭"] = "Close",
    ["隐藏"] = "Hide",
    ["显示"] = "Show",

    ["水果: "] = "Fruit: ",
    ["生命 "] = "HP ",
    ["海军"] = "Marine",
    ["海贼"] = "Pirate",
    ["⚔ PVP已开启 "] = "⚔ PvP On ",
    ["PvP已关闭 "] = "PvP Off ",
}

local ActiveLanguage = "Chinese"
do
    local requested
    if typeof(getgenv) == "function" then
        local ok, env = pcall(getgenv)
        if ok and type(env) == "table" then
            requested = env.Language
        end
    end
    if requested == nil then
        requested = _G.Language
    end
    if type(requested) == "string" then
        local normalized = requested:lower()
        if normalized == "english" or normalized == "en" or requested == "英文" then
            ActiveLanguage = "English"
        end
    end
end

local function L(text)
    if ActiveLanguage == "English" then
        local translated = Translations[text]
        if translated ~= nil then
            return translated
        end
    end
    return text
end

-- 下拉框: 选项显示翻译后的文字, 回调里换回原始(中文)值, 配置和逻辑不受语言影响
function LDropdown(opts)
    if ActiveLanguage ~= "English" or type(opts.Values) ~= "table" then
        return opts
    end
    local back = {}
    local shown = {}
    for i, v in ipairs(opts.Values) do
        local t = L(v)
        shown[i] = t
        back[t] = v
    end
    opts.Values = shown
    local function toShown(v)
        if type(v) == "string" then return L(v) end
        if type(v) == "table" then
            local r = {}
            for i, x in ipairs(v) do r[i] = L(x) end
            return r
        end
        return v
    end
    local function toRaw(v)
        if type(v) == "string" then return back[v] or v end
        if type(v) == "table" then
            local r = {}
            for i, x in ipairs(v) do r[i] = back[x] or x end
            return r
        end
        return v
    end
    opts.Value = toShown(opts.Value)
    local cb = opts.Callback
    if cb then
        opts.Callback = function(v, ...)
            return cb(toRaw(v), ...)
        end
    end
    return opts
end

_G.FOVMode = _G.SilentAimFOVMode or "跟随鼠标"
local WindUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/realkismile/RJRHub/refs/heads/main/UI"))()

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

local RJR = {
    [L("主要功能")] = Window:Tab({ Title = L("主要功能"), Icon = "zap" }),
    [L("杀戮光环")] = Window:Tab({ Title = L("杀戮光环"), Icon = "flame" }),
    ["Raid"] = Window:Tab({ Title = "Raid", Icon = "swords" }),
    ["Bone"] = Window:Tab({ Title = "Bone", Icon = "skull" }),
    ["ESP"]     = Window:Tab({ Title = "ESP", Icon = "eye" }),
    [L("绘制")]     = Window:Tab({ Title = L("FOV"), Icon = "target" }),
    [L("传送")]     = Window:Tab({ Title = L("传送"), Icon = "map-pin" }),
    [L("杂项")]     = Window:Tab({ Title = L("杂项"), Icon = "sliders-horizontal" }),
    [L("商店")]     = Window:Tab({ Title = L("商店"), Icon = "shopping-bag" }),
    [L("服务器")]   = Window:Tab({ Title = L("服务器"), Icon = "server" }),
    [L("设置")]     = Window:Tab({ Title = L("设置"), Icon = "settings" }),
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

UIS.InputBegan:Connect(function(input)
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

local function RaidAttackEnabled()
    -- Auto Complete must keep the raid attack loop enabled even if the game
    -- temporarily streams out the Locations folder between island transitions.
    if _G.RaidAutoComplete == true then return true end
    local islandIndex = GetActiveRaidIsland()
    return _G.RaidInstantKill45 == true and (islandIndex == 4 or islandIndex == 5)
end

task.spawn(function()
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
            folder.ChildAdded:Connect(checkChild)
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

local function GetTargets()
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return {} end
    local targets = {}
    local myPos = root.Position
    local seenTargets = {}
    local function collect(container, include, boneOnly)
        if not container or not include then return end
        local candidates = {}
        for _, child in ipairs(container:GetChildren()) do
            if child:IsA("Model") then candidates[#candidates + 1] = child end
        end
        for _, descendant in ipairs(container:GetDescendants()) do
            if descendant:IsA("Model") then candidates[#candidates + 1] = descendant end
        end
        for _, model in ipairs(candidates) do
            if seenTargets[model] or model == char then continue end
            seenTargets[model] = true
            if boneOnly and not IsHauntedCastleEnemy(model) then continue end
            local tRoot = model:FindFirstChild("HumanoidRootPart", true) or model.PrimaryPart
            local tHum = model:FindFirstChildOfClass("Humanoid") or model:FindFirstChildWhichIsA("Humanoid", true)
            if tRoot and tHum and tHum.Health > 0 then
                if (tRoot.Position - myPos).Magnitude < M1_RANGE then
                    table.insert(targets, { Model = model, Root = tRoot, Head = model:FindFirstChild("Head", true) or tRoot })
                end
            end
        end
    end
    local boneOnly = _G.AutoBone == true and not (_G.FastAttackMobs == true or RaidAttackEnabled())
    local enemiesFolder = Workspace:FindFirstChild("Enemies")
    collect(enemiesFolder, _G.FastAttackMobs or RaidAttackEnabled() or _G.AutoBone, boneOnly)
    local worldOrigin = Workspace:FindFirstChild("_WorldOrigin")
    collect(worldOrigin and worldOrigin:FindFirstChild("Enemies"), _G.FastAttackMobs or RaidAttackEnabled() or _G.AutoBone, boneOnly)
    collect(Workspace:FindFirstChild("Characters"), _G.FastAttackPlayers)
    return targets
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
task.spawn(function()
    while true do
        if not (_G.FastAttackMobs or _G.FastAttackPlayers or RaidAttackEnabled() or _G.AutoBone) then
            task.wait(0.3)
            continue
        end
        local startTime = tick()
        pcall(PerformAttack, _G.FastAttackMode ~= "模式1")
        local elapsed = tick() - startTime
        task.wait(math.max(0.05 - elapsed, 0.001))
    end
end)
RJR[L("杀戮光环")]:Dropdown(LDropdown({
    Title = L("快速攻击模式"),
    Values = {"模式1", "模式2(部分账号失效用)"},
    Value = ConfigGet("FastAttackMode"),
    Callback = Bind("FastAttackMode")
}))
CreateToggleWithHotkey(RJR[L("杀戮光环")], {
    Title = L("快速攻击攻击怪物"),
    Value = ConfigGet("FastAttackMobs"),
    Callback = Bind("FastAttackMobs")
}, "FastAttackMobs")
CreateToggleWithHotkey(RJR[L("杀戮光环")], {
    Title = L("快速攻击攻击玩家"),
    Value = ConfigGet("FastAttackPlayers"),
    Callback = Bind("FastAttackPlayers")
}, "FastAttackPlayers")
task.spawn(function()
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

    task.spawn(function()
        while not dragonReady do initDragon() task.wait(1) end
        print("[Sea Events] Dragonstorm ready")
        while true do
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
CreateToggleWithHotkey(RJR[L("杀戮光环")], {
    Title = L("枪械m1攻击怪物"),
    Value = ConfigGet("GunM1Mobs"),
    Callback = Bind("GunM1Mobs")
}, "GunM1Mobs")
CreateToggleWithHotkey(RJR[L("杀戮光环")], {
    Title = L("枪械m1攻击玩家"),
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
            FruitAttackConnection = task.spawn(function()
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
    CreateToggleWithHotkey(RJR[L("杀戮光环")], {
        Title = L("果实m1"),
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
        VoidFruitM1Thread = task.spawn(function()
            while _G.VoidFruitM1 do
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
    CreateToggleWithHotkey(RJR[L("杀戮光环")], {
        Title = L("虚空果实m1"),
        Value = _G.VoidFruitM1,
        Callback = function(vatt)
            _G.VoidFruitM1 = vatt
            SetVoidFruitM1Enabled(vatt)
            SaveConfiguration()
        end
    }, "VoidFruitM1")
end
local function startAutoHakiLoop()
    task.spawn(function()
        local ReplicatedStorage = game:GetService("ReplicatedStorage")
        local remotes = ReplicatedStorage:WaitForChild("Remotes", 5)
        local commF = remotes and remotes:WaitForChild("CommF_", 5)
        while true do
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
    task.spawn(function()
        while true do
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
    task.spawn(function()
        while true do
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

-- Forward declaration: chip purchase/unstore must wait until the current raid ends.
local IsRaidCurrentlyActive
local raidChipRequestBusy = false
-- Short grace period after pressing the summon button, before the raid timer/islands replicate.
local raidChipHoldUntil = 0
local function EnsureRaidChip(allowUnstore)
    if HasRaidChip() then return true end
    if (IsRaidCurrentlyActive and IsRaidCurrentlyActive()) or os.clock() < raidChipHoldUntil then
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

    local candidates = {}
    if root.Name == "RaidSummon2" or root.Name == "RaidSummon" or root.Name == "RaidSummonButton" then
        candidates[#candidates + 1] = root
    end
    for _, obj in ipairs(root:GetDescendants()) do
        if obj.Name == "RaidSummon2" or obj.Name == "RaidSummon" or obj.Name == "RaidSummonButton" then
            candidates[#candidates + 1] = obj
        end
    end

    -- Prefer the common current/legacy object name when multiple candidates exist.
    table.sort(candidates, function(a, b)
        local function rank(obj)
            if obj.Name == "RaidSummon2" then return 1 end
            if obj.Name == "RaidSummon" then return 2 end
            return 3
        end
        return rank(a) < rank(b)
    end)

    for _, summon in ipairs(candidates) do
        local button = summon:FindFirstChild("Button", true) or summon
        local main = button:FindFirstChild("Main", true) or button
        local detector = main:FindFirstChildWhichIsA("ClickDetector", true)
            or summon:FindFirstChildWhichIsA("ClickDetector", true)
        local prompt = main:FindFirstChildWhichIsA("ProximityPrompt", true)
            or summon:FindFirstChildWhichIsA("ProximityPrompt", true)
        if detector or prompt then
            return detector, prompt
        end
    end
    return nil, nil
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

    if detector and type(fireclickdetector) == "function" then
        local ok = pcall(fireclickdetector, detector)
        if ok then return true end
    end

    if prompt and type(fireproximityprompt) == "function" then
        local ok = pcall(fireproximityprompt, prompt)
        if ok then return true end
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
    -- The in-game raid timer is the clearest active-raid signal when it exists.
    local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
    local mainGui = playerGui and playerGui:FindFirstChild("Main")
    local timer = mainGui and mainGui:FindFirstChild("Timer")
    if timer and timer:IsA("GuiObject") and timer.Visible then
        return true
    end

    -- Island 1-5 are created in _WorldOrigin during a raid. Check all five,
    -- not only the nearest island, so transitions between islands are covered.
    local worldOrigin = Workspace:FindFirstChild("_WorldOrigin")
    local locations = worldOrigin and worldOrigin:FindFirstChild("Locations")
    if locations then
        for index = 1, 5 do
            if locations:FindFirstChild("Island " .. tostring(index)) then
                return true
            end
        end
    end

    return false
end

local function StartAutoRaidLaunchLoop()
    if autoRaidLaunchThread then
        local ok, status = pcall(coroutine.status, autoRaidLaunchThread)
        if ok and status ~= "dead" then return end
    end

    autoRaidLaunchThread = task.spawn(function()
        local nextAttemptAt = 0
        local warnedNoChipOption = false

        while _G.RaidAutoComplete do
            if IsRaidCurrentlyActive() then
                -- A raid is underway. Do not click the summon button or prepare another chip.
                raidChipHoldUntil = 0
                nextAttemptAt = 0
                warnedNoChipOption = false
                task.wait(1)
            elseif HasRaidChip() then
                warnedNoChipOption = false
                if os.clock() >= nextAttemptAt then
                    -- Cooldown prevents repeated clicks while the raid instance
                    -- and timer are still loading after the summon interaction.
                    nextAttemptAt = os.clock() + 12
                    local result = TriggerRaid()
                    if result == true then
                        raidChipHoldUntil = os.clock() + 40
                        WindUI:Notify({
                            Title = "Raid",
                            Content = "Raid launch requested. Waiting for the raid to start...",
                            Duration = 4
                        })
                    elseif result == "nobutton" then
                        WindUI:Notify({
                            Title = "Raid",
                            Content = "Button introuvable. Sea 2: ouvre le Laboratory de Hot and Cold avec Red-Blue-Green-Blue (mains vides), puis entre dans la salle de raid. Sea 3: va au Castle on the Sea. Le bouton n’est détectable que lorsque la salle est chargée.",
                            Duration = 7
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
    CharacterNoclipManager.descendantConn = char.DescendantAdded:Connect(CharacterNoclipApply)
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
            return RunService.PreSimulation:Connect(CharacterNoclipEnforce)
        end
        return RunService.Stepped:Connect(CharacterNoclipEnforce)
    end)
    if ok then
        CharacterNoclipManager.simulationConn = connection
    else
        warn("[Nidal Hub] Could not start character noclip monitor: " .. tostring(connection))
    end

    CharacterNoclipManager.characterConn = LocalPlayer.CharacterAdded:Connect(function(char)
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
    local wanted = _G.AutoBone == true or _G.BoneBringNPCs == true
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

local function ClearRaidFlight()
    if raidFlightPosition then pcall(function() raidFlightPosition:Destroy() end) end
    if raidFlightOrientation then pcall(function() raidFlightOrientation:Destroy() end) end
    if raidFlightAttachment then pcall(function() raidFlightAttachment:Destroy() end) end
    raidFlightPosition, raidFlightOrientation, raidFlightAttachment, raidFlightRoot = nil, nil, nil, nil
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
        -- Faster travel between raid islands; MaxVelocity is the movement cap.
        alignPosition.MaxVelocity = 190
        alignPosition.Responsiveness = 100
        alignPosition.ApplyAtCenterOfMass = true
        alignPosition.RigidityEnabled = false
        alignPosition.Parent = root

        local alignOrientation = Instance.new("AlignOrientation")
        alignOrientation.Name = "NidalRaidAlignOrientation"
        alignOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
        alignOrientation.Attachment0 = att
        alignOrientation.CFrame = root.CFrame
        alignOrientation.MaxTorque = 1000000000
        alignOrientation.MaxAngularVelocity = 150
        alignOrientation.Responsiveness = 90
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
    return position, orientation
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

local function GetNearestRaidEnemy(root)
    if not (root and root.Parent) then return nil end
    local containers, seenContainers = {}, {}
    local function addContainer(container)
        if container and not seenContainers[container] then
            seenContainers[container] = true
            containers[#containers + 1] = container
        end
    end

    -- In the raid instance, the combat NPCs are placed in Workspace.Enemies.
    -- Include nested models as well as direct children because the raid map can stream folders.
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
        local candidates = container:GetChildren()
        for _, descendant in ipairs(container:GetDescendants()) do
            if descendant:IsA("Model") then
                candidates[#candidates + 1] = descendant
            end
        end

        for _, model in ipairs(candidates) do
            if model:IsA("Model") and not seenModels[model] then
                seenModels[model] = true
                local humanoid = model:FindFirstChildOfClass("Humanoid")
                    or model:FindFirstChildWhichIsA("Humanoid", true)
                local enemyRoot = model:FindFirstChild("HumanoidRootPart", true)
                    or model.PrimaryPart
                    or model:FindFirstChildWhichIsA("BasePart", true)
                if humanoid and humanoid.Health > 0 and enemyRoot and enemyRoot:IsA("BasePart") then
                    local distance = (enemyRoot.Position - root.Position).Magnitude
                    if distance <= 6000 and distance < nearestDistance then
                        nearestDistance = distance
                        nearest = { Model = model, Humanoid = humanoid, Root = enemyRoot }
                    end
                end
            end
        end
    end
    return nearest
end

-- Search only the hostile NPCs that belong to Haunted Castle.
local function GetHauntedCastleEnemies()
    local containers, seenContainers = {}, {}
    local function add(container)
        if container and not seenContainers[container] then
            seenContainers[container] = true
            containers[#containers + 1] = container
        end
    end
    -- Hostile castle mobs live in the Enemies containers. Avoid Workspace.NPCs:
    -- that folder can also contain friendly vendors/quest NPCs with similar names.
    add(Workspace:FindFirstChild("Enemies"))
    local worldOrigin = Workspace:FindFirstChild("_WorldOrigin")
    if worldOrigin then add(worldOrigin:FindFirstChild("Enemies")) end

    local result, seenModels = {}, {}
    for _, container in ipairs(containers) do
        local candidates = {}
        for _, child in ipairs(container:GetChildren()) do
            if child:IsA("Model") then candidates[#candidates + 1] = child end
        end
        for _, descendant in ipairs(container:GetDescendants()) do
            if descendant:IsA("Model") then candidates[#candidates + 1] = descendant end
        end
        for _, candidate in ipairs(candidates) do
            if not seenModels[candidate] and IsHauntedCastleEnemy(candidate) then
                seenModels[candidate] = true
                local hum = candidate:FindFirstChildOfClass("Humanoid")
                    or candidate:FindFirstChildWhichIsA("Humanoid", true)
                local root = candidate:FindFirstChild("HumanoidRootPart", true)
                    or candidate.PrimaryPart
                    or candidate:FindFirstChildWhichIsA("BasePart", true)
                if hum and hum.Health > 0 and root and root:IsA("BasePart") then
                    result[#result + 1] = { Model = candidate, Humanoid = hum, Root = root }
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

local BoneFarmThread = nil
local BoneBringThread = nil
local BoneFarmAnchor = nil
local BoneFarmAnchorRoot = nil
local BoneBringJobs = {}
-- Bring NPCs only inside the currently farmed Haunted Castle zone.
-- Pulling every enemy type from the whole island into one point can leave the
-- NPC visually near the player while the server still tracks it at its spawn.
local BONE_BRING_RANGE = 360
local BONE_BRING_MAX = 8
local BONE_BRING_PER_SCAN = 4

local function BoneGatherPosition(groundCenter, slot)
    -- Bone farming keeps the player about 18 studs above BoneFarmAnchor.
    -- NPCs must be gathered around the anchor's ground-level Y, not around
    -- the player's airborne HumanoidRootPart (which stacked them on the player).
    local ring = math.floor((slot - 1) / 8)
    local index = (slot - 1) % 8
    local angle = (index / 8) * math.pi * 2
    local radius = 9 + ring * 3
    return groundCenter + Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
end

local function BoneBringCleanup(model, job)
    if job.PositionMover then pcall(function() job.PositionMover:Destroy() end) end
    if job.Attachment then pcall(function() job.Attachment:Destroy() end) end
    for part, previous in pairs(job.SavedCollisions or {}) do
        if part and part.Parent then pcall(function() part.CanCollide = previous end) end
    end
    if BoneBringJobs[model] == job then BoneBringJobs[model] = nil end
end

local function BoneBringScan()
    local char = LocalPlayer.Character
    local playerRoot = char and char:FindFirstChild("HumanoidRootPart")
    local playerHum = char and char:FindFirstChildOfClass("Humanoid")
    if not (playerRoot and playerHum and playerHum.Health > 0) then return end

    -- These four enemy types occupy separate Haunted Castle areas. Keep each
    -- magnet pass local to one area instead of dragging the whole island at once.
    local function GetBoneZoneKey(name)
        local lower = string.lower(tostring(name or ""))
        if lower:find("reborn skeleton", 1, true) or lower == "ghost" then
            return "graveyard"
        elseif lower:find("living zombie", 1, true) then
            return "forest"
        elseif lower:find("demonic soul", 1, true) then
            return "interior"
        elseif lower:find("posessed mummy", 1, true) or lower:find("possessed mummy", 1, true) then
            return "basement"
        end
        return nil
    end

    -- Auto Bone chooses this zone. If Bring NPC is used alone, select only
    -- the nearest local zone; never vacuum enemies from across the island.
    local activeZone = GetBoneZoneKey(_G.BoneActiveZone)
    if not activeZone then
        local nearest = GetNearestBoneEnemy(playerRoot)
        if nearest and (nearest.Root.Position - playerRoot.Position).Magnitude <= BONE_BRING_RANGE then
            _G.BoneActiveZone = nearest.Model.Name
            activeZone = GetBoneZoneKey(nearest.Model.Name)
        end
    end
    if not activeZone then return end

    -- Resolve a ground-level center for this zone. Auto Bone records the initial
    -- NPC root position before flying upward; when Bring NPC is used alone,
    -- anchor to the nearest NPC root instead of the player's possibly airborne root.
    local gatherCenter = nil
    if BoneFarmAnchor and BoneFarmAnchorRoot == playerRoot then
        gatherCenter = BoneFarmAnchor
    else
        local nearestInZone, nearestDistance = nil, math.huge
        for _, enemy in ipairs(GetHauntedCastleEnemies()) do
            if GetBoneZoneKey(enemy.Model.Name) == activeZone then
                local distance = (enemy.Root.Position - playerRoot.Position).Magnitude
                if distance < nearestDistance then
                    nearestInZone = enemy
                    nearestDistance = distance
                end
            end
        end
        if nearestInZone then
            gatherCenter = nearestInZone.Root.Position
        end
    end
    if not gatherCenter then
        -- Last-resort ground estimate for the normal grounded character case.
        gatherCenter = playerRoot.Position - Vector3.new(0, 18, 0)
    end

    local simSetter = sethiddenproperty
    if typeof(simSetter) == "function" then
        local simOK = pcall(function()
            simSetter(LocalPlayer, "SimulationRadius", 1000)
            simSetter(LocalPlayer, "MaxSimulationRadius", 1000)
        end)
        if not simOK then
            RaidNotifyLimited("bone-simradius-failed", "Bring NPC : l'executor n'a pas pu régler SimulationRadius. Le serveur peut refuser le déplacement des ennemis.", 15)
        end
    else
        RaidNotifyLimited("bone-simradius-missing", "Bring NPC : sethiddenproperty n'est pas disponible. Le regroupement peut rester seulement visuel.", 15)
    end

    local active = 0
    for model, job in pairs(BoneBringJobs) do
        local hum = model and model.Parent and (model:FindFirstChildOfClass("Humanoid") or model:FindFirstChildWhichIsA("Humanoid", true))
        local mobRoot = model and model.Parent and (model:FindFirstChild("HumanoidRootPart", true) or model.PrimaryPart)
        local sameZone = model and GetBoneZoneKey(model.Name) == activeZone
        if not (_G.BoneBringNPCs and sameZone and model.Parent and hum and hum.Health > 0 and mobRoot and mobRoot.Parent) then
            BoneBringCleanup(model, job)
        else
            active = active + 1
            local slot = job.Slot or active
            local destination = BoneGatherPosition(gatherCenter, slot)
            if job.PositionMover and job.PositionMover.Parent then
                job.PositionMover.Position = destination
            end
            for part in pairs(job.SavedCollisions or {}) do
                if part and part.Parent and part.CanCollide then
                    pcall(function() part.CanCollide = false end)
                end
            end
        end
    end
    if active >= BONE_BRING_MAX then return end

    local candidates = {}
    for _, enemy in ipairs(GetHauntedCastleEnemies()) do
        local model = enemy.Model
        if not BoneBringJobs[model] and GetBoneZoneKey(model.Name) == activeZone then
            local distance = (enemy.Root.Position - playerRoot.Position).Magnitude
            if distance <= BONE_BRING_RANGE then
                candidates[#candidates + 1] = { Enemy = enemy, Distance = distance }
            end
        end
    end
    table.sort(candidates, function(a, b) return a.Distance < b.Distance end)

    local remaining = math.min(BONE_BRING_PER_SCAN, BONE_BRING_MAX - active)
    for i = 1, math.min(remaining, #candidates) do
        local enemy = candidates[i].Enemy
        local model, mobRoot = enemy.Model, enemy.Root
        local job = { Slot = active + i, Zone = activeZone, SavedCollisions = {} }
        for _, part in ipairs(model:GetDescendants()) do
            if part:IsA("BasePart") then
                job.SavedCollisions[part] = part.CanCollide
                if part.CanCollide then pcall(function() part.CanCollide = false end) end
            end
        end
        local ok, mover, attachment = pcall(function()
            local att = Instance.new("Attachment")
            att.Name = "NidalBoneBringAttachment"
            att.Parent = mobRoot

            local align = Instance.new("AlignPosition")
            align.Name = "NidalBoneBringAlignPosition"
            align.Mode = Enum.PositionAlignmentMode.OneAttachment
            align.Attachment0 = att
            align.Position = BoneGatherPosition(gatherCenter, job.Slot)
            align.MaxForce = 1000000000
            align.MaxVelocity = 150
            align.Responsiveness = 90
            align.ApplyAtCenterOfMass = true
            align.RigidityEnabled = false
            align.Parent = mobRoot
            return align, att
        end)
        if ok and mover and attachment then
            job.PositionMover = mover
            job.Attachment = attachment
            BoneBringJobs[model] = job
        else
            for part, previous in pairs(job.SavedCollisions) do
                if part.Parent then pcall(function() part.CanCollide = previous end) end
            end
        end
    end
end

local function StartBoneBringLoop()
    if BoneBringThread then
        local ok, status = pcall(coroutine.status, BoneBringThread)
        if ok and status ~= "dead" then return end
    end
    BoneBringThread = task.spawn(function()
        while _G.BoneBringNPCs do
            pcall(BoneBringScan)
            task.wait(0.12)
        end
        local toClean = {}
        for model, job in pairs(BoneBringJobs) do toClean[#toClean + 1] = { model, job } end
        for _, item in ipairs(toClean) do BoneBringCleanup(item[1], item[2]) end
        BoneBringThread = nil
    end)
end

local function StopBoneBringLoop()
    _G.BoneBringNPCs = false
    local toClean = {}
    for model, job in pairs(BoneBringJobs) do toClean[#toClean + 1] = { model, job } end
    for _, item in ipairs(toClean) do BoneBringCleanup(item[1], item[2]) end
    if not _G.AutoBone then
        _G.BoneActiveZone = nil
        BoneFarmAnchor = nil
        BoneFarmAnchorRoot = nil
    end
end

local function StartAutoBoneLoop()
    if BoneFarmThread then
        local ok, status = pcall(coroutine.status, BoneFarmThread)
        if ok and status ~= "dead" then return end
    end
    BoneFarmThread = task.spawn(function()
        while _G.AutoBone do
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
                    task.wait(0.5)
                else
                    local positionMover, orientationMover = EnsureRaidFlight(root)
                    if positionMover and orientationMover then
                        local target = GetNearestBoneEnemy(root)
                        if target then
                            -- Pick a zone anchor once, then keep the player there while
                            -- same-zone enemies are magnetized. This avoids chasing an NPC
                            -- that is itself being pulled toward the player's position.
                            if _G.BoneActiveZone ~= target.Model.Name or BoneFarmAnchorRoot ~= root or not BoneFarmAnchor then
                                _G.BoneActiveZone = target.Model.Name
                                BoneFarmAnchorRoot = root
                                BoneFarmAnchor = target.Root.Position
                            end
                            if _G.BoneBringNPCs then
                                positionMover.Position = BoneFarmAnchor + Vector3.new(0, 18, 0)
                            else
                                BoneFarmAnchor = nil
                                BoneFarmAnchorRoot = nil
                                _G.BoneActiveZone = target.Model.Name
                                positionMover.Position = target.Root.Position + Vector3.new(0, 18, 0)
                            end
                            orientationMover.CFrame = CFrame.lookAt(root.Position, target.Root.Position)
                            local tool = char:FindFirstChildOfClass("Tool") or char:FindFirstChild("EquippedWeapon")
                            if not tool then
                                RaidNotifyLimited("bone-no-tool", "NPC détectés, mais aucune arme ou style de combat n'est équipé.", 12)
                            end
                            RaidNotifyLimited("bone-target", "Auto Bone : zone " .. target.Model.Name, 5)
                        else
                            -- Keep the last zone anchor during the short respawn pause.
                            if _G.BoneBringNPCs and BoneFarmAnchor and BoneFarmAnchorRoot == root then
                                positionMover.Position = BoneFarmAnchor + Vector3.new(0, 18, 0)
                            else
                                positionMover.Position = root.Position + Vector3.new(0, 12, 0)
                            end
                            RaidNotifyLimited("bone-no-target", "Aucun ennemi du Château hanté détecté. Attente du respawn.", 12)
                        end
                    end
                    task.wait(0.08)
                end
            end
        end
        BoneFarmAnchor = nil
        BoneFarmAnchorRoot = nil
        if not (_G.RaidAutoComplete or _G.RaidInstantKill45) then ClearRaidFlight() end
        BoneFarmThread = nil
    end)
end

local function StopAutoBoneLoop()
    _G.AutoBone = false
    BoneFarmAnchor = nil
    BoneFarmAnchorRoot = nil
    if not (_G.RaidAutoComplete or _G.RaidInstantKill45) then ClearRaidFlight() end
end

local function StartRaidFarmLoop()
    if raidFarmThread then
        local ok, status = pcall(coroutine.status, raidFarmThread)
        if ok and status ~= "dead" then return end
    end

    raidFarmThread = task.spawn(function()
        local lastTargetName = nil
        local lastIslandIndex = nil
        local raidProgressIndex = 0

        while _G.RaidAutoComplete or _G.RaidInstantKill45 do
            local stepOk, stepError = pcall(function()
                local char = LocalPlayer.Character
                local root = char and char:FindFirstChild("HumanoidRootPart")
                local humanoid = char and char:FindFirstChildOfClass("Humanoid")
                local detectedIndex, detectedIsland = GetActiveRaidIsland()
                if detectedIndex then
                    raidProgressIndex = math.max(raidProgressIndex, detectedIndex)
                end
                local islandIndex = detectedIndex or (raidProgressIndex > 0 and raidProgressIndex or nil)
                local island = detectedIsland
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

                if not IsRaidCurrentlyActive() then
                    ClearRaidFlight()
                    lastTargetName = nil
                    lastIslandIndex = nil
                    raidProgressIndex = 0
                    RaidNotifyLimited("waiting-raid", "Auto Raid est activé, mais aucun raid n'est détecté. Entre dans la salle et démarre le raid ; en Second Sea, la porte du Laboratory doit être ouverte.", 12)
                    task.wait(0.4)
                    return
                end

                local positionMover, orientationMover = EnsureRaidFlight(root)
                if not (positionMover and orientationMover) then
                    task.wait(0.3)
                    return
                end

                if islandIndex and islandIndex ~= lastIslandIndex then
                    lastIslandIndex = islandIndex
                    RaidNotifyLimited("active-island-" .. tostring(islandIndex), "Île active détectée : " .. tostring(islandIndex) .. "/5. Recherche des ennemis...", 1)
                end

                local target = GetNearestRaidEnemy(root)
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

                    -- Track the nearest living NPC; after it dies, the next loop
                    -- reacquires the next living NPC automatically.
                    positionMover.Position = target.Root.Position + Vector3.new(0, 24, 0)
                    orientationMover.CFrame = CFrame.lookAt(root.Position, target.Root.Position)
                    task.wait(0.06)
                else
                    lastTargetName = nil

                    -- The game reveals the next island marker only after the
                    -- current wave has been cleared. Wait over the CURRENT
                    -- highest marker; never guess Island N+1, because it may not
                    -- exist yet and guessing caused the previous stuck behavior.
                    if islandIndex and island then
                        local currentIslandCFrame = GetRaidIslandCFrame(island)
                        if currentIslandCFrame then
                            positionMover.Position = currentIslandCFrame.Position + Vector3.new(0, 50, 0)
                            orientationMover.CFrame = CFrame.lookAt(root.Position, currentIslandCFrame.Position)
                            RaidNotifyLimited("waiting-wave-" .. tostring(islandIndex), "Île " .. tostring(islandIndex) .. " nettoyée. En attente du déblocage de l'île suivante...", 8)
                        else
                            positionMover.Position = root.Position + Vector3.new(0, 8, 0)
                            RaidNotifyLimited("island-position-missing", "Marqueur de l'île " .. tostring(islandIndex) .. " détecté, mais son point de déplacement est introuvable.", 8)
                        end
                    elseif raidProgressIndex > 0 and raidProgressIndex < 5 then
                        positionMover.Position = root.Position + Vector3.new(0, 8, 0)
                        RaidNotifyLimited("waiting-island-marker", "En attente du marqueur de l'île suivante après l'île " .. tostring(raidProgressIndex) .. "...", 8)
                    else
                        positionMover.Position = root.Position + Vector3.new(0, 8, 0)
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
task.spawn(function()
    while true do
        if _G.RaidAutoComplete then
            StartRaidFarmLoop()
        end
        task.wait(1)
    end
end)

-- Keep buying chips separate from Auto Complete Raid. Auto Unstore only affects this path.
task.spawn(function()
    while true do
        -- Auto Unstore implies Auto Buy Chip. This also survives a stale toggle
        -- callback/config state where the visual switch is on but its global is false.
        local autoUnstore = (_G.RaidAutoUnstoreBelow1m == true)
        local autoBuy = (_G.RaidAutoBuyChip == true) or autoUnstore
        -- Never buy a second chip or unstore another fruit while a raid is active.
        -- After the raid timer/island instance disappears, the next cycle can prepare
        -- exactly one chip for the next raid.
        local raidActive = IsRaidCurrentlyActive()
        if raidActive then raidChipHoldUntil = 0 end
        local launchGrace = os.clock() < raidChipHoldUntil
        if autoBuy and not raidActive and not launchGrace and not HasRaidChip() then
            EnsureRaidChip(autoUnstore)
            task.wait(autoUnstore and 15 or 10)
        else
            task.wait(0.8)
        end
    end
end)

-- Auto-awaken uses the game's Awakener remote at a restrained interval.
task.spawn(function()
    while true do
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

    fleeConnection = task.spawn(function()
        pcall(EnsureRaidChip)

        while _G.AutoFlee do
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
                            WindUI:Notify({ Title = L("自动逃跑/袭击"), Content = L("副本: 召唤袭击"), Duration = 3 })
                            task.spawn(function()
                                task.wait(8)
                                if _G.AutoFlee then
                                    pcall(EnsureRaidChip)
                                end
                            end)
                        elseif result == "nobutton" then
                            WindUI:Notify({ Title = L("自动逃跑/袭击"), Content = L("副本: 未找到袭击按钮"), Duration = 3 })
                        elseif result == "nochip" then
                            WindUI:Notify({ Title = L("自动逃跑/袭击"), Content = L("副本: 没有袭击芯片"), Duration = 3 })
                        else
                            WindUI:Notify({ Title = L("自动逃跑/袭击"), Content = L("副本: 召唤失败"), Duration = 3 })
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

LocalPlayer.CharacterAdded:Connect(function()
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
        UpdateRaidNoclip()
        if v then
            StartRaidFarmLoop()
            StartAutoRaidLaunchLoop()
            RaidNotifyLimited("auto-complete-enabled", "Auto Complete activé. Le personnage suivra les ennemis et le noclip sera actif pendant l'Auto Raid. Équipe une arme et désactive Fly normal.", 2)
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
CreateToggleWithHotkey(RJR["Bone"], {
    Title = "Bring NPC",
    Description = "Rassemble les ennemis de la zone active sur un anneau au sol, à distance de ton personnage.",
    Value = ConfigGet("BoneBringNPCs"),
    Callback = function(v)
        _G.BoneBringNPCs = v
        UpdateBoneNoclip()
        if v then StartBoneBringLoop() else StopBoneBringLoop() end
        if not v then BoneFarmAnchor = nil; BoneFarmAnchorRoot = nil end
        SaveConfiguration()
    end
}, "BoneBringNPCs")

-- Auto Random Bone: invoke the game's documented Bones purchase command.
-- The server owns the 50-Bone cost and the limit (10 per 2 hours); we only
-- issue one request at a time and verify the replicated player counter.
do
    local autoRandomBoneThread = nil

    local function FindPlayerBonesValue()
        local data = LocalPlayer:FindFirstChild("Data")
        if not data then return nil end

        -- Prefer the direct currency value; a recursive fallback supports
        -- slightly different Data layouts without accidentally selecting UI values.
        local value = data:FindFirstChild("Bones")
        if not value then value = data:FindFirstChild("Bones", true) end
        if value and value:IsA("ValueBase") and tonumber(value.Value) ~= nil then
            return value
        end
        return nil
    end

    local function StartAutoRandomBoneLoop()
        if autoRandomBoneThread then
            local ok, status = pcall(coroutine.status, autoRandomBoneThread)
            if ok and status ~= "dead" then return end
        end

        autoRandomBoneThread = task.spawn(function()
            local nextAttemptAt = 0
            while _G.AutoRandomBone do
                local bonesValue = FindPlayerBonesValue()
                if not bonesValue then
                    RaidNotifyLimited("auto-random-bone-no-data", "Auto Random Bone : compteur Data.Bones introuvable. Vérifie que le compteur Bones est chargé.", 15)
                    task.wait(5)
                elseif (tonumber(bonesValue.Value) or 0) < 50 then
                    RaidNotifyLimited("auto-random-bone-low", "Auto Random Bone : il faut au moins 50 Bones pour un Random Surprise.", 15)
                    task.wait(8)
                elseif os.clock() < nextAttemptAt then
                    task.wait(0.5)
                else
                    local commF = GetCommF()
                    if not (commF and commF:IsA("RemoteFunction")) then
                        RaidNotifyLimited("auto-random-bone-remote", "Auto Random Bone : ReplicatedStorage.Remotes.CommF_ indisponible.", 15)
                        nextAttemptAt = os.clock() + 8
                        task.wait(2)
                    else
                        local before = tonumber(bonesValue.Value) or 0
                        -- This is the Death King Random Surprise command used by
                        -- established Blox Fruits scripts: one roll, costing 50 Bones.
                        local ok, result = pcall(function()
                            return commF:InvokeServer("Bones", "Buy", 1, 1)
                        end)

                        local after = before
                        local checkUntil = os.clock() + 8
                        repeat
                            task.wait(0.25)
                            local refreshedValue = FindPlayerBonesValue()
                            if refreshedValue then after = tonumber(refreshedValue.Value) or after end
                            if before - after >= 50 then break end
                        until os.clock() >= checkUntil or not _G.AutoRandomBone

                        if before - after >= 50 then
                            RaidNotifyLimited("auto-random-bone-bought", "Random Surprise confirmé : 50 Bones dépensés.", 3)
                            nextAttemptAt = os.clock() + 5
                        else
                            local response = "aucune baisse de 50 Bones détectée"
                            if not ok then
                                response = "erreur CommF_ : " .. tostring(result)
                            elseif result ~= nil then
                                response = "réponse serveur : " .. tostring(result)
                            end
                            RaidNotifyLimited("auto-random-bone-rejected", "Random Surprise non confirmé. Le serveur a peut-être refusé (limite 10/2 h ou interaction indisponible). " .. response, 20)
                            -- Back off briefly; the server enforces the real limit.
                            nextAttemptAt = os.clock() + 30
                        end
                    end
                end
            end
            autoRandomBoneThread = nil
        end)
    end

    CreateToggleWithHotkey(RJR["Bone"], {
        Title = "Auto Random Bone",
        Description = "Achète un Random Surprise avec 50 Bones. Le serveur limite les achats à 10 toutes les 2 heures.",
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
if _G.BoneBringNPCs then StartBoneBringLoop() end

CreateToggleWithHotkey(RJR[L("主要功能")], {
    Title = L("自动武装色"),
    Value = ConfigGet("AutoHaki"),
    Callback = Bind("AutoHaki")
}, "AutoHaki")
CreateToggleWithHotkey(RJR[L("主要功能")], {
    Title = L("自动开启见闻色(静默)"),
    Value = ConfigGet("AutoKen"),
    Callback = Bind("AutoKen")
}, "AutoKen")
CreateToggleWithHotkey(RJR[L("主要功能")], {
    Title = L("自动 V3"),
    Value = ConfigGet("AutoV3"),
    Callback = Bind("AutoV3")
}, "AutoV3")
CreateToggleWithHotkey(RJR[L("主要功能")], {
    Title = L("自动 V4"),
    Value = ConfigGet("AutoV4"),
    Callback = Bind("AutoV4")
}, "AutoV4")
CreateToggleWithHotkey(RJR[L("主要功能")], {
    Title = L("自动逃跑/袭击"),
    Value = ConfigGet("AutoFlee"),
    Callback = Bind("AutoFlee", { Start = StartAutoFlee, Stop = StopAutoFlee })
}, "AutoFlee")
RJR[L("主要功能")]:Slider({
    Title = L("逃跑血量阈值(%)"),
    Value = {
        Min = 1,
        Max = 100,
        Default = ConfigGet("AutoFleeHP") or 30
    },
    Callback = Bind("AutoFleeHP")
})
local LastSkillPressed = "Z"
UIS.InputBegan:Connect(function(input)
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
        translateWalkSpeedConn = humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
            if _G.translateAccel and humanoid.Health > 0 then
                humanoid.WalkSpeed = math.clamp(_G.translateSpeed, 1, 2000)
            end
        end)
    end
    translateConnection = LocalPlayer.CharacterAdded:Connect(bind)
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
    stateConn = humanoid:GetPropertyChangedSignal(prop):Connect(function()
        if _G.jumpEnabled then
            updateJumpPower(humanoid)
        end
    end)
    updateJumpPower(humanoid)
end
LocalPlayer.CharacterAdded:Connect(function(character)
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
        return L("海军"), Color3.fromRGB(0,170,255)
    else
        return L("海贼"), Color3.fromRGB(255,70,70)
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
    l = l or "经典"
    if l == "血条" then return "血条样式" end
    if l == "多行" or l == "单行" or l == "双行" or l == "方框" then return "经典" end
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
    billboard.AutoLocalize = false -- 必须关: 否则每次改文字游戏都会去翻译表里查一遍, 非常卡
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
    task.spawn(function()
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
local ESP_UPDATE_INTERVAL = 0.1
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
                    local pvpState = L("⚔ PVP已开启 ")
                    local pvpIcon = "🔴 "
                    local isPvpDisabled = false
                    if player:GetAttribute("PvpDisabled") == true then
                        pvpState = L("PvP已关闭 ")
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
                    local avatarLeft = _G.ESP_AvatarSide == "左边"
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
                        fruitPart = "<font color=\"" .. color3ToRGBString(hexToColor3(_G.ESP_FruitColor)) .. "\">" .. L("水果: ") .. fruit .. "</font>"
                    end
                    if _G.ESP_Bounty then
                        bountyPart = "<font color=\"" .. color3ToRGBString(hexToColor3(_G.ESP_BountyColor)) .. "\">" .. L("赏金: ") .. FormatBounty(bounty) .. "</font>"
                    end
                    if _G.ESP_Distance then
                        distPart = "<font color=\"" .. color3ToRGBString(hexToColor3(_G.ESP_DistanceColor)) .. "\">" .. distance .. L("米") .. "</font>"
                    end
                    if _G.ESP_HP and layout ~= "血条样式" then
                        hpPart = "<font color=\"" .. color3ToRGBString(hexToColor3(_G.ESP_HPColor)) .. "\">" .. L("生命 ") .. hp .. "%</font>"
                    end
                    local hpBarVisible = layout == "血条样式"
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
    espUpdateConnection = task.spawn(function()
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
    Players.PlayerRemoving:Connect(function(player)
        removeESP(player)
        playerCache[player] = nil
    end)
end
task.spawn(function()
    task.wait(1)
    if _G.ESPEnabled then
        EnableESP()
    end
end)

RJR[L("主要功能")]:Input({
    Title = L("移动速度"),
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

CreateToggleWithHotkey(RJR[L("主要功能")], {
    Title = L("加速开关"),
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

RJR[L("主要功能")]:Input({
    Title = L("跳跃高度"),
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

CreateToggleWithHotkey(RJR[L("主要功能")], {
    Title = L("高跳开启"),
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
UIS.JumpRequest:Connect(Skyjump.DoJump)
function Skyjump.StartLoop()
    if Skyjump.running then return end
    Skyjump.running = true
    task.spawn(function()
        while _G.InfiniteJump do
            pcall(Skyjump.Reset, LocalPlayer.Character)
            task.wait(0.1)
        end
        Skyjump.running = false
    end)
end
if _G.InfiniteJump then Skyjump.StartLoop() end
LocalPlayer.CharacterAdded:Connect(function()
    if _G.InfiniteJump then
        task.wait(1)
        Skyjump.StartLoop()
    end
end)
CreateToggleWithHotkey(RJR[L("主要功能")], {
    Title = L("无限跳跃"),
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
CreateToggleWithHotkey(RJR[L("主要功能")], {
    Title = L("穿墙"),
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
    task.spawn(function()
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
CreateToggleWithHotkey(RJR[L("主要功能")], {
    Title = L("船穿墙"),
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
        FlyLoopConn = RunService.RenderStepped:Connect(function()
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
            FlyStartBtn.Text = FlyOn and L("停止") or L("开始")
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
        u.Text = L("加速")

        b(d, "↓", UDim2.new(0, 0, 0.491228074, 0), UDim2.new(0, 44, 0, 28))
        d.BackgroundColor3 = Color3.fromRGB(215, 255, 121)
        d.Text = L("减速")

        o.Name = "onoff"
        o.Parent = f
        o.BackgroundColor3 = Color3.fromRGB(255, 249, 74)
        o.Position = UDim2.new(0.702823281, 0, 0.491228074, 0)
        o.Size = UDim2.new(0, 56, 0, 28)
        o.Font = Enum.Font.SourceSans
        o.Text = L("开始")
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
        c.Text = L("关闭")
        c.TextSize = 30
        c.Position = UDim2.new(0, 0, -1, 27)

        h.Name = "minimize"
        h.Parent = f
        h.BackgroundColor3 = Color3.fromRGB(192, 150, 230)
        h.Font = Enum.Font.SourceSans
        h.Size = UDim2.new(0, 45, 0, 28)
        h.Text = L("隐藏")
        h.TextSize = 30
        h.Position = UDim2.new(0, 44, -1, 27)

        h2.Name = "minimize2"
        h2.Parent = f
        h2.BackgroundColor3 = Color3.fromRGB(192, 150, 230)
        h2.Font = Enum.Font.SourceSans
        h2.Size = UDim2.new(0, 45, 0, 28)
        h2.Text = L("显示")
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
            FlyHoldConn = RunService.Heartbeat:Connect(function()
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

    LocalPlayer.CharacterAdded:Connect(function()
        task.wait(0.15)
        flyCharacter = LocalPlayer.Character
        flyHumanoid = flyCharacter and flyCharacter:FindFirstChildOfClass("Humanoid")
        flyRoot = flyCharacter and flyCharacter:FindFirstChild("HumanoidRootPart")
        if FlyOn then
            FlySetupPhysics()
        end
    end)

    FlyToggleWidget = CreateToggleWithHotkey(RJR[L("主要功能")], {
        Title = L("飞行"),
        Icon = "wind",
        Value = ConfigGet("Fly"),
        Callback = Bind("Fly", { Start = FlyShowPanel, Stop = FlyHidePanel })
    }, "Fly")
    if _G.Fly then
        FlyShowPanel()
    end
end
CreateToggleWithHotkey(RJR["ESP"], {
    Title = L("ESP 开关"),
    Value = ConfigGet("ESPEnabled"),
    Callback = Bind("ESPEnabled", { Start = EnableESP, Stop = DisableESP })
}, "ESPEnabled")
CreateToggleWithHotkey(RJR["ESP"], {
    Title = L("显示玩家名字"),
    Value = ConfigGet("ESP_Name"),
    Callback = Bind("ESP_Name")
}, "ESP_Name")
CreateToggleWithHotkey(RJR["ESP"], {
    Title = L("显示玩家等级"),
    Value = ConfigGet("ESP_Level"),
    Callback = Bind("ESP_Level")
}, "ESP_Level")
CreateToggleWithHotkey(RJR["ESP"], {
    Title = L("显示玩家赏金"),
    Value = ConfigGet("ESP_Bounty"),
    Callback = Bind("ESP_Bounty")
}, "ESP_Bounty")
CreateToggleWithHotkey(RJR["ESP"], {
    Title = L("显示恶魔果实"),
    Value = ConfigGet("ESP_Fruit"),
    Callback = Bind("ESP_Fruit")
}, "ESP_Fruit")
CreateToggleWithHotkey(RJR["ESP"], {
    Title = L("显示距离"),
    Value = ConfigGet("ESP_Distance"),
    Callback = Bind("ESP_Distance")
}, "ESP_Distance")
CreateToggleWithHotkey(RJR["ESP"], {
    Title = L("显示血量"),
    Value = ConfigGet("ESP_HP"),
    Callback = Bind("ESP_HP")
}, "ESP_HP")
CreateToggleWithHotkey(RJR["ESP"], {
    Title = L("高亮显示玩家"),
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
    Title = L("高亮颜色"),
    Default = hexToColor3(_G.ESP_HighlightColor),
    Transparency = 0,
    Callback = function(color)
        SaveHexColor("ESP_HighlightColor", color)
    end
})
RJR["ESP"]:Divider()
RJR["ESP"]:Dropdown(LDropdown({
    Title = L("ESP 排版"),
    Values = {"经典", "血条样式"},
    Value = NormalizeLayout(ConfigGet("ESP_Layout")),
    Callback = Bind("ESP_Layout")
}))
CreateToggleWithHotkey(RJR["ESP"], {
    Title = L("显示玩家头像"),
    Value = ConfigGet("ESP_Avatar"),
    Callback = Bind("ESP_Avatar")
}, "ESP_Avatar")
RJR["ESP"]:Dropdown(LDropdown({
    Title = L("头像位置"),
    Values = {"左边", "右边"},
    Value = ConfigGet("ESP_AvatarSide"),
    Callback = Bind("ESP_AvatarSide")
}))
RJR["ESP"]:Colorpicker({
    Title = L("名字颜色"),
    Default = hexToColor3(_G.ESP_NameColor),
    Callback = function(color)
        SaveHexColor("ESP_NameColor", color)
    end
})
RJR["ESP"]:Colorpicker({
    Title = L("等级颜色"),
    Default = hexToColor3(_G.ESP_LevelColor),
    Callback = function(color)
        SaveHexColor("ESP_LevelColor", color)
    end
})
RJR["ESP"]:Colorpicker({
    Title = L("赏金颜色"),
    Default = hexToColor3(_G.ESP_BountyColor),
    Callback = function(color)
        SaveHexColor("ESP_BountyColor", color)
    end
})
RJR["ESP"]:Colorpicker({
    Title = L("果实颜色"),
    Default = hexToColor3(_G.ESP_FruitColor),
    Callback = function(color)
        SaveHexColor("ESP_FruitColor", color)
    end
})
RJR["ESP"]:Colorpicker({
    Title = L("距离颜色"),
    Default = hexToColor3(_G.ESP_DistanceColor),
    Callback = function(color)
        SaveHexColor("ESP_DistanceColor", color)
    end
})
RJR["ESP"]:Colorpicker({
    Title = L("血量颜色"),
    Default = hexToColor3(_G.ESP_HPColor),
    Callback = function(color)
        SaveHexColor("ESP_HPColor", color)
    end
})
RJR["ESP"]:Slider({
    Title = L("ESP 字体大小"),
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

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1)
    ApplyCameraZoom()
end)

task.spawn(function()
    task.wait(0.5)
    ApplyCameraZoom()
end)

local DodgeNoCooldownRunning = false
local function DodgeNoCooldown()
    if _G.DodgeNoCooldown and not DodgeNoCooldownRunning then
        DodgeNoCooldownRunning = true
        task.spawn(function()
            if not getgc or not getupvalues or not setupvalue then DodgeNoCooldownRunning = false; return end

            for i,v in next, getgc() do
                local char = LocalPlayer.Character
                if char and char:FindFirstChild("Dodge") then
                    if typeof(v) == "function" and getfenv(v).script == char.Dodge then
                        for i2,v2 in next, getupvalues(v) do
                            if tostring(v2) == "0.4" then
                                task.spawn(function()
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

LocalPlayer.CharacterAdded:Connect(function()
    if _G.DodgeNoCooldown then
        task.wait(1)
        DodgeNoCooldown()
    end
end)

local DashConnection = nil
local function ManageDashLength()
    if _G.DashLengthEnabled then
        if DashConnection then task.cancel(DashConnection) end
        DashConnection = task.spawn(function()
            while _G.DashLengthEnabled do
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
    -- 分帧扫描, 避免一次性遍历整个 Workspace 卡住加载
    task.spawn(function()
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
    walkOnWaterConn = task.spawn(function()
        while task.wait(0.2) do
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
    waterRemoverConn = task.spawn(function()
        while _G.RemoveWater do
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
    clickJumpConn = UIS.InputBegan:Connect(function(input, gameProcessed)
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

local StartBringMobs, StopBringMobs

do
-- 聚怪 (移植自 main.lua): 每只怪挂一个 BodyPosition 拉过来, 不再每帧硬改 CFrame
local BRING_RANGE = 400
local BRING_MAX_ACTIVE = 8
local BRING_NEW_PER_SCAN = 4
local BRING_SCAN_INTERVAL = 0.25
local BRING_RING_RADIUS = 10

local BringJobs = {}
local bringRunning = false
local bringGen = 0
local simAt = 0

local function IsNoBringMob(model)
    local name = model and model.Name or ""
    return name == "Tyrant of the Skies" or name:find("Snowman", 1, true) ~= nil
end

-- Find the actual floor beneath the player, including while the player is
-- flying. NPCs are placed on a horizontal ring at floor height, not at HRP Y.
local function GetBringGroundCenter()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return nil end

    local excluded = { char }
    local enemies = Workspace:FindFirstChild("Enemies")
    if enemies then excluded[#excluded + 1] = enemies end
    local worldOrigin = Workspace:FindFirstChild("_WorldOrigin")
    local worldEnemies = worldOrigin and worldOrigin:FindFirstChild("Enemies")
    if worldEnemies then excluded[#excluded + 1] = worldEnemies end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = excluded
    params.IgnoreWater = true

    local origin = hrp.Position + Vector3.new(0, 8, 0)
    local hit = Workspace:Raycast(origin, Vector3.new(0, -250, 0), params)
    if hit then
        -- HumanoidRootPart is normally roughly 3 studs above the floor.
        return hit.Position + Vector3.new(0, 3, 0)
    end

    -- If no floor is found, use a small offset rather than 20 studs below HRP.
    return hrp.Position - Vector3.new(0, math.min(hrp.Size.Y * 0.5 + 1, 3), 0)
end

local function GetBringPosition(center, slot)
    local index = (math.max(1, tonumber(slot) or 1) - 1) % BRING_MAX_ACTIVE
    local angle = (index / BRING_MAX_ACTIVE) * math.pi * 2
    return center + Vector3.new(math.cos(angle) * BRING_RING_RADIUS, 0, math.sin(angle) * BRING_RING_RADIUS)
end

local function ClearBringJobs()
    for mob, job in pairs(BringJobs) do
        job.Done = true
        BringJobs[mob] = nil
    end
end

local function BringStart(mob, slot)
    if BringJobs[mob] or IsNoBringMob(mob) then return end
    local root = mob:FindFirstChild("HumanoidRootPart") or mob.PrimaryPart
    local hum = mob:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return end
    local job = { Done = false, Slot = slot or 1, ExpireAt = tick() + 60 }
    BringJobs[mob] = job
    task.spawn(function()
        local bodyPos = root:FindFirstChild("BringBodyPos")
        if not bodyPos then
            bodyPos = Instance.new("BodyPosition")
            bodyPos.Name = "BringBodyPos"
            bodyPos.MaxForce = Vector3.new(1000000, 1000000, 1000000)
            bodyPos.P = 8000
            bodyPos.D = 600
            bodyPos.Position = root.Position
            bodyPos.Parent = root
        end
        pcall(function() hum.WalkSpeed = 0 end)
        pcall(function() hum.JumpPower = 0 end)
        local failCount = 0
        while _G.BringMobs and not job.Done and mob.Parent and root.Parent and hum.Health > 0
            and tick() < job.ExpireAt do
            local groundCenter = GetBringGroundCenter()
            local feet = groundCenter and GetBringPosition(groundCenter, job.Slot)
            if feet and (root.Position - groundCenter).Magnitude <= BRING_RANGE + 100 then
                for _, part in ipairs(mob:GetChildren()) do
                    if part:IsA("BasePart") then part.CanCollide = false end
                end
                root.AssemblyLinearVelocity = Vector3.zero
                root.AssemblyAngularVelocity = Vector3.zero
                bodyPos.Position = feet
                failCount = 0
            else
                failCount = failCount + 1
            end
            if failCount > 15 then break end
            task.wait(0.04)
        end
        job.Done = true
        if BringJobs[mob] == job then BringJobs[mob] = nil end
        pcall(function()
            if bodyPos and bodyPos.Parent then bodyPos:Destroy() end
            for _, part in ipairs(mob:GetChildren()) do
                if part:IsA("BasePart") then part.CanCollide = true end
            end
        end)
    end)
end

local function BringScan()
    local groundCenter = GetBringGroundCenter()
    if not groundCenter then return end

    local now = tick()
    if now - simAt > 3 then
        simAt = now
        pcall(function()
            if sethiddenproperty then
                local sim = math.clamp(BRING_RANGE + 50, 100, 500)
                sethiddenproperty(LocalPlayer, "SimulationRadius", sim)
                sethiddenproperty(LocalPlayer, "MaxSimulationRadius", sim)
            end
        end)
    end

    local active = 0
    for mob, job in pairs(BringJobs) do
        local hum = mob:FindFirstChildOfClass("Humanoid")
        if not mob.Parent or not hum or hum.Health <= 0 then
            job.Done = true
            BringJobs[mob] = nil
        else
            job.ExpireAt = now + 60
            active = active + 1
        end
    end
    if active >= BRING_MAX_ACTIVE then return end

    local enemies = Workspace:FindFirstChild("Enemies")
    if not enemies then return end
    local candidates = {}
    for _, v in ipairs(enemies:GetChildren()) do
        if not BringJobs[v] and v:IsA("Model") and not IsNoBringMob(v) then
            local hum = v:FindFirstChildOfClass("Humanoid")
            local root = v:FindFirstChild("HumanoidRootPart") or v.PrimaryPart
            if hum and hum.Health > 0 and root then
                local d = (root.Position - groundCenter).Magnitude
                if d <= BRING_RANGE then
                    candidates[#candidates + 1] = { mob = v, d = d }
                end
            end
        end
    end
    table.sort(candidates, function(a, b) return a.d < b.d end)
    local limit = math.min(BRING_NEW_PER_SCAN, BRING_MAX_ACTIVE - active)
    for i = 1, math.min(limit, #candidates) do
        BringStart(candidates[i].mob, active + i)
    end
end

StartBringMobs = function()
    if bringRunning then return end
    bringRunning = true
    bringGen = bringGen + 1
    local myGen = bringGen
    task.spawn(function()
        while bringGen == myGen and _G.BringMobs do
            pcall(BringScan)
            task.wait(BRING_SCAN_INTERVAL)
        end
        if bringGen == myGen then
            bringRunning = false
            ClearBringJobs()
        end
    end)
end

StopBringMobs = function()
    _G.BringMobs = false
    bringRunning = false
    bringGen = bringGen + 1
    ClearBringJobs()
end
end

if _G.BringMobs then StartBringMobs() end

RJR[L("杂项")]:Slider({
    Title = L("视角缩放距离"),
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

CreateToggleWithHotkey(RJR[L("杂项")], {
    Title = L("冲刺无冷却"),
    Value = _G.DodgeNoCooldown,
    Callback = function(v)
        _G.DodgeNoCooldown = v
        if v then DodgeNoCooldown() end
        SaveConfiguration()
    end
}, "DodgeNoCooldown")

CreateToggleWithHotkey(RJR[L("杂项")], {
    Title = L("冲刺距离修改开关"),
    Value = _G.DashLengthEnabled,
    Callback = function(state)
        _G.DashLengthEnabled = state
        ManageDashLength()
        SaveConfiguration()
    end
}, "DashLengthEnabled")

RJR[L("杂项")]:Slider({
    Title = L("冲刺距离"),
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

RJR[L("杂项")]:Button({
    Title = L("减画质"),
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

CreateToggleWithHotkey(RJR[L("杂项")], {
    Title = L("移除岩浆 (需重进恢复)"),
    Value = ConfigGet("RemoveLava"),
    Callback = Bind("RemoveLava", { Start = StartRemoveLava, Stop = StopRemoveLava })
}, "RemoveLava")

CreateToggleWithHotkey(RJR[L("杂项")], {
    Title = L("移除雾 (需重进恢复)"),
    Value = ConfigGet("RemoveFog"),
    Callback = Bind("RemoveFog", function(v)
        if v then DoRemoveFog() end
    end)
}, "RemoveFog")

CreateToggleWithHotkey(RJR[L("杂项")], {
    Title = L("水上行走"),
    Value = ConfigGet("WalkOnWater"),
    Callback = Bind("WalkOnWater", { Start = StartWalkOnWater, Stop = StopWalkOnWater })
}, "WalkOnWater")

CreateToggleWithHotkey(RJR[L("杂项")], {
    Title = L("删除水面"),
    Value = ConfigGet("RemoveWater"),
    Callback = Bind("RemoveWater", { Start = StartRemoveWater, Stop = StopRemoveWater })
}, "RemoveWater")

CreateToggleWithHotkey(RJR[L("杂项")], {
    Title = L("解帧数限制 (仅电脑)"),
    Value = false,
    Callback = function(v)
        if v and setfpscap then
            setfpscap(999)
        end
    end
}, "UnlockFPS")

CreateToggleWithHotkey(RJR[L("杂项")], {
    Title = L("左键位移"),
    Value = ConfigGet("ClickJump"),
    Callback = Bind("ClickJump", { Start = StartClickJump, Stop = StopClickJump })
}, "ClickJump")

CreateToggleWithHotkey(RJR[L("杂项")], {
    Title = "Bring Mob",
    Value = ConfigGet("BringMobs") or false,
    Callback = Bind("BringMobs", { Start = StartBringMobs, Stop = StopBringMobs })
}, "BringMobs")

RJR[L("商店")]:Button({
    Title = L("重置数据"),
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
RJR[L("商店")]:Button({
    Title = L("重置种族"),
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
RJR[L("商店")]:Button({
    Title = L("切换海盗"),
    Icon = "anchor",
    Callback = function()
        local args = {
            "SetTeam",
            "Pirates"
        }
        game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(args))
    end
})
RJR[L("商店")]:Button({
    Title = L("切换海军"),
    Icon = "shield",
    Callback = function()
        local args = {
            "SetTeam",
            "Marines"
        }
        game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(args))
    end
})
RJR[L("商店")]:Button({
    Title = L("更换吸血鬼"),
    Icon = "moon",
    Callback = function()
        local args = {"Ectoplasm", "Change", 4}
        game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(args))
    end
})
RJR[L("商店")]:Button({
    Title = L("更换机器人"),
    Icon = "cpu",
    Callback = function()
        local args = {"CyborgTrainer", "Buy"}
        game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(args))
    end
})

pcall(function() Window:SelectTab(RJR[L("主要功能")].Index) end)



RJR[L("服务器")]:Button({
    Title = L("重进服务器"),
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
    local minOnly = label:match("大于([%d%.]+[Mm]?)")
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

    task.spawn(function()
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
                                Title = L("匹配到服务器"),
                                Content = L("地区: ") .. tostring(info.Region) .. "\n"
                                    .. L("人数: ") .. info.Players .. "/" .. info.MaxPlayers .. "\n"
                                    .. L("赏金: ") .. FormatNumber(info.Bounty),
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

RJR[L("服务器")]:Dropdown({
    Title = L("选择服务器区域"),
    Desc = L("跳服时搜索的服务器区域"),
    Values = {"Oregon", "Florida", "Texas", "California", "Hong Kong", "Germany", "Brazil", "Singapore"},
    Value = _G.ServerRegion,
    Callback = function(v)
        _G.ServerRegion = v
        SaveConfiguration()
        WindUI:Notify({ Title = L("区域设置"), Content = L("已切换为: ") .. v, Duration = 2 })
    end
})

RJR[L("服务器")]:Dropdown({
    Title = L("选择人数"),
    Desc = L("跳服时过滤人数范围"),
    Values = {"1-12", "3-12", "5-12", "7-12", "9-12"},
    Value = _G.HopPlayerRange,
    Callback = function(v)
        ApplyPlayerRange(v)
        SaveConfiguration()
        WindUI:Notify({ Title = L("人数设置"), Content = v .. " (" .. _G.HopMinPlayers .. "-" .. _G.HopMaxPlayers .. ")", Duration = 2 })
    end
})

RJR[L("服务器")]:Dropdown(LDropdown({
    Title = L("选择赏金"),
    Desc = L("跳服时过滤赏金范围"),
    Values = {"大于3m", "大于5m", "大于10m", "大于15m", "大于25m", "大于35m", "大于50m"},
    Value = _G.HopBountyRange,
    Callback = function(v)
        ApplyBountyRange(v)
        SaveConfiguration()
        WindUI:Notify({ Title = L("赏金设置"), Content = L(v) .. " (" .. FormatNumber(_G.HopMinBounty) .. " - " .. FormatNumber(_G.HopMaxBounty) .. ")", Duration = 2 })
    end
}))

RJR[L("服务器")]:Button({
    Title = L("跳服"),
    Icon = "wind",
    Callback = function()
        if getgenv().IsServerHopping == true then return end

        getgenv().IsServerHopping = true
        getgenv().ShuttingDown = true

        WindUI:Notify({
            Title = L("自动跳服"),
            Content = L("准备跳服...") .. "\n\n"
                .. L("设置区域为: ") .. _G.ServerRegion .. "\n"
                .. L("人数: ") .. _G.HopPlayerRange .. "\n"
                .. L("赏金: ") .. _G.HopBountyRange,
            Icon = "wind",
            Duration = 10
        })

        task.spawn(function()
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
                        Title = L("自动跳服"),
                        Content = L("未找到匹配的服务器"),
                        Icon = "wind",
                        Duration = 10
                    })
                    return
                end

                if LegacyServerHop() then return end

                getgenv().IsServerHopping = false
                WindUI:Notify({
                    Title = L("自动跳服"),
                    Content = L("跳服失败") .. "\n\n" .. L("请重新加入游戏"),
                    Icon = "wind",
                    Duration = 10
                })
                return
            end

            WindUI:Notify({
                Title = L("匹配到服务器"),
                Content = L("地区: ") .. tostring(target.Region) .. "\n"
                    .. L("人数: ") .. target.Count .. "/" .. Players.MaxPlayers .. "\n"
                    .. L("赏金: ") .. FormatNumber(target.Bounty),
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
                    Title = L("自动跳服"),
                    Content = L("跳服失败") .. "\n\n" .. L("请重新加入游戏"),
                    Icon = "wind",
                    Duration = 10
                })
                return
            end
            task.wait(0.3)
        end)
    end
})

RJR[L("服务器")]:Paragraph({
    Title = L("服务器id"),
    Desc = game.JobId,
    Buttons = {{
        Title = "Copy",
        Callback = function()
            setclipboard(game.JobId)
            WindUI:Notify({ Title = L("复制成功"), Content = L("已复制当前服务器ID"), Duration = 2 })
        end
    }}
})

RJR[L("服务器")]:Input({
    Title = L("输入服务器id"),
    Value = _G.JobId,
    Callback = function(value)
        _G.JobId = value
        SaveConfiguration()
    end
})

RJR[L("服务器")]:Button({
    Title = L("加入服务器 id"),
    Callback = function()
        if not _G.JobId or _G.JobId == "" then
            WindUI:Notify({ Title = L("操作失败"), Content = L("请先输入服务器ID"), Duration = 2 })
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

RJR[L("设置")]:Keybind({
    Title = L("窗口切换键"),
    Desc = L("切换窗口显示状态"),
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

local function SetCollide()
    local character = LocalPlayer.Character
    if not character then return end
    for _, v in ipairs(character:GetChildren()) do
        if v:IsA("BasePart") then
            v.CanCollide = false
            v.CanTouch   = true
            v.CanQuery   = true
        end
    end
end

local function SetNoCollide()
    local character = LocalPlayer.Character
    if not character then return end
    for _, v in ipairs(character:GetChildren()) do
        if v:IsA("BasePart") then
            v.CanCollide = false
            v.CanTouch   = true
            v.CanQuery   = true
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

    ActiveTween = game:GetService("TweenService"):Create(
        HRP,
        TweenInfo.new(Distance / Speed, Enum.EasingStyle.Linear),
        {CFrame = Pos}
    )

    local isActive = true
    task.spawn(function()
        while isActive and ActiveTween and ActiveTween.PlaybackState == Enum.PlaybackState.Playing do
            SetNoCollide()
            task.wait(0.001)
        end
    end)

    ActiveTween:Play()

    ActiveTween.Completed:Connect(function()
        isActive = false
        if Humanoid then
            SetCollide()
            Humanoid:ChangeState(Enum.HumanoidStateType.Running)
        end
    end)

    task.delay(0.05, function()
        if Humanoid then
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

local function validateOffset(val)
    local num = tonumber(val)
    if not num then return 0 end
    return math.clamp(num, -3000, 3000)
end

local PlayerDropdown = RJR[L("传送")]:Dropdown({
    Title = L("选择目标玩家"),
    Values = GetPlayerList(),
    Value = _G.SelectPly,
    Callback = function(selectedValue)
        if selectedValue and selectedValue ~= "" then
            _G.SelectPly = selectedValue
            WindUI:Notify({ Title = L("选择目标玩家"), Content = L("已设置为") .. selectedValue, Duration = 2 })
        else
            _G.SelectPly = ""
        end
    end
})

RJR[L("传送")]:Button({
    Title = L("刷新玩家列表"),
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
        WindUI:Notify({ Title = L("刷新玩家列表"), Content = L("加载完成"), Duration = 2 })
    end
})

getgenv().Key = "1"
getgenv().Key2 = "test"
getgenv().test = "hello"
CreateToggleWithHotkey(RJR[L("传送")], {
    Title = L("观战玩家"),
    Value = _G.SpectatePlys,
    Callback = function(value)
        _G.SpectatePlys = value
        if value and _G.SelectPly == "" then
            WindUI:Notify({ Title = L("操作失败"), Content = L("请先选择目标玩家"), Duration = 2 })
            _G.SpectatePlys = false
            return
        end
        task.spawn(function()
            local Camera = workspace.CurrentCamera
            repeat
                task.wait(0.1)
                local TargetPlr = Players:FindFirstChild(_G.SelectPly)
                if not TargetPlr or not TargetPlr.Character or not TargetPlr.Character:FindFirstChildOfClass("Humanoid") then
                    WindUI:Notify({ Title = L("观战中断"), Content = L("目标玩家不存在/角色消失"), Duration = 2 })
                    _G.SpectatePlys = false
                    break
                end
                Camera.CameraSubject = TargetPlr.Character.Humanoid
            until _G.SpectatePlys == false
            if LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
                Camera.CameraSubject = LocalPlayer.Character.Humanoid
                WindUI:Notify({ Title = L("观战结束"), Content = L("已恢复本地视角"), Duration = 2 })
            end
        end)
    end
}, "SpectatePlys")

local TeleportPlyConnection

CreateToggleWithHotkey(RJR[L("传送")], {
    Title = L("平滑传送至玩家"),
    Value = _G.TeleportPly,
    Callback = function(value)
        _G.TeleportPly = value
        if value and _G.SelectPly == "" then
            WindUI:Notify({ Title = L("操作失败"), Content = L("请先选择目标玩家"), Duration = 2 })
            _G.TeleportPly = false
            return
        end

        if TeleportPlyConnection then
            TeleportPlyConnection:Disconnect()
            TeleportPlyConnection = nil
        end

        if value then
            WindUI:Notify({
                Title = L("传送开启"),
                Content = L("已开始传送玩家（偏移X:")..(_G.TeleportOffsetX).." Y:"..(_G.TeleportOffsetY).." Z:"..(_G.TeleportOffsetZ).."）",
                Duration = 2
            })

            TeleportPlyConnection = RunService.Stepped:Connect(function()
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
            WindUI:Notify({ Title = L("传送关闭"), Content = L("已停止传送目标玩家"), Duration = 2 })
        end
    end
}, "TeleportPly")

local ChaseAPI = { Start = nil, Stop = nil, HotkeyTarget = nil }

do

local ChaseCFG = {
    snapDist       = 70,
    snapInterval   = 0.01,
    predictLead    = 0.18,
    sampleInterval = 0.08,
}

local ChaseActive = nil
local ChaseConn = nil
local ChaseLastSnap = 0
local ChaseSample = nil

local function ChaseStop()
    if ChaseConn then ChaseConn:Disconnect() ChaseConn = nil end
    StopTween()
    ChaseActive = nil
    ChaseSample = nil
end

local function ChaseStart(mode)
    ChaseStop()
    ChaseActive = mode
    ChaseConn = RunService.Stepped:Connect(function()
        if not ChaseActive then return end
        local myChar = LocalPlayer.Character
        local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
        local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
        if not myHRP or not myHum or myHum.Health <= 0 then
            return
        end

        local tH = nil
        if ChaseActive == "player" then
            local tPlr = Players:FindFirstChild(_G.SelectPly)
            tH = tPlr and tPlr.Character and tPlr.Character:FindFirstChild("HumanoidRootPart")
        elseif ChaseActive == "hotkey" then
            local tPlr = ChaseAPI.HotkeyTarget
            tH = tPlr and tPlr.Parent and tPlr.Character and tPlr.Character:FindFirstChild("HumanoidRootPart")
        elseif ChaseActive == "nearest" then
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
        if ChaseSample then
            local dt = now - ChaseSample.t
            if dt > 0 and dt < 1 and (targetPos - ChaseSample.pos).Magnitude <= 500 then
                vel = (targetPos - ChaseSample.pos) / dt
            end
        end
        if not ChaseSample or now - ChaseSample.t >= ChaseCFG.sampleInterval then
            ChaseSample = { pos = targetPos, t = now }
        end

        local off = Vector3.new(_G.TeleportOffsetX, _G.TeleportOffsetY, _G.TeleportOffsetZ)

        if dist <= ChaseCFG.snapDist then
            StopTween()
            myHRP.AssemblyLinearVelocity = Vector3.zero
            if now - ChaseLastSnap >= ChaseCFG.snapInterval then
                ChaseLastSnap = now
                pcall(function() myHRP.CFrame = tH.CFrame + vel * ChaseCFG.predictLead + off end)
            end
        else
            topos(tH.CFrame + off, GetTweenSpeed())
        end
    end)
end

ChaseAPI.Start = ChaseStart
ChaseAPI.Stop = ChaseStop

local Lock2Toggle = CreateToggleWithHotkey(RJR[L("传送")], {
    Title = L("锁人2"),
    Value = _G.Lock2,
    Callback = function(value)
        _G.Lock2 = value
        if value then
            if _G.SelectPly == "" then
                WindUI:Notify({ Title = L("操作失败"), Content = L("请先选择目标玩家"), Duration = 2 })
                _G.Lock2 = false
                return
            end
            _G.TweenNearest = false
            ChaseStart("player")
            WindUI:Notify({ Title = L("锁人2开启"), Content = L("平滑追踪目标，近距离自动锁定"), Duration = 2 })
        else
            ChaseStop()
            WindUI:Notify({ Title = L("锁人2关闭"), Content = L("已停止锁定目标"), Duration = 2 })
        end
        SaveConfiguration()
    end
}, "Lock2")

local NearestToggle = CreateToggleWithHotkey(RJR[L("传送")], {
    Title = L("传送至最近玩家"),
    Value = _G.TweenNearest,
    Callback = function(value)
        _G.TweenNearest = value
        if value then
            _G.Lock2 = false
            ChaseStart("nearest")
            WindUI:Notify({ Title = L("最近玩家传送开启"), Content = L("平滑追踪最近的玩家"), Duration = 2 })
        else
            ChaseStop()
            WindUI:Notify({ Title = L("最近玩家传送关闭"), Content = L("已停止锁定目标"), Duration = 2 })
        end
        SaveConfiguration()
    end
}, "TweenNearest")

pcall(function()
    if Lock2Toggle.Unlock then Lock2Toggle:Unlock() end
    if NearestToggle.Unlock then NearestToggle:Unlock() end
end)

if _G.Lock2 and _G.SelectPly ~= "" then
    ChaseStart("player")
elseif _G.TweenNearest then
    ChaseStart("nearest")
end
end

RJR[L("传送")]:Slider({
    Title = L("统一传送速度"),
    Value = {
        Min = 0,
        Max = 500,
        Default = ConfigGet("TweenSpeed") or 180
    },
    Callback = Bind("TweenSpeed")
})

RJR[L("传送")]:Divider()

RJR[L("传送")]:Input({
    Title = L("X轴偏移"),
    Value = tostring(_G.TeleportOffsetX),
    Placeholder = "-3000 - 3000",
    Callback = function(inputVal)
        _G.TeleportOffsetX = validateOffset(inputVal)
        SaveConfiguration()
    end
})

RJR[L("传送")]:Input({
    Title = L("Y轴偏移"),
    Value = tostring(_G.TeleportOffsetY),
    Placeholder = "-3000 - 3000",
    Callback = function(inputVal)
        _G.TeleportOffsetY = validateOffset(inputVal)
        SaveConfiguration()
    end
})

RJR[L("传送")]:Input({
    Title = L("Z轴偏移"),
    Value = tostring(_G.TeleportOffsetZ),
    Placeholder = "-3000 - 3000",
    Callback = function(inputVal)
        _G.TeleportOffsetZ = validateOffset(inputVal)
        SaveConfiguration()
    end
})

RJR[L("设置")]:Dropdown({
    Title = L("选择主题"),
    Values = themeList,
    Value = _G.Theme,
    Callback = function(v)
        _G.Theme = v
        WindUI:SetTheme(v)
    end
})

RJR[L("设置")]:Button({
    Title = L("保存配置"),
    Callback = function()
        SaveConfig(true)
        WindUI:Notify({ Title = L("保存配置"), Content = L("加载完成"), Duration = 2 })
    end
})

RJR[L("设置")]:Button({
    Title = L("加载配置"),
    Callback = function()
        LoadConfig()
        WindUI:Notify({ Title = L("加载配置"), Content = L("加载完成"), Duration = 2 })
    end
})

-- Keep the Silent Aim, lock-hotkey and final settings UI in a separate
-- function prototype. The main chunk already contains many feature locals;
-- this avoids Luau's 200-local-register limit without changing feature logic.
task.spawn(function()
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
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    Camera = workspace.CurrentCamera or Camera
end)

local function IsAlive(character)
    if not character then return false end
    local hum = character:FindFirstChildOfClass("Humanoid")
    return hum ~= nil and hum.Health > 0
end

local function GetAimOrigin()
    local vs = Camera.ViewportSize
    if _G.FOVMode == "屏幕中心" then
        return Vector2.new(vs.X / 2, vs.Y / 2)
    end
    local p = UIS:GetMouseLocation()
    if p.X <= 0 or p.Y <= 0 then
        return Vector2.new(vs.X / 2, vs.Y / 2)
    end
    return p
end

RunService.RenderStepped:Connect(function()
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

-- 目标是否在屏幕内 (在镜头前方并且落在视口里)
local function IsOnScreen(part)
    local _, onScreen = Camera:WorldToViewportPoint(part.Position)
    return onScreen
end

local function FindTarget()
    local method = _G.SilentAimMethod or "鼠标最近的玩家"
    local allow360 = _G.SilentAim360 == true

    if method == "选择玩家" then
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

    if method == "最近的玩家" then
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

-- 自瞄预判: 用最近 0.2 秒的真实位移算速度 (飞行/传送脚本的玩家 AssemblyLinearVelocity 常为 0, 不可靠)
local PREDICT_WINDOW = 0.2        -- 采样时长 (秒)
local PREDICT_BASE = 0.1          -- 固定提前 (秒)
local PREDICT_PROJECTILE = 800    -- 估计的技能飞行速度 (格/秒)
local PREDICT_MAX_TIME = 0.6      -- 最多提前多少秒
local PREDICT_MAX_LEAD = 150      -- 最多提前多少格
local PREDICT_JUMP = 60           -- 一帧移动超过这么多格视为瞬移, 重新采样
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

-- 只有技能用预判: 记住最后按的是技能键还是 M1/R (按住技能键时点 M1 仍算技能)
local SKILL_KEYS = {
    [Enum.KeyCode.Z] = true, [Enum.KeyCode.X] = true, [Enum.KeyCode.C] = true,
    [Enum.KeyCode.V] = true, [Enum.KeyCode.F] = true,
}
local lastAction, heldSkills = nil, {}
UIS.InputBegan:Connect(function(input)
    if UIS:GetFocusedTextBox() then return end
    if SKILL_KEYS[input.KeyCode] then
        heldSkills[input.KeyCode] = true
        lastAction = "skill"
    elseif (input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.R)
        and next(heldSkills) == nil then
        lastAction = "m1r"
    end
end)
UIS.InputEnded:Connect(function(input)
    heldSkills[input.KeyCode] = nil
end)
UIS.WindowFocusReleased:Connect(function()
    table.clear(heldSkills)
end)

-- 没开预判, 目标刚切换, 或正在用 M1/R 时, 用目标的实时位置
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

-- __index hook 是全游戏最热的路径: 没在瞄时第一行就返回, 不查 _G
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

-- 屏幕外目标: 红线指向屏幕边缘对应方向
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
RunService.RenderStepped:Connect(function()
    local wantAim = _G.SilentAimM1R or _G.SilentAimSkill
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
    skillAimOn = _G.SilentAimSkill == true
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
        title.Text = L("快捷锁人")
    end
    if LockHotkey.active and LockHotkey.target then
        status.Text = L("正在锁人: ") .. LockHotkey.target.Name
        status.TextColor3 = Color3.fromRGB(90, 255, 140)
        info.Text = L("距离: ") .. math.floor(LockHotkey.distance) .. L("米") .. "  |  " .. L("快捷键: ") .. hotkeyText
        btn.Text = L("解除锁定")
        btn.BackgroundColor3 = Color3.fromRGB(160, 50, 50)
    elseif LockHotkey.active then
        status.Text = L("正在锁人...")
        status.TextColor3 = Color3.fromRGB(255, 200, 70)
        info.Text = L("快捷键: ") .. hotkeyText
        btn.Text = L("解除锁定")
        btn.BackgroundColor3 = Color3.fromRGB(160, 50, 50)
    else
        status.Text = L("未锁定")
        status.TextColor3 = Color3.fromRGB(255, 95, 95)
        info.Text = L("快捷键: ") .. hotkeyText .. "  |  " .. L("按下按键开始锁定")
        btn.Text = L("开始锁定")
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
        WindUI:Notify({ Title = L("快捷锁人"), Content = L("请先选择目标玩家"), Duration = 1.5 })
        return
    end

    LockHotkey.target = targetPlayer
    LockHotkey.active = true
    LockHotkey.uiTick = 0
    LockHotkeyUpdateUI()

    ChaseAPI.HotkeyTarget = targetPlayer
    ChaseAPI.Start("hotkey")

    task.spawn(function()
        while LockHotkey.active do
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
    title.Text = L("快捷锁人")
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
    status.Text = L("未锁定")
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
    btn.Text = L("开始锁定")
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
    LockHotkey.conns.dragMove = UIS.InputChanged:Connect(function(input)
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
    LockHotkey.conn = UIS.InputBegan:Connect(function(input)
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

RJR[L("绘制")]:Divider()
do
local FOVSection = RJR[L("绘制")]:Section({ Title = L("自瞄范围设置") })

CreateToggleWithHotkey(FOVSection, {
    Title = L("显示 FOV 范围"),
    Value = _G.SilentAimShowFOV,
    Callback = function(v)
        c.Visible = v
        _G.SilentAimShowFOV = v
        SaveConfiguration()
    end
}, "SilentAimShowFOV")

FOVSection:Dropdown(LDropdown({
    Title = L("FOV 位置"),
    Values = {"跟随鼠标", "屏幕中心"},
    Value = _G.FOVMode,
    Callback = function(v)
        _G.FOVMode = v
        _G.SilentAimFOVMode = v
        SaveConfiguration()
    end
}))

FOVSection:Slider({
    Title = L("FOV 半径大小"),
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
    Title = L("FOV 范围颜色"),
    Default = Color3.fromRGB(255, 0, 0),
    Callback = function(v)
        c.Color = v
    end
})

RJR[L("绘制")]:Divider()

local AimSection = RJR[L("绘制")]:Section({ Title = L("自瞄设置") })

CreateToggleWithHotkey(AimSection, {
    Title = L("M1 R 自瞄"),
    Value = ConfigGet("SilentAimM1R"),
    Callback = Bind("SilentAimM1R")
}, "SilentAimM1R")

CreateToggleWithHotkey(AimSection, {
    Title = L("技能自瞄"),
    Value = ConfigGet("SilentAimSkill"),
    Callback = Bind("SilentAimSkill")
}, "SilentAimSkill")

AimSection:Dropdown({
    Title = L("指定技能自瞄"),
    Values = {"Z", "X", "C", "V", "F"},
    Value = ConfigGet("SilentAimSkills"),
    Multi = true,
    Callback = Bind("SilentAimSkills")
})

AimSection:Dropdown(LDropdown({
    Title = L("静默瞄准方法"),
    Values = {"鼠标最近的玩家", "最近的玩家", "选择玩家"},
    Value = ConfigGet("SilentAimMethod") or "鼠标最近的玩家",
    Callback = Bind("SilentAimMethod")
}))

CreateToggleWithHotkey(AimSection, {
    Title = L("360°瞄准"),
    Desc = L("开启后「最近的玩家/选择玩家」可锁屏幕外目标, 关闭只锁视野内"),
    Value = ConfigGet("SilentAim360"),
    Callback = Bind("SilentAim360")
}, "SilentAim360")

CreateToggleWithHotkey(AimSection, {
    Title = L("自瞄预判"),
    Desc = L("根据目标移动速度、距离和延迟, 自动瞄准目标前方 (只对技能生效)"),
    Value = ConfigGet("SilentAimPredict"),
    Callback = Bind("SilentAimPredict")
}, "SilentAimPredict")

CreateToggleWithHotkey(AimSection, {
    Title = L("瞄准玩家"),
    Value = ConfigGet("SilentAimTargetPlayers"),
    Callback = Bind("SilentAimTargetPlayers")
}, "SilentAimTargetPlayers")

CreateToggleWithHotkey(AimSection, {
    Title = L("瞄准 NPC"),
    Value = ConfigGet("SilentAimTargetMobs"),
    Callback = Bind("SilentAimTargetMobs")
}, "SilentAimTargetMobs")

CreateToggleWithHotkey(AimSection, {
    Title = L("团队检测"),
    Value = ConfigGet("SilentAimTeamCheck"),
    Callback = Bind("SilentAimTeamCheck")
}, "SilentAimTeamCheck")

CreateToggleWithHotkey(AimSection, {
    Title = L("排除未开启pvp"),
    Value = ConfigGet("SilentAimExcludePVP"),
    Callback = Bind("SilentAimExcludePVP")
}, "SilentAimExcludePVP")

CreateToggleWithHotkey(AimSection, {
    Title = L("排除安全区"),
    Value = ConfigGet("SilentAimExcludeSafeZone"),
    Callback = Bind("SilentAimExcludeSafeZone")
}, "SilentAimExcludeSafeZone")

CreateToggleWithHotkey(AimSection, {
    Title = L("显示锁定红线"),
    Value = ConfigGet("SilentAimShowLine"),
    Callback = Bind("SilentAimShowLine")
}, "SilentAimShowLine")

AimSection:Dropdown({
    Title = L("瞄准部位"),
    Values = {"HumanoidRootPart", "Head", "Torso", "UpperTorso", "LowerTorso"},
    Value = ConfigGet("SilentAimPart"),
    Callback = Bind("SilentAimPart")
})

RJR[L("绘制")]:Divider()

local SilentAimPlayerDropdown = RJR[L("绘制")]:Dropdown({
    Title = L("选择瞄准玩家"),
    Values = GetPlayerList(),
    Value = _G.SilentAimSelectedPlayer,
    Callback = function(v)
        _G.SilentAimSelectedPlayer = v or ""
        SaveConfiguration()
    end
})

RJR[L("绘制")]:Button({
    Title = L("刷新玩家列表"),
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

CreateToggleWithHotkey(RJR[L("绘制")], {
    Title = L("快捷键锁人"),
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

RJR[L("绘制")]:Keybind({
    Title = L("锁人快捷键"),
    Value = _G.LockHotkeyKey or "H",
    Callback = function(v)
        _G.LockHotkeyKey = v
        LockHotkeyUpdateUI()
        SaveConfiguration()
    end
})

if _G.LockHotkey then StartLockHotkey() end

RJR[L("绘制")]:Divider()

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
        autoSoruConn = task.spawn(function()
            while _G.AutoSoru do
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

    CreateToggleWithHotkey(RJR[L("绘制")], {
        Title = L("自动瞬步"),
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
    WindUI:Notify({ Title = L("保存配置"), Content = L("自动保存已开启"), Duration = 3 })
end)
end)
