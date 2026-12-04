-- =============================================================
-- [SECURITY] DISPATCH AUTH VERIFICATION & ANTI-LEAK
-- =============================================================
local DEV_MODE = true

local function VerifyAuth()
    if DEV_MODE then return true end

    local genv = getgenv and getgenv() or _G
    local dispatch = genv._HUBHUBHUB_AUTH_DISPATCH or genv._DOORS_AUTH_DISPATCH
    if type(dispatch) ~= "function" then
        return false
    end

    local payload = dispatch()
    if type(payload) ~= "table" or not payload.Token or not payload.UserId or not payload.Key then
        return false
    end

    local lp = game:GetService("Players").LocalPlayer
    if not lp or lp.UserId ~= payload.UserId then
        return false
    end

    local currentWindow = math.floor(os.time() / 60)
    for offset = -1, 1 do
        local window = currentWindow + offset
        local seedStr = tostring(payload.Key) .. "::" .. tostring(payload.UserId) .. "::" .. tostring(window) .. "::ENFOSI_SECURE_AUTH"
        local hash = 5381
        for i = 1, #seedStr do
            hash = ((hash * 33) + seedStr:byte(i)) % 2147483647
        end
        if tostring(hash) == tostring(payload.Token) then
            return true
        end
    end
    return false
end

if not VerifyAuth() then
    local lp = game:GetService("Players").LocalPlayer or game:GetService("Players").PlayerAdded:Wait()
    if lp then
        pcall(function() lp:Kick("Direct execution prohibited [SEC_AUTH_FAIL]") end)
    end
    return
end

-- Снятие прошлого экземпляра хаба при перезапуске
if type(getgenv) == "function" then
    local genv = getgenv()
    if genv._HUBHUBHUB_ACTIVE and type(genv._HUBHUBHUB_ACTIVE.unload) == "function" then
        pcall(genv._HUBHUBHUB_ACTIVE.unload)
        task.wait(0.2)
    end
end

-- @script enfosi
-- @gameId 0
-- @authNamespace ENFOSI_SECURE_AUTH
-- @version 1.5.0

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local StatsService = game:GetService("Stats")
local TeleportService = game:GetService("TeleportService")

local player = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- === СИСТЕМА ЛОКАЛИЗАЦИИ ===
local currentLang = "RU"

local TRANSLATIONS = {
    EN = {
        TITLE = "HUBHUBHUB ENFOSI ❄️",
        NOTIF_LOADED = "hubhubhub enfosi Loaded! Press F2 to Toggle Menu",
        NOTIF_LANG_CHANGED = "Language switched to English!",
        
        -- Tabs
        TAB_COMBAT = "COMBAT",
        TAB_PHYSICS = "PHYSICS / ORBIT",
        TAB_EXPLOITS = "DUPE / EXPLOITS",
        TAB_VISUALS = "ESP / RADAR",
        TAB_SURVIVAL = "SURVIVAL",
        TAB_SETTINGS = "SETTINGS",
        
        -- Combat & Kill Aura
        DIV_KILL_AURA = "GUN KILL AURA (RANGED ONLY)",
        TOG_KILL_AURA = "Kill Aura (Guns Only)",
        TOG_HEADSHOTS = "100% Critical Headshots",
        SLD_ATTACK_RADIUS = "Gun Attack Range",

        -- Combat Automation
        DIV_AUTOMATION = "AUTOMATION",
        TOG_AUTO_REFILL = "Auto Ammo Refill",
        TOG_AUTO_RELOAD = "Auto Reload Gun",
        TOG_AUTO_READY = "Auto Ready Round",

        -- Physics & Projectiles Manipulation
        DIV_PHYSICS_MASTER = "PHYSICS OBJECTS MANIPULATION",
        TOG_PHYSICS_AURA = "Orbit & Ram Aura",
        BTN_PHYSICS_TARGET_MODE = "Targets: ",
        BTN_PHYSICS_DIST_MODE = "Mode: ",
        TARGET_MODE_ENEMIES = "Enemies (Enphosians)",
        TARGET_MODE_PLAYERS = "Players",
        TARGET_MODE_ALL = "All (Enemies + Players)",
        TARGET_MODE_SELF = "Self (Orbit / Shield)",
        DIST_MODE_FOCUS = "All on One Target (Focus)",
        DIST_MODE_DISTRIBUTE = "1 Object per 1 Target",
        DIV_PHYSICS_OBJECTS = "SELECT CONTROLLABLE OBJECTS",
        DIV_INDIVIDUAL_TARGETS = "PER-OBJECT TARGETS",
        SUB_MODE_DEFAULT = "Global",
        SUB_MODE_ENEMIES = "Enemies",
        SUB_MODE_SELF = "Self",
        SUB_MODE_PLAYERS = "Players",
        SUB_MODE_ALL = "All",
        OBJ_LABEL_BRICK = "🧱 Brick: ",
        TOG_SPRUG_ESP = "🟡 Sprug ESP (Yellow)",
        OBJ_LABEL_GLOOBNUT = "🥜 Gloobnut: ",
        OBJ_LABEL_CHEERMINE = "💣 Mine: ",
        OBJ_LABEL_PRESENT = "🎁 Box: ",
        TOG_OBJ_BRICK = "🧱 Bricks (Hammer)",
        TOG_OBJ_GLOOBNUT = "🥜 Gloobnut",
        TOG_OBJ_CHEERMINE = "💣 Cheermine (Mine)",
        TOG_OBJ_PRESENT = "🎁 Present (Box)",
        DIV_PHYSICS_CONFIG = "ORBIT & RAMMING CONFIG",
        SLD_PHYSICS_RADIUS = "Orbit Distance",
        SLD_PHYSICS_SPEED = "Orbit & Ram Speed",
        SLD_PHYSICS_RANGE = "Search Target Range",
        
        -- Exploits & Dupe
        DIV_MULTI_EQUIP = "MULTI-EQUIP",
        TOG_MULTI_EQUIP = "Hold All Weapons (Multi-Equip)",
        DIV_DUPE = "SHOP WEAPON DUPE EXPLOIT",
        DUPE_TUTORIAL_TITLE = "— STEP-BY-STEP DUPE TUTORIAL —",
        DUPE_TUTORIAL = [[PREREQUISITE: You MUST have at least 2 DIFFERENT purchased tools in your inventory!

1. Turn on 'Hold All Weapons (Multi-Equip)'.
2. Wait between rounds (Intermission) and open the Shop UI.
3. Select ONE of the weapons currently in your hands and click SELL.
   -> (Because weapons are locked, the game's unequip logic fails and the weapon STAYS in your hands!).
4. Buy the exact same weapon back from the shop!
5. You now have +1 duplicate copy of that item!
6. Repeat Selling & Re-purchasing to duplicate more items.]],
        
        -- Visuals
        DIV_RADAR = "SMART RADAR & 100% UNMASKING",
        TOG_ENEMY_ESP = "🔴 Revealed Enemies (Enphosians)",
        TOG_DISGUISED_ESP = "🟣 Disguised / Fake Enemies (Purple)",
        TOG_BOSS_ESP = "👑 Bosses ESP (Gold)",
        TOG_CORE_ESP = "🛡️ Statue Core ESP",
        TOG_INNOCENT_ESP = "🟢 Real Innocents (DO NOT HIT)",
        TOG_UNKNOWN_ESP = "❔ Unrecognized NPCs (grey, diagnostic)",
        TOG_ITEMS_ESP = "📦 Ammo & Heal Pads ESP",
        DIV_RENDER = "RENDER",
        TOG_FULLBRIGHT = "Fullbright",
        SLD_FOV = "Field of View",
        
        -- Survival
        DIV_MOVEMENT = "SAFE MOVEMENT",
        TOG_SPEED = "Speed Enabled",
        TOG_JUMP = "Jump Enabled",
        SLD_SPEED = "WalkSpeed Multiplier",
        SLD_JUMP = "JumpPower Multiplier",
        DIV_PROTECTION = "PROTECTION & SMART HEAL",
        TOG_AUTO_HEAL = "Smart Auto Heal (Pads)",
        SLD_HEAL_THRESHOLD = "Heal Trigger HP %",
        TOG_NOCLIP = "Noclip (Barriers)",
        TOG_ANTI_JUMPSCARE = "Anti-Jumpscare & Dark",
        TOG_ANTI_ORB = "🛡️ Anti-Eye of Enphoso (Safe)",
        TOG_ANTI_ORB_SHAKE = "🛡️ Anti-Camera Shake (All)",
        
        -- Settings
        DIV_PANEL = "PANEL CONFIG",
        BTN_LANG = "Language: English [Switch to RU]",
        BTN_UNLOAD = "Unload Hub"
    },
    RU = {
        TITLE = "HUBHUBHUB ENFOSI ❄️",
        NOTIF_LOADED = "hubhubhub enfosi загружен! Нажмите F2 для меню",
        NOTIF_LANG_CHANGED = "Язык переключен на Русский!",
        
        -- Tabs
        TAB_COMBAT = "БОЙ",
        TAB_PHYSICS = "ФИЗИКА / ТАРАН",
        TAB_EXPLOITS = "ДЮП / АБУЗЫ",
        TAB_VISUALS = "ESP / РАДАР",
        TAB_SURVIVAL = "ВЫЖИВАНИЕ",
        TAB_SETTINGS = "НАСТРОЙКИ",
        
        -- Combat & Kill Aura
        DIV_KILL_AURA = "КИЛЛ-АУРА (ТОЛЬКО ОГНЕСТРЕЛ)",
        TOG_KILL_AURA = "Килл-аура (Только огнестрел)",
        TOG_HEADSHOTS = "100% Хедшоты",
        SLD_ATTACK_RADIUS = "Дальность стрельбы",

        -- Combat Automation
        DIV_AUTOMATION = "АВТОМАТИЗАЦИЯ",
        TOG_AUTO_REFILL = "Авто-патроны",
        TOG_AUTO_RELOAD = "Авто-перезарядка",
        TOG_AUTO_READY = "Авто-готовность",

        -- Physics & Projectiles Manipulation
        DIV_PHYSICS_MASTER = "МАНИПУЛЯЦИЯ ОБЪЕКТАМИ (ФИЗИКА)",
        TOG_PHYSICS_AURA = "Аура предметов (Таран/Орбита)",
        BTN_PHYSICS_TARGET_MODE = "Цели: ",
        BTN_PHYSICS_DIST_MODE = "Режим: ",
        TARGET_MODE_ENEMIES = "Враги (Enphosians)",
        TARGET_MODE_PLAYERS = "Игроки",
        TARGET_MODE_ALL = "Все (Враги + Игроки)",
        TARGET_MODE_SELF = "Себя (Орбита / Щит)",
        DIST_MODE_FOCUS = "Все на одного (Фокус)",
        DIST_MODE_DISTRIBUTE = "1 объект на 1 цель",
        DIV_PHYSICS_OBJECTS = "ВЫБОР ОБЪЕКТОВ",
        DIV_INDIVIDUAL_TARGETS = "ЦЕЛИ ДЛЯ КАЖДОГО ПРЕДМЕТА",
        SUB_MODE_DEFAULT = "Общие",
        SUB_MODE_ENEMIES = "Враги",
        SUB_MODE_SELF = "Себя",
        SUB_MODE_PLAYERS = "Игроки",
        SUB_MODE_ALL = "Все",
        OBJ_LABEL_BRICK = "🧱 Кирпич: ",
        OBJ_LABEL_GLOOBNUT = "🥜 Глубнат: ",
        OBJ_LABEL_CHEERMINE = "💣 Мина: ",
        OBJ_LABEL_PRESENT = "🎁 Подарок: ",
        TOG_OBJ_BRICK = "🧱 Кирпичи (Молоток)",
        TOG_OBJ_GLOOBNUT = "🥜 Глубнат (Gloobnut)",
        TOG_OBJ_CHEERMINE = "💣 Мины (Cheermine)",
        TOG_OBJ_PRESENT = "🎁 Подарки (Present)",
        DIV_PHYSICS_CONFIG = "НАСТРОЙКИ ТАРАНА И ОРБИТЫ",
        SLD_PHYSICS_RADIUS = "Радиус орбиты",
        SLD_PHYSICS_SPEED = "Скорость тарана",
        SLD_PHYSICS_RANGE = "Дальность поиска",
        
        -- Exploits & Dupe
        DIV_MULTI_EQUIP = "МУЛЬТИ-ЭКИПИРОВКА",
        TOG_SPRUG_ESP = "🟡 Спруг ESP (Sprug)",
        TOG_MULTI_EQUIP = "Держать всё оружие",
        DIV_DUPE = "ДЮП ОРУЖИЯ В МАГАЗИНЕ",
        DUPE_TUTORIAL_TITLE = "— ПОШАГОВЫЙ ГАЙД ПО ДЮПУ —",
        DUPE_TUTORIAL = [[УСЛОВИЕ: В инвентаре должно быть минимум 2 РАЗНЫХ купленных предмета!

1. Включите 'Держать всё оружие'.
2. Между волнами (в перерыве) откройте меню Магазина (Shop).
3. Выберите ОДИН из надетых предметов и нажмите ПРОДАТЬ (Sell).
   -> (Так как в руках зажато несколько предметов, скрипт игры сломается и предмет НЕ исчезнет из рук!).
4. Купите этот же предмет заново в магазине!
5. Теперь у вас 2 одинаковых рабочих предмета!
6. Повторяйте Продажу и Покупку сколько угодно раз.]],
        
        -- Visuals
        DIV_RADAR = "УМНЫЙ РАДАР (100% ТОЧНОСТЬ)",
        TOG_ENEMY_ESP = "🔴 Раскрытые враги (Enphosians)",
        TOG_DISGUISED_ESP = "🟣 Скрытые Фейки ESP (Любой класс)",
        TOG_BOSS_ESP = "👑 Боссы ESP (Золотые)",
        TOG_CORE_ESP = "🛡️ Статуя Core ESP",
        TOG_INNOCENT_ESP = "🟢 Настоящие мирные (НЕ БИТЬ)",
        TOG_UNKNOWN_ESP = "❔ Нераспознанные NPC (серые, диагностика)",
        TOG_ITEMS_ESP = "📦 Патроны и Хилки",
        DIV_RENDER = "ГРАФИКА",
        TOG_FULLBRIGHT = "Fullbright (Яркость)",
        SLD_FOV = "Угол обзора (FOV)",
        
        -- Survival
        DIV_MOVEMENT = "БЕЗОПАСНАЯ СКОРОСТЬ",
        TOG_SPEED = "Скорость включена",
        TOG_JUMP = "Прыжок включен",
        SLD_SPEED = "Множитель скорости",
        SLD_JUMP = "Сила прыжка",
        DIV_PROTECTION = "ЗАЩИТА И УМНЫЙ ХИЛЛ",
        TOG_AUTO_HEAL = "Умный авто-хилл (Pads)",
        SLD_HEAL_THRESHOLD = "Хилить при HP % ниже",
        TOG_NOCLIP = "Ноуклип (Барьеры)",
        TOG_ANTI_JUMPSCARE = "-скримеры и тьма",
        TOG_ANTI_ORB = "🛡️ Анти-Глаз Энфосо (Сейф)",
        TOG_ANTI_ORB_SHAKE = "🛡️ Анти-тряска камеры (Полная)",
        
        -- Settings
        DIV_PANEL = "КОНФИГУРАЦИЯ",
        BTN_LANG = "Язык: Русский [Switch to EN]",
        BTN_UNLOAD = "Выгрузить Hub"
    }
}

local function tr(key)
    if not key then return "" end
    local langData = TRANSLATIONS[currentLang] or TRANSLATIONS.RU
    return langData[key] or key or ""
end

-- === КОНФИГУРАЦИЯ ИНТЕРФЕЙСА ===
local DRAG_TRANSPARENCY = 0.3
local FADE_TIME = 0.2
local isCurrentlyDragging = false
local originalTrans = setmetatable({}, {__mode = "k"})

-- === СОСТОЯНИЯ (STATES) ===
local states = {
    killAura = false,
    killAuraDist = 500,
    autoHeadshot = true,

    autoRefill = false,
    autoReload = true,
    autoReady = false,

    -- Physics Manipulation States
    physicsAura = false,
    physicsTargetMode = "ENEMIES",
    physicsDistMode = "FOCUS_ALL",
    manipulateBrick = true,
    manipulateGloobnut = true,
    manipulateCheermine = true,
    manipulatePresent = true,
    targetMode_Brick = "DEFAULT",
    targetMode_Gloobnut = "DEFAULT",
    targetMode_cheermine = "DEFAULT",
    targetMode_present = "DEFAULT",
    physicsOrbitRadius = 8,
    physicsSpeed = 16,
    physicsRange = 350,
    
    enemyEsp = true,
    sprugEsp = true, 
    disguisedEsp = true,
    bossEsp = true,
    innocentEsp = true,
    unknownEsp = true,
    coreEsp = true,
    itemsEsp = true,
    fullbright = false,
    fovValue = 70,
    watermark = true,

    walkSpeed = 16,
    speedToggle = false,
    jumpPower = 50,
    jumpToggle = false,
    noclip = false,
    autoHeal = false,
    healThreshold = 65,
    antiJumpscare = true,
    antiOrb = true,
    antiShake = true,
    antiOrbShake = true
}

local UI_STORAGE = {}
local TEXT_BINDINGS = {}
local notificationQueue, isNotifying = {}, false
local TabBtns = {}
local currentActiveTabBtn = nil
local ESP_CACHE = {}
local TRACKED_PHYSICS_OBJECTS = {}
local MY_SPAWNED_OBJECTS = setmetatable({}, {__mode = "k"})
local shotCounter = 0
local lastToolUseTime = {}

local function isMyPhysicsObject(inst, targetPart)
    if MY_SPAWNED_OBJECTS[inst] or (targetPart and MY_SPAWNED_OBJECTS[targetPart]) then
        return true
    end

    local myChar = player.Character
    if not myChar then return false end

    local ownerVal = inst:FindFirstChild("Hitter") 
        or inst:FindFirstChild("Owner") 
        or inst:FindFirstChild("Creator") 
        or inst:FindFirstChild("Placer") 
        or inst:FindFirstChild("Player")
        or (targetPart and (targetPart:FindFirstChild("Hitter") or targetPart:FindFirstChild("Owner")))

    if ownerVal then
        if ownerVal:IsA("ObjectValue") then
            if ownerVal.Value == myChar or ownerVal.Value == player then
                MY_SPAWNED_OBJECTS[inst] = true
                return true
            elseif ownerVal.Value ~= nil then
                return false
            end
        elseif ownerVal:IsA("StringValue") then
            if ownerVal.Value == player.Name or ownerVal.Value == tostring(player.UserId) then
                MY_SPAWNED_OBJECTS[inst] = true
                return true
            elseif ownerVal.Value ~= "" then
                return false
            end
        end
    end

    local ownerAttr = inst:GetAttribute("Owner") or inst:GetAttribute("Creator") or inst:GetAttribute("Player") or inst:GetAttribute("UserId")
    if ownerAttr ~= nil then
        if tostring(ownerAttr) == player.Name or tostring(ownerAttr) == tostring(player.UserId) then
            MY_SPAWNED_OBJECTS[inst] = true
            return true
        else
            return false
        end
    end

    if targetPart and type(isnetworkowner) == "function" then
        local success, isOwner = pcall(isnetworkowner, targetPart)
        if success and isOwner ~= nil then
            return isOwner
        end
    end

    return true
end

-- === РЕМОУТЫ ===
local EventsFolder = ReplicatedStorage:WaitForChild("Events", 15)
local RemoteEvents = EventsFolder and EventsFolder:WaitForChild("RemoteEvents", 10)
local RemoteFunction = EventsFolder and EventsFolder:WaitForChild("RemoteFunction", 10)

local Remotes = {
    GunHit = RemoteEvents and RemoteEvents:FindFirstChild("GunHit"),
    GunFired = RemoteEvents and RemoteEvents:FindFirstChild("GunFired"),
    RefillFunc = RemoteFunction and RemoteFunction:FindFirstChild("Refill"),
    ReadyFunc = RemoteFunction and RemoteFunction:FindFirstChild("PlayerReady")
}

local KNOWN_BOSS_NAMES = {
    ["Bear5"] = true, ["Slenderman"] = true, ["Gergro"] = true,
    ["Borgack"] = true, ["Risio"] = true, ["Risio Shadow"] = true,
    ["Enphoso"] = true, ["Raigphoso"] = true, ["Mickibidi"] = true,
    ["Skibludi"] = true, ["Femmbidi"] = true, ["Dumber"] = true,
    ["Maltigi"] = true, ["Paul"] = true
}

-- === УНИВЕРСАЛЬНЫЙ ДЕТЕКТОР ОГНЕСТРЕЛА ===
local function isGun(tool)
    if not tool or not tool:IsA("Tool") then return false end
    if tool:GetAttribute("Ammo") ~= nil then return true end
    if tool:FindFirstChild("FakeHandle") then return true end
    if CollectionService:HasTag(tool, "Gun") then return true end
    if tool:FindFirstChild("ToolUseAbility") and not tool:FindFirstChild("DamagePart") then return true end
    if tool:FindFirstChild("GunClient") or tool:FindFirstChild("ClientGun") then return true end
    return false
end

-- ====================================================================
-- АНАЛИЗАТОР ЦЕЛЕЙ
-- ====================================================================
local ENEMY_TAGS = { "Enphoso", "Enphosian", "Enemy", "Enemies" }
local ENEMY_ATTRS_TRUE = { "IsEnphosian", "IsEnphoso", "IsEnemy" }
local ENEMY_CHILDREN = { "EnphosoFace" }
local ENEMY_NAME_PREFIXES = {}

local DISGUISE_TAGS = { "Fake", "Disguised", "Disguise" }
local DISGUISE_ATTRS_TRUE = { "IsDisguised", "Disguised", "IsFake" }
local WEAK_DISGUISE_ATTRS = { "Points", "StupidMultiplier", "OriginalColor" }
local SUSPICIOUS_TAGS = { "Joke", "NPC", "Character" }

local INNOCENT_TAGS = { "Innocent", "Civilian", "Real" }
local INNOCENT_ATTRS_TRUE = { "IsInnocent", "Innocent", "IsReal" }

local function matchTag(model, list, substring)
    for _, tag in ipairs(CollectionService:GetTags(model)) do
        for _, want in ipairs(list) do
            if substring then
                if tag:lower():find(want:lower(), 1, true) then return tag end
            elseif tag == want then
                return tag
            end
        end
    end
    return nil
end

local function matchAttrTrue(model, list)
    for _, name in ipairs(list) do
        if model:GetAttribute(name) == true then return name end
    end
    return nil
end

local function getTargetClassification(model)
    if not model or not model:IsA("Model") or model == player.Character then return "IGNORE" end
    if model.Name == "Statue" then return "CORE" end
    if model.Name == "Fizzly" or Players:GetPlayerFromCharacter(model) then return "IGNORE" end

    -- 1. ИСКЛЮЧЕНИЯ: Спруг и Шар Энфосо полностью игнорируются скриптом
    local mNameLower = model.Name:lower()
    if mNameLower == "sprug" or mNameLower:find("sprug") then
        return "SPRUG"
    end
    if (mNameLower:find("eye") and mNameLower:find("phoso")) or mNameLower == "enphoso" or model:FindFirstChild("EnphosoGotYou") or model:FindFirstChild("ChaseScript") then
        if not mNameLower:find("enphosian") then
            return "IGNORE"
        end
    end

    -- 2. БОССЫ (ЗОЛОТЫЕ)
    local bossVal = ReplicatedStorage:FindFirstChild("Boss")
    if (bossVal and bossVal.Value == model) or CollectionService:HasTag(model, "Boss") or KNOWN_BOSS_NAMES[model.Name] or model:FindFirstChild("BossHealth") then
        return "BOSS"
    end

    -- 3. РАСКРЫТЫЕ ВРАГИ (КРАСНЫЕ) - Только реальные Enphosian с тёмным цветом или лицом
    if model.Name == "Enphosian" or model.Name:lower():find("enphosian") 
        or matchAttrTrue(model, ENEMY_ATTRS_TRUE) 
        or matchTag(model, {"Enphoso", "Enphosian"}) then
        return "ENEMY"
    end
    for _, childName in ipairs(ENEMY_CHILDREN) do
        if model:FindFirstChild(childName, true) then return "ENEMY" end
    end
    local hrp = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Head")
    if hrp and (hrp:FindFirstChild("EnphosoFace") or hrp:FindFirstChild("Raig Effects")) then
        return "ENEMY"
    end

    -- 4. ЗАМАСКИРОВАННЫЕ ПЛОХИЕ ЭНФОСИАНЫ (ФИОЛЕТОВЫЕ - ФЕЙКИ)
    if model:GetAttribute("Points") ~= nil 
        or model:GetAttribute("StupidMultiplier") ~= nil 
        or model:GetAttribute("HealthCap") ~= nil 
        or matchTag(model, DISGUISE_TAGS, true) 
        or matchAttrTrue(model, DISGUISE_ATTRS_TRUE) then
        return "DISGUISED"
    end

    -- 5. НАСТОЯЩИЕ МИРНЫЕ ЖИТЕЛИ (ЗЕЛЁНЫЕ)
    local hum = model:FindFirstChildOfClass("Humanoid")
    if hum and (model.Parent and model.Parent.Name == "NPCs") then
        return "INNOCENT"
    end

    return "UNKNOWN"
end

local function getTargetHitPart(npc)
    if not npc then return nil end
    local head = npc:FindFirstChild("Head")
    if states.autoHeadshot and head then
        return head
    end
    return head 
        or npc:FindFirstChild("HumanoidRootPart") 
        or npc:FindFirstChild("Root") 
        or npc:FindFirstChild("Torso") 
        or npc:FindFirstChild("UpperTorso") 
        or npc.PrimaryPart 
        or npc:FindFirstChildWhichIsA("BasePart")
end

local function getAllTargets()
    local targets = {}
    local added = {}

    local npcsFolder = Workspace:FindFirstChild("NPCs")
    if npcsFolder then
        for _, n in ipairs(npcsFolder:GetChildren()) do
            if n:IsA("Model") and not added[n] then
                added[n] = true
                table.insert(targets, n)
            end
        end
    end

    local bossVal = ReplicatedStorage:FindFirstChild("Boss")
    if bossVal and bossVal.Value and bossVal.Value:IsA("Model") and not added[bossVal.Value] then
        added[bossVal.Value] = true
        table.insert(targets, bossVal.Value)
    end

    for _, obj in ipairs(Workspace:GetChildren()) do
        if obj:IsA("Model") and not added[obj] and obj ~= player.Character then
            local classification = getTargetClassification(obj)
            if classification ~= "IGNORE" then
                added[obj] = true
                table.insert(targets, obj)
            end
        end
    end

    return targets
end

-- ====================================================================
-- СИСТЕМА ОБНАРУЖЕНИЯ ФИЗИЧЕСКИХ ОБЪЕКТОВ
-- ====================================================================
local function checkMatchPhysicsName(name)
    if type(name) ~= "string" then return nil end
    local lower = name:lower()
    if lower == "brick" or lower:find("brick", 1, true) then return "Brick" end
    if lower == "gloobnut" or lower:find("gloobnut", 1, true) or lower:find("glognut", 1, true) then return "Gloobnut" end
    if lower == "cheermine" or lower:find("cheermine", 1, true) then return "cheermine" end
    if lower == "present" or lower:find("present", 1, true) then return "present" end
    return nil
end

local function registerPhysicsObject(inst)
    if not inst then return end
    local objType = checkMatchPhysicsName(inst.Name)
    if objType then
        TRACKED_PHYSICS_OBJECTS[inst] = objType

        local myChar = player.Character
        local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
        if myHrp then
            local pPos = nil
            if inst:IsA("BasePart") then
                pPos = inst.Position
            elseif inst:IsA("Model") then
                local pp = inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart")
                pPos = pp and pp.Position
            end
            if pPos and (pPos - myHrp.Position).Magnitude <= 14 then
                MY_SPAWNED_OBJECTS[inst] = true
            end
        end
    end
end

local function isHeldOrCharacterPart(part)
    if not part then return true end
    local cur = part.Parent
    while cur and cur ~= Workspace do
        if cur:IsA("Tool") then
            return true
        end
        if cur:IsA("Model") then
            if cur:FindFirstChildOfClass("Humanoid") or Players:GetPlayerFromCharacter(cur) then
                return true
            end
        end
        cur = cur.Parent
    end
    return false
end

-- === GUI HELPERS ===
local function create(className, properties, children)
    local obj = Instance.new(className)
    for k, v in pairs(properties or {}) do obj[k] = v end
    if children then for _, child in ipairs(children) do child.Parent = obj end end
    return obj
end

local function getGuiParent()
    if gethui then
        local success, hui = pcall(gethui)
        if success and hui then return hui end
    end

    local successCore, coreGui = pcall(function() return game:GetService("CoreGui") end)
    if successCore and coreGui then
        local canParent = pcall(function()
            local test = Instance.new("Folder")
            test.Parent = coreGui
            test:Destroy()
        end)
        if canParent then return coreGui end
    end

    local lp = Players.LocalPlayer or Players.PlayerAdded:Wait()
    return lp:WaitForChild("PlayerGui", 10) or lp:FindFirstChildOfClass("PlayerGui")
end

local function bindText(element, key, prefix, suffix)
    table.insert(TEXT_BINDINGS, {
        element = element,
        key = key,
        prefix = prefix or "",
        suffix = suffix or ""
    })
    element.Text = (prefix or "") .. tr(key) .. (suffix or "")
end

local function updateAllTranslations()
    for _, item in ipairs(TEXT_BINDINGS) do
        if item.element and item.element.Parent then
            if item.customUpdate then
                item.customUpdate()
            else
                local prefix = item.prefix or ""
                local suffix = item.suffix or ""
                local text = tr(item.key)
                item.element.Text = prefix .. text .. suffix
            end
        end
    end
end

local function getTransparencyProps(obj)
    local props = {}
    if obj:IsA("GuiObject") then table.insert(props, "BackgroundTransparency") end
    if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
        table.insert(props, "TextTransparency")
        table.insert(props, "TextStrokeTransparency")
    end
    if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then table.insert(props, "ImageTransparency") end
    if obj:IsA("ScrollingFrame") then table.insert(props, "ScrollBarImageTransparency") end
    if obj:IsA("UIStroke") then table.insert(props, "Transparency") end
    return props
end

local function setSmartFade(root, isFading)
    local tweenInfo = TweenInfo.new(FADE_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local targets = root:GetDescendants()
    table.insert(targets, 1, root)
    
    for _, obj in ipairs(targets) do
        local props = getTransparencyProps(obj)
        if #props > 0 then
            if isFading then
                if not originalTrans[obj] then
                    originalTrans[obj] = {}
                    for _, prop in ipairs(props) do
                        pcall(function() originalTrans[obj][prop] = obj[prop] end)
                    end
                end
                for _, prop in ipairs(props) do
                    local baseVal = originalTrans[obj][prop] or 0
                    local targetVal = baseVal + (1 - baseVal) * DRAG_TRANSPARENCY
                    pcall(function() TweenService:Create(obj, tweenInfo, {[prop] = targetVal}):Play() end)
                end
            else
                if originalTrans[obj] then
                    for _, prop in ipairs(props) do
                        local baseVal = originalTrans[obj][prop]
                        if baseVal then
                            pcall(function() TweenService:Create(obj, tweenInfo, {[prop] = baseVal}):Play() end)
                        end
                    end
                end
            end
        end
    end
    
    if not isFading then
        task.delay(FADE_TIME, function()
            if not isCurrentlyDragging then table.clear(originalTrans) end
        end)
    end
end

-- === УМНЫЙ DRAGGABLE С ОГРАНИЧЕНИЕМ ПО ЭКРАНУ ===
local function makeDraggable(gui, target)
    target = target or gui
    local dragging, dragInput, dragStart, startPos
    
    gui.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            isCurrentlyDragging = true
            dragStart = input.Position
            startPos = target.Position
            setSmartFade(target, true)
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            if dragging then
                dragging = false
                isCurrentlyDragging = false
                setSmartFade(target, false)
            end
        end
    end)
    
    gui.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then 
            dragInput = input 
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            local delta = input.Position - dragStart
            local vp = Camera.ViewportSize
            
            local targetAbsW = target.AbsoluteSize.X > 0 and target.AbsoluteSize.X or 480
            local targetAbsH = target.AbsoluteSize.Y > 0 and target.AbsoluteSize.Y or 350
            
            local newAbsoluteX = (startPos.X.Scale * vp.X + startPos.X.Offset) + delta.X
            local newAbsoluteY = (startPos.Y.Scale * vp.Y + startPos.Y.Offset) + delta.Y
            
            local TOP_SAFE_MARGIN = 32
            local minClampedY = TOP_SAFE_MARGIN
            local maxClampedY = math.max(TOP_SAFE_MARGIN, vp.Y - 50)
            local minClampedX = -(targetAbsW - 60)
            local maxClampedX = vp.X - 60
            
            local clampedX = math.clamp(newAbsoluteX, minClampedX, maxClampedX)
            local clampedY = math.clamp(newAbsoluteY, minClampedY, maxClampedY)
            
            target.Position = UDim2.new(0, clampedX, 0, clampedY)
        end
    end)
end

local function showNotification(message)
    table.insert(notificationQueue, message)
    if isNotifying then return end
    isNotifying = true
    task.spawn(function()
        while #notificationQueue > 0 do
            local msg = table.remove(notificationQueue, 1)
            local notifyGui = create("ScreenGui", {Parent = getGuiParent(), Name = "Notify_"..tick()})
            local frame = create("Frame", {
                Size = UDim2.new(0, 330, 0, 52), Position = UDim2.new(0.5, -165, 0.1, -100),
                BackgroundColor3 = Color3.fromRGB(25, 25, 30), Parent = notifyGui
            }, {
                create("UICorner", {CornerRadius = UDim.new(0, 8)}), 
                create("UIStroke", {Color = Color3.fromRGB(0, 180, 255), Thickness = 1}), 
                create("TextLabel", {Size = UDim2.new(1,-10,1,0), Position = UDim2.new(0,5,0,0), BackgroundTransparency = 1, Text = msg, TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 13, TextWrapped = true})
            })
            TweenService:Create(frame, TweenInfo.new(0.45, Enum.EasingStyle.Back), {Position = UDim2.new(0.5, -165, 0.1, 20)}):Play()
            task.wait(2.5)
            local out = TweenService:Create(frame, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Position = UDim2.new(0.5, -165, 0.1, -100)})
            out:Play(); out.Completed:Wait(); notifyGui:Destroy()
        end
        isNotifying = false
    end)
end

local function updateToggleVisuals(key, isOn)
    if not UI_STORAGE[key] then return end
    for _, ui in ipairs(UI_STORAGE[key]) do
        if ui.type == "button" then
            TweenService:Create(ui.instance, TweenInfo.new(0.2), {BackgroundColor3 = isOn and Color3.fromRGB(0, 150, 255) or Color3.fromRGB(40, 40, 45)}):Play()
            TweenService:Create(ui.label, TweenInfo.new(0.2), {TextColor3 = isOn and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(180, 180, 180)}):Play()
        end
    end
end

local function setToggleState(key, isOn)
    states[key] = isOn
    updateToggleVisuals(key, isOn)
end

-- === ДИНАМИЧЕСКИЙ ESP ===
local function removeESP(instance)
    if ESP_CACHE[instance] then
        for _, item in ipairs(ESP_CACHE[instance]) do
            if item and item.Parent then item:Destroy() end
        end
        ESP_CACHE[instance] = nil
    end
end

local function applyESP(instance, name, color, isDisguised)
    if ESP_CACHE[instance] and ESP_CACHE[instance].currentName == name then return end
    removeESP(instance)

    local highlight = Instance.new("Highlight")
    highlight.Name = "ESP_Highlight"
    highlight.FillColor = color
    highlight.OutlineColor = isDisguised and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(20, 20, 20)
    highlight.FillTransparency = isDisguised and 0.35 or 0.5
    highlight.OutlineTransparency = 0.05
    highlight.Adornee = instance
    highlight.Parent = instance

    local targetPart = getTargetHitPart(instance) or instance
    
    local bill = Instance.new("BillboardGui")
    bill.Name = "ESP_Bill"
    bill.Size = UDim2.new(0, 200, 0, 32)
    bill.AlwaysOnTop = true
    bill.Adornee = targetPart
    bill.StudsOffset = Vector3.new(0, 2.8, 0)
    
    local txt = Instance.new("TextLabel", bill)
    txt.Size = UDim2.new(1, 0, 1, 0)
    txt.BackgroundTransparency = 1
    txt.Text = name
    txt.TextColor3 = color
    txt.Font = Enum.Font.GothamBlack
    txt.TextSize = isDisguised and 13 or 11
    txt.TextStrokeTransparency = 0
    txt.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    bill.Parent = instance

    ESP_CACHE[instance] = {highlight, bill, currentName = name}
end

local function clearAllESP()
    for inst, items in pairs(ESP_CACHE) do
        for _, obj in ipairs(items) do
            if obj and obj.Parent then obj:Destroy() end
        end
    end
    table.clear(ESP_CACHE)
end

-- ====================================================================
-- ДИАГНОСТИКА КЛАССИФИКАТОРА
-- ====================================================================
local lastClassReport = ""
local classReportShown = false
task.spawn(function()
    while true do
        task.wait(30)
        local counts, unknownDump = {}, {}
        for _, m in ipairs(getAllTargets()) do
            local c = getTargetClassification(m)
            counts[c] = (counts[c] or 0) + 1
            if c == "UNKNOWN" and #unknownDump < 5 then
                local attrs = {}
                for _, a in ipairs(m:GetAttributes()) do
                    table.insert(attrs, a .. "=" .. tostring(m:GetAttribute(a)))
                end
                local flags = {}
                for _, a in ipairs(WEAK_DISGUISE_ATTRS) do
                    if m:GetAttribute(a) ~= nil then table.insert(flags, "weak:" .. a) end
                end
                for _, t in ipairs(SUSPICIOUS_TAGS) do
                    if CollectionService:HasTag(m, t) then table.insert(flags, "susp:" .. t) end
                end
                table.insert(unknownDump, string.format("%s | tags=[%s] | attrs={%s}%s",
                    m.Name, table.concat(CollectionService:GetTags(m), ","), table.concat(attrs, ","),
                    #flags > 0 and (" | " .. table.concat(flags, ",")) or ""))
            end
        end

        local report = string.format("BOSS=%d ENEMY=%d DISGUISED=%d INNOCENT=%d UNKNOWN=%d",
            counts.BOSS or 0, counts.ENEMY or 0, counts.DISGUISED or 0, counts.INNOCENT or 0, counts.UNKNOWN or 0)
        if report ~= lastClassReport then
            lastClassReport = report
            print("[ENFOSI CLASSIFY] " .. report)
            for _, line in ipairs(unknownDump) do print("[ENFOSI CLASSIFY] UNKNOWN: " .. line) end
            if not classReportShown and (counts.UNKNOWN or 0) > 0 then
                classReportShown = true
                showNotification("NPC: врагов " .. (counts.ENEMY or 0) .. ", фейков " .. (counts.DISGUISED or 0)
                    .. ", мирных " .. (counts.INNOCENT or 0) .. ", непонятных " .. (counts.UNKNOWN or 0) .. " (F9 → консоль)")
            end
        end
    end
end)

-- === ОСНОВНОЙ ИНТЕРФЕЙС ===
local function LoadMainScript()
    local Runtime = { running = true, connections = {} }

    -- ====================================================================
    -- [АНТИ-ТЕЛЕПОРТ, АНТИ-ЛОГГЕР (Funny) И ЗАЩИТА СЕЙФА ОТ ШАРА]
    -- ====================================================================
    if hookfunction then
        pcall(function()
            hookfunction(TeleportService.Teleport, function(...) return end)
            hookfunction(TeleportService.TeleportToPlaceInstance, function(...) return end)
        end)
    end

    if hookmetamethod then
        local rawNamecall
        rawNamecall = hookmetamethod(game, "__namecall", function(self, ...)
            local method = getnamecallmethod()
            if (method == "FireServer" or method == "InvokeServer") and not checkcaller() then
                local rName = self.Name
                -- Блокируем скрытый античит-репортер из EventScripts (строка 233)
                if rName == "Funny" then
                    return nil
                end
                if states.antiOrb and (rName == "EnphosoGotYou" or rName == "Caught" or rName == "TrustExplosion" or rName == "YouIdiot") then
                    return nil
                end
            end
            return rawNamecall(self, ...)
        end)
    end

    -- ====================================================================
    -- [ПАТЧ ДЛЯ СМАРТФОНОВ] ContextActionUtility ДЛЯ МУЛЬТИ-СПОСОБНОСТЕЙ
    -- ====================================================================
    local multiActionRegistry = {}

    local successCAU, CAU = pcall(function()
        return require(ReplicatedStorage:WaitForChild("ReplicatedModules"):WaitForChild("ContextActionUtility"))
    end)

    if successCAU and type(CAU) == "table" and CAU.BindAction then
        local rawBindAction = CAU.BindAction
        local rawUnbindAction = CAU.UnbindAction

        CAU.BindAction = function(self, actionName, callback, createTouch, ...)
            if states.multiEquip and type(actionName) == "string" and (actionName:find("Ability") or actionName == "Attack" or actionName == "Reload") then
                if not multiActionRegistry[actionName] then
                    multiActionRegistry[actionName] = {}
                end

                if type(callback) == "function" then
                    multiActionRegistry[actionName][callback] = true
                end

                local masterDispatcher = function(actName, inputState, inputObj)
                    if states.multiEquip then
                        local bucket = multiActionRegistry[actionName]
                        if bucket then
                            for cb in pairs(bucket) do
                                task.spawn(pcall, cb, actName, inputState, inputObj)
                            end
                        end
                    else
                        if type(callback) == "function" then
                            callback(actName, inputState, inputObj)
                        end
                    end
                end

                return rawBindAction(self, actionName, masterDispatcher, createTouch, ...)
            end
            return rawBindAction(self, actionName, callback, createTouch, ...)
        end

        CAU.UnbindAction = function(self, actionName)
            if states.multiEquip and type(actionName) == "string" and (actionName:find("Ability") or actionName == "Attack" or actionName == "Reload") then
                local char = player.Character
                if char and char:FindFirstChildOfClass("Tool") then
                    return
                end
            end
            if multiActionRegistry[actionName] then
                multiActionRegistry[actionName] = nil
            end
            return rawUnbindAction(self, actionName)
        end
    end

    -- ====================================================================
    -- [АНТИ-ТРЯСКА КАМЕРЫ И ГЛАЗА ЭНФОСО]: ПОЛНАЯ БЛОКИРОВКА ПО ДЕКОМПИЛАМ
    -- ====================================================================
    local RecoilSpringMod = nil
    pcall(function()
        RecoilSpringMod = require(ReplicatedStorage:WaitForChild("Client", 5):WaitForChild("RecoilSpring", 5))
    end)

    local function resetRecoilSpring()
        if type(RecoilSpringMod) == "table" then
            pcall(function()
                RecoilSpringMod.Velocity = Vector3.zero
                RecoilSpringMod.Position = Vector3.zero
                RecoilSpringMod.Target = Vector3.zero
            end)
        end
    end

    local function applyAntiShake(enabled)
        if enabled then
            -- Отвязываем все 3 рендер-степа из Client.Camera, CameraShaker и CameraSway
            pcall(RunService.UnbindFromRenderStep, RunService, "CameraRender")
            pcall(RunService.UnbindFromRenderStep, RunService, "CameraShaker")
            pcall(RunService.UnbindFromRenderStep, RunService, "CameraSway")
            pcall(RunService.UnbindFromRenderStep, RunService, "RotateCameraInDirectionPlayerIsGoing")
            resetRecoilSpring()
        end
    end

    -- 1. Перехват VisualEffects (NearbyVFX и DamageNumber), которые толкают RecoilSpring и создают Blur
    pcall(function()
        local VisualEffects = require(ReplicatedStorage.ReplicatedModules:WaitForChild("VisualEffects", 5))
        if type(VisualEffects) == "table" then
            if type(VisualEffects.NearbyVFX) == "function" then
                local rawNearbyVFX = VisualEffects.NearbyVFX
                VisualEffects.NearbyVFX = function(radius, pos, shakeMag, flashColor, blurSize, flashDur, blurDur, flashBright)
                    if states.antiShake or states.antiOrbShake then
                        -- Передаем nil вместо shakeMag (a3) и blurSize (a5), убирая тряску и размытие от взрывов
                        if states.antiJumpscare then
                            return
                        end
                        return rawNearbyVFX(radius, pos, nil, flashColor, nil, flashDur, blurDur, flashBright)
                    end
                    return rawNearbyVFX(radius, pos, shakeMag, flashColor, blurSize, flashDur, blurDur, flashBright)
                end
            end

            if type(VisualEffects.DamageNumber) == "function" then
                local rawDamageNumber = VisualEffects.DamageNumber
                VisualEffects.DamageNumber = function(target, dmg, crit, attacker)
                    if states.antiShake or states.antiOrbShake then
                        -- Передаем nil вместо attacker (a4), чтобы урон не дергал RecoilSpring.Velocity (строка 634)
                        return rawDamageNumber(target, dmg, crit, nil)
                    end
                    return rawDamageNumber(target, dmg, crit, attacker)
                end
            end
        end
    end)

    -- 2. Глушим модуль CameraShaker (Update + все методы добавления тряски)
    pcall(function()
        local CameraShaker = require(ReplicatedStorage.ReplicatedModules:WaitForChild("CameraShaker", 5))
        if type(CameraShaker) == "table" then
            if type(CameraShaker.Update) == "function" then
                local rawUpdate = CameraShaker.Update
                CameraShaker.Update = function(self, ...)
                    if states.antiShake or states.antiOrbShake then
                        if type(self._camShakeInstances) == "table" then
                            table.clear(self._camShakeInstances)
                        end
                        return CFrame.new()
                    end
                    return rawUpdate(self, ...)
                end
            end

            for _, methodName in ipairs({"Shake", "ShakeOnce", "ShakeSustain", "StartShake"}) do
                if type(CameraShaker[methodName]) == "function" then
                    local rawMethod = CameraShaker[methodName]
                    CameraShaker[methodName] = function(self, ...)
                        if states.antiShake or states.antiOrbShake then
                            return nil
                        end
                        return rawMethod(self, ...)
                    end
                end
            end
        end
    end)

    -- 3. Глушим сетевые события тряски камеры и ExplosionBlur
    pcall(function()
        local remotesFolder = ReplicatedStorage:FindFirstChild("Events") and ReplicatedStorage.Events:FindFirstChild("Remotes")
        if remotesFolder and type(getconnections) == "function" then
            local camFolder = remotesFolder:FindFirstChild("Camera")
            if camFolder then
                for _, rem in ipairs(camFolder:GetChildren()) do
                    if rem:IsA("RemoteEvent") then
                        for _, conn in ipairs(getconnections(rem.OnClientEvent)) do
                            pcall(function() conn:Disable() end)
                        end
                    end
                end
            end
            local lightingFX = remotesFolder:FindFirstChild("LightingFX")
            if lightingFX and lightingFX:IsA("RemoteEvent") then
                for _, conn in ipairs(getconnections(lightingFX.OnClientEvent)) do
                    pcall(function() conn:Disable() end)
                end
            end
        end
    end)

    -- 4. Точечное отключение EnphosoChase через глобальное окружение (getfenv) и сброс атрибута "Wrong"
    local function disableEnphosoHeartbeat()
        if type(getconnections) == "function" then
            for _, conn in ipairs(getconnections(RunService.Heartbeat)) do
                local fn = conn.Function
                if type(fn) == "function" then
                    -- В EnphosoChase переменные Chasing, SpawnEnphoso, ClearEnphoso лежат в getfenv(fn)
                    if type(getfenv) == "function" then
                        local ok, env = pcall(getfenv, fn)
                        if ok and type(env) == "table" and (rawget(env, "SpawnEnphoso") ~= nil or rawget(env, "ClearEnphoso") ~= nil or rawget(env, "Chasing") ~= nil) then
                            pcall(function()
                                if type(env.ClearEnphoso) == "function" then
                                    env.ClearEnphoso()
                                end
                                env.Chasing = false
                                env.SpawnEnphoso = function() end
                            end)
                            pcall(function() conn:Disable() end)
                            pcall(function() conn:Disconnect() end)
                        end
                    end
                end
            end
        end

        -- Сбрасываем атрибут "Wrong" на папке игрока в ReplicatedStorage.Purchases,
        -- что заставляет EnphosoChase (строка 246) самому вызвать ClearEnphoso()
        local purchases = ReplicatedStorage:FindFirstChild("Purchases")
        local myPurchaseFolder = purchases and purchases:FindFirstChild(player.Name)
        if myPurchaseFolder then
            if (myPurchaseFolder:GetAttribute("Wrong") or 0) > 0 then
                pcall(function() myPurchaseFolder:SetAttribute("Wrong", 0) end)
            end
        end
    end

    -- Следим за атрибутом "Wrong" на папке покупок игрока, чтобы EnphosoChase никогда не запускался
    task.spawn(function()
        local purchases = ReplicatedStorage:WaitForChild("Purchases", 10)
        local myPurchaseFolder = purchases and purchases:WaitForChild(player.Name, 10)
        if myPurchaseFolder then
            table.insert(Runtime.connections, myPurchaseFolder:GetAttributeChangedSignal("Wrong"):Connect(function()
                if (states.antiOrb or states.antiOrbShake) and (myPurchaseFolder:GetAttribute("Wrong") or 0) > 0 then
                    pcall(function() myPurchaseFolder:SetAttribute("Wrong", 0) end)
                    disableEnphosoHeartbeat()
                end
            end))
        end
    end)

    -- 5. Перехват спавна Энфосо в Terrain (сразу очищает PrimaryPart и удаляет модель)
    table.insert(Runtime.connections, Workspace.Terrain.ChildAdded:Connect(function(child)
        if (states.antiOrbShake or states.antiOrb) and child.Name == "Enphoso" then
            pcall(function() child:ClearAllChildren() end)
            task.defer(function()
                pcall(function() child:Destroy() end)
            end)
            disableEnphosoHeartbeat()
        end
    end))
    for _, ch in ipairs(Workspace.Terrain:GetChildren()) do
        if ch.Name == "Enphoso" and (states.antiOrbShake or states.antiOrb) then
            pcall(function() ch:ClearAllChildren() end)
            pcall(function() ch:Destroy() end)
        end
    end

    -- 6. Очистка звуков и эффектов EnphosoChase в PlayerGui
    local pGui = player:WaitForChild("PlayerGui", 5)
    if pGui then
        local function purgeChaseGui(gui)
            if gui and gui.Name == "EnphosoChase" then
                disableEnphosoHeartbeat()
                for _, s in ipairs(gui:GetDescendants()) do
                    if s:IsA("LocalScript") then s.Disabled = true end
                    if s:IsA("Sound") then s.Volume = 0; s:Stop() end
                end
                pcall(function() gui:Destroy() end)
            end
        end

        table.insert(Runtime.connections, pGui.ChildAdded:Connect(function(child)
            if states.antiOrbShake or states.antiOrb or states.antiJumpscare then
                purgeChaseGui(child)
            end
        end))
        purgeChaseGui(pGui:FindFirstChild("EnphosoChase"))
    end

    disableEnphosoHeartbeat()

    if states.antiShake or states.antiOrbShake then
        applyAntiShake(true)
    end

    local ScreenGui = create("ScreenGui", {
        Name = "hubhubhub_enfosi", 
        Parent = getGuiParent(), 
        ResetOnSpawn = false, 
        IgnoreGuiInset = true
    })

    for _, desc in ipairs(Workspace:GetDescendants()) do
        pcall(registerPhysicsObject, desc)
    end
    table.insert(Runtime.connections, Workspace.DescendantAdded:Connect(function(desc)
        if desc:IsA("BasePart") or desc:IsA("Model") then
            pcall(registerPhysicsObject, desc)
        end
    end))
    table.insert(Runtime.connections, Workspace.DescendantRemoving:Connect(function(desc)
        TRACKED_PHYSICS_OBJECTS[desc] = nil
    end))

    -- ВАТЕРМАРКА
    local wmFrame = create("Frame", {
        Size = UDim2.new(0, 280, 0, 30), Position = UDim2.new(0.5, -140, 0, 8), 
        BackgroundColor3 = Color3.fromRGB(15, 15, 20), BackgroundTransparency = 0.2, 
        Visible = states.watermark, Parent = ScreenGui
    }, {
        create("UICorner", {CornerRadius = UDim.new(0, 8)}), 
        create("UIStroke", {Color = Color3.fromRGB(0, 180, 255), Thickness = 1})
    })
    local wmLabel = create("TextLabel", {
        Name = "Txt", Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1, 
        TextColor3 = Color3.fromRGB(240, 240, 240), Font = Enum.Font.GothamBold, TextSize = 12, 
        Text = "hubhubhub | ... FPS | ... ms", Parent = wmFrame
    })
    makeDraggable(wmFrame)

    local frameCount, lastFpsTick = 0, tick()
    local curFps = 60
    table.insert(Runtime.connections, RunService.RenderStepped:Connect(function()
        frameCount = frameCount + 1
        local now = tick()
        if now - lastFpsTick >= 0.5 then
            curFps = math.floor(frameCount / (now - lastFpsTick))
            frameCount = 0
            lastFpsTick = now
            
            local ping = 0
            pcall(function() ping = math.floor(player:GetNetworkPing() * 1000) end)
            if ping == 0 then
                pcall(function() ping = math.floor(StatsService.PerformanceStats.Ping:GetValue()) end)
            end
            
            wmLabel.Text = string.format("hubhubhub | %d FPS | %d ms", curFps, ping)
        end
    end))

    local vp = Camera.ViewportSize
    local attempts = 0
    while (vp.X <= 20 or vp.Y <= 20) and attempts < 25 do
        task.wait(0.1)
        vp = Camera.ViewportSize
        attempts = attempts + 1
    end

    if vp.X <= 100 or vp.Y <= 100 then
        vp = Vector2.new(800, 600)
    end

    local initialWidth = math.clamp(vp.X * 0.75, 340, 540)
    local initialHeight = math.clamp(vp.Y * 0.78, 260, 400)
    
    local minY = 35
    local maxY = math.max(minY, vp.Y - initialHeight - 10)
    local targetY = (vp.Y - initialHeight) / 2
    local initialY = math.clamp(targetY, minY, maxY)

    local MainFrame = create("Frame", {
        Name = "MainFrame", 
        Size = UDim2.new(0, initialWidth, 0, initialHeight), 
        Position = UDim2.new(0.5, -initialWidth / 2, 0, initialY), 
        BackgroundColor3 = Color3.fromRGB(18, 18, 22),
        Parent = ScreenGui, 
        ClipsDescendants = true,
        Active = true
    }, {
        create("UICorner", {CornerRadius = UDim.new(0, 16)}), 
        create("UIStroke", {Color = Color3.fromRGB(0, 140, 230), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}),
        create("UISizeConstraint", {
            MinSize = Vector2.new(300, 240),
            MaxSize = Vector2.new(800, 600)
        })
    })

    local TopBar = create("Frame", {Name = "TopBar", Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Parent = MainFrame})
    
    local titleLabel = create("TextLabel", {
        Size = UDim2.new(0, 300, 1, 0), Position = UDim2.new(0, 15, 0, 0), 
        BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(240, 240, 240), 
        Font = Enum.Font.GothamBlack, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, 
        Parent = TopBar
    })
    bindText(titleLabel, "TITLE")

    local langSwitchBtn = create("TextButton", {
        Size = UDim2.new(0, 36, 0, 26), Position = UDim2.new(1, -112, 0, 7),
        BackgroundColor3 = Color3.fromRGB(45, 45, 55), Text = currentLang,
        TextColor3 = Color3.fromRGB(0, 180, 255), Font = Enum.Font.GothamBold, TextSize = 11,
        Parent = TopBar
    }, {create("UICorner", {CornerRadius = UDim.new(0, 6)})})

    local minBtn = create("TextButton", {
        Size = UDim2.new(0, 26, 0, 26), Position = UDim2.new(1, -70, 0, 7), 
        BackgroundColor3 = Color3.fromRGB(60, 60, 60), Text = "-", TextColor3 = Color3.new(1,1,1), 
        Name = "MinBtn", Parent = TopBar
    }, {create("UICorner", {CornerRadius = UDim.new(0, 6)})})

    local closeBtn = create("TextButton", {
        Size = UDim2.new(0, 26, 0, 26), Position = UDim2.new(1, -36, 0, 7), 
        BackgroundColor3 = Color3.fromRGB(60, 60, 60), Text = "X", TextColor3 = Color3.new(1,1,1), 
        Name = "CloseBtn", Parent = TopBar
    }, {create("UICorner", {CornerRadius = UDim.new(0, 6)})})

    local Sidebar = create("Frame", {
        Name = "Sidebar", Size = UDim2.new(0, 128, 1, -40), Position = UDim2.new(0, 0, 0, 40), 
        BackgroundColor3 = Color3.fromRGB(25, 25, 30), BorderSizePixel = 0, Parent = MainFrame, ZIndex = 5
    }, {
        create("UICorner", {CornerRadius = UDim.new(0, 16)}), 
        create("Frame", {Name = "TopPatch", Size = UDim2.new(1, 0, 0, 20), BackgroundColor3 = Color3.fromRGB(25, 25, 30), BorderSizePixel = 0}), 
        create("Frame", {Name = "RightPatch", Size = UDim2.new(0, 20, 1, 0), Position = UDim2.new(1, -20, 0, 0), BackgroundColor3 = Color3.fromRGB(25, 25, 30), BorderSizePixel = 0})
    })

    local SidebarContent = create("ScrollingFrame", {
        Name = "ButtonContainer", Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, 
        ScrollBarThickness = 2, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(0, 0, 0, 0),
        Parent = Sidebar, ZIndex = 6
    }, {
        create("UIPadding", {PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 8)}), 
        create("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4), HorizontalAlignment = Enum.HorizontalAlignment.Center})
    })

    local Content = create("Frame", {Name="Content", Size = UDim2.new(1, -128, 1, -40), Position = UDim2.new(0, 128, 0, 40), BackgroundTransparency = 1, Parent = MainFrame, ZIndex = 5})

    makeDraggable(TopBar, MainFrame)
    makeDraggable(Sidebar, MainFrame)

    local MiniButton = create("TextButton", {
        Size = UDim2.new(0, 46, 0, 46), Position = UDim2.new(0, 15, 0.4, 0),
        BackgroundColor3 = Color3.fromRGB(20, 20, 25), Text = "", Visible = false, Parent = ScreenGui
    }, {
        create("UICorner", {CornerRadius = UDim.new(0, 12)}),
        create("UIStroke", {Color = Color3.fromRGB(0, 180, 255), Thickness = 2}),
        create("ImageLabel", {
            Size = UDim2.new(1, -10, 1, -10), Position = UDim2.new(0, 5, 0, 5),
            BackgroundTransparency = 1, Image = "rbxassetid://7059346373", ScaleType = Enum.ScaleType.Fit
        })
    })
    makeDraggable(MiniButton)

    local Pages = {}
    local function createPage(pageName, tabKey)
        local page = create("ScrollingFrame", {
            Name = pageName, Size = UDim2.new(1, -16, 1, -16), Position = UDim2.new(0, 8, 0, 8),
            BackgroundTransparency = 1, ScrollBarThickness = 3, Visible = false, Parent = Content, ZIndex = 6,
            AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(0, 0, 0, 0)
        }, {
            create("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Center}),
            create("UIPadding", {PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 15)})
        })

        Pages[pageName] = page
        local btn = create("TextButton", {
            Size = UDim2.new(0.92, 0, 0, 30), BackgroundTransparency = 1, 
            TextColor3 = Color3.fromRGB(100, 100, 110), 
            Font = Enum.Font.GothamBold, TextSize = 11, Parent = SidebarContent, ZIndex = 7
        })
        bindText(btn, tabKey)
        table.insert(TabBtns, {instance = btn, name = pageName})

        btn.MouseButton1Click:Connect(function()
            currentActiveTabBtn = btn
            for _, p in pairs(Pages) do p.Visible = false end
            for _, b in pairs(TabBtns) do 
                if b.instance ~= btn then
                    TweenService:Create(b.instance, TweenInfo.new(0.2), {TextColor3 = Color3.fromRGB(100, 100, 110)}):Play() 
                end
            end
            page.Visible = true
            TweenService:Create(btn, TweenInfo.new(0.2), {TextColor3 = Color3.fromRGB(255, 255, 255)}):Play()
        end)
        return page
    end

    local function createDivider(parent, textKey)
        local div = create("TextLabel", {
            Size = UDim2.new(0.98, 0, 0, 15), BackgroundTransparency = 1,
            TextColor3 = Color3.fromRGB(120, 125, 138),
            Font = Enum.Font.GothamMedium, TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Center, Parent = parent, ZIndex = 7
        })
        bindText(div, textKey, "— ", " —")
        return div
    end

    local function createRow(parent)
        return create("Frame", {
            Size = UDim2.new(0.98, 0, 0, 34), BackgroundTransparency = 1, Parent = parent, ZIndex = 7
        }, {
            create("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0.04, 0), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center})
        })
    end

    local function createToggleButton(parent, titleKey, stateKey, callback)
        local isInsideRow = parent:IsA("Frame") and parent.Name ~= "Content"
        local bSize = isInsideRow and UDim2.new(0.48, 0, 1, 0) or UDim2.new(0.98, 0, 0, 34)

        local btn = create("TextButton", {
            Size = bSize, Text = "", 
            BackgroundColor3 = states[stateKey] and Color3.fromRGB(0, 150, 255) or Color3.fromRGB(40, 40, 45), 
            AutoButtonColor = false, Parent = parent, ZIndex = 7
        }, {
            create("UICorner", {CornerRadius = UDim.new(0, 8)}), 
            create("UIStroke", {Color = Color3.fromRGB(70, 70, 80)})
        })
        local lbl = create("TextLabel", {
            Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, 
            TextColor3 = states[stateKey] and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(180, 180, 180), 
            Font = Enum.Font.GothamBold, TextSize = 11, ZIndex = 8, Parent = btn
        })
        bindText(lbl, titleKey)
        
        UI_STORAGE[stateKey] = UI_STORAGE[stateKey] or {}
        table.insert(UI_STORAGE[stateKey], {type="button", instance=btn, label=lbl})

        btn.MouseButton1Click:Connect(function() 
            setToggleState(stateKey, not states[stateKey])
            if callback then callback(states[stateKey]) end 
        end)
        return btn
    end

    local function createSlider(parent, titleKey, min, max, default, stateKey, suffixText, callback)
        states[stateKey] = default
        suffixText = suffixText or ""
        local cont = create("Frame", {Size = UDim2.new(0.98, 0, 0, 40), BackgroundColor3 = Color3.fromRGB(40, 40, 45), Parent = parent, ZIndex = 7}, {
            create("UICorner", {CornerRadius = UDim.new(0, 8)}), 
            create("UIStroke", {Color = Color3.fromRGB(70, 70, 80)})
        })
        local lbl = create("TextLabel", {Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(200, 200, 200), Font = Enum.Font.GothamBold, TextSize = 11, Parent = cont, ZIndex = 8})
        
        local function updateLabelText()
            lbl.Text = tr(titleKey) .. ": " .. states[stateKey] .. suffixText
        end
        table.insert(TEXT_BINDINGS, {element = lbl, key = titleKey, customUpdate = updateLabelText})
        updateLabelText()

        local slide = create("TextButton", {Size = UDim2.new(0.9, 0, 0, 6), Position = UDim2.new(0.05, 0, 0.68, 0), BackgroundColor3 = Color3.fromRGB(20, 20, 20), AutoButtonColor = false, Text = "", Parent = cont, ZIndex = 8}, {
            create("UICorner", {CornerRadius = UDim.new(1, 0)})
        })
        local fill = create("Frame", {Size = UDim2.new((default-min)/(max-min), 0, 1, 0), BackgroundColor3 = Color3.fromRGB(0, 180, 255), Parent = slide, ZIndex = 9}, {
            create("UICorner", {CornerRadius = UDim.new(1, 0)})
        })
        
        UI_STORAGE[stateKey] = UI_STORAGE[stateKey] or {}
        table.insert(UI_STORAGE[stateKey], {type="slider", instance=fill, label=lbl, min=min, max=max})
        
        local dragging = false
        slide.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = true end
        end)
        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
        end)
        
        local function updateSlider(input)
            local percent = math.clamp((input.Position.X - slide.AbsolutePosition.X) / slide.AbsoluteSize.X, 0, 1)
            states[stateKey] = math.floor(min + (max - min) * percent)
            updateLabelText()
            TweenService:Create(fill, TweenInfo.new(0.08), {Size = UDim2.new(percent, 0, 1, 0)}):Play()
            if callback then callback(states[stateKey]) end
        end

        UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then 
                updateSlider(input) 
            end
        end)
        return cont
    end

    local function createActionButton(parent, titleKey, callback)
        local btn = create("TextButton", {
            Size = UDim2.new(0.98, 0, 0, 34), 
            BackgroundColor3 = Color3.fromRGB(0, 120, 215), TextColor3 = Color3.new(1, 1, 1),
            Font = Enum.Font.GothamBold, TextSize = 12, Parent = parent, ZIndex = 7
        }, {
            create("UICorner", {CornerRadius = UDim.new(0, 8)})
        })
        bindText(btn, titleKey)
        btn.MouseButton1Click:Connect(callback)
        return btn
    end

    local function switchLanguage(newLang)
        currentLang = newLang
        langSwitchBtn.Text = currentLang
        updateAllTranslations()
        showNotification(tr("NOTIF_LANG_CHANGED"))
    end

    langSwitchBtn.MouseButton1Click:Connect(function()
        switchLanguage(currentLang == "EN" and "RU" or "EN")
    end)

    -- === СТРАНИЦЫ ===
    local P_Combat = createPage("CombatPage", "TAB_COMBAT")
    local P_Physics = createPage("PhysicsPage", "TAB_PHYSICS")
    local P_Exploit = createPage("ExploitPage", "TAB_EXPLOITS")
    local P_Visuals = createPage("VisualsPage", "TAB_VISUALS")
    local P_Player = createPage("PlayerPage", "TAB_SURVIVAL")
    local P_Settings = createPage("SettingsPage", "TAB_SETTINGS")

    -- [ 1. COMBAT TAB ]
    createDivider(P_Combat, "DIV_KILL_AURA")
    do
        local r = createRow(P_Combat)
        createToggleButton(r, "TOG_KILL_AURA", "killAura")
        createToggleButton(r, "TOG_HEADSHOTS", "autoHeadshot")
    end
    createSlider(P_Combat, "SLD_ATTACK_RADIUS", 50, 2000, 500, "killAuraDist")

    createDivider(P_Combat, "DIV_AUTOMATION")
    createToggleButton(P_Combat, "TOG_AUTO_REFILL", "autoRefill")
    createToggleButton(P_Combat, "TOG_AUTO_RELOAD", "autoReload")
    createToggleButton(P_Combat, "TOG_AUTO_READY", "autoReady")

    -- [ 2. PHYSICS & PROJECTILES TAB ]
    createDivider(P_Physics, "DIV_PHYSICS_MASTER")
    createToggleButton(P_Physics, "TOG_PHYSICS_AURA", "physicsAura")

    local targetModeBtn = createActionButton(P_Physics, "BTN_PHYSICS_TARGET_MODE", function() end)
    local function updateTargetBtnText()
        local modeName = tr("TARGET_MODE_" .. states.physicsTargetMode)
        targetModeBtn.Text = tr("BTN_PHYSICS_TARGET_MODE") .. modeName
    end
    table.insert(TEXT_BINDINGS, {element = targetModeBtn, key = "BTN_PHYSICS_TARGET_MODE", customUpdate = updateTargetBtnText})
    targetModeBtn.MouseButton1Click:Connect(function()
        if states.physicsTargetMode == "ENEMIES" then
            states.physicsTargetMode = "PLAYERS"
        elseif states.physicsTargetMode == "PLAYERS" then
            states.physicsTargetMode = "ALL"
        elseif states.physicsTargetMode == "ALL" then
            states.physicsTargetMode = "SELF"
        else
            states.physicsTargetMode = "ENEMIES"
        end
        updateTargetBtnText()
    end)
    updateTargetBtnText()

    local distModeBtn = createActionButton(P_Physics, "BTN_PHYSICS_DIST_MODE", function() end)
    local function updateDistBtnText()
        local modeName = (states.physicsDistMode == "FOCUS_ALL") and tr("DIST_MODE_FOCUS") or tr("DIST_MODE_DISTRIBUTE")
        distModeBtn.Text = tr("BTN_PHYSICS_DIST_MODE") .. modeName
    end
    table.insert(TEXT_BINDINGS, {element = distModeBtn, key = "BTN_PHYSICS_DIST_MODE", customUpdate = updateDistBtnText})
    distModeBtn.MouseButton1Click:Connect(function()
        if states.physicsDistMode == "FOCUS_ALL" then
            states.physicsDistMode = "DISTRIBUTE"
        else
            states.physicsDistMode = "FOCUS_ALL"
        end
        updateDistBtnText()
    end)
    updateDistBtnText()

    createDivider(P_Physics, "DIV_PHYSICS_OBJECTS")
    do
        local r1 = createRow(P_Physics)
        createToggleButton(r1, "TOG_OBJ_BRICK", "manipulateBrick")
        createToggleButton(r1, "TOG_OBJ_GLOOBNUT", "manipulateGloobnut")
    end
    do
        local r2 = createRow(P_Physics)
        createToggleButton(r2, "TOG_OBJ_CHEERMINE", "manipulateCheermine")
        createToggleButton(r2, "TOG_OBJ_PRESENT", "manipulatePresent")
    end
    createDivider(P_Physics, "DIV_INDIVIDUAL_TARGETS")

    local function createObjTargetButton(parent, objType, labelKey, stateKey)
        local modesList = {"DEFAULT", "ENEMIES", "SELF", "PLAYERS", "ALL"}
        local btn = create("TextButton", {
            Size = UDim2.new(0.48, 0, 1, 0),
            BackgroundColor3 = Color3.fromRGB(40, 40, 45),
            AutoButtonColor = false,
            Text = "",
            Parent = parent,
            ZIndex = 7
        }, {
            create("UICorner", {CornerRadius = UDim.new(0, 8)}),
            create("UIStroke", {Color = Color3.fromRGB(70, 70, 80)})
        })
        local lbl = create("TextLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            TextColor3 = Color3.fromRGB(200, 200, 200),
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            ZIndex = 8,
            Parent = btn
        })

        local function updateBtnText()
            local curMode = states[stateKey] or "DEFAULT"
            local modeName = tr("SUB_MODE_" .. curMode)
            lbl.Text = tr(labelKey) .. modeName
            if curMode == "SELF" then
                lbl.TextColor3 = Color3.fromRGB(0, 220, 120)
            elseif curMode == "ENEMIES" then
                lbl.TextColor3 = Color3.fromRGB(255, 100, 100)
            elseif curMode == "DEFAULT" then
                lbl.TextColor3 = Color3.fromRGB(180, 180, 180)
            else
                lbl.TextColor3 = Color3.fromRGB(0, 180, 255)
            end
        end

        table.insert(TEXT_BINDINGS, {element = lbl, key = labelKey, customUpdate = updateBtnText})
        updateBtnText()

        btn.MouseButton1Click:Connect(function()
            local cur = states[stateKey] or "DEFAULT"
            local curIdx = 1
            for i, m in ipairs(modesList) do
                if m == cur then curIdx = i; break end
            end
            local nextIdx = (curIdx % #modesList) + 1
            states[stateKey] = modesList[nextIdx]
            updateBtnText()
        end)
        return btn
    end

    do
        local rT1 = createRow(P_Physics)
        createObjTargetButton(rT1, "Brick", "OBJ_LABEL_BRICK", "targetMode_Brick")
        createObjTargetButton(rT1, "Gloobnut", "OBJ_LABEL_GLOOBNUT", "targetMode_Gloobnut")
    end
    do
        local rT2 = createRow(P_Physics)
        createObjTargetButton(rT2, "cheermine", "OBJ_LABEL_CHEERMINE", "targetMode_cheermine")
        createObjTargetButton(rT2, "present", "OBJ_LABEL_PRESENT", "targetMode_present")
    end
    createDivider(P_Physics, "DIV_PHYSICS_CONFIG")
    createSlider(P_Physics, "SLD_PHYSICS_RADIUS", 3, 30, 8, "physicsOrbitRadius", " studs")
    createSlider(P_Physics, "SLD_PHYSICS_SPEED", 6, 45, 16, "physicsSpeed")
    createSlider(P_Physics, "SLD_PHYSICS_RANGE", 50, 1000, 350, "physicsRange", " studs")

    -- [ 3. EXPLOITS & DUPE TAB ]
    createDivider(P_Exploit, "DIV_MULTI_EQUIP")
    createToggleButton(P_Exploit, "TOG_MULTI_EQUIP", "multiEquip", function(val)
        if val and player.Character and player.Backpack then
            for _, item in ipairs(player.Backpack:GetChildren()) do
                if item:IsA("Tool") and item.Parent ~= player.Character then 
                    pcall(function() item.Parent = player.Character end)
                end
            end
            showNotification(currentLang == "EN" and "All Weapons Held in Hands!" or "Все оружие взято в руки!")
        end
    end)

    createDivider(P_Exploit, "DIV_DUPE")
    local tutorialFrame = create("Frame", {
        Size = UDim2.new(0.98, 0, 0, 150),
        BackgroundColor3 = Color3.fromRGB(25, 28, 35),
        Parent = P_Exploit,
        ZIndex = 7
    }, {
        create("UICorner", {CornerRadius = UDim.new(0, 8)}),
        create("UIStroke", {Color = Color3.fromRGB(0, 150, 255), Thickness = 1}),
        create("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6)})
    })

    local tutTitle = create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 16),
        BackgroundTransparency = 1,
        TextColor3 = Color3.fromRGB(0, 190, 255),
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Center,
        Parent = tutorialFrame,
        ZIndex = 8
    })
    bindText(tutTitle, "DUPE_TUTORIAL_TITLE")

    local tutDesc = create("TextLabel", {
        Size = UDim2.new(1, 0, 1, -20),
        Position = UDim2.new(0, 0, 0, 18),
        BackgroundTransparency = 1,
        TextColor3 = Color3.fromRGB(215, 225, 240),
        Font = Enum.Font.GothamMedium,
        TextSize = 10,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        Parent = tutorialFrame,
        ZIndex = 8
    })
    bindText(tutDesc, "DUPE_TUTORIAL")

    -- [ 4. VISUALS / ESP TAB ]
    createDivider(P_Visuals, "DIV_RADAR")
    createToggleButton(P_Visuals, "TOG_DISGUISED_ESP", "disguisedEsp")
    createToggleButton(P_Visuals, "TOG_ENEMY_ESP", "enemyEsp")
    createToggleButton(P_Visuals, "TOG_BOSS_ESP", "bossEsp")
    createToggleButton(P_Visuals, "TOG_CORE_ESP", "coreEsp")
    createToggleButton(P_Visuals, "TOG_INNOCENT_ESP", "innocentEsp")
    createToggleButton(P_Visuals, "TOG_SPRUG_ESP", "sprugEsp")
    createToggleButton(P_Visuals, "TOG_UNKNOWN_ESP", "unknownEsp")
    createToggleButton(P_Visuals, "TOG_ITEMS_ESP", "itemsEsp")

    createDivider(P_Visuals, "DIV_RENDER")
    createToggleButton(P_Visuals, "TOG_FULLBRIGHT", "fullbright")
    createSlider(P_Visuals, "SLD_FOV", 60, 120, 70, "fovValue", "", function(val)
        Camera.FieldOfView = val
    end)

    -- [ 5. SURVIVAL TAB ]
    createDivider(P_Player, "DIV_MOVEMENT")
    do 
        local r = createRow(P_Player)
        createToggleButton(r, "TOG_SPEED", "speedToggle")
        createToggleButton(r, "TOG_JUMP", "jumpToggle")
    end
    createSlider(P_Player, "SLD_SPEED", 16, 120, 16, "walkSpeed")
    createSlider(P_Player, "SLD_JUMP", 50, 180, 50, "jumpPower")

    createDivider(P_Player, "DIV_PROTECTION")
    createToggleButton(P_Player, "TOG_AUTO_HEAL", "autoHeal")
    createSlider(P_Player, "SLD_HEAL_THRESHOLD", 10, 95, 65, "healThreshold", "%")
    createToggleButton(P_Player, "TOG_NOCLIP", "noclip")
    createToggleButton(P_Player, "TOG_ANTI_ORB", "antiOrb")
    createToggleButton(P_Player, "TOG_ANTI_ORB_SHAKE", "antiOrbShake", function(val)
        states.antiShake = val
        if val then
            applyAntiShake(true)
            disableEnphosoHeartbeat()
        end
    end)

    -- [ 6. SETTINGS TAB ]
    createDivider(P_Settings, "DIV_PANEL")
    createActionButton(P_Settings, "BTN_LANG", function()
        switchLanguage(currentLang == "EN" and "RU" or "EN")
    end)
    createActionButton(P_Settings, "BTN_UNLOAD", function()
        Runtime.running = false
        for _, c in ipairs(Runtime.connections) do if c.Connected then c:Disconnect() end end
        clearAllESP()
        ScreenGui:Destroy()
    end)

    P_Combat.Visible = true
    currentActiveTabBtn = TabBtns[1].instance
    TweenService:Create(TabBtns[1].instance, TweenInfo.new(0.2), {TextColor3 = Color3.new(1,1,1)}):Play()

    local guiOpen = true
    local function anim(open)
        guiOpen = open
        if open then
            MiniButton.Visible = false
            MainFrame.Visible = true
            setSmartFade(MainFrame, false)
            TweenService:Create(MainFrame, TweenInfo.new(0.4, Enum.EasingStyle.Back), {
                Size = UDim2.new(0, initialWidth, 0, initialHeight),
                Position = UDim2.new(0.5, -initialWidth / 2, 0, initialY)
            }):Play()
        else
            local t = TweenService:Create(MainFrame, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Size = UDim2.new(0, 0, 0, 0), Position = UDim2.new(0.5, 0, 0.5, 0)})
            t:Play()
            t.Completed:Connect(function()
                if not guiOpen then
                    MainFrame.Visible = false
                    MiniButton.Visible = true
                end
            end)
        end
    end

    MiniButton.MouseButton1Click:Connect(function() anim(true) end)
    minBtn.MouseButton1Click:Connect(function() anim(false) end)
    closeBtn.MouseButton1Click:Connect(function()
        anim(false)
        task.wait(0.4)
        ScreenGui:Destroy()
        Runtime.running = false
    end)

    table.insert(Runtime.connections, UserInputService.InputBegan:Connect(function(i, gp)
        if not gp and i.KeyCode == Enum.KeyCode.F2 then anim(not guiOpen) end
    end))

    -- ====================================================================
    --                           ФОНОВЫЕ ЦИКЛЫ
    -- ====================================================================

    -- 0. КИЛЛ-АУРА (ОГНЕСТРЕЛ)
    task.spawn(function()
        while Runtime.running do
            if states.killAura and player.Character and Remotes.GunHit then
                local myChar = player.Character
                local hum = myChar:FindFirstChildOfClass("Humanoid")
                local myHrp = myChar:FindFirstChild("HumanoidRootPart")

                if hum and hum.Health > 0 and myHrp then
                    local currentGun = nil
                    for _, item in ipairs(myChar:GetChildren()) do
                        if isGun(item) then
                            currentGun = item
                            break
                        end
                    end
                    
                    if not currentGun and player.Backpack then
                        for _, item in ipairs(player.Backpack:GetChildren()) do
                            if isGun(item) then
                                pcall(function() item.Parent = myChar end)
                                currentGun = item
                                break
                            end
                        end
                    end

                    if currentGun then
                        local myPos = myHrp.Position
                        local allRaw = getAllTargets()
                        local validEnemies = {}

                        for _, target in ipairs(allRaw) do
                            local classif = getTargetClassification(target)
                            if classif == "BOSS" or classif == "DISGUISED" or classif == "ENEMY" then
                                local hitPart = getTargetHitPart(target)
                                if hitPart and hitPart.Parent then
                                    local targetHum = target:FindFirstChildOfClass("Humanoid")
                                    local isAlive = (targetHum and targetHum.Health > 0) or (targetHum == nil and hitPart.Parent)
                                    if isAlive then
                                        local dist = (hitPart.Position - myPos).Magnitude
                                        if dist <= states.killAuraDist then
                                            local priority = (classif == "BOSS" and 1) or (classif == "DISGUISED" and 2) or 3
                                            table.insert(validEnemies, {
                                                model = target,
                                                hitPart = hitPart,
                                                pos = hitPart.Position,
                                                dist = dist,
                                                priority = priority
                                            })
                                        end
                                    end
                                end
                            end
                        end

                        table.sort(validEnemies, function(a, b)
                            if a.priority ~= b.priority then return a.priority < b.priority end
                            return a.dist < b.dist
                        end)

                        if #validEnemies > 0 then
                            local enemyData = validEnemies[1]
                            local npc = enemyData.model
                            local hitPart = enemyData.hitPart
                            local hitPos = enemyData.pos

                            local curAmmo = currentGun:GetAttribute("Ammo")
                            local lastUse = lastToolUseTime[currentGun] or 0

                            if curAmmo and curAmmo <= 0 and states.autoReload and currentGun:FindFirstChild("ToolUseAbility") then
                                pcall(function() currentGun.ToolUseAbility:InvokeServer(Enum.KeyCode.R) end)
                            elseif (curAmmo == nil or curAmmo > 0) and (os.clock() - lastUse >= 0.08) then
                                lastToolUseTime[currentGun] = os.clock()
                                shotCounter = shotCounter + 1

                                local localParts = {}
                                for _, p in ipairs(myChar:GetChildren()) do
                                    if p:IsA("BasePart") then localParts[p.Name] = p.CFrame end
                                end

                                local targetParts = {}
                                for _, p in ipairs(npc:GetChildren()) do
                                    if p:IsA("BasePart") then targetParts[p.Name] = p.CFrame end
                                end

                                local spoofedFirePos = hitPos - Vector3.new(0, 0.2, 0)
                                local isHead = (states.autoHeadshot and hitPart.Name == "Head")

                                pcall(function()
                                    if Remotes.GunFired then
                                        Remotes.GunFired:FireServer(currentGun, spoofedFirePos, hitPos)
                                    end
                                    Remotes.GunHit:FireServer(
                                        hitPos,
                                        hitPart,
                                        Vector3.new(0, 1, 0),
                                        currentGun,
                                        targetParts,
                                        localParts,
                                        spoofedFirePos,
                                        isHead,
                                        shotCounter
                                    )
                                end)
                            end
                        end
                    end
                end
            end
            task.wait(0.08)
        end
    end)

    -- 1. ФИЗИЧЕСКАЯ МАНИПУЛЯЦИЯ ОБЪЕКТАМИ (ОРБИТА И ТАРАН)
    local orbitTimer = 0
    local lastPhysicsOwnershipTick = 0

    local function getActivePhysicsParts()
        local activeParts = {}
        local myChar = player.Character
        local seenBaseParts = {}

        local allowedTypes = {}
        if states.manipulateBrick then allowedTypes["Brick"] = true end
        if states.manipulateGloobnut then allowedTypes["Gloobnut"] = true end
        if states.manipulateCheermine then allowedTypes["cheermine"] = true end
        if states.manipulatePresent then allowedTypes["present"] = true end

        for inst, objType in pairs(TRACKED_PHYSICS_OBJECTS) do
            if inst and inst.Parent and allowedTypes[objType] then
                if not (myChar and inst:IsDescendantOf(myChar)) then
                    local targetPart = nil
                    if inst:IsA("BasePart") then
                        targetPart = inst
                    elseif inst:IsA("Model") then
                        targetPart = inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart")
                    end

                    if targetPart and targetPart:IsA("BasePart") and not targetPart.Anchored and not seenBaseParts[targetPart] then
                        if not isHeldOrCharacterPart(targetPart) and isMyPhysicsObject(inst, targetPart) then
                            seenBaseParts[targetPart] = true
                            table.insert(activeParts, { part = targetPart, objType = objType })
                        end
                    end
                end
            else
                if not inst or not inst.Parent then
                    TRACKED_PHYSICS_OBJECTS[inst] = nil
                end
            end
        end

        return activeParts
    end

    local function getPhysicsTargets(myPos, specificMode)
        local mode = specificMode or states.physicsTargetMode
        local validTargets = {}

        if mode == "ENEMIES" or mode == "ALL" then
            local npcs = getAllTargets()
            for _, npc in ipairs(npcs) do
                local classif = getTargetClassification(npc)
                if classif == "BOSS" or classif == "DISGUISED" or classif == "ENEMY" then
                    local hitPart = getTargetHitPart(npc)
                    local hum = npc:FindFirstChildOfClass("Humanoid")
                    local isAlive = (hum and hum.Health > 0) or (hum == nil and hitPart ~= nil)
                    if hitPart and isAlive then
                        local dist = (hitPart.Position - myPos).Magnitude
                        if dist <= states.physicsRange then
                            table.insert(validTargets, {
                                model = npc,
                                hitPart = hitPart,
                                dist = dist,
                                isPlayer = false
                            })
                        end
                    end
                end
            end
        end

        if mode == "PLAYERS" or mode == "ALL" then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= player and p.Character then
                    local char = p.Character
                    local hum = char:FindFirstChildOfClass("Humanoid")
                    local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
                    if hum and hum.Health > 0 and root then
                        local dist = (root.Position - myPos).Magnitude
                        if dist <= states.physicsRange then
                            table.insert(validTargets, {
                                model = char,
                                hitPart = root,
                                dist = dist,
                                isPlayer = true
                            })
                        end
                    end
                end
            end
        end

        if mode == "SELF" then
            local myChar = player.Character
            local root = myChar and (myChar:FindFirstChild("HumanoidRootPart") or myChar:FindFirstChild("Torso") or myChar:FindFirstChild("UpperTorso"))
            if root then
                table.insert(validTargets, {
                    model = myChar,
                    hitPart = root,
                    dist = 0,
                    isPlayer = true,
                    isSelf = true
                })
            end
        end

        table.sort(validTargets, function(a, b) return a.dist < b.dist end)
        return validTargets
    end

    table.insert(Runtime.connections, RunService.Heartbeat:Connect(function(dt)
        if not Runtime.running or not states.physicsAura then return end

        local myChar = player.Character
        if not myChar then return end
        local myHrp = myChar:FindFirstChild("HumanoidRootPart")
        if not myHrp then return end

        orbitTimer = orbitTimer + dt

        if os.clock() - lastPhysicsOwnershipTick >= 1.5 then
            lastPhysicsOwnershipTick = os.clock()
            pcall(function()
                if setscriptable then setscriptable(player, "SimulationRadius", true) end
                if sethiddenproperty then
                    sethiddenproperty(player, "SimulationRadius", 1500)
                    sethiddenproperty(player, "MaxSimulationRadius", 1500)
                end
            end)
        end

        local physicsItems = getActivePhysicsParts()
        if #physicsItems == 0 then return end

        local myPos = myHrp.Position

        -- Группируем предметы по их индивидуальному режиму
        local groups = {}
        for _, item in ipairs(physicsItems) do
            local custom = states["targetMode_" .. item.objType]
            local effMode = (custom and custom ~= "DEFAULT") and custom or states.physicsTargetMode
            if not groups[effMode] then
                groups[effMode] = {}
            end
            table.insert(groups[effMode], item.part)
        end

        for effMode, parts in pairs(groups) do
            local targets = getPhysicsTargets(myPos, effMode)
            local numParts = #parts

            if #targets > 0 then
                if states.physicsDistMode == "FOCUS_ALL" then
                    local currentTarget = targets[1]
                    local hitPart = currentTarget.hitPart
                    local tPos = hitPart.Position

                    for idx, part in ipairs(parts) do
                        local angle = (orbitTimer * states.physicsSpeed) + (idx * ((2 * math.pi) / numParts))
                        local ramFactor = math.abs(math.cos((orbitTimer * (states.physicsSpeed * 0.45)) + (idx * 0.5)))
                        local currentRadius = (states.physicsOrbitRadius * ramFactor) + 0.15
                        
                        local heightOffset = math.sin((orbitTimer * 3) + idx) * 1.2
                        local desiredPos = tPos + Vector3.new(math.cos(angle) * currentRadius, heightOffset, math.sin(angle) * currentRadius)

                        pcall(function()
                            part.CanCollide = false
                            part.CFrame = CFrame.new(desiredPos, tPos)
                            local directionToTarget = (tPos - desiredPos).Unit
                            part.AssemblyLinearVelocity = directionToTarget * (states.physicsSpeed * 12)
                            part.AssemblyAngularVelocity = Vector3.new(45, 45, 45)

                            if currentRadius <= 2.8 then
                                if firetouchinterest and not currentTarget.isSelf then
                                    firetouchinterest(part, hitPart, 0)
                                    firetouchinterest(part, hitPart, 1)
                                end
                            end
                        end)
                    end
                else
                    local numTargets = #targets
                    for idx, part in ipairs(parts) do
                        local targetIndex = ((idx - 1) % numTargets) + 1
                        local assignedTarget = targets[targetIndex]
                        local hitPart = assignedTarget.hitPart
                        local tPos = hitPart.Position

                        local angle = (orbitTimer * states.physicsSpeed) + (idx * 1.5)
                        local ramFactor = math.abs(math.cos((orbitTimer * (states.physicsSpeed * 0.5)) + (idx * 0.7)))
                        local currentRadius = (states.physicsOrbitRadius * ramFactor) + 0.15

                        local heightOffset = math.sin((orbitTimer * 3.5) + idx) * 1.1
                        local desiredPos = tPos + Vector3.new(math.cos(angle) * currentRadius, heightOffset, math.sin(angle) * currentRadius)

                        pcall(function()
                            part.CanCollide = false
                            part.CFrame = CFrame.new(desiredPos, tPos)
                            local directionToTarget = (tPos - desiredPos).Unit
                            part.AssemblyLinearVelocity = directionToTarget * (states.physicsSpeed * 12)
                            part.AssemblyAngularVelocity = Vector3.new(45, 45, 45)

                            if currentRadius <= 2.8 then
                                if firetouchinterest and not assignedTarget.isSelf then
                                    firetouchinterest(part, hitPart, 0)
                                    firetouchinterest(part, hitPart, 1)
                                end
                            end
                        end)
                    end
                end
            else
                for idx, part in ipairs(parts) do
                    local angle = (orbitTimer * (states.physicsSpeed * 0.5)) + (idx * ((2 * math.pi) / numParts))
                    local shieldRadius = states.physicsOrbitRadius
                    local desiredPos = myPos + Vector3.new(math.cos(angle) * shieldRadius, 0.8 + math.sin(orbitTimer * 2 + idx) * 0.6, math.sin(angle) * shieldRadius)

                    pcall(function()
                        part.CanCollide = false
                        part.CFrame = CFrame.new(desiredPos, myPos)
                        part.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                        part.AssemblyAngularVelocity = Vector3.new(10, 10, 10)
                    end)
                end
            end
        end
    end))

    -- 2. МУЛЬТИ-ЭКИПИРОВКА И СИНХРОНИЗАЦИЯ ТАПОВ
    local isSyncActivating = false
    local function syncActivatedTool(tool)
        if tool:GetAttribute("SyncedClick") then return end
        tool:SetAttribute("SyncedClick", true)

        local conn = tool.Activated:Connect(function()
            if not states.multiEquip or isSyncActivating then return end
            isSyncActivating = true

            local myChar = player.Character
            if myChar then
                for _, otherTool in ipairs(myChar:GetChildren()) do
                    if otherTool:IsA("Tool") and otherTool ~= tool then
                        pcall(function()
                            otherTool:Activate()
                        end)
                    end
                end
            end

            task.defer(function()
                isSyncActivating = false
            end)
        end)
        table.insert(Runtime.connections, conn)
    end

    task.spawn(function()
        while Runtime.running do
            if states.multiEquip and player.Character and player.Backpack then
                local hum = player.Character:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 then
                    for _, item in ipairs(player.Backpack:GetChildren()) do
                        if item:IsA("Tool") and item.Parent ~= player.Character then 
                            pcall(function() item.Parent = player.Character end)
                        end
                    end

                    for _, item in ipairs(player.Character:GetChildren()) do
                        if item:IsA("Tool") then
                            syncActivatedTool(item)
                        end
                    end
                end
            end
            task.wait(0.5)
        end
    end)

    -- 3. АВТО-ПЕРЕЗАРЯДКА, ПОПОЛНЕНИЕ И ГОТОВНОСТЬ
    task.spawn(function()
        while Runtime.running do
            local myChar = player.Character
            if myChar then
                local hum = myChar:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 then
                    if states.autoReload then
                        for _, currentTool in ipairs(myChar:GetChildren()) do
                            if currentTool:IsA("Tool") and currentTool:FindFirstChild("ToolUseAbility") then
                                local curAmmo = currentTool:GetAttribute("Ammo")
                                if curAmmo and curAmmo <= 0 then
                                    pcall(function()
                                        currentTool.ToolUseAbility:InvokeServer(Enum.KeyCode.R)
                                    end)
                                end
                            end
                        end
                    end

                    if states.autoRefill and Remotes.RefillFunc then
                        local imp = Workspace:FindFirstChild("Important") or (Workspace:FindFirstChild("Map") and Workspace.Map:FindFirstChild("Important"))
                        if imp and imp:FindFirstChild("AmmoBox") then
                            for _, currentTool in ipairs(myChar:GetChildren()) do
                                if currentTool:IsA("Tool") then
                                    for _, box in ipairs(imp.AmmoBox:GetChildren()) do
                                        pcall(function()
                                            Remotes.RefillFunc:InvokeServer(currentTool, box)
                                        end)
                                    end
                                end
                            end
                        end
                    end

                    if states.autoReady and Remotes.ReadyFunc then
                        pcall(function() Remotes.ReadyFunc:InvokeServer() end)
                    end
                end
            end
            task.wait(1.5)
        end
    end)

    -- 4. ДВИЖЕНИЕ, NOCLIP, УМНЫЙ АВТО-ХИЛЛ И СЕЙФ ОТ ШАРА ЭНФОСО
    table.insert(Runtime.connections, RunService.Stepped:Connect(function()
        if not Runtime.running then return end
        local char = player.Character
        if not char then return end

        local hum = char:FindFirstChildOfClass("Humanoid")
        local hrp = char:FindFirstChild("HumanoidRootPart")

        if not hum or hum.Health <= 0 then return end

        if states.speedToggle then hum.WalkSpeed = states.walkSpeed end
        if states.jumpToggle then hum.JumpPower = states.jumpPower end

        if states.noclip then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") and part.CanCollide then
                    part.CanCollide = false
                end
            end
        end

        if states.antiOrb then
            local function disarmAndHideOrb(model)
                if not model or model:GetAttribute("DisarmedOrb") then return end
                local mName = model.Name:lower()
                if mName == "eyeofenphoso" or mName == "eye of enphoso" or (mName:find("eye") and mName:find("phoso")) then
                    model:SetAttribute("DisarmedOrb", true)
                    for _, p in ipairs(model:GetDescendants()) do
                        if p:IsA("BasePart") then
                            p.CanTouch = false
                            p.CanCollide = false
                            p.Transparency = 1
                        elseif p:IsA("BillboardGui") or p:IsA("SurfaceGui") then
                            p.Enabled = false
                        elseif p:IsA("ParticleEmitter") or p:IsA("Beam") or p:IsA("Trail") then
                            p.Enabled = false
                        elseif p:IsA("Sound") then
                            p.Volume = 0
                            p:Stop()
                        end
                    end
                end
            end

            local partsFolder = Workspace:FindFirstChild("Parts")
            if partsFolder then
                for _, obj in ipairs(partsFolder:GetChildren()) do
                    disarmAndHideOrb(obj)
                end
            end

            if hrp then
                local targetAtt = hrp:FindFirstChild("TargetAttachment")
                if targetAtt then
                    for _, pe in ipairs(targetAtt:GetChildren()) do
                        if pe:IsA("ParticleEmitter") and pe.Enabled then
                            pe.Enabled = false
                        end
                    end
                end
            end
        end

        if states.autoHeal and hrp and hum.MaxHealth > 0 then
            local currentHpPercent = (hum.Health / hum.MaxHealth) * 100
            if currentHpPercent <= states.healThreshold then
                local imp = Workspace:FindFirstChild("Important") or (Workspace:FindFirstChild("Map") and Workspace.Map:FindFirstChild("Important"))
                if imp and imp:FindFirstChild("HealingPads") then
                    for _, padModel in ipairs(imp.HealingPads:GetChildren()) do
                        local pad = padModel:FindFirstChild("Pad")
                        if pad then
                            firetouchinterest(hrp, pad, 0)
                            firetouchinterest(hrp, pad, 1)
                        end
                    end
                end
            end
        end
    end))

    -- 5. ANTI-JUMPSCARE, ANTI-SHAKE & FULLBRIGHT
    table.insert(Runtime.connections, RunService.RenderStepped:Connect(function()
        if not Runtime.running then return end
        if states.antiOrbShake or states.antiShake then
            resetRecoilSpring()
        end
        if states.antiOrbShake or states.antiOrb then
            local enphTerrain = Workspace.Terrain:FindFirstChild("Enphoso")
            if enphTerrain then
                pcall(function() enphTerrain:ClearAllChildren() end)
                pcall(function() enphTerrain:Destroy() end)
            end
        end
        if states.antiJumpscare then    
            local pGui = player:FindFirstChild("PlayerGui")
            if pGui then
                local jumpscares = {"Bear5Jumpscare", "SlendermanDanger", "FriendshipHQJumpscare", "ScrubDeath", "EnphosoChase"}
                for _, name in ipairs(jumpscares) do
                    local sc = pGui:FindFirstChild(name)
                    if sc then sc:Destroy() end
                end
            end
            local dark = Lighting:FindFirstChild("Darkness")
            local red = Lighting:FindFirstChild("RedFlash")
            if dark then
                dark.Enabled = false
                dark.TintColor = Color3.fromRGB(255, 255, 255)
            end
            if red then
                red.Enabled = false
                red.TintColor = Color3.fromRGB(255, 255, 255)
            end
            local blur = Lighting:FindFirstChild("Blur")
            if blur and (states.antiShake or states.antiOrbShake) then
                blur.Size = 0
            end
        end

        if states.fullbright then
            Lighting.Ambient = Color3.fromRGB(255, 255, 255)
            Lighting.Brightness = 2
            Lighting.ClockTime = 14
        end
    end))

    -- 6. ESP ЦИКЛ
    task.spawn(function()
        while Runtime.running do
            local allTargets = getAllTargets()
            local activeModels = {}

            for _, n in ipairs(allTargets) do
                if n:IsA("Model") and n.Name ~= "Statue" and n ~= player.Character then
                    activeModels[n] = true
                    local classif = getTargetClassification(n)

                    if classif == "BOSS" then
                        if states.bossEsp then
                            applyESP(n, "👑 BOSS: " .. n.Name, Color3.fromRGB(255, 215, 0), false)
                        else
                            removeESP(n)
                        end
                    elseif classif == "DISGUISED" then
                        if states.disguisedEsp then
                            applyESP(n, "🟣 FAKE " .. n.Name .. " [KILL]", Color3.fromRGB(190, 0, 255), true)
                        else
                            removeESP(n)
                        end
                    elseif classif == "SPRUG" then
                        if states.sprugEsp then
                            applyESP(n, "🟡 SPRUG", Color3.fromRGB(255, 220, 40), false)
                        else
                            removeESP(n)
                        end
                    elseif classif == "ENEMY" then
                        if states.enemyEsp then
                            applyESP(n, "🔴 " .. n.Name, Color3.fromRGB(255, 50, 50), false)
                        else
                            removeESP(n)
                        end
                    elseif classif == "INNOCENT" then
                        if states.innocentEsp then
                            applyESP(n, "🟢 REAL " .. n.Name .. " [DO NOT HIT]", Color3.fromRGB(50, 255, 120), false)
                        else
                            removeESP(n)
                        end
                    elseif classif == "UNKNOWN" then
                        if states.unknownEsp then
                            applyESP(n, "❔ UNKNOWN " .. n.Name, Color3.fromRGB(160, 160, 170), false)
                        else
                            removeESP(n)
                        end
                    end
                end
            end

            for cachedInstance in pairs(ESP_CACHE) do
                if not cachedInstance or not cachedInstance.Parent or not activeModels[cachedInstance] then
                    if cachedInstance.Name ~= "Statue" and not cachedInstance:IsDescendantOf(Workspace:FindFirstChild("Important") or Workspace) then
                        removeESP(cachedInstance)
                    end
                end
            end

            local statue = Workspace:FindFirstChild("NPCs") and Workspace.NPCs:FindFirstChild("Statue")
            if statue then
                if states.coreEsp then
                    if not ESP_CACHE[statue] then
                        applyESP(statue, "🛡️ STATUE CORE", Color3.fromRGB(0, 200, 255), false)
                    end
                else
                    removeESP(statue)
                end
            end

            if states.itemsEsp then
                local imp = Workspace:FindFirstChild("Important") or (Workspace:FindFirstChild("Map") and Workspace.Map:FindFirstChild("Important"))
                if imp then
                    local ammo = imp:FindFirstChild("AmmoBox")
                    local heals = imp:FindFirstChild("HealingPads")
                    if ammo then
                        for _, a in ipairs(ammo:GetChildren()) do
                            if not ESP_CACHE[a] then
                                applyESP(a, "📦 AMMO", Color3.fromRGB(255, 170, 0), false)
                            end
                        end
                    end
                    if heals then
                        for _, h in ipairs(heals:GetChildren()) do
                            if not ESP_CACHE[h] then
                                applyESP(h, "💚 HEAL", Color3.fromRGB(0, 255, 120), false)
                            end
                        end
                    end
                end
            end

            task.wait(0.35)
        end
    end)

    pcall(function()
        getgenv()._HUBHUBHUB_ACTIVE = {
            name = "enfosi",
            unload = function()
                Runtime.running = false
                for _, c in ipairs(Runtime.connections) do
                    pcall(function() if c.Connected then c:Disconnect() end end)
                end
                table.clear(Runtime.connections)
                pcall(function() ScreenGui:Destroy() end)
                pcall(clearAllESP)
                pcall(function() getgenv()._HUBHUBHUB_ACTIVE = nil end)
            end
        }
    end)

    anim(true)
    showNotification(tr("NOTIF_LOADED"))
end

LoadMainScript()