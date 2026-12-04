--!nocheck
-- ====================================================================
--        HUB MONOCHROME UI FRAMEWORK (REFINED & POLISHED V3)
--         Full Optimization: Touch/Mobile + Desktop (PC)
-- ====================================================================

-- Prevent duplicate UI instances
if getgenv and getgenv()._HUB_CLEAN_ACTIVE and type(getgenv()._HUB_CLEAN_ACTIVE.unload) == "function" then
    pcall(getgenv()._HUB_CLEAN_ACTIVE.unload)
    task.wait(0.15)
elseif _G._HUB_CLEAN_ACTIVE and type(_G._HUB_CLEAN_ACTIVE.unload) == "function" then
    pcall(_G._HUB_CLEAN_ACTIVE.unload)
    task.wait(0.15)
end

-- === SERVICES & UTILITIES ===
local G = {
    Services = {
        Players = game:GetService("Players"),
        TweenService = game:GetService("TweenService"),
        UserInputService = game:GetService("UserInputService"),
        RunService = game:GetService("RunService"),
        Stats = game:GetService("Stats"),
        Workspace = game:GetService("Workspace"),
        ReplicatedStorage = game:GetService("ReplicatedStorage"),
        Lighting = game:GetService("Lighting"),
        HttpService = game:GetService("HttpService")
    },
    Math = {
        v3 = Vector3.new,
        ud2 = UDim2.new,
        ud = UDim.new,
        c3 = Color3.fromRGB,
        cf = CFrame.new,
        tw = TweenInfo.new,
        rgb = Color3.fromRGB,
        clamp = math.clamp,
        floor = math.floor
    }
}

local player = G.Services.Players.LocalPlayer or G.Services.Players.PlayerAdded:Wait()
local Camera = G.Services.Workspace.CurrentCamera or G.Services.Workspace:FindFirstChildOfClass("Camera")
local isTouchDevice = G.Services.UserInputService.TouchEnabled

-- Game Folders
local TycoonsRoot = G.Services.Workspace:WaitForChild("Tycoons", 15)
local TycoonsFolder = TycoonsRoot and TycoonsRoot:WaitForChild("Tycoons", 15)
local CrateParent = G.Services.Workspace:WaitForChild("CrateParent", 15)
local EventsFolder = G.Services.ReplicatedStorage:WaitForChild("Events", 15)
local PlayerMoneyFolder = G.Services.ReplicatedStorage:WaitForChild("PlayerMoney", 15)
local WeaponItemsFolder = G.Services.ReplicatedStorage:WaitForChild("WeaponItems", 15)

local TYCOON_NAMES = {
    "Spirit", "Spring", "Friday", "Glitter", "Jade",
    "Moon", "Sunshine", "Cotton", "Rose", "Angel"
}

local DefaultLighting = {
    Brightness = G.Services.Lighting.Brightness,
    ClockTime = G.Services.Lighting.ClockTime,
    FogEnd = G.Services.Lighting.FogEnd,
    GlobalShadows = G.Services.Lighting.GlobalShadows,
    Ambient = G.Services.Lighting.Ambient,
    OutdoorAmbient = G.Services.Lighting.OutdoorAmbient
}

-- Balanced Monochrome Palette
local THEME = {
    MainBg = G.Math.rgb(13, 14, 19),
    SidebarBg = G.Math.rgb(17, 18, 25),
    CardBgTop = G.Math.rgb(26, 28, 38),
    CardBgBottom = G.Math.rgb(20, 22, 30),
    CardBgHoverTop = G.Math.rgb(34, 37, 50),
    CardBgHoverBottom = G.Math.rgb(26, 29, 39),
    CardBorder = G.Math.rgb(44, 48, 64),
    CardBorderHover = G.Math.rgb(85, 92, 122),
    AccentGlow = G.Math.rgb(245, 248, 255),
    AccentMuted = G.Math.rgb(150, 155, 175),
    TextPrimary = G.Math.rgb(240, 242, 250),
    TextSecondary = G.Math.rgb(135, 140, 162),
    Success = G.Math.rgb(85, 205, 135),
    Warning = G.Math.rgb(240, 175, 65),
    Danger = G.Math.rgb(230, 70, 70)
}

-- State Storage (English is default)
local states = {
    language = "English",
    menuKey = "F1",
    watermark = true,

    -- Tycoon & Crates
    autoCollectCash = false,
    autoBuyButtons = false,
    ignoreGamepassButtons = true,
    autoGrabCrates = false,
    autoOpenCashCrates = false,
    autoOpenGearCrates = false,

    -- Combat & Hitboxes (Up to 1000 studs)
    killAura = false,
    killAuraRange = 25,
    hitboxExpander = false,
    hitboxSize = 15,

    -- Player & Movement
    customSpeed = false,
    walkSpeed = 32,
    customJump = false,
    jumpPower = 75,
    fly = false,
    flySpeed = 65,
    noclip = false,
    infiniteJump = false,
    antiRagdoll = false,

    -- Visuals & ESP
    playerESP = false,
    crateESP = false,
    fullbright = false,
    removeBlur = false,

    -- Dropdown filter for Player ESP
    espFilterDropdown = {
        espOptName = true,
        espOptDist = true,
        espOptCash = true,
        espOptTeam = true
    }
}

local DEFAULT_STATES_SNAPSHOT = G.Services.HttpService:JSONDecode(G.Services.HttpService:JSONEncode(states))

-- Localization Table (English & Russian)
local LOCALIZATION = {
    English = {
        tabTycoon = "TYCOON",
        tabCombat = "COMBAT",
        tabPlayer = "PLAYER",
        tabVisuals = "VISUALS",
        tabMisc = "MISC",
        tabSettings = "SETTINGS",

        titleAlert = "ALERT",
        titleWarning = "WARNING",
        titleSuccess = "SUCCESS",
        titleInfo = "NOTIFICATION",

        searchPlaceholder = "Search features...",
        tipToggle = "Tip: Press %s to Toggle Menu",

        -- Dividers
        divTycoonStatus = "TYCOON & CRATE STATUS",
        divTycoonActions = "QUICK TYCOON ACTIONS",
        divTycoonAuto = "TYCOON & CRATE AUTOMATION",
        divCombatMain = "COMBAT & HITBOXES (UP TO 1000 STUDS)",
        divTycoonGears = "TYCOON GEARS & OUTFITS",
        divServerGears = "UNLOCKED SERVER GEARS SCANNER",
        divPlayerMove = "MOVEMENT & CHARACTER",
        divPlayerSliders = "MOVEMENT VALUES",
        divEspSettings = "ESP & LIGHTING",
        divTeleports = "TYCOON & PLAYER TELEPORTS",
        divServerInfo = "ALL 10 TYCOONS MONITOR",
        divSpecialTools = "REMOTES & SPECIAL TOOLS",
        divGuiShortcuts = "GAME UI SHORTCUTS",
        divPreferences = "INTERFACE PREFERENCES",
        divConfigManager = "CONFIGURATION MANAGER",

        -- Tycoon & Crates
        btnClaimTycoon = "Claim Empty Tycoon",
        btnCollectNow = "Collect Diamonds Now",
        btnBuyCheapest = "Buy 1 Cheapest Button",
        btnGrabAllCrates = "Collect All Cash Crates (Instant)",
        autoCollectCash = "Auto Collect Diamonds",
        autoBuyButtons = "Smart Auto Buy Buttons",
        ignoreGamepassButtons = "Ignore Gamepass Buttons",
        autoGrabCrates = "Auto Collect Cash Crates",
        autoOpenCashCrates = "Auto Open Cash Crates",
        autoOpenGearCrates = "Auto Open Gear Crates",

        -- Combat & Gears
        killAura = "Kill Aura (Auto Attack)",
        killAuraRange = "Kill Aura Range (Studs)",
        hitboxExpander = "Hitbox Expander",
        hitboxSize = "Target Hitbox Size (Studs)",
        btnGrabAllGears = "Grab All Unlocked Map Gears",
        btnGrabOwnGears = "Grab Own Tycoon Gears",
        btnEquipHeroOutfit = "Equip Tycoon Hero Outfit",
        btnRefreshServerGears = "Refresh Unlocked Server Gears",

        -- Player
        customSpeed = "Custom WalkSpeed",
        walkSpeed = "WalkSpeed Value",
        customJump = "Custom JumpPower",
        jumpPower = "JumpPower Value",
        fly = "Fly Mode (PC & Mobile)",
        flySpeed = "Fly Speed Value",
        noclip = "Noclip Through Walls",
        infiniteJump = "Infinite Air Jump",
        antiRagdoll = "Anti-Ragdoll Protection",
        btnRespawnInPlace = "Quick Respawn In Place",

        -- Visuals & Teleports
        playerESP = "Player Overhead ESP",
        crateESP = "Cash Crate ESP",
        fullbright = "Fullbright Lighting",
        removeBlur = "Remove Camera Blur",
        espFilterDropdown = "Player ESP Elements",
        espOptName = "Show Player Nickname",
        espOptDist = "Show Distance (Meters)",
        espOptCash = "Show Diamonds Balance",
        espOptTeam = "Show Owned Tycoon",
        btnTpMyTycoon = "Teleport To My Tycoon",
        btnRefreshPlayers = "Refresh Player Teleport List",

        -- Misc
        btnBodySwapClosest = "BodySwap Closest Player",
        phBoomboxId = "Enter Audio ID for Boombox...",
        btnPlayBoombox = "Play Audio",
        phShoutText = "Enter Global Shout message...",
        btnSendShout = "Send Shout",
        phPromoCode = "Enter Promo Code...",
        btnRedeemCode = "Redeem",
        phHdAdminCmd = "Enter HD Admin Cmd (;jump me)...",
        btnRunHdCmd = "Execute",
        btnToggleShoutUi = "Toggle Shout Window",
        btnToggleShopUi = "Toggle Store Window",
        btnToggleHdUi = "Toggle HD Admin Panel",

        -- Settings & Configs
        watermark = "Show Top Watermark (FPS/Ping)",
        langBtn = "Language: English",
        menuKeyBtn = "Menu Keybind: ",
        pressAnyKey = "Press any key...",
        btnViewChangelog = "📋 View Changelog",
        phConfigName = "Enter config name (e.g. main)...",
        btnSaveConfig = "Save Cfg",
        btnLoadSelectedCfg = "Load Selected Config",
        btnDeleteSelectedCfg = "Delete Selected Config",
        btnResetDefaults = "Reset All To Defaults",
        btnSetAutoloadCfg = "Set As Auto-Load Config",
        btnClearAutoloadCfg = "Disable Auto-Load Config",

        -- Modal
        modalCloseTitle = "EXIT MENU",
        modalCloseDesc = "Are you sure you want to unload and close the interface?",
        modalBtnConfirm = "Exit",
        modalBtnCancel = "Cancel",
        selectedCountText = "selected"
    },
    Russian = {
        tabTycoon = "ТАЙКУН",
        tabCombat = "БОЙ",
        tabPlayer = "ИГРОК",
        tabVisuals = "ВИЗУАЛ",
        tabMisc = "РАЗНОЕ",
        tabSettings = "НАСТРОЙКИ",

        titleAlert = "ТРЕВОГА",
        titleWarning = "ВНИМАНИЕ",
        titleSuccess = "УСПЕХ",
        titleInfo = "ИНФОРМАЦИЯ",

        searchPlaceholder = "Поиск функций...",
        tipToggle = "Подсказка: Нажми %s для меню",

        -- Dividers
        divTycoonStatus = "СТАТУС ТАЙКУНА И КЕЙСОВ",
        divTycoonActions = "БЫСТРЫЕ ДЕЙСТВИЯ ТАЙКУНА",
        divTycoonAuto = "АВТОМАТИЗАЦИЯ ТАЙКУНА И КЕЙСОВ",
        divCombatMain = "БОЙ И ХИТБОКСЫ (ДО 1000 СТУДОВ)",
        divTycoonGears = "ГИРЫ И КОСТЮМЫ ТАЙКУНОВ",
        divServerGears = "СКАНЕР ОТКРЫТЫХ ГИРОВ НА СЕРВЕРЕ",
        divPlayerMove = "ПЕРЕДВИЖЕНИЕ И ПЕРСОНАЖ",
        divPlayerSliders = "ПАРАМЕТРЫ ДВИЖЕНИЯ",
        divEspSettings = "ПОДСВЕТКА (ESP) И ОСВЕЩЕНИЕ",
        divTeleports = "ТЕЛЕПОРТЫ ПО БАЗАМ И ИГРОКАМ",
        divServerInfo = "МОНИТОРИНГ ВСЕХ 10 ТАЙКУНОВ",
        divSpecialTools = "СПЕЦ-ПРЕДМЕТЫ И РЕМОУТЫ",
        divGuiShortcuts = "БЫСТРЫЕ ОКНА ИГРЫ",
        divPreferences = "НАСТРОЙКИ ИНТЕРФЕЙСА",
        divConfigManager = "МЕНЕДЖЕР КОНФИГОВ",

        -- Tycoon & Crates
        btnClaimTycoon = "Занять свободный Тайкун",
        btnCollectNow = "Собрать алмазы сейчас",
        btnBuyCheapest = "Купить 1 самую дешёвую кнопку",
        btnGrabAllCrates = "Собрать все CashCrate (Мгновенно)",
        autoCollectCash = "Авто-Сбор Алмазов",
        autoBuyButtons = "Умная Авто-Покупка Кнопок",
        ignoreGamepassButtons = "Игнорировать Gamepass-кнопки",
        autoGrabCrates = "Авто-Подбор всех CashCrate",
        autoOpenCashCrates = "Авто-Открытие Cash Crates",
        autoOpenGearCrates = "Авто-Открытие Gear Crates",

        -- Combat & Gears
        killAura = "Киллаура (Авто-Атака)",
        killAuraRange = "Радиус Киллауры (Студы)",
        hitboxExpander = "Увеличение Хитбоксов игроков",
        hitboxSize = "Размер Хитбокса (Студы)",
        btnGrabAllGears = "Собрать все открытые Гиры с карты",
        btnGrabOwnGears = "Взять Гиры со своего Тайкуна",
        btnEquipHeroOutfit = "Надеть Костюм (Hero Outfit)",
        btnRefreshServerGears = "Обновить список Гиров на сервере",

        -- Player
        customSpeed = "Своя Скорость бега (WalkSpeed)",
        walkSpeed = "Значение Скорости (WalkSpeed)",
        customJump = "Своя Сила прыжка (JumpPower)",
        jumpPower = "Значение Прыжка (JumpPower)",
        fly = "Режим Полёта (ПК и Телефон)",
        flySpeed = "Скорость Полёта",
        noclip = "Прохождение сквозь стены (Noclip)",
        infiniteJump = "Бесконечный прыжок в воздухе",
        antiRagdoll = "Защита от падений (Anti-Ragdoll)",
        btnRespawnInPlace = "Быстрый Респавн на месте",

        -- Visuals & Teleports
        playerESP = "ESP на Игроков",
        crateESP = "ESP на Кейсы (CashCrate)",
        fullbright = "Яркое освещение (Fullbright)",
        removeBlur = "Убрать размытие (Camera Blur)",
        espFilterDropdown = "Элементы ESP Игроков",
        espOptName = "Показывать Никнейм",
        espOptDist = "Показывать Дистанцию (м)",
        espOptCash = "Показывать Баланс Алмазов",
        espOptTeam = "Показывать Базу игрока",
        btnTpMyTycoon = "Телепорт на Свой Тайкун",
        btnRefreshPlayers = "Обновить список игроков для ТП",

        -- Misc
        btnBodySwapClosest = "Обменять тело с ближайшим (BodySwap)",
        phBoomboxId = "Введи Audio ID для Бумбокса...",
        btnPlayBoombox = "Включить",
        phShoutText = "Текст глобального крика...",
        btnSendShout = "Отправить",
        phPromoCode = "Введи промокод...",
        btnRedeemCode = "Ввести",
        phHdAdminCmd = "Команда HD Admin (;jump me)...",
        btnRunHdCmd = "Выполнить",
        btnToggleShoutUi = "Окно Глобального Крика (Shout)",
        btnToggleShopUi = "Окно Магазина (Store)",
        btnToggleHdUi = "Панель HD Admin",

        -- Settings & Configs
        watermark = "Показывать Водяной знак (FPS/Пинг)",
        langBtn = "Язык: Русский",
        menuKeyBtn = "Клавиша Меню: ",
        pressAnyKey = "Нажмите клавишу...",
        btnViewChangelog = "📋 Посмотреть Ченджлог",
        phConfigName = "Имя конфига (напр. main)...",
        btnSaveConfig = "Сохранить",
        btnLoadSelectedCfg = "Загрузить выбранный конфиг",
        btnDeleteSelectedCfg = "Удалить выбранный конфиг",
        btnResetDefaults = "Сбросить настройки по умолчанию",
        btnSetAutoloadCfg = "Сделать авто-загружаемым",
        btnClearAutoloadCfg = "Отключить авто-загрузку",

        -- Modal
        modalCloseTitle = "ЗАКРЫТЬ МЕНЮ?",
        modalCloseDesc = "Вы уверены, что хотите полностью выгрузить и закрыть интерфейс?",
        modalBtnConfirm = "Выйти",
        modalBtnCancel = "Отмена",
        selectedCountText = "выбрано"
    }
}

local function getText(key)
    local lang = states.language or "English"
    return (LOCALIZATION[lang] and LOCALIZATION[lang][key]) or (LOCALIZATION.English and LOCALIZATION.English[key]) or key
end

-- ====================================================================
--                  CONFIG SYSTEM (FILESYSTEM + MEMORY FALLBACK)
-- ====================================================================
local CONFIG_FOLDER = "HubMonochrome_TycoonConfigs"
local AUTOLOAD_FILE = CONFIG_FOLDER .. "/_autoload.txt"
local MemoryConfigs = {
    ["default"] = G.Services.HttpService:JSONEncode(DEFAULT_STATES_SNAPSHOT)
}
local SelectedConfigName = "default"

local function hasFileSystem()
    return type( writefile ) == "function" and type( readfile ) == "function" and type( isfile ) == "function"
end

local function ensureConfigFolder()
    if hasFileSystem() and type(isfolder) == "function" and type(makefolder) == "function" then
        pcall(function()
            if not isfolder(CONFIG_FOLDER) then
                makefolder(CONFIG_FOLDER)
            end
        end)
    end
end
ensureConfigFolder()

local function listAvailableConfigs()
    local names = {}
    local seen = {}

    if hasFileSystem() and type(listfiles) == "function" then
        pcall(function()
            ensureConfigFolder()
            for _, filePath in ipairs(listfiles(CONFIG_FOLDER)) do
                local fileName = string.match(filePath, "([^/\\]+)%.json$")
                if fileName and fileName ~= "" and not seen[fileName] then
                    seen[fileName] = true
                    table.insert(names, fileName)
                end
            end
        end)
    end

    for k in pairs(MemoryConfigs) do
        if not seen[k] then
            seen[k] = true
            table.insert(names, k)
        end
    end

    table.sort(names)
    return names
end

local function saveConfigByName(cfgName)
    cfgName = string.gsub(cfgName or "", "[^%w_%-]", "")
    if cfgName == "" then cfgName = "custom" end

    local encoded = G.Services.HttpService:JSONEncode(states)
    MemoryConfigs[cfgName] = encoded

    if hasFileSystem() then
        pcall(function()
            ensureConfigFolder()
            writefile(CONFIG_FOLDER .. "/" .. cfgName .. ".json", encoded)
        end)
    end
    SelectedConfigName = cfgName
    return cfgName
end

local function deleteConfigByName(cfgName)
    if not cfgName or cfgName == "" then return false end
    MemoryConfigs[cfgName] = nil
    if hasFileSystem() and type(delfile) == "function" then
        pcall(function()
            local path = CONFIG_FOLDER .. "/" .. cfgName .. ".json"
            if isfile(path) then
                delfile(path)
            end
        end)
    end
    return true
end

local function setAutoLoadConfigName(cfgName)
    if hasFileSystem() then
        pcall(function()
            ensureConfigFolder()
            if cfgName and cfgName ~= "" then
                writefile(AUTOLOAD_FILE, cfgName)
            elseif type(delfile) == "function" and isfile(AUTOLOAD_FILE) then
                delfile(AUTOLOAD_FILE)
            end
        end)
    end
end

local function getAutoLoadConfigName()
    if hasFileSystem() then
        local ok, res = pcall(function()
            if isfile(AUTOLOAD_FILE) then
                return readfile(AUTOLOAD_FILE)
            end
            return nil
        end)
        if ok and res and res ~= "" then
            return res
        end
    end
    return nil
end

-- ====================================================================
--                  UI HELPER FUNCTIONS
-- ====================================================================
local function create(className, properties, children)
    local obj = Instance.new(className)
    for k, v in pairs(properties or {}) do obj[k] = v end
    if children then for _, child in ipairs(children) do child.Parent = obj end end
    return obj
end

local function cCorner(r, p) return create("UICorner", {CornerRadius = G.Math.ud(0, r or 6), Parent = p}) end
local function cStroke(c, t, p) return create("UIStroke", {Color = c or THEME.CardBorder, Thickness = t or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = p}) end
local function cTextConstraint(minS, maxS, p)
    return create("UITextSizeConstraint", {
        MinTextSize = minS or 8,
        MaxTextSize = maxS or 11,
        Parent = p
    })
end

local function addSoftCardGradient(target, colTop, colBottom)
    return create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, colTop or THEME.CardBgTop),
            ColorSequenceKeypoint.new(1, colBottom or THEME.CardBgBottom)
        }),
        Rotation = 90,
        Parent = target
    })
end

local function attachRotatingGradient(target, speed)
    local grad = create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, G.Math.rgb(35, 38, 50)),
            ColorSequenceKeypoint.new(0.3, G.Math.rgb(55, 60, 78)),
            ColorSequenceKeypoint.new(0.5, G.Math.rgb(240, 245, 255)),
            ColorSequenceKeypoint.new(0.7, G.Math.rgb(55, 60, 78)),
            ColorSequenceKeypoint.new(1, G.Math.rgb(35, 38, 50))
        }),
        Rotation = 0,
        Parent = target
    })

    local twInfo = G.Math.tw(speed or 4.0, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1)
    local anim = G.Services.TweenService:Create(grad, twInfo, {Rotation = 360})
    anim:Play()

    return grad, anim
end

local function getGuiParent()
    local s, h = pcall(function() return gethui and gethui() end)
    if s and h then return h end
    local s2, cg = pcall(function() return game:GetService("CoreGui") end)
    if s2 and cg and pcall(function() local t = Instance.new("Folder", cg) t:Destroy() end) then
        return cg
    end
    return player:WaitForChild("PlayerGui", 10) or player:FindFirstChild("PlayerGui")
end

pcall(function()
    local p = getGuiParent()
    if p then
        local old = p:FindFirstChild("CleanHub_BW_Main")
        if old then old:Destroy() end
        local oldNotif = p:FindFirstChild("CleanHub_Notifications")
        if oldNotif then oldNotif:Destroy() end
    end
end)

local function setSmartFade(targetFrame, isFading)
    if not targetFrame then return end
    local tweenInfo = G.Math.tw(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    local targetTrans = isFading and 0.35 or 0
    pcall(function()
        G.Services.TweenService:Create(targetFrame, tweenInfo, {BackgroundTransparency = targetTrans}):Play()
        local sidebar = targetFrame:FindFirstChild("Sidebar")
        if sidebar then
            G.Services.TweenService:Create(sidebar, tweenInfo, {BackgroundTransparency = isFading and 0.45 or 0}):Play()
        end
    end)
end

local function makeDraggable(gui, target)
    target = target or gui
    local dragging, dragInput, dragStart, startPos
    
    gui.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = target.Position
            setSmartFade(target, true)
        end
    end)
    
    G.Services.UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            if dragging then
                dragging = false
                setSmartFade(target, false)
            end
        end 
    end)
    
    gui.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    
    G.Services.UserInputService.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            local delta = input.Position - dragStart
            target.Position = G.Math.ud2(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

-- ====================================================================
--                  TOAST NOTIFICATION SYSTEM
-- ====================================================================
local NotificationGui = create("ScreenGui", {
    Name = "CleanHub_Notifications",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    Parent = getGuiParent()
})

local NOTIFY_COLORS = {
    Info = THEME.TextPrimary,
    Success = THEME.Success,
    Warning = THEME.Warning,
    Error = THEME.Danger,
    Background = THEME.SidebarBg,
    Stroke = THEME.CardBorder
}

local activeToastList = {}
local function getToastResponsiveConfig()
    local cam = G.Services.Workspace.CurrentCamera or Camera
    local vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
    local isSmall = vp.X < 750 or isTouchDevice
    local cardWidth = isSmall and G.Math.clamp(G.Math.floor(vp.X * 0.42), 200, 250) or 280
    local cardHeight = isSmall and 48 or 54

    return {
        CARD_WIDTH = cardWidth,
        CARD_HEIGHT = cardHeight,
        PADDING = isSmall and 6 or 8,
        OFFSET_X = isSmall and 10 or 18,
        OFFSET_Y = isSmall and 12 or 20,
        ANIM_TIME = 0.28,
        TITLE_SIZE = isSmall and 10 or 11,
        DESC_SIZE = isSmall and 9 or 10,
        BAR_WIDTH = 3,
        MAX_STACK = 4,
        isSmall = isSmall
    }
end

local function repositionToasts()
    local cfg = getToastResponsiveConfig()
    for i, data in ipairs(activeToastList) do
        local targetY = cfg.OFFSET_Y + (i - 1) * (cfg.CARD_HEIGHT + cfg.PADDING)
        local targetPos = G.Math.ud2(1, -(cfg.CARD_WIDTH + cfg.OFFSET_X), 0, targetY)
        G.Services.TweenService:Create(data.frame, G.Math.tw(0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Position = targetPos
        }):Play()
    end
end

local function showNotification(message, nType, title, duration)
    if not message or message == "" then return end
    duration = duration or 3.0
    nType = nType or "Info"
    local accentColor = NOTIFY_COLORS[nType] or NOTIFY_COLORS.Info
    local cfg = getToastResponsiveConfig()

    if not title then
        if nType == "Error" then title = getText("titleAlert")
        elseif nType == "Warning" then title = getText("titleWarning")
        elseif nType == "Success" then title = getText("titleSuccess")
        else title = getText("titleInfo") end
    end

    if #activeToastList >= cfg.MAX_STACK then
        local oldest = activeToastList[1]
        if oldest and oldest.dismiss then oldest.dismiss() end
    end

    local nextIndex = #activeToastList + 1
    local spawnY = cfg.OFFSET_Y + (nextIndex - 1) * (cfg.CARD_HEIGHT + cfg.PADDING)
    local startPos = G.Math.ud2(1, 40, 0, spawnY)
    local finalPos = G.Math.ud2(1, -(cfg.CARD_WIDTH + cfg.OFFSET_X), 0, spawnY)

    local frame = create("Frame", {
        Name = "Toast_" .. tick(),
        Size = G.Math.ud2(0, cfg.CARD_WIDTH, 0, cfg.CARD_HEIGHT),
        Position = startPos,
        BackgroundColor3 = NOTIFY_COLORS.Background,
        BackgroundTransparency = 0.05,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Parent = NotificationGui
    }, {
        cCorner(8),
        create("UIStroke", {Color = NOTIFY_COLORS.Stroke, Thickness = 1}),
        create("Frame", {
            Name = "Accent",
            Size = G.Math.ud2(0, cfg.BAR_WIDTH, 1, 0),
            BackgroundColor3 = accentColor,
            BorderSizePixel = 0
        }),
        create("TextLabel", {
            Name = "Title",
            Size = G.Math.ud2(1, -18, 0, cfg.isSmall and 14 or 16),
            Position = G.Math.ud2(0, 12, 0, 4),
            BackgroundTransparency = 1,
            Text = tostring(title),
            TextColor3 = accentColor,
            Font = Enum.Font.GothamBold,
            TextSize = cfg.TITLE_SIZE,
            TextXAlignment = Enum.TextXAlignment.Left
        }),
        create("TextLabel", {
            Name = "Desc",
            Size = G.Math.ud2(1, -18, 0, cfg.isSmall and 24 or 28),
            Position = G.Math.ud2(0, 12, 0, 20),
            BackgroundTransparency = 1,
            Text = tostring(message),
            TextColor3 = THEME.TextSecondary,
            Font = Enum.Font.GothamMedium,
            TextSize = cfg.DESC_SIZE,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left
        }),
        create("Frame", {
            Name = "TimerBar",
            Size = G.Math.ud2(1, 0, 0, 2),
            Position = G.Math.ud2(0, 0, 1, -2),
            BackgroundColor3 = accentColor,
            BorderSizePixel = 0
        })
    })

    local isDismissed = false
    local notifyData = { frame = frame }

    local function dismissToast()
        if isDismissed then return end
        isDismissed = true

        local exitTween = G.Services.TweenService:Create(frame, G.Math.tw(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
            Position = G.Math.ud2(1, 40, 0, frame.Position.Y.Offset),
            BackgroundTransparency = 1
        })
        exitTween:Play()
        exitTween.Completed:Wait()

        for i, item in ipairs(activeToastList) do
            if item == notifyData then
                table.remove(activeToastList, i)
                break
            end
        end

        frame:Destroy()
        repositionToasts()
    end

    notifyData.dismiss = dismissToast
    activeToastList[#activeToastList + 1] = notifyData

    G.Services.TweenService:Create(frame, G.Math.tw(cfg.ANIM_TIME, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = finalPos
    }):Play()

    local tBar = frame:FindFirstChild("TimerBar")
    if tBar then
        G.Services.TweenService:Create(tBar, G.Math.tw(duration, Enum.EasingStyle.Linear), {
            Size = G.Math.ud2(0, 0, 0, 2)
        }):Play()
    end

    task.delay(duration, dismissToast)
end

-- ====================================================================
--                  GAMEPLAY HELPER FUNCTIONS
-- ====================================================================
local function FormatNumber(n)
    local num = tonumber(n)
    if not num then return tostring(n) end
    if num >= 1e9 then
        return string.format("%.2fB", num / 1e9)
    elseif num >= 1e6 then
        return string.format("%.2fM", num / 1e6)
    elseif num >= 1e3 then
        return string.format("%.1fK", num / 1e3)
    end
    return tostring(G.Math.floor(num))
end

local function GetCharacter()
    return player.Character
end

local function GetRootPart()
    local char = GetCharacter()
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function GetHumanoid()
    local char = GetCharacter()
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function GetPlayerMoneyObj(plr)
    plr = plr or player
    if not PlayerMoneyFolder then return nil end
    return PlayerMoneyFolder:FindFirstChild(plr.Name)
end

local function GetRawMoney(plr)
    local moneyObj = GetPlayerMoneyObj(plr)
    if moneyObj and moneyObj:IsA("NumberValue") then
        return moneyObj.Value
    end
    return 0
end

local function GetMyTycoon()
    local moneyObj = GetPlayerMoneyObj(player)
    if moneyObj then
        local ownsVal = moneyObj:FindFirstChild("OwnsTycoon")
        if ownsVal and ownsVal.Value and ownsVal.Value.Parent then
            return ownsVal.Value
        end
    end

    if TycoonsFolder then
        for _, tycoon in ipairs(TycoonsFolder:GetChildren()) do
            local ownerVal = tycoon:FindFirstChild("Owner")
            if ownerVal and ownerVal.Value == player then
                return tycoon
            end
        end
    end
    return nil
end

local IsPerformingTouch = false

local function TouchPart(targetPart, holdTime)
    if not targetPart or not targetPart:IsA("BasePart") or not targetPart.Parent then
        return false
    end

    local root = GetRootPart()
    if not root then return false end

    if type(firetouchinterest) == "function" then
        pcall(function()
            firetouchinterest(root, targetPart, 0)
            G.Services.RunService.Heartbeat:Wait()
            firetouchinterest(root, targetPart, 1)
        end)
        return true
    end

    if IsPerformingTouch then
        return false
    end

    IsPerformingTouch = true
    local oldCFrame = root.CFrame
    local oldVelocity = root.AssemblyLinearVelocity

    local success = pcall(function()
        local hum = GetHumanoid()
        if hum and hum.Sit then
            hum.Sit = false
        end

        local duration = holdTime or 0.14
        local startTick = os.clock()

        while os.clock() - startTick < duration do
            if not root or not root.Parent or not targetPart or not targetPart.Parent then
                break
            end
            local jitter = math.sin(os.clock() * 60) * 0.35
            root.CFrame = targetPart.CFrame * G.Math.cf(0, jitter, 0)
            root.AssemblyLinearVelocity = G.Math.v3(0, 2, 0)
            G.Services.RunService.Heartbeat:Wait()
        end

        if root and root.Parent then
            root.CFrame = oldCFrame
            root.AssemblyLinearVelocity = oldVelocity
        end
    end)

    task.wait(0.03)
    IsPerformingTouch = false
    return success
end

-- Instant Batch Collection of ALL CashCrates at once
local function GrabAllCratesAtOnce(silent)
    if not CrateParent then return 0 end
    local root = GetRootPart()
    if not root then return 0 end

    local crates = {}
    for _, child in ipairs(CrateParent:GetChildren()) do
        if child:IsA("BasePart") then
            table.insert(crates, child)
        end
    end

    if #crates == 0 then
        if not silent then
            showNotification("No CashCrates on the map right now!", "Warning")
        end
        return 0
    end

    if type(firetouchinterest) == "function" then
        for _, crate in ipairs(crates) do
            task.spawn(function()
                pcall(function()
                    firetouchinterest(root, crate, 0)
                    G.Services.RunService.Heartbeat:Wait()
                    firetouchinterest(root, crate, 1)
                end)
            end)
        end
    else
        if IsPerformingTouch then return 0 end
        IsPerformingTouch = true
        local oldCF = root.CFrame
        local oldVel = root.AssemblyLinearVelocity
        pcall(function()
            local hum = GetHumanoid()
            if hum and hum.Sit then hum.Sit = false end
            for _, crate in ipairs(crates) do
                if crate and crate.Parent and root and root.Parent then
                    root.CFrame = crate.CFrame
                    root.AssemblyLinearVelocity = G.Math.v3(0, 2, 0)
                    G.Services.RunService.Heartbeat:Wait()
                end
            end
            if root and root.Parent then
                root.CFrame = oldCF
                root.AssemblyLinearVelocity = oldVel
            end
        end)
        IsPerformingTouch = false
    end

    if not silent then
        showNotification("Collected all CashCrates: " .. tostring(#crates), "Success")
    end
    return #crates
end

local function SafeTeleport(cframeOffset)
    local root = GetRootPart()
    local hum = GetHumanoid()
    if not root then return end
    if hum and hum.Sit then
        hum.Sit = false
        task.wait(0.05)
    end
    root.AssemblyLinearVelocity = Vector3.zero
    root.CFrame = cframeOffset
end

local function ClaimEmptyTycoon()
    local current = GetMyTycoon()
    if current then
        showNotification("You already own a tycoon: " .. current.Name, "Info")
        return
    end

    local targetTycoon = nil

    if EventsFolder then
        local findEmpty = EventsFolder:FindFirstChild("findEmptyTycoon")
        if findEmpty and findEmpty:IsA("RemoteFunction") then
            local ok, res = pcall(function()
                return findEmpty:InvokeServer()
            end)
            if ok and typeof(res) == "Instance" then
                targetTycoon = res
            end
        end
    end

    if not targetTycoon and TycoonsFolder then
        for _, t in ipairs(TycoonsFolder:GetChildren()) do
            local ownerVal = t:FindFirstChild("Owner")
            if ownerVal and ownerVal.Value == nil then
                targetTycoon = t
                break
            end
        end
    end

    if not targetTycoon then
        showNotification("No empty tycoons available on this server!", "Error")
        return
    end

    local entrance = targetTycoon:FindFirstChild("Entrance")
    local gateHead = nil
    if entrance then
        for _, child in ipairs(entrance:GetChildren()) do
            if child:IsA("Model") and child:FindFirstChild("Head") then
                gateHead = child.Head
                break
            end
        end
    end

    if gateHead then
        SafeTeleport(gateHead.CFrame + G.Math.v3(0, 3, 0))
        task.wait(0.2)
        TouchPart(gateHead, 0.2)
        showNotification("Claimed Tycoon: " .. targetTycoon.Name, "Success")
    else
        showNotification("Entrance gate not found for " .. targetTycoon.Name, "Error")
    end
end

local function GetBuyableButtons(tycoon, ignoreGamepass)
    local list = {}
    if not tycoon then return list end

    local buttonsModel = tycoon:FindFirstChild("Buttons")
    local purchasedModel = tycoon:FindFirstChild("PurchasedObjects")
    if not buttonsModel or not purchasedModel then return list end

    for _, btn in ipairs(buttonsModel:GetChildren()) do
        if btn:IsA("Model") then
            local head = btn:FindFirstChild("Head")
            local priceVal = btn:FindFirstChild("Price")
            local objVal = btn:FindFirstChild("Object")
            local depVal = btn:FindFirstChild("Dependency")
            local gpVal = btn:FindFirstChild("Gamepass")

            if head and head:IsA("BasePart") and priceVal and objVal then
                local isGamepass = (gpVal ~= nil and gpVal.Value > 0)
                if not (ignoreGamepass and isGamepass) then
                    local alreadyBought = purchasedModel:FindFirstChild(objVal.Value) ~= nil
                    if not alreadyBought then
                        local depMet = true
                        if depVal and depVal.Value ~= "" then
                            depMet = (purchasedModel:FindFirstChild(depVal.Value) ~= nil)
                        end

                        if depMet and head.Transparency < 0.95 then
                            table.insert(list, {
                                Model = btn,
                                Head = head,
                                Price = priceVal.Value,
                                ObjectName = objVal.Value,
                                Name = btn.Name,
                                IsGamepass = isGamepass
                            })
                        end
                    end
                end
            end
        end
    end

    table.sort(list, function(a, b)
        return a.Price < b.Price
    end)

    return list
end

local function GrabAllMapGears()
    if not TycoonsFolder then return end
    local root = GetRootPart()
    if not root then return end

    local count = 0
    for _, tycoon in ipairs(TycoonsFolder:GetChildren()) do
        local purchased = tycoon:FindFirstChild("PurchasedObjects")
        if purchased then
            for _, obj in ipairs(purchased:GetChildren()) do
                if string.sub(obj.Name, 1, 5) == "Giver" then
                    local giverPart = obj:FindFirstChild("Giver")
                    local wepNameVal = obj:FindFirstChild("WeaponName")
                    local alreadyHave = false

                    if wepNameVal then
                        if player.Backpack:FindFirstChild(wepNameVal.Value) or (GetCharacter() and GetCharacter():FindFirstChild(wepNameVal.Value)) then
                            alreadyHave = true
                        end
                    end

                    if giverPart and giverPart:IsA("BasePart") and not alreadyHave then
                        count += 1
                        TouchPart(giverPart, 0.14)
                    end
                end
            end
        end
    end

    showNotification("Grabbed unlocked gears: " .. tostring(count), "Success")
end

-- Hitbox Expander (up to 1000 studs)
local function UpdateHitboxes(forceReset)
    local active = (not forceReset) and states.hitboxExpander
    local sz = states.hitboxSize or 15

    for _, plr in ipairs(G.Services.Players:GetPlayers()) do
        if plr ~= player and plr.Character then
            local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
            if hrp and hrp:IsA("BasePart") then
                if active then
                    hrp.Size = G.Math.v3(sz, sz, sz)
                    hrp.Transparency = 0.68
                    hrp.Color = THEME.AccentGlow
                    hrp.Material = Enum.Material.Neon
                    hrp.CanCollide = false
                else
                    hrp.Size = G.Math.v3(2, 2, 1)
                    hrp.Transparency = 1
                    hrp.CanCollide = false
                end
            end
        end
    end
end

-- Kill Aura (up to 1000 studs)
local function RunKillAura()
    if not states.killAura then return end
    local char = GetCharacter()
    local myRoot = GetRootPart()
    if not char or not myRoot then return end

    local tool = char:FindFirstChildOfClass("Tool")
    if not tool then return end

    local handle = tool:FindFirstChild("Handle")
    local remEvents = WeaponItemsFolder and WeaponItemsFolder:FindFirstChild("RemoteEvents")
    local hitRemote = remEvents and remEvents:FindFirstChild("Hit")

    for _, plr in ipairs(G.Services.Players:GetPlayers()) do
        if plr ~= player and plr.Character then
            local enemyHum = plr.Character:FindFirstChildOfClass("Humanoid")
            local enemyRoot = plr.Character:FindFirstChild("HumanoidRootPart")
            local enemyHead = plr.Character:FindFirstChild("Head")
            if enemyHum and enemyHum.Health > 0 and enemyRoot then
                local dist = (enemyRoot.Position - myRoot.Position).Magnitude
                if dist <= (states.killAuraRange or 25) then
                    pcall(function()
                        tool:Activate()
                    end)

                    if handle and type(firetouchinterest) == "function" then
                        pcall(function()
                            firetouchinterest(handle, enemyRoot, 0)
                            firetouchinterest(handle, enemyRoot, 1)
                        end)
                    end

                    local m1Down = tool:FindFirstChild("Mouse1Down")
                    local kDown = tool:FindFirstChild("KeyDown")
                    if m1Down and m1Down:IsA("RemoteEvent") then
                        pcall(function()
                            m1Down:FireServer(enemyRoot.Position)
                        end)
                    end
                    if kDown and kDown:IsA("RemoteEvent") then
                        pcall(function()
                            kDown:FireServer("q", enemyRoot.Position)
                            kDown:FireServer("e", enemyRoot.Position)
                        end)
                    end

                    local srvCtrl = (tool:FindFirstChild("Remotes") and tool.Remotes:FindFirstChild("ServerControl")) or tool:FindFirstChild("ServerControl")
                    if srvCtrl and srvCtrl:IsA("RemoteFunction") then
                        task.spawn(function()
                            pcall(function()
                                srvCtrl:InvokeServer("Click", true, enemyRoot.Position)
                                srvCtrl:InvokeServer("KeyPress", {Key = "e", Down = true})
                            end)
                        end)
                    end

                    if tool:FindFirstChild("Values") and hitRemote then
                        local dmgVal = tool.Values:FindFirstChild("BaseDamage")
                        local dmg = (dmgVal and dmgVal.Value > 0) and dmgVal.Value or 25
                        pcall(function()
                            hitRemote:FireServer(enemyHead or enemyRoot, dmg, tool)
                            hitRemote:FireServer(enemyHum, dmg, tool)
                        end)
                    end
                end
            end
        end
    end
end

-- ====================================================================
--                  ESP SYSTEM (PLAYERS & CRATES)
-- ====================================================================
local ESPObjects = {
    Players = {},
    Crates = {}
}

local function ClearPlayerESP()
    for _, gui in pairs(ESPObjects.Players) do
        if gui and gui.Parent then gui:Destroy() end
    end
    table.clear(ESPObjects.Players)
end

local function ClearCrateESP()
    for _, gui in pairs(ESPObjects.Crates) do
        if gui and gui.Parent then gui:Destroy() end
    end
    table.clear(ESPObjects.Crates)
end

local function UpdateESP()
    if not states.playerESP then
        if next(ESPObjects.Players) ~= nil then
            ClearPlayerESP()
        end
    else
        local filter = states.espFilterDropdown or {}
        for _, plr in ipairs(G.Services.Players:GetPlayers()) do
            if plr ~= player then
                local char = plr.Character
                local head = char and char:FindFirstChild("Head")
                if head then
                    local bb = ESPObjects.Players[plr]
                    if not bb or bb.Parent ~= head then
                        if bb then bb:Destroy() end
                        bb = create("BillboardGui", {
                            Name = "HubPlayerESP",
                            Adornee = head,
                            Size = G.Math.ud2(0, 190, 0, 52),
                            StudsOffset = G.Math.v3(0, 3.2, 0),
                            AlwaysOnTop = true,
                            Parent = head
                        }, {
                            create("TextLabel", {
                                Name = "Info",
                                Size = G.Math.ud2(1, 0, 1, 0),
                                BackgroundTransparency = 1,
                                Font = Enum.Font.GothamBold,
                                TextSize = 11,
                                TextColor3 = THEME.AccentGlow,
                                TextStrokeTransparency = 0.2
                            })
                        })
                        ESPObjects.Players[plr] = bb
                    end

                    local infoLbl = bb:FindFirstChild("Info")
                    if infoLbl then
                        local topParts = {}
                        local bottomParts = {}

                        if filter.espOptName ~= false then
                            table.insert(topParts, plr.Name)
                        end
                        if filter.espOptDist ~= false then
                            local myRoot = GetRootPart()
                            local dist = myRoot and G.Math.floor((head.Position - myRoot.Position).Magnitude) or 0
                            table.insert(topParts, string.format("[%dm]", dist))
                        end
                        if filter.espOptCash ~= false then
                            table.insert(bottomParts, "💎 " .. FormatNumber(GetRawMoney(plr)))
                        end
                        if filter.espOptTeam ~= false then
                            local pMoneyObj = GetPlayerMoneyObj(plr)
                            local teamName = (pMoneyObj and pMoneyObj:FindFirstChild("TeamName") and pMoneyObj.TeamName.Value) or "No Tycoon"
                            table.insert(bottomParts, teamName)
                        end

                        local line1 = table.concat(topParts, " ")
                        local line2 = table.concat(bottomParts, " | ")
                        if line1 ~= "" and line2 ~= "" then
                            infoLbl.Text = line1 .. "\n" .. line2
                        else
                            infoLbl.Text = line1 .. line2
                        end
                    end
                end
            end
        end
    end

    if not states.crateESP then
        if next(ESPObjects.Crates) ~= nil then
            ClearCrateESP()
        end
    elseif CrateParent then
        for crate, bb in pairs(ESPObjects.Crates) do
            if not crate or not crate.Parent then
                if bb then bb:Destroy() end
                ESPObjects.Crates[crate] = nil
            end
        end

        for _, crate in ipairs(CrateParent:GetChildren()) do
            if crate:IsA("BasePart") then
                local bb = ESPObjects.Crates[crate]
                if not bb or bb.Parent ~= crate then
                    bb = create("BillboardGui", {
                        Name = "HubCrateESP",
                        Adornee = crate,
                        Size = G.Math.ud2(0, 140, 0, 36),
                        StudsOffset = G.Math.v3(0, 2.5, 0),
                        AlwaysOnTop = true,
                        Parent = crate
                    }, {
                        create("TextLabel", {
                            Name = "Info",
                            Size = G.Math.ud2(1, 0, 1, 0),
                            BackgroundTransparency = 1,
                            Font = Enum.Font.GothamBold,
                            TextSize = 11,
                            TextColor3 = THEME.Warning,
                            TextStrokeTransparency = 0.15
                        })
                    })
                    ESPObjects.Crates[crate] = bb
                end

                local infoLbl = bb:FindFirstChild("Info")
                if infoLbl then
                    local myRoot = GetRootPart()
                    local dist = myRoot and G.Math.floor((crate.Position - myRoot.Position).Magnitude) or 0
                    infoLbl.Text = string.format("📦 CASH CRATE\n[%dm]", dist)
                end
            end
        end
    end
end

-- ====================================================================
--                  MAIN HUB INTERFACE COMPONENT
-- ====================================================================
local function BuildHubUI()
    local S = {
        Runtime = { running = true, connections = {} },
        Pages = {},
        TabBtns = {},
        currentActiveTabBtn = nil,
        registeredSearchElements = {},
        registeredRows = {},
        localizedLabels = {},
        localizedDividers = {},
        localizedPlaceholders = {},
        UI_STORAGE = {}
    }

    S.ScreenGui = create("ScreenGui", {
        Name = "CleanHub_BW_Main",
        Parent = getGuiParent(),
        ResetOnSpawn = false,
        IgnoreGuiInset = true
    })

    local vp = Camera.ViewportSize
    local initialWidth = G.Math.clamp(vp.X * 0.46, 440, 580)
    local initialHeight = G.Math.clamp(vp.Y * 0.56, 310, 420)

    S.MainFrame = create("Frame", {
        Name = "MainFrame",
        Size = G.Math.ud2(0, initialWidth, 0, initialHeight),
        Position = G.Math.ud2(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = THEME.MainBg,
        Active = true,
        ClipsDescendants = true,
        Parent = S.ScreenGui
    }, {
        cCorner(12),
        create("UISizeConstraint", {MinSize = Vector2.new(380, 260), MaxSize = Vector2.new(840, 600)})
    })

    local mainFrameStroke = cStroke(G.Math.rgb(255, 255, 255), 1.5, S.MainFrame)
    attachRotatingGradient(mainFrameStroke, 4.5)

    S.MainScale = create("UIScale", {Scale = 1, Parent = S.MainFrame})

    S.TopBar = create("Frame", {
        Name = "TopBar",
        Size = G.Math.ud2(1, 0, 0, 36),
        BackgroundColor3 = THEME.SidebarBg,
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Parent = S.MainFrame
    }, {
        create("TextLabel", {
            Size = G.Math.ud2(0, 260, 1, 0),
            Position = G.Math.ud2(0, 14, 0, 0),
            BackgroundTransparency = 1,
            Text = "MONOCHROME HUB // TYCOON SUITE",
            TextColor3 = THEME.TextPrimary,
            Font = Enum.Font.GothamBlack,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left
        })
    })

    local topDivider = create("Frame", {
        Name = "BottomBorder",
        Size = G.Math.ud2(1, 0, 0, 1),
        Position = G.Math.ud2(0, 0, 1, -1),
        BackgroundColor3 = G.Math.rgb(255, 255, 255),
        BorderSizePixel = 0,
        Parent = S.TopBar
    })
    attachRotatingGradient(topDivider, 3.8)

    makeDraggable(S.TopBar, S.MainFrame)

    S.closeBtn = create("TextButton", {
        Name = "CloseBtn",
        Size = G.Math.ud2(0, 24, 0, 24),
        Position = G.Math.ud2(1, -30, 0.5, -12),
        BackgroundColor3 = THEME.CardBgBottom,
        Text = "X",
        TextColor3 = THEME.TextSecondary,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        AutoButtonColor = false,
        Parent = S.TopBar
    }, { cCorner(6), cStroke(THEME.CardBorder, 1) })

    S.minBtn = create("TextButton", {
        Name = "MinBtn",
        Size = G.Math.ud2(0, 24, 0, 24),
        Position = G.Math.ud2(1, -58, 0.5, -12),
        BackgroundColor3 = THEME.CardBgBottom,
        Text = "-",
        TextColor3 = THEME.TextSecondary,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        AutoButtonColor = false,
        Parent = S.TopBar
    }, { cCorner(6), cStroke(THEME.CardBorder, 1) })

    S.closeBtn.MouseEnter:Connect(function()
        G.Services.TweenService:Create(S.closeBtn, G.Math.tw(0.15), {BackgroundColor3 = THEME.Danger, TextColor3 = G.Math.rgb(255, 255, 255)}):Play()
    end)
    S.closeBtn.MouseLeave:Connect(function()
        G.Services.TweenService:Create(S.closeBtn, G.Math.tw(0.15), {BackgroundColor3 = THEME.CardBgBottom, TextColor3 = THEME.TextSecondary}):Play()
    end)

    S.minBtn.MouseEnter:Connect(function()
        G.Services.TweenService:Create(S.minBtn, G.Math.tw(0.15), {BackgroundColor3 = THEME.CardBgTop, TextColor3 = THEME.TextPrimary}):Play()
    end)
    S.minBtn.MouseLeave:Connect(function()
        G.Services.TweenService:Create(S.minBtn, G.Math.tw(0.15), {BackgroundColor3 = THEME.CardBgBottom, TextColor3 = THEME.TextSecondary}):Play()
    end)

    S.ResizeGrip = create("ImageButton", {
        Name = "ResizeCorner",
        Size = G.Math.ud2(0, 18, 0, 18),
        Position = G.Math.ud2(1, 0, 1, 0),
        AnchorPoint = Vector2.new(1, 1),
        BackgroundTransparency = 1,
        Image = "rbxassetid://5854832560",
        ImageColor3 = THEME.TextSecondary,
        ImageTransparency = 0.4,
        ZIndex = 25,
        Parent = S.MainFrame
    })

    local isResizing = false
    local resizeStartPos = Vector2.new(0, 0)
    local resizeStartSize = Vector2.new(S.MainFrame.AbsoluteSize.X, S.MainFrame.AbsoluteSize.Y)

    S.ResizeGrip.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isResizing = true
            resizeStartPos = Vector2.new(input.Position.X, input.Position.Y)
            resizeStartSize = Vector2.new(S.MainFrame.AbsoluteSize.X, S.MainFrame.AbsoluteSize.Y)
            G.Services.TweenService:Create(S.ResizeGrip, G.Math.tw(0.1), {ImageColor3 = THEME.AccentGlow, ImageTransparency = 0}):Play()
        end
    end)

    S.Runtime.connections[#S.Runtime.connections + 1] = G.Services.UserInputService.InputChanged:Connect(function(input)
        if isResizing and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = Vector2.new(input.Position.X, input.Position.Y) - resizeStartPos
            S.MainFrame.Size = G.Math.ud2(0, G.Math.clamp(resizeStartSize.X + delta.X, 380, 840), 0, G.Math.clamp(resizeStartSize.Y + delta.Y, 260, 600))
        end
    end)

    S.Runtime.connections[#S.Runtime.connections + 1] = G.Services.UserInputService.InputEnded:Connect(function(input)
        if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and isResizing then
            isResizing = false
            G.Services.TweenService:Create(S.ResizeGrip, G.Math.tw(0.2), {ImageColor3 = THEME.TextSecondary, ImageTransparency = 0.4}):Play()
        end
    end)

    S.Sidebar = create("Frame", {
        Name = "Sidebar",
        Size = G.Math.ud2(0, 114, 1, -36),
        Position = G.Math.ud2(0, 0, 0, 36),
        BackgroundColor3 = THEME.SidebarBg,
        BorderSizePixel = 0,
        ZIndex = 5,
        Parent = S.MainFrame
    }, {
        create("Frame", {Name = "RightLine", Size = G.Math.ud2(0, 1, 1, 0), Position = G.Math.ud2(1, -1, 0, 0), BackgroundColor3 = THEME.CardBorder, BorderSizePixel = 0})
    })

    S.SidebarContent = create("ScrollingFrame", {
        Name = "ButtonContainer",
        Size = G.Math.ud2(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = THEME.CardBorderHover,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = G.Math.ud2(0, 0, 0, 0),
        ZIndex = 6,
        Parent = S.Sidebar
    }, {
        create("UIPadding", {PaddingTop = G.Math.ud(0, 8), PaddingBottom = G.Math.ud(0, 8), PaddingLeft = G.Math.ud(0, 6), PaddingRight = G.Math.ud(0, 6)}),
        create("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = G.Math.ud(0, 5), HorizontalAlignment = Enum.HorizontalAlignment.Center})
    })

    S.Content = create("Frame", {
        Name = "Content",
        Size = G.Math.ud2(1, -114, 1, -36),
        Position = G.Math.ud2(0, 114, 0, 36),
        BackgroundTransparency = 1,
        ZIndex = 5,
        Parent = S.MainFrame
    })

    S.SearchContainer = create("Frame", {
        Name = "SearchBarFrame",
        Size = G.Math.ud2(1, -16, 0, 28),
        Position = G.Math.ud2(0, 8, 0, 6),
        BackgroundColor3 = THEME.CardBgBottom,
        ZIndex = 6,
        Parent = S.Content
    }, {
        cCorner(6),
        cStroke(THEME.CardBorder, 1),
        create("ImageLabel", {
            Size = G.Math.ud2(0, 12, 0, 12),
            Position = G.Math.ud2(0, 8, 0.5, -6),
            BackgroundTransparency = 1,
            Image = "rbxassetid://3926305904",
            ImageRectOffset = Vector2.new(964, 324),
            ImageRectSize = Vector2.new(36, 36),
            ImageColor3 = THEME.TextSecondary
        })
    })

    S.SearchBox = create("TextBox", {
        Size = G.Math.ud2(1, -50, 1, 0),
        Position = G.Math.ud2(0, 26, 0, 0),
        BackgroundTransparency = 1,
        PlaceholderText = getText("searchPlaceholder"),
        Text = "",
        TextColor3 = THEME.TextPrimary,
        PlaceholderColor3 = THEME.TextSecondary,
        Font = Enum.Font.GothamMedium,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        ZIndex = 7,
        Parent = S.SearchContainer
    })

    S.SearchClearBtn = create("TextButton", {
        Name = "ClearSearch",
        Size = G.Math.ud2(0, 18, 0, 18),
        Position = G.Math.ud2(1, -22, 0.5, -9),
        BackgroundTransparency = 1,
        Text = "X",
        TextColor3 = THEME.TextSecondary,
        Font = Enum.Font.GothamBold,
        TextSize = 9,
        Visible = false,
        ZIndex = 8,
        Parent = S.SearchContainer
    })
    S.SearchClearBtn.MouseButton1Click:Connect(function()
        S.SearchBox.Text = ""
        S.applySearchFilter("")
    end)

    S.MiniButton = create("TextButton", {
        Size = G.Math.ud2(0, 42, 0, 42),
        Position = G.Math.ud2(0, 16, 0.5, -21),
        BackgroundColor3 = THEME.MainBg,
        Text = "",
        Visible = false,
        ZIndex = 80,
        Parent = S.ScreenGui
    }, {
        cCorner(12),
        create("ImageLabel", {
            Name = "GearIcon",
            Size = G.Math.ud2(0, 22, 0, 22),
            Position = G.Math.ud2(0.5, -11, 0.5, -11),
            BackgroundTransparency = 1,
            Image = "rbxassetid://3926307971",
            ImageRectOffset = Vector2.new(324, 124),
            ImageRectSize = Vector2.new(36, 36),
            ImageColor3 = THEME.AccentGlow,
            ZIndex = 81
        })
    })
    local miniStroke = cStroke(G.Math.rgb(255, 255, 255), 1.5, S.MiniButton)
    attachRotatingGradient(miniStroke, 3.2)
    makeDraggable(S.MiniButton)

    S.wmFrame = create("Frame", {
        Name = "Watermark",
        Size = G.Math.ud2(0, 230, 0, 24),
        Position = G.Math.ud2(0.5, -115, 0, 8),
        BackgroundColor3 = THEME.SidebarBg,
        BackgroundTransparency = 0.15,
        Visible = states.watermark,
        Parent = S.ScreenGui
    }, {
        cCorner(12),
        create("TextLabel", {
            Name = "StatsTxt",
            Size = G.Math.ud2(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Text = "HUB  |  FPS: 60  |  Ping: 0ms",
            TextColor3 = THEME.TextPrimary,
            Font = Enum.Font.GothamBold,
            TextSize = 10
        })
    })
    local wmStroke = cStroke(G.Math.rgb(255, 255, 255), 1.2, S.wmFrame)
    attachRotatingGradient(wmStroke, 4.0)
    makeDraggable(S.wmFrame)

    -- Exit Confirmation Modal
    S.ModalOverlay = create("Frame", {
        Name = "ModalOverlay",
        Size = G.Math.ud2(1, 0, 1, 0),
        BackgroundColor3 = G.Math.rgb(0, 0, 0),
        BackgroundTransparency = 1,
        Visible = false,
        ZIndex = 50,
        Parent = S.MainFrame
    }, { cCorner(12) })

    S.ModalCard = create("Frame", {
        Name = "ModalCard",
        Size = G.Math.ud2(0, 270, 0, 135),
        Position = G.Math.ud2(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = THEME.SidebarBg,
        ZIndex = 51,
        Parent = S.ModalOverlay
    }, {
        cCorner(10),
        cStroke(THEME.CardBorderHover, 1.5),
        create("TextLabel", {
            Name = "Title",
            Size = G.Math.ud2(1, -20, 0, 22),
            Position = G.Math.ud2(0, 10, 0, 12),
            BackgroundTransparency = 1,
            Text = getText("modalCloseTitle"),
            TextColor3 = THEME.TextPrimary,
            Font = Enum.Font.GothamBlack,
            TextSize = 12,
            ZIndex = 52
        }),
        create("TextLabel", {
            Name = "Desc",
            Size = G.Math.ud2(1, -24, 0, 36),
            Position = G.Math.ud2(0, 12, 0, 36),
            BackgroundTransparency = 1,
            Text = getText("modalCloseDesc"),
            TextColor3 = THEME.TextSecondary,
            Font = Enum.Font.GothamMedium,
            TextSize = 10,
            TextWrapped = true,
            ZIndex = 52
        })
    })

    S.ModalBtnRow = create("Frame", {
        Size = G.Math.ud2(1, -24, 0, 30),
        Position = G.Math.ud2(0, 12, 1, -40),
        BackgroundTransparency = 1,
        ZIndex = 52,
        Parent = S.ModalCard
    }, {
        create("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = G.Math.ud(0.06, 0), HorizontalAlignment = Enum.HorizontalAlignment.Center})
    })

    S.modalBtnCancel = create("TextButton", {
        Size = G.Math.ud2(0.47, 0, 1, 0),
        BackgroundColor3 = THEME.CardBgBottom,
        Text = getText("modalBtnCancel"),
        TextColor3 = THEME.TextPrimary,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        ZIndex = 53,
        Parent = S.ModalBtnRow
    }, { cCorner(6), cStroke(THEME.CardBorder, 1) })

    S.modalBtnConfirm = create("TextButton", {
        Size = G.Math.ud2(0.47, 0, 1, 0),
        BackgroundColor3 = THEME.Danger,
        Text = getText("modalBtnConfirm"),
        TextColor3 = G.Math.rgb(255, 255, 255),
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        ZIndex = 53,
        Parent = S.ModalBtnRow
    }, { cCorner(6) })

    local function CleanupAllGameplayEffects()
        ClearPlayerESP()
        ClearCrateESP()
        UpdateHitboxes(true)
        local root = GetRootPart()
        if root then
            local bv = root:FindFirstChild("HubFlyBV")
            local bg = root:FindFirstChild("HubFlyBG")
            if bv then bv:Destroy() end
            if bg then bg:Destroy() end
        end
        G.Services.Lighting.Brightness = DefaultLighting.Brightness
        G.Services.Lighting.ClockTime = DefaultLighting.ClockTime
        G.Services.Lighting.FogEnd = DefaultLighting.FogEnd
        G.Services.Lighting.GlobalShadows = DefaultLighting.GlobalShadows
        G.Services.Lighting.Ambient = DefaultLighting.Ambient
        G.Services.Lighting.OutdoorAmbient = DefaultLighting.OutdoorAmbient
    end

    S.showCloseConfirmation = function(show)
        if show then
            S.ModalOverlay.Visible = true
            S.ModalCard.Size = G.Math.ud2(0, 240, 0, 120)
            G.Services.TweenService:Create(S.ModalOverlay, G.Math.tw(0.2), {BackgroundTransparency = 0.4}):Play()
            G.Services.TweenService:Create(S.ModalCard, G.Math.tw(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = G.Math.ud2(0, 270, 0, 135)}):Play()
        else
            local t = G.Services.TweenService:Create(S.ModalOverlay, G.Math.tw(0.18), {BackgroundTransparency = 1})
            G.Services.TweenService:Create(S.ModalCard, G.Math.tw(0.18), {Size = G.Math.ud2(0, 240, 0, 120)}):Play()
            t:Play()
            t.Completed:Connect(function()
                if S.ModalOverlay.BackgroundTransparency >= 0.99 then
                    S.ModalOverlay.Visible = false
                end
            end)
        end
    end

    S.closeBtn.MouseButton1Click:Connect(function() S.showCloseConfirmation(true) end)
    S.modalBtnCancel.MouseButton1Click:Connect(function() S.showCloseConfirmation(false) end)
    S.modalBtnConfirm.MouseButton1Click:Connect(function()
        S.Runtime.running = false
        CleanupAllGameplayEffects()
        for _, c in ipairs(S.Runtime.connections) do if c.Connected then c:Disconnect() end end
        table.clear(S.Runtime.connections)
        S.ScreenGui:Destroy()
        if NotificationGui then NotificationGui:Destroy() end
        if getgenv then getgenv()._HUB_CLEAN_ACTIVE = nil end
        _G._HUB_CLEAN_ACTIVE = nil
    end)

    S.guiOpen = true
    S.setMenuOpen = function(open)
        S.guiOpen = open
        if open then
            S.MiniButton.Visible = false
            S.MainFrame.Visible = true
            setSmartFade(S.MainFrame, false)
            S.MainScale.Scale = 0.88
            G.Services.TweenService:Create(S.MainScale, G.Math.tw(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Scale = 1}):Play()
        else
            S.showCloseConfirmation(false)
            local t = G.Services.TweenService:Create(S.MainScale, G.Math.tw(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Scale = 0.85})
            setSmartFade(S.MainFrame, true)
            t:Play()
            t.Completed:Connect(function()
                if not S.guiOpen then
                    S.MainFrame.Visible = false
                    S.MiniButton.Visible = true
                    S.MiniButton.Size = G.Math.ud2(0, 34, 0, 34)
                    G.Services.TweenService:Create(S.MiniButton, G.Math.tw(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = G.Math.ud2(0, 42, 0, 42)}):Play()
                end
            end)
        end
    end

    S.minBtn.MouseButton1Click:Connect(function() S.setMenuOpen(false) end)
    S.MiniButton.MouseButton1Click:Connect(function() S.setMenuOpen(true) end)

    -- Search Filter
    S.applySearchFilter = function(query)
        query = string.lower(query or "")
        S.SearchClearBtn.Visible = (query ~= "")

        for _, item in ipairs(S.registeredSearchElements) do
            if item.container and item.container.Parent then
                if query == "" then
                    item.container.Visible = true
                else
                    local match = false
                    local mainTxt = string.lower(getText(item.key) or item.key)
                    if string.find(mainTxt, query, 1, true) ~= nil then
                        match = true
                    elseif item.subKeys then
                        for _, sk in ipairs(item.subKeys) do
                            local subTxt = string.lower(getText(sk) or sk)
                            if string.find(subTxt, query, 1, true) ~= nil then
                                match = true
                                break
                            end
                        end
                    end
                    item.container.Visible = match
                end
            end
        end

        for _, rowData in ipairs(S.registeredRows) do
            local row = rowData.frame
            if row and row.Parent then
                if query == "" then
                    row.Visible = (rowData.defaultVisible ~= false)
                else
                    local hasVisible = false
                    for _, c in ipairs(row:GetChildren()) do
                        if c:IsA("GuiObject") and not c:IsA("UIListLayout") and not c:IsA("UIPadding") and c.Visible then
                            hasVisible = true
                            break
                        end
                    end
                    row.Visible = hasVisible
                end
            end
        end
    end

    S.SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        S.applySearchFilter(S.SearchBox.Text)
    end)

    -- ====================================================================
    --                     ELEMENT CONSTRUCTORS
    -- ====================================================================
    local PAGE_NAMES = {
        Tycoon = true,
        Combat = true,
        Player = true,
        Visuals = true,
        Misc = true,
        Settings = true
    }

    S.createPage = function(internalName, tabKey)
        local page = create("ScrollingFrame", {
            Name = internalName,
            Size = G.Math.ud2(1, -16, 1, -40),
            Position = G.Math.ud2(0, 8, 0, 38),
            BackgroundTransparency = 1,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = THEME.CardBorderHover,
            Visible = false,
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            CanvasSize = G.Math.ud2(0, 0, 0, 0),
            ZIndex = 6,
            Parent = S.Content
        }, {
            create("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = G.Math.ud(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Center}),
            create("UIPadding", {PaddingTop = G.Math.ud(0, 3), PaddingBottom = G.Math.ud(0, 12)})
        })
        S.Pages[internalName] = page

        local btn = create("TextButton", {
            Size = G.Math.ud2(1, 0, 0, 30),
            BackgroundColor3 = THEME.CardBgBottom,
            BackgroundTransparency = 1,
            Text = getText(tabKey),
            TextColor3 = THEME.TextSecondary,
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            TextScaled = true,
            TextWrapped = true,
            ClipsDescendants = true,
            ZIndex = 7,
            Parent = S.SidebarContent
        }, { cCorner(6), cTextConstraint(8, 10) })
        
        local activeBar = create("Frame", {
            Name = "ActiveIndicator",
            Size = G.Math.ud2(0, 3, 0.6, 0),
            Position = G.Math.ud2(0, 2, 0.2, 0),
            BackgroundColor3 = THEME.AccentGlow,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Parent = btn
        }, { cCorner(2) })

        S.TabBtns[#S.TabBtns + 1] = {instance = btn, key = tabKey, bar = activeBar}

        btn.MouseEnter:Connect(function() 
            if S.currentActiveTabBtn ~= btn then 
                G.Services.TweenService:Create(btn, G.Math.tw(0.15), {TextColor3 = THEME.TextPrimary, BackgroundTransparency = 0.8}):Play() 
            end 
        end)
        btn.MouseLeave:Connect(function() 
            if S.currentActiveTabBtn ~= btn then 
                G.Services.TweenService:Create(btn, G.Math.tw(0.15), {TextColor3 = THEME.TextSecondary, BackgroundTransparency = 1}):Play() 
            end 
        end)
        btn.MouseButton1Click:Connect(function()
            S.currentActiveTabBtn = btn
            for _, p in pairs(S.Pages) do p.Visible = false end
            for _, b in pairs(S.TabBtns) do
                if b.instance ~= btn then
                    G.Services.TweenService:Create(b.instance, G.Math.tw(0.2), {TextColor3 = THEME.TextSecondary, BackgroundTransparency = 1}):Play()
                    G.Services.TweenService:Create(b.bar, G.Math.tw(0.2), {BackgroundTransparency = 1}):Play()
                end
            end
            page.Visible = true
            G.Services.TweenService:Create(btn, G.Math.tw(0.2), {TextColor3 = THEME.TextPrimary, BackgroundColor3 = THEME.CardBgBottom, BackgroundTransparency = 0}):Play()
            G.Services.TweenService:Create(activeBar, G.Math.tw(0.2), {BackgroundTransparency = 0}):Play()
        end)

        return page
    end

    S.createDivider = function(parent, keyOrText, order)
        local lbl = create("TextLabel", {
            Size = G.Math.ud2(0.98, 0, 0, 18),
            BackgroundTransparency = 1,
            Text = "— " .. string.upper(getText(keyOrText)) .. " —",
            TextColor3 = THEME.TextSecondary,
            Font = Enum.Font.GothamBold,
            TextSize = 9,
            LayoutOrder = order or 0,
            TextXAlignment = Enum.TextXAlignment.Center,
            ZIndex = 7,
            Parent = parent
        })
        S.localizedDividers[#S.localizedDividers + 1] = {instance = lbl, key = keyOrText}
        return lbl
    end

    S.createInfoBox = function(parent, initialText, order)
        local box = create("Frame", {
            Size = G.Math.ud2(0.98, 0, 0, 56),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = G.Math.rgb(255, 255, 255),
            LayoutOrder = order or 0,
            ZIndex = 7,
            Parent = parent
        }, {
            cCorner(6),
            cStroke(THEME.CardBorder, 1),
            create("UIPadding", {
                PaddingTop = G.Math.ud(0, 7),
                PaddingBottom = G.Math.ud(0, 7),
                PaddingLeft = G.Math.ud(0, 10),
                PaddingRight = G.Math.ud(0, 10)
            })
        })
        addSoftCardGradient(box)

        local lbl = create("TextLabel", {
            Size = G.Math.ud2(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamMedium,
            TextSize = 10,
            TextColor3 = THEME.TextPrimary,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
            TextWrapped = true,
            RichText = true,
            Text = initialText or "",
            ZIndex = 8,
            Parent = box
        })

        return lbl, box
    end

    local function updateRowChildren(row, childHeight)
        if not row then return end
        local children = {}
        for _, child in ipairs(row:GetChildren()) do
            if child:IsA("GuiObject") and not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
                table.insert(children, child)
            end
        end
        local n = #children
        if n == 0 then return end
        local gap = 6
        local h = childHeight or row.Size.Y.Offset
        if h <= 0 then h = 34 end
        for _, child in ipairs(children) do
            child.Size = G.Math.ud2(1 / n, -math.floor(((n - 1) * gap) / n), 0, h)
        end
    end

    S.createRow = function(parent, height, order)
        height = height or 34
        local row = create("Frame", {
            Name = "Row",
            Size = G.Math.ud2(0.98, 0, 0, height),
            BackgroundTransparency = 1,
            LayoutOrder = order or 0,
            ZIndex = 7,
            Parent = parent
        }, {
            create("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                Padding = G.Math.ud(0, 6),
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder
            })
        })
        S.registeredRows[#S.registeredRows + 1] = {frame = row, defaultVisible = true, height = height}
        return row
    end

    S.createToggle = function(parent, key, cb, order)
        local isInsideRow = (parent:IsA("Frame") and not PAGE_NAMES[parent.Name])
        local isOn = (states[key] == true)

        local btn = create("TextButton", {
            Name = "Toggle_" .. key,
            Size = isInsideRow and G.Math.ud2(0.48, 0, 0, 34) or G.Math.ud2(0.98, 0, 0, 34),
            BackgroundColor3 = G.Math.rgb(255, 255, 255),
            AutoButtonColor = false,
            Text = "",
            LayoutOrder = order or 0,
            ClipsDescendants = true,
            ZIndex = 7,
            Parent = parent
        }, { cCorner(6) })

        local stroke = cStroke(THEME.CardBorder, 1, btn)
        local grad = addSoftCardGradient(btn)

        local label = create("TextLabel", {
            Name = "BtnLabel",
            Size = G.Math.ud2(1, -52, 1, -4),
            Position = G.Math.ud2(0, 10, 0, 2),
            BackgroundTransparency = 1,
            Text = getText(key),
            TextColor3 = THEME.TextPrimary,
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            TextScaled = true,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            ZIndex = 8,
            Parent = btn
        }, { cTextConstraint(8, 10) })

        local switchTrack = create("Frame", {
            Name = "Track",
            Size = G.Math.ud2(0, 32, 0, 18),
            Position = G.Math.ud2(1, -40, 0.5, -9),
            BackgroundColor3 = isOn and THEME.AccentGlow or THEME.SidebarBg,
            ZIndex = 8,
            Parent = btn
        }, { cCorner(9), cStroke(isOn and THEME.AccentGlow or THEME.CardBorder, 1) })

        local switchDot = create("Frame", {
            Name = "Dot",
            Size = G.Math.ud2(0, 12, 0, 12),
            Position = isOn and G.Math.ud2(1, -15, 0.5, -6) or G.Math.ud2(0, 3, 0.5, -6),
            BackgroundColor3 = isOn and THEME.MainBg or THEME.TextSecondary,
            ZIndex = 9,
            Parent = switchTrack
        }, { cCorner(6) })

        local trackStroke = switchTrack:FindFirstChildOfClass("UIStroke")

        local function updateVisual(state)
            G.Services.TweenService:Create(switchTrack, G.Math.tw(0.2), {
                BackgroundColor3 = state and THEME.AccentGlow or THEME.SidebarBg
            }):Play()
            if trackStroke then
                G.Services.TweenService:Create(trackStroke, G.Math.tw(0.2), {
                    Color = state and THEME.AccentGlow or THEME.CardBorder
                }):Play()
            end
            G.Services.TweenService:Create(switchDot, G.Math.tw(0.2, Enum.EasingStyle.Quart), {
                Position = state and G.Math.ud2(1, -15, 0.5, -6) or G.Math.ud2(0, 3, 0.5, -6),
                BackgroundColor3 = state and THEME.MainBg or THEME.TextSecondary
            }):Play()
        end

        btn.MouseEnter:Connect(function()
            G.Services.TweenService:Create(stroke, G.Math.tw(0.15), {Color = THEME.CardBorderHover}):Play()
            grad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, THEME.CardBgHoverTop),
                ColorSequenceKeypoint.new(1, THEME.CardBgHoverBottom)
            })
        end)
        btn.MouseLeave:Connect(function()
            G.Services.TweenService:Create(stroke, G.Math.tw(0.15), {Color = THEME.CardBorder}):Play()
            grad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, THEME.CardBgTop),
                ColorSequenceKeypoint.new(1, THEME.CardBgBottom)
            })
        end)

        S.UI_STORAGE[key] = S.UI_STORAGE[key] or {}
        table.insert(S.UI_STORAGE[key], {type = "toggle", track = switchTrack, dot = switchDot, label = label, update = updateVisual, callback = cb})
        S.registeredSearchElements[#S.registeredSearchElements + 1] = {container = btn, key = key}

        btn.MouseButton1Click:Connect(function()
            states[key] = not states[key]
            updateVisual(states[key])
            if cb then cb(states[key]) end
        end)

        return btn
    end

    S.createSlider = function(parent, min, max, default, key, step, cb, order)
        step = step or 1
        states[key] = G.Math.clamp(default or min, min, max)

        local cont = create("Frame", {
            Name = "Slider_" .. key,
            Size = G.Math.ud2(0.98, 0, 0, 44),
            BackgroundColor3 = G.Math.rgb(255, 255, 255),
            LayoutOrder = order or 0,
            ClipsDescendants = true,
            ZIndex = 7,
            Parent = parent
        }, { cCorner(6) })

        cStroke(THEME.CardBorder, 1, cont)
        addSoftCardGradient(cont)

        local lbl = create("TextLabel", {
            Name = "Title",
            Size = G.Math.ud2(1, -70, 0, 20),
            Position = G.Math.ud2(0, 10, 0, 3),
            BackgroundTransparency = 1,
            Text = getText(key),
            TextColor3 = THEME.TextPrimary,
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            TextScaled = true,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            ZIndex = 8,
            Parent = cont
        }, { cTextConstraint(8, 10) })

        local valBox = create("TextBox", {
            Name = "ValueInput",
            Size = G.Math.ud2(0, 52, 0, 18),
            Position = G.Math.ud2(1, -60, 0, 4),
            BackgroundColor3 = THEME.SidebarBg,
            Text = tostring(states[key]),
            TextColor3 = THEME.TextPrimary,
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            ClearTextOnFocus = false,
            ZIndex = 8,
            Parent = cont
        }, { cCorner(5), cStroke(THEME.CardBorder, 1) })

        local slideHitbox = create("TextButton", {
            Name = "TrackHitbox",
            Size = G.Math.ud2(1, -20, 0, 18),
            Position = G.Math.ud2(0, 10, 0, 22),
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 9,
            Parent = cont
        })

        local slide = create("Frame", {
            Name = "Track",
            Size = G.Math.ud2(1, 0, 0, 5),
            Position = G.Math.ud2(0, 0, 0.5, -2),
            BackgroundColor3 = THEME.SidebarBg,
            ZIndex = 8,
            Parent = slideHitbox
        }, { cCorner(3) })

        local fillPct = G.Math.clamp((states[key] - min) / (max - min), 0, 1)
        local fill = create("Frame", {
            Name = "Fill",
            Size = G.Math.ud2(fillPct, 0, 1, 0),
            BackgroundColor3 = THEME.AccentGlow,
            ZIndex = 9,
            Parent = slide
        }, { cCorner(3) })

        create("Frame", {
            Name = "Thumb",
            Size = G.Math.ud2(0, 10, 0, 10),
            Position = G.Math.ud2(1, -5, 0.5, -5),
            BackgroundColor3 = THEME.TextPrimary,
            ZIndex = 10,
            Parent = fill
        }, { cCorner(5), cStroke(THEME.CardBorderHover, 1) })

        local function setParentScrollDisabled(disabled)
            local p = cont.Parent
            while p do
                if p:IsA("ScrollingFrame") then
                    p.ScrollingEnabled = not disabled
                end
                p = p.Parent
            end
        end

        local function applyVal(val, updateBox)
            val = G.Math.clamp(val, min, max)
            if step > 0 then val = G.Math.floor((val / step) + 0.5) * step end
            states[key] = val
            local pct = G.Math.clamp((val - min) / (max - min), 0, 1)
            G.Services.TweenService:Create(fill, G.Math.tw(0.08), {Size = G.Math.ud2(pct, 0, 1, 0)}):Play()
            if updateBox then valBox.Text = tostring(val) end
            if cb then cb(val) end
        end

        valBox.FocusLost:Connect(function()
            local num = tonumber(valBox.Text)
            if num then applyVal(num, true) else valBox.Text = tostring(states[key]) end
        end)

        local dragging = false
        slideHitbox.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                setParentScrollDisabled(true)
                local percent = G.Math.clamp((input.Position.X - slide.AbsolutePosition.X) / slide.AbsoluteSize.X, 0, 1)
                applyVal(min + (max - min) * percent, true)
            end
        end)

        G.Services.UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                if dragging then
                    dragging = false
                    setParentScrollDisabled(false)
                end
            end
        end)

        G.Services.UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local percent = G.Math.clamp((input.Position.X - slide.AbsolutePosition.X) / slide.AbsoluteSize.X, 0, 1)
                applyVal(min + (max - min) * percent, true)
            end
        end)

        S.UI_STORAGE[key] = S.UI_STORAGE[key] or {}
        table.insert(S.UI_STORAGE[key], {type = "slider", fill = fill, box = valBox, label = lbl, apply = applyVal})
        S.registeredSearchElements[#S.registeredSearchElements + 1] = {container = cont, key = key}

        return cont
    end

    S.createActionButton = function(parent, key, cb, order)
        local isInsideRow = (parent:IsA("Frame") and not PAGE_NAMES[parent.Name])
        
        local btn = create("TextButton", {
            Name = "Action_" .. key,
            Size = isInsideRow and G.Math.ud2(0.48, 0, 0, 34) or G.Math.ud2(0.98, 0, 0, 34),
            Text = "",
            BackgroundColor3 = G.Math.rgb(255, 255, 255),
            AutoButtonColor = false,
            LayoutOrder = order or 0,
            ClipsDescendants = true,
            ZIndex = 7,
            Parent = parent
        }, { cCorner(6) })

        local stroke = cStroke(THEME.CardBorder, 1, btn)
        local grad = addSoftCardGradient(btn)

        local label = create("TextLabel", {
            Name = "BtnLabel",
            Size = G.Math.ud2(1, -14, 1, -4),
            Position = G.Math.ud2(0, 7, 0, 2),
            BackgroundTransparency = 1,
            Text = getText(key),
            TextColor3 = THEME.TextPrimary,
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            TextScaled = true,
            TextWrapped = true,
            ZIndex = 8,
            Parent = btn
        }, { cTextConstraint(8, 10) })

        S.localizedLabels[#S.localizedLabels + 1] = {instance = label, key = key}
        S.registeredSearchElements[#S.registeredSearchElements + 1] = {container = btn, key = key}

        btn.MouseEnter:Connect(function()
            G.Services.TweenService:Create(stroke, G.Math.tw(0.15), {Color = THEME.CardBorderHover}):Play()
            grad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, THEME.CardBgHoverTop),
                ColorSequenceKeypoint.new(1, THEME.CardBgHoverBottom)
            })
        end)
        btn.MouseLeave:Connect(function()
            G.Services.TweenService:Create(stroke, G.Math.tw(0.15), {Color = THEME.CardBorder}):Play()
            grad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, THEME.CardBgTop),
                ColorSequenceKeypoint.new(1, THEME.CardBgBottom)
            })
        end)

        btn.MouseButton1Click:Connect(function()
            G.Services.TweenService:Create(stroke, G.Math.tw(0.08), {Color = THEME.AccentGlow}):Play()
            task.delay(0.1, function()
                G.Services.TweenService:Create(stroke, G.Math.tw(0.15), {Color = THEME.CardBorderHover}):Play()
            end)
            if cb then cb() end
        end)

        return btn
    end

    -- Monochrome Text Input + Action Button Row
    S.createTextInputAction = function(parent, placeholderKey, btnKey, order, cb)
        local cont = create("Frame", {
            Name = "InputAction_" .. btnKey,
            Size = G.Math.ud2(0.98, 0, 0, 36),
            BackgroundColor3 = G.Math.rgb(255, 255, 255),
            LayoutOrder = order or 0,
            ClipsDescendants = true,
            ZIndex = 7,
            Parent = parent
        }, { cCorner(6) })

        cStroke(THEME.CardBorder, 1, cont)
        addSoftCardGradient(cont)

        local box = create("TextBox", {
            Size = G.Math.ud2(1, -112, 0, 24),
            Position = G.Math.ud2(0, 8, 0.5, -12),
            BackgroundColor3 = THEME.SidebarBg,
            PlaceholderText = getText(placeholderKey),
            PlaceholderColor3 = THEME.TextSecondary,
            Text = "",
            TextColor3 = THEME.TextPrimary,
            Font = Enum.Font.GothamMedium,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
            ClearTextOnFocus = false,
            ZIndex = 8,
            Parent = cont
        }, {
            cCorner(5),
            cStroke(THEME.CardBorder, 1),
            create("UIPadding", {PaddingLeft = G.Math.ud(0, 8), PaddingRight = G.Math.ud(0, 6)})
        })

        local actBtn = create("TextButton", {
            Size = G.Math.ud2(0, 92, 0, 24),
            Position = G.Math.ud2(1, -100, 0.5, -12),
            BackgroundColor3 = THEME.CardBgHoverTop,
            Text = getText(btnKey),
            TextColor3 = THEME.TextPrimary,
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            AutoButtonColor = false,
            ZIndex = 8,
            Parent = cont
        }, {
            cCorner(5),
            cStroke(THEME.CardBorderHover, 1)
        })

        S.localizedPlaceholders[#S.localizedPlaceholders + 1] = {instance = box, key = placeholderKey}
        S.localizedLabels[#S.localizedLabels + 1] = {instance = actBtn, key = btnKey}
        S.registeredSearchElements[#S.registeredSearchElements + 1] = {container = cont, key = btnKey, subKeys = {placeholderKey}}

        actBtn.MouseButton1Click:Connect(function()
            if cb then cb(box.Text, box) end
        end)

        return cont, box, actBtn
    end

    -- Multi-Select Dropdown
    S.createDropdown = function(parent, key, items, cb)
        states[key] = states[key] or {}
        local isOpen = false
        local itemRecords = {}
        local subKeysList = {}

        local cont = create("Frame", {
            Name = "Dropdown_" .. key,
            Size = G.Math.ud2(0.98, 0, 0, 36),
            BackgroundColor3 = G.Math.rgb(255, 255, 255),
            ClipsDescendants = true,
            ZIndex = 7,
            Parent = parent
        }, { cCorner(6) })

        cStroke(THEME.CardBorder, 1, cont)
        addSoftCardGradient(cont)

        local headerBtn = create("TextButton", {
            Name = "Header",
            Size = G.Math.ud2(1, 0, 0, 36),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ClipsDescendants = true,
            ZIndex = 8,
            Parent = cont
        })

        local titleLabel = create("TextLabel", {
            Name = "Title",
            Size = G.Math.ud2(0.65, 0, 1, -4),
            Position = G.Math.ud2(0, 10, 0, 2),
            BackgroundTransparency = 1,
            Text = getText(key),
            TextColor3 = THEME.TextPrimary,
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            TextScaled = true,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            ZIndex = 9,
            Parent = headerBtn
        }, { cTextConstraint(8, 10) })

        local countBadge = create("TextLabel", {
            Name = "CountBadge",
            Size = G.Math.ud2(0, 40, 0, 16),
            Position = G.Math.ud2(1, -60, 0.5, -8),
            BackgroundColor3 = THEME.SidebarBg,
            Text = "0 / " .. #items,
            TextColor3 = THEME.TextSecondary,
            Font = Enum.Font.GothamBold,
            TextSize = 8,
            ZIndex = 9,
            Parent = headerBtn
        }, { cCorner(4), cStroke(THEME.CardBorder, 1) })

        local arrowIcon = create("TextLabel", {
            Name = "Arrow",
            Size = G.Math.ud2(0, 18, 0, 18),
            Position = G.Math.ud2(1, -22, 0.5, -9),
            BackgroundTransparency = 1,
            Text = "v",
            TextColor3 = THEME.TextSecondary,
            Font = Enum.Font.GothamBold,
            TextSize = 8,
            ZIndex = 9,
            Parent = headerBtn
        })

        local scrollArea = create("ScrollingFrame", {
            Name = "ItemsScroll",
            Size = G.Math.ud2(1, -14, 0, 110),
            Position = G.Math.ud2(0, 7, 0, 36),
            BackgroundTransparency = 1,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = THEME.CardBorderHover,
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            CanvasSize = G.Math.ud2(0, 0, 0, 0),
            ZIndex = 8,
            Parent = cont
        }, {
            create("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = G.Math.ud(0, 4)}),
            create("UIPadding", {PaddingTop = G.Math.ud(0, 2), PaddingBottom = G.Math.ud(0, 5)})
        })

        local function updateBadgeCount()
            local c = 0
            for _, k in ipairs(subKeysList) do
                if states[key][k] == true then c = c + 1 end
            end
            countBadge.Text = c .. " / " .. #items
            countBadge.TextColor3 = (c > 0) and THEME.AccentGlow or THEME.TextSecondary
        end

        for _, item in ipairs(items) do
            local optKey = (type(item) == "table" and item.key) or item
            subKeysList[#subKeysList + 1] = optKey

            if states[key][optKey] == nil then
                local defVal = (type(item) == "table" and item.default) or false
                states[key][optKey] = defVal
            end

            local isSelected = (states[key][optKey] == true)

            local itemBtn = create("TextButton", {
                Name = "Item_" .. optKey,
                Size = G.Math.ud2(1, -4, 0, 28),
                BackgroundColor3 = isSelected and THEME.CardBgHoverBottom or THEME.SidebarBg,
                AutoButtonColor = false,
                Text = "",
                ClipsDescendants = true,
                ZIndex = 9,
                Parent = scrollArea
            }, {
                cCorner(5),
                cStroke(isSelected and THEME.CardBorderHover or THEME.CardBorder, 1)
            })

            local itemLabel = create("TextLabel", {
                Name = "ItemLabel",
                Size = G.Math.ud2(1, -40, 1, -4),
                Position = G.Math.ud2(0, 8, 0, 2),
                BackgroundTransparency = 1,
                Text = getText(optKey),
                TextColor3 = isSelected and THEME.TextPrimary or THEME.TextSecondary,
                Font = Enum.Font.GothamBold,
                TextSize = 10,
                TextScaled = true,
                TextWrapped = true,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center,
                ZIndex = 10,
                Parent = itemBtn
            }, { cTextConstraint(8, 10) })

            local checkFrame = create("Frame", {
                Name = "Checkbox",
                Size = G.Math.ud2(0, 16, 0, 16),
                Position = G.Math.ud2(1, -22, 0.5, -8),
                BackgroundColor3 = isSelected and THEME.AccentGlow or THEME.CardBgBottom,
                ZIndex = 10,
                Parent = itemBtn
            }, {
                cCorner(4),
                cStroke(isSelected and THEME.AccentGlow or THEME.CardBorder, 1),
                create("ImageLabel", {
                    Name = "Tick",
                    Size = G.Math.ud2(1, -4, 1, -4),
                    Position = G.Math.ud2(0, 2, 0, 2),
                    BackgroundTransparency = 1,
                    Image = "rbxassetid://3926305904",
                    ImageRectOffset = Vector2.new(312, 4),
                    ImageRectSize = Vector2.new(24, 24),
                    ImageColor3 = THEME.MainBg,
                    ImageTransparency = isSelected and 0 or 1,
                    ZIndex = 11
                })
            })

            local itemStroke = itemBtn:FindFirstChildOfClass("UIStroke")
            local tickIcon = checkFrame:FindFirstChild("Tick")
            local chkStroke = checkFrame:FindFirstChildOfClass("UIStroke")

            local function updateItemVisual(val)
                G.Services.TweenService:Create(itemBtn, G.Math.tw(0.15), {
                    BackgroundColor3 = val and THEME.CardBgHoverBottom or THEME.SidebarBg
                }):Play()
                if itemStroke then
                    G.Services.TweenService:Create(itemStroke, G.Math.tw(0.15), {
                        Color = val and THEME.CardBorderHover or THEME.CardBorder
                    }):Play()
                end
                G.Services.TweenService:Create(itemLabel, G.Math.tw(0.15), {
                    TextColor3 = val and THEME.TextPrimary or THEME.TextSecondary
                }):Play()
                G.Services.TweenService:Create(checkFrame, G.Math.tw(0.15), {
                    BackgroundColor3 = val and THEME.AccentGlow or THEME.CardBgBottom
                }):Play()
                if chkStroke then
                    G.Services.TweenService:Create(chkStroke, G.Math.tw(0.15), {
                        Color = val and THEME.AccentGlow or THEME.CardBorder
                    }):Play()
                end
                if tickIcon then
                    G.Services.TweenService:Create(tickIcon, G.Math.tw(0.15), {
                        ImageTransparency = val and 0 or 1
                    }):Play()
                end
                updateBadgeCount()
            end

            itemBtn.MouseEnter:Connect(function()
                if not states[key][optKey] then
                    G.Services.TweenService:Create(itemBtn, G.Math.tw(0.12), {BackgroundColor3 = THEME.CardBgTop}):Play()
                end
            end)
            itemBtn.MouseLeave:Connect(function()
                if not states[key][optKey] then
                    G.Services.TweenService:Create(itemBtn, G.Math.tw(0.12), {BackgroundColor3 = THEME.SidebarBg}):Play()
                end
            end)

            itemBtn.MouseButton1Click:Connect(function()
                states[key][optKey] = not states[key][optKey]
                updateItemVisual(states[key][optKey])
                if cb then cb(states[key], optKey, states[key][optKey]) end
            end)

            table.insert(itemRecords, {key = optKey, label = itemLabel, update = updateItemVisual})
        end

        updateBadgeCount()

        local function toggleDropdown(forceState)
            if forceState ~= nil then isOpen = forceState else isOpen = not isOpen end
            local visibleCount = math.clamp(#items, 1, 4)
            local targetScrollHeight = (visibleCount * 32) + 6
            local targetContHeight = isOpen and (36 + targetScrollHeight + 6) or 36

            G.Services.TweenService:Create(cont, G.Math.tw(0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                Size = G.Math.ud2(0.98, 0, 0, targetContHeight)
            }):Play()
            G.Services.TweenService:Create(scrollArea, G.Math.tw(0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                Size = G.Math.ud2(1, -14, 0, targetScrollHeight)
            }):Play()
            G.Services.TweenService:Create(arrowIcon, G.Math.tw(0.2, Enum.EasingStyle.Quad), {
                Rotation = isOpen and 180 or 0,
                TextColor3 = isOpen and THEME.AccentGlow or THEME.TextSecondary
            }):Play()
        end

        headerBtn.MouseButton1Click:Connect(function() toggleDropdown() end)

        local function refreshAllItems()
            for _, rec in ipairs(itemRecords) do
                if states[key] and states[key][rec.key] ~= nil then
                    rec.update(states[key][rec.key] == true)
                end
            end
            updateBadgeCount()
        end

        S.UI_STORAGE[key] = S.UI_STORAGE[key] or {}
        table.insert(S.UI_STORAGE[key], {
            type = "dropdown",
            titleLabel = titleLabel,
            items = itemRecords,
            refreshAll = refreshAllItems
        })
        S.registeredSearchElements[#S.registeredSearchElements + 1] = {container = cont, key = key, subKeys = subKeysList}

        return cont
    end

    -- ====================================================================
    --                  CHANGELOG MODAL WINDOW
    -- ====================================================================
    local changelogData = {
        version = "v3.0 Tycoon Suite",
        changes = {
            English = {
                "Ported full Tycoon & Combat Suite into Monochrome UI V3",
                "English set as default language with instant Russian switch",
                "Increased Kill Aura & Hitbox Expander max limits to 1000 studs",
                "Instant batch CashCrate collection (collects all crates at once)",
                "Added full Config Manager (Save, Load, Delete, Auto-Load)",
                "Cleaned up unused weapon requests, gun mods, and ad/tutorial hooks",
                "Full responsive grid reflow for both Mobile Touch and PC"
            },
            Russian = {
                "Полный перенос всех функций Тайкуна и Боя в Monochrome UI V3",
                "Английский язык установлен по умолчанию (с переключением на Русский)",
                "Лимиты Киллауры и Хитбоксов увеличены до 1000 студов",
                "Мгновенный сбор всех CashCrate за один раз без задержек",
                "Добавлен менеджер конфигов (Сохранение, Загрузка, Авто-загрузка)",
                "Удалены ненужные запросы пушек, моды оружия и хуки рекламы/туториала",
                "Полная адаптация сетки под телефоны (Touch) и ПК"
            }
        }
    }

    local function showChangelogModal()
        local vpNow = Camera.ViewportSize
        local isSmall = vpNow.X < 700 or isTouchDevice
        local cardW = isSmall and G.Math.clamp(G.Math.floor(vpNow.X * 0.85), 260, 350) or 380
        local cardH = isSmall and G.Math.clamp(G.Math.floor(vpNow.Y * 0.68), 240, 320) or 310

        local overlay = create("TextButton", {
            Name = "ChangelogOverlay",
            Size = G.Math.ud2(1, 0, 1, 0),
            BackgroundColor3 = G.Math.rgb(0, 0, 0),
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 60,
            Parent = S.ScreenGui
        })

        local card = create("Frame", {
            Name = "ChangelogCard",
            Size = G.Math.ud2(0, cardW * 0.8, 0, cardH * 0.8),
            Position = G.Math.ud2(0.5, 0, 0.5, 0),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = THEME.SidebarBg,
            ZIndex = 61,
            ClipsDescendants = true,
            Parent = overlay
        }, {
            cCorner(12),
            cStroke(THEME.CardBorderHover, 1.5)
        })
        makeDraggable(card)

        local topBar = create("Frame", {Size = G.Math.ud2(1, 0, 0, 36), BackgroundTransparency = 1, ZIndex = 62, Parent = card})
        create("TextLabel", {
            Size = G.Math.ud2(0.65, 0, 1, 0),
            Position = G.Math.ud2(0, 12, 0, 0),
            BackgroundTransparency = 1,
            Text = (states.language == "Russian") and "ЧТО НОВОГО" or "WHAT'S NEW",
            TextColor3 = THEME.TextPrimary,
            Font = Enum.Font.GothamBlack,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 63,
            Parent = topBar
        })

        local closeBtn = create("TextButton", {
            Size = G.Math.ud2(0, 24, 0, 24),
            Position = G.Math.ud2(1, -32, 0.5, -12),
            BackgroundColor3 = THEME.CardBgBottom,
            Text = "X",
            TextColor3 = THEME.TextSecondary,
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            AutoButtonColor = false,
            ZIndex = 63,
            Parent = topBar
        }, { cCorner(6), cStroke(THEME.CardBorder, 1) })

        local scroll = create("ScrollingFrame", {
            Size = G.Math.ud2(1, -20, 1, -84),
            Position = G.Math.ud2(0, 10, 0, 38),
            BackgroundColor3 = THEME.MainBg,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = THEME.CardBorderHover,
            CanvasSize = G.Math.ud2(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ZIndex = 62,
            Parent = card
        }, {
            cCorner(6),
            cStroke(THEME.CardBorder, 1),
            create("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = G.Math.ud(0, 5)}),
            create("UIPadding", {PaddingTop = G.Math.ud(0, 6), PaddingBottom = G.Math.ud(0, 6), PaddingLeft = G.Math.ud(0, 8), PaddingRight = G.Math.ud(0, 8)})
        })

        local curList = changelogData.changes[states.language] or changelogData.changes.English
        for _, textLine in ipairs(curList) do
            create("Frame", {
                Size = G.Math.ud2(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = THEME.CardBgBottom,
                ZIndex = 63,
                Parent = scroll
            }, {
                cCorner(5),
                create("UIPadding", {PaddingTop = G.Math.ud(0, 5), PaddingBottom = G.Math.ud(0, 5), PaddingLeft = G.Math.ud(0, 6), PaddingRight = G.Math.ud(0, 6)}),
                create("TextLabel", {
                    Size = G.Math.ud2(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Text = "- " .. textLine,
                    TextColor3 = THEME.TextPrimary,
                    Font = Enum.Font.GothamMedium,
                    TextSize = 10,
                    TextWrapped = true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 64
                })
            })
        end

        local okBtn = create("TextButton", {
            Size = G.Math.ud2(1, -20, 0, 30),
            Position = G.Math.ud2(0, 10, 1, -38),
            BackgroundColor3 = THEME.CardBgBottom,
            Text = (states.language == "Russian") and "Понятно!" or "Got it!",
            TextColor3 = THEME.TextPrimary,
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            ZIndex = 63,
            Parent = card
        }, { cCorner(6), cStroke(THEME.CardBorderHover, 1) })

        local function closeModal()
            local tw = G.Services.TweenService:Create(overlay, G.Math.tw(0.18), {BackgroundTransparency = 1})
            G.Services.TweenService:Create(card, G.Math.tw(0.18), {Size = G.Math.ud2(0, cardW * 0.8, 0, cardH * 0.8)}):Play()
            tw:Play()
            tw.Completed:Connect(function() overlay:Destroy() end)
        end

        closeBtn.MouseButton1Click:Connect(closeModal)
        okBtn.MouseButton1Click:Connect(closeModal)

        G.Services.TweenService:Create(overlay, G.Math.tw(0.22), {BackgroundTransparency = 0.5}):Play()
        G.Services.TweenService:Create(card, G.Math.tw(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = G.Math.ud2(0, cardW, 0, cardH)}):Play()
    end

    -- ====================================================================
    --                     BUILDING ALL 6 PAGES
    -- ====================================================================
    local pageTycoon = S.createPage("Tycoon", "tabTycoon")
    local pageCombat = S.createPage("Combat", "tabCombat")
    local pagePlayer = S.createPage("Player", "tabPlayer")
    local pageVisuals = S.createPage("Visuals", "tabVisuals")
    local pageMisc = S.createPage("Misc", "tabMisc")
    local pageSettings = S.createPage("Settings", "tabSettings")

    -- --------------------------------------------------------------------
    -- 1. PAGE: TYCOON & CRATES
    -- --------------------------------------------------------------------
    S.createDivider(pageTycoon, "divTycoonStatus", 1)
    local TycoonStatusLabel = S.createInfoBox(pageTycoon, "Loading tycoon & crate status...", 2)

    S.createDivider(pageTycoon, "divTycoonActions", 3)
    local tycActRow1 = S.createRow(pageTycoon, 34, 4)
    local tycActRow2 = S.createRow(pageTycoon, 34, 5)

    local btnClaimTycoon = S.createActionButton(tycActRow1, "btnClaimTycoon", function()
        ClaimEmptyTycoon()
    end)

    local btnCollectNow = S.createActionButton(tycActRow1, "btnCollectNow", function()
        local myTycoon = GetMyTycoon()
        if not myTycoon then
            showNotification("Claim a tycoon first!", "Warning")
            return
        end
        local essentials = myTycoon:FindFirstChild("Essentials")
        local giver = essentials and essentials:FindFirstChild("Giver")
        if giver then
            TouchPart(giver, 0.15)
            showNotification("Diamonds collected!", "Success")
        end
    end)

    local btnBuyCheapest = S.createActionButton(tycActRow2, "btnBuyCheapest", function()
        local myTycoon = GetMyTycoon()
        if not myTycoon then
            showNotification("Claim a tycoon first!", "Warning")
            return
        end
        local buyable = GetBuyableButtons(myTycoon, states.ignoreGamepassButtons)
        if #buyable == 0 then
            showNotification("No available buttons to purchase!", "Info")
            return
        end
        local cheapest = buyable[1]
        local myCash = GetRawMoney(player)
        if myCash >= cheapest.Price then
            TouchPart(cheapest.Head, 0.15)
            showNotification("Purchased: " .. cheapest.Name, "Success")
        else
            showNotification(string.format("Need 💎%s (You have 💎%s)", FormatNumber(cheapest.Price), FormatNumber(myCash)), "Warning")
        end
    end)

    local btnGrabAllCrates = S.createActionButton(tycActRow2, "btnGrabAllCrates", function()
        GrabAllCratesAtOnce(false)
    end)

    S.createDivider(pageTycoon, "divTycoonAuto", 6)
    local tycToggleRow1 = S.createRow(pageTycoon, 34, 7)
    local tycToggleRow2 = S.createRow(pageTycoon, 34, 8)
    local tycToggleRow3 = S.createRow(pageTycoon, 34, 9)

    local tglAutoCollect = S.createToggle(tycToggleRow1, "autoCollectCash")
    local tglAutoBuy = S.createToggle(tycToggleRow1, "autoBuyButtons")
    local tglIgnoreGp = S.createToggle(tycToggleRow2, "ignoreGamepassButtons")
    local tglAutoGrabCrates = S.createToggle(tycToggleRow2, "autoGrabCrates")
    local tglAutoOpenCash = S.createToggle(tycToggleRow3, "autoOpenCashCrates")
    local tglAutoOpenGear = S.createToggle(tycToggleRow3, "autoOpenGearCrates")

    -- --------------------------------------------------------------------
    -- 2. PAGE: COMBAT & GEARS (1000 STUDS LIMITS)
    -- --------------------------------------------------------------------
    S.createDivider(pageCombat, "divCombatMain", 1)
    local cmbToggleRow1 = S.createRow(pageCombat, 34, 2)
    local cmbSliderRow1 = S.createRow(pageCombat, 44, 3)
    local cmbSliderRow2 = S.createRow(pageCombat, 44, 4)

    local tglKillAura = S.createToggle(cmbToggleRow1, "killAura")
    local tglHitbox = S.createToggle(cmbToggleRow1, "hitboxExpander", function(val)
        UpdateHitboxes(not val)
    end)

    local sldKillAuraRange = S.createSlider(cmbSliderRow1, 1, 1000, states.killAuraRange, "killAuraRange", 1)
    local sldHitboxSize = S.createSlider(cmbSliderRow2, 2, 1000, states.hitboxSize, "hitboxSize", 1, function()
        if states.hitboxExpander then
            UpdateHitboxes(false)
        end
    end)

    S.createDivider(pageCombat, "divTycoonGears", 5)
    local cmbGearRow1 = S.createRow(pageCombat, 34, 6)
    local cmbGearRow2 = S.createRow(pageCombat, 34, 7)

    local btnGrabAllGears = S.createActionButton(cmbGearRow1, "btnGrabAllGears", function()
        GrabAllMapGears()
    end)

    local btnGrabOwnGears = S.createActionButton(cmbGearRow1, "btnGrabOwnGears", function()
        local myTycoon = GetMyTycoon()
        if not myTycoon then
            showNotification("You don't own a tycoon!", "Warning")
            return
        end
        local purchased = myTycoon:FindFirstChild("PurchasedObjects")
        if not purchased then return end
        local count = 0
        for _, obj in ipairs(purchased:GetChildren()) do
            if string.sub(obj.Name, 1, 5) == "Giver" and obj:FindFirstChild("Giver") then
                TouchPart(obj.Giver, 0.14)
                count += 1
            end
        end
        showNotification("Grabbed own tycoon gears: " .. tostring(count), "Success")
    end)

    local btnEquipHero = S.createActionButton(cmbGearRow2, "btnEquipHeroOutfit", function()
        if not TycoonsFolder then return end
        local myTycoon = GetMyTycoon()
        local targetHero = myTycoon and myTycoon:FindFirstChild("PurchasedObjects") and myTycoon.PurchasedObjects:FindFirstChild("Hero")

        if not targetHero then
            for _, t in ipairs(TycoonsFolder:GetChildren()) do
                local p = t:FindFirstChild("PurchasedObjects")
                if p and p:FindFirstChild("Hero") then
                    targetHero = p.Hero
                    break
                end
            end
        end

        if targetHero then
            local touchPart = targetHero:FindFirstChildWhichIsA("BasePart", true)
            if touchPart then
                TouchPart(touchPart, 0.15)
                showNotification("Equipped Tycoon Hero Outfit!", "Success")
            end
        else
            showNotification("No Hero Outfit unlocked on the map yet!", "Warning")
        end
    end)

    S.createDivider(pageCombat, "divServerGears", 8)
    local DynamicServerGearButtons = {}

    local function RefreshServerGearsList()
        for _, b in ipairs(DynamicServerGearButtons) do
            if b and b.Parent then b:Destroy() end
        end
        table.clear(DynamicServerGearButtons)

        if not TycoonsFolder then return end
        local orderIdx = 10
        for _, t in ipairs(TycoonsFolder:GetChildren()) do
            local p = t:FindFirstChild("PurchasedObjects")
            if p then
                for _, obj in ipairs(p:GetChildren()) do
                    if string.sub(obj.Name, 1, 5) == "Giver" and obj:FindFirstChild("Giver") then
                        local texVal = obj:FindFirstChild("TexName")
                        local wepVal = obj:FindFirstChild("WeaponName")
                        local labelName = (texVal and texVal.Value) or (wepVal and wepVal.Value) or obj.Name
                        local giverPart = obj.Giver
                        orderIdx += 1
                        local btn = S.createActionButton(pageCombat, string.format("[%s] %s", t.Name, labelName), function()
                            if giverPart and giverPart.Parent then
                                TouchPart(giverPart, 0.15)
                                showNotification("Grabbed: " .. labelName, "Success")
                            else
                                showNotification("Gear pad no longer exists, refresh list!", "Warning")
                            end
                        end, orderIdx)
                        table.insert(DynamicServerGearButtons, btn)
                    end
                end
            end
        end
    end

    local btnRefreshGears = S.createActionButton(cmbGearRow2, "btnRefreshServerGears", function()
        RefreshServerGearsList()
        showNotification("Unlocked server gears found: " .. tostring(#DynamicServerGearButtons), "Info")
    end)

    RefreshServerGearsList()

    -- --------------------------------------------------------------------
    -- 3. PAGE: PLAYER & MOVEMENT
    -- --------------------------------------------------------------------
    S.createDivider(pagePlayer, "divPlayerMove", 1)
    local plrToggleRow1 = S.createRow(pagePlayer, 34, 2)
    local plrToggleRow2 = S.createRow(pagePlayer, 34, 3)
    local plrToggleRow3 = S.createRow(pagePlayer, 34, 4)

    local tglCustomSpeed = S.createToggle(plrToggleRow1, "customSpeed", function(val)
        local hum = GetHumanoid()
        if hum and not val then hum.WalkSpeed = 16 end
    end)

    local tglCustomJump = S.createToggle(plrToggleRow1, "customJump", function(val)
        local hum = GetHumanoid()
        if hum and not val then hum.JumpPower = 50 end
    end)

    local tglFly = S.createToggle(plrToggleRow2, "fly", function(val)
        if not val then
            local root = GetRootPart()
            local hum = GetHumanoid()
            if root then
                local bv = root:FindFirstChild("HubFlyBV")
                local bg = root:FindFirstChild("HubFlyBG")
                if bv then bv:Destroy() end
                if bg then bg:Destroy() end
            end
            if hum then hum.PlatformStand = false end
        end
    end)

    local tglNoclip = S.createToggle(plrToggleRow2, "noclip")
    local tglInfJump = S.createToggle(plrToggleRow3, "infiniteJump")
    local tglAntiRagdoll = S.createToggle(plrToggleRow3, "antiRagdoll")

    S.createDivider(pagePlayer, "divPlayerSliders", 5)
    local plrSliderRow1 = S.createRow(pagePlayer, 44, 6)
    local plrSliderRow2 = S.createRow(pagePlayer, 44, 7)
    local plrSliderRow3 = S.createRow(pagePlayer, 44, 8)

    local sldWalkSpeed = S.createSlider(plrSliderRow1, 16, 300, states.walkSpeed, "walkSpeed", 1)
    local sldJumpPower = S.createSlider(plrSliderRow2, 50, 400, states.jumpPower, "jumpPower", 1)
    local sldFlySpeed = S.createSlider(plrSliderRow3, 20, 350, states.flySpeed, "flySpeed", 1)

    S.createActionButton(pagePlayer, "btnRespawnInPlace", function()
        local root = GetRootPart()
        local savedCF = root and root.CFrame
        local hum = GetHumanoid()
        if hum then hum.Health = 0 end
        if savedCF then
            local conn
            conn = player.CharacterAdded:Connect(function(newChar)
                conn:Disconnect()
                local newRoot = newChar:WaitForChild("HumanoidRootPart", 5)
                if newRoot then
                    task.wait(0.15)
                    newRoot.CFrame = savedCF
                end
            end)
        end
    end, 9)

    -- --------------------------------------------------------------------
    -- 4. PAGE: VISUALS, ESP & TELEPORTS
    -- --------------------------------------------------------------------
    S.createDivider(pageVisuals, "divEspSettings", 1)
    local visToggleRow1 = S.createRow(pageVisuals, 34, 2)
    local visToggleRow2 = S.createRow(pageVisuals, 34, 3)

    local tglPlayerEsp = S.createToggle(visToggleRow1, "playerESP")
    local tglCrateEsp = S.createToggle(visToggleRow1, "crateESP")

    local tglFullbright = S.createToggle(visToggleRow2, "fullbright", function(val)
        if not val then
            G.Services.Lighting.Brightness = DefaultLighting.Brightness
            G.Services.Lighting.ClockTime = DefaultLighting.ClockTime
            G.Services.Lighting.FogEnd = DefaultLighting.FogEnd
            G.Services.Lighting.GlobalShadows = DefaultLighting.GlobalShadows
            G.Services.Lighting.Ambient = DefaultLighting.Ambient
            G.Services.Lighting.OutdoorAmbient = DefaultLighting.OutdoorAmbient
        end
    end)

    local tglRemoveBlur = S.createToggle(visToggleRow2, "removeBlur", function(val)
        local blur = Camera and Camera:FindFirstChild("Blur")
        if blur and blur:IsA("BlurEffect") then
            blur.Enabled = not val
        end
    end)

    local espDrop = S.createDropdown(pageVisuals, "espFilterDropdown", {
        {key = "espOptName", default = true},
        {key = "espOptDist", default = true},
        {key = "espOptCash", default = true},
        {key = "espOptTeam", default = true}
    })
    espDrop.LayoutOrder = 4

    S.createDivider(pageVisuals, "divTeleports", 5)
    local visTpTopRow = S.createRow(pageVisuals, 34, 6)

    local btnTpMyTycoon = S.createActionButton(visTpTopRow, "btnTpMyTycoon", function()
        local myTycoon = GetMyTycoon()
        if not myTycoon then
            showNotification("You don't own a tycoon yet!", "Warning")
            return
        end
        local essentials = myTycoon:FindFirstChild("Essentials")
        local giver = essentials and essentials:FindFirstChild("Giver")
        if giver then
            SafeTeleport(giver.CFrame + G.Math.v3(0, 4, 0))
        else
            SafeTeleport(myTycoon:GetPivot() + G.Math.v3(0, 6, 0))
        end
    end)

    -- 10 Tycoon Base Teleports in 5 rows of 2
    for idx = 1, #TYCOON_NAMES, 2 do
        local row = S.createRow(pageVisuals, 32, 6 + math.ceil(idx / 2))
        for j = idx, math.min(idx + 1, #TYCOON_NAMES) do
            local tName = TYCOON_NAMES[j]
            S.createActionButton(row, "TP: " .. tName, function()
                local t = TycoonsFolder and TycoonsFolder:FindFirstChild(tName)
                if not t then
                    showNotification("Tycoon " .. tName .. " not found!", "Error")
                    return
                end
                local essentials = t:FindFirstChild("Essentials")
                local giver = essentials and essentials:FindFirstChild("Giver")
                if giver then
                    SafeTeleport(giver.CFrame + G.Math.v3(0, 4, 4))
                else
                    SafeTeleport(t:GetPivot() + G.Math.v3(0, 6, 0))
                end
            end)
        end
        updateRowChildren(row, 32)
    end

    local DynamicPlayerTpButtons = {}
    local function RefreshPlayerTpList()
        for _, b in ipairs(DynamicPlayerTpButtons) do
            if b and b.Parent then b:Destroy() end
        end
        table.clear(DynamicPlayerTpButtons)

        local orderIdx = 20
        for _, plr in ipairs(G.Services.Players:GetPlayers()) do
            if plr ~= player then
                orderIdx += 1
                local b = S.createActionButton(pageVisuals, "TP Player: " .. plr.Name, function()
                    local targetChar = plr.Character
                    local targetRoot = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
                    if targetRoot then
                        SafeTeleport(targetRoot.CFrame * G.Math.cf(0, 2, 3))
                    else
                        showNotification("Player has no active character!", "Warning")
                    end
                end, orderIdx)
                table.insert(DynamicPlayerTpButtons, b)
            end
        end
    end

    local btnRefreshPlrs = S.createActionButton(visTpTopRow, "btnRefreshPlayers", function()
        RefreshPlayerTpList()
        showNotification("Player list updated!", "Info")
    end)

    RefreshPlayerTpList()
    S.Runtime.connections[#S.Runtime.connections + 1] = G.Services.Players.PlayerAdded:Connect(RefreshPlayerTpList)
    S.Runtime.connections[#S.Runtime.connections + 1] = G.Services.Players.PlayerRemoving:Connect(function()
        task.wait(0.1)
        RefreshPlayerTpList()
    end)

    -- --------------------------------------------------------------------
    -- 5. PAGE: MISC & SERVER INFO
    -- --------------------------------------------------------------------
    S.createDivider(pageMisc, "divServerInfo", 1)
    local AllTycoonsInspector = S.createInfoBox(pageMisc, "Scanning all 10 tycoons...", 2)

    S.createDivider(pageMisc, "divSpecialTools", 3)

    S.createActionButton(pageMisc, "btnBodySwapClosest", function()
        local tool = player.Backpack:FindFirstChild("BodySwapPotion") or (GetCharacter() and GetCharacter():FindFirstChild("BodySwapPotion"))
        if not tool then
            showNotification("You don't have BodySwapPotion in your inventory!", "Warning")
            return
        end
        local swapRemote = tool:FindFirstChild("SwapWith")
        local myRoot = GetRootPart()
        if not swapRemote or not myRoot then return end

        local closestPlr = nil
        local minDist = math.huge
        for _, plr in ipairs(G.Services.Players:GetPlayers()) do
            if plr ~= player and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                local d = (plr.Character.HumanoidRootPart.Position - myRoot.Position).Magnitude
                if d < minDist then
                    minDist = d
                    closestPlr = plr
                end
            end
        end

        if closestPlr and closestPlr.Character then
            if tool.Parent == player.Backpack and GetHumanoid() then
                GetHumanoid():EquipTool(tool)
                task.wait(0.1)
            end
            pcall(function()
                swapRemote:FireServer(closestPlr.Character)
                swapRemote:FireServer(closestPlr)
            end)
            showNotification("Swapped body with " .. closestPlr.Name, "Success")
        else
            showNotification("No nearby player found!", "Warning")
        end
    end, 4)

    S.createTextInputAction(pageMisc, "phBoomboxId", "btnPlayBoombox", 5, function(audioIdText)
        local numId = tonumber(string.match(audioIdText, "%d+"))
        if not numId then
            showNotification("Enter a valid numeric Audio ID!", "Warning")
            return
        end
        local boombox = player.Backpack:FindFirstChild("SuperFlyGoldBoombox") or (GetCharacter() and GetCharacter():FindFirstChild("SuperFlyGoldBoombox"))
        if not boombox then
            showNotification("You don't have SuperFlyGoldBoombox!", "Warning")
            return
        end
        if boombox.Parent == player.Backpack and GetHumanoid() then
            GetHumanoid():EquipTool(boombox)
            task.wait(0.1)
        end
        local rem = boombox:FindFirstChild("Remote")
        if rem and rem:IsA("RemoteEvent") then
            pcall(function()
                rem:FireServer("PlaySong", numId)
                rem:FireServer(numId)
            end)
            showNotification("Playing Audio ID: " .. tostring(numId), "Success")
        end
    end)

    S.createTextInputAction(pageMisc, "phShoutText", "btnSendShout", 6, function(msgText)
        if msgText == "" then return end
        local shoutRem = EventsFolder and EventsFolder:FindFirstChild("Shout")
        if shoutRem and shoutRem:IsA("RemoteFunction") then
            local _, res = pcall(function()
                return shoutRem:InvokeServer(msgText)
            end)
            showNotification("Shout response: " .. tostring(res), "Info")
        end
    end)

    S.createTextInputAction(pageMisc, "phPromoCode", "btnRedeemCode", 7, function(codeText)
        if codeText == "" then return end
        local codeRem = EventsFolder and EventsFolder:FindFirstChild("Code")
        if codeRem and codeRem:IsA("RemoteFunction") then
            local _, res = pcall(function()
                return codeRem:InvokeServer(codeText)
            end)
            showNotification("Code response: " .. tostring(res), "Info")
        end
    end)

    S.createTextInputAction(pageMisc, "phHdAdminCmd", "btnRunHdCmd", 8, function(cmdText)
        if cmdText == "" then return end
        local hdClient = G.Services.ReplicatedStorage:FindFirstChild("HDAdminHDClient")
        local signals = hdClient and hdClient:FindFirstChild("Signals")
        local reqCmd = signals and signals:FindFirstChild("RequestCommand")
        if reqCmd and reqCmd:IsA("RemoteFunction") then
            pcall(function()
                reqCmd:InvokeServer(cmdText)
            end)
            showNotification("Executed command: " .. cmdText, "Success")
        end
    end)

    S.createDivider(pageMisc, "divGuiShortcuts", 9)
    local miscUiRow1 = S.createRow(pageMisc, 34, 10)
    local miscUiRow2 = S.createRow(pageMisc, 34, 11)

    local btnToggleShout = S.createActionButton(miscUiRow1, "btnToggleShoutUi", function()
        local pGui = player:FindFirstChild("PlayerGui")
        local mainGui = pGui and pGui:FindFirstChild("Main Gui")
        local shoutFolder = mainGui and mainGui:FindFirstChild("Shout")
        local shoutFrame = shoutFolder and shoutFolder:FindFirstChild("Shout")
        if shoutFrame then shoutFrame.Visible = not shoutFrame.Visible end
    end)

    local btnToggleShop = S.createActionButton(miscUiRow1, "btnToggleShopUi", function()
        local pGui = player:FindFirstChild("PlayerGui")
        local mainGui = pGui and pGui:FindFirstChild("Main Gui")
        local shopFolder = mainGui and mainGui:FindFirstChild("Shop")
        local backFrame = shopFolder and shopFolder:FindFirstChild("Back")
        if backFrame then backFrame.Visible = not backFrame.Visible end
    end)

    local btnToggleHd = S.createActionButton(miscUiRow2, "btnToggleHdUi", function()
        local pGui = player:FindFirstChild("PlayerGui")
        local hdGui = pGui and pGui:FindFirstChild("HDAdminInterface")
        local mainFrame = hdGui and hdGui:FindFirstChild("MainFrame")
        if mainFrame then mainFrame.Visible = not mainFrame.Visible end
    end)

    -- --------------------------------------------------------------------
    -- 6. PAGE: SETTINGS & CONFIG MANAGER
    -- --------------------------------------------------------------------
    S.createDivider(pageSettings, "divPreferences", 1)

    S.createToggle(pageSettings, "watermark", function(val)
        if S.wmFrame then S.wmFrame.Visible = val end
    end, 2)

    local setRow1 = S.createRow(pageSettings, 32, 3)
    local setRow2 = S.createRow(pageSettings, 32, 4)

    local langBtn = create("TextButton", {
        Size = G.Math.ud2(1, 0, 1, 0),
        BackgroundColor3 = THEME.CardBgBottom,
        Text = getText("langBtn"),
        TextColor3 = THEME.TextPrimary,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextScaled = true,
        TextWrapped = true,
        ClipsDescendants = true,
        ZIndex = 7,
        Parent = setRow1
    }, {cCorner(6), cStroke(THEME.CardBorder, 1), cTextConstraint(8, 11)})

    local keybindBtn = create("TextButton", {
        Size = G.Math.ud2(1, 0, 1, 0),
        BackgroundColor3 = THEME.CardBgBottom,
        Text = getText("menuKeyBtn") .. "[" .. tostring(states.menuKey) .. "]",
        TextColor3 = THEME.TextPrimary,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextScaled = true,
        TextWrapped = true,
        ClipsDescendants = true,
        ZIndex = 7,
        Parent = setRow2
    }, {cCorner(6), cStroke(THEME.CardBorder, 1), cTextConstraint(8, 11)})

    local changelogBtn = create("TextButton", {
        Size = G.Math.ud2(0.98, 0, 0, 32),
        BackgroundColor3 = THEME.CardBgBottom,
        Text = getText("btnViewChangelog"),
        TextColor3 = THEME.TextPrimary,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextScaled = true,
        TextWrapped = true,
        ClipsDescendants = true,
        LayoutOrder = 5,
        ZIndex = 7,
        Parent = pageSettings
    }, {cCorner(6), cStroke(THEME.CardBorder, 1), cTextConstraint(8, 10)})
    changelogBtn.MouseButton1Click:Connect(showChangelogModal)

    local function RefreshAllLocalizedTexts()
        langBtn.Text = getText("langBtn")
        keybindBtn.Text = getText("menuKeyBtn") .. "[" .. tostring(states.menuKey) .. "]"
        changelogBtn.Text = getText("btnViewChangelog")
        S.SearchBox.PlaceholderText = getText("searchPlaceholder")
        
        S.ModalCard.Title.Text = getText("modalCloseTitle")
        S.ModalCard.Desc.Text = getText("modalCloseDesc")
        S.modalBtnCancel.Text = getText("modalBtnCancel")
        S.modalBtnConfirm.Text = getText("modalBtnConfirm")

        for _, tab in ipairs(S.TabBtns) do
            tab.instance.Text = getText(tab.key)
        end
        for _, div in ipairs(S.localizedDividers) do
            if div.instance and div.instance.Parent then
                div.instance.Text = "— " .. string.upper(getText(div.key)) .. " —"
            end
        end
        for _, ph in ipairs(S.localizedPlaceholders) do
            if ph.instance and ph.instance.Parent then
                ph.instance.PlaceholderText = getText(ph.key)
            end
        end
        for k, arr in pairs(S.UI_STORAGE) do
            local txt = getText(k)
            for _, ui in ipairs(arr) do
                if ui.type == "dropdown" then
                    if ui.titleLabel then ui.titleLabel.Text = txt end
                    if ui.items then
                        for _, it in ipairs(ui.items) do
                            if it.label then it.label.Text = getText(it.key) end
                        end
                    end
                elseif ui.label then
                    ui.label.Text = txt
                end
            end
        end
        for _, obj in ipairs(S.localizedLabels) do
            if obj.instance and obj.instance.Parent then
                obj.instance.Text = getText(obj.key)
            end
        end
    end

    local isListeningKey = false
    keybindBtn.MouseButton1Click:Connect(function()
        if isListeningKey then return end
        isListeningKey = true
        keybindBtn.Text = getText("pressAnyKey")
        keybindBtn.TextColor3 = THEME.AccentGlow

        local bindConn
        bindConn = G.Services.UserInputService.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode and input.KeyCode ~= Enum.KeyCode.Unknown then
                states.menuKey = input.KeyCode.Name
                keybindBtn.Text = getText("menuKeyBtn") .. "[" .. tostring(states.menuKey) .. "]"
                keybindBtn.TextColor3 = THEME.TextPrimary
                isListeningKey = false
                bindConn:Disconnect()
            end
        end)
    end)

    langBtn.MouseButton1Click:Connect(function()
        states.language = (states.language == "English") and "Russian" or "English"
        RefreshAllLocalizedTexts()
    end)

    -- Config Manager Section
    S.createDivider(pageSettings, "divConfigManager", 6)
    local ConfigStatusLabel = S.createInfoBox(pageSettings, "", 7)

    local function UpdateConfigStatusBox()
        local autoCfg = getAutoLoadConfigName() or "None"
        local fsMode = hasFileSystem() and "FileSystem (" .. CONFIG_FOLDER .. ")" or "Memory Session"
        ConfigStatusLabel.Text = string.format(
            "<b>Selected Config:</b> %s\n<b>Auto-Load Config:</b> %s\n<b>Storage Mode:</b> %s",
            tostring(SelectedConfigName),
            tostring(autoCfg),
            fsMode
        )
    end

    local function SyncAllUIWithStates()
        for k, arr in pairs(S.UI_STORAGE) do
            local val = states[k]
            for _, ui in ipairs(arr) do
                if ui.type == "toggle" and type(val) == "boolean" then
                    ui.update(val)
                    if ui.callback then pcall(ui.callback, val) end
                elseif ui.type == "slider" and type(val) == "number" then
                    ui.apply(val, true)
                elseif ui.type == "dropdown" and type(val) == "table" then
                    if ui.refreshAll then ui.refreshAll() end
                end
            end
        end
        if S.wmFrame then S.wmFrame.Visible = (states.watermark == true) end
        RefreshAllLocalizedTexts()
        UpdateConfigStatusBox()
    end

    local function LoadConfigByName(cfgName, silent)
        if not cfgName or cfgName == "" then return false end
        local rawJson = MemoryConfigs[cfgName]

        if hasFileSystem() then
            pcall(function()
                local path = CONFIG_FOLDER .. "/" .. cfgName .. ".json"
                if isfile(path) then
                    rawJson = readfile(path)
                end
            end)
        end

        if not rawJson then
            if not silent then
                showNotification("Config not found: " .. tostring(cfgName), "Error")
            end
            return false
        end

        local ok, decoded = pcall(function()
            return G.Services.HttpService:JSONDecode(rawJson)
        end)

        if not ok or type(decoded) ~= "table" then
            if not silent then
                showNotification("Failed to parse config: " .. tostring(cfgName), "Error")
            end
            return false
        end

        for k, v in pairs(decoded) do
            if type(v) == "table" and type(states[k]) == "table" then
                for subK, subV in pairs(v) do
                    states[k][subK] = subV
                end
            else
                states[k] = v
            end
        end

        SelectedConfigName = cfgName
        SyncAllUIWithStates()
        if not silent then
            showNotification("Loaded config: " .. tostring(cfgName), "Success")
        end
        return true
    end

    local DynamicConfigButtons = {}
    local function RefreshConfigListButtons()
        for _, b in ipairs(DynamicConfigButtons) do
            if b and b.Parent then b:Destroy() end
        end
        table.clear(DynamicConfigButtons)

        local list = listAvailableConfigs()
        local orderIdx = 15
        for _, cName in ipairs(list) do
            orderIdx += 1
            local prefix = (cName == SelectedConfigName) and "● [Selected] " or "○ Config: "
            local b = S.createActionButton(pageSettings, prefix .. cName, function()
                SelectedConfigName = cName
                UpdateConfigStatusBox()
                RefreshConfigListButtons()
                showNotification("Selected config: " .. cName, "Info")
            end, orderIdx)
            table.insert(DynamicConfigButtons, b)
        end
        UpdateConfigStatusBox()
    end

    S.createTextInputAction(pageSettings, "phConfigName", "btnSaveConfig", 8, function(cfgNameText, inputBox)
        local savedName = saveConfigByName(cfgNameText ~= "" and cfgNameText or SelectedConfigName)
        inputBox.Text = ""
        RefreshConfigListButtons()
        showNotification("Saved config: " .. savedName, "Success")
    end)

    local cfgActRow1 = S.createRow(pageSettings, 34, 9)
    local cfgActRow2 = S.createRow(pageSettings, 34, 10)

    local btnLoadCfg = S.createActionButton(cfgActRow1, "btnLoadSelectedCfg", function()
        LoadConfigByName(SelectedConfigName, false)
        RefreshConfigListButtons()
    end)

    local btnDelCfg = S.createActionButton(cfgActRow1, "btnDeleteSelectedCfg", function()
        if SelectedConfigName == "default" then
            showNotification("Cannot delete default preset!", "Warning")
            return
        end
        local oldName = SelectedConfigName
        deleteConfigByName(oldName)
        SelectedConfigName = "default"
        RefreshConfigListButtons()
        showNotification("Deleted config: " .. oldName, "Warning")
    end)

    local btnSetAutoCfg = S.createActionButton(cfgActRow2, "btnSetAutoloadCfg", function()
        saveConfigByName(SelectedConfigName)
        setAutoLoadConfigName(SelectedConfigName)
        UpdateConfigStatusBox()
        showNotification("Set Auto-Load config: " .. SelectedConfigName, "Success")
    end)

    local btnClearAutoCfg = S.createActionButton(cfgActRow2, "btnClearAutoloadCfg", function()
        setAutoLoadConfigName(nil)
        UpdateConfigStatusBox()
        showNotification("Disabled Auto-Load config!", "Info")
    end)

    S.createActionButton(pageSettings, "btnResetDefaults", function()
        local fresh = G.Services.HttpService:JSONDecode(G.Services.HttpService:JSONEncode(DEFAULT_STATES_SNAPSHOT))
        for k, v in pairs(fresh) do
            states[k] = v
        end
        SyncAllUIWithStates()
        showNotification("Reset all settings to defaults!", "Info")
    end, 11)

    RefreshConfigListButtons()

    -- ====================================================================
    --             RESPONSIVE REFLOW GRID SYSTEM
    -- ====================================================================
    local currentLayoutMode = nil
    local function setRowDefVisible(row, isVis)
        for _, r in ipairs(S.registeredRows) do
            if r.frame == row then
                r.defaultVisible = isVis
                break
            end
        end
    end

    S.updateResponsiveLayout = function(force)
        local curWidth = S.MainFrame.AbsoluteSize.X
        local newMode = "Compact"
        if curWidth >= 680 then
            newMode = "MaxWide"
        elseif curWidth >= 560 then
            newMode = "Wide"
        else
            newMode = "Compact"
        end

        if not force and newMode == currentLayoutMode then
            return
        end
        currentLayoutMode = newMode

        if newMode == "MaxWide" or newMode == "Wide" then
            -- Settings rows combine into 1 row on Wide/MaxWide
            langBtn.Parent = setRow1
            keybindBtn.Parent = setRow1
            setRow2.Visible = false
            setRowDefVisible(setRow2, false)

            -- Misc UI buttons combine into 1 row on Wide/MaxWide
            btnToggleShout.Parent = miscUiRow1
            btnToggleShop.Parent = miscUiRow1
            btnToggleHd.Parent = miscUiRow1
            miscUiRow2.Visible = false
            setRowDefVisible(miscUiRow2, false)

            if newMode == "MaxWide" then
                sldKillAuraRange.Parent = cmbSliderRow1
                sldHitboxSize.Parent = cmbSliderRow1
                cmbSliderRow2.Visible = false
                setRowDefVisible(cmbSliderRow2, false)

                sldWalkSpeed.Parent = plrSliderRow1
                sldJumpPower.Parent = plrSliderRow1
                plrSliderRow2.Visible = false
                setRowDefVisible(plrSliderRow2, false)
            else
                sldKillAuraRange.Parent = cmbSliderRow1
                sldHitboxSize.Parent = cmbSliderRow2
                cmbSliderRow2.Visible = true
                setRowDefVisible(cmbSliderRow2, true)

                sldWalkSpeed.Parent = plrSliderRow1
                sldJumpPower.Parent = plrSliderRow2
                plrSliderRow2.Visible = true
                setRowDefVisible(plrSliderRow2, true)
            end
        else -- "Compact"
            langBtn.Parent = setRow1
            keybindBtn.Parent = setRow2
            setRow2.Visible = true
            setRowDefVisible(setRow2, true)

            btnToggleShout.Parent = miscUiRow1
            btnToggleShop.Parent = miscUiRow1
            btnToggleHd.Parent = miscUiRow2
            miscUiRow2.Visible = true
            setRowDefVisible(miscUiRow2, true)

            sldKillAuraRange.Parent = cmbSliderRow1
            sldHitboxSize.Parent = cmbSliderRow2
            cmbSliderRow2.Visible = true
            setRowDefVisible(cmbSliderRow2, true)

            sldWalkSpeed.Parent = plrSliderRow1
            sldJumpPower.Parent = plrSliderRow2
            plrSliderRow2.Visible = true
            setRowDefVisible(plrSliderRow2, true)
        end

        for _, rowData in ipairs(S.registeredRows) do
            if rowData.frame and rowData.frame.Parent then
                updateRowChildren(rowData.frame, rowData.height)
            end
        end

        if S.SearchBox and S.SearchBox.Text ~= "" then
            S.applySearchFilter(S.SearchBox.Text)
        end
    end

    S.Runtime.connections[#S.Runtime.connections + 1] = S.MainFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        S.updateResponsiveLayout(false)
    end)

    S.updateResponsiveLayout(true)

    -- Activate first tab by default
    pageTycoon.Visible = true
    if S.TabBtns[1] and S.TabBtns[1].instance then
        S.currentActiveTabBtn = S.TabBtns[1].instance
        G.Services.TweenService:Create(S.TabBtns[1].instance, G.Math.tw(0.2), {
            TextColor3 = THEME.TextPrimary,
            BackgroundColor3 = THEME.CardBgBottom,
            BackgroundTransparency = 0
        }):Play()
        if S.TabBtns[1].bar then
            G.Services.TweenService:Create(S.TabBtns[1].bar, G.Math.tw(0.2), {BackgroundTransparency = 0}):Play()
        end
    end

    -- Auto-load saved config if set
    local autoCfg = getAutoLoadConfigName()
    if autoCfg then
        LoadConfigByName(autoCfg, true)
        RefreshConfigListButtons()
    end

    -- ====================================================================
    --                  BACKGROUND THREADS & LISTENERS
    -- ====================================================================
    S.Runtime.connections[#S.Runtime.connections + 1] = G.Services.UserInputService.InputBegan:Connect(function(i, gp)
        if gp or not i or not i.KeyCode or i.KeyCode == Enum.KeyCode.Unknown then return end
        if i.KeyCode.Name == states.menuKey then
            S.setMenuOpen(not S.guiOpen)
        end
    end)

    -- Infinite Jump (PC & Mobile)
    S.Runtime.connections[#S.Runtime.connections + 1] = G.Services.UserInputService.JumpRequest:Connect(function()
        if states.infiniteJump then
            local hum = GetHumanoid()
            if hum then
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end
    end)

    -- Physics, Movement & Fly Loop
    S.Runtime.connections[#S.Runtime.connections + 1] = G.Services.RunService.Stepped:Connect(function()
        if not S.Runtime.running then return end
        local char = GetCharacter()
        if not char then return end

        local hum = char:FindFirstChildOfClass("Humanoid")
        local root = char:FindFirstChild("HumanoidRootPart")

        if states.noclip then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") and part.CanCollide then
                    part.CanCollide = false
                end
            end
        end

        if hum then
            if states.customSpeed then
                hum.WalkSpeed = states.walkSpeed
            end
            if states.customJump then
                hum.UseJumpPower = true
                hum.JumpPower = states.jumpPower
            end
            if states.antiRagdoll then
                local st = hum:GetState()
                if st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.FallingDown then
                    hum:ChangeState(Enum.HumanoidStateType.GettingUp)
                end
                if hum.PlatformStand and not states.fly then
                    hum.PlatformStand = false
                end
            end
        end

        if states.fly and root and hum then
            local bv = root:FindFirstChild("HubFlyBV")
            if not bv then
                bv = create("BodyVelocity", {
                    Name = "HubFlyBV",
                    MaxForce = G.Math.v3(1e8, 1e8, 1e8),
                    Velocity = Vector3.zero,
                    Parent = root
                })
            end

            local bg = root:FindFirstChild("HubFlyBG")
            if not bg then
                bg = create("BodyGyro", {
                    Name = "HubFlyBG",
                    MaxTorque = G.Math.v3(1e8, 1e8, 1e8),
                    P = 9e4,
                    CFrame = Camera.CFrame,
                    Parent = root
                })
            end

            bg.CFrame = Camera.CFrame

            local moveDir = hum.MoveDirection
            local flyVec = Vector3.zero

            if moveDir.Magnitude > 0 then
                local camCF = Camera.CFrame
                local flatLook = G.Math.v3(camCF.LookVector.X, 0, camCF.LookVector.Z)
                local flatRight = G.Math.v3(camCF.RightVector.X, 0, camCF.RightVector.Z)
                if flatLook.Magnitude > 0.01 then flatLook = flatLook.Unit end
                if flatRight.Magnitude > 0.01 then flatRight = flatRight.Unit end

                local forwardAmount = moveDir:Dot(flatLook)
                local rightAmount = moveDir:Dot(flatRight)

                flyVec = (camCF.LookVector * forwardAmount + camCF.RightVector * rightAmount)
            end

            if not G.Services.UserInputService:GetFocusedTextBox() then
                if G.Services.UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                    flyVec += G.Math.v3(0, 1, 0)
                end
                if G.Services.UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or G.Services.UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
                    flyVec -= G.Math.v3(0, 1, 0)
                end
            end

            if flyVec.Magnitude > 0 then
                bv.Velocity = flyVec.Unit * (states.flySpeed or 65)
            else
                bv.Velocity = Vector3.zero
            end
        end

        if states.fullbright then
            G.Services.Lighting.Brightness = 2
            G.Services.Lighting.ClockTime = 14
            G.Services.Lighting.FogEnd = 100000
            G.Services.Lighting.GlobalShadows = false
            G.Services.Lighting.Ambient = G.Math.rgb(178, 178, 178)
            G.Services.Lighting.OutdoorAmbient = G.Math.rgb(178, 178, 178)
        end
    end)

    -- FPS Counter
    local frameCount = 0
    local frameTime = 0
    local currentFPS = 60

    S.Runtime.connections[#S.Runtime.connections + 1] = G.Services.RunService.RenderStepped:Connect(function(dt)
        if not S.Runtime.running then return end
        frameCount = frameCount + 1
        frameTime = frameTime + dt
        if frameTime >= 1.0 then
            currentFPS = G.Math.clamp(G.Math.floor(frameCount / frameTime), 1, 999)
            frameCount = 0
            frameTime = 0
        end
    end)

    -- Watermark Update Loop
    task.spawn(function()
        while S.Runtime.running do
            task.wait(1.0)
            local ping = 0
            pcall(function()
                local net = G.Services.Stats and G.Services.Stats:FindFirstChild("Network")
                local ssi = net and net:FindFirstChild("ServerStatsItem")
                local dp = ssi and ssi:FindFirstChild("Data Ping")
                if dp and dp.GetValue then ping = G.Math.floor(dp:GetValue()) end
            end)
            if ping <= 0 then
                pcall(function()
                    if player and player.GetNetworkPing then
                        ping = G.Math.floor(player:GetNetworkPing() * 1000)
                    end
                end)
            end
            if S.wmFrame and S.wmFrame:FindFirstChild("StatsTxt") then
                S.wmFrame.StatsTxt.Text = string.format("HUB  |  FPS: %d  |  Ping: %dms", currentFPS, math.max(1, ping))
            end
        end
    end)

    -- Automation, Combat & Status Loop
    task.spawn(function()
        while S.Runtime.running do
            pcall(function()
                local myTycoon = GetMyTycoon()
                local myRawMoney = GetRawMoney(player)
                local cratesFolder = player:FindFirstChild("Crates")
                local cashCratesCount = cratesFolder and cratesFolder:FindFirstChild("Cash") and cratesFolder.Cash.Value or 0
                local gearCratesCount = cratesFolder and cratesFolder:FindFirstChild("Gear") and cratesFolder.Gear.Value or 0
                local mapCratesCount = CrateParent and #CrateParent:GetChildren() or 0

                if myTycoon then
                    local toCollectVal = myTycoon:FindFirstChild("CurrencyToCollect")
                    local toCollect = toCollectVal and toCollectVal.Value or 0
                    local purchased = myTycoon:FindFirstChild("PurchasedObjects")
                    local boughtCount = purchased and #purchased:GetChildren() or 0
                    local buyable = GetBuyableButtons(myTycoon, states.ignoreGamepassButtons)
                    local nextBtnText = (#buyable > 0) and string.format("%s (💎%s)", buyable[1].Name, FormatNumber(buyable[1].Price)) or "All Unlocked!"

                    TycoonStatusLabel.Text = string.format(
                        "<b>Tycoon:</b> %s  |  <b>Balance:</b> 💎 %s (%d)\n" ..
                        "<b>Collector:</b> 💎 %s  |  <b>Bought:</b> %d  |  <b>Available Buttons:</b> %d\n" ..
                        "<b>Next Cheapest:</b> %s\n" ..
                        "<b>Map Crates:</b> %d  |  <b>Your Crates:</b> Cash: %d / Gear: %d",
                        myTycoon.Name, FormatNumber(myRawMoney), myRawMoney,
                        FormatNumber(toCollect), boughtCount, #buyable,
                        nextBtnText,
                        mapCratesCount, cashCratesCount, gearCratesCount
                    )

                    if states.autoCollectCash and toCollect > 0 then
                        local essentials = myTycoon:FindFirstChild("Essentials")
                        local giver = essentials and essentials:FindFirstChild("Giver")
                        if giver then
                            TouchPart(giver, 0.14)
                        end
                    end

                    if states.autoBuyButtons and #buyable > 0 then
                        for _, btnData in ipairs(buyable) do
                            if GetRawMoney(player) >= btnData.Price then
                                TouchPart(btnData.Head, 0.14)
                                task.wait(0.15)
                                break
                            end
                        end
                    end
                else
                    TycoonStatusLabel.Text = string.format(
                        "<b>Tycoon:</b> None (For Hire)  |  <b>Balance:</b> 💎 %s\n" ..
                        "<b>Map Crates:</b> %d  |  <b>Your Crates:</b> Cash: %d / Gear: %d",
                        FormatNumber(myRawMoney),
                        mapCratesCount, cashCratesCount, gearCratesCount
                    )
                end

                if states.autoGrabCrates and mapCratesCount > 0 then
                    GrabAllCratesAtOnce(true)
                end

                if states.autoOpenCashCrates and cashCratesCount > 0 and EventsFolder and EventsFolder:FindFirstChild("OpenCrate") then
                    EventsFolder.OpenCrate:FireServer("Cash")
                end

                if states.autoOpenGearCrates and gearCratesCount > 0 and EventsFolder and EventsFolder:FindFirstChild("OpenCrate") then
                    EventsFolder.OpenCrate:FireServer("Gear")
                end

                if states.hitboxExpander then
                    UpdateHitboxes(false)
                end

                if states.killAura then
                    RunKillAura()
                end

                UpdateESP()

                if pageMisc.Visible and TycoonsFolder then
                    local lines = {}
                    for _, tName in ipairs(TYCOON_NAMES) do
                        local t = TycoonsFolder:FindFirstChild(tName)
                        if t then
                            local ownerVal = t:FindFirstChild("Owner")
                            local ownerName = (ownerVal and ownerVal.Value and ownerVal.Value.Name) or "FREE"
                            local colVal = t:FindFirstChild("CurrencyToCollect")
                            local colCash = colVal and FormatNumber(colVal.Value) or "0"
                            local pObjs = t:FindFirstChild("PurchasedObjects")
                            local pCount = pObjs and #pObjs:GetChildren() or 0
                            table.insert(lines, string.format("• <b>%s</b>: %s | Collector: 💎%s | Objects: %d", tName, ownerName, colCash, pCount))
                        end
                    end
                    AllTycoonsInspector.Text = table.concat(lines, "\n")
                end
            end)

            task.wait(0.28)
        end
    end)

    local unloadTable = {
        unload = function()
            pcall(function()
                S.Runtime.running = false
                CleanupAllGameplayEffects()
                S.ScreenGui:Destroy()
                if NotificationGui then NotificationGui:Destroy() end
                for _, conn in ipairs(S.Runtime.connections) do if conn.Connected then conn:Disconnect() end end
                table.clear(S.Runtime.connections)
            end)
        end
    }
    if getgenv then getgenv()._HUB_CLEAN_ACTIVE = unloadTable end
    _G._HUB_CLEAN_ACTIVE = unloadTable

    showNotification(string.format(getText("tipToggle"), states.menuKey), "Info")
end

BuildHubUI()
