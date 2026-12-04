-- Защита от дублирования интерфейса
if getgenv()._HUB_CLEAN_ACTIVE and type(getgenv()._HUB_CLEAN_ACTIVE.unload) == "function" then
    pcall(getgenv()._HUB_CLEAN_ACTIVE.unload)
    task.wait(0.15)
end
local function RunEvadeHub()
-- === СЕРВИСЫ И УТИЛИТЫ ===
local G = {
    Services = {
        Players = game:GetService("Players"),
        TweenService = game:GetService("TweenService"),
        UserInputService = game:GetService("UserInputService"),
        RunService = game:GetService("RunService"),
        Stats = game:GetService("Stats"),
        Workspace = game:GetService("Workspace")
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

-- Хранилище состояний переключателей и настроек
local states = {
    language = "English",
    menuKey = "F1",
    watermark = true
}

local LOCALIZATION = {
    English = {
        tabMain = "MAIN",
        tabVisuals = "VISUALS",
        tabMovement = "MOVEMENT",
        tabSurvival = "SURVIVAL",
        tabPlayers = "PLAYERS",
        tabTeleport = "TELEPORT",
        tabMisc = "MISC",
        tabSettings = "SETTINGS",

        titleAlert = "ALERT",
        titleWarning = "WARNING",
        titleSuccess = "SUCCESS",
        titleInfo = "NOTIFICATION",

        searchPlaceholder = "Search features...",
        tipToggle = "Tip: Press %s to Toggle Menu",

        modalCloseTitle = "EXIT MENU",
        modalCloseDesc = "Are you sure you want to unload and close the interface?",
        modalBtnConfirm = "Exit",
        modalBtnCancel = "Cancel",

        langBtn = "Language: English",
        menuKeyBtn = "Menu Keybind: ",
        pressAnyKey = "Press any key...",
        btnViewChangelog = "View Changelog",
        dropSelectAll = "ALL",
        dropClearAll = "RESET",

        divStatus = "STATUS",
        divQuick = "QUICK ACTIONS",
        divRound = "ROUND & NEXTBOTS",
        divEsp = "ESP",
        divColors = "COLORS",
        divRadar = "RADAR",
        divLight = "LIGHTING",
        divSpeed = "SPEED & JUMP",
        divFly = "FLY & NOCLIP",
        divPhys = "PHYSICS",
        divProtect = "PROTECTION",
        divFarm = "AUTO FARM & UTILITIES",
        divRevive = "REVIVE & RESPAWN",
        divPlayers = "PLAYERS",
        divBots = "NEXTBOTS",
        divMapPoints = "MAP POINTS",
        divPos = "SAVED POSITIONS",
        divUi = "INTERFACE",
        divServer = "SERVER & MAP",
        divMenu = "MENU",

        espPlayers = "Players",
        espNextbots = "Nextbots",
        espCollect = "Collectables",
        espDeployables = "Deployables",
        espItems = "Ground items",
        espTickets = "Tickets",
        espPortals = "Portals",
        espDoors = "Map objects",
        espSafe = "Safe zones",
        espSpawns = "Spawns",
        espTracers = "Tracers",
        espHighlight = "Model highlights",
        espDist = "Distance in label",
        espHP = "Health in label",

        radar = "Enable radar",
        fullbright = "Fullbright",
        nofx = "Remove post FX",
        fovOn = "Change FOV",

        speedOn = "Walk speed",
        boostOn = "Speed boost",
        jumpOn = "Jump power",
        infJump = "Infinite jump",
        fly = "Fly (WASD + Space/Ctrl)",
        noclip = "Noclip",
        antiFling = "Anti-fling",
        gravityOn = "Change gravity",

        god = "God mode (local)",
        alarm = "Nextbot proximity alarm",
        autoEscape = "Auto-escape from nextbot",
        autoFarm = "Auto-collect collectables",
        antiAfk = "Anti-AFK",
        instantRespawn = "Instant self-respawn",
        autoRevive = "Auto-revive downed",
        autoReviveV1 = "Auto revive v1 (carry to SafeZone)",
        autoReviveNative = "Auto-revive (native, no items)",
        reviveAnyDist = "Revive from any distance",
        btnReviveV1 = "Carry -> SafeZone",
        btnReviveNative = "Revive now (native)",
        respawnReturn = "Return to death spot",

        hideUI = "Hide game UI",
        hideAcc = "Hide character accessories",
        playerLight = "Light around character",
        charScaleOn = "Change character size",
        rangeBypass = "Bypass VerifyRange",
        watermark = "Watermark (FPS / Ping)",

        maxDist = "Max distance",
        radarRange = "Radar range",
        fov = "FOV",
        speed = "Walk speed",
        boost = "Boost force",
        jump = "Jump power",
        flySpeed = "Fly speed",
        gravity = "Gravity",
        alarmDist = "Alarm distance",
        escapeDist = "Escape distance",
        farmDist = "Search distance",
        farmRadius = "Collect radius",
        charScale = "Scale",

        btnReconnect = "Reconnect to server",
        btnCopyJob = "Copy Job ID",
        btnServerHop = "Server hop",
        btnUnload = "Unload hub",
        btnEmergency = "Emergency TP from nextbot",
        btnCollectNear = "Collect nearby",
        btnStatus = "Check status",
        btnReviveNear = "Revive nearest",
        btnReviveAll = "Revive all downed",
        btnSelfRespawn = "Self respawn",
        btnTpPlayer = "Teleport to player",
        btnSpectate = "Spectate player",
        btnCopyNick = "Copy nickname",
        btnRefreshBots = "Refresh list",
        btnTpBot = "Teleport to nextbot",
        btnLookBot = "Look at nextbot",
        btnSpawn = "Map spawn",
        btnSafeZone = "SafeZone (camping)",
        btnNearestCollect = "Nearest collectable",
        btnRandomCollect = "Random collectable",
        btnNearestSafe = "Nearest SafeZone",
        btnTpCursor = "Teleport to cursor",
        btnSavePos = "Save current position",
        btnReturnPos = "Return to saved position",
        btnCopyMap = "Copy map name",
        btnCopyRegion = "Copy server region",

        dashInfo = "Loading...",
        dashStats = "Loading...",
        dashServer = "Loading...",
        dashRound = "Loading...",
        farmStatus = "Auto farm: off",
        playerList = "Loading...",
        nextbotList = "Loading...",
        playerPick = "Player",
        nextbotPick = "Nextbot",

        colPlayers = "Players",
        colNextbots = "Nextbots",
        colCollect = "Collectables",
        colItems = "Items",
        colDeploy = "Deployables",
        colDoors = "Map objects",

        noteIntro = "ESP, radar, auto-farm, fast auto-escape.\nServer-side checks may still limit actions.",
        noteEsp = "Labels use BillboardGui: visible at any distance, survive screenshots.",
        noteRadar = "Blue — players, red — nextbots, pink — collectables,\norange — deployables.",
        noteEscape = "Auto-escape searches for floor inside the map, outside camping\nzones and away from nextbots.",
        noteFarm = "Auto-farm pauses when a nextbot gets close.\nGlorp Cat is treated as a collectable (+4 Wisps), not a nextbot.",
        noteRevive = "Instant respawn: on Downed the hub requests player mode\nand returns you to the death spot. Revive uses Interact;\nany-distance follows the downed player and returns after.\nServer-enforced revive hold is 1.5s, so a teammate revive is never 0s.\nAuto revive v1: carries the downed player into a SafeZone, drops\nthere, revives, and then leaves the zone.\nNative auto-revive: no items; starts from any distance, then a brief\nblink at the finish (server hold stays 1.5s).",
        noteZones = "SafeZone = camping zone: safe to stand,\nbut no money is awarded there.",
        noteVerify = "Teleport may fail: the server validates movement and range.",
        noteRange = "The client tells the server the distance is correct.\nMay be considered an exploit — enable consciously.",
        noteUnload = "Unload turns off ESP, lighting, fly and restores game settings."
    },
    Russian = {
        tabMain = "ГЛАВНАЯ",
        tabVisuals = "ВИЗУАЛЫ",
        tabMovement = "ДВИЖЕНИЕ",
        tabSurvival = "ВЫЖИВАНИЕ",
        tabPlayers = "ИГРОКИ",
        tabTeleport = "ТЕЛЕПОРТ",
        tabMisc = "ПРОЧЕЕ",
        tabSettings = "НАСТРОЙКИ",

        titleAlert = "ТРЕВОГА",
        titleWarning = "ВНИМАНИЕ",
        titleSuccess = "УСПЕХ",
        titleInfo = "ИНФОРМАЦИЯ",

        searchPlaceholder = "Поиск функций...",
        tipToggle = "Подсказка: Нажми %s для меню",

        modalCloseTitle = "ЗАКРЫТЬ МЕНЮ?",
        modalCloseDesc = "Вы уверены, что хотите полностью выгрузить и закрыть интерфейс?",
        modalBtnConfirm = "Выйти",
        modalBtnCancel = "Отмена",

        langBtn = "Язык: Русский",
        menuKeyBtn = "Клавиша Меню: ",
        pressAnyKey = "Нажмите клавишу...",
        btnViewChangelog = "Ченджлог",
        dropSelectAll = "ВСЕ",
        dropClearAll = "СБРОС",

        divStatus = "СОСТОЯНИЕ",
        divQuick = "БЫСТРЫЕ ДЕЙСТВИЯ",
        divRound = "РАУНД И НЕКСТБОТЫ",
        divEsp = "ESP",
        divColors = "ЦВЕТА",
        divRadar = "РАДАР",
        divLight = "ОСВЕЩЕНИЕ",
        divSpeed = "СКОРОСТЬ И ПРЫЖОК",
        divFly = "ПОЛЁТ И NOCLIP",
        divPhys = "ФИЗИКА",
        divProtect = "ЗАЩИТА",
        divFarm = "АВТО-СБОР И УТИЛИТЫ",
        divRevive = "ВОЗРОЖДЕНИЕ",
        divPlayers = "ИГРОКИ",
        divBots = "НЕКСТБОТЫ",
        divMapPoints = "ТОЧКИ КАРТЫ",
        divPos = "СОХРАНЁННЫЕ ПОЗИЦИИ",
        divUi = "ИНТЕРФЕЙС",
        divServer = "СЕРВЕР И КАРТА",
        divMenu = "МЕНЮ",

        espPlayers = "Игроки",
        espNextbots = "Некстботы",
        espCollect = "Коллектаблы",
        espDeployables = "Деплойменты",
        espItems = "Предметы на земле",
        espTickets = "Тикеты",
        espPortals = "Порталы",
        espDoors = "Объекты карты",
        espSafe = "Безопасные зоны",
        espSpawns = "Точки спавна",
        espTracers = "Трассеры",
        espHighlight = "Подсветка моделей",
        espDist = "Дистанция в подписи",
        espHP = "Здоровье в подписи",

        radar = "Включить радар",
        fullbright = "Fullbright",
        nofx = "Убрать пост-эффекты",
        fovOn = "Изменить FOV",

        speedOn = "Скорость ходьбы",
        boostOn = "Импульс скорости",
        jumpOn = "Высота прыжка",
        infJump = "Бесконечный прыжок",
        fly = "Полёт (WASD + Space/Ctrl)",
        noclip = "Noclip (сквозь стены)",
        antiFling = "Anti-fling",
        gravityOn = "Изменить гравитацию",

        god = "Бессмертие (локально)",
        alarm = "Сигнал о некстботе рядом",
        autoEscape = "Авто-побег от некстбота",
        autoFarm = "Авто-сбор коллектаблов",
        antiAfk = "Anti-AFK",
        instantRespawn = "Мгновенный self-respawn",
        autoRevive = "Авто-возрождение downed",
        autoReviveV1 = "Авто-возрождение v1 (перенос в SafeZone)",
        autoReviveNative = "Авто-возрождение (нативно, без предметов)",
        reviveAnyDist = "Возрождение с любой дистанции",
        btnReviveV1 = "Перенос -> SafeZone",
        btnReviveNative = "Возродить сейчас (нативно)",
        respawnReturn = "Возврат на место смерти",

        hideUI = "Скрыть игровой интерфейс",
        hideAcc = "Скрыть аксессуары",
        playerLight = "Свет вокруг персонажа",
        charScaleOn = "Изменить размер персонажа",
        rangeBypass = "Обход VerifyRange",
        watermark = "Водяной знак (FPS / Ping)",

        maxDist = "Макс. дистанция",
        radarRange = "Дальность радара",
        fov = "FOV",
        speed = "Скорость ходьбы",
        boost = "Импульс",
        jump = "Прыжок",
        flySpeed = "Скорость полёта",
        gravity = "Гравитация",
        alarmDist = "Дистанция сигнала",
        escapeDist = "Дистанция побега",
        farmDist = "Дистанция поиска",
        farmRadius = "Радиус сбора",
        charScale = "Размер",

        btnReconnect = "Переподключиться к серверу",
        btnCopyJob = "Скопировать Job ID",
        btnServerHop = "Сервер-хоп",
        btnUnload = "Выгрузить хаб",
        btnEmergency = "Экстренный ТП от некстбота",
        btnCollectNear = "Собрать коллектаблы рядом",
        btnStatus = "Проверить состояние",
        btnReviveNear = "Возродить ближайшего",
        btnReviveAll = "Возродить всех",
        btnSelfRespawn = "Self-respawn",
        btnTpPlayer = "Телепорт к игроку",
        btnSpectate = "Наблюдать за игроком",
        btnCopyNick = "Скопировать ник",
        btnRefreshBots = "Обновить список",
        btnTpBot = "Телепорт к некстботу",
        btnLookBot = "Смотреть на некстбота",
        btnSpawn = "К спавну карты",
        btnSafeZone = "К безопасной зоне (кемпинг)",
        btnNearestCollect = "К ближайшему коллектаблу",
        btnRandomCollect = "К случайному коллектаблу",
        btnNearestSafe = "К ближайшей SafeZone",
        btnTpCursor = "Телепорт к курсору",
        btnSavePos = "Сохранить текущую позицию",
        btnReturnPos = "Вернуться на сохранённую позицию",
        btnCopyMap = "Скопировать название карты",
        btnCopyRegion = "Скопировать регион сервера",

        dashInfo = "Загрузка...",
        dashStats = "Загрузка...",
        dashServer = "Загрузка...",
        dashRound = "Загрузка...",
        farmStatus = "Авто-сбор: выкл",
        playerList = "Загрузка...",
        nextbotList = "Загрузка...",
        playerPick = "Игрок",
        nextbotPick = "Некстбот",

        colPlayers = "Игроки",
        colNextbots = "Некстботы",
        colCollect = "Коллектаблы",
        colItems = "Предметы",
        colDeploy = "Деплойменты",
        colDoors = "Объекты карты",

        noteIntro = "ESP, радар, авто-сбор и авто-побег.\nСерверные проверки могут ограничивать действия.",
        noteEsp = "Подписи на BillboardGui: видны на любом расстоянии и в скриншотах.",
        noteRadar = "Синие — игроки, красные — некстботы, розовые —\nколлектаблы, оранжевые — деплойменты.",
        noteEscape = "Авто-побег ищет пол внутри карты, вне кемпинг-зон\nи подальше от некстботов.",
        noteFarm = "При опасности некстбота авто-сбор ставится на паузу.\nGlorp Cat считается коллектаблом (+4 Wisps), а не некстботом.",
        noteRevive = "Мгновенный респавн: при Downed хаб запрашивает player mode\nи возвращает на место смерти. Возрождение идёт через Interact;\nдля любой дистанции хаб следует за downed и возвращает назад.\nСервер требует 1.5с удержания, поэтому ревайв союзника не бывает 0с.\nАвто-возрождение v1: переносит downed в SafeZone (кемпинг),\nотпускает там, возрождает и уходит из зоны.\nНативное авто-возрождение: без предметов; старт с любой дистанции,\nкороткий блинк на финише (серверное удержание всё те же 1.5с).",
        noteZones = "SafeZone = кемпинг-зона: стоять безопасно,\nно награды не начисляются.",
        noteVerify = "Телепорт может не сработать: сервер проверяет перемещение и дистанцию.",
        noteRange = "Клиент отвечает серверу, что дистанция корректна.\nМожет считаться эксплойтом — включай осознанно.",
        noteUnload = "Выгрузка отключает ESP, свет, полёт и возвращает настройки игры."
    }
}

local function getText(key)
    local lang = states.language or "Russian"
    return (LOCALIZATION[lang] and LOCALIZATION[lang][key]) or (LOCALIZATION.Russian and LOCALIZATION.Russian[key]) or key
end

-- Вспомогательные функции UI
local function create(className, properties, children)
    local obj = Instance.new(className)
    for k, v in pairs(properties or {}) do obj[k] = v end
    if children then for _, child in ipairs(children) do child.Parent = obj end end
    return obj
end

local function cCorner(r, p) return create("UICorner", {CornerRadius = G.Math.ud(0, r or 8), Parent = p}) end
local function cStroke(c, t, p) return create("UIStroke", {Color = c or G.Math.rgb(55, 55, 65), Thickness = t or 1, Parent = p}) end
local function cTextConstraint(minS, maxS, p)
    return create("UITextSizeConstraint", {
        MinTextSize = minS or 8,
        MaxTextSize = maxS or 11,
        Parent = p
    })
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

-- Удаление старых окон
pcall(function()
    local p = getGuiParent()
    if p then
        local old = p:FindFirstChild("CleanHub_BW_Main")
        if old then old:Destroy() end
        local oldNotif = p:FindFirstChild("CleanHub_Notifications")
        if oldNotif then oldNotif:Destroy() end
        local oldOverlay = p:FindFirstChild("EVH_OVERLAY")
        if oldOverlay then oldOverlay:Destroy() end
    end
end)

-- ====================================================================
--      ПОЛНОЕ И РАВНОМЕРНОЕ ЗАТЕМНЕНИЕ ВСЕХ ЭЛЕМЕНТОВ (UNIVERSAL FADE)
-- ====================================================================
local function setSmartFade(targetFrame, isFading)
    if not targetFrame then return end
    local tweenInfo = G.Math.tw(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local fadeDelta = isFading and 0.20 or 0 -- Мягкое смещение полупрозрачности для всех объектов

    -- Затухание самого корневого фрейма
    pcall(function()
        if isFading then
            if targetFrame:GetAttribute("BaseBgTrans") == nil then
                targetFrame:SetAttribute("BaseBgTrans", targetFrame.BackgroundTransparency)
            end
            G.Services.TweenService:Create(targetFrame, tweenInfo, {BackgroundTransparency = 0.20}):Play()
        else
            local base = targetFrame:GetAttribute("BaseBgTrans") or 0
            G.Services.TweenService:Create(targetFrame, tweenInfo, {BackgroundTransparency = base}):Play()
            targetFrame:SetAttribute("BaseBgTrans", nil)
        end
    end)

    -- Рекурсивное затухание для всех внутренних элементов (кнопки, слайдеры, текст, галочки, обводка)
    for _, obj in ipairs(targetFrame:GetDescendants()) do
        pcall(function()
            -- 1. Фон фреймов, кнопок и полей ввода
            if obj:IsA("GuiObject") then
                if isFading then
                    if obj:GetAttribute("BaseBgTrans") == nil then
                        obj:SetAttribute("BaseBgTrans", obj.BackgroundTransparency)
                    end
                    local baseBg = obj:GetAttribute("BaseBgTrans")
                    if baseBg < 0.95 then
                        local targetVal = G.Math.clamp(baseBg + fadeDelta, 0, 1)
                        G.Services.TweenService:Create(obj, tweenInfo, {BackgroundTransparency = targetVal}):Play()
                    end
                else
                    local baseBg = obj:GetAttribute("BaseBgTrans")
                    if baseBg ~= nil then
                        G.Services.TweenService:Create(obj, tweenInfo, {BackgroundTransparency = baseBg}):Play()
                        obj:SetAttribute("BaseBgTrans", nil)
                    end
                end
            end

            -- 2. Текст
            if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                if isFading then
                    if obj:GetAttribute("BaseTxtTrans") == nil then
                        obj:SetAttribute("BaseTxtTrans", obj.TextTransparency)
                    end
                    local baseTxt = obj:GetAttribute("BaseTxtTrans")
                    if baseTxt < 0.95 then
                        local targetVal = G.Math.clamp(baseTxt + fadeDelta, 0, 1)
                        G.Services.TweenService:Create(obj, tweenInfo, {TextTransparency = targetVal}):Play()
                    end
                else
                    local baseTxt = obj:GetAttribute("BaseTxtTrans")
                    if baseTxt ~= nil then
                        G.Services.TweenService:Create(obj, tweenInfo, {TextTransparency = baseTxt}):Play()
                        obj:SetAttribute("BaseTxtTrans", nil)
                    end
                end
            end

            -- 3. Иконки и картинки
            if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
                if isFading then
                    if obj:GetAttribute("BaseImgTrans") == nil then
                        obj:SetAttribute("BaseImgTrans", obj.ImageTransparency)
                    end
                    local baseImg = obj:GetAttribute("BaseImgTrans")
                    if baseImg < 0.95 then
                        local targetVal = G.Math.clamp(baseImg + fadeDelta, 0, 1)
                        G.Services.TweenService:Create(obj, tweenInfo, {ImageTransparency = targetVal}):Play()
                    end
                else
                    local baseImg = obj:GetAttribute("BaseImgTrans")
                    if baseImg ~= nil then
                        G.Services.TweenService:Create(obj, tweenInfo, {ImageTransparency = baseImg}):Play()
                        obj:SetAttribute("BaseImgTrans", nil)
                    end
                end
            end

            -- 4. Обводка (UIStroke)
            if obj:IsA("UIStroke") then
                if isFading then
                    if obj:GetAttribute("BaseStrokeTrans") == nil then
                        obj:SetAttribute("BaseStrokeTrans", obj.Transparency)
                    end
                    local baseStroke = obj:GetAttribute("BaseStrokeTrans")
                    if baseStroke < 0.95 then
                        local targetVal = G.Math.clamp(baseStroke + fadeDelta, 0, 1)
                        G.Services.TweenService:Create(obj, tweenInfo, {Transparency = targetVal}):Play()
                    end
                else
                    local baseStroke = obj:GetAttribute("BaseStrokeTrans")
                    if baseStroke ~= nil then
                        G.Services.TweenService:Create(obj, tweenInfo, {Transparency = baseStroke}):Play()
                        obj:SetAttribute("BaseStrokeTrans", nil)
                    end
                end
            end
        end)
    end
end

-- Адаптивный Drag & Drop (поддерживает пальцы на телефонах и мышь на ПК)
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
--                  СИСТЕМА УВЕДОМЛЕНИЙ (TOASTS)
-- ====================================================================
local NotificationGui = create("ScreenGui", {
    Name = "CleanHub_Notifications",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    Parent = getGuiParent()
})

local NOTIFY_COLORS = {
    Info = G.Math.rgb(240, 240, 250),
    Success = G.Math.rgb(255, 255, 255),
    Warning = G.Math.rgb(220, 220, 230),
    Error = G.Math.rgb(255, 75, 75),
    Background = G.Math.rgb(18, 18, 22),
    Stroke = G.Math.rgb(50, 50, 60)
}

local activeToastList = {}
local function getToastResponsiveConfig()
    local cam = G.Services.Workspace.CurrentCamera or Camera
    local vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
    local isSmall = vp.X < 750 or isTouchDevice
    local cardWidth = isSmall and G.Math.clamp(G.Math.floor(vp.X * 0.42), 200, 250) or 290
    local cardHeight = isSmall and 48 or 56

    return {
        CARD_WIDTH = cardWidth,
        CARD_HEIGHT = cardHeight,
        PADDING = isSmall and 6 or 8,
        OFFSET_X = isSmall and 10 or 20,
        OFFSET_Y = isSmall and 12 or 22,
        ANIM_TIME = 0.3,
        TITLE_SIZE = isSmall and 11 or 12,
        DESC_SIZE = isSmall and 9 or 11,
        BAR_WIDTH = 3,
        MAX_STACK = 4,
        isSmall = isSmall
    }
end

local function repositionToasts()
    local cfg = getToastResponsiveConfig()
    local y = cfg.OFFSET_Y
    for _, data in ipairs(activeToastList) do
        local targetPos = G.Math.ud2(1, -(cfg.CARD_WIDTH + cfg.OFFSET_X), 0, y)
        G.Services.TweenService:Create(data.frame, G.Math.tw(0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Position = targetPos
        }):Play()
        y = y + (data.height or cfg.CARD_HEIGHT) + cfg.PADDING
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

    local msgText = tostring(message)
    local approxChar = math.max(12, cfg.CARD_WIDTH / (cfg.DESC_SIZE * 0.56))
    local lines = 0
    for segment in string.gmatch(msgText .. "\n", "(.-)\n") do
        lines = lines + math.max(1, math.ceil(#segment / approxChar))
    end
    local descH = math.max(cfg.isSmall and 24 or 28, lines * (cfg.DESC_SIZE + 3))
    local cardH = G.Math.clamp(20 + descH + 12, cfg.CARD_HEIGHT, 170)

    local spawnY = cfg.OFFSET_Y
    for _, d in ipairs(activeToastList) do
        spawnY = spawnY + (d.height or cfg.CARD_HEIGHT) + cfg.PADDING
    end
    local startPos = G.Math.ud2(1, 40, 0, spawnY)
    local finalPos = G.Math.ud2(1, -(cfg.CARD_WIDTH + cfg.OFFSET_X), 0, spawnY)

    local frame = create("Frame", {
        Name = "Toast_" .. tick(),
        Size = G.Math.ud2(0, cfg.CARD_WIDTH, 0, cardH),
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
            Size = G.Math.ud2(1, -18, 0, cfg.isSmall and 14 or 18),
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
            Size = G.Math.ud2(1, -18, 0, descH),
            Position = G.Math.ud2(0, 12, 0, 20),
            BackgroundTransparency = 1,
            Text = tostring(message),
            TextColor3 = G.Math.rgb(215, 215, 225),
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
    local notifyData = { frame = frame, height = cardH }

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

    G.Services.TweenService:Create(frame, G.Math.tw(cfg.ANIM_TIME, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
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
--====================== STATE ======================--
local S
do
    local env = (type(getgenv) == "function" and getgenv()) or _G
    local st = env.EVADE_HUB_STATE
    if type(st) ~= "table" then st = {} end
    env.EVADE_HUB_STATE = st
    S = st
end

-- аккуратно снимаем прошлый запуск (если он был)
if type(S.unload) == "function" then pcall(S.unload) end
if S.lib then
    pcall(function() S.lib:Unload() end)
    S.lib = nil
end
if type(S.conns) == "table" then
    for _, c in ipairs(S.conns) do pcall(function() c:Disconnect() end) end
end
if type(S.drawings) == "table" then
    for _, d in ipairs(S.drawings) do pcall(function() d:Remove() end) end
end
if type(S.highlights) == "table" then
    for _, h in ipairs(S.highlights) do pcall(function() h:Destroy() end) end
end

S.gen = (S.gen or 0) + 1
local GEN = S.gen
S.alive = true
S.unloaded = false
S.unload = nil
S.drawings = {}
S.highlights = {}
S.conns = {}
S.esp = {}
S.uiSaved = nil
S.lightOrig = nil
S.atmoOrig = {}
S.fxOrig = {}
S.noclipOrig = {}
S.accSaved = nil
S.orig = nil
S.scaleOrig = {}
S.collectCache = {}
S.collectBlock = {}
S.collectTries = {}
S.nextbotMap = {}
S.nbListSig = nil
S.farmStatus = "выкл"
S.lastBeep = 0
S.downedConn = nil
S.downedPos = nil
S.downedMap = nil
S.respawnToken = 0
S.lastReviveName = nil
S.lastReviveAt = 0
S.nextReviveAt = 0
S.revivePending = {}
-- S.posSaved намеренно живёт между запусками

local F = {
    -- esp
    espPlayers = false, espNextbots = false, espItems = false, espTickets = false,
    espCollect = false, espPortals = false, espDeployables = false, espDoors = false,
    espSafe = false, espSpawns = false,
    espTracers = true, espHighlight = true, espDist = true, espHP = true,
    maxDist = 600,
    colPlayer = Color3.fromRGB(90, 190, 255),
    colNextbot = Color3.fromRGB(255, 70, 70),
    colItem = Color3.fromRGB(255, 205, 60),
    colCollect = Color3.fromRGB(255, 120, 255),
    colSafe = Color3.fromRGB(80, 255, 160),
    colDeploy = Color3.fromRGB(255, 150, 60),
    colDoor = Color3.fromRGB(120, 220, 255),
    -- radar
    radar = false, radarRange = 180,
    -- lighting
    fullbright = false, nofx = false,
    fovOn = false, fov = 90,
    -- movement
    boostOn = false, boost = 50, -- Спидхак (импульс)
    jumpOn = false, jump = 60,
    infJump = false,
    fly = false, flySpeed = 60,
    antiFling = false,
    gravityOn = false, gravity = 196.2,
    -- survival
    alarm = false, alarmDist = 120,
    autoEscape = false, escapeDist = 60,
    autoFarm = false, farmDist = 500, farmRadius = 10,
    instantRespawn = false, respawnReturn = true,
    autoRevive = false, reviveAnyDist = false, autoReviveV1 = false, autoReviveNative = false,
    -- misc
    hideUI = false, hideAcc = false, playerLight = false,
    charScaleOn = false, charScale = 1,
    antiAfk = true,
    rangeBypass = false,
}

--====================== SERVICES ======================--
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local UIS = game:GetService("UserInputService")
local VU = game:GetService("VirtualUser")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local SoundService = game:GetService("SoundService")
local CoreGui = game:GetService("CoreGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer

--====================== HUB UI HANDLE ======================--
local HubUI
--====================== HELPERS ======================--
local function notify(title, desc, time)
    pcall(function()
        showNotification(tostring(desc or ""), "Info", tostring(title or "EVADE"), time or 3)
    end)
end

local function setLabel(idx, text)
    if HubUI and HubUI.setLabel then pcall(HubUI.setLabel, idx, text) end
end

local function connect(sig, fn)
    local c
    c = sig:Connect(function(...)
        if not S.alive or S.gen ~= GEN then
            pcall(function() c:Disconnect() end)
            return
        end
        local ok, err = pcall(fn, ...)
        if not ok then warn("[EVADE] " .. tostring(err)) end
    end)
    table.insert(S.conns, c)
    return c
end

local function loop(fn, delay)
    task.spawn(function()
        while S.alive and S.gen == GEN do
            local ok, err = pcall(fn)
            if not ok then warn("[EVADE LOOP] " .. tostring(err)) end
            task.wait(delay or 0.1)
        end
    end)
end

local function trackDrawing(d)
    table.insert(S.drawings, d)
    return d
end

local function getChar()
    local c = LP.Character
    if c and c.Parent then return c end
    local f = Workspace:FindFirstChild("Players")
    if f then return f:FindFirstChild(LP.Name) end
    return nil
end

local function getHum()
    local c = getChar()
    if not c then return nil end
    return c:FindFirstChildOfClass("Humanoid")
end

local function getRoot()
    local c = getChar()
    if not c then return nil end
    return c:FindFirstChild("HumanoidRootPart") or c.PrimaryPart
end

local function getMap()
    return Workspace:FindFirstChild("Map")
end

local function getEffects()
    return Workspace:FindFirstChild("Effects")
end

local function partPos(inst)
    if not inst then return nil end
    if inst:IsA("BasePart") then return inst.Position end
    local p = inst.PrimaryPart
    if p then return p.Position end
    if inst.FindFirstChildWhichIsA then
        local b = inst:FindFirstChildWhichIsA("BasePart")
        if b then return b.Position end
    end
    return nil
end

-- Glorp Cat — безвредный ивентовый «нектбот»: исчезает от касания и даёт Wisps.
-- Поэтому он не должен попадать в угрозы, авто-побег, сигнал и список некстботов.
local function isGlorpCat(m)
    if not m or not m.Parent then return false end
    if Players:FindFirstChild(m.Name) then return false end
    local name = string.lower(tostring(m.Name))
    if string.find(name, "glorp", 1, true) then return true end
    for _, attr in ipairs({ "Tag", "Type", "Kind", "CollectableType", "NextbotName" }) do
        local v = m:GetAttribute(attr)
        if type(v) == "string" and string.find(string.lower(v), "glorp", 1, true) then
            return true
        end
    end
    return false
end

local function getGlorpCats()
    local list = {}
    local folder = Workspace:FindFirstChild("Players")
    if not folder then return list end
    for _, m in ipairs(folder:GetChildren()) do
        if isGlorpCat(m) then list[#list + 1] = m end
    end
    return list
end

local function getNextbots()
    local list = {}
    local folder = Workspace:FindFirstChild("Players")
    if folder then
        for _, m in ipairs(folder:GetChildren()) do
            if m:GetAttribute("AI") == true and not isGlorpCat(m) then
                table.insert(list, m)
            end
        end
    end
    return list
end

local function getNearestNextbot()
    local folder = Workspace:FindFirstChild("Players")
    if not folder then return nil, math.huge end
    local root = getRoot()
    local cam = Workspace.CurrentCamera
    local origin = root and root.Position or (cam and cam.CFrame.Position)
    if not origin then return nil, math.huge end
    local best, bestD = nil, math.huge
    for _, m in ipairs(folder:GetChildren()) do
        if m:GetAttribute("AI") == true and not isGlorpCat(m) then
            local p = partPos(m)
            if p then
                local d = (p - origin).Magnitude
                if d < bestD then best, bestD = m, d end
            end
        end
    end
    return best, bestD
end

local function getSafeZones()
    local m = getMap()
    local f = m and m:FindFirstChild("SafeZones")
    if not f then return {} end
    return f:GetChildren()
end

local function getSpawns()
    local m = getMap()
    local parts = m and m:FindFirstChild("Parts")
    local s = parts and parts:FindFirstChild("Spawns")
    if not s then return {} end
    return s:GetChildren()
end

local function getCollectables()
    local e = getEffects()
    local c = e and e:FindFirstChild("Collectables")
    if not c then return {} end
    local list = {}
    local interactables = c:FindFirstChild("Interactables")
    local function add(inst)
        if inst and (inst:IsA("Model") or inst:IsA("BasePart")) then
            list[#list + 1] = inst
        end
    end
    if interactables then
        for _, ch in ipairs(interactables:GetChildren()) do add(ch) end
    end
    for _, ch in ipairs(c:GetChildren()) do
        if ch ~= interactables then add(ch) end
    end
    return list
end

local function getDeployables()
    local e = getEffects()
    local d = e and e:FindFirstChild("Deployables")
    if not d then return {} end
    return d:GetChildren()
end

local function getMapInteractables()
    local m = getMap()
    local parts = m and m:FindFirstChild("Parts")
    local i = parts and parts:FindFirstChild("Interactables")
    if not i then return {} end
    return i:GetChildren()
end

local tpSeq = 0
local function tpTo(pos, silent)
    local root = getRoot()
    if not root or not pos then
        if not silent then notify("Телепорт", "Нет персонажа (ты в меню или мёртв).") end
        return false
    end
    local cf = root.CFrame
    root.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0)) * (cf - cf.Position)
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
    tpSeq += 1
    return true
end

local function fmtTime(sec)
    sec = math.max(0, math.floor(tonumber(sec) or 0))
    return string.format("%d:%02d", sec // 60, sec % 60)
end

local function newText(size, color)
    local t = Drawing.new("Text")
    t.Size = size
    t.Color = color
    t.Center = true
    t.Outline = true
    t.OutlineColor = Color3.new(0, 0, 0)
    t.Font = 2
    t.Visible = false
    trackDrawing(t)
    return t
end

--====================== SERVER STATE ======================--
local stateService
local function getStateService()
    if stateService then return stateService end
    local ok, svc = pcall(require, ReplicatedStorage.Services.Data.ServerStateRegistryService)
    if ok and type(svc) == "table" then stateService = svc end
    return stateService
end

local function stateGet(key)
    local svc = getStateService()
    if not svc then return nil end
    local ok, v = pcall(function() return svc:Get(key) end)
    if ok then return v end
    return nil
end

local function roundActive()
    if stateGet("RoundEnding") == true or stateGet("Voting") == true
        or stateGet("MapLoading") == true then
        return false
    end
    return tonumber(stateGet("RoundStatus")) == 2
end

--====================== COLLECTABLES ======================--
local collectablesService, collectContext
local function getCollectContext()
    if not collectablesService then
        local ok, svc = pcall(require, ReplicatedStorage.Services.Asset.CollectablesService)
        if ok and type(svc) == "table" then collectablesService = svc end
    end
    if not collectablesService or type(collectablesService.Contexts) ~= "table" then return nil end
    if collectContext and collectContext.Client == LP then return collectContext end
    for _, ctx in pairs(collectablesService.Contexts) do
        if ctx.Client == LP then
            collectContext = ctx
            return ctx
        end
    end
    return nil
end

local function getCollectTargets()
    local list = {}
    local ctx = getCollectContext()
    if ctx and type(ctx.CollectableIDs) == "table" then
        for id, cc in pairs(ctx.CollectableIDs) do
            if cc.Ready and not cc.Collected then
                local ok, model = pcall(function() return cc:GetCollectableModel() end)
                local p = ok and model and partPos(model)
                if p then
                    list[#list + 1] = {
                        id = id, client = cc, model = model, pos = p,
                        glorp = isGlorpCat(model),
                    }
                end
            end
        end
    end
    if #list == 0 then
        for _, m in ipairs(getCollectables()) do
            local p = partPos(m)
            if p then
                list[#list + 1] = { model = m, pos = p, glorp = isGlorpCat(m) }
            end
        end
    end
    for _, m in ipairs(getGlorpCats()) do
        local p = partPos(m)
        if p then list[#list + 1] = { model = m, pos = p, glorp = true } end
    end
    return list
end

local function countReadyCollectables()
    local ctx = getCollectContext()
    if not ctx or type(ctx.CollectableIDs) ~= "table" then return 0 end
    local n = 0
    for _, cc in pairs(ctx.CollectableIDs) do
        if cc.Ready and not cc.Collected then n += 1 end
    end
    return n
end

local function touchGlorp(t)
    local root = getRoot()
    if not root or not t or not t.pos then return false end
    root.CFrame = CFrame.new(t.pos + Vector3.new(0, 3, 0)) * (root.CFrame - root.CFrame.Position)
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
    tpSeq += 1
    return true
end

local function tryCollectTargets(radius)
    local root = getRoot()
    if not root then return 0 end
    local now = os.clock()
    local n = 0
    for _, t in ipairs(getCollectTargets()) do
        local inRange = (t.pos - root.Position).Magnitude <= radius
        if inRange and (t.client or t.glorp) then
            local key = t.id or t.model
            if now >= (S.collectBlock[key] or 0) then
                S.collectBlock[key] = now + (t.glorp and 1 or 2.5)
                local tries = (S.collectTries[key] or 0) + 1
                S.collectTries[key] = tries
                if tries > 6 then S.collectBlock[key] = now + 30 end
                n += 1
                if t.glorp then
                    task.spawn(function() touchGlorp(t) end)
                else
                    local cc = t.client
                    task.spawn(function()
                        pcall(function() cc:TryCollect() end)
                    end)
                end
            end
        end
    end
    return n
end

--====================== LIGHTING ======================--
local function refreshAtmosphere()
    local disable = F.fullbright or F.nofx
    for _, d in ipairs(Lighting:GetDescendants()) do
        if d:IsA("Atmosphere") then
            if disable then
                if S.atmoOrig[d] == nil then S.atmoOrig[d] = d.Density end
                d.Density = 0
            elseif S.atmoOrig[d] ~= nil then
                d.Density = S.atmoOrig[d]
                S.atmoOrig[d] = nil
            end
        end
    end
end

local function setFullbright(on)
    if on then
        if not S.lightOrig then
            S.lightOrig = {
                Brightness = Lighting.Brightness,
                ClockTime = Lighting.ClockTime,
                GlobalShadows = Lighting.GlobalShadows,
                FogEnd = Lighting.FogEnd,
                FogStart = Lighting.FogStart,
                Ambient = Lighting.Ambient,
                OutdoorAmbient = Lighting.OutdoorAmbient,
                ExposureCompensation = Lighting.ExposureCompensation,
                EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
                EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
            }
        end
        Lighting.Brightness = 3
        Lighting.ClockTime = 14
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 100000
        Lighting.FogStart = 0
        Lighting.Ambient = Color3.fromRGB(200, 200, 200)
        Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 200)
        Lighting.ExposureCompensation = 0
        Lighting.EnvironmentDiffuseScale = 0
        Lighting.EnvironmentSpecularScale = 0
    elseif S.lightOrig then
        for k, v in pairs(S.lightOrig) do
            pcall(function() Lighting[k] = v end)
        end
        S.lightOrig = nil
    end
    refreshAtmosphere()
end

local function setNoFX(on)
    local classes = {
        BloomEffect = true, BlurEffect = true, ColorCorrectionEffect = true,
        DepthOfFieldEffect = true, SunRaysEffect = true,
    }
    for _, d in ipairs(Lighting:GetDescendants()) do
        if classes[d.ClassName] then
            if on then
                if S.fxOrig[d] == nil then S.fxOrig[d] = d.Enabled end
                d.Enabled = false
            elseif S.fxOrig[d] ~= nil then
                d.Enabled = S.fxOrig[d]
                S.fxOrig[d] = nil
            end
        end
    end
    refreshAtmosphere()
end

--====================== NOCLIP ======================--
local function restoreNoclip()
    for p, v in pairs(S.noclipOrig) do
        if p.Parent then pcall(function() p.CanCollide = v end) end
    end
    S.noclipOrig = {}
end

--====================== FLY ======================--
local flyBV, flyBG

local function stopFly()
    if flyBV then pcall(function() flyBV:Destroy() end) flyBV = nil end
    if flyBG then pcall(function() flyBG:Destroy() end) flyBG = nil end
    local h = getHum()
    if h then pcall(function() h.PlatformStand = false end) end
end

local function startFly()
    local root = getRoot()
    local h = getHum()
    if not root or not h then return end
    stopFly()
    h.PlatformStand = true
    flyBV = Instance.new("BodyVelocity")
    flyBV.Name = "EVH_FLY"
    flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    flyBV.Velocity = Vector3.zero
    flyBV.Parent = root
    flyBG = Instance.new("BodyGyro")
    flyBG.Name = "EVH_FLYGYRO"
    flyBG.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
    flyBG.P = 1000
    flyBG.D = 50
    flyBG.CFrame = root.CFrame
    flyBG.Parent = root
end

local function updateFly()
    if not F.fly then return end
    local root = getRoot()
    if not root then
        stopFly()
        return
    end
    if not flyBV or not flyBV.Parent then
        startFly()
        if not flyBV then return end
    end
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local dir = Vector3.zero
    if UIS:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
    if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end
    if dir.Magnitude > 0 then dir = dir.Unit end
    flyBV.Velocity = dir * F.flySpeed
    flyBG.CFrame = CFrame.new(root.Position) * (cam.CFrame - cam.CFrame.Position)
end

--====================== UI / CHARACTER ======================--
local function setHideUI(on)
    local pg = LP:FindFirstChild("PlayerGui")
    if not pg then return end
    if on then
        S.uiSaved = S.uiSaved or {}
        for _, g in ipairs(pg:GetChildren()) do
            if g:IsA("ScreenGui") and S.uiSaved[g] == nil then
                S.uiSaved[g] = g.Enabled
                g.Enabled = false
            end
        end
    elseif S.uiSaved then
        for g, v in pairs(S.uiSaved) do
            if g.Parent then pcall(function() g.Enabled = v end) end
        end
        S.uiSaved = nil
    end
end

local function setHideAcc(on)
    local c = getChar()
    if not c then return end
    if on then
        S.accSaved = S.accSaved or {}
        for _, d in ipairs(c:GetDescendants()) do
            if d:IsA("Accessory") then
                local h = d:FindFirstChild("Handle")
                if h then
                    if S.accSaved[h] == nil then S.accSaved[h] = h.LocalTransparencyModifier end
                    h.LocalTransparencyModifier = 1
                end
            end
        end
    elseif S.accSaved then
        for h, v in pairs(S.accSaved) do
            if h.Parent then pcall(function() h.LocalTransparencyModifier = v end) end
        end
        S.accSaved = nil
    end
end

local plLight
local function setPlayerLight(on)
    if on then
        local root = getRoot()
        if root then
            if not plLight or not plLight.Parent or plLight.Parent ~= root then
                if plLight then pcall(function() plLight:Destroy() end) end
                plLight = Instance.new("PointLight")
                plLight.Name = "EVH_LIGHT"
                plLight.Brightness = 2
                plLight.Range = 40
                plLight.Color = Color3.fromRGB(255, 240, 200)
                plLight.Parent = root
            end
        end
    else
        if plLight then pcall(function() plLight:Destroy() end) plLight = nil end
        local root = getRoot()
        if root then
            local old = root:FindFirstChild("EVH_LIGHT")
            if old then old:Destroy() end
        end
    end
end

local function captureScale(h)
    if not h then return end
    S.scaleOrig = S.scaleOrig or {}
    if not S.scaleOrig[h] then
        S.scaleOrig[h] = {
            bodyDepth = h.BodyDepthScale,
            bodyWidth = h.BodyWidthScale,
            bodyHeight = h.BodyHeightScale,
            head = h.HeadScale,
        }
    end
end

local function applyCharScale(v)
    local h = getHum()
    if not h then return end
    captureScale(h)
    pcall(function()
        h.BodyDepthScale = v
        h.BodyWidthScale = v
        h.BodyHeightScale = v
        h.HeadScale = v
    end)
end

local function restoreCharScale()
    local h = getHum()
    if not h then return end
    local o = S.scaleOrig and S.scaleOrig[h]
    if o then
        pcall(function()
            h.BodyDepthScale = o.bodyDepth
            h.BodyWidthScale = o.bodyWidth
            h.BodyHeightScale = o.bodyHeight
            h.HeadScale = o.head
        end)
    else
        pcall(function()
            h.BodyDepthScale = 1
            h.BodyWidthScale = 1
            h.BodyHeightScale = 1
            h.HeadScale = 1
        end)
    end
end

--====================== ORIGINAL VALUES ======================--
local function captureOrig()
    S.orig = S.orig or {}
    local o = S.orig
    local cam = Workspace.CurrentCamera
    if o.fov == nil and cam then o.fov = cam.FieldOfView end
    if o.gravity == nil then o.gravity = Workspace.Gravity end
    local h = getHum()
    if h and o.hum == nil then
        o.hum = {
            walkSpeed = h.WalkSpeed,
            jumpPower = h.JumpPower,
            useJumpPower = h.UseJumpPower,
            jumpHeight = h.JumpHeight,
            breakJoints = h.BreakJointsOnDeath,
        }
    end
    return o
end

local function restoreHumanoid()
    local h = getHum()
    if not h then return end
    local oh = S.orig and S.orig.hum
    if not oh then return end
    h.WalkSpeed = oh.walkSpeed
    h.UseJumpPower = oh.useJumpPower
    h.JumpPower = oh.jumpPower
    h.JumpHeight = oh.jumpHeight
    h.BreakJointsOnDeath = oh.breakJoints
end

local function restoreCameraAndGravity(restoreFov, restoreGravity)
    local o = S.orig
    local cam = Workspace.CurrentCamera
    if restoreFov and o and o.fov and cam then cam.FieldOfView = o.fov end
    if restoreGravity and o and o.gravity then Workspace.Gravity = o.gravity end
end

--====================== VERIFY RANGE ======================--
local function defaultVerifyRange(tag, range)
    local char = getChar()
    if not char then return true end
    local root = char.PrimaryPart or char:FindFirstChild("HumanoidRootPart")
    if not root then return true end
    local folder = Workspace:FindFirstChild("Players")
    if not folder then return true end
    local target
    for _, v in ipairs(folder:GetChildren()) do
        if v:GetAttribute("Tag") == tag then
            target = v
            break
        end
    end
    if not target then return true end
    local tp = target.PrimaryPart or target:FindFirstChild("HumanoidRootPart")
    if not tp then return true end
    return (root.Position - tp.Position).Magnitude <= (tonumber(range) or 0)
end

local function getVerifyRangeEvent()
    local events = ReplicatedStorage:FindFirstChild("Events")
    return events and events:FindFirstChild("VerifyRange")
end

local function setRangeBypass(on)
    local ev = getVerifyRangeEvent()
    if not ev then return false end
    if on then
        local ok = pcall(function()
            ev.OnClientInvoke = function() return true end
        end)
        if ok then S.rangeHooked = true end
        return ok
    end
    if S.rangeHooked then
        pcall(function() ev.OnClientInvoke = defaultVerifyRange end)
        S.rangeHooked = false
    end
    return true
end

-- если прошлый запуск оставил подмену, вернуть нормальную проверку
if S.rangeHooked then
    setRangeBypass(false)
end

--====================== DOWNED / REVIVE ======================--
local function getInteractEvent()
    local events = ReplicatedStorage:FindFirstChild("Events")
    if not events then return nil end
    local flat = events:FindFirstChild("Interact")
    if flat then return flat end
    local character = events:FindFirstChild("Character")
    return character and character:FindFirstChild("Interact")
end

local function getChangePlayerModeEvent()
    local events = ReplicatedStorage:FindFirstChild("Events")
    if not events then return nil end
    local flat = events:FindFirstChild("SetPlayerMode")
    if flat then return flat end
    local playerFolder = events:FindFirstChild("Player")
    return playerFolder and playerFolder:FindFirstChild("ChangePlayerMode")
end

local characterService
local function getCharacterService()
    if characterService then return characterService end
    local ok, svc = pcall(require, ReplicatedStorage.Services.Asset.CharacterService)
    if ok and type(svc) == "table" then characterService = svc end
    return characterService
end

local function getDownedPlayers()
    local out = {}
    local svc = getCharacterService()
    if svc then
        for _, c in pairs(svc:GetCharacters()) do
            local model, dr = c.Model, c.DataRegistry
            if model and model.Parent and not c.Local and dr then
                local okD, downed = pcall(function() return dr:Get("Downed") end)
                local okC, carried = pcall(function() return dr:Get("Carried") end)
                local okR, ragdolling = pcall(function() return dr:Get("Ragdolling") end)
                local okB, being = pcall(function() return dr:Get("BeingRevived") end)
                local tag = model:GetAttribute("Tag")
                if okD and downed == true
                    and (not okC or (carried or 0) == 0)
                    and (not okR or not ragdolling)
                    and (not okB or not being)
                    and tag ~= nil
                    and model:GetAttribute("AI") ~= true then
                    local p = partPos(model)
                    if p then
                        out[#out + 1] = { model = model, name = model.Name, tag = tag, pos = p }
                    end
                end
            end
        end
        if #out > 0 then return out end
    end
    -- fallback, если CharacterService ещё не поднялся
    local folder = Workspace:FindFirstChild("Players")
    if folder then
        for _, m in ipairs(folder:GetChildren()) do
            local h = m:FindFirstChildOfClass("Humanoid")
            local tag = m:GetAttribute("Tag")
            if m:GetAttribute("AI") ~= true and tag ~= nil and h and h.Health <= 0 then
                local p = partPos(m)
                if p then
                    out[#out + 1] = { model = m, name = m.Name, tag = tag, pos = p }
                end
            end
        end
    end
    return out
end

local function fireInteract(action, targetTag, hold)
    local ev = getInteractEvent()
    if not ev or targetTag == nil then return false end
    if hold == nil then
        return pcall(function() ev:FireServer(action, targetTag) end)
    end
    return pcall(function() ev:FireServer(action, targetTag, hold) end)
end

local function fireInteractBare(action)
    local ev = getInteractEvent()
    if not ev then return false end
    return pcall(function() ev:FireServer(action) end)
end

local REVIVE_RANGE = 7

local function setReviveAnyDist(on)
    F.reviveAnyDist = on == true
    return true
end

local function getReviveLength()
    local svc = getCharacterService()
    local lc = svc and svc:GetLocalCharacter()
    local len = lc and lc.DataRegistry and lc.DataRegistry:Get("ReviveLength")
    return tonumber(len) or 1.5
end

local function tagDowned(tag)
    local svc = getCharacterService()
    if svc then
        for _, c in pairs(svc:GetCharacters()) do
            local m, dr = c.Model, c.DataRegistry
            if m and m:GetAttribute("Tag") == tag and dr then
                local ok, downed = pcall(function() return dr:Get("Downed") end)
                return ok and downed == true
            end
        end
    end
    local folder = Workspace:FindFirstChild("Players")
    if folder then
        for _, m in ipairs(folder:GetChildren()) do
            if m:GetAttribute("Tag") == tag then
                local h = m:FindFirstChildOfClass("Humanoid")
                return h ~= nil and h.Health <= 0
            end
        end
    end
    return false
end

local function selfDowned()
    local ch = getChar()
    if not ch then return true end
    if ch:GetAttribute("Downed") == true then return true end
    local svc = getCharacterService()
    local lc = svc and svc:GetLocalCharacter()
    local dr = lc and lc.DataRegistry
    if dr then
        local okD, downed = pcall(function() return dr:Get("Downed") end)
        if okD and downed == true then return true end
        local okDead, dead = pcall(function() return dr:Get("Dead") end)
        if okDead and dead == true then return true end
        local okHp, hp = pcall(function() return dr:Get("Health") end)
        if okHp and (tonumber(hp) or 0) <= 0 then return true end
    end
    local h = ch:FindFirstChildOfClass("Humanoid")
    if h and h.Health <= 0 then return true end
    return false
end

local function reviveLog(msg)
    if not S.reviveLog then S.reviveLog = {} end
    table.insert(S.reviveLog, tostring(msg))
    while #S.reviveLog > 40 do
        table.remove(S.reviveLog, 1)
    end
end

local function reviveOneCore(target, instant)
    if not target then return false end
    local tag = type(target) == "table" and target.tag or target
    local model = type(target) == "table" and target.model or nil
    if tag == nil then return false end
    local root = getRoot()
    local p = (model and partPos(model)) or (type(target) == "table" and target.pos) or nil
    if not root or not p then return false end
    if selfDowned() then
        reviveLog("skip " .. tostring(tag) .. ": self downed")
        return false, (root.Position - p).Magnitude, "self"
    end

    local dist = (root.Position - p).Magnitude
    local needTp = dist > REVIVE_RANGE
    reviveLog(string.format("try %s needTp=%s dist=%.0f", tostring(tag), tostring(needTp), dist))
    if needTp and not (F.reviveAnyDist or S.reviveForceAny) then
        reviveLog("far blocked " .. tostring(tag))
        return false, dist, "far"
    end

    local saved = needTp and root.CFrame or nil
    local savedChar = getChar()
    local function sameChar()
        return savedChar == nil or getChar() == savedChar
    end
    local function place()
        local r = getRoot()
        if not r then return false end
        local tp = (model and model.Parent and partPos(model)) or (type(target) == "table" and target.pos) or nil
        if not tp then return false end
        r.CFrame = CFrame.new(tp + Vector3.new(0, 2.5, 0))
        r.AssemblyLinearVelocity = Vector3.zero
        r.AssemblyAngularVelocity = Vector3.zero
        return true
    end
    local function restore()
        if not saved or not sameChar() then return end
        local r = getRoot()
        if r then
            r.CFrame = saved
            r.AssemblyLinearVelocity = Vector3.zero
            r.AssemblyAngularVelocity = Vector3.zero
            tpSeq += 1
        end
    end

    if needTp then
        -- сервер проверяет дистанцию по своей позиции: держимся на цели ~1с, чтобы позиция дошла
        tpSeq += 1
        local t0 = os.clock()
        while os.clock() - t0 < 1.0 and S.alive and sameChar() do
            if not place() then break end
            task.wait()
        end
        local pp = partPos(model)
        local rr = getRoot()
        reviveLog(string.format("settled %s dist=%.0f", tostring(tag), (pp and rr) and (pp - rr.Position).Magnitude or -1))
    end

    if not tagDowned(tag) then
        reviveLog("already revived " .. tostring(tag))
        restore()
        return true, dist
    end

    local fired = fireInteract("Revive", tag, true)
    if not fired then
        reviveLog("fire failed " .. tostring(tag))
        restore()
        return false, dist
    end
    reviveLog("start " .. tostring(tag))

    local len = getReviveLength()
    local function hold(seconds, finishAt)
        local t0 = os.clock()
        local finished = false
        while os.clock() - t0 < seconds and S.alive and sameChar() do
            if not place() then break end
            if finishAt and not finished and os.clock() - t0 >= finishAt then
                finished = true
                fireInteract("Revive", tag)
            end
            task.wait()
        end
        return finished
    end

    if needTp then
        -- сервер держит ReviveLength (1.5с); мгновенный финиш на дистанции не проходит
        hold(len + 0.35, len + 0.1)
    elseif instant then
        task.wait(0.05)
        fireInteract("Revive", tag)
        task.wait(0.12)
        if tagDowned(tag) and not selfDowned() then
            if not fireInteract("Revive", tag, true) then
                restore()
                return false, dist
            end
            task.wait(len)
            fireInteract("Revive", tag)
            task.wait(0.15)
        end
    else
        task.wait(len)
        fireInteract("Revive", tag)
        task.wait(0.15)
    end

    local downedNow = tagDowned(tag)
    if downedNow then
        task.wait(0.4)
        downedNow = tagDowned(tag)
    end
    local revived = not downedNow
    reviveLog(string.format("done %s downed=%s", tostring(tag), tostring(downedNow)))
    restore()
    return revived, dist
end

local function reviveOne(target, instant)
    if S.reviveBusy then return false, nil, "busy" end
    S.reviveBusy = true
    local ok, revived, dist, why = pcall(reviveOneCore, target, instant)
    S.reviveBusy = false
    if not ok then
        print("[EVADE] revive error: " .. tostring(revived))
        return false, nil, "error"
    end
    return revived, dist, why
end

local function reviveNearest(anyDistance)
    local list = getDownedPlayers()
    if #list == 0 then return nil end
    local root = getRoot()
    local best, bestD
    for _, d in ipairs(list) do
        local dist = root and (d.pos - root.Position).Magnitude or math.huge
        if not bestD or dist < bestD then best, bestD = d, dist end
    end
    if not best then return nil end
    if not anyDistance and bestD > REVIVE_RANGE then return nil, bestD, "far" end
    local revived, dist, why = reviveOne(best, true)
    if not revived then return nil, dist, why end
    return best, dist
end

local function reviveAllDowned(anyDistance)
    local root = getRoot()
    local n = 0
    for _, d in ipairs(getDownedPlayers()) do
        local dist = root and (d.pos - root.Position).Magnitude or math.huge
        if anyDistance or dist <= REVIVE_RANGE then
            if reviveOne(d, true) then n += 1 end
        end
    end
    return n
end

-- Нативный ревайв без предметов: сервер шлёт Revive по тегу.
-- mode: "remote" (не двигаемся), "blink" (мигнули к цели на старте), "blink2" (+ мигнули на финише)
local function reviveRemoteCore(target, mode, blinkHold)
    if not target then return false end
    local tag = type(target) == "table" and target.tag or target
    local model = type(target) == "table" and target.model or nil
    if tag == nil then return false end
    local root = getRoot()
    if not root then return false, nil, "no root" end
    if selfDowned() then
        reviveLog("norev skip " .. tostring(tag) .. ": self downed")
        return false, nil, "self"
    end
    if not tagDowned(tag) then
        reviveLog("norev already revived " .. tostring(tag))
        return false, nil, "already"
    end

    mode = mode or "remote"
    blinkHold = tonumber(blinkHold) or 0.25
    local dist = partPos(model) and (partPos(model) - root.Position).Magnitude or -1
    local saved, savedChar
    local function sameChar()
        return savedChar == nil or getChar() == savedChar
    end
    local function blink()
        local r = getRoot()
        local p = model and model.Parent and partPos(model) or nil
        if not r or not p then return false end
        if not saved then
            saved = r.CFrame
            savedChar = getChar()
        end
        r.CFrame = CFrame.new(p + Vector3.new(0, 2.5, 0))
        r.AssemblyLinearVelocity = Vector3.zero
        r.AssemblyAngularVelocity = Vector3.zero
        tpSeq += 1
        local t0 = os.clock()
        while os.clock() - t0 < blinkHold and S.alive and sameChar() do
            local rr = getRoot()
            local pp = model and model.Parent and partPos(model) or nil
            if rr and pp then
                rr.CFrame = CFrame.new(pp + Vector3.new(0, 2.5, 0))
                rr.AssemblyLinearVelocity = Vector3.zero
                rr.AssemblyAngularVelocity = Vector3.zero
            end
            task.wait()
        end
        return true
    end
    local function unblink()
        if not saved or not sameChar() then
            saved = nil
            return
        end
        local r = getRoot()
        if r then
            r.CFrame = saved
            r.AssemblyLinearVelocity = Vector3.zero
            r.AssemblyAngularVelocity = Vector3.zero
            tpSeq += 1
        end
        saved = nil
    end

    reviveLog(string.format("norev %s mode=%s dist=%.0f", tostring(tag), mode, dist))
    if mode == "blink" or mode == "blink2" then
        if not blink() then return false, dist, "blink" end
        task.wait(0.05)
        unblink()
    end

    if not fireInteract("Revive", tag, true) then
        unblink()
        return false, dist, "fire"
    end
    local len = getReviveLength()
    local finishAt = os.clock() + len + 0.1
    while os.clock() < finishAt and S.alive and sameChar() do task.wait() end
    if mode == "blink2" or mode == "finish" then
        blink()
        task.wait(0.05)
    end
    fireInteract("Revive", tag)
    if mode == "blink2" or mode == "finish" then
        task.wait(0.12)
        unblink()
    end
    task.wait(0.2)
    local downedNow = tagDowned(tag)
    if downedNow then
        task.wait(0.5)
        downedNow = tagDowned(tag)
    end
    reviveLog(string.format("norev done %s downed=%s", tostring(tag), tostring(downedNow)))
    unblink()
    return not downedNow, dist
end

local function reviveRemote(target, mode, blinkHold)
    if S.reviveBusy then return false, nil, "busy" end
    S.reviveBusy = true
    local ok, revived, dist, why = pcall(reviveRemoteCore, target, mode, blinkHold)
    S.reviveBusy = false
    if not ok then
        reviveLog("norev error: " .. tostring(revived))
        return false, nil, "error"
    end
    return revived, dist, why
end

local function reviveRemoteNearest(mode, blinkHold, pickFar)
    local list = getDownedPlayers()
    if #list == 0 then return nil end
    local root = getRoot()
    local best, bestD
    for _, d in ipairs(list) do
        local dist = root and (d.pos - root.Position).Magnitude or math.huge
        if not best or (pickFar and dist > bestD) or (not pickFar and dist < bestD) then
            best, bestD = d, dist
        end
    end
    local revived, dist, why = reviveRemote(best, mode, blinkHold)
    if not revived then return nil, dist or bestD, why end
    return best, bestD
end

--====================== NATIVE REVIVE (NO ITEMS) ======================--
-- Сервер принимает Revive по тегу; позицию он проверяет на финише.
-- Старт шлём сразу, держим 1.5с, на финише коротко мигаем к цели.
local NATIVE_HOLD = 0.35
local NATIVE_TAIL = 0.12
local NATIVE_START_BLINK = true -- false = старт без движения (если сервер не требует близость на старте)
local NATIVE_CAM_BIND = "EVADE_NATIVE_CAM"

-- Замораживаем вид через RenderStep, не трогая CameraType: смена типа на Scriptable
-- заставляет PlayerModule отпустить курсор и shift-lock больше не восстанавливается.
local function nativeCamFreeze()
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local cf = cam.CFrame
    S.nativeCam = { cam = cam, cf = cf }
    local ok = pcall(function()
        RunService:UnbindFromRenderStep(NATIVE_CAM_BIND)
        RunService:BindToRenderStep(NATIVE_CAM_BIND, Enum.RenderPriority.Last.Value, function()
            if cf and cam.Parent then cam.CFrame = cf end
        end)
    end)
    if not ok then S.nativeCam = nil end
end

local function nativeCamRelease()
    pcall(function() RunService:UnbindFromRenderStep(NATIVE_CAM_BIND) end)
    S.nativeCam = nil
    pcall(function()
        local cam = Workspace.CurrentCamera
        if not cam or cam.CameraType ~= Enum.CameraType.Scriptable then return end
        local ch = getChar()
        local h = ch and ch:FindFirstChildOfClass("Humanoid")
        cam.CameraType = Enum.CameraType.Custom
        if h then cam.CameraSubject = h end
        if LP.CameraMode == Enum.CameraMode.LockFirstPerson
            and not UIS:GetFocusedTextBox()
            and UIS.MouseBehavior == Enum.MouseBehavior.Default then
            UIS.MouseBehavior = Enum.MouseBehavior.LockCenter
        end
    end)
end

local function nativeBlink(model, fireTag, isStart, hold)
    local root = getRoot()
    if not root then return false, false end
    local savedCF = root.CFrame
    local savedVel = root.AssemblyLinearVelocity
    local savedAng = root.AssemblyAngularVelocity
    local savedChar = getChar()
    local started = os.clock()
    nativeCamFreeze()

    local ok = true
    local function place()
        local r = getRoot()
        if not r or getChar() ~= savedChar then
            ok = false
            return false
        end
        local p = model and model.Parent and partPos(model) or nil
        if not p then
            ok = false
            return false
        end
        r.CFrame = CFrame.new(p + Vector3.new(0, 2.5, 0))
        r.AssemblyLinearVelocity = Vector3.zero
        r.AssemblyAngularVelocity = Vector3.zero
        return true
    end

    local t0 = os.clock()
    while os.clock() - t0 < (hold or NATIVE_HOLD) and S.alive do
        if not place() then break end
        task.wait()
    end
    local fired = false
    if fireTag ~= nil and ok then
        fired = fireInteract("Revive", fireTag, isStart and true or nil)
    end
    local t1 = os.clock()
    while os.clock() - t1 < NATIVE_TAIL and S.alive do
        if not place() then break end
        task.wait()
    end

    local elapsed = os.clock() - started
    local r = getRoot()
    if r and savedChar == getChar() then
        local vel = savedVel
        if vel.Magnitude > 80 then vel = vel.Unit * 80 end
        local delta = Vector3.new(vel.X, 0, vel.Z) * math.min(elapsed, 0.9) * 0.9
        local rot = savedCF - savedCF.Position
        r.CFrame = CFrame.new(savedCF.Position + delta) * rot
        r.AssemblyLinearVelocity = vel
        r.AssemblyAngularVelocity = savedAng
        tpSeq += 1
    end
    nativeCamRelease()
    return ok, fired
end

local function nativeLock(timeout)
    local deadline = os.clock() + (timeout or 5)
    while os.clock() < deadline and S.alive do
        if not S.reviveBusy and not S.nativeBlink then
            S.reviveBusy = true
            S.nativeBlink = true
            return true
        end
        task.wait(0.05)
    end
    return false
end

local function nativeUnlock()
    S.nativeBlink = false
    S.reviveBusy = false
end

local function nativeTargetState(tag)
    local svc = getCharacterService()
    if not svc then return nil end
    for _, c in pairs(svc:GetCharacters()) do
        if c.Model and c.Model:GetAttribute("Tag") == tag and c.DataRegistry then
            local dr = c.DataRegistry
            return {
                downed = dr:Get("Downed"),
                being = dr:Get("BeingRevived"),
                carried = dr:Get("Carried"),
                rag = dr:Get("Ragdolling"),
            }
        end
    end
end

local function nativeContested(target, radius)
    local svc = getCharacterService()
    if not svc then return false end
    radius = radius or 12
    for _, c in pairs(svc:GetCharacters()) do
        local m, dr = c.Model, c.DataRegistry
        if m and m.Parent and not c.Local and dr and m:GetAttribute("AI") ~= true
            and m:GetAttribute("Tag") ~= target.tag then
            local downed = dr:Get("Downed")
            local hp = tonumber(dr:Get("Health")) or 0
            if downed ~= true and hp > 0 then
                local p = partPos(m)
                if p and (p - target.pos).Magnitude <= radius then return true end
            end
        end
    end
    return false
end

local function nativeRevive(target, mode, hold)
    if not target then return false, "no target" end
    local tag = target.tag
    local model = target.model
    if tag == nil or not model then return false, "no target" end
    if selfDowned() then return false, "self" end
    if not tagDowned(tag) then return false, "already" end
    local st0 = nativeTargetState(tag)
    if st0 then
        local carried = (st0.carried or 0) ~= 0
        local being = st0.being ~= nil and st0.being ~= false
        local rag = st0.rag ~= nil and st0.rag ~= false
        if carried or being or rag then
            reviveLog(string.format("native blocked %s carried=%s being=%s rag=%s",
                tostring(tag), tostring(st0.carried), tostring(st0.being), tostring(st0.rag)))
            return false, "blocked"
        end
    end
    local p0 = partPos(model)
    local root0 = getRoot()
    local dist = (p0 and root0) and (p0 - root0.Position).Magnitude or -1

    local len = getReviveLength()
    mode = mode or (NATIVE_START_BLINK and "blink2" or "finish")
    hold = tonumber(hold) or NATIVE_HOLD
    local firedAt = 0

    local startBlinkUsed = false
    if mode == "blink" or mode == "blink2" then
        if not nativeLock(3) then return false, "busy" end
        local okBlink, fired = nativeBlink(model, tag, true, hold)
        nativeUnlock()
        if not okBlink then
            if not tagDowned(tag) then return true end
            return false, "blink"
        end
        if not fired then return false, "fire" end
        if not S.alive then return false, "unloaded" end
        if selfDowned() then return false, "self" end
        if not model.Parent then return false, "gone" end
        startBlinkUsed = true
    else
        if not fireInteract("Revive", tag, true) then return false, "fire" end
    end

    firedAt = os.clock() - (startBlinkUsed and NATIVE_TAIL or 0)
    reviveLog(string.format("native start %s d=%.0f mode=%s carried=%s being=%s",
        tostring(tag), dist, tostring(mode), tostring(st0 and st0.carried), tostring(st0 and st0.being)))
    -- финиш должен прийти чуть позже серверных 1.5с, но не слишком поздно
    local startDelay = startBlinkUsed and NATIVE_TAIL or 0
    local waitBeforeFinish = math.max(0.2, len - hold - startDelay + 0.2)
    local deadline = os.clock() + waitBeforeFinish
    while os.clock() < deadline and S.alive do
        if not tagDowned(tag) then return true end
        if not model.Parent then return false, "gone" end
        task.wait(0.05)
    end
    if not tagDowned(tag) then return true end
    if selfDowned() then return false, "self" end
    if not model.Parent then return false, "gone" end
    local stF = nativeTargetState(tag)
    if stF then
        local carried = (stF.carried or 0) ~= 0
        local rag = stF.rag ~= nil and stF.rag ~= false
        if carried or rag then
            reviveLog(string.format("native abort %s carried=%s rag=%s",
                tostring(tag), tostring(stF.carried), tostring(stF.rag)))
            return false, "carried"
        end
    end

    if not nativeLock(len + 3) then return false, "busy" end
    local okBlink, fired = nativeBlink(model, tag, false, hold)
    nativeUnlock()
    if not okBlink then
        if not tagDowned(tag) then return true end
        return false, "blink"
    end
    if not fired then return false, "fire" end
    local st = nativeTargetState(tag)
    reviveLog(string.format("native fin %s fired=%s dt=%.2f downed=%s being=%s carried=%s rag=%s",
        tostring(tag), tostring(fired), os.clock() - firedAt - NATIVE_TAIL,
        tostring(st and st.downed), tostring(st and st.being), tostring(st and st.carried), tostring(st and st.rag)))
    task.wait(0.15)
    local downedNow = tagDowned(tag)
    if downedNow then
        task.wait(0.4)
        downedNow = tagDowned(tag)
    end
    reviveLog("native done " .. tostring(tag) .. " downed=" .. tostring(downedNow))
    if downedNow then return false, "failed" end
    return true
end

local function nativeReviveNearest(mode, hold)
    local list = getDownedPlayers()
    if #list == 0 then return nil, nil, "none" end
    local root = getRoot()
    local best, bestD
    for _, d in ipairs(list) do
        local dist = root and (d.pos - root.Position).Magnitude or math.huge
        if not best or dist < bestD then best, bestD = d, dist end
    end
    if S.nativeActive and S.nativeActive[best.tag] then
        return best, bestD, "active", false
    end
    local ok, why = nativeRevive(best, mode, hold)
    return best, bestD, why, ok
end

local function requestSelfRespawn(character)
    if not character or character ~= getChar() then return false end
    if character:GetAttribute("Downed") ~= true then return false end
    if F.respawnReturn then
        local root = character:FindFirstChild("HumanoidRootPart")
        if root then
            S.downedPos = root.CFrame
            S.downedMap = stateGet("Map") or (getMap() and getMap():GetAttribute("MapName"))
        end
    end
    local token = (S.respawnToken or 0) + 1
    S.respawnToken = token
    task.spawn(function()
        local ev = getChangePlayerModeEvent()
        if not ev then
            notify("Респавн", "ChangePlayerMode не найден.", 4)
            return
        end
        local deadline = os.clock() + 5
        while os.clock() < deadline and S.alive and S.gen == GEN and S.respawnToken == token do
            if not F.instantRespawn then break end
            local ch = getChar()
            if not ch or ch ~= character or ch:GetAttribute("Downed") ~= true then break end
            pcall(function() ev:FireServer(true) end)
            task.wait(0.5)
        end
    end)
    return true
end

local function restoreRespawnPosition(character)
    local saved = S.downedPos
    local savedMap = S.downedMap
    S.downedPos = nil
    S.downedMap = nil
    if not saved or not F.instantRespawn or not F.respawnReturn then return end
    if not character then return end
    task.spawn(function()
        local root = character:WaitForChild("HumanoidRootPart", 5)
        if not root then return end
        local curMap = stateGet("Map") or (getMap() and getMap():GetAttribute("MapName"))
        if savedMap and curMap and savedMap ~= curMap then return end
        task.wait(0.15)
        root.CFrame = saved + Vector3.new(0, 2, 0)
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        tpSeq += 1
    end)
end

local function hookDownedCharacter(character)
    if not character then return end
    if S.downedConn then pcall(function() S.downedConn:Disconnect() end) end
    local function onChanged()
        if character:GetAttribute("Downed") == true and F.instantRespawn then
            requestSelfRespawn(character)
        end
    end
    S.downedConn = character:GetAttributeChangedSignal("Downed"):Connect(onChanged)
    table.insert(S.conns, S.downedConn)
    if character:GetAttribute("Downed") == true and F.instantRespawn then
        requestSelfRespawn(character)
    end
end

if LP.Character then hookDownedCharacter(LP.Character) end

--====================== ESCAPE ZONES ======================--
local mapRayParams = RaycastParams.new()
mapRayParams.FilterType = Enum.RaycastFilterType.Include
mapRayParams.IgnoreWater = true

local function mapFloor(pos)
    local m = getMap()
    if not m then return nil end
    mapRayParams.FilterDescendantsInstances = { m }
    local hit = Workspace:Raycast(pos + Vector3.new(0, 8, 0), Vector3.new(0, -300, 0), mapRayParams)
    if hit and hit.Normal.Y >= 0.4 then return hit.Position end
    return nil
end

-- пол должен быть плоским и с коллизией: проверяем пятно 6x6 studs
local function validFloor(pos)
    local m = getMap()
    if not m then return nil end
    mapRayParams.FilterDescendantsInstances = { m }
    local hit = Workspace:Raycast(pos + Vector3.new(0, 65, 0), Vector3.new(0, -135, 0), mapRayParams)
    if not hit or hit.Normal.Y < 0.7 or hit.Instance.CanCollide == false then return nil end
    local base = hit.Position
    for _, off in ipairs({
        Vector3.new(3, 0, 0), Vector3.new(-3, 0, 0),
        Vector3.new(0, 0, 3), Vector3.new(0, 0, -3),
    }) do
        local h = Workspace:Raycast(
            Vector3.new(base.X + off.X, base.Y + 6, base.Z + off.Z),
            Vector3.new(0, -12, 0), mapRayParams)
        if not h or h.Normal.Y < 0.65 or h.Instance.CanCollide == false
            or math.abs(h.Position.Y - base.Y) > 2 then
            return nil
        end
    end
    return base
end

local function currentMapName()
    return stateGet("Map") or (getMap() and getMap():GetAttribute("MapName")) or "?"
end

local function isBadSpot(pos)
    if S.badSpotMap ~= currentMapName() then return false end
    for _, p in ipairs(S.badSpots or {}) do
        if (p - pos).Magnitude < 8 then return true end
    end
    return false
end

local function markBadSpot(pos)
    local mapName = currentMapName()
    if S.badSpotMap ~= mapName then
        S.badSpotMap = mapName
        S.badSpots = {}
    end
    S.badSpots = S.badSpots or {}
    if #S.badSpots >= 30 then table.remove(S.badSpots, 1) end
    table.insert(S.badSpots, pos)
end

local boundsCache = setmetatable({}, { __mode = "k" })
local function getMapBounds()
    local m = getMap()
    if not m then return nil end
    local cached = boundsCache[m]
    if cached then return cached[1], cached[2] end
    local parts = m:FindFirstChild("Parts")
    if not parts then return nil end
    local mn, mx
    for _, d in ipairs(parts:GetDescendants()) do
        if d:IsA("BasePart") then
            local p, s = d.Position, d.Size
            local a, b = p - s * 0.5, p + s * 0.5
            if not mn then
                mn, mx = a, b
            else
                mn = Vector3.new(math.min(mn.X, a.X), math.min(mn.Y, a.Y), math.min(mn.Z, a.Z))
                mx = Vector3.new(math.max(mx.X, b.X), math.max(mx.Y, b.Y), math.max(mx.Z, b.Z))
            end
        end
    end
    if not mn then return nil end
    boundsCache[m] = { mn, mx }
    return mn, mx
end

local function zoneContains(zone, pos)
    if not zone:IsA("BasePart") then return false end
    local rel = zone.CFrame:PointToObjectSpace(pos)
    local h = zone.Size * 0.5
    return math.abs(rel.X) <= h.X and math.abs(rel.Y) <= h.Y and math.abs(rel.Z) <= h.Z
end

-- SafeZone — кемпинг-зона: стоять там безопасно, но награды не капают.
local function isCampingPos(pos)
    for _, z in ipairs(getSafeZones()) do
        if zoneContains(z, pos) then return true end
    end
    return false
end

-- только зоны, под которыми реально есть пол (в некоторых картах
-- триггер висит над пустотой — телепорт туда убивает падением)
local function getSafeZoneSpots()
    local out = {}
    for _, z in ipairs(getSafeZones()) do
        local p = partPos(z)
        local floor = p and mapFloor(p)
        if floor then out[#out + 1] = { zone = z, pos = floor } end
    end
    return out
end

local function minNextbotDist(pos, list)
    local minD = 9999
    for _, nb in ipairs(list or getNextbots()) do
        local np = partPos(nb)
        if np then minD = math.min(minD, (pos - np).Magnitude) end
    end
    return minD
end

local function bestEscapeZone()
    local root = getRoot()
    local p0 = root and root.Position
    local bots = getNextbots()
    local bestPos, bestDist, bestScore
    for _, s in ipairs(getSafeZoneSpots()) do
        local minD = minNextbotDist(s.pos, bots)
        local score = minD - (p0 and (s.pos - p0).Magnitude * 0.15 or 0)
        if bestScore == nil or score > bestScore then
            bestPos, bestDist, bestScore = s.pos, minD, score
        end
    end
    return bestPos, bestDist
end

-- точка побега: пол внутри карты, не в кемпинг-зоне, подальше от некстботов
local function findEscapeSpot()
    local root = getRoot()
    if not root then return nil end
    local p0 = root.Position
    local mn, mx = getMapBounds()
    if not mn then return nil end
    local bots = getNextbots()
    local near = getNearestNextbot()
    local np = near and partPos(near)
    local nearD = np and (p0 - np).Magnitude or math.huge
    local away = Vector3.new(1, 0, 0)
    if np then
        local d = Vector3.new(p0.X - np.X, 0, p0.Z - np.Z)
        if d.Magnitude > 0.1 then away = d.Unit end
    end
    local margin = 40
    local strict = F.escapeDist + 20
    local relaxed = math.max(nearD + 30, 55)
    local lastResort = math.max(nearD + 10, 25)
    -- 3 корзины: далеко от ботов / приемлемо / хоть что-то с полом
    local buckets = { {}, {}, {} }
    for _, dist in ipairs({ 60, 45, 85, 35, 110 }) do
        for ang = 0, 330, 30 do
            local dir = CFrame.Angles(0, math.rad(ang), 0) * away
            local probe = p0 + dir * dist
            if probe.X > mn.X + margin and probe.X < mx.X - margin
                and probe.Z > mn.Z + margin and probe.Z < mx.Z - margin then
                local floor = validFloor(probe)
                if floor and math.abs(floor.Y - p0.Y) <= 40
                    and not isCampingPos(floor) and not isBadSpot(floor) then
                    local minD = minNextbotDist(floor, bots)
                    if minD > lastResort then
                        local sameLevel = math.abs(floor.Y - p0.Y) <= 15
                        local bi = minD > strict and 1 or (minD > relaxed and 2 or 3)
                        local store = buckets[bi]
                        local score = minD - dist * 0.15 + (sameLevel and 8 or 0)
                        store[#store + 1] = { pos = floor, dist = minD, score = score }
                    end
                end
            end
        end
    end
    for i = 1, 3 do
        local store = buckets[i]
        local pick
        for _, c in ipairs(store) do
            if not pick or c.score > pick.score then pick = c end
        end
        if pick then return pick.pos, pick.dist end
    end
    -- запасной вариант: спавны карты (тоже только с полом и вне кемпинга)
    local best, bestDist
    for _, s in ipairs(getSpawns()) do
        local p = partPos(s)
        local floor = p and validFloor(p)
        if floor and not isCampingPos(floor) and not isBadSpot(floor)
            and math.abs(floor.Y - p0.Y) <= 40 then
            local minD = minNextbotDist(floor, bots)
            if minD > lastResort and (not best or minD > bestDist) then
                best, bestDist = floor, minD
            end
        end
    end
    return best, bestDist
end

-- сторож: если после побега улетаем вниз (край/дыра), вернуть назад
local escapeGuard = 0
local function escapeTp(pos)
    local root = getRoot()
    if not root then return false end
    local prevCF = root.CFrame
    local back = validFloor(prevCF.Position) or prevCF.Position
    if not tpTo(pos, true) then return false end
    print(string.format("[EVADE] авто-побег -> %s (до бота %d m)",
        tostring(pos), math.floor(math.min(minNextbotDist(pos, getNextbots()), 9999))))
    local token = escapeGuard + 1
    escapeGuard = token
    local mySeq = tpSeq
    task.spawn(function()
        for _ = 1, 25 do
            task.wait(0.1)
            if escapeGuard ~= token then return end
            if tpSeq ~= mySeq then return end -- другой ТП (авто-сбор/ручной) — не считаем провалом
            local r = getRoot()
            if not r then return end
            if r.Position.Y < pos.Y - 22 then
                r.CFrame = CFrame.new(back + Vector3.new(0, 3, 0))
                r.AssemblyLinearVelocity = Vector3.zero
                r.AssemblyAngularVelocity = Vector3.zero
                markBadSpot(pos)
                print("[EVADE] побег отменён: точка вела в пустоту, возврат")
                notify("Авто-побег", "Точка вела в пустоту — вернул назад.", 3)
                return
            end
        end
    end)
    return true
end

--====================== AUTO REVIVE V1: CARRY -> SAFEZONE ======================--
local function localCarrying()
    local svc = getCharacterService()
    local lc = svc and svc:GetLocalCharacter()
    local dr = lc and lc.DataRegistry
    if not dr then return 0 end
    local ok, v = pcall(function() return dr:Get("Carrying") end)
    return ok and tonumber(v) or 0
end

local function carryTarget(target, timeout)
    local tag = target and target.tag
    if tag == nil then return false end
    if not fireInteract("Carry", tag) then return false end
    local deadline = os.clock() + (timeout or 2)
    while os.clock() < deadline and S.alive do
        if localCarrying() ~= 0 then return true end
        task.wait(0.05)
    end
    return localCarrying() ~= 0
end

local function dropCarried(timeout)
    if localCarrying() == 0 then return true end
    fireInteractBare("Carry")
    local deadline = os.clock() + (timeout or 2)
    while os.clock() < deadline and S.alive do
        if localCarrying() == 0 then
            task.wait(0.05)
            return true
        end
        task.wait(0.05)
    end
    return localCarrying() == 0
end

local function safeZoneForCarry()
    local pos, botDist = bestEscapeZone()
    if not pos then
        local spots = getSafeZoneSpots()
        pos = spots[1] and spots[1].pos or nil
        botDist = pos and minNextbotDist(pos, getNextbots()) or nil
    end
    return pos, botDist
end

local function revV1LeavePos(savedCF)
    local pos = savedCF.Position
    if minNextbotDist(pos, getNextbots()) >= 30 then
        return savedCF
    end
    local spot = findEscapeSpot()
    if spot then
        return CFrame.new(spot + Vector3.new(0, 3, 0))
    end
    return savedCF
end

local function reviveV1(target)
    if not target then return false, "no target" end
    if selfDowned() then return false, "self" end
    if S.reviveBusy then return false, "busy" end
    local tag = target.tag
    local model = target.model
    if tag == nil or not model then return false, "no target" end
    local root = getRoot()
    if not root then return false, "no root" end
    S.reviveBusy = true
    local ok, revived, info = pcall(function()
        local savedCF = root.CFrame
        local function follow(seconds)
            local t0 = os.clock()
            while os.clock() - t0 < seconds and S.alive do
                local r = getRoot()
                if not r then return false end
                local p = model.Parent and partPos(model)
                if not p then return false end
                r.CFrame = CFrame.new(p + Vector3.new(0, 2.5, 0))
                r.AssemblyLinearVelocity = Vector3.zero
                r.AssemblyAngularVelocity = Vector3.zero
                task.wait()
            end
            return S.alive
        end
        local function back()
            local r = getRoot()
            if r then
                local leave = revV1LeavePos(savedCF)
                r.CFrame = leave
                r.AssemblyLinearVelocity = Vector3.zero
                r.AssemblyAngularVelocity = Vector3.zero
                tpSeq += 1
            end
        end
        local function finish(okFlag, why)
            back()
            return okFlag, why
        end

        -- 1. подходим к downed и ждём, чтобы сервер увидел позицию
        if not follow(0.4) then return finish(false, "follow") end
        if tagDowned(tag) ~= true then return finish(false, "not downed") end

        -- 2. Q: поднять
        if not carryTarget(target, 1.2) then return finish(false, "carry failed") end
        reviveLog("v1 carrying " .. tostring(tag))
        local attachDeadline = os.clock() + 0.8
        local attachDist = -1
        while os.clock() < attachDeadline and S.alive do
            local p = partPos(model)
            local r = getRoot()
            attachDist = (p and r) and (p - r.Position).Magnitude or -1
            if attachDist >= 0 and attachDist <= 8 then break end
            task.wait(0.05)
        end
        reviveLog(string.format("v1 attached %s dist=%.0f", tostring(tag), attachDist))
        task.wait(0.15)

        -- 3. TP в кемпинг-зону
        local zonePos, botDist = safeZoneForCarry()
        if not zonePos then
            dropCarried(1.0)
            return finish(false, "no safe zone")
        end
        local r = getRoot()
        if not r then
            dropCarried(1.0)
            return finish(false, "no root")
        end
        r.CFrame = CFrame.new(zonePos + Vector3.new(0, 3, 0))
        r.AssemblyLinearVelocity = Vector3.zero
        r.AssemblyAngularVelocity = Vector3.zero
        tpSeq += 1
        task.wait(0.3)

        -- 4. Q: отпустить
        local afterCarryDist = partPos(model) and (partPos(model) - r.Position).Magnitude or -1
        reviveLog(string.format("v1 zone %s distToTarget=%.0f botDist=%s", tostring(tag), afterCarryDist, tostring(botDist and math.floor(botDist) or "?")))
        if not dropCarried(1.0) then
            dropCarried(1.0)
            if localCarrying() ~= 0 then
                reviveLog("v1 drop failed, still carrying")
                return finish(false, "drop failed")
            end
        end
        task.wait(0.1)
        local dropDist = partPos(model) and (partPos(model) - getRoot().Position).Magnitude or -1
        reviveLog(string.format("v1 dropped %s targetDist=%.0f", tostring(tag), dropDist))
        local dropWait = os.clock() + 0.5
        while os.clock() < dropWait and S.alive do
            local svc = getCharacterService()
            local carriedNow = 0
            if svc then
                for _, c in pairs(svc:GetCharacters()) do
                    if c.Model and c.Model:GetAttribute("Tag") == tag and c.DataRegistry then
                        carriedNow = tonumber(c.DataRegistry:Get("Carried")) or 0
                        break
                    end
                end
            end
            if carriedNow == 0 then break end
            task.wait(0.05)
        end

        -- 5. ревайв в зоне (добираем цель, если сервер не перенёс)
        S.reviveForceAny = true
        local ok2, dist2 = reviveOneCore(target, false)
        S.reviveForceAny = false
        if not ok2 then
            task.wait(0.5)
            if tagDowned(tag) ~= true then
                ok2 = true
            end
        end
        return finish(ok2, dist2)
    end)
    S.reviveBusy = false
    S.reviveForceAny = false
    if not ok then
        reviveLog("v1 error: " .. tostring(revived))
        return false, "error"
    end
    return revived, info
end

local function reviveV1Nearest()
    local list = getDownedPlayers()
    if #list == 0 then return nil end
    local root = getRoot()
    local best, bestD
    for _, d in ipairs(list) do
        local dist = root and (d.pos - root.Position).Magnitude or math.huge
        if not best or dist < bestD then best, bestD = d, dist end
    end
    return best, bestD
end

--====================== ESP ENGINE ======================--
-- ESP рисуется через ScreenGui + BillboardGui, а не через Drawing:
-- так подписи видны в любом исполнителе и не пропадают при скриншотах.
local espGui
local function getOverlayParent()
    local ok, hui = pcall(function() return gethui and gethui() end)
    if ok and hui then return hui end
    local pg = LP:FindFirstChildOfClass("PlayerGui")
    return pg
end

local function ensureEspGui()
    if espGui and espGui.Parent then return espGui end
    local parent = getOverlayParent()
    if not parent then return nil end
    local gui = Instance.new("ScreenGui")
    gui.Name = "EVH_OVERLAY"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 999
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = parent
    espGui = gui
    S.espGui = gui
    return gui
end

local function ensureHighlight(inst, color)
    local e = S.esp[inst]
    if not e then return end
    local target = inst:IsA("Model") and inst or inst:FindFirstAncestorOfClass("Model") or inst
    if e.hl and e.hl.Parent == target then
        e.hl.Enabled = true
        e.hl.FillColor = color
        e.hl.OutlineColor = color
        return
    end
    if e.hl then pcall(function() e.hl:Destroy() end) end
    local hl = Instance.new("Highlight")
    hl.Name = "EVH_HL"
    hl.Adornee = target
    hl.FillColor = color
    hl.FillTransparency = 0.65
    hl.OutlineColor = color
    hl.OutlineTransparency = 0.1
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Enabled = true
    hl.Parent = target
    e.hl = hl
    table.insert(S.highlights, hl)
end

local function dropHighlight(e)
    if e.hl then
        local hl = e.hl
        e.hl = nil
        pcall(function() hl:Destroy() end)
        for i = #S.highlights, 1, -1 do
            if S.highlights[i] == hl then table.remove(S.highlights, i) end
        end
    end
end

local function getEspEntry(inst, kind)
    local e = S.esp[inst]
    if e then
        if e.bb and e.bb.Parent and e.bb.Adornee and e.bb.Adornee.Parent then return e end
        dropHighlight(e)
        if e.bb then pcall(function() e.bb:Destroy() end) end
        if e.tracer then pcall(function() e.tracer:Destroy() end) end
        S.esp[inst] = nil
    end
    local gui = ensureEspGui()
    if not gui then return nil end
    local adornee = inst
    if inst:IsA("Model") then
        if kind == "player" or kind == "nextbot" then
            adornee = inst:FindFirstChild("Head") or inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart") or inst
        else
            adornee = inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart") or inst
        end
    elseif not inst:IsA("BasePart") then
        adornee = inst:FindFirstChildWhichIsA("BasePart") or inst
    end
    e = { traceKind = nil, color = Color3.new(1, 1, 1), lastText = "", lastAt = 0 }
    local bb = Instance.new("BillboardGui")
    bb.Name = "EVH_ESP"
    bb.Adornee = adornee
    bb.AlwaysOnTop = true
    bb.LightInfluence = 0
    bb.Size = UDim2.fromOffset(280, 24)
    bb.StudsOffsetWorldSpace = Vector3.new(0, (kind == "player" or kind == "nextbot") and 2.8 or 1.5, 0)
    bb.Parent = gui

    local lbl = Instance.new("TextLabel")
    lbl.Name = "Label"
    lbl.Size = UDim2.fromScale(1, 1)
    lbl.BackgroundTransparency = 1
    lbl.Text = ""
    lbl.TextColor3 = Color3.new(1, 1, 1)
    lbl.TextScaled = true
    lbl.Font = Enum.Font.GothamBold
    lbl.TextStrokeColor3 = Color3.new(0, 0, 0)
    lbl.TextStrokeTransparency = 0.25
    lbl.ZIndex = 10
    lbl.Parent = bb
    local con = Instance.new("UITextSizeConstraint")
    con.MinTextSize = 9
    con.MaxTextSize = 15
    con.Parent = lbl

    local tr = Instance.new("Frame")
    tr.Name = "EVH_Tracer"
    tr.BackgroundColor3 = Color3.new(1, 1, 1)
    tr.BackgroundTransparency = 0.35
    tr.BorderSizePixel = 0
    tr.AnchorPoint = Vector2.new(0.5, 0.5)
    tr.Size = UDim2.fromOffset(1, 1)
    tr.Visible = false
    tr.ZIndex = 9
    tr.Parent = gui

    e.bb, e.label, e.tracer = bb, lbl, tr
    S.esp[inst] = e
    return e
end

local function removeEspEntry(inst)
    local e = S.esp[inst]
    if not e then return end
    dropHighlight(e)
    if e.bb then pcall(function() e.bb:Destroy() end) end
    if e.tracer then pcall(function() e.tracer:Destroy() end) end
    S.esp[inst] = nil
    S.collectCache[inst] = nil
end

local function colorFor(kind)
    if kind == "player" then return F.colPlayer end
    if kind == "nextbot" then return F.colNextbot end
    if kind == "item" or kind == "ticket" then return F.colItem end
    if kind == "collect" then return F.colCollect end
    if kind == "safe" or kind == "spawn" then return F.colSafe end
    if kind == "deploy" then return F.colDeploy end
    if kind == "door" then return F.colDoor end
    return Color3.fromRGB(220, 220, 220)
end

local function collectInfo(inst)
    local cached = S.collectCache[inst]
    if cached then return cached end
    local name, value
    for _, d in ipairs(inst:GetDescendants()) do
        if d:IsA("TextLabel") then
            if d.Name == "CurrencyName" and name == nil then
                name = d.Text
            elseif d.Name == "CurrencyValue" and value == nil then
                value = d.Text
            end
        end
    end
    cached = { name = name or inst.Name, value = value }
    S.collectCache[inst] = cached
    return cached
end

local function entityLabel(inst, kind)
    local hum = inst:FindFirstChildOfClass("Humanoid")
    if kind == "player" then
        local p = Players:FindFirstChild(inst.Name)
        local base = inst.Name
        if p then
            base = (p.DisplayName ~= p.Name) and (p.DisplayName .. " (@" .. p.Name .. ")") or p.Name
        end
        if hum and F.espHP then
            base = base .. "  " .. math.floor(math.max(hum.Health, 0)) .. " HP"
        end
        return base
    elseif kind == "nextbot" then
        local base = inst.Name
        if hum and F.espHP then
            base = base .. "  " .. math.floor(math.max(hum.Health, 0)) .. " HP"
        end
        return base
    elseif kind == "collect" then
        if isGlorpCat(inst) then
            return "Glorp Cat +4 Wisps"
        end
        local info = collectInfo(inst)
        if info.value then
            return string.format("%s +%s", info.name, tostring(info.value))
        end
        return info.name
    elseif kind == "deploy" then
        local base = inst.Name
        local uses = inst:GetAttribute("MaxUses")
        local owner = inst:GetAttribute("Owner")
        if uses then base = base .. " [" .. tostring(uses) .. "]" end
        if typeof(owner) == "string" and owner ~= "" then base = base .. " — " .. owner end
        return base
    elseif kind == "door" then
        local base = inst.Name
        local mode = inst:GetAttribute("Mode")
        if inst:GetAttribute("Locked") == true or tostring(mode) == "Closed" then
            base = base .. " [закрыто]"
        end
        if inst:GetAttribute("Breakable") == true then
            base = base .. " [хрупкое]"
        end
        return base
    elseif kind == "safe" then
        return "SafeZone (кемпинг)"
    elseif kind == "spawn" then
        return "Spawn"
    end
    return inst.Name
end

local function entityPos(inst)
    local head = inst:FindFirstChild("Head")
    if head and head:IsA("BasePart") then
        return head.Position + Vector3.new(0, 1.2, 0)
    end
    local p = partPos(inst)
    return p and (p + Vector3.new(0, 1.6, 0)) or nil
end

local function espEnabled()
    return F.espPlayers or F.espNextbots or F.espItems or F.espTickets
        or F.espCollect or F.espPortals or F.espDeployables or F.espDoors
        or F.espSafe or F.espSpawns
end

local function updateEsp()
    if not espEnabled() then
        for inst in pairs(S.esp) do removeEspEntry(inst) end
        return
    end
    if not ensureEspGui() then return end

    local root = getRoot()
    local cam = Workspace.CurrentCamera
    local origin = root and root.Position or (cam and cam.CFrame.Position)
    if not origin then return end
    local now = os.clock()
    local seen = {}

    local function process(inst, kind)
        if not inst or not inst.Parent then return end
        local pos = entityPos(inst)
        if not pos then return end
        local dist = (pos - origin).Magnitude
        if dist > F.maxDist then return end

        local e = getEspEntry(inst, kind)
        if not e then return end
        seen[inst] = true
        local color = colorFor(kind)
        e.color = color
        local text = entityLabel(inst, kind)
        if F.espDist then
            text = text .. "  " .. math.floor(dist) .. "m"
        end

        if text ~= e.lastText or now - e.lastAt > 0.5 then
            e.lastText = text
            e.lastAt = now
            e.label.Text = text
        end
        e.label.TextColor3 = color
        e.bb.Enabled = true
        e.traceKind = (F.espTracers and (kind == "player" or kind == "nextbot")) and kind or nil
        e.tracer.BackgroundColor3 = color

        if F.espHighlight then
            ensureHighlight(inst, color)
        else
            dropHighlight(e)
        end
    end

    local folder = Workspace:FindFirstChild("Players")
    if folder then
        for _, m in ipairs(folder:GetChildren()) do
            local isAI = m:GetAttribute("AI") == true
            if isGlorpCat(m) then
                if F.espCollect then process(m, "collect") end
            elseif isAI then
                if F.espNextbots then process(m, "nextbot") end
            elseif F.espPlayers and m.Name ~= LP.Name then
                process(m, "player")
            end
        end
    end

    local eff = getEffects()
    if eff then
        if F.espItems then
            local f = eff:FindFirstChild("Tools")
            if f then for _, c in ipairs(f:GetChildren()) do process(c, "item") end end
        end
        if F.espTickets then
            local f = eff:FindFirstChild("Tickets")
            if f then for _, c in ipairs(f:GetChildren()) do process(c, "ticket") end end
        end
        if F.espPortals then
            local f = eff:FindFirstChild("Portals")
            if f then for _, c in ipairs(f:GetChildren()) do process(c, "portal") end end
        end
        if F.espCollect then
            for _, c in ipairs(getCollectables()) do process(c, "collect") end
        end
        if F.espDeployables then
            for _, c in ipairs(getDeployables()) do process(c, "deploy") end
        end
    end

    if F.espDoors then
        for _, c in ipairs(getMapInteractables()) do process(c, "door") end
    end
    if F.espSafe then
        for _, c in ipairs(getSafeZones()) do process(c, "safe") end
    end
    if F.espSpawns then
        for _, c in ipairs(getSpawns()) do process(c, "spawn") end
    end

    for inst in pairs(S.esp) do
        if not seen[inst] then removeEspEntry(inst) end
    end
end

-- трассеры двигаются каждый кадр, чтобы не дёргались
local function updateEspTracers()
    if not F.espTracers then
        for _, e in pairs(S.esp) do
            if e.tracer then e.tracer.Visible = false end
        end
        return
    end
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    local from = Vector2.new(vp.X / 2, vp.Y - 5)
    for inst, e in pairs(S.esp) do
        local tr = e.tracer
        if tr then
            if e.traceKind and inst.Parent and espGui and espGui.Parent then
                local pos = entityPos(inst)
                local sp, onScreen = nil, false
                if pos then sp, onScreen = cam:WorldToViewportPoint(pos) end
                if pos and onScreen and sp.Z > 0 then
                    local dx, dy = sp.X - from.X, sp.Y - from.Y
                    local len = math.sqrt(dx * dx + dy * dy)
                    if len > 0.5 then
                        tr.Size = UDim2.fromOffset(len, 1)
                        tr.Position = UDim2.fromOffset(from.X + dx / 2, from.Y + dy / 2)
                        tr.Rotation = math.deg(math.atan2(dy, dx))
                        tr.Visible = true
                    else
                        tr.Visible = false
                    end
                else
                    tr.Visible = false
                end
            else
                tr.Visible = false
            end
        end
    end
end

--====================== RADAR ======================--
local radar = { bg = nil, stroke = nil, selfDot = nil, dots = {}, ready = false }

local function ensureRadar()
    if radar.ready and radar.bg and radar.bg.Parent then return end
    local gui = ensureEspGui()
    if not gui then return end
    radar.dots = {}
    local bg = Instance.new("Frame")
    bg.Name = "EVH_RADAR"
    bg.Size = UDim2.fromOffset(200, 200)
    bg.BackgroundColor3 = Color3.new(0, 0, 0)
    bg.BackgroundTransparency = 0.45
    bg.BorderSizePixel = 0
    bg.Visible = false
    bg.ZIndex = 4
    bg.Parent = gui
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = bg
    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(255, 255, 255)
    stroke.Thickness = 1
    stroke.Transparency = 0.4
    stroke.Parent = bg

    local selfDot = Instance.new("Frame")
    selfDot.Name = "Self"
    selfDot.Size = UDim2.fromOffset(6, 6)
    selfDot.AnchorPoint = Vector2.new(0.5, 0.5)
    selfDot.Position = UDim2.fromScale(0.5, 0.5)
    selfDot.BackgroundColor3 = Color3.new(1, 1, 1)
    selfDot.BorderSizePixel = 0
    selfDot.ZIndex = 6
    selfDot.Parent = bg
    local sc = Instance.new("UICorner")
    sc.CornerRadius = UDim.new(1, 0)
    sc.Parent = selfDot

    for i = 1, 96 do
        local d = Instance.new("Frame")
        d.Name = "Dot" .. i
        d.Size = UDim2.fromOffset(5, 5)
        d.AnchorPoint = Vector2.new(0.5, 0.5)
        d.BackgroundColor3 = Color3.new(1, 1, 1)
        d.BorderSizePixel = 0
        d.Visible = false
        d.ZIndex = 5
        d.Parent = bg
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(1, 0)
        c.Parent = d
        radar.dots[i] = d
    end
    radar.bg, radar.stroke, radar.selfDot = bg, stroke, selfDot
    radar.ready = true
end

local function hideRadar()
    if not (radar.ready and radar.bg and radar.bg.Parent) then return end
    radar.bg.Visible = false
    for _, d in ipairs(radar.dots) do d.Visible = false end
end

local function updateRadar()
    if not F.radar then
        hideRadar()
        return
    end
    ensureRadar()
    local cam = Workspace.CurrentCamera
    if not cam or not radar.bg or not radar.bg.Parent then return end

    local vp = cam.ViewportSize
    local small = vp.X < 700
    local size = small and 140 or 200
    local margin = small and 12 or 22
    radar.bg.Size = UDim2.fromOffset(size, size)
    radar.bg.Position = UDim2.fromOffset(vp.X - size - margin, vp.Y - size - margin)
    radar.bg.Visible = true

    local center = size / 2
    radar.selfDot.Position = UDim2.fromOffset(center, center)

    local root = getRoot()
    local origin = root and root.Position or cam.CFrame.Position
    local range = math.max(F.radarRange, 1)
    local scale = center / range
    local idx = 0

    local function dot(worldPos, color)
        idx += 1
        local d = radar.dots[idx]
        if not d then return end
        local rel = worldPos - origin
        local localRel = cam.CFrame:VectorToObjectSpace(Vector3.new(rel.X, 0, rel.Z))
        local px = center + localRel.X * scale
        local py = center + localRel.Z * scale
        local off = Vector2.new(px - center, py - center)
        local far = false
        if off.Magnitude > center - 4 then
            off = off.Unit * (center - 4)
            px = center + off.X
            py = center + off.Y
            far = true
        end
        d.Position = UDim2.fromOffset(px, py)
        d.BackgroundColor3 = color
        d.BackgroundTransparency = far and 0.55 or 0
        d.Visible = true
    end

    local folder = Workspace:FindFirstChild("Players")
    if folder then
        for _, m in ipairs(folder:GetChildren()) do
            if m.Name ~= LP.Name then
                local p = partPos(m)
                if p then
                    if isGlorpCat(m) then
                        if F.espCollect then dot(p, F.colCollect) end
                    elseif m:GetAttribute("AI") == true then
                        dot(p, F.colNextbot)
                    else
                        dot(p, F.colPlayer)
                    end
                end
            end
        end
    end

    if F.espCollect then
        for _, c in ipairs(getCollectables()) do
            local p = partPos(c)
            if p then dot(p, F.colCollect) end
        end
    end
    if F.espDeployables then
        for _, c in ipairs(getDeployables()) do
            local p = partPos(c)
            if p then dot(p, F.colDeploy) end
        end
    end

    local near, d = getNearestNextbot()
    if near and d < F.alarmDist then
        radar.stroke.Color = Color3.fromRGB(255, 80, 80)
    else
        radar.stroke.Color = Color3.fromRGB(255, 255, 255)
    end

    for i = idx + 1, #radar.dots do radar.dots[i].Visible = false end
end

--====================== ALARM OVERLAY ======================--
local alarmLabel
local function updateAlarmOverlay()
    if not F.alarm then
        if alarmLabel then alarmLabel.Visible = false end
        return
    end
    local near, d = getNearestNextbot()
    if not near or d > F.alarmDist then
        if alarmLabel then alarmLabel.Visible = false end
        return
    end
    if not alarmLabel or not alarmLabel.Parent then
        local gui = ensureEspGui()
        if not gui then return end
        alarmLabel = Instance.new("TextLabel")
        alarmLabel.Name = "EVH_ALARM"
        alarmLabel.Size = UDim2.fromOffset(640, 34)
        alarmLabel.AnchorPoint = Vector2.new(0.5, 0.5)
        alarmLabel.Position = UDim2.fromScale(0.5, 0.22)
        alarmLabel.BackgroundTransparency = 1
        alarmLabel.Text = ""
        alarmLabel.TextColor3 = F.colNextbot
        alarmLabel.TextScaled = true
        alarmLabel.Font = Enum.Font.GothamBlack
        alarmLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
        alarmLabel.TextStrokeTransparency = 0.2
        alarmLabel.ZIndex = 50
        alarmLabel.Parent = gui
        local con = Instance.new("UITextSizeConstraint")
        con.MinTextSize = 14
        con.MaxTextSize = 26
        con.Parent = alarmLabel
    end
    local blink = math.floor(os.clock() * 3) % 2 == 0
    alarmLabel.Text = string.format("NEXTBOT: %s — %d m", near.Name, math.floor(d))
    alarmLabel.TextColor3 = blink and Color3.fromRGB(255, 60, 60) or Color3.fromRGB(255, 190, 60)
    alarmLabel.Visible = true
end

--====================== NEXTBOT DROPDOWN ======================--
local function buildNextbotList()
    local list, map = {}, {}
    local counts = {}
    local nextbots = getNextbots()
    for _, m in ipairs(nextbots) do
        counts[m.Name] = (counts[m.Name] or 0) + 1
        local label = m.Name .. " #" .. counts[m.Name]
        list[#list + 1] = label
        map[label] = m
    end
    table.sort(list)
    return list, map, #nextbots
end

local function refreshNextbotDropdown(force)
    local list, map, count = buildNextbotList()
    local sig = table.concat(list, "|")
    if not force and sig == S.nbListSig then return count end
    S.nbListSig = sig
    S.nextbotMap = map
    if HubUI and HubUI.refreshPickList then pcall(HubUI.refreshPickList, "nextbotPick") end
    return count
end

--====================== RESTORE / UNLOAD ======================--
local unloadHub

local function restoreAll()
    local touchedHum = F.jumpOn
    local touchedFov = F.fovOn
    local touchedGravity = F.gravityOn
    local touchedScale = F.charScaleOn

    F.fullbright = false
    F.nofx = false
    F.hideUI = false
    F.hideAcc = false
    F.playerLight = false
    F.charScaleOn = false
    F.boostOn = false
    F.jumpOn = false
    F.fovOn = false
    F.gravityOn = false
    F.fly = false
    F.rangeBypass = false
    F.autoFarm = false
    F.autoEscape = false
    F.alarm = false
    F.instantRespawn = false
    F.autoRevive = false
    F.reviveAnyDist = false
    F.autoReviveV1 = false
    F.autoReviveNative = false
    S.respawnToken = (S.respawnToken or 0) + 1
    S.revivePending = {}
    S.reviveForceAny = false
    S.nativeActive = nil
    S.nativeBlock = nil
    pcall(nativeCamRelease)
    S.reviveBusy = false
    S.nativeBlink = false

    pcall(function() setFullbright(false) end)
    pcall(function() setNoFX(false) end)
    pcall(function() setHideUI(false) end)
    pcall(function() setHideAcc(false) end)
    pcall(function() setPlayerLight(false) end)
    if touchedScale then pcall(function() restoreCharScale() end) end
    pcall(function() stopFly() end)
    if touchedHum then pcall(function() restoreHumanoid() end) end
    pcall(function() restoreCameraAndGravity(touchedFov, touchedGravity) end)
    pcall(function() setRangeBypass(false) end)
    if alarmLabel then alarmLabel.Visible = false end
end

--====================== HUB PAGES ======================--
local function BuildHubPages(UI)
    local STATES = states

    local function makeOrder()
        local n = 0
        return function()
            n = n + 1
            return n
        end
    end

    local function note(page, key, O)
        return UI.createNote(page, key, O())
    end

    --// ---------- MAIN ----------
    do
        local O = makeOrder()
        local page = UI.createPage("Main", "tabMain")
        UI.createDivider(page, "divStatus", O())
        note(page, "noteIntro", O)
        UI.createDash(page, "dashInfo", O())
        UI.createDash(page, "dashStats", O())

        UI.createDivider(page, "divQuick", O())
        local rq1 = UI.createRow(page, 38, O())
        UI.createActionButton(rq1, "btnReconnect", function()
            notify("Сервер", "Переподключение...")
            pcall(function()
                TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP)
            end)
        end)
        UI.createActionButton(rq1, "btnCopyJob", function()
            local job = Workspace:GetAttribute("ServerJobId") or game.JobId
            pcall(function() setclipboard(tostring(job)) end)
            notify("Скопировано", tostring(job))
        end)
        local rq2 = UI.createRow(page, 38, O())
        UI.createActionButton(rq2, "btnServerHop", function()
            notify("Сервер-хоп", "Ищу свободный сервер...")
            task.spawn(function()
                local ok, res = pcall(function()
                    return game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?limit=100")
                end)
                if not ok then
                    notify("Сервер-хоп", "Не удалось получить список серверов.")
                    return
                end
                local data
                local ok2, decoded = pcall(function() return HttpService:JSONDecode(res) end)
                if ok2 then data = decoded end
                local list = {}
                if data and data.data then
                    for _, s in ipairs(data.data) do
                        if s.id ~= game.JobId and (s.playing or 0) < (s.maxPlayers or 100) then
                            table.insert(list, s.id)
                        end
                    end
                end
                if #list == 0 then
                    notify("Сервер-хоп", "Свободных серверов не найдено.")
                    return
                end
                local job = list[math.random(#list)]
                notify("Сервер-хоп", "Телепорт на " .. string.sub(job, 1, 8) .. "...")
                pcall(function()
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, job, LP)
                end)
            end)
        end)
        UI.createActionButton(rq2, "btnEmergency", function()
            local root = getRoot()
            if not root then notify("Телепорт", "Нет персонажа.") return end
            local spot, score = findEscapeSpot()
            if spot and escapeTp(spot) then
                notify("Телепорт", string.format("Ты в безопасности (до некстбота %d m), вне кемпинга.", math.floor(score or 0)), 3)
                return
            end
            local pos, safeDist = bestEscapeZone()
            if pos and escapeTp(pos) then
                notify("Телепорт", string.format("Только SafeZone (до некстбота %d m).\nЭто кемпинг-зона: награды не начисляются.", math.floor(safeDist or 0)), 5)
            else
                notify("Телепорт", "Безопасной точки с полом не нашлось.")
            end
        end)

        UI.createDivider(page, "divRound", O())
        UI.createDash(page, "dashServer", O())
        UI.createDash(page, "dashRound", O())
    end

    --// ---------- VISUALS ----------
    do
        local O = makeOrder()
        local page = UI.createPage("Visuals", "tabVisuals")
        UI.createDivider(page, "divEsp", O())

        local espToggles = {
            { "espPlayers", "espPlayers" }, { "espNextbots", "espNextbots" },
            { "espCollect", "espCollect" }, { "espDeployables", "espDeployables" },
            { "espItems", "espItems" }, { "espTickets", "espTickets" },
            { "espPortals", "espPortals" }, { "espDoors", "espDoors" },
            { "espSafe", "espSafe" }, { "espSpawns", "espSpawns" },
            { "espTracers", "espTracers" }, { "espHighlight", "espHighlight" },
            { "espDist", "espDist" }, { "espHP", "espHP" }
        }
        for i = 1, #espToggles, 2 do
            local row = UI.createRow(page, 38, O())
            for j = i, math.min(i + 1, #espToggles) do
                local uiKey, fKey = espToggles[j][1], espToggles[j][2]
                STATES[uiKey] = F[fKey] == true
                UI.createToggle(row, uiKey, function(v) F[fKey] = v end)
            end
        end
        local rMax = UI.createRow(page, 52, O())
        UI.createSlider(rMax, 50, 3000, F.maxDist, "maxDist", 10, function(v) F.maxDist = v end)
        note(page, "noteEsp", O)

        UI.createDivider(page, "divColors", O())
        local colors = {
            { "colPlayers", "colPlayer" }, { "colNextbots", "colNextbot" },
            { "colCollect", "colCollect" }, { "colItems", "colItem" },
            { "colDeploy", "colDeploy" }, { "colDoors", "colDoor" }
        }
        for i = 1, #colors, 2 do
            local row = UI.createRow(page, 34, O())
            for j = i, math.min(i + 1, #colors) do
                local uiKey, fKey = colors[j][1], colors[j][2]
                UI.createColorChip(row, uiKey, uiKey, F[fKey], function(c) F[fKey] = c end)
            end
        end

        UI.createDivider(page, "divRadar", O())
        local rr1 = UI.createRow(page, 38, O())
        STATES.radar = F.radar
        UI.createToggle(rr1, "radar", function(v) F.radar = v end)
        local rr2 = UI.createRow(page, 52, O())
        UI.createSlider(rr2, 50, 1000, F.radarRange, "radarRange", 10, function(v) F.radarRange = v end)
        note(page, "noteRadar", O)

        UI.createDivider(page, "divLight", O())
        local lr1 = UI.createRow(page, 38, O())
        STATES.fullbright = F.fullbright
        UI.createToggle(lr1, "fullbright", function(v)
            F.fullbright = v
            setFullbright(v)
        end)
        STATES.nofx = F.nofx
        UI.createToggle(lr1, "nofx", function(v)
            F.nofx = v
            setNoFX(v)
        end)
        local lr2 = UI.createRow(page, 38, O())
        STATES.fovOn = F.fovOn
        UI.createToggle(lr2, "fovOn", function(v)
            F.fovOn = v
            if v then
                captureOrig()
            else
                local o = S.orig
                local cam = Workspace.CurrentCamera
                if cam and o and o.fov then cam.FieldOfView = o.fov end
            end
        end)
        local lr3 = UI.createRow(page, 52, O())
        UI.createSlider(lr3, 50, 120, F.fov, "fov", 1, function(v) F.fov = v end)
    end

    --// ---------- MOVEMENT ----------
    do
        local O = makeOrder()
        local page = UI.createPage("Movement", "tabMovement")
        UI.createDivider(page, "divSpeed", O())

        local r1 = UI.createRow(page, 38, O())
        STATES.boostOn = F.boostOn
        UI.createToggle(r1, "boostOn", function(v) F.boostOn = v end)

        local r2 = UI.createRow(page, 52, O())
        UI.createSlider(r2, 20, 250, F.boost, "boost", 5, function(v) F.boost = v end)

        local r3 = UI.createRow(page, 38, O())
        STATES.jumpOn = F.jumpOn
        UI.createToggle(r3, "jumpOn", function(v)
            F.jumpOn = v
            captureOrig()
            local h = getHum()
            if h then
                if v then
                    h.UseJumpPower = true
                    h.JumpPower = F.jump
                else
                    local oh = S.orig and S.orig.hum
                    if oh then
                        h.UseJumpPower = oh.useJumpPower
                        h.JumpPower = oh.jumpPower
                        h.JumpHeight = oh.jumpHeight
                    else
                        h.UseJumpPower = true
                        h.JumpPower = 50
                    end
                end
            end
        end)
        STATES.infJump = F.infJump
        UI.createToggle(r3, "infJump", function(v) F.infJump = v end)
        local r4 = UI.createRow(page, 52, O())
        UI.createSlider(r4, 50, 400, F.jump, "jump", 5, function(v)
            F.jump = v
            if F.jumpOn then
                local h = getHum()
                if h then
                    h.UseJumpPower = true
                    h.JumpPower = v
                end
            end
        end)

        UI.createDivider(page, "divFly", O())
        local r5 = UI.createRow(page, 38, O())
        STATES.fly = F.fly
        UI.createToggle(r5, "fly", function(v)
            F.fly = v
            if v then startFly() else stopFly() end
        end)
        STATES.antiFling = F.antiFling
        UI.createToggle(r5, "antiFling", function(v) F.antiFling = v end)
        local r6 = UI.createRow(page, 52, O())
        UI.createSlider(r6, 10, 300, F.flySpeed, "flySpeed", 5, function(v) F.flySpeed = v end)

        UI.createDivider(page, "divPhys", O())
        local r9 = UI.createRow(page, 38, O())
        STATES.gravityOn = F.gravityOn
        UI.createToggle(r9, "gravityOn", function(v)
            F.gravityOn = v
            captureOrig()
            if v then
                Workspace.Gravity = F.gravity
            else
                local o = S.orig
                Workspace.Gravity = o and o.gravity or 196.2
            end
        end)
        local r10 = UI.createRow(page, 52, O())
        UI.createSlider(r10, 0, 300, F.gravity, "gravity", 5, function(v)
            F.gravity = v
            if F.gravityOn then Workspace.Gravity = v end
        end)
    end

    --// ---------- SURVIVAL ----------
    do
        local O = makeOrder()
        local page = UI.createPage("Survival", "tabSurvival")
        UI.createDivider(page, "divProtect", O())

        local r1 = UI.createRow(page, 38, O())
        STATES.alarm = F.alarm
        UI.createToggle(r1, "alarm", function(v) F.alarm = v end)
        local r2 = UI.createRow(page, 52, O())
        UI.createSlider(r2, 20, 500, F.alarmDist, "alarmDist", 5, function(v) F.alarmDist = v end)

        local r3 = UI.createRow(page, 38, O())
        STATES.autoEscape = F.autoEscape
        UI.createToggle(r3, "autoEscape", function(v) F.autoEscape = v end)
        local r4 = UI.createRow(page, 52, O())
        UI.createSlider(r4, 20, 300, F.escapeDist, "escapeDist", 5, function(v) F.escapeDist = v end)
        note(page, "noteEscape", O)

        UI.createDivider(page, "divFarm", O())
        local r5 = UI.createRow(page, 38, O())
        STATES.autoFarm = F.autoFarm
        UI.createToggle(r5, "autoFarm", function(v) F.autoFarm = v end)
        STATES.antiAfk = F.antiAfk
        UI.createToggle(r5, "antiAfk", function(v) F.antiAfk = v end)
        local r6 = UI.createRow(page, 52, O())
        UI.createSlider(r6, 50, 3000, F.farmDist, "farmDist", 25, function(v) F.farmDist = v end)
        local r7 = UI.createRow(page, 52, O())
        UI.createSlider(r7, 3, 80, F.farmRadius, "farmRadius", 1, function(v) F.farmRadius = v end)
        UI.createDash(page, "farmStatus", O())
        note(page, "noteFarm", O)

        local r8 = UI.createRow(page, 38, O())
        UI.createActionButton(r8, "btnCollectNear", function()
            local root = getRoot()
            if not root then
                notify("Сбор", "Нет персонажа.")
                return
            end
            local n = tryCollectTargets(math.max(F.farmRadius, 50))
            notify("Сбор", n > 0 and ("Отправлено: " .. n) or "Рядом нет целей.", 3)
        end)
        UI.createActionButton(r8, "btnStatus", function()
            local nearest, d = getNearestNextbot()
            local h = getHum()
            notify("Состояние", string.format(
                "HP: %s\nБлижайший некстбот: %s (%d m)\nКарта: %s\nКоллектаблов: %d\nGlorp Cat: %d\nDowned игроков: %d",
                h and math.floor(h.Health) or "нет",
                nearest and nearest.Name or "нет",
                nearest and math.floor(d) or 0,
                tostring(stateGet("Map") or (getMap() and getMap():GetAttribute("MapName")) or "?"),
                countReadyCollectables(),
                #getGlorpCats(),
                #getDownedPlayers()
            ), 6)
        end)

        UI.createDivider(page, "divRevive", O())
        local rv1 = UI.createRow(page, 38, O())
        STATES.instantRespawn = F.instantRespawn
        UI.createToggle(rv1, "instantRespawn", function(v)
            F.instantRespawn = v
            if v then
                local ch = getChar()
                if ch and ch:GetAttribute("Downed") == true then requestSelfRespawn(ch) end
            else
                S.respawnToken += 1
            end
        end)
        STATES.autoRevive = F.autoRevive
        UI.createToggle(rv1, "autoRevive", function(v)
            F.autoRevive = v
            if v then
                F.autoReviveV1 = false
                F.autoReviveNative = false
                if UI.setToggle then
                    UI.setToggle("autoReviveV1", false, false)
                    UI.setToggle("autoReviveNative", false, false)
                end
            end
        end)

        local rv2 = UI.createRow(page, 38, O())
        STATES.respawnReturn = F.respawnReturn
        UI.createToggle(rv2, "respawnReturn", function(v) F.respawnReturn = v end)
        STATES.reviveAnyDist = F.reviveAnyDist
        UI.createToggle(rv2, "reviveAnyDist", function(v)
            setReviveAnyDist(v)
        end)

        local rv4 = UI.createRow(page, 38, O())
        STATES.autoReviveV1 = F.autoReviveV1
        UI.createToggle(rv4, "autoReviveV1", function(v)
            F.autoReviveV1 = v
            if v then
                F.autoRevive = false
                F.autoReviveNative = false
                if UI.setToggle then
                    UI.setToggle("autoRevive", false, false)
                    UI.setToggle("autoReviveNative", false, false)
                end
            end
        end)
        UI.createActionButton(rv4, "btnReviveV1", function()
            local target, dist = reviveV1Nearest()
            if not target then
                notify("Revive v1", "Downed-игроков нет.", 2)
                return
            end
            local ok, info = reviveV1(target)
            notify("Revive v1", ok and ("Возрождён: " .. target.name)
                or ("Не вышло: " .. tostring(info) .. " (" .. math.floor(dist or 0) .. " m)"), 3)
        end)

        local rv5 = UI.createRow(page, 38, O())
        STATES.autoReviveNative = F.autoReviveNative
        UI.createToggle(rv5, "autoReviveNative", function(v)
            F.autoReviveNative = v
            if v then
                F.autoRevive = false
                F.autoReviveV1 = false
                if UI.setToggle then
                    UI.setToggle("autoRevive", false, false)
                    UI.setToggle("autoReviveV1", false, false)
                end
            end
        end)
        UI.createActionButton(rv5, "btnReviveNative", function()
            local target, dist, why, ok = nativeReviveNearest()
            if not target then
                notify("Revive (native)", "Downed-игроков нет.", 2)
                return
            end
            notify("Revive (native)", ok and ("Возрождён: " .. target.name)
                or ("Не вышло: " .. tostring(why) .. " (" .. math.floor(dist or 0) .. " m)"), 3)
        end)

        local rv3 = UI.createRow(page, 38, O())
        UI.createActionButton(rv3, "btnReviveNear", function()
            local target, dist, why = reviveNearest(F.reviveAnyDist)
            if not target then
                if why == "self" then
                    notify("Возрождение", "Ты сам downed — сначала respawn.", 3)
                elseif why == "busy" then
                    notify("Возрождение", "Уже идёт другое возрождение.", 2)
                elseif dist then
                    if F.reviveAnyDist then
                        notify("Возрождение", string.format("Не удалось возродить downed в %d m.", math.floor(dist)), 3)
                    else
                        notify("Возрождение", string.format("Ближайший downed в %d m — включи дистанцию.", math.floor(dist)), 3)
                    end
                else
                    notify("Возрождение", "Downed-игроков нет.", 3)
                end
                return
            end
            notify("Возрождение", string.format("Revive → %s (%d m)", target.name, math.floor(dist or 0)), 2)
        end)
        UI.createActionButton(rv3, "btnReviveAll", function()
            local n = reviveAllDowned(F.reviveAnyDist)
            notify("Возрождение", n > 0 and ("Возрождено: " .. n)
                or (F.reviveAnyDist and "Не удалось возродить." or "Нет downed в радиусе 7 м."), 3)
        end)
        UI.createActionButton(rv3, "btnSelfRespawn", function()
            local ch = getChar()
            if ch and requestSelfRespawn(ch) then
                notify("Респавн", "Запрос отправлен.", 2)
            else
                notify("Респавн", "Ты не downed.", 2)
            end
        end)
        note(page, "noteRevive", O)
    end

    --// ---------- PLAYERS ----------
    do
        local O = makeOrder()
        local page = UI.createPage("Players", "tabPlayers")

        UI.createDivider(page, "divPlayers", O())
        UI.createPickList(page, "playerPick", "playerPick", function()
            local list = {}
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP then list[#list + 1] = p.Name end
            end
            table.sort(list)
            return list
        end, O())

        local function pickedPlayer()
            local v = UI.pickValues.playerPick
            return v and Players:FindFirstChild(tostring(v)) or nil
        end

        local rp1 = UI.createRow(page, 38, O())
        UI.createActionButton(rp1, "btnTpPlayer", function()
            local p = pickedPlayer()
            if not p then notify("Игроки", "Игрок не выбран.") return end
            local folder = Workspace:FindFirstChild("Players")
            local m = folder and folder:FindFirstChild(p.Name)
            local pos = m and partPos(m)
            if pos and tpTo(pos) then notify("Игроки", "ТП к " .. p.Name) else notify("Игроки", "Игрок не в игре.") end
        end)
        UI.createActionButton(rp1, "btnSpectate", function()
            local p = pickedPlayer()
            if not p then notify("Игроки", "Игрок не выбран.") return end
            local folder = Workspace:FindFirstChild("Players")
            local m = folder and folder:FindFirstChild(p.Name)
            local h = m and m:FindFirstChildOfClass("Humanoid")
            local cam = Workspace.CurrentCamera
            if h and cam then
                cam.CameraSubject = h
                cam.CameraType = Enum.CameraType.Custom
                notify("Игроки", "Наблюдение за " .. p.Name)
            else
                notify("Игроки", "Игрок не в игре.")
            end
        end)
        local rp2 = UI.createRow(page, 38, O())
        UI.createActionButton(rp2, "btnCopyNick", function()
            local p = pickedPlayer()
            if p then
                pcall(function() setclipboard(p.Name) end)
                notify("Игроки", "Скопировано: " .. p.Name)
            else
                notify("Игроки", "Игрок не выбран.")
            end
        end)
        UI.createDash(page, "playerList", O())

        UI.createDivider(page, "divBots", O())
        UI.createPickList(page, "nextbotPick", "nextbotPick", function()
            return (buildNextbotList())
        end, O())
        local rb1 = UI.createRow(page, 38, O())
        UI.createActionButton(rb1, "btnRefreshBots", function()
            local n = refreshNextbotDropdown(true)
            if n == 0 then notify("Некстботы", "Некстботов сейчас нет.") end
        end)
        UI.createActionButton(rb1, "btnTpBot", function()
            local v = UI.pickValues.nextbotPick
            local m = v and S.nextbotMap[tostring(v)]
            if not m or not m.Parent then
                notify("Некстботы", "Сначала обнови список.")
                return
            end
            local pos = partPos(m)
            if pos and tpTo(pos) then notify("Некстботы", "ТП к " .. m.Name) end
        end)
        local rb2 = UI.createRow(page, 38, O())
        UI.createActionButton(rb2, "btnSpectateBot", function()
            local v = UI.pickValues.nextbotPick
            local m = v and S.nextbotMap[tostring(v)]
            if not m or not m.Parent then
                notify("Некстботы", "Сначала обнови список.")
                return
            end
            local cam = Workspace.CurrentCamera
            local target = m:FindFirstChildOfClass("Humanoid") or m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
            local myHum = getHum()
            if cam and target then
                if cam.CameraSubject == target and myHum then
                    cam.CameraSubject = myHum
                    notify("Некстботы", "Наблюдение сброшено.")
                else
                    cam.CameraSubject = target
                    cam.CameraType = Enum.CameraType.Custom
                    notify("Некстботы", "Наблюдение: " .. m.Name)
                end
            end
        end)
        UI.createActionButton(rb2, "btnLookBot", function()
            local v = UI.pickValues.nextbotPick
            local m = v and S.nextbotMap[tostring(v)]
            if not m or not m.Parent then
                notify("Некстботы", "Сначала обнови список.")
                return
            end
            local cam = Workspace.CurrentCamera
            local pos = partPos(m)
            local root = getRoot()
            if cam and pos then
                cam.CFrame = CFrame.lookAt(
                    root and root.Position or cam.CFrame.Position,
                    pos
                )
                notify("Некстботы", "Камера на " .. m.Name)
            end
        end)
        UI.createDash(page, "nextbotList", O())
    end

    --// ---------- TELEPORT ----------
    do
        local O = makeOrder()
        local page = UI.createPage("Teleport", "tabTeleport")

        UI.createDivider(page, "divMapPoints", O())
        local rt1 = UI.createRow(page, 38, O())
        UI.createActionButton(rt1, "btnSpawn", function()
            local spawns = getSpawns()
            if #spawns == 0 then notify("Телепорт", "Спавны не найдены.") return end
            local s = spawns[math.random(#spawns)]
            local p = partPos(s)
            if p and tpTo(p) then notify("Телепорт", "Ты на спавне.") end
        end)
        UI.createActionButton(rt1, "btnSafeZone", function()
            local spots = getSafeZoneSpots()
            if #spots == 0 then notify("Телепорт", "Зон с полом не найдено.") return end
            local s = spots[math.random(#spots)]
            if tpTo(s.pos) then
                notify("Телепорт", "Ты в SafeZone.\nЭто кемпинг-зона: награды не начисляются.", 4)
            end
        end)
        local rt2 = UI.createRow(page, 38, O())
        UI.createActionButton(rt2, "btnNearestCollect", function()
            local root = getRoot()
            if not root then notify("Телепорт", "Нет персонажа.") return end
            local best, bestD
            for _, t in ipairs(getCollectTargets()) do
                local d = (t.pos - root.Position).Magnitude
                if not bestD or d < bestD then best, bestD = t, d end
            end
            if not best then notify("Телепорт", "Коллектаблов нет.") return end
            if tpTo(best.pos) then notify("Телепорт", "ТП к " .. best.model.Name) end
        end)
        UI.createActionButton(rt2, "btnRandomCollect", function()
            local list = getCollectTargets()
            if #list == 0 then notify("Телепорт", "Коллектаблов нет.") return end
            local c = list[math.random(#list)]
            if c.pos and tpTo(c.pos) then notify("Телепорт", "ТП к " .. tostring(c.model.Name)) end
        end)
        local rt3 = UI.createRow(page, 38, O())
        UI.createActionButton(rt3, "btnNearestSafe", function()
            local root = getRoot()
            if not root then notify("Телепорт", "Нет персонажа.") return end
            local best, bestD
            for _, s in ipairs(getSafeZoneSpots()) do
                local d = (s.pos - root.Position).Magnitude
                if not bestD or d < bestD then best, bestD = s.pos, d end
            end
            if best and tpTo(best) then
                notify("Телепорт", "Ты в SafeZone.\nЭто кемпинг-зона: награды не начисляются.", 4)
            else
                notify("Телепорт", "Зон с полом не найдено.")
            end
        end)
        UI.createActionButton(rt3, "btnTpCursor", function()
            local cam = Workspace.CurrentCamera
            if not cam then return end
            local mouse = UIS:GetMouseLocation()
            local ray = cam:ViewportPointToRay(mouse.X, mouse.Y)
            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Exclude
            local c = getChar()
            params.FilterDescendantsInstances = c and { c } or {}
            local result = Workspace:Raycast(ray.Origin, ray.Direction * 2000, params)
            if result then
                if tpTo(result.Position) then notify("Телепорт", "ТП к курсору.") end
            else
                notify("Телепорт", "Точка не найдена.")
            end
        end)
        note(page, "noteZones", O)

        UI.createDivider(page, "divPos", O())
        local rt4 = UI.createRow(page, 38, O())
        UI.createActionButton(rt4, "btnSavePos", function()
            local root = getRoot()
            if not root then notify("Позиции", "Нет персонажа.") return end
            S.posSaved = root.CFrame
            S.posSavedMap = stateGet("Map") or (getMap() and getMap():GetAttribute("MapName"))
            notify("Позиции", "Позиция сохранена.")
        end)
        UI.createActionButton(rt4, "btnReturnPos", function()
            if not S.posSaved then notify("Позиции", "Сначала сохрани позицию.") return end
            local root = getRoot()
            if not root then notify("Позиции", "Нет персонажа.") return end
            local curMap = stateGet("Map") or (getMap() and getMap():GetAttribute("MapName"))
            if S.posSavedMap and curMap and S.posSavedMap ~= curMap then
                notify("Позиции", "Точка сохранена на другой карте (" .. tostring(S.posSavedMap) .. ").\nВозврат отменён, чтобы не улететь за карту.", 5)
                return
            end
            root.CFrame = S.posSaved
            root.AssemblyLinearVelocity = Vector3.zero
            tpSeq += 1
            notify("Позиции", "Ты вернулся.")
        end)
        note(page, "noteVerify", O)
    end

    --// ---------- MISC ----------
    do
        local O = makeOrder()
        local page = UI.createPage("Misc", "tabMisc")
        UI.createDivider(page, "divUi", O())

        local rm1 = UI.createRow(page, 38, O())
        STATES.hideUI = F.hideUI
        UI.createToggle(rm1, "hideUI", function(v)
            F.hideUI = v
            setHideUI(v)
        end)
        STATES.hideAcc = F.hideAcc
        UI.createToggle(rm1, "hideAcc", function(v)
            F.hideAcc = v
            setHideAcc(v)
        end)
        local rm2 = UI.createRow(page, 38, O())
        STATES.playerLight = F.playerLight
        UI.createToggle(rm2, "playerLight", function(v)
            F.playerLight = v
            setPlayerLight(v)
        end)
        STATES.charScaleOn = F.charScaleOn
        UI.createToggle(rm2, "charScaleOn", function(v)
            F.charScaleOn = v
            if v then applyCharScale(F.charScale) else restoreCharScale() end
        end)
        local rm3 = UI.createRow(page, 52, O())
        UI.createSlider(rm3, 0.5, 2, F.charScale, "charScale", 0.05, function(v)
            F.charScale = v
            if F.charScaleOn then applyCharScale(v) end
        end)

        UI.createDivider(page, "divServer", O())
        local rm4 = UI.createRow(page, 38, O())
        UI.createActionButton(rm4, "btnCopyMap", function()
            local name = stateGet("Map") or (getMap() and getMap():GetAttribute("MapName")) or "?"
            pcall(function() setclipboard(tostring(name)) end)
            notify("Карта", "Скопировано: " .. tostring(name))
        end)
        UI.createActionButton(rm4, "btnCopyRegion", function()
            local r = Workspace:GetAttribute("ServerRegion") or "?"
            pcall(function() setclipboard(tostring(r)) end)
            notify("Сервер", "Регион: " .. tostring(r))
        end)
        local rm5 = UI.createRow(page, 38, O())
        STATES.rangeBypass = F.rangeBypass
        UI.createToggle(rm5, "rangeBypass", function(v)
            F.rangeBypass = v
            if v then
                local ok = setRangeBypass(true)
                if not ok then
                    F.rangeBypass = false
                    UI.setToggle("rangeBypass", false, false)
                    notify("VerifyRange", "Не удалось установить обход.")
                else
                    notify("VerifyRange", "Обход включён: проверка дистанции всегда возвращает true.", 5)
                end
            else
                setRangeBypass(false)
            end
        end)
        note(page, "noteRange", O)
        local rm6 = UI.createRow(page, 38, O())
        UI.createActionButton(rm6, "btnReconnect", function()
            pcall(function()
                TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP)
            end)
        end)
    end

    --// ---------- SETTINGS ----------
    do
        local O = makeOrder()
        local page = UI.createPage("Settings", "tabSettings")
        UI.createDivider(page, "divMenu", O())

        local rs1 = UI.createRow(page, 36, O())
        UI.langBtn = UI.createActionButton(rs1, "langBtn", function()
            STATES.language = (STATES.language == "English") and "Russian" or "English"
            UI.applyLanguage()
        end)
        UI.keybindBtn = UI.createActionButton(rs1, "menuKeyBtn", function()
            UI.startKeybindListen()
        end)
        UI.keybindBtn.BtnLabel.Text = getText("menuKeyBtn") .. "[" .. tostring(STATES.menuKey) .. "]"

        local rs2 = UI.createRow(page, 36, O())
        STATES.watermark = STATES.watermark ~= false
        UI.createToggle(rs2, "watermark", function(v)
            STATES.watermark = v
            if UI.wmFrame then UI.wmFrame.Visible = v end
        end)
        UI.changelogBtn = UI.createActionButton(rs2, "btnViewChangelog", function()
            UI.showChangelog()
        end)

        note(page, "noteUnload", O)
        local rs3 = UI.createRow(page, 38, O())
        UI.createActionButton(rs3, "btnUnload", function()
            if unloadHub then unloadHub() end
        end)

        -- финальная подгонка размеров строк
        UI.fitAllRows()
    end
end
--====================== HHH UI BUILD ======================--
local function BuildHubUI()
    local UI = {
        Runtime = { running = true, connections = {} },
        Pages = {},
        TabBtns = {},
        currentActiveTabBtn = nil,
        registeredSearchElements = {},
        registeredRows = {},
        localizedLabels = {},
        divLabels = {},
        noteLabels = {},
        UI_STORAGE = {},
        toggles = {},
        toggleRegistry = {},
        sliders = {},
        labels = {},
        pickValues = {},
        pickProviders = {},
        pickRecords = {},
        colorChips = {}
    }

    UI.ScreenGui = create("ScreenGui", {
        Name = "CleanHub_BW_Main",
        Parent = getGuiParent(),
        ResetOnSpawn = false,
        IgnoreGuiInset = true
    })

    local vp = Camera.ViewportSize
    local initialWidth = G.Math.clamp(vp.X * 0.52, 480, 660)
    local initialHeight = G.Math.clamp(vp.Y * 0.62, 330, 450)

    UI.MainFrame = create("Frame", {
        Name = "MainFrame",
        Size = G.Math.ud2(0, initialWidth, 0, initialHeight),
        Position = G.Math.ud2(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = G.Math.rgb(14, 14, 18),
        Active = true,
        ClipsDescendants = true,
        Parent = UI.ScreenGui
    }, {
        cCorner(14),
        cStroke(G.Math.rgb(50, 50, 60), 1.5),
        create("UISizeConstraint", {MinSize = Vector2.new(450, 300), MaxSize = Vector2.new(900, 680)})
    })

    UI.MainScale = create("UIScale", {Scale = 1, Parent = UI.MainFrame})

    UI.TopBar = create("Frame", {
        Name = "TopBar",
        Size = G.Math.ud2(1, 0, 0, 42),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Parent = UI.MainFrame
    }, {
        create("TextLabel", {
            Size = G.Math.ud2(0, 260, 1, 0),
            Position = G.Math.ud2(0, 15, 0, 0),
            BackgroundTransparency = 1,
            Text = "EVADE HUB  ·  HHH UI",
            TextColor3 = G.Math.rgb(255, 255, 255),
            Font = Enum.Font.GothamBlack,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left
        }),
        create("TextLabel", {
            Name = "VersionTag",
            Size = G.Math.ud2(0, 120, 1, 0),
            Position = G.Math.ud2(0, 15, 0, 0),
            BackgroundTransparency = 1,
            Text = "",
            TextColor3 = G.Math.rgb(130, 130, 145),
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
            Visible = false
        })
    })
    makeDraggable(UI.TopBar, UI.MainFrame)

    UI.closeBtn = create("TextButton", {
        Name = "CloseBtn",
        Size = G.Math.ud2(0, 28, 0, 28),
        Position = G.Math.ud2(1, -36, 0.5, -14),
        BackgroundColor3 = G.Math.rgb(24, 24, 30),
        Text = "X",
        TextColor3 = G.Math.rgb(200, 200, 210),
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        AutoButtonColor = false,
        Parent = UI.TopBar
    }, { cCorner(7), cStroke(G.Math.rgb(45, 45, 55), 1) })

    UI.minBtn = create("TextButton", {
        Name = "MinBtn",
        Size = G.Math.ud2(0, 28, 0, 28),
        Position = G.Math.ud2(1, -70, 0.5, -14),
        BackgroundColor3 = G.Math.rgb(24, 24, 30),
        Text = "—",
        TextColor3 = G.Math.rgb(200, 200, 210),
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        AutoButtonColor = false,
        Parent = UI.TopBar
    }, { cCorner(7), cStroke(G.Math.rgb(45, 45, 55), 1) })

    UI.closeBtn.MouseEnter:Connect(function()
        G.Services.TweenService:Create(UI.closeBtn, G.Math.tw(0.15), {BackgroundColor3 = G.Math.rgb(200, 45, 45), TextColor3 = G.Math.rgb(255, 255, 255)}):Play()
    end)
    UI.closeBtn.MouseLeave:Connect(function()
        G.Services.TweenService:Create(UI.closeBtn, G.Math.tw(0.15), {BackgroundColor3 = G.Math.rgb(24, 24, 30), TextColor3 = G.Math.rgb(200, 200, 210)}):Play()
    end)
    UI.minBtn.MouseEnter:Connect(function()
        G.Services.TweenService:Create(UI.minBtn, G.Math.tw(0.15), {BackgroundColor3 = G.Math.rgb(45, 45, 55), TextColor3 = G.Math.rgb(255, 255, 255)}):Play()
    end)
    UI.minBtn.MouseLeave:Connect(function()
        G.Services.TweenService:Create(UI.minBtn, G.Math.tw(0.15), {BackgroundColor3 = G.Math.rgb(24, 24, 30), TextColor3 = G.Math.rgb(200, 200, 210)}):Play()
    end)

    UI.ResizeGrip = create("ImageButton", {
        Name = "ResizeCorner",
        Size = G.Math.ud2(0, 20, 0, 20),
        Position = G.Math.ud2(1, 0, 1, 0),
        AnchorPoint = Vector2.new(1, 1),
        BackgroundTransparency = 1,
        Image = "rbxassetid://5854832560",
        ImageColor3 = G.Math.rgb(140, 140, 150),
        ImageTransparency = 0.4,
        ZIndex = 25,
        Parent = UI.MainFrame
    })

    local isResizing = false
    local resizeStartPos = Vector2.new(0, 0)
    local resizeStartSize = Vector2.new(initialWidth, initialHeight)

    UI.ResizeGrip.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isResizing = true
            resizeStartPos = Vector2.new(input.Position.X, input.Position.Y)
            resizeStartSize = Vector2.new(UI.MainFrame.AbsoluteSize.X, UI.MainFrame.AbsoluteSize.Y)
            G.Services.TweenService:Create(UI.ResizeGrip, G.Math.tw(0.1), {ImageColor3 = G.Math.rgb(255, 255, 255), ImageTransparency = 0}):Play()
        end
    end)

    UI.Runtime.connections[#UI.Runtime.connections + 1] = G.Services.UserInputService.InputChanged:Connect(function(input)
        if isResizing and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = Vector2.new(input.Position.X, input.Position.Y) - resizeStartPos
            UI.MainFrame.Size = G.Math.ud2(0,
                G.Math.clamp(resizeStartSize.X + delta.X, 450, 900),
                0, G.Math.clamp(resizeStartSize.Y + delta.Y, 300, 680))
        end
    end)

    UI.Runtime.connections[#UI.Runtime.connections + 1] = G.Services.UserInputService.InputEnded:Connect(function(input)
        if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and isResizing then
            isResizing = false
            G.Services.TweenService:Create(UI.ResizeGrip, G.Math.tw(0.2), {ImageColor3 = G.Math.rgb(140, 140, 150), ImageTransparency = 0.4}):Play()
        end
    end)

    UI.Sidebar = create("Frame", {
        Name = "Sidebar",
        Size = G.Math.ud2(0, 130, 1, -42),
        Position = G.Math.ud2(0, 0, 0, 42),
        BackgroundColor3 = G.Math.rgb(20, 20, 24),
        BorderSizePixel = 0,
        ZIndex = 5,
        Parent = UI.MainFrame
    }, {
        cCorner(14),
        create("Frame", {Name = "TopPatch", Size = G.Math.ud2(1, 0, 0, 16), BackgroundColor3 = G.Math.rgb(20, 20, 24), BorderSizePixel = 0}),
        create("Frame", {Name = "RightPatch", Size = G.Math.ud2(0, 16, 1, 0), Position = G.Math.ud2(1, -16, 0, 0), BackgroundColor3 = G.Math.rgb(20, 20, 24), BorderSizePixel = 0})
    })

    UI.SidebarContent = create("ScrollingFrame", {
        Name = "ButtonContainer",
        Size = G.Math.ud2(1, 0, 1, 0),
        BackgroundTransparency = 1,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = G.Math.rgb(80, 80, 95),
        CanvasSize = G.Math.ud2(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ZIndex = 6,
        Parent = UI.Sidebar
    }, {
        create("UIPadding", {PaddingTop = G.Math.ud(0, 8), PaddingBottom = G.Math.ud(0, 8)}),
        create("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = G.Math.ud(0, 5), HorizontalAlignment = Enum.HorizontalAlignment.Center})
    })

    UI.ContentBackdrop = create("Frame", {
        Name = "ContentBackdrop",
        Size = G.Math.ud2(1, -130, 1, -42),
        Position = G.Math.ud2(0, 130, 0, 42),
        BackgroundColor3 = G.Math.rgb(16, 16, 20),
        BorderSizePixel = 0,
        ZIndex = 4,
        Parent = UI.MainFrame
    }, { cCorner(14) })

    UI.Content = create("Frame", {
        Name = "Content",
        Size = G.Math.ud2(1, -130, 1, -42),
        Position = G.Math.ud2(0, 130, 0, 42),
        BackgroundTransparency = 1,
        ZIndex = 5,
        Parent = UI.MainFrame
    })

    UI.SearchContainer = create("Frame", {
        Name = "SearchBarFrame",
        Size = G.Math.ud2(1, -20, 0, 32),
        Position = G.Math.ud2(0, 10, 0, 6),
        BackgroundColor3 = G.Math.rgb(22, 22, 28),
        ZIndex = 6,
        Parent = UI.Content
    }, {
        cCorner(6),
        cStroke(G.Math.rgb(40, 40, 50), 1),
        create("ImageLabel", {
            Size = G.Math.ud2(0, 14, 0, 14),
            Position = G.Math.ud2(0, 9, 0.5, -7),
            BackgroundTransparency = 1,
            Image = "rbxassetid://3926305904",
            ImageRectOffset = Vector2.new(964, 324),
            ImageRectSize = Vector2.new(36, 36),
            ImageColor3 = G.Math.rgb(140, 140, 155)
        })
    })

    UI.SearchBox = create("TextBox", {
        Size = G.Math.ud2(1, -56, 1, 0),
        Position = G.Math.ud2(0, 30, 0, 0),
        BackgroundTransparency = 1,
        PlaceholderText = getText("searchPlaceholder"),
        Text = "",
        TextColor3 = G.Math.rgb(240, 240, 250),
        PlaceholderColor3 = G.Math.rgb(120, 120, 135),
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        ZIndex = 7,
        Parent = UI.SearchContainer
    })

    UI.SearchClearBtn = create("TextButton", {
        Name = "ClearSearchBtn",
        Size = G.Math.ud2(0, 22, 0, 22),
        Position = G.Math.ud2(1, -26, 0.5, -11),
        BackgroundColor3 = G.Math.rgb(32, 32, 40),
        Text = "✖",
        TextColor3 = G.Math.rgb(160, 160, 175),
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        Visible = false,
        AutoButtonColor = false,
        ZIndex = 8,
        Parent = UI.SearchContainer
    }, { cCorner(11) })

    UI.SearchClearBtn.MouseButton1Click:Connect(function()
        UI.SearchBox.Text = ""
        UI.applySearchFilter("")
    end)

    UI.MiniButton = create("TextButton", {
        Size = G.Math.ud2(0, 48, 0, 48),
        Position = G.Math.ud2(0, 20, 0.5, -24),
        BackgroundColor3 = G.Math.rgb(18, 18, 24),
        Text = "",
        Visible = false,
        Parent = UI.ScreenGui
    }, {
        cCorner(12),
        cStroke(G.Math.rgb(70, 70, 85), 1.5),
        create("TextLabel", {
            Size = G.Math.ud2(1, -10, 1, -10),
            Position = G.Math.ud2(0, 5, 0, 5),
            BackgroundTransparency = 1,
            Text = "EV",
            TextColor3 = G.Math.rgb(240, 240, 245),
            Font = Enum.Font.GothamBlack,
            TextSize = 14
        })
    })
    makeDraggable(UI.MiniButton)

    UI.wmFrame = create("Frame", {
        Name = "Watermark",
        Size = G.Math.ud2(0, 300, 0, 28),
        Position = G.Math.ud2(0.5, -150, 0, 10),
        BackgroundColor3 = G.Math.rgb(14, 14, 18),
        BackgroundTransparency = 0.15,
        Visible = states.watermark,
        Parent = UI.ScreenGui
    }, {
        cCorner(8),
        cStroke(G.Math.rgb(60, 60, 75), 1.2),
        create("TextLabel", {
            Name = "StatsTxt",
            Size = G.Math.ud2(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Text = "EVADE HUB  |  FPS: 60  |  Ping: 0ms",
            TextColor3 = G.Math.rgb(240, 240, 245),
            Font = Enum.Font.GothamBold,
            TextSize = 11
        })
    })
    makeDraggable(UI.wmFrame)

    UI.ModalOverlay = create("Frame", {
        Name = "ModalOverlay",
        Size = G.Math.ud2(1, 0, 1, 0),
        BackgroundColor3 = G.Math.rgb(0, 0, 0),
        BackgroundTransparency = 1,
        Visible = false,
        ZIndex = 50,
        Parent = UI.MainFrame
    }, { cCorner(14) })

    UI.ModalCard = create("Frame", {
        Name = "ModalCard",
        Size = G.Math.ud2(0, 290, 0, 145),
        Position = G.Math.ud2(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = G.Math.rgb(20, 20, 26),
        ZIndex = 51,
        Parent = UI.ModalOverlay
    }, {
        cCorner(10),
        cStroke(G.Math.rgb(60, 60, 75), 1.5),
        create("TextLabel", {
            Name = "Title",
            Size = G.Math.ud2(1, -20, 0, 24),
            Position = G.Math.ud2(0, 10, 0, 14),
            BackgroundTransparency = 1,
            Text = getText("modalCloseTitle"),
            TextColor3 = G.Math.rgb(255, 255, 255),
            Font = Enum.Font.GothamBlack,
            TextSize = 13,
            ZIndex = 52
        }),
        create("TextLabel", {
            Name = "Desc",
            Size = G.Math.ud2(1, -28, 0, 36),
            Position = G.Math.ud2(0, 14, 0, 42),
            BackgroundTransparency = 1,
            Text = getText("modalCloseDesc"),
            TextColor3 = G.Math.rgb(180, 180, 195),
            Font = Enum.Font.GothamMedium,
            TextSize = 11,
            TextWrapped = true,
            ZIndex = 52
        })
    })

    UI.ModalBtnRow = create("Frame", {
        Size = G.Math.ud2(1, -24, 0, 32),
        Position = G.Math.ud2(0, 12, 1, -44),
        BackgroundTransparency = 1,
        ZIndex = 52,
        Parent = UI.ModalCard
    }, {
        create("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = G.Math.ud(0.06, 0), HorizontalAlignment = Enum.HorizontalAlignment.Center})
    })

    UI.modalBtnCancel = create("TextButton", {
        Size = G.Math.ud2(0.47, 0, 1, 0),
        BackgroundColor3 = G.Math.rgb(32, 32, 40),
        Text = getText("modalBtnCancel"),
        TextColor3 = G.Math.rgb(220, 220, 235),
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        ZIndex = 53,
        Parent = UI.ModalBtnRow
    }, { cCorner(6), cStroke(G.Math.rgb(50, 50, 65), 1) })

    UI.modalBtnConfirm = create("TextButton", {
        Size = G.Math.ud2(0.47, 0, 1, 0),
        BackgroundColor3 = G.Math.rgb(210, 45, 45),
        Text = getText("modalBtnConfirm"),
        TextColor3 = G.Math.rgb(255, 255, 255),
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        ZIndex = 53,
        Parent = UI.ModalBtnRow
    }, { cCorner(6) })

    UI.showCloseConfirmation = function(show)
        if show then
            UI.ModalOverlay.Visible = true
            UI.ModalCard.Size = G.Math.ud2(0, 260, 0, 130)
            G.Services.TweenService:Create(UI.ModalOverlay, G.Math.tw(0.2), {BackgroundTransparency = 0.45}):Play()
            G.Services.TweenService:Create(UI.ModalCard, G.Math.tw(0.25, Enum.EasingStyle.Back), {Size = G.Math.ud2(0, 290, 0, 145)}):Play()
        else
            local t = G.Services.TweenService:Create(UI.ModalOverlay, G.Math.tw(0.18), {BackgroundTransparency = 1})
            G.Services.TweenService:Create(UI.ModalCard, G.Math.tw(0.18), {Size = G.Math.ud2(0, 260, 0, 130)}):Play()
            t:Play()
            t.Completed:Connect(function()
                if UI.ModalOverlay.BackgroundTransparency >= 0.99 then
                    UI.ModalOverlay.Visible = false
                end
            end)
        end
    end

    UI.closeBtn.MouseButton1Click:Connect(function() UI.showCloseConfirmation(true) end)
    UI.modalBtnCancel.MouseButton1Click:Connect(function() UI.showCloseConfirmation(false) end)
    UI.modalBtnConfirm.MouseButton1Click:Connect(function()
        UI.showCloseConfirmation(false)
        if unloadHub then
            unloadHub()
        else
            UI.destroy()
        end
    end)

    UI.guiOpen = true
    UI.setMenuOpen = function(open)
        UI.guiOpen = open
        if open then
            UI.MiniButton.Visible = false
            UI.MainFrame.Visible = true
            setSmartFade(UI.MainFrame, false)
            UI.MainScale.Scale = 0.88
            G.Services.TweenService:Create(UI.MainScale, G.Math.tw(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Scale = 1}):Play()
        else
            UI.showCloseConfirmation(false)
            local t = G.Services.TweenService:Create(UI.MainScale, G.Math.tw(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Scale = 0.85})
            setSmartFade(UI.MainFrame, true)
            t:Play()
            t.Completed:Connect(function()
                if not UI.guiOpen then
                    UI.MainFrame.Visible = false
                    UI.MiniButton.Visible = true
                    UI.MiniButton.Size = G.Math.ud2(0, 36, 0, 36)
                    G.Services.TweenService:Create(UI.MiniButton, G.Math.tw(0.25, Enum.EasingStyle.Back), {Size = G.Math.ud2(0, 48, 0, 48)}):Play()
                end
            end)
        end
    end

    UI.minBtn.MouseButton1Click:Connect(function() UI.setMenuOpen(false) end)
    UI.MiniButton.MouseButton1Click:Connect(function() UI.setMenuOpen(true) end)

    UI.applySearchFilter = function(query)
        query = string.lower(query or "")
        UI.SearchClearBtn.Visible = (query ~= "")

        for _, item in ipairs(UI.registeredSearchElements) do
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

        for _, rowData in ipairs(UI.registeredRows) do
            local row = rowData.frame
            if row and row.Parent then
                if query == "" then
                    row.Visible = (rowData.defaultVisible ~= false)
                else
                    local hasVisible = false
                    for _, c in ipairs(row:GetChildren()) do
                        if c:IsA("GuiObject") and c.Visible then
                            hasVisible = true
                            break
                        end
                    end
                    row.Visible = hasVisible
                end
            end
        end
    end

    UI.SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        UI.applySearchFilter(UI.SearchBox.Text)
    end)

    -- ====================================================================
    --                     КОНСТРУКТОРЫ ЭЛЕМЕНТОВ
    -- ====================================================================
    UI.setActiveTab = function(record)
        if not record or not record.instance or not record.page then return end
        UI.currentActiveTabBtn = record.instance
        for _, p in pairs(UI.Pages) do p.Visible = false end
        for _, b in pairs(UI.TabBtns) do
            if b.instance ~= record.instance then
                G.Services.TweenService:Create(b.instance, G.Math.tw(0.2), {TextColor3 = G.Math.rgb(140, 140, 155), BackgroundTransparency = 1}):Play()
            end
        end
        record.page.Visible = true
        G.Services.TweenService:Create(record.instance, G.Math.tw(0.2), {
            TextColor3 = G.Math.rgb(255, 255, 255),
            BackgroundColor3 = G.Math.rgb(40, 40, 50),
            BackgroundTransparency = 0
        }):Play()
    end

    UI.createPage = function(internalName, tabKey)
        local page = create("ScrollingFrame", {
            Name = internalName,
            Size = G.Math.ud2(1, -20, 1, -44),
            Position = G.Math.ud2(0, 10, 0, 42),
            BackgroundTransparency = 1,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = G.Math.rgb(75, 75, 90),
            Visible = false,
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            CanvasSize = G.Math.ud2(0, 0, 0, 0),
            ScrollingDirection = Enum.ScrollingDirection.Y,
            ZIndex = 6,
            Parent = UI.Content
        }, {
            create("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = G.Math.ud(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Center}),
            create("UIPadding", {PaddingTop = G.Math.ud(0, 4), PaddingBottom = G.Math.ud(0, 18)})
        })
        UI.Pages[internalName] = page

        local btn = create("TextButton", {
            Size = G.Math.ud2(0.9, 0, 0, 34),
            BackgroundColor3 = G.Math.rgb(28, 28, 34),
            BackgroundTransparency = 1,
            Text = getText(tabKey),
            TextColor3 = G.Math.rgb(140, 140, 155),
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            TextScaled = true,
            TextWrapped = true,
            ClipsDescendants = true,
            ZIndex = 7,
            Parent = UI.SidebarContent
        }, { cCorner(6), cTextConstraint(9, 12) })

        local record = { instance = btn, key = tabKey, page = page }
        UI.TabBtns[#UI.TabBtns + 1] = record

        btn.MouseEnter:Connect(function()
            if UI.currentActiveTabBtn ~= btn then
                G.Services.TweenService:Create(btn, G.Math.tw(0.15), {TextColor3 = G.Math.rgb(230, 230, 240)}):Play()
            end
        end)
        btn.MouseLeave:Connect(function()
            if UI.currentActiveTabBtn ~= btn then
                G.Services.TweenService:Create(btn, G.Math.tw(0.15), {TextColor3 = G.Math.rgb(140, 140, 155)}):Play()
            end
        end)
        btn.MouseButton1Click:Connect(function()
            UI.setActiveTab(record)
        end)

        return page
    end

    UI.createDivider = function(parent, textKey, order)
        local lbl = create("TextLabel", {
            Size = G.Math.ud2(0.98, 0, 0, 18),
            BackgroundTransparency = 1,
            Text = "— " .. string.upper(getText(textKey)) .. " —",
            TextColor3 = G.Math.rgb(120, 120, 135),
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            LayoutOrder = order or 0,
            TextXAlignment = Enum.TextXAlignment.Center,
            ZIndex = 7,
            Parent = parent
        })
        UI.divLabels[#UI.divLabels + 1] = { label = lbl, key = textKey }
        return lbl
    end

    UI.createRow = function(parent, height, order)
        height = height or 38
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
        UI.registeredRows[#UI.registeredRows + 1] = { frame = row, defaultVisible = true, height = height }
        return row
    end

    UI.fitRow = function(row, height)
        if not row then return end
        local children = {}
        for _, child in ipairs(row:GetChildren()) do
            if child:IsA("GuiObject") then
                table.insert(children, child)
            end
        end
        local n = #children
        if n == 0 then return end
        local gap = 6
        local h = height or row.Size.Y.Offset
        if h <= 0 then h = 38 end
        for _, child in ipairs(children) do
            child.Size = G.Math.ud2(1 / n, -math.floor(((n - 1) * gap) / n), 0, h)
        end
    end

    UI.fitAllRows = function()
        for _, r in ipairs(UI.registeredRows) do
            if r.frame and r.frame.Parent then
                UI.fitRow(r.frame, r.height)
            end
        end
    end

    UI.createToggle = function(parent, key, cb)
        local isInsideRow = parent:IsA("Frame") and parent.Name == "Row"
        local isOn = states[key] == true

        local btn = create("TextButton", {
            Name = "Toggle_" .. key,
            Size = isInsideRow and G.Math.ud2(0.48, 0, 1, 0) or G.Math.ud2(0.98, 0, 0, 38),
            BackgroundColor3 = G.Math.rgb(22, 22, 28),
            AutoButtonColor = false,
            Text = "",
            ClipsDescendants = true,
            ZIndex = 7,
            Parent = parent
        }, { cCorner(8), cStroke(isOn and G.Math.rgb(65, 65, 80) or G.Math.rgb(42, 42, 52), 1) })

        local label = create("TextLabel", {
            Name = "BtnLabel",
            Size = G.Math.ud2(1, -54, 1, -4),
            Position = G.Math.ud2(0, 10, 0, 2),
            BackgroundTransparency = 1,
            Text = getText(key),
            TextColor3 = isOn and G.Math.rgb(255, 255, 255) or G.Math.rgb(200, 200, 215),
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            TextScaled = true,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            ZIndex = 8,
            Parent = btn
        }, { cTextConstraint(8, 11) })

        local switchTrack = create("Frame", {
            Name = "Track",
            Size = G.Math.ud2(0, 34, 0, 18),
            Position = G.Math.ud2(1, -44, 0.5, -9),
            BackgroundColor3 = isOn and G.Math.rgb(240, 240, 245) or G.Math.rgb(40, 40, 50),
            ZIndex = 8,
            Parent = btn
        }, { cCorner(9) })

        local switchDot = create("Frame", {
            Name = "Dot",
            Size = G.Math.ud2(0, 14, 0, 14),
            Position = isOn and G.Math.ud2(1, -16, 0.5, -7) or G.Math.ud2(0, 2, 0.5, -7),
            BackgroundColor3 = isOn and G.Math.rgb(16, 16, 20) or G.Math.rgb(150, 150, 165),
            ZIndex = 9,
            Parent = switchTrack
        }, { cCorner(7) })

        local stroke = btn:FindFirstChildOfClass("UIStroke")

        local function updateVisual(state)
            G.Services.TweenService:Create(switchTrack, G.Math.tw(0.16), {
                BackgroundColor3 = state and G.Math.rgb(240, 240, 245) or G.Math.rgb(40, 40, 50)
            }):Play()
            G.Services.TweenService:Create(switchDot, G.Math.tw(0.16, Enum.EasingStyle.Quad), {
                Position = state and G.Math.ud2(1, -16, 0.5, -7) or G.Math.ud2(0, 2, 0.5, -7),
                BackgroundColor3 = state and G.Math.rgb(16, 16, 20) or G.Math.rgb(150, 150, 165)
            }):Play()
            G.Services.TweenService:Create(label, G.Math.tw(0.16), {
                TextColor3 = state and G.Math.rgb(255, 255, 255) or G.Math.rgb(200, 200, 215)
            }):Play()
            if stroke then
                G.Services.TweenService:Create(stroke, G.Math.tw(0.16), {
                    Color = state and G.Math.rgb(75, 75, 95) or G.Math.rgb(42, 42, 52)
                }):Play()
            end
        end

        local function setState(value, fire)
            states[key] = value == true
            updateVisual(states[key])
            if fire and cb then cb(states[key]) end
        end

        UI.toggles[key] = btn
        UI.toggleRegistry[key] = setState
        UI.UI_STORAGE[key] = UI.UI_STORAGE[key] or {}
        table.insert(UI.UI_STORAGE[key], { kind = "toggle", label = label })
        UI.registeredSearchElements[#UI.registeredSearchElements + 1] = { container = btn, key = key }

        btn.MouseButton1Click:Connect(function()
            G.Services.TweenService:Create(btn, G.Math.tw(0.08), {BackgroundColor3 = G.Math.rgb(32, 32, 40)}):Play()
            task.delay(0.1, function()
                G.Services.TweenService:Create(btn, G.Math.tw(0.15), {BackgroundColor3 = G.Math.rgb(22, 22, 28)}):Play()
            end)
            setState(not states[key], true)
        end)

        return btn
    end

    UI.setToggle = function(key, value, fire)
        local setter = UI.toggleRegistry[key]
        if setter then setter(value, fire ~= false) end
    end

    UI.createSlider = function(parent, min, max, default, key, step, cb)
        step = step or 1
        states[key] = G.Math.clamp(default or min, min, max)
        local isInsideRow = parent:IsA("Frame") and parent.Name == "Row"

        local cont = create("Frame", {
            Name = "Slider_" .. key,
            Size = isInsideRow and G.Math.ud2(0.48, 0, 1, 0) or G.Math.ud2(0.98, 0, 0, 52),
            BackgroundColor3 = G.Math.rgb(22, 22, 28),
            ClipsDescendants = true,
            ZIndex = 7,
            Parent = parent
        }, { cCorner(8), cStroke(G.Math.rgb(42, 42, 52), 1) })

        local lbl = create("TextLabel", {
            Name = "Title",
            Size = G.Math.ud2(1, -74, 0, 20),
            Position = G.Math.ud2(0, 10, 0, 4),
            BackgroundTransparency = 1,
            Text = getText(key),
            TextColor3 = G.Math.rgb(230, 230, 240),
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            TextScaled = true,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            ZIndex = 8,
            Parent = cont
        }, { cTextConstraint(8, 11) })

        local valBox = create("TextBox", {
            Name = "ValueInput",
            Size = G.Math.ud2(0, 48, 0, 18),
            Position = G.Math.ud2(1, -58, 0, 5),
            BackgroundColor3 = G.Math.rgb(32, 32, 40),
            Text = tostring(states[key]),
            TextColor3 = G.Math.rgb(255, 255, 255),
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            ClearTextOnFocus = false,
            ZIndex = 8,
            Parent = cont
        }, { cCorner(4) })

        local decBtn = create("TextButton", {
            Name = "DecBtn",
            Size = G.Math.ud2(0, 24, 0, 22),
            Position = G.Math.ud2(0, 8, 0, 25),
            BackgroundColor3 = G.Math.rgb(28, 28, 36),
            Text = "—",
            TextColor3 = G.Math.rgb(200, 200, 215),
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            AutoButtonColor = false,
            ZIndex = 9,
            Parent = cont
        }, { cCorner(4), cStroke(G.Math.rgb(45, 45, 55), 1) })

        local incBtn = create("TextButton", {
            Name = "IncBtn",
            Size = G.Math.ud2(0, 24, 0, 22),
            Position = G.Math.ud2(1, -32, 0, 25),
            BackgroundColor3 = G.Math.rgb(28, 28, 36),
            Text = "+",
            TextColor3 = G.Math.rgb(200, 200, 215),
            Font = Enum.Font.GothamBold,
            TextSize = 12,
            AutoButtonColor = false,
            ZIndex = 9,
            Parent = cont
        }, { cCorner(4), cStroke(G.Math.rgb(45, 45, 55), 1) })

        local hitZone = create("TextButton", {
            Name = "SlideHitZone",
            Size = G.Math.ud2(1, -74, 0, 22),
            Position = G.Math.ud2(0, 37, 0, 25),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 9,
            Parent = cont
        })

        local slideTrack = create("Frame", {
            Name = "TrackVisual",
            Size = G.Math.ud2(1, 0, 0, 6),
            Position = G.Math.ud2(0, 0, 0.5, -3),
            BackgroundColor3 = G.Math.rgb(14, 14, 18),
            BorderSizePixel = 0,
            ZIndex = 8,
            Parent = hitZone
        }, { cCorner(3) })

        local fillPct = G.Math.clamp((states[key] - min) / (max - min), 0, 1)
        local fill = create("Frame", {
            Name = "Fill",
            Size = G.Math.ud2(fillPct, 0, 1, 0),
            BackgroundColor3 = G.Math.rgb(240, 240, 250),
            ZIndex = 9,
            Parent = slideTrack
        }, { cCorner(3) })

        local function fmtVal(val)
            if step < 1 then
                return string.format("%.2f", val)
            end
            return tostring(math.floor(val + 0.5))
        end

        local function applyVal(val, updateBox)
            val = G.Math.clamp(val, min, max)
            if step > 0 then val = math.floor((val / step) + 0.5) * step end
            val = G.Math.clamp(val, min, max)
            states[key] = val
            local pct = G.Math.clamp((val - min) / (max - min), 0, 1)
            G.Services.TweenService:Create(fill, G.Math.tw(0.08), {Size = G.Math.ud2(pct, 0, 1, 0)}):Play()
            if updateBox then valBox.Text = fmtVal(val) end
            if cb then cb(val) end
        end

        valBox.Text = fmtVal(states[key])

        decBtn.MouseButton1Click:Connect(function()
            applyVal(states[key] - step, true)
            G.Services.TweenService:Create(decBtn, G.Math.tw(0.08), {BackgroundColor3 = G.Math.rgb(45, 45, 55)}):Play()
            task.delay(0.1, function() G.Services.TweenService:Create(decBtn, G.Math.tw(0.1), {BackgroundColor3 = G.Math.rgb(28, 28, 36)}):Play() end)
        end)

        incBtn.MouseButton1Click:Connect(function()
            applyVal(states[key] + step, true)
            G.Services.TweenService:Create(incBtn, G.Math.tw(0.08), {BackgroundColor3 = G.Math.rgb(45, 45, 55)}):Play()
            task.delay(0.1, function() G.Services.TweenService:Create(incBtn, G.Math.tw(0.1), {BackgroundColor3 = G.Math.rgb(28, 28, 36)}):Play() end)
        end)

        valBox.FocusLost:Connect(function()
            local num = tonumber(valBox.Text)
            if num then applyVal(num, true) else valBox.Text = fmtVal(states[key]) end
        end)

        local dragging = false
        hitZone.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                local percent = G.Math.clamp((input.Position.X - hitZone.AbsolutePosition.X) / math.max(hitZone.AbsoluteSize.X, 1), 0, 1)
                applyVal(min + (max - min) * percent, true)
            end
        end)

        UI.Runtime.connections[#UI.Runtime.connections + 1] = G.Services.UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)

        UI.Runtime.connections[#UI.Runtime.connections + 1] = G.Services.UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local percent = G.Math.clamp((input.Position.X - hitZone.AbsolutePosition.X) / math.max(hitZone.AbsoluteSize.X, 1), 0, 1)
                applyVal(min + (max - min) * percent, true)
            end
        end)

        UI.sliders[key] = { set = applyVal, get = function() return states[key] end }
        UI.UI_STORAGE[key] = UI.UI_STORAGE[key] or {}
        table.insert(UI.UI_STORAGE[key], { kind = "slider", label = lbl })
        UI.registeredSearchElements[#UI.registeredSearchElements + 1] = { container = cont, key = key }

        return cont
    end

    UI.createActionButton = function(parent, key, cb)
        local isInsideRow = parent:IsA("Frame") and parent.Name == "Row"

        local label = create("TextLabel", {
            Name = "BtnLabel",
            Size = G.Math.ud2(1, -14, 1, -4),
            Position = G.Math.ud2(0, 7, 0, 2),
            BackgroundTransparency = 1,
            Text = getText(key),
            TextColor3 = G.Math.rgb(240, 240, 250),
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            TextScaled = true,
            TextWrapped = true,
            ZIndex = 8
        }, { cTextConstraint(8, 11) })

        local btn = create("TextButton", {
            Name = "Action_" .. key,
            Size = isInsideRow and G.Math.ud2(0.48, 0, 1, 0) or G.Math.ud2(0.98, 0, 0, 38),
            Text = "",
            BackgroundColor3 = G.Math.rgb(28, 28, 36),
            AutoButtonColor = false,
            ClipsDescendants = true,
            ZIndex = 7,
            Parent = parent
        }, { cCorner(8), cStroke(G.Math.rgb(48, 48, 60), 1), label })

        UI.UI_STORAGE[key] = UI.UI_STORAGE[key] or {}
        table.insert(UI.UI_STORAGE[key], { kind = "action", label = label })
        UI.registeredSearchElements[#UI.registeredSearchElements + 1] = { container = btn, key = key }

        btn.MouseButton1Click:Connect(function()
            G.Services.TweenService:Create(btn, G.Math.tw(0.08), {BackgroundColor3 = G.Math.rgb(65, 65, 80)}):Play()
            task.delay(0.12, function()
                G.Services.TweenService:Create(btn, G.Math.tw(0.15), {BackgroundColor3 = G.Math.rgb(28, 28, 36)}):Play()
            end)
            if cb then cb() end
        end)

        return btn
    end

    UI.createNote = function(parent, key, order)
        local text = getText(key)
        local approx = 58
        local lines = 0
        for segment in string.gmatch(text .. "\n", "(.-)\n") do
            lines = lines + math.max(1, math.ceil(#segment / approx))
        end
        local h = math.max(22, 10 + lines * 14)
        local label = create("TextLabel", {
            Name = "Note_" .. key,
            Size = G.Math.ud2(0.98, 0, 0, h),
            BackgroundColor3 = G.Math.rgb(19, 19, 25),
            BackgroundTransparency = 0.25,
            Text = "  " .. text,
            TextColor3 = G.Math.rgb(150, 150, 165),
            Font = Enum.Font.GothamMedium,
            TextSize = 10,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            LayoutOrder = order or 0,
            ZIndex = 7,
            Parent = parent
        }, { cCorner(6) })
        UI.noteLabels[#UI.noteLabels + 1] = { label = label, key = key }
        UI.registeredSearchElements[#UI.registeredSearchElements + 1] = { container = label, key = key }
        return label
    end

    UI.createDash = function(parent, key, order)
        local holder = create("Frame", {
            Name = "Dash_" .. key,
            Size = G.Math.ud2(0.98, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = G.Math.rgb(19, 19, 25),
            BackgroundTransparency = 0.15,
            LayoutOrder = order or 0,
            ZIndex = 7,
            Parent = parent
        }, {
            cCorner(6),
            create("UIPadding", {PaddingTop = G.Math.ud(0, 7), PaddingBottom = G.Math.ud(0, 7), PaddingLeft = G.Math.ud(0, 8), PaddingRight = G.Math.ud(0, 8)})
        })
        local label = create("TextLabel", {
            Name = "Text",
            Size = G.Math.ud2(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Text = getText(key),
            TextColor3 = G.Math.rgb(225, 225, 235),
            Font = Enum.Font.GothamMedium,
            TextSize = 11,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
            ZIndex = 8,
            Parent = holder
        })
        UI.labels[key] = label
        return holder
    end

    UI.setLabel = function(key, text)
        local label = UI.labels[key]
        if label and label.Parent then
            label.Text = tostring(text or "")
        end
    end

    UI.createColorChip = function(parent, key, titleKey, initial, cb)
        local palette = {
            Color3.fromRGB(255, 90, 90),
            Color3.fromRGB(255, 160, 60),
            Color3.fromRGB(255, 220, 80),
            Color3.fromRGB(90, 220, 130),
            Color3.fromRGB(80, 220, 230),
            Color3.fromRGB(90, 170, 255),
            Color3.fromRGB(170, 120, 255),
            Color3.fromRGB(255, 120, 220),
            Color3.fromRGB(240, 240, 245)
        }
        local isInsideRow = parent:IsA("Frame") and parent.Name == "Row"
        local current = initial or palette[1]
        local selectedIdx = 1
        local best = math.huge
        for i, c in ipairs(palette) do
            local dr, dg, db = c.R - current.R, c.G - current.G, c.B - current.B
            local dist = dr * dr + dg * dg + db * db
            if dist < best then best, selectedIdx = dist, i end
        end

        local btn = create("TextButton", {
            Name = "Chip_" .. key,
            Size = isInsideRow and G.Math.ud2(0.48, 0, 1, 0) or G.Math.ud2(0.98, 0, 0, 34),
            BackgroundColor3 = G.Math.rgb(22, 22, 28),
            AutoButtonColor = false,
            Text = "",
            ClipsDescendants = true,
            ZIndex = 7,
            Parent = parent
        }, { cCorner(6), cStroke(G.Math.rgb(42, 42, 52), 1) })

        local swatch = create("Frame", {
            Name = "Swatch",
            Size = G.Math.ud2(0, 14, 0, 14),
            Position = G.Math.ud2(0, 10, 0.5, -7),
            BackgroundColor3 = current,
            ZIndex = 8,
            Parent = btn
        }, { cCorner(4) })

        local label = create("TextLabel", {
            Name = "BtnLabel",
            Size = G.Math.ud2(1, -38, 1, -4),
            Position = G.Math.ud2(0, 30, 0, 2),
            BackgroundTransparency = 1,
            Text = getText(titleKey),
            TextColor3 = G.Math.rgb(215, 215, 230),
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            TextScaled = true,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            ZIndex = 8,
            Parent = btn
        }, { cTextConstraint(8, 11) })

        local function setColor(c, fire)
            current = c
            swatch.BackgroundColor3 = c
            if fire and cb then cb(c) end
        end

        btn.MouseButton1Click:Connect(function()
            selectedIdx = (selectedIdx % #palette) + 1
            setColor(palette[selectedIdx], true)
            showNotification(string.format("%s: RGB(%d, %d, %d)", getText(titleKey),
                math.floor(current.R * 255), math.floor(current.G * 255), math.floor(current.B * 255)), "Info", nil, 2)
        end)

        UI.colorChips[key] = { set = setColor, get = function() return current end }
        UI.UI_STORAGE[key] = UI.UI_STORAGE[key] or {}
        table.insert(UI.UI_STORAGE[key], { kind = "chip", label = label })
        UI.registeredSearchElements[#UI.registeredSearchElements + 1] = { container = btn, key = key }
        return btn
    end

    -- динамический список (игроки / некстботы)
    UI.refreshPickList = function(key)
        local rec = UI.pickRecords[key]
        if not rec or not rec.scroll or not rec.scroll.Parent then return end
        local provider = UI.pickProviders[key]
        local values = provider and provider() or nil
        values = values or {}

        local function itemColor(selected)
            return selected and G.Math.rgb(38, 38, 50) or G.Math.rgb(22, 22, 30)
        end

        for _, child in ipairs(rec.scroll:GetChildren()) do
            if child:IsA("TextButton") then child:Destroy() end
        end
        rec.buttons = {}
        rec.values = values

        for _, value in ipairs(values) do
            local v = tostring(value)
            local item = create("TextButton", {
                Name = "Pick_" .. v,
                Size = G.Math.ud2(1, -4, 0, 30),
                BackgroundColor3 = itemColor(UI.pickValues[key] == v),
                AutoButtonColor = false,
                Text = "",
                ClipsDescendants = true,
                ZIndex = 9,
                Parent = rec.scroll
            }, { cCorner(5), cStroke(G.Math.rgb(40, 40, 52), 1), create("TextLabel", {
                Size = G.Math.ud2(1, -14, 1, -4),
                Position = G.Math.ud2(0, 8, 0, 2),
                BackgroundTransparency = 1,
                Text = v,
                TextColor3 = G.Math.rgb(220, 220, 235),
                Font = Enum.Font.GothamBold,
                TextSize = 10,
                TextScaled = true,
                TextWrapped = true,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center,
                ZIndex = 10
            }, { cTextConstraint(8, 10) }) })

            item.MouseButton1Click:Connect(function()
                UI.pickValues[key] = v
                for value2, btn in pairs(rec.buttons) do
                    btn.BackgroundColor3 = itemColor(value2 == v)
                end
                rec.title.Text = getText(rec.titleKey) .. ": " .. v
                rec.title.TextColor3 = G.Math.rgb(255, 255, 255)
                if rec.setOpen then rec.setOpen(false) end
            end)

            rec.buttons[v] = item
        end

        local found = false
        for _, v in ipairs(values) do
            if tostring(v) == tostring(UI.pickValues[key]) then found = true break end
        end
        if not found then
            UI.pickValues[key] = values[1] and tostring(values[1]) or nil
            if values[1] then
                rec.title.Text = getText(rec.titleKey) .. ": " .. tostring(values[1])
            else
                rec.title.Text = getText(rec.titleKey)
            end
        elseif UI.pickValues[key] then
            rec.title.Text = getText(rec.titleKey) .. ": " .. tostring(UI.pickValues[key])
        end

        local count = #values
        local visibleCount = math.clamp(count, 1, 4)
        rec.scrollHeight = (visibleCount * 34) + 6
        if rec.isOpen and rec.setOpen then rec.setOpen(true, true) end
    end

    UI.createPickList = function(parent, key, titleKey, provider, order)
        local cont = create("Frame", {
            Name = "Pick_" .. key,
            Size = G.Math.ud2(0.98, 0, 0, 42),
            BackgroundColor3 = G.Math.rgb(22, 22, 28),
            ClipsDescendants = true,
            LayoutOrder = order or 0,
            ZIndex = 7,
            Parent = parent
        }, { cCorner(8), cStroke(G.Math.rgb(42, 42, 52), 1) })

        local header = create("TextButton", {
            Name = "Header",
            Size = G.Math.ud2(1, 0, 0, 42),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 8,
            Parent = cont
        })

        local title = create("TextLabel", {
            Name = "Title",
            Size = G.Math.ud2(1, -40, 1, -4),
            Position = G.Math.ud2(0, 12, 0, 2),
            BackgroundTransparency = 1,
            Text = getText(titleKey),
            TextColor3 = G.Math.rgb(230, 230, 240),
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            TextScaled = true,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            ZIndex = 9,
            Parent = header
        }, { cTextConstraint(9, 11) })

        local arrow = create("TextLabel", {
            Name = "Arrow",
            Size = G.Math.ud2(0, 18, 0, 18),
            Position = G.Math.ud2(1, -22, 0.5, -9),
            BackgroundTransparency = 1,
            Text = "▼",
            TextColor3 = G.Math.rgb(150, 150, 165),
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            ZIndex = 9,
            Parent = header
        })

        local scroll = create("ScrollingFrame", {
            Name = "ItemsScroll",
            Size = G.Math.ud2(1, -16, 0, 108),
            Position = G.Math.ud2(0, 8, 0, 46),
            BackgroundTransparency = 1,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = G.Math.rgb(75, 75, 90),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            CanvasSize = G.Math.ud2(0, 0, 0, 0),
            Visible = false,
            ZIndex = 8,
            Parent = cont
        }, {
            create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = G.Math.ud(0, 4) }),
            create("UIPadding", { PaddingTop = G.Math.ud(0, 2), PaddingBottom = G.Math.ud(0, 4) })
        })

        local rec = {
            title = title,
            titleKey = titleKey,
            scroll = scroll,
            isOpen = false,
            scrollHeight = 108
        }
        UI.pickRecords[key] = rec
        UI.pickProviders[key] = provider

        local function setOpen(open, silent)
            rec.isOpen = open
            scroll.Visible = open
            local h = open and (44 + (rec.scrollHeight or 108) + 8) or 42
            if silent then
                cont.Size = G.Math.ud2(0.98, 0, 0, h)
                arrow.Rotation = open and 180 or 0
            else
                G.Services.TweenService:Create(cont, G.Math.tw(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                    Size = G.Math.ud2(0.98, 0, 0, h)
                }):Play()
                G.Services.TweenService:Create(arrow, G.Math.tw(0.2), {
                    Rotation = open and 180 or 0,
                    TextColor3 = open and G.Math.rgb(255, 255, 255) or G.Math.rgb(150, 150, 165)
                }):Play()
            end
        end
        rec.setOpen = setOpen

        header.MouseButton1Click:Connect(function()
            if rec.isOpen then
                setOpen(false)
            else
                UI.refreshPickList(key)
                setOpen(true)
            end
        end)

        UI.refreshPickList(key)

        UI.UI_STORAGE[key] = UI.UI_STORAGE[key] or {}
        table.insert(UI.UI_STORAGE[key], { kind = "pick", label = title, titleKey = titleKey })
        UI.registeredSearchElements[#UI.registeredSearchElements + 1] = { container = cont, key = titleKey }
        return cont
    end

    -- ====================================================================
    --                     МОДАЛЬНОЕ ОКНО ЧЕНДЖЛОГА
    -- ====================================================================
    local changelogData = {
        version = "v2.4.1 HHH",
        changes = {
            Russian = {
                "Исправлены актуальные remote'ы: Events.Interact / Events.SetPlayerMode",
                "Downed определяется через CharacterService/DataRegistry, цель revive — по Tag",
                "Мгновенный revive вплотную; с любой дистанции — короткий ТП к downed и возврат",
                "Glorp Cat больше не считается некстботом: ESP/радар/авто-сбор как коллектабл",
                "Добавлен мгновенный self-respawn (SetPlayerMode) с возвратом на место смерти",
                "Авто-возрождение и кнопки Revive nearest/all",
                "Хаб перенесён на новый монохромный интерфейс HHH",
                "Добавлена прокручиваемая панель вкладок (8 разделов)",
                "ESP полностью переведён на BillboardGui: подписи и трассеры не пропадают",
                "Радар и сигнал тревоги теперь рисуются через ScreenGui",
                "Ускорен авто-побег: отдельный цикл 0.08с и предсказание движения некстбота",
                "Авто-побег больше не телепортирует в кемпинг-зоны и за карту",
                "Добавлены цветовые чипы для ESP и выбор языка RU/EN",
                "Уведомления подстраивают высоту под многострочный текст",
                "Клавиша меню по умолчанию — F1 (Shift поглощается игрой)",
                "Сторож авто-побега не путает ТП авто-сбора с падением в пустоту"
            },
            English = {
                "Fixed current remotes: Events.Interact / Events.SetPlayerMode",
                "Downed is read through CharacterService/DataRegistry, revive target by Tag",
                "Instant revive in range; any distance briefly teleports to the downed player and back",
                "Glorp Cat is no longer a nextbot: ESP/radar/auto-farm treat it as a collectable",
                "Added instant self-respawn (SetPlayerMode) with return to the death spot",
                "Auto-revive and Revive nearest/all buttons",
                "Hub ported to the new monochrome HHH interface",
                "Added a scrollable tab bar (8 sections)",
                "ESP fully moved to BillboardGui: labels and tracers no longer vanish",
                "Radar and alarm overlay now render through ScreenGui",
                "Auto-escape is faster: dedicated 0.08s loop with nextbot motion prediction",
                "Auto-escape no longer teleports into camping zones or out of the map",
                "Added color chips for ESP and RU/EN language switching",
                "Notifications now grow to fit multi-line text",
                "Default menu key is now F1 (Shift is swallowed by the game)",
                "Escape watchdog no longer mistakes auto-farm teleports for void falls"
            }
        }
    }

    local showChangelogModal
    showChangelogModal = function()
        local vpNow = Camera.ViewportSize
        local isSmall = vpNow.X < 700 or isTouchDevice
        local cardW = isSmall and G.Math.clamp(G.Math.floor(vpNow.X * 0.85), 280, 370) or 420
        local cardH = isSmall and G.Math.clamp(G.Math.floor(vpNow.Y * 0.70), 260, 350) or 360

        local overlay = create("TextButton", {
            Name = "ChangelogOverlay",
            Size = G.Math.ud2(1, 0, 1, 0),
            BackgroundColor3 = G.Math.rgb(0, 0, 0),
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 60,
            Parent = UI.ScreenGui
        })

        local card = create("Frame", {
            Name = "ChangelogCard",
            Size = G.Math.ud2(0, cardW * 0.8, 0, cardH * 0.8),
            Position = G.Math.ud2(0.5, 0, 0.5, 0),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = G.Math.rgb(14, 14, 18),
            ZIndex = 61,
            ClipsDescendants = true,
            Parent = overlay
        }, { cCorner(12), cStroke(G.Math.rgb(65, 65, 80), 1.5) })
        makeDraggable(card)

        local topBar = create("Frame", { Size = G.Math.ud2(1, 0, 0, 42), BackgroundTransparency = 1, ZIndex = 62, Parent = card })
        create("TextLabel", {
            Size = G.Math.ud2(0.65, 0, 1, 0),
            Position = G.Math.ud2(0, 14, 0, 0),
            BackgroundTransparency = 1,
            Text = (states.language == "Russian") and "ЧТО НОВОГО" or "WHAT'S NEW",
            TextColor3 = G.Math.rgb(255, 255, 255),
            Font = Enum.Font.GothamBlack,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 63,
            Parent = topBar
        })

        local closeBtn = create("TextButton", {
            Size = G.Math.ud2(0, 26, 0, 26),
            Position = G.Math.ud2(1, -38, 0.5, -13),
            BackgroundColor3 = G.Math.rgb(24, 24, 30),
            Text = "X",
            TextColor3 = G.Math.rgb(200, 200, 215),
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            AutoButtonColor = false,
            ZIndex = 63,
            Parent = topBar
        }, { cCorner(6), cStroke(G.Math.rgb(45, 45, 55), 1) })

        local scroll = create("ScrollingFrame", {
            Size = G.Math.ud2(1, -24, 1, -96),
            Position = G.Math.ud2(0, 12, 0, 44),
            BackgroundColor3 = G.Math.rgb(18, 18, 24),
            ScrollBarThickness = 3,
            CanvasSize = G.Math.ud2(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ZIndex = 62,
            Parent = card
        }, {
            cCorner(8),
            cStroke(G.Math.rgb(40, 40, 50), 1),
            create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = G.Math.ud(0, 6) }),
            create("UIPadding", { PaddingTop = G.Math.ud(0, 8), PaddingBottom = G.Math.ud(0, 8), PaddingLeft = G.Math.ud(0, 8), PaddingRight = G.Math.ud(0, 8) })
        })

        local curList = changelogData.changes[states.language] or changelogData.changes.English
        for _, textLine in ipairs(curList) do
            create("Frame", {
                Size = G.Math.ud2(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = G.Math.rgb(22, 22, 28),
                ZIndex = 63,
                Parent = scroll
            }, {
                cCorner(6),
                create("UIPadding", { PaddingTop = G.Math.ud(0, 6), PaddingBottom = G.Math.ud(0, 6), PaddingLeft = G.Math.ud(0, 8), PaddingRight = G.Math.ud(0, 8) }),
                create("TextLabel", {
                    Size = G.Math.ud2(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Text = "• " .. textLine,
                    TextColor3 = G.Math.rgb(230, 230, 240),
                    Font = Enum.Font.GothamMedium,
                    TextSize = 11,
                    TextWrapped = true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 64
                })
            })
        end

        local okBtn = create("TextButton", {
            Size = G.Math.ud2(1, -24, 0, 32),
            Position = G.Math.ud2(0, 12, 1, -42),
            BackgroundColor3 = G.Math.rgb(32, 32, 42),
            Text = (states.language == "Russian") and "Понятно!" or "Got it!",
            TextColor3 = G.Math.rgb(255, 255, 255),
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            ZIndex = 63,
            Parent = card
        }, { cCorner(6), cStroke(G.Math.rgb(60, 60, 75), 1) })

        local function closeModal()
            local tw = G.Services.TweenService:Create(overlay, G.Math.tw(0.18), {BackgroundTransparency = 1})
            G.Services.TweenService:Create(card, G.Math.tw(0.18), {Size = G.Math.ud2(0, cardW * 0.8, 0, cardH * 0.8)}):Play()
            tw:Play()
            tw.Completed:Connect(function() overlay:Destroy() end)
        end

        closeBtn.MouseButton1Click:Connect(closeModal)
        okBtn.MouseButton1Click:Connect(closeModal)

        G.Services.TweenService:Create(overlay, G.Math.tw(0.25), {BackgroundTransparency = 0.5}):Play()
        G.Services.TweenService:Create(card, G.Math.tw(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = G.Math.ud2(0, cardW, 0, cardH)}):Play()
    end
    UI.showChangelog = showChangelogModal

    -- ====================================================================
    --                     ЯЗЫК И КЛАВИША МЕНЮ
    -- ====================================================================
    UI.applyLanguage = function()
        UI.SearchBox.PlaceholderText = getText("searchPlaceholder")
        UI.ModalCard.Title.Text = getText("modalCloseTitle")
        UI.ModalCard.Desc.Text = getText("modalCloseDesc")
        UI.modalBtnCancel.Text = getText("modalBtnCancel")
        UI.modalBtnConfirm.Text = getText("modalBtnConfirm")

        for _, tab in ipairs(UI.TabBtns) do
            tab.instance.Text = getText(tab.key)
        end

        for k, arr in pairs(UI.UI_STORAGE) do
            local txt = getText(k)
            for _, item in ipairs(arr) do
                if item.label then
                    if item.kind == "pick" then
                        local current = UI.pickValues[k]
                        item.label.Text = txt .. (current and (": " .. tostring(current)) or "")
                    else
                        item.label.Text = txt
                    end
                end
            end
        end

        for _, d in ipairs(UI.divLabels) do
            d.label.Text = "— " .. string.upper(getText(d.key)) .. " —"
        end

        for _, n in ipairs(UI.noteLabels) do
            n.label.Text = "  " .. getText(n.key)
            local approx = 58
            local lines = 0
            local text = getText(n.key)
            for segment in string.gmatch(text .. "\n", "(.-)\n") do
                lines = lines + math.max(1, math.ceil(#segment / approx))
            end
            n.label.Size = G.Math.ud2(0.98, 0, 0, math.max(22, 10 + lines * 14))
        end

        if UI.langBtn and UI.langBtn.BtnLabel then
            UI.langBtn.BtnLabel.Text = getText("langBtn")
        end
        if UI.keybindBtn and UI.keybindBtn.BtnLabel then
            UI.keybindBtn.BtnLabel.Text = getText("menuKeyBtn") .. "[" .. tostring(states.menuKey) .. "]"
        end
        if UI.changelogBtn and UI.changelogBtn.BtnLabel then
            UI.changelogBtn.BtnLabel.Text = getText("btnViewChangelog")
        end

        if UI.SearchBox.Text ~= "" then
            UI.applySearchFilter(UI.SearchBox.Text)
        end
    end

    UI.startKeybindListen = function()
        if UI._listeningKey then return end
        UI._listeningKey = true
        local label = UI.keybindBtn and UI.keybindBtn.BtnLabel
        if label then
            label.Text = getText("pressAnyKey")
            label.TextColor3 = G.Math.rgb(255, 255, 255)
        end

        local bindConn
        bindConn = G.Services.UserInputService.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode and input.KeyCode ~= Enum.KeyCode.Unknown then
                states.menuKey = input.KeyCode.Name
                if label then
                    label.Text = getText("menuKeyBtn") .. "[" .. tostring(states.menuKey) .. "]"
                    label.TextColor3 = G.Math.rgb(240, 240, 250)
                end
                UI._listeningKey = false
                bindConn:Disconnect()
            end
        end)
        UI.Runtime.connections[#UI.Runtime.connections + 1] = bindConn
    end

    UI.destroy = function()
        if UI._destroyed then return end
        UI._destroyed = true
        UI.Runtime.running = false
        for _, c in ipairs(UI.Runtime.connections) do
            if c.Connected then pcall(function() c:Disconnect() end) end
        end
        table.clear(UI.Runtime.connections)
        if UI.ScreenGui then pcall(function() UI.ScreenGui:Destroy() end) end
        if NotificationGui then pcall(function() NotificationGui:Destroy() end) end
    end

    -- ====================================================================
    --                     СТРАНИЦЫ
    -- ====================================================================
    BuildHubPages(UI)
    UI.fitAllRows()

    UI.setActiveTab(UI.TabBtns[1])

    -- ====================================================================
    --                  ФОНОВЫЕ ПОТОКИ И СЛУШАТЕЛИ
    -- ====================================================================
    UI.Runtime.connections[#UI.Runtime.connections + 1] = G.Services.UserInputService.InputBegan:Connect(function(i, gp)
        if gp or not i or not i.KeyCode or i.KeyCode == Enum.KeyCode.Unknown then return end
        if UI._listeningKey then return end
        if i.KeyCode.Name == states.menuKey then
            UI.setMenuOpen(not UI.guiOpen)
        end
    end)

    local frameCount = 0
    local frameTime = 0
    local currentFPS = 60

    UI.Runtime.connections[#UI.Runtime.connections + 1] = G.Services.RunService.RenderStepped:Connect(function(dt)
        if not UI.Runtime.running then return end
        frameCount = frameCount + 1
        frameTime = frameTime + dt
        if frameTime >= 1.0 then
            currentFPS = G.Math.clamp(G.Math.floor(frameCount / frameTime), 1, 999)
            frameCount = 0
            frameTime = 0
        end
    end)

    task.spawn(function()
        while UI.Runtime.running do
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
            if UI.wmFrame and UI.wmFrame:FindFirstChild("StatsTxt") then
                UI.wmFrame.StatsTxt.Text = string.format("EVADE HUB  |  FPS: %d  |  Ping: %dms", currentFPS, math.max(1, ping))
            end
        end
    end)

    HubUI = UI
end
--====================== ALARM SOUND ======================--
local alarmSound = Instance.new("Sound")
alarmSound.Name = "EVH_ALARM"
alarmSound.SoundId = "rbxasset://sounds/electronicpingshort.wav"
alarmSound.Volume = 0.35
alarmSound.Parent = SoundService
S.alarmSound = alarmSound

--====================== UNLOAD ======================--
unloadHub = function()
    if S.unloaded then return end
    S.unloaded = true
    S.alive = false

    if type(S.conns) == "table" then
        for _, c in ipairs(S.conns) do pcall(function() c:Disconnect() end) end
    end
    S.conns = {}

    if type(S.drawings) == "table" then
        for _, d in ipairs(S.drawings) do pcall(function() d:Remove() end) end
    end
    if type(S.highlights) == "table" then
        for _, h in ipairs(S.highlights) do pcall(function() h:Destroy() end) end
    end
    S.drawings = {}
    S.highlights = {}
    S.esp = {}

    if espGui then pcall(function() espGui:Destroy() end) end
    espGui = nil
    S.espGui = nil
    alarmLabel = nil
    radar.ready = false
    radar.bg, radar.stroke, radar.selfDot = nil, nil, nil
    radar.dots = {}

    if alarmSound then pcall(function() alarmSound:Destroy() end) end
    S.alarmSound = nil
    if S.bridge then pcall(function() S.bridge:Destroy() end) end
    S.bridge = nil

    pcall(restoreAll)

    if HubUI then
        pcall(function() HubUI.destroy() end)
        HubUI = nil
    end
    pcall(function()
        if NotificationGui then NotificationGui:Destroy() end
    end)

    S.unload = nil
    pcall(function()
        if getgenv()._HUB_CLEAN_ACTIVE and getgenv()._HUB_CLEAN_ACTIVE.unload == unloadHub then
            getgenv()._HUB_CLEAN_ACTIVE = nil
        end
    end)
end
S.unload = unloadHub

--====================== LOOPS ======================--
local nextTpAt = 0
local nextFarmTp = 0
local nextEscape = 0
local lastCollectAt = 0
local lastEscapeNotify = 0

-- авто-побег: свой быстрый цикл, без длинного кулдауна между ТП
local botTrack = setmetatable({}, { __mode = "k" })
local function botMotion(m, p)
    local now = os.clock()
    local rec = botTrack[m]
    local vel
    if rec then
        local dt = now - rec.t
        if dt > 0.01 and dt < 1.0 then vel = (p - rec.p) / dt end
    end
    botTrack[m] = { p = p, t = now }
    local part = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
    local v = part and part.AssemblyLinearVelocity
    if v and v.Magnitude > (vel and vel.Magnitude or 0) then vel = v end
    return vel or Vector3.zero
end

local function checkAutoEscape()
    if not F.autoEscape or not roundActive() then return end
    if S.reviveBusy then return end
    local root = getRoot()
    if not root then return end
    local now = os.clock()
    local near, d = getNearestNextbot()
    if not near then return end
    local p = partPos(near)
    if not p then return end

    local threat = d <= F.escapeDist
    if not threat then
        local vel = botMotion(near, p)
        local toPlayer = root.Position - p
        local dist = toPlayer.Magnitude
        if vel.Magnitude > 8 and dist > 0.1 then
            local closing = vel:Dot(toPlayer.Unit)
            if closing > 8 then
                local tti = dist / closing
                threat = tti < 1.25 and d < F.escapeDist + 140
            end
        end
    end
    if not threat then return end
    if now < nextEscape then return end

    local spot, score = findEscapeSpot()
    if spot and (spot - root.Position).Magnitude > 8 and escapeTp(spot) then
        nextEscape = now + 0.1
        nextTpAt = now + 0.4
        if now - lastEscapeNotify > 3 then
            lastEscapeNotify = now
            notify("Авто-побег", string.format(
                "ТП от %s (%d m) → %d m от бота (вне кемпинга)",
                near.Name, math.floor(d), math.floor(score or 0)), 2)
        end
    else
        nextEscape = now + 0.2
    end
end

-- движение (спидхак-импульс) + fly + fov + гравитация
connect(RunService.RenderStepped, function()
    local h = getHum()
    if h and F.jumpOn then
        if not h.UseJumpPower then h.UseJumpPower = true end
        if h.JumpPower ~= F.jump then h.JumpPower = F.jump end
    end
    if F.boostOn then
        local root = getRoot()
        if root then
            local v = root.AssemblyLinearVelocity
            local flat = Vector3.new(v.X, 0, v.Z)
            if flat.Magnitude > 2 and flat.Magnitude < F.boost then
                root.AssemblyLinearVelocity = Vector3.new(flat.Unit.X * F.boost, v.Y, flat.Unit.Z * F.boost)
            end
        end
    end
    if F.antiFling then
        local root = getRoot()
        if root then
            root.AssemblyAngularVelocity = Vector3.zero
            local v = root.AssemblyLinearVelocity
            if v.Magnitude > 300 then
                root.AssemblyLinearVelocity = v.Unit * 300
            end
        end
    end
    if F.fly then updateFly() end
    if F.fovOn then
        local cam = Workspace.CurrentCamera
        if cam and cam.FieldOfView ~= F.fov then cam.FieldOfView = F.fov end
    end
    if F.gravityOn and Workspace.Gravity ~= F.gravity then
        Workspace.Gravity = F.gravity
    end
end)

-- ESP + радар + сигнал
connect(RunService.RenderStepped, function()
    updateEspTracers()
    updateRadar()
    updateAlarmOverlay()
end)
loop(updateEsp, 0.1)

-- выживание + побег
loop(function()
    if not S.orig or not S.orig.hum then captureOrig() end
    local h = getHum()
    if h then
        if F.alarm then
            local near, d = getNearestNextbot()
            if near and d < F.alarmDist then
                local now = os.clock()
                if now - S.lastBeep > 1.5 then
                    S.lastBeep = now
                    pcall(function() alarmSound:Play() end)
                end
            end
        end
        if F.charScaleOn then applyCharScale(F.charScale) end
        if F.hideAcc then setHideAcc(true) end
    end
    if F.playerLight then
        setPlayerLight(true)
    elseif plLight then
        setPlayerLight(false)
    end
    if F.hideUI then setHideUI(true) end
end, 0.25)

-- авто-побег отдельным быстрым циклом: реакция ~0.08с вместо 0.25с + кулдауна 2.5с
loop(checkAutoEscape, 0.08)

-- авто-сбор
loop(function()
    if not F.autoFarm then
        S.farmStatus = "выкл"
        return
    end
    if not roundActive() then
        S.farmStatus = "ожидание раунда"
        return
    end
    if S.reviveBusy then
        S.farmStatus = "пауза: revive"
        return
    end
    local root = getRoot()
    local h = getHum()
    if not root or not h or h.Health <= 0 then
        S.farmStatus = "нет персонажа"
        return
    end
    local now = os.clock()
    if now < nextTpAt then return end
    if now - lastCollectAt < 0.4 then return end

    local near, nd = getNearestNextbot()
    if F.autoEscape and near and nd < F.escapeDist then
        S.farmStatus = "пауза: некстбот"
        return
    end

    local targets = getCollectTargets()
    if #targets == 0 then
        S.farmStatus = getCollectContext() and "целей нет" or "нет доступа к CollectablesService"
        return
    end

    local best, bestD
    for _, t in ipairs(targets) do
        if t.client or t.glorp then
            local key = t.id or t.model
            if now >= (S.collectBlock[key] or 0) then
                local d = (t.pos - root.Position).Magnitude
                if d <= F.farmDist and (not bestD or d < bestD) then
                    best, bestD = t, d
                end
            end
        end
    end
    if not best then
        S.farmStatus = "целей рядом нет"
        return
    end

    if bestD <= F.farmRadius then
        local n = tryCollectTargets(F.farmRadius)
        lastCollectAt = now
        S.farmStatus = n > 0 and ("сбор: " .. n) or "ожидание"
    elseif now >= nextFarmTp then
        tpTo(best.pos, true)
        nextFarmTp = now + 0.8
        nextTpAt = now + 0.35
        S.farmStatus = "ТП к " .. tostring(best.model.Name)
    end
end, 0.3)

-- авто-ревайв downed-игроков
loop(function()
    if not F.autoRevive then return end
    if not roundActive() then return end
    if selfDowned() or S.reviveBusy then return end
    local list = getDownedPlayers()
    local now = os.clock()
    local pending = S.revivePending
    if not pending then pending = {}; S.revivePending = pending end
    local alive = {}
    for _, d in ipairs(list) do alive[d.tag] = true end
    for tag, started in pairs(pending) do
        if not alive[tag] or now - started > 3 then pending[tag] = nil end
    end
    if #list == 0 then return end
    local root = getRoot()
    for _, d in ipairs(list) do
        local dist = root and (d.pos - root.Position).Magnitude or math.huge
        if (F.reviveAnyDist or dist <= REVIVE_RANGE) and not pending[d.tag] then
            pending[d.tag] = now
            reviveOne(d, true)
        end
    end
end, 0.25)

-- авто-ревайв v1: перенос downed в SafeZone и ревайв там
loop(function()
    if not F.autoReviveV1 then return end
    if not roundActive() then return end
    if selfDowned() or S.reviveBusy then return end
    local list = getDownedPlayers()
    if #list == 0 then return end
    local root = getRoot()
    if not root then return end
    local now = os.clock()
    local block = S.reviveV1Block
    if not block then block = {}; S.reviveV1Block = block end
    local best, bestD
    for _, d in ipairs(list) do
        if not (block[d.tag] and now < block[d.tag]) then
            local dist = (d.pos - root.Position).Magnitude
            if not best or dist < bestD then best, bestD = d, dist end
        end
    end
    if not best then return end
    block[best.tag] = now + 20
    task.spawn(function()
        local ok = reviveV1(best)
        if ok then
            S.reviveV1Block[best.tag] = nil
            notify("Авто-возрождение v1", string.format("%s возрождён в SafeZone (%d m)", best.name, math.floor(bestD or 0)), 2)
        end
    end)
end, 1.0)

-- авто-ревайв без предметов: старт сразу, финиш после 1.5с с коротким блинком
loop(function()
    if not F.autoReviveNative then return end
    if not roundActive() then return end
    if selfDowned() or S.reviveBusy then return end
    local active = S.nativeActive
    if not active then active = {}; S.nativeActive = active end
    local block = S.nativeBlock
    if not block then block = {}; S.nativeBlock = block end
    local now = os.clock()
    local count = 0
    for _ in pairs(active) do count += 1 end
    if count >= 1 then return end
    for _, d in ipairs(getDownedPlayers()) do
        if not active[d.tag] and not (block[d.tag] and now < block[d.tag]) and not nativeContested(d) then
            active[d.tag] = true
            task.spawn(function()
                local ok, why = nativeRevive(d)
                active[d.tag] = nil
                if ok then
                    notify("Авто-возрождение", d.name .. " возрождён (нативно)", 2)
                elseif why == "carried" then
                    reviveLog("native skip " .. tostring(d.tag) .. " why=" .. tostring(why))
                    block[d.tag] = os.clock() + 10
                elseif why == "blocked" then
                    reviveLog("native skip " .. tostring(d.tag) .. " why=" .. tostring(why))
                    block[d.tag] = os.clock() + 5
                elseif why ~= "already" then
                    reviveLog("native retry " .. tostring(d.tag) .. " why=" .. tostring(why))
                    block[d.tag] = os.clock() + 4
                end
            end)
            break
        end
    end
end, 0.3)

-- дашборд
loop(function()
    local status = tonumber(stateGet("RoundStatus")) or 0
    local mapName = tostring(stateGet("Map") or (getMap() and getMap():GetAttribute("MapName")) or "?")
    local gamemode = tostring(stateGet("Gamemode") or "?")
    local loading = stateGet("MapLoading")
    local rounds = stateGet("RoundsCompleted")

    local phase
    if stateGet("RoundEnding") == true then
        phase = "Конец раунда"
    elseif stateGet("Voting") == true then
        phase = "Голосование за карту"
    elseif status == 2 then
        phase = "Раунд идёт"
    elseif status == 1 then
        phase = "Перерыв"
    else
        phase = "Загрузка / меню"
    end
    if stateGet("SpecialRound") == true then
        phase = phase .. " (особый)"
    end

    local h = getHum()
    local inGame = h ~= nil and h.Health > 0
    if status == 2 and not inGame then
        phase = phase .. " (наблюдение)"
    end

    local t = tonumber(stateGet("Time"))
    local timerText = "—"
    if t and t >= 0 then
        timerText = fmtTime(t)
    else
        local pg = LP:FindFirstChild("PlayerGui")
        local label
        if pg then
            if status == 1 then
                label = pg.Menu and pg.Menu.IntermissionTimer and pg.Menu.IntermissionTimer.RoundTimer and pg.Menu.IntermissionTimer.RoundTimer.Timer
            else
                label = pg.Menu and pg.Menu.Views and pg.Menu.Views.Spectate and pg.Menu.Views.Spectate.Top
                    and pg.Menu.Views.Spectate.Top.RoundTimer and pg.Menu.Views.Spectate.Top.RoundTimer.Timer
            end
            if label and label:IsA("TextLabel") and label.Text ~= "" and label.Text ~= "0:00" then
                timerText = label.Text
            elseif stateGet("Voting") == true and pg.Shared and pg.Shared.Popups and pg.Shared.Popups.Vote then
                local vote = pg.Shared.Popups.Vote.Countdown and pg.Shared.Popups.Vote.Countdown.Remaining
                if vote and vote:IsA("TextLabel") and vote.Text ~= "" then timerText = vote.Text end
            end
        end
    end

    local alive, nextbots, glorps = 0, 0, 0
    local folder = Workspace:FindFirstChild("Players")
    if folder then
        for _, m in ipairs(folder:GetChildren()) do
            local mh = m:FindFirstChildOfClass("Humanoid")
            if isGlorpCat(m) then
                glorps += 1
            elseif mh and mh.Health > 0 then
                if m:GetAttribute("AI") == true then
                    nextbots += 1
                else
                    alive += 1
                end
            end
        end
    end

    local nearest, nd = getNearestNextbot()
    local info = string.format(
        "Карта: %s\nФаза: %s\nТаймер: %s\nРежим: %s",
        mapName, phase, timerText, gamemode
    )
    if loading and tostring(loading) ~= mapName then
        info = info .. "\nСледующая карта: " .. tostring(loading)
    end
    if rounds then
        info = info .. "   Раундов: " .. tostring(rounds)
    end
    setLabel("dashInfo", info)

    local hpLine
    if h then
        hpLine = string.format("HP: %d / %d   Speed: %.0f", math.floor(h.Health), math.floor(h.MaxHealth), h.WalkSpeed)
    else
        hpLine = "HP: —   (спектатор)"
    end
    setLabel("dashStats", string.format(
        "%s\nЖивых: %d   Некстботов: %d   Glorp: %d\nБлижайший: %s\nКоллектаблов: %d",
        hpLine, alive, nextbots, glorps,
        nearest and string.format("%s — %d m", nearest.Name, math.floor(nd)) or "нет",
        countReadyCollectables()
    ))

    local city = Workspace:GetAttribute("ServerCity") or "?"
    local region = Workspace:GetAttribute("ServerRegion") or "?"
    local job = Workspace:GetAttribute("ServerJobId") or game.JobId
    setLabel("dashServer", string.format(
        "Город: %s\nРегион: %s\nJob: %s...", tostring(city), tostring(region), tostring(job):sub(1, 18)
    ))

    local nbLines = {}
    local origin = getRoot()
    local cam = Workspace.CurrentCamera
    local op = origin and origin.Position or (cam and cam.CFrame.Position)
    for _, nb in ipairs(getNextbots()) do
        local p = partPos(nb)
        local d = (op and p) and math.floor((p - op).Magnitude) or 0
        local nbh = nb:FindFirstChildOfClass("Humanoid")
        table.insert(nbLines, string.format("%s — %d HP — %dm", nb.Name, nbh and math.floor(math.max(nbh.Health, 0)) or -1, d))
    end
    table.sort(nbLines)
    setLabel("dashRound", string.format(
        "Некстботы (%d):\n%s\n\nGlorp Cat (коллектабл): %d\nБезопасных зон: %d",
        #nbLines,
        #nbLines > 0 and table.concat(nbLines, "\n") or "нет",
        glorps,
        #getSafeZones()
    ))

    setLabel("farmStatus", "Авто-сбор: " .. tostring(S.farmStatus))
end, 1)

-- списки игроков и некстботов
loop(function()
    local folder = Workspace:FindFirstChild("Players")
    local root = getRoot()
    local cam = Workspace.CurrentCamera
    local origin = root and root.Position or (cam and cam.CFrame.Position)

    local lines = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            local m = folder and folder:FindFirstChild(p.Name)
            local mh = m and m:FindFirstChildOfClass("Humanoid")
            local pos = m and partPos(m)
            local d = (origin and pos) and math.floor((pos - origin).Magnitude) or nil
            local team = m and (m:GetAttribute("PlayerTeam") or m:GetAttribute("Team"))
            local line = (p.DisplayName ~= p.Name) and (p.DisplayName .. " (@" .. p.Name .. ")") or p.Name
            if team then line = line .. " [" .. tostring(team) .. "]" end
            line = line .. " — " .. (mh and (math.floor(math.max(mh.Health, 0)) .. " HP") or "нет модели")
            if d then line = line .. " — " .. d .. "m" end
            table.insert(lines, line)
        end
    end
    table.sort(lines)
    setLabel("playerList", #lines > 0 and table.concat(lines, "\n") or "Других игроков нет.")

    local nbLines = {}
    local nbNames = {}
    local counts = {}
    for _, nb in ipairs(getNextbots()) do
        local p = partPos(nb)
        local d = (origin and p) and math.floor((p - origin).Magnitude) or 0
        local nbh = nb:FindFirstChildOfClass("Humanoid")
        counts[nb.Name] = (counts[nb.Name] or 0) + 1
        table.insert(nbNames, nb.Name .. " #" .. counts[nb.Name])
        table.insert(nbLines, string.format("%s — %s HP — %dm", nb.Name,
            nbh and math.floor(math.max(nbh.Health, 0)) or "?", d))
    end
    table.sort(nbLines)
    table.sort(nbNames)
    setLabel("nextbotList", #nbLines > 0 and table.concat(nbLines, "\n") or "Некстботов нет.")

    local sig = table.concat(nbNames, "|")
    if sig ~= S.nbListSig then
        S.nbListSig = sig
        local map = {}
        local c2 = {}
        for _, nb in ipairs(getNextbots()) do
            c2[nb.Name] = (c2[nb.Name] or 0) + 1
            map[nb.Name .. " #" .. c2[nb.Name]] = nb
        end
        S.nextbotMap = map
        if HubUI and HubUI.refreshPickList then
            pcall(function() HubUI.refreshPickList("nextbotPick") end)
        end
    end

    if S.collectTries and next(S.collectTries) ~= nil then
        local now = os.clock()
        for k in pairs(S.collectTries) do
            local block = S.collectBlock[k]
            if block == nil or block < now - 60 then
                S.collectTries[k] = nil
                S.collectBlock[k] = nil
            end
        end
    end
end, 2)

-- свет / эффекты переприменяем после смены карты
loop(function()
    if F.fullbright then setFullbright(true) end
    if F.nofx then setNoFX(true) end
end, 3)

-- иммортал / инф-прыжок
connect(UIS.JumpRequest, function()
    if not F.infJump then return end
    local h = getHum()
    if h then
        h:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

-- anti-afk
connect(LP.Idled, function()
    if not F.antiAfk then return end
    pcall(function()
        VU:CaptureController()
        VU:ClickButton2(Vector2.zero)
    end)
end)

-- респавн персонажа
connect(LP.CharacterAdded, function(char)
    task.wait(0.25)
    S.noclipOrig = {}
    if S.orig then S.orig.hum = nil end
    captureOrig()
    local h = getHum()
    if h then
        if F.speedOn then h.WalkSpeed = F.speed end
        if F.jumpOn then
            h.UseJumpPower = true
            h.JumpPower = F.jump
        end
    end
    if F.fly then startFly() end
    if F.charScaleOn then applyCharScale(F.charScale) end
    if F.hideAcc then setHideAcc(true) end
    hookDownedCharacter(char or getChar())
    restoreRespawnPosition(char or getChar())
end)

--====================== BRIDGE ======================--
do
    local old = CoreGui:FindFirstChild("EVADE_HUB_API")
    if old then old:Destroy() end
    local bridge = Instance.new("BindableFunction")
    bridge.Name = "EVADE_HUB_API"
    bridge.Parent = CoreGui
    S.bridge = bridge

    bridge.OnInvoke = function(cmd, a, b)
        if cmd == "get" then
            return F[a]
        elseif cmd == "set" then
            F[a] = b
            if (a == "autoRevive" or a == "autoReviveV1" or a == "autoReviveNative") and b == true then
                for _, other in ipairs({ "autoRevive", "autoReviveV1", "autoReviveNative" }) do
                    if other ~= a then
                        F[other] = false
                        local otherSetter = HubUI and HubUI.toggleRegistry and HubUI.toggleRegistry[other]
                        if otherSetter then pcall(otherSetter, false, false) end
                    end
                end
            end
            if a == "reviveAnyDist" then
                local ok = setReviveAnyDist(b == true)
                if not ok then F[a] = false end
            elseif a == "instantRespawn" and b == true then
                local ch = getChar()
                if ch and ch:GetAttribute("Downed") == true then requestSelfRespawn(ch) end
            end
            local setter = HubUI and HubUI.toggleRegistry and HubUI.toggleRegistry[a]
            if setter then pcall(setter, b, false) end
            return true
        elseif cmd == "toggle" then
            local setter = HubUI and HubUI.toggleRegistry and HubUI.toggleRegistry[a]
            if setter then
                pcall(setter, b ~= false, true)
                return true
            end
            return false
        elseif cmd == "char" then
            return getChar()
        elseif cmd == "root" then
            return getRoot()
        elseif cmd == "tp" then
            return tpTo(a)
        elseif cmd == "pos" then
            local root = getRoot()
            return root and root.Position or nil
        elseif cmd == "map" then
            return stateGet("Map") or (getMap() and getMap():GetAttribute("MapName"))
        elseif cmd == "state" then
            return {
                status = stateGet("RoundStatus"),
                time = stateGet("Time"),
                map = stateGet("Map"),
                gamemode = stateGet("Gamemode"),
                voting = stateGet("Voting"),
                ending = stateGet("RoundEnding"),
            }
        elseif cmd == "nearest" then
            local n, d = getNearestNextbot()
            return n and { name = n.Name, dist = d, instance = n } or nil
        elseif cmd == "nextbots" then
            local out = {}
            for _, n in ipairs(getNextbots()) do
                local p = partPos(n)
                local root = getRoot()
                table.insert(out, {
                    name = n.Name,
                    pos = p,
                    dist = (p and root) and (p - root.Position).Magnitude or nil,
                })
            end
            return out
        elseif cmd == "collectables" then
            local out = {}
            for _, t in ipairs(getCollectTargets()) do
                table.insert(out, { id = t.id, name = t.model.Name, pos = t.pos, ready = t.client ~= nil })
            end
            return out
        elseif cmd == "collect" then
            return tryCollectTargets(tonumber(a) or 50)
        elseif cmd == "revive" then
            local target, d, why = reviveNearest(F.reviveAnyDist)
            if target then
                return { ok = true, name = target.name, dist = d }
            end
            return { ok = false, dist = d, why = why }
        elseif cmd == "revivev1" then
            local target, d = reviveV1Nearest()
            if not target then return { ok = false, why = "none" } end
            local ok, info = reviveV1(target)
            return { ok = ok == true, name = target.name, dist = d, info = info }
        elseif cmd == "revivenative" then
            local target, d, why, ok = nativeReviveNearest(type(a) == "string" and a or nil, tonumber(b))
            if not target then return { ok = false, why = why or "none" } end
            return { ok = ok == true, name = target.name, dist = d, why = why }
        elseif cmd == "revivenativetag" then
            local tag = a
            local target
            for _, d in ipairs(getDownedPlayers()) do
                if tostring(d.tag) == tostring(tag) then target = d; break end
            end
            if not target then return { ok = false, why = "no target", tag = tag } end
            local root = getRoot()
            local dist = root and (target.pos - root.Position).Magnitude or nil
            if S.nativeActive and S.nativeActive[target.tag] then
                return { ok = false, name = target.name, dist = dist, why = "active" }
            end
            local ok, why = nativeRevive(target, type(b) == "string" and b or nil)
            return { ok = ok == true, name = target.name, dist = dist, why = why }
        elseif cmd == "nativestate" then
            local n = 0
            if S.nativeActive then for _ in pairs(S.nativeActive) do n += 1 end end
            return { active = n, blink = S.nativeBlink == true, busy = S.reviveBusy == true, hold = NATIVE_HOLD }
        elseif cmd == "reviveremote" or cmd == "reviveremotefar" then
            local mode = type(a) == "string" and a or "remote"
            local target, d, why = reviveRemoteNearest(mode, tonumber(b), cmd == "reviveremotefar")
            if target then
                return { ok = true, name = target.name, dist = d, mode = mode }
            end
            return { ok = false, dist = d, why = why, mode = mode }
        elseif cmd == "reviveremotetag" then
            local tag = a
            local opts = type(b) == "table" and b or {}
            local target
            for _, d in ipairs(getDownedPlayers()) do
                if tostring(d.tag) == tostring(tag) then target = d; break end
            end
            if not target then return { ok = false, why = "no target", tag = tag } end
            local root = getRoot()
            local dist = root and (target.pos - root.Position).Magnitude or nil
            local mode = opts.mode or "remote"
            local revived, d2, why = reviveRemote(target, mode, opts.hold)
            return { ok = revived == true, name = target.name, dist = d2 or dist, why = why, mode = mode }
        elseif cmd == "carrystate" then
            return { carrying = localCarrying(), downed = #getDownedPlayers() }
        elseif cmd == "revivelog" then
            return S.reviveLog or {}
        elseif cmd == "reviveall" then
            return reviveAllDowned(F.reviveAnyDist)
        elseif cmd == "respawn" then
            local ch = getChar()
            return ch and requestSelfRespawn(ch) or false
        elseif cmd == "downed" then
            local out = {}
            for _, d in ipairs(getDownedPlayers()) do
                out[#out + 1] = { name = d.name, pos = d.pos, tag = d.tag }
            end
            return out
        elseif cmd == "glorps" then
            local out = {}
            local root = getRoot()
            for _, g in ipairs(getGlorpCats()) do
                local p = partPos(g)
                out[#out + 1] = {
                    name = g.Name,
                    pos = p,
                    dist = (p and root) and (p - root.Position).Magnitude or nil,
                }
            end
            return out
        elseif cmd == "escapespot" then
            local spot, score = findEscapeSpot()
            if not spot then return nil end
            return { pos = spot, dist = score, camping = isCampingPos(spot) }
        elseif cmd == "escape" then
            local spot, score = findEscapeSpot()
            if not spot then return nil end
            return { ok = escapeTp(spot), pos = spot, dist = score }
        elseif cmd == "safezones" then
            local out = {}
            for _, s in ipairs(getSafeZoneSpots()) do
                table.insert(out, { pos = s.pos, camping = isCampingPos(s.pos) })
            end
            return out
        elseif cmd == "camfreezetest" then
            local cam = Workspace.CurrentCamera
            if not cam then return { ok = false, why = "no camera" } end
            local before = { type = tostring(cam.CameraType), mouse = tostring(UIS.MouseBehavior) }
            nativeCamFreeze()
            local during = { type = tostring(cam.CameraType), bound = S.nativeCam ~= nil }
            task.delay(tonumber(a) or 0.5, function()
                nativeCamRelease()
                print("[EVADE] camfreezetest release",
                    tostring(Workspace.CurrentCamera and Workspace.CurrentCamera.CameraType),
                    tostring(UIS.MouseBehavior))
            end)
            return { ok = true, before = before, during = during }
        elseif cmd == "unload" then
            if S.unload then S.unload() end
            return true
        end
        return nil
    end
end

--====================== START ======================--
BuildHubUI()

pcall(function()
    getgenv()._HUB_CLEAN_ACTIVE = {
        unload = function()
            if S.unload then S.unload() end
        end
    }
end)

notify("EVADE HUB", string.format("Загружен (HHH UI). Клавиша меню: %s.", tostring(states.menuKey)), 5)
print("[EVADE] hub v2.6.1 HHH loaded, gen " .. tostring(GEN))
end
RunEvadeHub()