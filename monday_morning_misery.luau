-- =============================================================
-- [SECURITY] DISPATCH AUTH VERIFICATION & ANTI-LEAK
-- =============================================================
local DEV_MODE = false

local function VerifyAuth()
    if DEV_MODE then return true end
    
    local dispatch = getgenv()._HUBHUBHUB_AUTH_DISPATCH or getgenv()._DOORS_AUTH_DISPATCH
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
        local seedStr = tostring(payload.Key) .. "::" .. tostring(payload.UserId) .. "::" .. tostring(window) .. "::FNF_SECURE_AUTH"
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


if not game:IsLoaded() then
    pcall(function() game.Loaded:Wait() end)
end

-- ====================================================================
-- [1] KEY & PROFILE CONFIGURATION (TOP-LEVEL)
-- ====================================================================
local KEY_CONFIG = {
    SOURCES = {
        { Type = "Raw", Url = "https://gist.githubusercontent.com/NTheDrone-come/a5bf7406604d4346dc1e2d1800bd80e9/raw/key" }
    },
    COPY_LINK = "https://t.me/hubhubhubhubhubhubhub_bot",
    FOLDER = "HubHubHub_Configs",
    FILE = "KeyAuth_Session_Tg.json",
    HOURS = 6
}

-- ====================================================================
-- [2] SERVICES & RUNTIME & PLATFORM DETECTION
-- ====================================================================
local Services = {
    Players = game:GetService("Players"),
    ReplicatedStorage = game:GetService("ReplicatedStorage"),
    RunService = game:GetService("RunService"),
    UserInputService = game:GetService("UserInputService"),
    TweenService = game:GetService("TweenService"),
    HttpService = game:GetService("HttpService"),
    Workspace = game:GetService("Workspace"),
    Stats = game:GetService("Stats"),
    CoreGui = game:GetService("CoreGui"),
    ContextActionService = game:GetService("ContextActionService"),
    SoundService = game:GetService("SoundService")
}

local player = Services.Players.LocalPlayer or Services.Players.PlayerAdded:Wait()

local isMobile = (Services.UserInputService.TouchEnabled and not Services.UserInputService.KeyboardEnabled)
    or Services.UserInputService:GetPlatform() == Enum.Platform.Android
    or Services.UserInputService:GetPlatform() == Enum.Platform.IOS

local VirtualInputManager
if not isMobile then
    pcall(function()
        VirtualInputManager = game:GetService("VirtualInputManager")
    end)
end

local ud2, ud, tw = UDim2.new, UDim.new, TweenInfo.new
local rgb = Color3.fromRGB

local function cleanStr(str)
    if not str then return "" end
    return tostring(str):gsub("[%s\r\n\t]", "")
end

local function sanitizeFilename(str)
    if not str then return "Unknown" end
    return tostring(str):gsub('[%\\%/%:%*%?%"%<%>%|]', "_")
end

-- ====================================================================
-- [3] MONOCHROME THEME
-- ====================================================================
local MonoTheme = {
    Background = rgb(12, 12, 12),
    Header = rgb(18, 18, 18),
    Sidebar = rgb(15, 15, 15),
    CardBg = rgb(20, 20, 20),
    CardBorder = rgb(45, 45, 45),
    CardBorderLight = rgb(70, 70, 70),
    Active = rgb(255, 255, 255),
    ActiveDark = rgb(0, 0, 0),
    Text = rgb(250, 250, 250),
    TextDark = rgb(140, 140, 140),
    TextMuted = rgb(90, 90, 90),
    SliderBar = rgb(32, 32, 32),
    SwitchOff = rgb(28, 28, 28),
    SwitchOn = rgb(255, 255, 255),
    KnobOff = rgb(120, 120, 120),
    KnobOn = rgb(0, 0, 0),
    Positive = rgb(80, 220, 100),
    Negative = rgb(235, 75, 75)
}

-- ====================================================================
-- [4] PROTOCOL CONSTANTS
-- ====================================================================
local RoundEvents = {
    Spectating = 0,
    Start = 1,
    Loaded = 2,
    Exit = 3,
    Left = 4,
    Disappeared = 5,
    FailedToLoad = 6,
    KeyPressed = 7,
    KeyReleased = 8,
    StatsUpdate = 9,
    FinishedSong = 10,
    Emoted = 11,
    Died = 12,
    BeginComplexMatch = -2
}

-- ====================================================================
-- [5] CONFIGURATION & STATE
-- ====================================================================
local Config = {
    Autoplayer = {
        Enabled = true,
        AccuracyMode = "Sick Only",
        SickLead = 46,
        HitOffsetMs = 0,
        TapHoldMs = 45,
        AutoHoldLongNotes = true,
        LagCompensation = true
    },
    Mechanics = {
        Enabled = true,
        AntiHellNotes = true,
        AutoDodge = true,
        AutoPendulum = true,
        AutoUnown = true,
        AutoFrostbite = true
    },
    Spoofer = {
        Enabled = false,
        AutoMaxScore = false,
        GodMode = true,
        AlwaysSick = true,
        AutoBroadcast = true,
        BroadcastInterval = 1.0,
        SpoofScore = true,
        SpoofAccuracy = true,
        SpoofCombo = true,
        SpoofMisses = true,
        SpoofJudgements = true,
        Score = 150000,
        Accuracy = 100.0,
        Misses = 0,
        Combo = 150,
        BestCombo = 150,
        Sicks = 150,
        Goods = 0,
        Bads = 0,
        Oks = 0
    },
    Lobby = {
        AutoCreate = false,
        AutoStartOnJoin = true,
        SkipResults = true,
        PlayerSide = 1,
        WinCondition = 1,
        AccessType = 1,
        AccuracyMode = 2,
        ModCharts = false,
        LastCreateAttempt = 0,
        FinishedStatusTime = 0
    },
    Records = {
        ComparisonTarget = "BestScore",
        SelectedMap = nil,
        FilterText = "",
        ViewMode = "List"
    }
}

local State = {
    CurrentMatch = nil,
    RealRoundEvent = nil,
    PlayerRole = "Owner",
    PlayerSide = "Left",
    ActiveArrowGui = nil,
    MaxArrows = 4,
    SongsDatabase = nil,
    CurrentSongMaxScore = nil,
    CurrentSongTotalArrows = nil,
    CurrentSongCategory = nil,
    CurrentSongName = nil,
    CurrentSongDifficulty = nil,
    LastProcessedMatch = nil,
    LastProcessedSide = nil,
    LastProcessedSongInfo = nil,
    TrackedNoteIds = {},
    NotePrevScales = {},
    Connections = {},
    MemoryStatsTable = nil,
    OriginalStatsBackup = nil,
    AutoplayerCore = nil,
    LastCleanTime = 0,
    LastPendulumTap = 0,
    LastDodgeTime = 0,
    HasDodgedThisSaw = false,
    LastWarmupTime = 0,
    HandledUnown = {},
    CachedSawLeft = nil,
    LastSawScan = 0,
    CachedThermo = nil,
    LastRecordedMatch = nil,
    LastRecordTime = 0,
    RecordsTabRefresh = nil
}

local SafeDummies = {
    RemoteEvent = Instance.new("RemoteEvent")
}

-- ====================================================================
-- СЛОВАРЬ И РАСПОЗНАВАНИЕ БУКВ UNOWN
-- ====================================================================
local UnownSizeMap = {
    ["171_193"] = "A",
    ["141_202"] = "B",
    ["183_208"] = "C_OR_S",
    ["173_195"] = "D",
    ["161_183"] = "E",
    ["108_230"] = "!",
    ["158_198"] = "F",
    ["150_194"] = "G",
    ["193_202"] = "H",
    ["108_199"] = "I",
    ["128_197"] = "J",
    ["161_197"] = "K",
    ["114_186"] = "L",
    ["189_158"] = "M",
    ["200_188"] = "N",
    ["204_192"] = "O",
    ["116_196"] = "P",
    ["171_158"] = "Q",
    ["119_237"] = "?",
    ["125_192"] = "R",
    ["113_167"] = "T",
    ["200_157"] = "U",
    ["164_186"] = "V",
    ["172_167"] = "W",
    ["139_138"] = "X",
    ["122_212"] = "Y",
    ["117_197"] = "Z",
    ["1_1"] = " "
}

local UnownDictionary = {
    "IM DEAD", "EERIE NOISE", "LEAVE HURRY", "HE DIED", "DYING",
    "PERISH SONG", "GOLD", "SILVER", "DONT BELONG", "ABANDONED",
    "BOO!", "UNOWN", "NOT WANTED", "TIRESOME", "USELESS",
    "GRUESOME", "NIGHTMARE", "GET OUT", "HOPELESS", "RUN",
    "NOT WELCOME", "CAN YOU SEE", "WHERE", "HELP", "RELIVE",
    "XXXXX", "GOODBYE", "CELEBI DIED", "IT FAILED", "AGONY",
    "I SEE YOU", "CYNDAQUIL", "TYPHLOSION", "FORGOTTEN",
    "FRUSTRATION", "POSSESSION", "MELANCHOLY", "TOMBSTONE",
    "MONDAY", "NO MORE"
}

local function ResolveUnownLetter(img)
    if not img or not img:IsA("ImageLabel") then return "?" end
    local szKey = string.format("%d_%d", math.floor(img.ImageRectSize.X + 0.5), math.floor(img.ImageRectSize.Y + 0.5))
    local res = UnownSizeMap[szKey]
    if res == "C_OR_S" then
        if img.Image and tostring(img.Image):find("All_5") then
            return "S"
        end
        return "C"
    end
    if not res then
        if math.abs(img.ImageRectSize.X - 1) < 2 and math.abs(img.ImageRectSize.Y - 1) < 2 then
            return " "
        end
    end
    return res or "?"
end

local function FindBestUnownMatch(rawWord)
    if not rawWord or rawWord == "" then return nil end
    for _, w in ipairs(UnownDictionary) do
        if w == rawWord then return w end
    end
    local bestWord = nil
    local maxMatches = -1
    for _, w in ipairs(UnownDictionary) do
        if #w == #rawWord then
            local matches = 0
            for i = 1, #w do
                local rc = rawWord:sub(i, i)
                if rc ~= "?" and rc == w:sub(i, i) then
                    matches = matches + 1
                end
            end
            if matches > maxMatches then
                maxMatches = matches
                bestWord = w
            end
        end
    end
    return bestWord or rawWord
end

-- ====================================================================
-- [6] MULTI-KEY LAYOUTS
-- ====================================================================
local KeyMappings = {
    Lanes = {
        [4] = {"Left", "Down", "Up", "Right"},
        [5] = {"Left", "Down", "Space", "Up", "Right"},
        [6] = {"Left", "Up", "Right", "Left2", "Down", "Right2"},
        [7] = {"Left", "Up", "Right", "Space", "Left2", "Down", "Right2"},
        [8] = {"Left", "Down", "Up", "Right", "Left2", "Down2", "Up2", "Right2"},
        [9] = {"Left", "Down", "Up", "Right", "Space", "Left2", "Down2", "Up2", "Right2"}
    },
    ArrowBinds = {
        Left = Enum.KeyCode.Left,
        Down = Enum.KeyCode.Down,
        Up = Enum.KeyCode.Up,
        Right = Enum.KeyCode.Right
    },
    DefaultBinds = {
        [4] = { Left = Enum.KeyCode.Left, Down = Enum.KeyCode.Down, Up = Enum.KeyCode.Up, Right = Enum.KeyCode.Right },
        [5] = { Left = Enum.KeyCode.D, Down = Enum.KeyCode.F, Space = Enum.KeyCode.Space, Up = Enum.KeyCode.J, Right = Enum.KeyCode.K },
        [6] = { Left = Enum.KeyCode.S, Up = Enum.KeyCode.D, Right = Enum.KeyCode.F, Left2 = Enum.KeyCode.J, Down = Enum.KeyCode.K, Right2 = Enum.KeyCode.L },
        [7] = { Left = Enum.KeyCode.S, Up = Enum.KeyCode.D, Right = Enum.KeyCode.F, Space = Enum.KeyCode.Space, Left2 = Enum.KeyCode.J, Down = Enum.KeyCode.K, Right2 = Enum.KeyCode.L },
        [8] = { Left = Enum.KeyCode.A, Down = Enum.KeyCode.S, Up = Enum.KeyCode.D, Right = Enum.KeyCode.F, Left2 = Enum.KeyCode.J, Down2 = Enum.KeyCode.K, Up2 = Enum.KeyCode.L, Right2 = Enum.KeyCode.Semicolon },
        [9] = { Left = Enum.KeyCode.A, Down = Enum.KeyCode.S, Up = Enum.KeyCode.D, Right = Enum.KeyCode.F, Space = Enum.KeyCode.Space, Left2 = Enum.KeyCode.J, Down2 = Enum.KeyCode.K, Up2 = Enum.KeyCode.L, Right2 = Enum.KeyCode.Semicolon }
    }
}

-- ====================================================================
-- [7] INPUT PIPELINE
-- ====================================================================
local InputCore = {
    KeyReleaseQueue = {}
}

function InputCore.GetKeyForLane(keyCount, laneName)
    if keyCount == 4 then
        return KeyMappings.ArrowBinds[laneName] or Enum.KeyCode.Left
    end

    local options = _G.PlayerData and _G.PlayerData.Options
    if options and options.ExtraKeySettings and options.ExtraKeySettings[tostring(keyCount)] then
        local keyStr = options.ExtraKeySettings[tostring(keyCount)][laneName .. "Key"]
        if keyStr and Enum.KeyCode[keyStr] then return Enum.KeyCode[keyStr] end
    end

    local binds = KeyMappings.DefaultBinds[keyCount] or KeyMappings.DefaultBinds[4]
    return binds[laneName] or Enum.KeyCode.D
end

function InputCore.PressRaw(keyCode, laneName)
    if not keyCode then return end
    if not isMobile then
        if VirtualInputManager then
            pcall(function()
                VirtualInputManager:SendKeyEvent(true, keyCode, false, game)
            end)
        elseif keypress then
            pcall(function() keypress(keyCode.Value) end)
        end
    else
        local arrowGui = State.ActiveArrowGui
        if arrowGui and laneName then
            local sideFrame = arrowGui:FindFirstChild(State.PlayerSide)
            if sideFrame then
                local receptorContainer = sideFrame:FindFirstChild("MainArrowContainer") or sideFrame:FindFirstChild("FakeContainer")
                local receptor = receptorContainer and receptorContainer:FindFirstChild(laneName)
                if receptor and receptor:IsA("GuiButton") then
                    if firesignal then
                        pcall(function() firesignal(receptor.MouseButton1Down) end)
                        pcall(function() firesignal(receptor.Activated) end)
                    end
                    if getconnections then
                        for _, c in ipairs(getconnections(receptor.MouseButton1Down)) do pcall(function() c:Fire() end) end
                        for _, c in ipairs(getconnections(receptor.Activated)) do pcall(function() c:Fire() end) end
                    end
                end
            end
        end

        pcall(function()
            local cas = Services.ContextActionService
            local fakeInput = {
                KeyCode = keyCode,
                UserInputType = Enum.UserInputType.Keyboard,
                UserInputState = Enum.UserInputState.Begin
            }
            cas:CallFunction(laneName or tostring(keyCode.Name), Enum.UserInputState.Begin, fakeInput)
        end)
    end
end

function InputCore.ReleaseRaw(keyCode, laneName)
    if not keyCode then return end
    if not isMobile then
        if VirtualInputManager then
            pcall(function()
                VirtualInputManager:SendKeyEvent(false, keyCode, false, game)
            end)
        elseif keyrelease then
            pcall(function() keyrelease(keyCode.Value) end)
        end
    else
        local arrowGui = State.ActiveArrowGui
        if arrowGui and laneName then
            local sideFrame = arrowGui:FindFirstChild(State.PlayerSide)
            if sideFrame then
                local receptorContainer = sideFrame:FindFirstChild("MainArrowContainer") or sideFrame:FindFirstChild("FakeContainer")
                local receptor = receptorContainer and receptorContainer:FindFirstChild(laneName)
                if receptor and receptor:IsA("GuiButton") then
                    if firesignal then
                        pcall(function() firesignal(receptor.MouseButton1Up) end)
                    end
                    if getconnections then
                        for _, c in ipairs(getconnections(receptor.MouseButton1Up)) do pcall(function() c:Fire() end) end
                    end
                end
            end
        end

        pcall(function()
            local cas = Services.ContextActionService
            local fakeInput = {
                KeyCode = keyCode,
                UserInputType = Enum.UserInputType.Keyboard,
                UserInputState = Enum.UserInputState.End
            }
            cas:CallFunction(laneName or tostring(keyCode.Name), Enum.UserInputState.End, fakeInput)
        end)
    end
end

function InputCore.Tap(laneName, keyCode, holdTimeMs)
    InputCore.ReleaseRaw(keyCode, laneName)
    InputCore.PressRaw(keyCode, laneName)
    local holdDuration = math.clamp((holdTimeMs or 45) / 1000, 0.035, 0.08)
    InputCore.KeyReleaseQueue[laneName] = {
        Key = keyCode,
        Lane = laneName,
        ReleaseAt = os.clock() + holdDuration
    }
end

function InputCore.Hold(laneName, keyCode, durationSec)
    InputCore.ReleaseRaw(keyCode, laneName)
    InputCore.PressRaw(keyCode, laneName)
    InputCore.KeyReleaseQueue[laneName] = {
        Key = keyCode,
        Lane = laneName,
        ReleaseAt = os.clock() + math.max(0.08, durationSec)
    }
end

function InputCore.ProcessReleaseQueue()
    local now = os.clock()
    for lane, data in pairs(InputCore.KeyReleaseQueue) do
        if now >= data.ReleaseAt then
            InputCore.ReleaseRaw(data.Key, data.Lane or lane)
            InputCore.KeyReleaseQueue[lane] = nil
        end
    end
end

function InputCore.ReleaseAll()
    for lane, data in pairs(InputCore.KeyReleaseQueue) do
        InputCore.ReleaseRaw(data.Key, data.Lane or lane)
    end
    table.clear(InputCore.KeyReleaseQueue)
end

-- ====================================================================
-- УНИВЕРСАЛЬНЫЙ ТРИГГЕР МЕХАНИК
-- ====================================================================
local function TriggerMechanicInput(keyword, keycode)
    keycode = keycode or Enum.KeyCode.Space

    pcall(function()
        local cas = Services.ContextActionService
        local fakeInput = {
            KeyCode = keycode,
            UserInputType = Enum.UserInputType.Keyboard,
            UserInputState = Enum.UserInputState.Begin
        }
        for i = 1, 5 do
            pcall(function()
                cas:CallFunction("Event-" .. i, Enum.UserInputState.Begin, fakeInput)
            end)
        end
    end)

    pcall(function()
        local pGui = player:FindFirstChild("PlayerGui")
        if not pGui then return end
        for _, btn in ipairs(pGui:GetDescendants()) do
            if btn:IsA("TextButton") and btn.Parent and btn.Parent.Name == "EventButtons" then
                local label = btn:FindFirstChildWhichIsA("TextLabel")
                if not keyword or (label and label.Text:lower():find(keyword:lower())) then
                    if firesignal then
                        pcall(function() firesignal(btn.MouseButton1Down) end)
                        pcall(function() firesignal(btn.MouseButton1Click) end)
                        pcall(function() firesignal(btn.Activated) end)
                    end
                    if getconnections then
                        for _, c in ipairs(getconnections(btn.MouseButton1Down)) do pcall(function() c:Fire() end) end
                        for _, c in ipairs(getconnections(btn.MouseButton1Click)) do pcall(function() c:Fire() end) end
                        for _, c in ipairs(getconnections(btn.Activated)) do pcall(function() c:Fire() end) end
                    end
                end
            end
        end
    end)

    if not isMobile then
        InputCore.Tap("MechanicInput", keycode, 50)
        if VirtualInputManager then
            pcall(function()
                VirtualInputManager:SendKeyEvent(true, keycode, false, game)
                task.wait(0.02)
                VirtualInputManager:SendKeyEvent(false, keycode, false, game)
            end)
        elseif keypress and keyrelease then
            pcall(function()
                keypress(keycode.Value)
                task.wait(0.02)
                keyrelease(keycode.Value)
            end)
        end
    end
end

-- ====================================================================
-- АВТО-УКЛОНЕНИЕ ОТ ПИЛ QT
-- ====================================================================
local function CheckQTSaw()
    if not Config.Mechanics.AutoDodge then return end
    local pGui = player:FindFirstChild("PlayerGui")
    if not pGui then return end

    local sawLeft = State.CachedSawLeft
    if not sawLeft or not sawLeft.Parent then
        State.CachedSawLeft = nil
        local now = os.clock()
        if now - (State.LastSawScan or 0) < 0.25 then return end
        State.LastSawScan = now

        for _, obj in ipairs(pGui:GetDescendants()) do
            if obj:IsA("Frame") and obj.Name ~= "Notes" and obj.Name ~= "LongNotes" and obj.Name ~= "MainArrowContainer" then
                local l = obj:FindFirstChild("Left")
                local r = obj:FindFirstChild("Right")
                if l and r and l:IsA("ImageLabel") and r:IsA("ImageLabel") then
                    sawLeft = l
                    State.CachedSawLeft = l
                    break
                end
            end
        end
    end

    if sawLeft and sawLeft.Parent then
        if sawLeft.Visible then
            local now = os.clock()
            if not State.HasDodgedThisSaw and (now - State.LastDodgeTime >= 0.76) then
                State.HasDodgedThisSaw = true
                State.LastDodgeTime = now
                TriggerMechanicInput("Dodge", Enum.KeyCode.Space)
            end
        else
            State.HasDodgedThisSaw = false
        end
    end
end

-- ====================================================================
-- [8] SPOOFER CORE
-- ====================================================================
local SpooferCore = {}

function SpooferCore.BuildPayload(fallbackStats)
    local base = fallbackStats or State.MemoryStatsTable or State.OriginalStatsBackup or {}
    local baseJudgements = type(base.Judgements) == "table" and base.Judgements or {}

    local finalScore = Config.Spoofer.SpoofScore and Config.Spoofer.Score or (tonumber(base.Score) or 0)
    local finalAccuracy = Config.Spoofer.SpoofAccuracy and Config.Spoofer.Accuracy or (tonumber(base.Accuracy) or 0)
    local finalMisses = Config.Spoofer.SpoofMisses and Config.Spoofer.Misses or (tonumber(base.Misses) or 0)
    local finalCombo = Config.Spoofer.SpoofCombo and Config.Spoofer.Combo or (tonumber(base.Combo) or 0)
    local finalBestCombo = Config.Spoofer.SpoofCombo and Config.Spoofer.BestCombo or (tonumber(base.BestCombo) or finalCombo)

    local finalSicks = Config.Spoofer.SpoofJudgements and Config.Spoofer.Sicks or (tonumber(baseJudgements.Sick) or 0)
    local finalGoods = Config.Spoofer.SpoofJudgements and Config.Spoofer.Goods or (tonumber(baseJudgements.Good) or 0)
    local finalBads = Config.Spoofer.SpoofJudgements and Config.Spoofer.Bads or (tonumber(baseJudgements.Bad) or 0)
    local finalOks = Config.Spoofer.SpoofJudgements and Config.Spoofer.Oks or (tonumber(baseJudgements.Ok) or 0)

    local total = finalSicks + finalGoods + finalBads + finalOks
    if total <= 0 then total = math.max(1, finalSicks) end

    local accInfo
    if type(base.AccuracyInfo) == "table" and not (Config.Spoofer.SpoofAccuracy or Config.Spoofer.SpoofJudgements or Config.Spoofer.SpoofMisses) then
        accInfo = {base.AccuracyInfo[1] or total, base.AccuracyInfo[2] or (total + finalMisses)}
    else
        accInfo = {total, total + finalMisses}
    end

    return {
        Score = finalScore,
        Accuracy = finalAccuracy,
        Misses = finalMisses,
        Combo = finalCombo,
        BestCombo = finalBestCombo,
        AccuracyInfo = accInfo,
        Judgements = {
            Sick = finalSicks,
            Good = finalGoods,
            Bad = finalBads,
            Ok = finalOks
        }
    }
end

function SpooferCore.UpdateVisualLabels()
    local arrowGui = State.ActiveArrowGui
    if not arrowGui then return end

    local tbl = State.MemoryStatsTable or State.OriginalStatsBackup or {}
    local curScore = Config.Spoofer.SpoofScore and Config.Spoofer.Score or (tbl.Score or 0)
    local curAcc = Config.Spoofer.SpoofAccuracy and Config.Spoofer.Accuracy or (tbl.Accuracy or 0)
    local curMisses = Config.Spoofer.SpoofMisses and Config.Spoofer.Misses or (tbl.Misses or 0)
    local curCombo = Config.Spoofer.SpoofCombo and Config.Spoofer.Combo or (tbl.Combo or 0)

    local curSicks = Config.Spoofer.SpoofJudgements and Config.Spoofer.Sicks or (tbl.Judgements and tbl.Judgements.Sick or 0)
    local curGoods = Config.Spoofer.SpoofJudgements and Config.Spoofer.Goods or (tbl.Judgements and tbl.Judgements.Good or 0)
    local curBads = Config.Spoofer.SpoofJudgements and Config.Spoofer.Bads or (tbl.Judgements and tbl.Judgements.Bad or 0)
    local curOks = Config.Spoofer.SpoofJudgements and Config.Spoofer.Oks or (tbl.Judgements and tbl.Judgements.Ok or 0)

    local statsLabel = arrowGui:FindFirstChild("Stats", true)
    if statsLabel and statsLabel:IsA("TextLabel") then
        local scoreStr = string.format("%d", curScore)
        local accStr = string.format("%.2f%%", curAcc)
        statsLabel.Text = string.format("Score: %s | Misses: %d | Accuracy: %s | Combo: %d", scoreStr, curMisses, accStr, curCombo)
    end

    local judgeLabel = arrowGui:FindFirstChild("Judgements", true)
    if judgeLabel and judgeLabel:IsA("TextLabel") then
        judgeLabel.Text = string.format("<b>Judgements</b>:\n------------\nSick: %d\nGood: %d\nOk: %d\nBad: %d",
            curSicks, curGoods, curOks, curBads)
    end
end

function SpooferCore.ApplyInstant(broadcastNow)
    local tbl = State.MemoryStatsTable
    if Config.Spoofer.Enabled then
        if tbl and type(tbl) == "table" then
            if not State.OriginalStatsBackup then
                local sSick, sGood, sBad, sOk = 0, 0, 0, 0
                if type(tbl.Judgements) == "table" then
                    sSick = tonumber(tbl.Judgements.Sick) or 0
                    sGood = tonumber(tbl.Judgements.Good) or 0
                    sBad = tonumber(tbl.Judgements.Bad) or 0
                    sOk = tonumber(tbl.Judgements.Ok) or 0
                end

                State.OriginalStatsBackup = {
                    Score = tonumber(tbl.Score) or 0,
                    Accuracy = tonumber(tbl.Accuracy) or 0,
                    Misses = tonumber(tbl.Misses) or 0,
                    Combo = tonumber(tbl.Combo) or 0,
                    BestCombo = tonumber(tbl.BestCombo) or 0,
                    Judgements = {
                        Sick = sSick,
                        Good = sGood,
                        Bad = sBad,
                        Ok = sOk
                    }
                }
            end

            local orig = State.OriginalStatsBackup or {}
            local payload = SpooferCore.BuildPayload(orig)

            if Config.Spoofer.SpoofScore then
                tbl.Score = payload.Score
            elseif orig.Score then
                tbl.Score = orig.Score
            end

            if Config.Spoofer.SpoofAccuracy then
                tbl.Accuracy = payload.Accuracy
            elseif orig.Accuracy then
                tbl.Accuracy = orig.Accuracy
            end

            if Config.Spoofer.SpoofMisses then
                tbl.Misses = payload.Misses
            elseif orig.Misses then
                tbl.Misses = orig.Misses
            end

            if Config.Spoofer.SpoofCombo then
                tbl.Combo = payload.Combo
                tbl.BestCombo = payload.BestCombo
            elseif orig.Combo then
                tbl.Combo = orig.Combo
                tbl.BestCombo = orig.BestCombo
            end

            if Config.Spoofer.SpoofJudgements then
                if type(tbl.Judgements) == "table" then
                    tbl.Judgements.Sick = payload.Judgements.Sick
                    tbl.Judgements.Good = payload.Judgements.Good
                    tbl.Judgements.Bad = payload.Judgements.Bad
                    tbl.Judgements.Ok = payload.Judgements.Ok
                else
                    tbl.Judgements = {
                        Sick = payload.Judgements.Sick,
                        Good = payload.Judgements.Good,
                        Bad = payload.Judgements.Bad,
                        Ok = payload.Judgements.Ok
                    }
                end
            elseif orig.Judgements and type(tbl.Judgements) == "table" then
                tbl.Judgements.Sick = orig.Judgements.Sick
                tbl.Judgements.Good = orig.Judgements.Good
                tbl.Judgements.Bad = orig.Judgements.Bad
                tbl.Judgements.Ok = orig.Judgements.Ok
            end

            if type(tbl.AccuracyInfo) == "table" then
                tbl.AccuracyInfo[1] = payload.AccuracyInfo[1]
                tbl.AccuracyInfo[2] = payload.AccuracyInfo[2]
            end
        end

        SpooferCore.UpdateVisualLabels()

        if broadcastNow and State.CurrentMatch then
            local roundEvent = State.RealRoundEvent or State.CurrentMatch:FindFirstChild("RoundEvent")
            if roundEvent and roundEvent:IsA("RemoteEvent") then
                pcall(function()
                    roundEvent:FireServer(RoundEvents.StatsUpdate, SpooferCore.BuildPayload(tbl), "Left", "Sick", false, false)
                end)
            end
        end
    else
        if tbl and type(tbl) == "table" and State.OriginalStatsBackup then
            local orig = State.OriginalStatsBackup
            tbl.Score = orig.Score
            tbl.Accuracy = orig.Accuracy
            tbl.Misses = orig.Misses
            tbl.Combo = orig.Combo
            tbl.BestCombo = orig.BestCombo

            if type(tbl.Judgements) == "table" and type(orig.Judgements) == "table" then
                tbl.Judgements.Sick = orig.Judgements.Sick
                tbl.Judgements.Good = orig.Judgements.Good
                tbl.Judgements.Bad = orig.Judgements.Bad
                tbl.Judgements.Ok = orig.Judgements.Ok
            end

            local arrowGui = State.ActiveArrowGui
            if arrowGui then
                local statsLabel = arrowGui:FindFirstChild("Stats", true)
                if statsLabel and statsLabel:IsA("TextLabel") then
                    statsLabel.Text = string.format("Score: %d | Misses: %d | Accuracy: %.2f%% | Combo: %d", orig.Score, orig.Misses, orig.Accuracy, orig.Combo)
                end
            end

            if broadcastNow and State.CurrentMatch then
                local roundEvent = State.RealRoundEvent or State.CurrentMatch:FindFirstChild("RoundEvent")
                if roundEvent and roundEvent:IsA("RemoteEvent") then
                    pcall(function()
                        roundEvent:FireServer(RoundEvents.StatsUpdate, tbl, "Left", "Sick", false, false)
                    end)
                end
            end
            State.OriginalStatsBackup = nil
        end
    end
end

-- ====================================================================
-- [9] SONG DATA
-- ====================================================================
local SongDataManager = {}

function SongDataManager.Init()
    pcall(function()
        State.SongsDatabase = require(Services.ReplicatedStorage.Modules.Songs)
    end)
end

function SongDataManager.CalculateSideScore(matchFolder, playerSide)
    if not matchFolder or not State.SongsDatabase then return end

    local songInfoAttr = matchFolder:GetAttribute("SongInfo")
    if not songInfoAttr then return end

    if State.LastProcessedMatch == matchFolder and State.LastProcessedSide == playerSide and State.LastProcessedSongInfo == songInfoAttr then
        return
    end

    local success, songInfo = pcall(function()
        return Services.HttpService:JSONDecode(songInfoAttr)
    end)

    if success and type(songInfo) == "table" then
        local catName = songInfo[1]
        local songName = songInfo[2]
        local diffName = songInfo[3]

        State.CurrentSongCategory = catName
        State.CurrentSongName = songName
        State.CurrentSongDifficulty = diffName

        local category = State.SongsDatabase[catName]
        if category and category.Songs and category.Songs[songName] then
            local songObj = category.Songs[songName]
            local diffInfo = songObj.DifficultyInfo and songObj.DifficultyInfo[diffName]
            local rawChart = songObj.Difficulties and songObj.Difficulties[diffName]

            if diffInfo then
                local baseMaxScore = diffInfo.MaxScore or 350000
                local totalArrowsTable = diffInfo.TotalArrows or {Left = 500, Right = 500}
                local registeredArrows = totalArrowsTable[playerSide] or totalArrowsTable.Left or 500
                local scorePerNote = baseMaxScore / (registeredArrows > 0 and registeredArrows or 1)

                local actualSideNotes = 0
                if rawChart and Services.ReplicatedStorage.Modules:FindFirstChild("Zip") then
                    local Zip = require(Services.ReplicatedStorage.Modules.Zip)
                    local ok, chartData = pcall(function()
                        return Services.HttpService:JSONDecode(Zip.Decompress(rawChart))
                    end)

                    if ok and chartData and chartData.song and chartData.song.notes then
                        for _, section in ipairs(chartData.song.notes) do
                            local mustHit = section.mustHitSection
                            if section.sectionNotes then
                                for _, n in ipairs(section.sectionNotes) do
                                    local lane = n[2]
                                    if type(lane) == "number" and lane >= 0 then
                                        local isOurNote = false
                                        if playerSide == "Left" then
                                            if (not mustHit and lane >= 0 and lane <= 3) or (mustHit and lane >= 4 and lane <= 7) then
                                                isOurNote = true
                                            end
                                        else
                                            if (mustHit and lane >= 0 and lane <= 3) or (not mustHit and lane >= 4 and lane <= 7) then
                                                isOurNote = true
                                            end
                                        end
                                        if isOurNote then
                                            actualSideNotes = actualSideNotes + 1
                                        end
                                    end
                                end
                            end
                        end
                    end
                end

                if actualSideNotes <= 0 then actualSideNotes = registeredArrows end
                local realSideScore = math.floor(actualSideNotes * scorePerNote + 0.5)

                State.CurrentSongMaxScore = realSideScore
                State.CurrentSongTotalArrows = actualSideNotes
                State.LastProcessedMatch = matchFolder
                State.LastProcessedSide = playerSide
                State.LastProcessedSongInfo = songInfoAttr

                if Config.Spoofer.AutoMaxScore then
                    Config.Spoofer.Score = realSideScore
                    Config.Spoofer.Sicks = actualSideNotes
                    Config.Spoofer.Combo = actualSideNotes
                    Config.Spoofer.BestCombo = actualSideNotes
                    Config.Spoofer.Goods = 0
                    Config.Spoofer.Bads = 0
                    Config.Spoofer.Oks = 0
                    Config.Spoofer.Misses = 0
                    Config.Spoofer.Accuracy = 100.0
                    SpooferCore.ApplyInstant(true)
                end
            end
        end
    end
end

-- ====================================================================
-- [10] ACCURACY ENGINE & MMMHHH RECORDS STORAGE MANAGER
-- ====================================================================
local function ExtractAccuracyRobust(memTable, roleObj)
    -- 1. Direct number check
    if memTable and memTable.Accuracy ~= nil then
        local raw = tostring(memTable.Accuracy):gsub("%%", "")
        local n = tonumber(raw:match("[%d%.]+"))
        if n and n > 0 then
            return math.clamp(n, 0, 100)
        end
    end

    -- 2. AccuracyInfo check (table format [1] = hitRating, [2] = totalPossible)
    if memTable and type(memTable.AccuracyInfo) == "table" and memTable.AccuracyInfo[2] then
        local hitRating = tonumber(memTable.AccuracyInfo[1]) or 0
        local totalRating = tonumber(memTable.AccuracyInfo[2]) or 0
        if totalRating > 0 then
            local pct = (hitRating / totalRating) * 100
            if pct > 0 and pct <= 100 then
                return math.clamp(pct, 0, 100)
            end
        end
    end

    -- 3. Match Instance check (roleObj / Accuracy Value)
    if roleObj then
        local accObj = roleObj:FindFirstChild("Accuracy")
        if accObj and accObj.Value ~= nil then
            local raw = tostring(accObj.Value):gsub("%%", "")
            local n = tonumber(raw:match("[%d%.]+"))
            if n and n > 0 then
                return math.clamp(n, 0, 100)
            end
        end
    end

    -- 4. Screen UI parser (ArrowGui / ResultsGui stats text)
    local pGui = player:FindFirstChild("PlayerGui")
    if pGui then
        local statsLabel = pGui:FindFirstChild("Stats", true)
        if statsLabel and statsLabel:IsA("TextLabel") and statsLabel.Text ~= "" then
            local m = statsLabel.Text:match("[Aa]ccuracy:%s*([%d%.]+)%%?")
            if m and tonumber(m) and tonumber(m) > 0 then
                return math.clamp(tonumber(m), 0, 100)
            end
        end

        local results = pGui:FindFirstChild("ResultsGui", true)
        if results and results.Parent ~= Services.ReplicatedStorage:FindFirstChild("Assets") then
            for _, desc in ipairs(results:GetDescendants()) do
                if desc:IsA("TextLabel") and desc.Visible and desc.Text ~= "" then
                    local m = desc.Text:match("[Aa]ccuracy:%s*([%d%.]+)%%?")
                    if m and tonumber(m) and tonumber(m) > 0 then
                        return math.clamp(tonumber(m), 0, 100)
                    end
                    local pct = desc.Text:match("^%s*([%d%.]+)%%%s*$")
                    if pct and tonumber(pct) and tonumber(pct) > 0 then
                        return math.clamp(tonumber(pct), 0, 100)
                    end
                end
            end
        end
    end

    -- 5. Fallback: calculate from Judgements & Misses
    if memTable then
        local j = memTable.Judgements or {}
        local sicks = tonumber(j.Sick) or 0
        local goods = tonumber(j.Good) or 0
        local oks = tonumber(j.Ok) or 0
        local bads = tonumber(j.Bad) or 0
        local misses = tonumber(memTable.Misses) or 0
        local totalNotes = sicks + goods + oks + bads + misses
        if totalNotes > 0 then
            local totalPoints = (sicks * 1.0) + (goods * 0.75) + (oks * 0.5) + (bads * 0.25)
            local calc = (totalPoints / totalNotes) * 100
            return math.clamp(calc, 0, 100)
        end
    end

    return 0
end

local RecordsManager = {
    FOLDER = "MMMHHH",
    MAPS_FOLDER = "MMMHHH/Maps",
    ALL_FILE = "MMMHHH/AllRecords.json",
    Database = {}
}

local showNotification -- forward declare
local getText -- forward declare

local function IsCheatingActive()
    local apActive = Config.Autoplayer and Config.Autoplayer.Enabled
    local spooferActive = Config.Spoofer and (Config.Spoofer.Enabled or Config.Spoofer.GodMode or Config.Spoofer.AlwaysSick)
    local mechActive = Config.Mechanics and Config.Mechanics.Enabled and (
        Config.Mechanics.AntiHellNotes or
        Config.Mechanics.AutoDodge or
        Config.Mechanics.AutoPendulum or
        Config.Mechanics.AutoUnown or
        Config.Mechanics.AutoFrostbite
    )
    return apActive or spooferActive or mechActive
end

function RecordsManager.Init()
    if makefolder and isfolder then
        if not isfolder(RecordsManager.FOLDER) then
            pcall(makefolder, RecordsManager.FOLDER)
        end
        if not isfolder(RecordsManager.MAPS_FOLDER) then
            pcall(makefolder, RecordsManager.MAPS_FOLDER)
        end
    end

    RecordsManager.LoadAll()
end

function RecordsManager.LoadAll()
    if not (readfile and isfile) then return end
    if isfile(RecordsManager.ALL_FILE) then
        local s, content = pcall(readfile, RecordsManager.ALL_FILE)
        if s and content and content ~= "" then
            local ok, decoded = pcall(function() return Services.HttpService:JSONDecode(content) end)
            if ok and type(decoded) == "table" then
                RecordsManager.Database = decoded
            end
        end
    end
end

function RecordsManager.SaveAll()
    if not writefile then return end
    local s, encoded = pcall(function() return Services.HttpService:JSONEncode(RecordsManager.Database) end)
    if s and encoded then
        pcall(writefile, RecordsManager.ALL_FILE, encoded)
    end
end

function RecordsManager.SaveMapFile(mapKey, mapData)
    if not writefile then return end
    local filename = sanitizeFilename(mapKey) .. ".json"
    local path = RecordsManager.MAPS_FOLDER .. "/" .. filename
    local s, encoded = pcall(function() return Services.HttpService:JSONEncode(mapData) end)
    if s and encoded then
        pcall(writefile, path, encoded)
    end
end

function RecordsManager.DeleteMap(mapKey)
    if not mapKey then return end
    RecordsManager.Database[mapKey] = nil
    if RecordsManager.Database._LastPlayedMapKey == mapKey then
        RecordsManager.Database._LastPlayedMapKey = nil
    end
    RecordsManager.SaveAll()
    if delfile and isfile then
        local path = RecordsManager.MAPS_FOLDER .. "/" .. sanitizeFilename(mapKey) .. ".json"
        if isfile(path) then pcall(delfile, path) end
    end
    if State.RecordsTabRefresh then
        pcall(State.RecordsTabRefresh)
    end
end

function RecordsManager.GetMapKeys()
    local keys = {}
    for k in pairs(RecordsManager.Database) do
        if k:sub(1, 1) ~= "_" then
            table.insert(keys, k)
        end
    end
    table.sort(keys, function(a, b) return a:lower() < b:lower() end)
    return keys
end

function RecordsManager.GetLastPlayedKey()
    if RecordsManager.Database._LastPlayedMapKey and RecordsManager.Database[RecordsManager.Database._LastPlayedMapKey] then
        return RecordsManager.Database._LastPlayedMapKey
    end
    local latestKey = nil
    local latestTime = 0
    for key, data in pairs(RecordsManager.Database) do
        if key:sub(1, 1) ~= "_" and type(data) == "table" and data.Recent and data.Recent.Timestamp then
            if data.Recent.Timestamp > latestTime then
                latestTime = data.Recent.Timestamp
                latestKey = key
            end
        end
    end
    return latestKey
end

function RecordsManager.ExtractCurrentStats()
    local match = State.CurrentMatch
    local roleObj = nil
    if match then
        roleObj = match:FindFirstChild(State.PlayerRole) or match:FindFirstChild("Owner")
    end

    local s = State.MemoryStatsTable
    local rawAccuracy = ExtractAccuracyRobust(s, roleObj)

    if s and (s.Score or s.Accuracy or s.Misses or s.Judgements) then
        local j = s.Judgements or {}
        return {
            Score = tonumber(s.Score) or 0,
            Accuracy = rawAccuracy,
            Misses = tonumber(s.Misses) or 0,
            Combo = tonumber(s.Combo) or 0,
            BestCombo = tonumber(s.BestCombo) or tonumber(s.Combo) or 0,
            Judgements = {
                Sick = tonumber(j.Sick) or 0,
                Good = tonumber(j.Good) or 0,
                Bad = tonumber(j.Bad) or 0,
                Ok = tonumber(j.Ok) or 0
            }
        }
    end

    if roleObj and roleObj.Value == player then
        local jFolder = roleObj:FindFirstChild("Judgements")
        return {
            Score = (roleObj:FindFirstChild("Score") and roleObj.Score.Value) or 0,
            Accuracy = rawAccuracy,
            Misses = (roleObj:FindFirstChild("Misses") and roleObj.Misses.Value) or 0,
            Combo = (roleObj:FindFirstChild("Combo") and roleObj.Combo.Value) or 0,
            BestCombo = (roleObj:FindFirstChild("BestCombo") and roleObj.BestCombo.Value) or 0,
            Judgements = {
                Sick = (jFolder and jFolder:FindFirstChild("Sick") and jFolder.Sick.Value) or 0,
                Good = (jFolder and jFolder:FindFirstChild("Good") and jFolder.Good.Value) or 0,
                Bad = (jFolder and jFolder:FindFirstChild("Bad") and jFolder.Bad.Value) or 0,
                Ok = (jFolder and jFolder:FindFirstChild("Ok") and jFolder.Ok.Value) or 0
            }
        }
    end

    return nil
end

function RecordsManager.RecordCurrentMatch()
    local match = State.CurrentMatch
    if not match then return end

    local now = os.clock()
    if State.LastRecordedMatch == match and (now - State.LastRecordTime < 3.5) then
        return
    end

    -- ЗАЩИТА: Если включены любые читы, результат не записывается!
    if IsCheatingActive() then
        State.LastRecordedMatch = match
        State.LastRecordTime = now
        if showNotification then
            showNotification(getText("records_cheat_detected"), "Warning", getText("titleWarning"), 4.5)
        end
        return
    end

    local cat = State.CurrentSongCategory or "Unknown"
    local song = State.CurrentSongName or "Unknown"
    local diff = State.CurrentSongDifficulty or "Normal"

    local songInfoAttr = match:GetAttribute("SongInfo")
    if songInfoAttr then
        pcall(function()
            local decoded = Services.HttpService:JSONDecode(songInfoAttr)
            if type(decoded) == "table" then
                cat = decoded[1] or cat
                song = decoded[2] or song
                diff = decoded[3] or diff
            end
        end)
    end

    if cat == "Unknown" and song == "Unknown" then return end

    local stats = RecordsManager.ExtractCurrentStats()
    if not stats then return end

    State.LastRecordedMatch = match
    State.LastRecordTime = now

    local mapKey = string.format("%s - %s [%s]", cat, song, diff)

    local runRecord = {
        Score = math.floor(stats.Score + 0.5),
        Accuracy = tonumber(string.format("%.2f", stats.Accuracy)) or 0,
        Misses = math.floor(stats.Misses + 0.5),
        Combo = math.floor(stats.Combo + 0.5),
        BestCombo = math.floor(stats.BestCombo + 0.5),
        Judgements = {
            Sick = math.floor(stats.Judgements.Sick + 0.5),
            Good = math.floor(stats.Judgements.Good + 0.5),
            Bad = math.floor(stats.Judgements.Bad + 0.5),
            Ok = math.floor(stats.Judgements.Ok + 0.5)
        },
        Date = os.date("%Y-%m-%d %H:%M"),
        Timestamp = os.time(),
        IsSpoofed = false
    }

    local mapData = RecordsManager.Database[mapKey] or {
        Category = cat,
        Song = song,
        Difficulty = diff,
        MapKey = mapKey,
        BestScore = nil,
        PreviousBestScore = nil,
        BestAccuracy = nil,
        PreviousBestAccuracy = nil,
        LeastMisses = nil,
        PreviousLeastMisses = nil,
        Recent = nil
    }

    local brokenCategories = {}

    -- 1. Проверка на новый рекорд по очкам
    if not mapData.BestScore or runRecord.Score > mapData.BestScore.Score then
        table.insert(brokenCategories, getText("records_cat_score"))
        if mapData.BestScore then
            mapData.PreviousBestScore = mapData.BestScore
        end
        mapData.BestScore = runRecord
    end

    -- 2. Проверка на новый рекорд по аккуратности
    if not mapData.BestAccuracy 
        or (runRecord.Accuracy > mapData.BestAccuracy.Accuracy)
        or (runRecord.Accuracy == mapData.BestAccuracy.Accuracy and runRecord.Score > (mapData.BestAccuracy.Score or 0)) then
        table.insert(brokenCategories, getText("records_cat_acc"))
        if mapData.BestAccuracy then
            mapData.PreviousBestAccuracy = mapData.BestAccuracy
        end
        mapData.BestAccuracy = runRecord
    end

    -- 3. Проверка на наименьшее количество промахов
    if not mapData.LeastMisses
        or (runRecord.Misses < mapData.LeastMisses.Misses)
        or (runRecord.Misses == mapData.LeastMisses.Misses and runRecord.Accuracy > (mapData.LeastMisses.Accuracy or 0)) then
        table.insert(brokenCategories, getText("records_cat_misses"))
        if mapData.LeastMisses then
            mapData.PreviousLeastMisses = mapData.LeastMisses
        end
        mapData.LeastMisses = runRecord
    end

    mapData.Recent = runRecord

    RecordsManager.Database[mapKey] = mapData
    RecordsManager.Database._LastPlayedMapKey = mapKey
    RecordsManager.SaveAll()
    RecordsManager.SaveMapFile(mapKey, mapData)

    if #brokenCategories > 0 and showNotification then
        for _, catName in ipairs(brokenCategories) do
            local msg = string.format(getText("records_new_record"), catName)
            showNotification(msg, "Success", getText("titleSuccess"), 4.0)
        end
    else
        if showNotification then
            showNotification("Saved to MMMHHH: " .. mapKey, "Info")
        end
    end

    if State.RecordsTabRefresh then
        pcall(State.RecordsTabRefresh)
    end
end

-- ====================================================================
-- [11] MATCH SCANNER & LOBBY ENGINE
-- ====================================================================
local MatchScanner = {}

function MatchScanner.ScanMatch()
    local matches = Services.ReplicatedStorage:FindFirstChild("Matches")
    if not matches then return nil, nil, "Left" end

    for _, match in ipairs(matches:GetChildren()) do
        local owner = match:FindFirstChild("Owner")
        local opponent = match:FindFirstChild("Opponent")
        local participants = match:FindFirstChild("Participants")

        if owner and owner.Value == player then
            local pType = owner:FindFirstChild("PlayerType") and owner.PlayerType.Value or 1
            local side = (pType == 2) and "Right" or "Left"
            return match, "Owner", side
        elseif opponent and opponent.Value == player then
            local pType = opponent:FindFirstChild("PlayerType") and opponent.PlayerType.Value or 2
            local side = (pType == 2) and "Right" or "Left"
            return match, "Opponent", side
        elseif participants and participants.Value then
            for _, part in ipairs(participants.Value:GetChildren()) do
                if part.Value == player then
                    local pType = part:FindFirstChild("PlayerType") and part.PlayerType.Value or 1
                    local side = (pType == 2) and "Right" or "Left"
                    return match, "Participant", side
                end
            end
        end
    end
    return nil, nil, "Left"
end

function MatchScanner.ScanArrowGui()
    local playerGui = player:FindFirstChild("PlayerGui")
    if not playerGui then return nil end

    local direct = playerGui:FindFirstChild("ArrowGui", true)
    if direct and direct:IsA("Frame") and direct:FindFirstChild("Left") and direct:FindFirstChild("Right") then
        return direct
    end

    for _, name in ipairs({"MiddleDown", "MiddleUp", "Down", "Up"}) do
        local frame = playerGui:FindFirstChild(name, true)
        if frame and frame:IsA("Frame") and frame:FindFirstChild("Left") and frame:FindFirstChild("Right") then
            return frame
        end
    end
    return nil
end

local LobbyCore = {}

function LobbyCore.RestoreFreeplayMenuState()
    local function fixMenu(fm)
        if not fm then return end
        fm.Visible = true
        local bg = fm:FindFirstChild("Background")
        if bg then bg.Visible = true end
        local edge = fm:FindFirstChild("Edge")
        if edge then edge.Visible = true end
        local bt = fm:FindFirstChild("BlackTint")
        if bt then bt.Visible = false end
        local cmr = fm:FindFirstChild("ComplexMatchRegister")
        if cmr then cmr.Visible = false end
    end

    local pGui = player:FindFirstChild("PlayerGui")
    if pGui then
        local fm1 = pGui:FindFirstChild("FreeplayMenu", true)
        fixMenu(fm1)

        for _, gui in ipairs(pGui:GetChildren()) do
            if gui:IsA("ScreenGui") then
                for _, obj in ipairs(gui:GetChildren()) do
                    if obj.Name == "BlackTransition" then
                        pcall(function() obj:Destroy() end)
                    end
                end
            end
        end
    end

    local guis = Services.ReplicatedStorage:FindFirstChild("Assets") and Services.ReplicatedStorage.Assets:FindFirstChild("GUIs")
    if guis then
        local fm2 = guis:FindFirstChild("FreeplayMenu")
        fixMenu(fm2)
    end
end

function LobbyCore.HandleResultsScreen()
    local pGui = player:FindFirstChild("PlayerGui")
    if not pGui then return false end

    local resultsGui = pGui:FindFirstChild("ResultsGui", true)
    if resultsGui and resultsGui.Parent ~= Services.ReplicatedStorage:FindFirstChild("Assets") then
        local returnBtn = resultsGui:FindFirstChild("Return", true)
        if returnBtn and returnBtn:IsA("GuiButton") then
            if firesignal then
                pcall(function() firesignal(returnBtn.MouseButton1Click) end)
                pcall(function() firesignal(returnBtn.Activated) end)
            end

            if getconnections then
                for _, sig in ipairs({"MouseButton1Click", "Activated"}) do
                    local conns = getconnections(returnBtn[sig])
                    if conns then
                        for _, conn in ipairs(conns) do
                            pcall(function() conn:Fire() end)
                        end
                    end
                end
            end

            if not isMobile and VirtualInputManager and returnBtn.AbsolutePosition and returnBtn.AbsoluteSize then
                local x = returnBtn.AbsolutePosition.X + returnBtn.AbsoluteSize.X * 0.5
                local y = returnBtn.AbsolutePosition.Y + returnBtn.AbsoluteSize.Y * 0.5
                pcall(function()
                    VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 1)
                    task.wait(0.025)
                    VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 1)
                end)
            end
        end

        task.delay(0.6, function()
            local stillResults = pGui:FindFirstChild("ResultsGui", true)
            if stillResults and stillResults.Parent ~= Services.ReplicatedStorage:FindFirstChild("Assets") then
                local guis = Services.ReplicatedStorage:FindFirstChild("Assets") and Services.ReplicatedStorage.Assets:FindFirstChild("GUIs")
                if guis then
                    pcall(function() stillResults.Parent = guis end)
                end
                LobbyCore.RestoreFreeplayMenuState()
            end
        end)

        return true
    end

    return false
end

local function ResolveNoteGame()
    local ps = player:FindFirstChild("PlayerScripts")
    if ps then
        local start = ps:FindFirstChild("Start")
        local menu = start and start:FindFirstChild("Menu")
        local freeplay = menu and menu:FindFirstChild("Freeplay")
        local ng = freeplay and freeplay:FindFirstChild("NoteGame")
        if ng and ng:IsA("ModuleScript") then
            local ok, res = pcall(require, ng)
            if ok and res and type(res) == "table" and res.CreateMatch then
                return res
            end
        end
    end
    if getloadedmodules then
        for _, m in ipairs(getloadedmodules()) do
            if m.Name == "NoteGame" then
                local ok, res = pcall(require, m)
                if ok and res and type(res) == "table" and res.CreateMatch then
                    return res
                end
            end
        end
    end
    return nil
end

function LobbyCore.RequestCreateMatch(notifyCallback)
    LobbyCore.RestoreFreeplayMenuState()

    local events = Services.ReplicatedStorage:FindFirstChild("Events")
    local matches = Services.ReplicatedStorage:FindFirstChild("Matches")

    if matches then
        local myMatch = matches:FindFirstChild(tostring(player.UserId))
        if myMatch then
            local abandon = myMatch:FindFirstChild("AbandonMatch")
            if abandon and abandon:IsA("RemoteFunction") then
                pcall(function() abandon:InvokeServer() end)
            end
            local roundEvent = myMatch:FindFirstChild("RoundEvent")
            if roundEvent and roundEvent:IsA("RemoteEvent") then
                pcall(function() roundEvent:FireServer(RoundEvents.Left) end)
                pcall(function() roundEvent:FireServer(RoundEvents.Exit) end)
            end

            local startClean = os.clock()
            while matches:FindFirstChild(tostring(player.UserId)) and (os.clock() - startClean < 1.5) do
                task.wait(0.1)
            end
        end
    end

    if events and Config.Lobby.AccessType ~= 3 then
        local canCreateRemote = events:FindFirstChild("CanCreateMatch")
        if canCreateRemote and canCreateRemote:IsA("RemoteFunction") then
            local ok, allowed, banTime = pcall(function() return canCreateRemote:InvokeServer() end)
            if ok and allowed == false then
                local totalSec = tonumber(banTime) or 60
                local mins = math.floor(totalSec / 60)
                local secs = math.floor(totalSec % 60)
                if notifyCallback then
                    task.defer(notifyCallback, false, "ban", mins, secs)
                end
                return false
            end
        end
    end

    local payload = {
        MatchType = Config.Lobby.WinCondition,
        PlayerType = Config.Lobby.PlayerSide,
        AccessType = Config.Lobby.AccessType,
        AccuracyMode = Config.Lobby.AccuracyMode,
        ModChartsEnabled = Config.Lobby.ModCharts,
        MatchCount = nil
    }

    task.spawn(function()
        local waitStart = os.clock()
        local foundMatch = nil

        while os.clock() - waitStart < 4.0 do
            foundMatch = matches and matches:FindFirstChild(tostring(player.UserId))
            if foundMatch then break end
            task.wait(0.2)
        end

        LobbyCore.RestoreFreeplayMenuState()

        if notifyCallback then
            if foundMatch then
                task.defer(notifyCallback, true)
            else
                task.defer(notifyCallback, false, "timeout")
            end
        end
    end)

    local ng = ResolveNoteGame()
    if ng and ng.CreateMatch then
        local ok, resTrans = pcall(function()
            return ng:CreateMatch(payload)
        end)

        if ok then
            Config.Lobby.LastCreateAttempt = os.clock()
            if resTrans and resTrans.Connect then
                resTrans:Connect(function(step)
                    if step == "Halfway" then
                        local pGui = player:FindFirstChild("PlayerGui")
                        local fm = pGui and pGui:FindFirstChild("FreeplayMenu", true)
                        if fm then
                            pcall(function() fm.Parent = Services.ReplicatedStorage.Assets.GUIs end)
                        end
                    end
                end)
            end
            return true
        end
    end

    local createRemote = events and events:FindFirstChild("CreateMatch")
    if createRemote and createRemote:IsA("RemoteEvent") then
        createRemote:FireServer(payload)
        Config.Lobby.LastCreateAttempt = os.clock()
        return true
    end

    if notifyCallback then task.defer(notifyCallback, false, "network") end
    return false
end

function LobbyCore.StartAutomationLoop()
    task.spawn(function()
        while task.wait(0.8) do
            local matches = Services.ReplicatedStorage:FindFirstChild("Matches")
            local myMatch = matches and matches:FindFirstChild(tostring(player.UserId))
            local currentMatch, currentRole, currentSide = MatchScanner.ScanMatch()

            if currentMatch then
                local status = currentMatch:FindFirstChild("Status")
                local statusVal = status and status.Value or 0

                if statusVal == 4 then
                    -- Запись матча в MMMHHH
                    RecordsManager.RecordCurrentMatch()

                    if Config.Lobby.AutoCreate or Config.Lobby.SkipResults then
                        LobbyCore.HandleResultsScreen()
                    end

                    if Config.Lobby.FinishedStatusTime == 0 then
                        Config.Lobby.FinishedStatusTime = os.clock()
                    elseif os.clock() - Config.Lobby.FinishedStatusTime > 4.0 then
                        if currentRole == "Owner" and myMatch then
                            local abandon = myMatch:FindFirstChild("AbandonMatch")
                            if abandon and abandon:IsA("RemoteFunction") then
                                pcall(function() abandon:InvokeServer() end)
                            end
                        end
                        LobbyCore.RestoreFreeplayMenuState()
                        Config.Lobby.FinishedStatusTime = 0
                    end
                else
                    Config.Lobby.FinishedStatusTime = 0
                    if currentRole == "Owner" and Config.Lobby.AutoStartOnJoin and statusVal == 1 then
                        local startRemote = currentMatch:FindFirstChild("Start")
                        local opponent = currentMatch:FindFirstChild("Opponent")

                        if startRemote and startRemote:IsA("RemoteFunction") then
                            if Config.Lobby.AccessType == 3 then
                                pcall(function() startRemote:InvokeServer() end)
                            elseif opponent and opponent.Value then
                                pcall(function() startRemote:InvokeServer() end)
                            end
                        end
                    end
                end
            else
                Config.Lobby.FinishedStatusTime = 0
                if Config.Lobby.AutoCreate or Config.Lobby.SkipResults then
                    LobbyCore.HandleResultsScreen()
                end

                if Config.Lobby.AutoCreate and (os.clock() - Config.Lobby.LastCreateAttempt > 5.0) then
                    if not State.CurrentMatch and not State.ActiveArrowGui then
                        LobbyCore.RequestCreateMatch()
                    end
                end
            end
        end
    end)
end

-- ====================================================================
-- [12] METATABLE HOOK & WATCHDOG
-- ====================================================================
local function InstallMetatableHook()
    if not hookmetamethod then return end

    pcall(function()
        local oldIndex
        oldIndex = hookmetamethod(game, "__index", newcclosure(function(self, key)
            if typeof(self) == "Instance" and typeof(key) == "string" then
                if key == "Participants" then
                    local p = oldIndex(self, "Parent")
                    if p and typeof(p) == "Instance" and oldIndex(p, "Name") == "Matches" then
                        local real = oldIndex(self, "FindFirstChild")(self, "Participants")
                        if real then return real end
                    end
                elseif key == "RoundEvent" then
                    local p = oldIndex(self, "Parent")
                    if p and typeof(p) == "Instance" and oldIndex(p, "Name") == "Matches" then
                        local real = oldIndex(self, "FindFirstChild")(self, "RoundEvent")
                        if real then return real end
                        return SafeDummies.RemoteEvent
                    end
                end
            end
            return oldIndex(self, key)
        end))

        local oldNamecall
        oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
            local method = getnamecallmethod()

            if (method == "FireServer" or method == "fireServer") and typeof(self) == "Instance" then
                local selfName = pcall(function() return self.Name end) and self.Name
                if selfName == "RoundEvent" then
                    State.RealRoundEvent = self
                    local parent = pcall(function() return self.Parent end) and self.Parent
                    if parent then State.CurrentMatch = parent end

                    local eventId = select(1, ...)

                    if eventId == RoundEvents.StatsUpdate or eventId == 9 or eventId == "StatsUpdate" then
                        local gameStatsTable = select(2, ...)
                        if type(gameStatsTable) == "table" and rawget(gameStatsTable, "Score") and rawget(gameStatsTable, "Judgements") then
                            State.MemoryStatsTable = gameStatsTable
                        end

                        if Config.Spoofer.Enabled then
                            local tbl = select(2, ...)
                            if type(tbl) == "table" then
                                if not State.OriginalStatsBackup then
                                    local sSick, sGood, sBad, sOk = 0, 0, 0, 0
                                    if type(tbl.Judgements) == "table" then
                                        sSick = tonumber(tbl.Judgements.Sick) or 0
                                        sGood = tonumber(tbl.Judgements.Good) or 0
                                        sBad = tonumber(tbl.Judgements.Bad) or 0
                                        sOk = tonumber(tbl.Judgements.Ok) or 0
                                    end

                                    State.OriginalStatsBackup = {
                                        Score = tonumber(tbl.Score) or 0,
                                        Accuracy = tonumber(tbl.Accuracy) or 0,
                                        Misses = tonumber(tbl.Misses) or 0,
                                        Combo = tonumber(tbl.Combo) or 0,
                                        BestCombo = tonumber(tbl.BestCombo) or 0,
                                        Judgements = {
                                            Sick = sSick,
                                            Good = sGood,
                                            Bad = sBad,
                                            Ok = sOk
                                        }
                                    }
                                end

                                local payload = SpooferCore.BuildPayload(tbl)

                                if Config.Spoofer.SpoofScore then
                                    tbl.Score = payload.Score
                                end
                                if Config.Spoofer.SpoofAccuracy then
                                    tbl.Accuracy = payload.Accuracy
                                end
                                if Config.Spoofer.SpoofMisses then
                                    tbl.Misses = payload.Misses
                                end
                                if Config.Spoofer.SpoofCombo then
                                    tbl.Combo = payload.Combo
                                    tbl.BestCombo = payload.BestCombo
                                end
                                if Config.Spoofer.SpoofAccuracy or Config.Spoofer.SpoofJudgements or Config.Spoofer.SpoofMisses then
                                    if type(tbl.AccuracyInfo) == "table" then
                                        tbl.AccuracyInfo[1] = payload.AccuracyInfo[1]
                                        tbl.AccuracyInfo[2] = payload.AccuracyInfo[2]
                                    end
                                end
                                if Config.Spoofer.SpoofJudgements then
                                    if type(tbl.Judgements) == "table" then
                                        tbl.Judgements.Sick = payload.Judgements.Sick
                                        tbl.Judgements.Good = payload.Judgements.Good
                                        tbl.Judgements.Bad = payload.Judgements.Bad
                                        tbl.Judgements.Ok = payload.Judgements.Ok
                                    end
                                end
                            end
                        end
                    elseif eventId == RoundEvents.FinishedSong or eventId == 10 or eventId == "FinishedSong" then
                        task.defer(function()
                            RecordsManager.RecordCurrentMatch()
                        end)
                    end

                    if Config.Spoofer.GodMode and (eventId == RoundEvents.Died or eventId == 12 or eventId == "Died") then
                        return nil
                    end

                    if Config.Spoofer.AlwaysSick and (eventId == RoundEvents.KeyPressed or eventId == 7 or eventId == "KeyPressed") then
                        local args = {...}
                        args[4] = true
                        args[5] = "Sick"
                        args[6] = false
                        if setnamecallmethod then setnamecallmethod(method) end
                        return oldNamecall(self, unpack(args))
                    end
                end
            end

            if setnamecallmethod then setnamecallmethod(method) end
            return oldNamecall(self, ...)
        end))
    end)

    task.spawn(function()
        while task.wait(1.5) do
            local pGui = player:FindFirstChild("PlayerGui")
            if pGui then
                for _, desc in ipairs(pGui:GetChildren()) do
                    if desc:IsA("ScreenGui") then
                        local bt = desc:FindFirstChild("BlackTransition")
                        if bt and bt:IsA("GuiObject") then
                            local spawnTime = bt:GetAttribute("SpawnCheckTime")
                            if not spawnTime then
                                bt:SetAttribute("SpawnCheckTime", os.clock())
                            elseif os.clock() - spawnTime > 2.5 then
                                Services.TweenService:Create(bt, tw(0.3), {BackgroundTransparency = 1}):Play()
                                task.delay(0.35, function() pcall(function() bt:Destroy() end) end)
                            end
                        end
                    end
                end
            end
        end
    end)
end

-- ====================================================================
-- [13] AUTOPLAYER CORE
-- ====================================================================
local AutoplayerCore = {}
State.AutoplayerCore = AutoplayerCore

local function GetEngineNoteSpeed()
    local options = _G.PlayerData and _G.PlayerData.Options
    local spd = options and tonumber(options.NoteSpeed) or 1
    return (1 + spd) * 0.5
end

function AutoplayerCore.ProcessPlayerSide(sideFrame, keyCount)
    if not sideFrame or not Config.Autoplayer.Enabled then return end

    local receptorContainer = sideFrame:FindFirstChild("MainArrowContainer") or sideFrame:FindFirstChild("FakeContainer")
    local notesContainer = sideFrame:FindFirstChild("Notes")
    local longNotesContainer = sideFrame:FindFirstChild("LongNotes")

    if not receptorContainer or not notesContainer then return end

    local options = _G.PlayerData and _G.PlayerData.Options
    local isDownScroll = options and options.DownScroll or false
    local noteSpeed = GetEngineNoteSpeed()
    local laneList = KeyMappings.Lanes[keyCount] or KeyMappings.Lanes[4]

    local manualOffset = (Config.Autoplayer.HitOffsetMs / 1000) * noteSpeed
    local exactSickLimit = ((Config.Autoplayer.SickLead / 1000) * noteSpeed) + manualOffset
    local targetScale = isDownScroll and 1.0 or 0.0

    local isTrickySong = (State.CurrentSongCategory == "Tricky") or (State.CurrentSongName and (State.CurrentSongName:find("Expurgation") or State.CurrentSongName:find("Hellclown")))

    for _, laneName in ipairs(laneList) do
        local laneFolder = notesContainer:FindFirstChild(laneName)
        local longLaneFolder = longNotesContainer and longNotesContainer:FindFirstChild(laneName)
        local receptor = receptorContainer:FindFirstChild(laneName)

        if laneFolder and receptor and receptor:IsA("GuiObject") then
            local bestNote = nil
            local bestDist = 9999

            local laneChildren = laneFolder:GetChildren()
            for i = 1, #laneChildren do
                local note = laneChildren[i]
                local spawnId = note.Name

                if note:IsA("GuiObject") and not State.TrackedNoteIds[spawnId] and note.Visible and note.Parent == laneFolder then
                    if Config.Mechanics.Enabled and Config.Mechanics.AntiHellNotes and isTrickySong then
                        if note:GetAttribute("CustomNote") or note:GetAttribute("NoteType") == "a1" then
                            State.TrackedNoteIds[spawnId] = true
                            continue
                        end
                    end

                    local currScale = note.Position.Y.Scale
                    local prevScale = State.NotePrevScales[spawnId] or currScale
                    local scaleDist = math.abs(targetScale - currScale)
                    local isSickHit = false

                    if scaleDist <= exactSickLimit then
                        isSickHit = true
                    elseif Config.Autoplayer.LagCompensation then
                        if isDownScroll and (prevScale < 1.0 and currScale >= 0.96) then
                            isSickHit = true
                        elseif (not isDownScroll) and (prevScale > 0.0 and currScale <= 0.04) then
                            isSickHit = true
                        end
                    end

                    State.NotePrevScales[spawnId] = currScale

                    if isSickHit and scaleDist < bestDist then
                        bestDist = scaleDist
                        bestNote = note
                    end
                end
            end

            if bestNote then
                local spawnId = bestNote.Name
                State.TrackedNoteIds[spawnId] = true

                local key = InputCore.GetKeyForLane(keyCount, laneName)
                local longBody = longLaneFolder and longLaneFolder:FindFirstChild(spawnId)

                if longBody and Config.Autoplayer.AutoHoldLongNotes and longBody:IsA("GuiObject") then
                    local tailDuration = (longBody.Size.Y.Scale / math.max(0.1, noteSpeed))
                    InputCore.Hold(laneName, key, tailDuration)
                else
                    InputCore.Tap(laneName, key, Config.Autoplayer.TapHoldMs or 45)
                end
            end
        end
    end
end

-- ====================================================================
-- [14] AUTO-MECHANICS RUNNER
-- ====================================================================
task.spawn(function()
    local ok, APIMod = pcall(require, Services.ReplicatedStorage.Modules.ModCharts.API)
    if ok and APIMod and type(APIMod) == "table" then
        local oldEndMatch = APIMod.endMatch
        APIMod.endMatch = function(...)
            if Config.Spoofer.GodMode then
                return
            end
            return oldEndMatch(...)
        end
    end
end)

local function ReadUnownWordFromUI(monoUI)
    local charsFrame = monoUI:FindFirstChild("Characters")
    if not charsFrame then return nil end

    local letters = {}
    for _, child in ipairs(charsFrame:GetChildren()) do
        if child:IsA("ImageLabel") and child.Name ~= "UIListLayout" then
            table.insert(letters, child)
        end
    end

    table.sort(letters, function(a, b)
        return a.LayoutOrder < b.LayoutOrder
    end)

    local rawWord = ""
    for _, img in ipairs(letters) do
        rawWord = rawWord .. ResolveUnownLetter(img)
    end

    if rawWord ~= "" then
        return FindBestUnownMatch(rawWord)
    end
    return nil
end

local function CheckPendulum()
    if not Config.Mechanics.AutoPendulum then return end
    local pGui = player:FindFirstChild("PlayerGui")
    if not pGui then return end

    local pendulum = (State.ActiveArrowGui and State.ActiveArrowGui:FindFirstChild("Pendulum", true)) or pGui:FindFirstChild("Pendulum", true)
    if pendulum and pendulum:IsA("ImageLabel") and pendulum.Visible then
        local rot = math.abs(pendulum.Rotation)
        local now = os.clock()
        if rot <= 7 and (now - State.LastPendulumTap > 0.40) then
            State.LastPendulumTap = now
            TriggerMechanicInput("Pendulum", Enum.KeyCode.Space)
        end
    end
end

local function CheckFrostbite()
    if not Config.Mechanics.AutoFrostbite or not State.ActiveArrowGui then return end
    local thermo = State.CachedThermo or State.ActiveArrowGui:FindFirstChild("Thermometer", true)
    if thermo then
        State.CachedThermo = thermo
        local bar = thermo:FindFirstChild("Bar")
        local progress = bar and bar:FindFirstChild("Progress")
        local now = os.clock()
        if progress and progress:IsA("GuiObject") and progress.Size.Y.Scale >= 0.35 and (now - State.LastWarmupTime > 0.8) then
            State.LastWarmupTime = now
            TriggerMechanicInput("Typhlosion", Enum.KeyCode.Space)
        end
    end
end

local function CheckUnown()
    if not Config.Mechanics.AutoUnown then return end
    local pGui = player:FindFirstChild("PlayerGui")
    if not pGui then return end

    local monoUI = pGui:FindFirstChild("MonoUI", true)
    if not monoUI or not monoUI:IsA("Frame") or State.HandledUnown[monoUI] then return end

    State.HandledUnown[monoUI] = true

    task.spawn(function()
        task.wait(0.08)
        if not monoUI.Parent then return end

        local secretWord = nil
        local targetBtn = nil
        local choices = monoUI:FindFirstChild("Choices")

        if choices and getconnections and getupvalues then
            for _, btnName in ipairs({"A", "B", "C", "D"}) do
                local btn = choices:FindFirstChild(btnName)
                if btn and btn:IsA("TextButton") then
                    for _, c in ipairs(getconnections(btn.MouseButton1Click)) do
                        if c.Function then
                            local ok, uvs = pcall(getupvalues, c.Function)
                            if ok and type(uvs) == "table" then
                                if uvs[3] and type(uvs[3]) == "string" and #uvs[3] >= 2 then
                                    secretWord = uvs[3]
                                    if uvs[2] == uvs[3] then
                                        targetBtn = btn
                                    end
                                    break
                                end
                            end
                        end
                    end
                end
                if targetBtn then break end
            end
        end

        if not isMobile and not secretWord and getconnections and getupvalues then
            for _, conn in ipairs(getconnections(Services.UserInputService.InputBegan)) do
                local fn = conn.Function
                if fn then
                    local ok, uvs = pcall(getupvalues, fn)
                    if ok and type(uvs) == "table" then
                        for _, uv in pairs(uvs) do
                            if type(uv) == "string" and #uv >= 2 then
                                for _, dictWord in ipairs(UnownDictionary) do
                                    if uv == dictWord then
                                        secretWord = uv
                                        break
                                    end
                                end
                            end
                            if secretWord then break end
                        end
                    end
                end
                if secretWord then break end
            end
        end

        if not secretWord then
            secretWord = ReadUnownWordFromUI(monoUI)
        end

        if not secretWord or secretWord == "" then return end

        if choices and choices.Visible then
            if not targetBtn then
                for _, btnName in ipairs({"A", "B", "C", "D"}) do
                    local btn = choices:FindFirstChild(btnName)
                    local msg = btn and btn:FindFirstChild("Message")
                    if msg and cleanStr(msg.Text) == cleanStr(secretWord) then
                        targetBtn = btn
                        break
                    end
                end
            end

            if targetBtn then
                task.wait(0.05)
                if firesignal then
                    pcall(function() firesignal(targetBtn.MouseButton1Down) end)
                    pcall(function() firesignal(targetBtn.MouseButton1Click) end)
                    pcall(function() firesignal(targetBtn.Activated) end)
                end
                if getconnections then
                    for _, c in ipairs(getconnections(targetBtn.MouseButton1Down)) do pcall(function() c:Fire() end) end
                    for _, c in ipairs(getconnections(targetBtn.MouseButton1Click)) do pcall(function() c:Fire() end) end
                    for _, c in ipairs(getconnections(targetBtn.Activated)) do pcall(function() c:Fire() end) end
                end
            end
            return
        end

        if not isMobile then
            task.wait(0.05)
            for i = 1, #secretWord do
                if not monoUI.Parent then break end
                local ch = secretWord:sub(i, i)

                if ch ~= " " then
                    local kc = Enum.KeyCode[ch]
                    if ch == "!" then 
                        kc = Enum.KeyCode.One 
                    elseif ch == "?" then 
                        kc = Enum.KeyCode.Slash 
                    end

                    if kc then
                        if VirtualInputManager then
                            pcall(function()
                                VirtualInputManager:SendKeyEvent(true, kc, false, game)
                                task.wait(0.02)
                                VirtualInputManager:SendKeyEvent(false, kc, false, game)
                            end)
                        elseif keypress and keyrelease then
                            pcall(function()
                                keypress(kc.Value)
                                task.wait(0.02)
                                keyrelease(kc.Value)
                            end)
                        else
                            InputCore.Tap("UnownKey", kc, 35)
                        end
                        task.wait(0.045)
                    end
                end
            end
        end
    end)
end

local MechanicsCore = {}

function MechanicsCore.ProcessTick()
    if not Config.Mechanics.Enabled or not State.CurrentMatch then return end

    CheckQTSaw()
    CheckPendulum()
    CheckFrostbite()
    CheckUnown()
end

-- ====================================================================
-- [15] LOCALIZATION
-- ====================================================================
local states = { language = "English" }

local LOCALIZATION = {
    English = {
        Tab_Main = "AUTOPLAYER", Tab_Mechanics = "MECHANICS", Tab_Spoofer = "SPOOFER", Tab_Lobby = "LOBBY", Tab_Records = "RECORDS", Tab_Settings = "SETTINGS",
        titleAlert = "ALERT", titleWarning = "WARNING", titleSuccess = "SUCCESS", titleInfo = "NOTIFICATION",
        div_engine = "AUTOPLAYER ENGINE", div_timing = "TIMING & OFFSETS", div_spoofer = "SPOOFER CONTROLLER",
        div_score = "SCORE & COMBO", div_judgements = "JUDGEMENTS", div_network = "NETWORK ACTIONS",
        div_lobby_auto = "LOBBY AUTOMATION", div_win_rules = "SIDE & WIN CONDITIONS", div_modifiers = "MATCH MODIFIERS",
        div_language = "LANGUAGE", div_profiles = "CONFIG PROFILES",
        div_mechanics = "AUTO-MECHANICS MODULE",
        div_records_overview = "MAP RECORDS (MMMHHH)",
        div_comparison = "PERFORMANCE COMPARISON",
        autoplayer_title = "Autoplayer", autoplayer_desc = "Accurate arrow-keys execution",
        autohold_title = "Auto-Hold Long Notes", autohold_desc = "Holds sustain tails accurately",
        lagcomp_title = "Lag Compensation", lagcomp_desc = "Prevents drops during frame drops",
        sicklead_title = "Sick Window", hitoffset_title = "Hit Offset", taphold_title = "Tap Duration",
        mech_master_title = "Auto-Mechanics Master", mech_master_desc = "Automatically solves all song mechanics",
        mech_hellnotes_title = "Anti-Death Notes", mech_hellnotes_desc = "Skips deadly notes in Tricky Hellclown/Expurgation",
        mech_pendulum_title = "Auto-Pendulum Solver", mech_pendulum_desc = "Times pendulum swings in Safety Lullaby / Lost Cause",
        mech_unown_title = "Auto-Unown Solver", mech_unown_desc = "Instantly types or picks correct Unown word",
        mech_dodge_title = "Auto-Dodge (Saw Attack)", mech_dodge_desc = "Dodges fatal saw attacks in QT Termination",
        mech_frostbite_title = "Auto-Warmup (Frostbite)", mech_frostbite_desc = "Maintains temperature and uses Typhlosion",
        spoofer_title = "Spoofer Enabled", spoofer_desc = "Instant stats injection & revert",
        automax_title = "Auto Max Score", automax_desc = "Calculate exact chart max score",
        godmode_title = "GodMode (Anti-Death)", godmode_desc = "Blocks Died packet (ID 12)",
        alwayssick_title = "Always Sick Packets", alwayssick_desc = "Force Sick on key press",
        spoof_score_title = "Spoof Score", spoof_score_desc = "Override score with spoofed value (off = real)",
        spoof_acc_title = "Spoof Accuracy", spoof_acc_desc = "Override accuracy % with spoofed value (off = real)",
        spoof_combo_title = "Spoof Combo", spoof_combo_desc = "Override combo with spoofed value (off = real)",
        spoof_misses_title = "Spoof Misses", spoof_misses_desc = "Override misses with spoofed value (off = real)",
        spoof_judgements_title = "Spoof Judgements", spoof_judgements_desc = "Override judgements with spoofed values (off = real)",
        score_title = "Score", accuracy_title = "Accuracy %", combo_title = "Combo",
        sicks_title = "Sicks", goods_title = "Goods", bads_title = "Bads", oks_title = "Oks", misses_title = "Misses",
        btn_broadcast = "Broadcast to Server",
        autocreate_title = "Auto Create Lobby", autocreate_desc = "Automatically recreates lobby when free",
        autostart_title = "Auto Start on Join", autostart_desc = "Starts match immediately when player enters",
        skipresults_title = "Auto-Skip Results Screen", skipresults_desc = "Instantly skips match results to restart lobby",
        btn_create_now = "Create Lobby Now",
        lobby_side = "Our Side", lobby_win = "Win Condition", lobby_access = "Match Access",
        lobby_acc_mode = "Judgement Mode", lobby_modcharts = "Modcharts & Mechanics", lobby_modcharts_desc = "Enable complex chart mechanics",
        records_btn_recent = "🕒 Open Recent Result",
        records_search_placeholder = "Search saved map...",
        records_div_songs = "SAVED SONGS (A-Z)",
        records_btn_back = "← Back to Song List",
        records_compare_target = "Benchmark",
        records_target_score = "Best Score", records_target_acc = "Best Accuracy", records_target_misses = "Least Misses", records_target_prev_best = "Previous Best",
        records_recent_title = "Recent Run", records_benchmark_title = "Best Benchmark",
        records_current_best_title = "Current Best", records_prev_best_title = "Previous Best",
        records_no_prev_best_data = "No previous record logged yet. Break this record to enable comparison!",
        records_no_data = "No records logged yet. Play any match without cheats to save!",
        records_no_recent = "No recent match found!",
        records_btn_copy_json = "Copy MMMHHH JSON", records_btn_delete = "Delete Record",
        records_new_record = "New record in category (%s)!",
        records_cat_score = "Score", records_cat_acc = "Accuracy", records_cat_misses = "Misses",
        records_cheat_detected = "Result not saved: cheat functions active!",
        records_msg_copied = "JSON copied to clipboard!",
        records_msg_deleted = "Deleted record: ",
        langBtn = "Language: English", tipToggle = "Tip: Press F1 or tap Icon to Toggle",
        btnLoad = "Load", btnDel = "Del", btnSave = "Save",
        msgLoaded = "Loaded: ", msgSaved = "Saved: ", msgDeleted = "Deleted: ",
        creator_found_title = "CREATOR DETECTED",
        creator_found_msg = "btw you on the server with creator of script, say hi to him:>"
    },
    Russian = {
        Tab_Main = "АВТОПЛЕЕР", Tab_Mechanics = "МЕХАНИКИ", Tab_Spoofer = "СПУФЕР", Tab_Lobby = "ЛОББИ", Tab_Records = "РЕКОРДЫ", Tab_Settings = "НАСТРОЙКИ",
        titleAlert = "ТРЕВОГА", titleWarning = "ВНИМАНИЕ", titleSuccess = "УСПЕХ", titleInfo = "ИНФОРМАЦИЯ",
        div_engine = "ДВИЖОК АВТОПЛЕЕРА", div_timing = "ТАЙМИНГИ И ОФФСЕТЫ", div_spoofer = "УПРАВЛЕНИЕ СПУФЕРОМ",
        div_score = "ОЧКИ И КОМБО", div_judgements = "СУЖДЕНИЯ", div_network = "СЕТЕВЫЕ ДЕЙСТВИЯ",
        div_lobby_auto = "АВТОМАТИЗАЦИЯ ЛОББИ", div_win_rules = "СТОРОНА И УСЛОВИЯ ПОБЕДЫ", div_modifiers = "МОДИФИКАТОРЫ МАТЧА",
        div_language = "ЯЗЫК", div_profiles = "ПРОФИЛИ КОНФИГА",
        div_mechanics = "МОДУЛЬ АВТОМЕХАНИК",
        div_records_overview = "РЕКОРДЫ КАРТ (MMMHHH)",
        div_comparison = "СРАВНЕНИЕ РЕЗУЛЬТАТОВ",
        autoplayer_title = "Автоплеер", autoplayer_desc = "Идеальное попадание стрелками без DFJK",
        autohold_title = "Авто-зажим Long-нот", autohold_desc = "Держит ноты ровно до конца хвоста",
        lagcomp_title = "Компенсация лагов", lagcomp_desc = "Предотвращает пропуски при просадках FPS",
        sicklead_title = "Тайминг Sick", hitoffset_title = "Оффсет удара", taphold_title = "Длительность тапа",
        mech_master_title = "Авто-решение механик", mech_master_desc = "Главный переключатель авто-механик",
        mech_hellnotes_title = "Игнор смертельных нот", mech_hellnotes_desc = "Пропускает опасные ноты в Tricky (Hellclown/Expurgation)",
        mech_pendulum_title = "Авто-маятник Hypno", mech_pendulum_desc = "Точно прожимает маятник в Safety Lullaby / Lost Cause",
        mech_unown_title = "Авто-ввод Аноунов", mech_unown_desc = "Печатает или нажимает буквы в Monochrome / Missingno",
        mech_dodge_title = "Авто-уклонение (Пила)", mech_dodge_desc = "Уклоняется от смертельных ударов в QT Termination",
        mech_frostbite_title = "Авто-согрев (Frostbite)", mech_frostbite_desc = "Держит тепло и использует покемона вовремя",
        spoofer_title = "Включить спуфер", spoofer_desc = "Мгновенное применение и откат",
        automax_title = "Авто макс. счёт", automax_desc = "Точный расчёт очков под чарт",
        godmode_title = "Бессмертие (GodMode)", godmode_desc = "Блокирует отправку пакета смерти",
        alwayssick_title = "Всегда Sick в пакетах", alwayssick_desc = "Принудительный Sick при нажатиях",
        spoof_score_title = "Спуф счёта", spoof_score_desc = "Заменять счёт на кастомный (выкл = реальный)",
        spoof_acc_title = "Спуф точности", spoof_acc_desc = "Заменять точность на кастомную (выкл = реальная)",
        spoof_combo_title = "Спуф комбо", spoof_combo_desc = "Заменять комбо на кастомное (выкл = реальное)",
        spoof_misses_title = "Спуф промахов", spoof_misses_desc = "Заменять промахи на кастомные (выкл = реальные)",
        spoof_judgements_title = "Спуф оценок", spoof_judgements_desc = "Заменять оценки на кастомные (выкл = реальные)",
        score_title = "Счёт", accuracy_title = "Точность %", combo_title = "Комбо",
        sicks_title = "Sicks (Идеально)", goods_title = "Goods (Хорошо)", bads_title = "Bads (Плохо)", oks_title = "Oks (Нормально)", misses_title = "Misses (Промахи)",
        btn_broadcast = "Отправить на Сервер",
        autocreate_title = "Авто-создание лобби", autocreate_desc = "Постоянно создаёт лобби при выходе в меню",
        autostart_title = "Авто-старт при входе", autostart_desc = "Запускает матч как только зашел соперник",
        skipresults_title = "Пропуск экрана итогов", skipresults_desc = "Сразу закрывает итоги матча для авто-лобби",
        btn_create_now = "Создать лобби сейчас",
        lobby_side = "Наша сторона", lobby_win = "Условие победы", lobby_access = "Доступ лобби",
        lobby_acc_mode = "Режим судейства", lobby_modcharts = "Модчарты и механики", lobby_modcharts_desc = "Включает карты с атаками и анимациями",
        records_btn_recent = "🕒 Открыть недавний результат",
        records_search_placeholder = "Поиск сохраненной карты...",
        records_div_songs = "СОХРАНЕННЫЕ ПЕСНИ (А-Я)",
        records_btn_back = "← Назад к списку карт",
        records_compare_target = "Эталон сравнения",
        records_target_score = "Лучший Счёт", records_target_acc = "Лучшая Точность", records_target_misses = "Мин. Промахов", records_target_prev_best = "Прошлый Лучший",
        records_recent_title = "Последняя игра", records_benchmark_title = "Выбранный эталон",
        records_current_best_title = "Текущий Рекорд", records_prev_best_title = "Прошлый Рекорд",
        records_no_prev_best_data = "Прошлый рекорд отсутствует. Побейте этот результат для сравнения!",
        records_no_data = "Нет записей. Сыграйте любую песню честно для сохранения!",
        records_no_recent = "Недавних игр не найдено!",
        records_btn_copy_json = "Скопировать JSON в буфер", records_btn_delete = "Удалить запись",
        records_new_record = "Новый рекорд в категории (%s)!",
        records_cat_score = "Счёт", records_cat_acc = "Аккуратность", records_cat_misses = "Промахи",
        records_cheat_detected = "Результат не сохранён: включены читерские функции!",
        records_msg_copied = "JSON скопирован в буфер обмена!",
        records_msg_deleted = "Удалена запись: ",
        langBtn = "Язык: Русский", tipToggle = "Подсказка: Нажми F1 или иконку для меню",
        btnLoad = "Загр", btnDel = "Удал", btnSave = "Сохр",
        creator_found_title = "СОЗДАТЕЛЬ НА СЕРВЕРЕ",
        creator_found_msg = "кстати, ты на одном сервере с создателем скрипта, передай ему привет :>"
    }
}

local I18N_REGISTRY = {}

getText = function(key)
    local lang = states.language or "English"
    return (LOCALIZATION[lang] and LOCALIZATION[lang][key]) or (LOCALIZATION.English and LOCALIZATION.English[key]) or key
end

local function registerI18N(instance, property, key, formatter)
    table.insert(I18N_REGISTRY, {
        instance = instance,
        property = property,
        key = key,
        formatter = formatter
    })
    if formatter then
        instance[property] = formatter(getText(key))
    else
        instance[property] = getText(key)
    end
end

local function updateAllTranslations()
    for _, item in ipairs(I18N_REGISTRY) do
        if item.instance and item.instance.Parent then
            local translated = getText(item.key)
            if item.formatter then
                item.instance[item.property] = item.formatter(translated)
            else
                item.instance[item.property] = translated
            end
        end
    end
end

-- ====================================================================
-- [16] UI UTILITIES
-- ====================================================================
local function create(className, properties, children)
    local obj = Instance.new(className)
    for k, v in pairs(properties or {}) do obj[k] = v end
    if children then for _, child in ipairs(children) do child.Parent = obj end end
    return obj
end

local function cCorner(r, p) return create("UICorner", {CornerRadius = ud(0, r or 8), Parent = p}) end
local function cStroke(c, t, p) return create("UIStroke", {Color = c or MonoTheme.CardBorder, Thickness = t or 1, Parent = p}) end

local function getGuiParent()
    local s, h = pcall(function() 
        local hui = gethui and gethui()
        if hui then
            local t = Instance.new("Folder", hui)
            t:Destroy()
            return hui
        end
    end)
    if s and h then return h end
    
    local s2, cg = pcall(function()
        local CoreGui = Services.CoreGui
        local t = Instance.new("Folder", CoreGui)
        t:Destroy()
        return CoreGui
    end)
    if s2 and cg then return cg end
    
    return player:WaitForChild("PlayerGui", 10) or player:FindFirstChild("PlayerGui")
end

local function getRealPing()
    local ping = 0
    pcall(function() ping = math.floor(Services.Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
    if ping <= 0 then pcall(function() local p = player:GetNetworkPing() if p then ping = math.floor(p * 1000) end end) end
    if ping <= 0 then pcall(function() ping = math.floor(Services.Stats.PerformanceStats.Ping:GetValue()) end) end
    return math.max(1, ping)
end

local NotificationGui = create("ScreenGui", {
    Name = "HubNotifications_Monochrome",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    Parent = getGuiParent()
})

local activeToastList = {}

showNotification = function(message, nType, title, duration)
    if not message or message == "" then return end
    task.defer(function()
        duration = duration or 3.5
        local cardWidth = 300
        local cardHeight = 56

        if #activeToastList >= 5 then
            local oldest = activeToastList[1]
            if oldest and oldest.dismiss then oldest.dismiss() end
        end

        local spawnY = 20 + #activeToastList * (cardHeight + 8)
        local frame = create("Frame", {
            Size = ud2(0, cardWidth, 0, cardHeight),
            Position = ud2(1, 40, 0, spawnY),
            BackgroundColor3 = MonoTheme.Background,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = NotificationGui
        }, {
            cCorner(8),
            cStroke(MonoTheme.CardBorderLight, 1),
            create("Frame", {
                Name = "Accent",
                Size = ud2(0, 3, 1, 0),
                BackgroundColor3 = (nType == "Warning" and MonoTheme.Negative) or MonoTheme.Active,
                BorderSizePixel = 0
            }),
            create("TextLabel", {
                Text = tostring(title or getText("titleInfo")),
                Size = ud2(1, -16, 0, 16),
                Position = ud2(0, 12, 0, 6),
                BackgroundTransparency = 1,
                TextColor3 = MonoTheme.Text,
                Font = Enum.Font.GothamBold,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left
            }),
            create("TextLabel", {
                Text = tostring(message),
                Size = ud2(1, -16, 0, 28),
                Position = ud2(0, 12, 0, 22),
                BackgroundTransparency = 1,
                TextColor3 = MonoTheme.TextDark,
                Font = Enum.Font.GothamMedium,
                TextSize = 10,
                TextWrapped = true,
                TextXAlignment = Enum.TextXAlignment.Left
            })
        })

        local isDismissed = false
        local notifyData = { frame = frame }

        local function dismissToast()
            if isDismissed then return end
            isDismissed = true
            local exit = Services.TweenService:Create(frame, tw(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                Position = ud2(1, 40, 0, frame.Position.Y.Offset),
                BackgroundTransparency = 1
            })
            exit:Play()
            exit.Completed:Wait()
            for i, item in ipairs(activeToastList) do
                if item == notifyData then table.remove(activeToastList, i) break end
            end
            frame:Destroy()
        end
        notifyData.dismiss = dismissToast
        table.insert(activeToastList, notifyData)

        Services.TweenService:Create(frame, tw(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Position = ud2(1, -(cardWidth + 20), 0, spawnY)
        }):Play()

        task.delay(duration, dismissToast)
    end)
end

local function makeDraggable(gui, target)
    target = target or gui
    local dragging, dragInput, dragStart, startPos
    gui.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = input.Position; startPos = target.Position
        end
    end)
    Services.UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            if dragging then dragging = false end
        end
    end)
    gui.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
    end)
    Services.UserInputService.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            local delta = input.Position - dragStart
            target.Position = ud2(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

-- ====================================================================
-- [17] REGISTER-SAFE UI CONTROLS BUILDER
-- ====================================================================
local function createDivider(parent, textKey)
    local lbl = create("TextLabel", {
        Size = ud2(0.98, 0, 0, 18), BackgroundTransparency = 1,
        TextColor3 = MonoTheme.TextDark, Font = Enum.Font.GothamBold, TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Center, Parent = parent, ZIndex = 7
    })
    registerI18N(lbl, "Text", textKey, function(txt)
        return "— " .. string.upper(txt) .. " —"
    end)
    return lbl
end

local function createToggle(parent, titleKey, descKey, initial, cb)
    local frame = create("Frame", {
        Size = ud2(0.98, 0, 0, 46),
        BackgroundColor3 = MonoTheme.CardBg,
        Parent = parent,
        ZIndex = 7
    }, { cCorner(10), cStroke(MonoTheme.CardBorder, 1) })

    local lblTitle = create("TextLabel", {
        Size = ud2(0.72, 0, 0, 18), Position = ud2(0, 12, 0, 6),
        BackgroundTransparency = 1, TextColor3 = MonoTheme.Text,
        Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, Parent = frame, ZIndex = 8
    })
    registerI18N(lblTitle, "Text", titleKey)

    local lblDesc = create("TextLabel", {
        Size = ud2(0.72, 0, 0, 14), Position = ud2(0, 12, 0, 24),
        BackgroundTransparency = 1, TextColor3 = MonoTheme.TextDark,
        Font = Enum.Font.Gotham, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left, Parent = frame, ZIndex = 8
    })
    registerI18N(lblDesc, "Text", descKey)

    local switch = create("TextButton", {
        Size = ud2(0, 44, 0, 22), Position = ud2(1, -54, 0.5, -11),
        BackgroundColor3 = initial and MonoTheme.SwitchOn or MonoTheme.SwitchOff,
        Text = "", AutoButtonColor = false, Parent = frame, ZIndex = 8
    }, {
        create("UICorner", {CornerRadius = ud(1, 0)}),
        cStroke(initial and MonoTheme.Active or MonoTheme.CardBorderLight, 1)
    })

    local knob = create("Frame", {
        Size = ud2(0, 16, 0, 16),
        Position = initial and ud2(1, -19, 0.5, -8) or ud2(0, 3, 0.5, -8),
        BackgroundColor3 = initial and MonoTheme.KnobOn or MonoTheme.KnobOff,
        BorderSizePixel = 0, Parent = switch, ZIndex = 9
    }, { create("UICorner", {CornerRadius = ud(1, 0)}) })

    local cur = initial
    switch.MouseButton1Click:Connect(function()
        cur = not cur
        Services.TweenService:Create(switch, tw(0.18), {
            BackgroundColor3 = cur and MonoTheme.SwitchOn or MonoTheme.SwitchOff
        }):Play()
        if switch:FindFirstChildOfClass("UIStroke") then
            switch.UIStroke.Color = cur and MonoTheme.Active or MonoTheme.CardBorderLight
        end
        Services.TweenService:Create(knob, tw(0.18), {
            Position = cur and ud2(1, -19, 0.5, -8) or ud2(0, 3, 0.5, -8),
            BackgroundColor3 = cur and MonoTheme.KnobOn or MonoTheme.KnobOff
        }):Play()
        if cb then cb(cur) end
    end)
end

local function createSlider(parent, titleKey, minVal, maxVal, defaultVal, unit, cb)
    local cont = create("Frame", {
        Size = ud2(0.98, 0, 0, 46), BackgroundColor3 = MonoTheme.CardBg,
        Parent = parent, ZIndex = 7
    }, {cCorner(10), cStroke(MonoTheme.CardBorder, 1)})

    local lblTitle = create("TextLabel", {
        Size = ud2(0.65, 0, 0, 18), Position = ud2(0, 12, 0, 5),
        BackgroundTransparency = 1, TextColor3 = MonoTheme.Text,
        Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, Parent = cont, ZIndex = 8
    })
    registerI18N(lblTitle, "Text", titleKey)

    local valBadge = create("TextLabel", {
        Size = ud2(0.3, 0, 0, 18), Position = ud2(0.7, -12, 0, 5),
        BackgroundTransparency = 1, Text = string.format("%d%s", defaultVal, unit or ""),
        TextColor3 = MonoTheme.Active, Font = Enum.Font.GothamBold, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Right, Parent = cont, ZIndex = 8
    })

    local slide = create("TextButton", {
        Size = ud2(1, -24, 0, 6), Position = ud2(0, 12, 0, 30),
        BackgroundColor3 = MonoTheme.SliderBar, AutoButtonColor = false, Text = "", Parent = cont, ZIndex = 8
    }, {create("UICorner", {CornerRadius = ud(1, 0)})})

    local fill = create("Frame", {
        Size = ud2(math.clamp((defaultVal - minVal) / (maxVal - minVal), 0, 1), 0, 1, 0),
        BackgroundColor3 = MonoTheme.Active, Parent = slide, ZIndex = 9
    }, {create("UICorner", {CornerRadius = ud(1, 0)})})

    create("Frame", {
        Size = ud2(0, 12, 0, 12),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = ud2(1, 0, 0.5, 0),
        BackgroundColor3 = MonoTheme.Active,
        Parent = fill, ZIndex = 10
    }, {
        create("UICorner", {CornerRadius = ud(1, 0)}),
        cStroke(MonoTheme.ActiveDark, 1.5)
    })

    local dragging = false
    slide.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
        end
    end)
    Services.UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    local function updateSlider(input)
        local percent = math.clamp((input.Position.X - slide.AbsolutePosition.X) / slide.AbsoluteSize.X, 0, 1)
        local v = math.floor(minVal + (maxVal - minVal) * percent)
        valBadge.Text = string.format("%d%s", v, unit or "")
        fill.Size = ud2(percent, 0, 1, 0)
        if cb then cb(v) end
    end

    Services.UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            updateSlider(input)
        end
    end)

    return cont
end

local function createInputBox(parent, titleKey, placeholder, cb)
    local cont = create("Frame", {
        Size = ud2(0.98, 0, 0, 38), BackgroundColor3 = MonoTheme.CardBg,
        Parent = parent, ZIndex = 7
    }, {cCorner(8), cStroke(MonoTheme.CardBorder, 1)})

    local lblTitle = create("TextLabel", {
        Size = ud2(0.5, 0, 1, 0), Position = ud2(0, 12, 0, 0),
        BackgroundTransparency = 1, TextColor3 = MonoTheme.Text,
        Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, Parent = cont, ZIndex = 8
    })
    registerI18N(lblTitle, "Text", titleKey)

    local box = create("TextBox", {
        Size = ud2(0.46, -12, 0, 24), Position = ud2(0.54, 0, 0.5, -12),
        BackgroundColor3 = rgb(14, 14, 14), Text = tostring(placeholder),
        PlaceholderText = "...", TextColor3 = MonoTheme.Text, Font = Enum.Font.GothamMedium, TextSize = 11,
        ClearTextOnFocus = false, Parent = cont, ZIndex = 8
    }, {cCorner(6), cStroke(MonoTheme.CardBorder, 1)})

    box.FocusLost:Connect(function()
        if cb then cb(box.Text) end
    end)
    return box
end

local function createActionButton(parent, textKey, cb)
    local btn = create("TextButton", {
        Size = ud2(0.98, 0, 0, 34),
        BackgroundColor3 = MonoTheme.Active,
        TextColor3 = MonoTheme.ActiveDark,
        Font = Enum.Font.GothamBold, TextSize = 11,
        AutoButtonColor = false, Parent = parent, ZIndex = 7
    }, { cCorner(8) })
    registerI18N(btn, "Text", textKey)

    btn.MouseButton1Click:Connect(function()
        btn.Text = "✔"
        if cb then cb() end
        task.delay(0.9, function() btn.Text = getText(textKey) end)
    end)
    return btn
end

local function createCycleSelector(parent, titleKey, optionsList, currentIndex, cb)
    local cont = create("Frame", {
        Size = ud2(0.98, 0, 0, 42), BackgroundColor3 = MonoTheme.CardBg,
        Parent = parent, ZIndex = 7
    }, {cCorner(8), cStroke(MonoTheme.CardBorder, 1)})

    local lblTitle = create("TextLabel", {
        Size = ud2(0.48, 0, 1, 0), Position = ud2(0, 12, 0, 0),
        BackgroundTransparency = 1, TextColor3 = MonoTheme.Text,
        Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, Parent = cont, ZIndex = 8
    })
    registerI18N(lblTitle, "Text", titleKey)

    local btn = create("TextButton", {
        Size = ud2(0.48, -10, 0, 26), Position = ud2(0.52, 0, 0.5, -13),
        BackgroundColor3 = rgb(14, 14, 14), TextColor3 = MonoTheme.Text,
        Font = Enum.Font.GothamBold, TextSize = 10, AutoButtonColor = false, Parent = cont, ZIndex = 8
    }, {cCorner(6), cStroke(MonoTheme.CardBorderLight, 1)})

    local idx = currentIndex or 1
    local function updateDisplay()
        local opt = optionsList[idx]
        if opt then
            btn.Text = (states.language == "Russian" and opt.Ru or opt.En) or opt.Text or tostring(opt.Val)
        end
    end

    btn.MouseButton1Click:Connect(function()
        idx = idx + 1
        if idx > #optionsList then idx = 1 end
        updateDisplay()
        if cb then cb(optionsList[idx].Val) end
    end)

    updateDisplay()
    table.insert(I18N_REGISTRY, {
        instance = btn,
        property = "Text",
        key = "",
        formatter = function()
            local opt = optionsList[idx]
            return (states.language == "Russian" and opt.Ru or opt.En) or opt.Text or tostring(opt.Val)
        end
    })
    return cont
end

-- ====================================================================
-- [18] BUILD TABS
-- ====================================================================
local function BuildAutoplayerTab(page)
    createDivider(page, "div_engine")
    createToggle(page, "autoplayer_title", "autoplayer_desc", Config.Autoplayer.Enabled, function(v)
        Config.Autoplayer.Enabled = v
        if not v then InputCore.ReleaseAll() end
    end)
    createToggle(page, "autohold_title", "autohold_desc", Config.Autoplayer.AutoHoldLongNotes, function(v)
        Config.Autoplayer.AutoHoldLongNotes = v
    end)
    createToggle(page, "lagcomp_title", "lagcomp_desc", Config.Autoplayer.LagCompensation, function(v)
        Config.Autoplayer.LagCompensation = v
    end)

    createDivider(page, "div_timing")
    createSlider(page, "sicklead_title", 10, 80, Config.Autoplayer.SickLead, "ms", function(v)
        Config.Autoplayer.SickLead = v
    end)
    createSlider(page, "hitoffset_title", -60, 60, Config.Autoplayer.HitOffsetMs, "ms", function(v)
        Config.Autoplayer.HitOffsetMs = v
    end)
    createSlider(page, "taphold_title", 10, 60, Config.Autoplayer.TapHoldMs, "ms", function(v)
        Config.Autoplayer.TapHoldMs = v
    end)
end

local function BuildMechanicsTab(page)
    createDivider(page, "div_mechanics")
    createToggle(page, "mech_master_title", "mech_master_desc", Config.Mechanics.Enabled, function(v)
        Config.Mechanics.Enabled = v
    end)
    createToggle(page, "mech_hellnotes_title", "mech_hellnotes_desc", Config.Mechanics.AntiHellNotes, function(v)
        Config.Mechanics.AntiHellNotes = v
    end)
    createToggle(page, "mech_pendulum_title", "mech_pendulum_desc", Config.Mechanics.AutoPendulum, function(v)
        Config.Mechanics.AutoPendulum = v
    end)
    createToggle(page, "mech_unown_title", "mech_unown_desc", Config.Mechanics.AutoUnown, function(v)
        Config.Mechanics.AutoUnown = v
    end)
    createToggle(page, "mech_dodge_title", "mech_dodge_desc", Config.Mechanics.AutoDodge, function(v)
        Config.Mechanics.AutoDodge = v
    end)
    createToggle(page, "mech_frostbite_title", "mech_frostbite_desc", Config.Mechanics.AutoFrostbite, function(v)
        Config.Mechanics.AutoFrostbite = v
    end)
end

local function BuildSpooferTab(page)
    createDivider(page, "div_spoofer")
    createToggle(page, "spoofer_title", "spoofer_desc", Config.Spoofer.Enabled, function(v)
        Config.Spoofer.Enabled = v
        SpooferCore.ApplyInstant(true)
        showNotification("Spoofer: " .. (v and "ENABLED" or "DISABLED"), "Info")
    end)
    createToggle(page, "automax_title", "automax_desc", Config.Spoofer.AutoMaxScore, function(v)
        Config.Spoofer.AutoMaxScore = v
        if v and State.CurrentMatch then
            SongDataManager.CalculateSideScore(State.CurrentMatch, State.PlayerSide)
        end
    end)
    createToggle(page, "godmode_title", "godmode_desc", Config.Spoofer.GodMode, function(v)
        Config.Spoofer.GodMode = v
    end)
    createToggle(page, "alwayssick_title", "alwayssick_desc", Config.Spoofer.AlwaysSick, function(v)
        Config.Spoofer.AlwaysSick = v
    end)

    createDivider(page, "div_score")
    createToggle(page, "spoof_score_title", "spoof_score_desc", Config.Spoofer.SpoofScore, function(v)
        Config.Spoofer.SpoofScore = v
        SpooferCore.ApplyInstant(true)
    end)
    createInputBox(page, "score_title", tostring(Config.Spoofer.Score), function(t)
        local n = tonumber(t)
        if n then
            Config.Spoofer.Score = n
            SpooferCore.ApplyInstant(true)
        end
    end)

    createToggle(page, "spoof_acc_title", "spoof_acc_desc", Config.Spoofer.SpoofAccuracy, function(v)
        Config.Spoofer.SpoofAccuracy = v
        SpooferCore.ApplyInstant(true)
    end)
    createInputBox(page, "accuracy_title", tostring(Config.Spoofer.Accuracy), function(t)
        local n = tonumber(t)
        if n then
            Config.Spoofer.Accuracy = math.clamp(n, 0, 100)
            SpooferCore.ApplyInstant(true)
        end
    end)

    createToggle(page, "spoof_combo_title", "spoof_combo_desc", Config.Spoofer.SpoofCombo, function(v)
        Config.Spoofer.SpoofCombo = v
        SpooferCore.ApplyInstant(true)
    end)
    createInputBox(page, "combo_title", tostring(Config.Spoofer.Combo), function(t)
        local n = tonumber(t)
        if n then
            Config.Spoofer.Combo = n
            Config.Spoofer.BestCombo = n
            SpooferCore.ApplyInstant(true)
        end
    end)

    createToggle(page, "spoof_misses_title", "spoof_misses_desc", Config.Spoofer.SpoofMisses, function(v)
        Config.Spoofer.SpoofMisses = v
        SpooferCore.ApplyInstant(true)
    end)
    createInputBox(page, "misses_title", tostring(Config.Spoofer.Misses), function(t)
        local n = tonumber(t)
        if n then
            Config.Spoofer.Misses = n
            SpooferCore.ApplyInstant(true)
        end
    end)

    createDivider(page, "div_judgements")
    createToggle(page, "spoof_judgements_title", "spoof_judgements_desc", Config.Spoofer.SpoofJudgements, function(v)
        Config.Spoofer.SpoofJudgements = v
        SpooferCore.ApplyInstant(true)
    end)
    createInputBox(page, "sicks_title", tostring(Config.Spoofer.Sicks), function(t)
        local n = tonumber(t)
        if n then
            Config.Spoofer.Sicks = n
            SpooferCore.ApplyInstant(true)
        end
    end)
    createInputBox(page, "goods_title", tostring(Config.Spoofer.Goods), function(t)
        local n = tonumber(t)
        if n then
            Config.Spoofer.Goods = n
            SpooferCore.ApplyInstant(true)
        end
    end)
    createInputBox(page, "bads_title", tostring(Config.Spoofer.Bads), function(t)
        local n = tonumber(t)
        if n then
            Config.Spoofer.Bads = n
            SpooferCore.ApplyInstant(true)
        end
    end)
    createInputBox(page, "oks_title", tostring(Config.Spoofer.Oks), function(t)
        local n = tonumber(t)
        if n then
            Config.Spoofer.Oks = n
            SpooferCore.ApplyInstant(true)
        end
    end)

    createDivider(page, "div_network")
    createActionButton(page, "btn_broadcast", function()
        SpooferCore.ApplyInstant(true)
        showNotification(getText("titleSuccess"), "Info")
    end)
end

local function BuildLobbyTab(page)
    createDivider(page, "div_lobby_auto")
    createToggle(page, "autocreate_title", "autocreate_desc", Config.Lobby.AutoCreate, function(v)
        Config.Lobby.AutoCreate = v
    end)
    createToggle(page, "autostart_title", "autostart_desc", Config.Lobby.AutoStartOnJoin, function(v)
        Config.Lobby.AutoStartOnJoin = v
    end)
    createToggle(page, "skipresults_title", "skipresults_desc", Config.Lobby.SkipResults, function(v)
        Config.Lobby.SkipResults = v
    end)
    createActionButton(page, "btn_create_now", function()
        LobbyCore.RequestCreateMatch(function(success, reason, m, s)
            if success then
                showNotification(getText("titleSuccess"), "Info")
            elseif reason == "ban" then
                local warnMsg = (states.language == "Russian") 
                    and string.format("Кулдаун на сервере: %d мин %d сек", m, s)
                    or string.format("Server ban/cooldown: %d min %d sec", m, s)
                showNotification(warnMsg, "Warning", getText("titleWarning"), 5.0)
            elseif reason == "timeout" then
                local warnMsg = (states.language == "Russian") 
                    and "Сервер не создал лобби (проверьте кулдаун или перезапустите меню)"
                    or "Server did not respond with match folder"
                showNotification(warnMsg, "Warning", getText("titleWarning"), 5.0)
            else
                showNotification(getText("titleWarning"), "Warning")
            end
        end)
    end)

    createDivider(page, "div_win_rules")
    createCycleSelector(page, "lobby_side", {
        {Val = 1, En = "Left (Boyfriend)", Ru = "Слева (Boyfriend)"},
        {Val = 2, En = "Right (Opponent)", Ru = "Справа (Оппонент)"}
    }, Config.Lobby.PlayerSide, function(val)
        Config.Lobby.PlayerSide = val
    end)

    createCycleSelector(page, "lobby_win", {
        {Val = 1, En = "Highest Score", Ru = "Максимальный Счёт"},
        {Val = 2, En = "Best Accuracy %", Ru = "Лучшая Точность %"},
        {Val = 3, En = "Least Misses", Ru = "Меньше Промахов"}
    }, Config.Lobby.WinCondition, function(val)
        Config.Lobby.WinCondition = val
    end)

    createCycleSelector(page, "lobby_access", {
        {Val = 1, En = "Public Lobby", Ru = "Публичное"},
        {Val = 2, En = "Friends Only", Ru = "Только Друзья"},
        {Val = 3, En = "Solo (Singleplayer)", Ru = "Одиночное (Соло)"}
    }, Config.Lobby.AccessType, function(val)
        Config.Lobby.AccessType = val
    end)

    createDivider(page, "div_modifiers")
    createCycleSelector(page, "lobby_acc_mode", {
        {Val = 2, En = "Casual (Ratings)", Ru = "Обычный (Оценки)"},
        {Val = 1, En = "Strict (Milliseconds)", Ru = "Строгий (Миллисекунды)"}
    }, (Config.Lobby.AccuracyMode == 1 and 2 or 1), function(val)
        Config.Lobby.AccuracyMode = val
    end)

    createToggle(page, "lobby_modcharts", "lobby_modcharts_desc", Config.Lobby.ModCharts, function(v)
        Config.Lobby.ModCharts = v
    end)
end

-- ====================================================================
-- [19] BUILD RECORDS (MMMHHH) TAB WITH FULL DRILL-DOWN & COMPARISON
-- ====================================================================
local function BuildRecordsTab(page)
    local ListView = create("Frame", {
        Name = "ListView",
        Size = ud2(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Visible = (Config.Records.ViewMode ~= "Detail"),
        Parent = page,
        ZIndex = 7
    }, {
        create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = ud(0, 6),
            HorizontalAlignment = Enum.HorizontalAlignment.Center
        })
    })

    local DetailView = create("Frame", {
        Name = "DetailView",
        Size = ud2(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Visible = (Config.Records.ViewMode == "Detail"),
        Parent = page,
        ZIndex = 7
    }, {
        create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = ud(0, 6),
            HorizontalAlignment = Enum.HorizontalAlignment.Center
        })
    })

    createDivider(ListView, "div_records_overview")

    -- 1. Search Bar
    local searchCont = create("Frame", {
        Size = ud2(0.98, 0, 0, 36),
        BackgroundColor3 = MonoTheme.CardBg,
        Parent = ListView, ZIndex = 8
    }, { cCorner(8), cStroke(MonoTheme.CardBorder, 1) })

    local searchBox = create("TextBox", {
        Size = ud2(1, -20, 1, -6),
        Position = ud2(0, 10, 0, 3),
        BackgroundTransparency = 1,
        Text = Config.Records.FilterText,
        TextColor3 = MonoTheme.Text,
        PlaceholderColor3 = MonoTheme.TextMuted,
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        ClearTextOnFocus = false,
        Parent = searchCont, ZIndex = 9
    })
    registerI18N(searchBox, "PlaceholderText", "records_search_placeholder")

    -- 2. Open Recent Result Button
    local btnOpenRecent = create("TextButton", {
        Size = ud2(0.98, 0, 0, 34),
        BackgroundColor3 = MonoTheme.CardBg,
        TextColor3 = MonoTheme.Active,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        AutoButtonColor = false,
        Parent = ListView, ZIndex = 8
    }, { cCorner(8), cStroke(MonoTheme.CardBorderLight, 1.2) })
    registerI18N(btnOpenRecent, "Text", "records_btn_recent")

    createDivider(ListView, "records_div_songs")

    -- 3. Alphabetical List Container
    local songsListCont = create("Frame", {
        Size = ud2(0.98, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Parent = ListView, ZIndex = 8
    }, {
        create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = ud(0, 5),
            HorizontalAlignment = Enum.HorizontalAlignment.Center
        })
    })

    -- ================= DETAIL VIEW COMPONENTS =================
    local detailNavRow = create("Frame", {
        Size = ud2(0.98, 0, 0, 34),
        BackgroundTransparency = 1,
        Parent = DetailView, ZIndex = 8
    }, {
        create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            Padding = ud(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder
        })
    })

    local btnBackToList = create("TextButton", {
        Size = ud2(0.55, -4, 1, 0),
        BackgroundColor3 = MonoTheme.CardBg,
        TextColor3 = MonoTheme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        AutoButtonColor = false,
        Parent = detailNavRow, ZIndex = 9
    }, { cCorner(8), cStroke(MonoTheme.CardBorder, 1) })
    registerI18N(btnBackToList, "Text", "records_btn_back")

    local btnCopyJson = create("TextButton", {
        Size = ud2(0.45, -2, 1, 0),
        BackgroundColor3 = MonoTheme.CardBg,
        TextColor3 = MonoTheme.Active,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        AutoButtonColor = false,
        Parent = detailNavRow, ZIndex = 9
    }, { cCorner(8), cStroke(MonoTheme.CardBorder, 1) })
    registerI18N(btnCopyJson, "Text", "records_btn_copy_json")

    local songHeaderCard = create("Frame", {
        Size = ud2(0.98, 0, 0, 36),
        BackgroundColor3 = MonoTheme.Header,
        Parent = DetailView, ZIndex = 8
    }, {
        cCorner(8), cStroke(MonoTheme.CardBorderLight, 1),
        create("TextLabel", {
            Name = "SongTitleLabel",
            Size = ud2(1, -20, 1, 0),
            Position = ud2(0, 10, 0, 0),
            BackgroundTransparency = 1,
            Text = "Song Title",
            TextColor3 = MonoTheme.Active,
            Font = Enum.Font.GothamBlack,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Center,
            ZIndex = 9
        })
    })

    -- 4 Benchmark Modes including Best vs Previous Best
    local targetOptions = {
        { Val = "BestScore", En = "🕒 Recent vs 🏆 Best Score", Ru = "🕒 Недавний vs 🏆 Лучший Счёт" },
        { Val = "BestAccuracy", En = "🕒 Recent vs 🎯 Best Accuracy", Ru = "🕒 Недавний vs 🎯 Лучшая Точность" },
        { Val = "LeastMisses", En = "🕒 Recent vs ⚡ Least Misses", Ru = "🕒 Недавний vs ⚡ Мин. Промахов" },
        { Val = "BestVsPrevBest", En = "🏆 Best vs ⏳ Previous Best", Ru = "🏆 Лучший vs ⏳ Прошлый Лучший" }
    }

    local targetIdx = 1
    if Config.Records.ComparisonTarget == "BestAccuracy" then targetIdx = 2
    elseif Config.Records.ComparisonTarget == "LeastMisses" then targetIdx = 3
    elseif Config.Records.ComparisonTarget == "BestVsPrevBest" then targetIdx = 4 end

    createCycleSelector(DetailView, "records_compare_target", targetOptions, targetIdx, function(val)
        Config.Records.ComparisonTarget = val
        if State.RecordsTabRefresh then pcall(State.RecordsTabRefresh) end
    end)

    createDivider(DetailView, "div_comparison")

    local detailContentCont = create("Frame", {
        Size = ud2(0.98, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Parent = DetailView, ZIndex = 8
    }, {
        create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = ud(0, 6),
            HorizontalAlignment = Enum.HorizontalAlignment.Center
        })
    })

    local btnDeleteMap = create("TextButton", {
        Size = ud2(0.98, 0, 0, 32),
        BackgroundColor3 = rgb(26, 16, 16),
        TextColor3 = MonoTheme.Negative,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        AutoButtonColor = false,
        Parent = DetailView, ZIndex = 8
    }, { cCorner(8), cStroke(MonoTheme.CardBorder, 1) })
    registerI18N(btnDeleteMap, "Text", "records_btn_delete")

    -- ================= RENDER LOGIC =================
    local function openDetail(mapKey)
        if not mapKey or not RecordsManager.Database[mapKey] then
            showNotification(getText("records_no_recent"), "Warning")
            return
        end
        Config.Records.SelectedMap = mapKey
        Config.Records.ViewMode = "Detail"
        ListView.Visible = false
        DetailView.Visible = true
        if State.RecordsTabRefresh then pcall(State.RecordsTabRefresh) end
    end

    local function backToList()
        Config.Records.ViewMode = "List"
        DetailView.Visible = false
        ListView.Visible = true
        if State.RecordsTabRefresh then pcall(State.RecordsTabRefresh) end
    end

    btnBackToList.MouseButton1Click:Connect(backToList)

    btnOpenRecent.MouseButton1Click:Connect(function()
        local rKey = RecordsManager.GetLastPlayedKey()
        if rKey then
            openDetail(rKey)
        else
            showNotification(getText("records_no_recent"), "Warning")
        end
    end)

    btnCopyJson.MouseButton1Click:Connect(function()
        local clip = setclipboard or toclipboard or (Clipboard and Clipboard.set)
        if clip then
            local str = Services.HttpService:JSONEncode(RecordsManager.Database)
            pcall(clip, str)
            showNotification(getText("records_msg_copied"), "Info")
        else
            showNotification("Clipboard API unavailable", "Warning")
        end
    end)

    btnDeleteMap.MouseButton1Click:Connect(function()
        if Config.Records.SelectedMap then
            local victim = Config.Records.SelectedMap
            RecordsManager.DeleteMap(victim)
            showNotification(getText("records_msg_deleted") .. victim, "Info")
            backToList()
        end
    end)

    local function renderRecordsUI()
        local currentMode = Config.Records.ViewMode

        if currentMode == "List" then
            ListView.Visible = true
            DetailView.Visible = false

            songsListCont:ClearAllChildren()
            create("UIListLayout", {
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = ud(0, 5),
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                Parent = songsListCont
            })

            local allKeys = RecordsManager.GetMapKeys()
            local filter = cleanStr(Config.Records.FilterText):lower()
            local displayedCount = 0

            for _, mapKey in ipairs(allKeys) do
                if filter == "" or mapKey:lower():find(filter) then
                    displayedCount = displayedCount + 1
                    local mapData = RecordsManager.Database[mapKey]

                    local songItemBtn = create("TextButton", {
                        Size = ud2(1, 0, 0, 42),
                        BackgroundColor3 = MonoTheme.CardBg,
                        AutoButtonColor = false,
                        Text = "",
                        Parent = songsListCont, ZIndex = 8
                    }, {
                        cCorner(8), cStroke(MonoTheme.CardBorder, 1),
                        create("TextLabel", {
                            Size = ud2(0.68, -12, 0, 18),
                            Position = ud2(0, 10, 0, 4),
                            BackgroundTransparency = 1,
                            Text = tostring(mapKey),
                            TextColor3 = MonoTheme.Text,
                            Font = Enum.Font.GothamBold,
                            TextSize = 10,
                            TextXAlignment = Enum.TextXAlignment.Left,
                            ClipsDescendants = true,
                            ZIndex = 9
                        }),
                        create("TextLabel", {
                            Size = ud2(0.68, -12, 0, 14),
                            Position = ud2(0, 10, 0, 22),
                            BackgroundTransparency = 1,
                            Text = string.format("Last played: %s", (mapData and mapData.Recent and mapData.Recent.Date) or "-"),
                            TextColor3 = MonoTheme.TextMuted,
                            Font = Enum.Font.Gotham,
                            TextSize = 8,
                            TextXAlignment = Enum.TextXAlignment.Left,
                            ZIndex = 9
                        }),
                        create("TextLabel", {
                            Size = ud2(0.3, -10, 1, 0),
                            Position = ud2(0.7, 0, 0, 0),
                            BackgroundTransparency = 1,
                            Text = string.format("%d pts\n%.2f%%", (mapData and mapData.BestScore and mapData.BestScore.Score) or 0, (mapData and mapData.BestAccuracy and mapData.BestAccuracy.Accuracy) or 0),
                            TextColor3 = MonoTheme.Active,
                            Font = Enum.Font.GothamBold,
                            TextSize = 9,
                            TextXAlignment = Enum.TextXAlignment.Right,
                            ZIndex = 9
                        })
                    })

                    songItemBtn.MouseButton1Click:Connect(function()
                        openDetail(mapKey)
                    end)
                end
            end

            if displayedCount == 0 then
                create("Frame", {
                    Size = ud2(1, 0, 0, 46),
                    BackgroundColor3 = MonoTheme.CardBg,
                    Parent = songsListCont, ZIndex = 8
                }, {
                    cCorner(8), cStroke(MonoTheme.CardBorder, 1),
                    create("TextLabel", {
                        Size = ud2(1, -20, 1, 0),
                        Position = ud2(0, 10, 0, 0),
                        BackgroundTransparency = 1,
                        Text = getText("records_no_data"),
                        TextColor3 = MonoTheme.TextDark,
                        Font = Enum.Font.GothamMedium,
                        TextSize = 10,
                        TextWrapped = true,
                        Parent = emptyCard, ZIndex = 9
                    })
                })
            end

        else
            ListView.Visible = false
            DetailView.Visible = true

            local selectedKey = Config.Records.SelectedMap
            if not selectedKey or not RecordsManager.Database[selectedKey] then
                backToList()
                return
            end

            local mapData = RecordsManager.Database[selectedKey]
            local titleLbl = songHeaderCard:FindFirstChild("SongTitleLabel")
            if titleLbl then
                titleLbl.Text = tostring(selectedKey)
            end

            detailContentCont:ClearAllChildren()
            create("UIListLayout", {
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = ud(0, 6),
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                Parent = detailContentCont
            })

            -- Comparison Selection (Recent vs Benchmark OR Current Best vs Previous Best)
            local isBestVsPrev = (Config.Records.ComparisonTarget == "BestVsPrevBest")
            local leftData, rightData
            local leftTitle, rightTitle

            if isBestVsPrev then
                leftData = mapData.BestScore or mapData.Recent
                rightData = mapData.PreviousBestScore or mapData.PreviousBestAccuracy or mapData.PreviousLeastMisses
                leftTitle = "🏆 " .. getText("records_current_best_title")
                rightTitle = "⏳ " .. getText("records_prev_best_title")
            else
                leftData = mapData.Recent
                rightData = mapData[Config.Records.ComparisonTarget] or mapData.BestScore or mapData.Recent
                leftTitle = "🕒 " .. getText("records_recent_title")
                rightTitle = "⭐ " .. getText("records_benchmark_title")
            end

            if isBestVsPrev and not rightData then
                -- No previous record logged yet
                create("Frame", {
                    Size = ud2(1, 0, 0, 52),
                    BackgroundColor3 = MonoTheme.CardBg,
                    Parent = detailContentCont, ZIndex = 8
                }, {
                    cCorner(10), cStroke(MonoTheme.CardBorder, 1),
                    create("TextLabel", {
                        Size = ud2(1, -20, 1, 0), Position = ud2(0, 10, 0, 0),
                        BackgroundTransparency = 1,
                        Text = getText("records_no_prev_best_data"),
                        TextColor3 = MonoTheme.TextDark, Font = Enum.Font.GothamMedium,
                        TextSize = 10, TextWrapped = true, ZIndex = 9
                    })
                })
            else
                -- Delta Comparison Card
                local cardCompare = create("Frame", {
                    Size = ud2(1, 0, 0, 108),
                    BackgroundColor3 = MonoTheme.CardBg,
                    Parent = detailContentCont, ZIndex = 8
                }, {
                    cCorner(10), cStroke(MonoTheme.CardBorderLight, 1.2),
                    create("Frame", {
                        Size = ud2(1, 0, 0, 22),
                        BackgroundColor3 = MonoTheme.Header,
                        BorderSizePixel = 0, ZIndex = 8
                    }, {
                        cCorner(8),
                        create("TextLabel", {
                            Size = ud2(0.5, -8, 1, 0), Position = ud2(0, 8, 0, 0),
                            BackgroundTransparency = 1, Text = leftTitle,
                            TextColor3 = MonoTheme.Text, Font = Enum.Font.GothamBold, TextSize = 10,
                            TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 9
                        }),
                        create("TextLabel", {
                            Size = ud2(0.5, -8, 1, 0), Position = ud2(0.5, 0, 0, 0),
                            BackgroundTransparency = 1, Text = rightTitle,
                            TextColor3 = MonoTheme.Text, Font = Enum.Font.GothamBold, TextSize = 10,
                            TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 9
                        })
                    })
                })

                local function formatDiff(diffVal, isAccuracy, isMisses)
                    local sign = diffVal > 0 and "+" or ""
                    local formatted = isAccuracy and string.format("%s%.2f%%", sign, diffVal) or string.format("%s%d", sign, diffVal)
                    local col = MonoTheme.Text
                    if isMisses then
                        if diffVal < 0 then col = MonoTheme.Positive
                        elseif diffVal > 0 then col = MonoTheme.Negative end
                    else
                        if diffVal > 0 then col = MonoTheme.Positive
                        elseif diffVal < 0 then col = MonoTheme.Negative end
                    end
                    return formatted, col
                end

                local lScore = leftData and leftData.Score or 0
                local rScore = rightData and rightData.Score or 0
                local dScore = lScore - rScore
                local strScoreDiff, colScoreDiff = formatDiff(dScore, false, false)

                local lAcc = leftData and leftData.Accuracy or 0
                local rAcc = rightData and rightData.Accuracy or 0
                local dAcc = lAcc - rAcc
                local strAccDiff, colAccDiff = formatDiff(dAcc, true, false)

                local lMiss = leftData and leftData.Misses or 0
                local rMiss = rightData and rightData.Misses or 0
                local dMiss = lMiss - rMiss
                local strMissDiff, colMissDiff = formatDiff(dMiss, false, true)

                local lCombo = leftData and leftData.BestCombo or 0
                local rCombo = rightData and rightData.BestCombo or 0
                local dCombo = lCombo - rCombo
                local strComboDiff, colComboDiff = formatDiff(dCombo, false, false)

                local metrics = {
                    { Name = getText("score_title"), L = string.format("%d", lScore), R = string.format("%d", rScore), Diff = strScoreDiff, Col = colScoreDiff },
                    { Name = getText("accuracy_title"), L = string.format("%.2f%%", lAcc), R = string.format("%.2f%%", rAcc), Diff = strAccDiff, Col = colAccDiff },
                    { Name = getText("misses_title"), L = tostring(lMiss), R = tostring(rMiss), Diff = strMissDiff, Col = colMissDiff },
                    { Name = getText("combo_title"), L = tostring(lCombo), R = tostring(rCombo), Diff = strComboDiff, Col = colComboDiff }
                }

                for i, m in ipairs(metrics) do
                    local yOffset = 26 + (i - 1) * 19
                    create("Frame", {
                        Size = ud2(1, -16, 0, 18), Position = ud2(0, 8, 0, yOffset),
                        BackgroundTransparency = 1, Parent = cardCompare, ZIndex = 8
                    }, {
                        create("TextLabel", {
                            Size = ud2(0.32, 0, 1, 0), BackgroundTransparency = 1,
                            Text = m.Name .. ": " .. m.L, TextColor3 = MonoTheme.Text,
                            Font = Enum.Font.GothamMedium, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 9
                        }),
                        create("TextLabel", {
                            Size = ud2(0.36, 0, 1, 0), Position = ud2(0.32, 0, 0, 0),
                            BackgroundTransparency = 1, Text = "Δ (" .. m.Diff .. ")",
                            TextColor3 = m.Col, Font = Enum.Font.GothamBold, TextSize = 10,
                            TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 9
                        }),
                        create("TextLabel", {
                            Size = ud2(0.32, 0, 1, 0), Position = ud2(0.68, 0, 0, 0),
                            BackgroundTransparency = 1, Text = m.R,
                            TextColor3 = MonoTheme.TextDark, Font = Enum.Font.GothamMedium, TextSize = 9,
                            TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 9
                        })
                    })
                end
            end

            -- Badges List
            local fourCardsCont = create("Frame", {
                Size = ud2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1, Parent = detailContentCont, ZIndex = 8
            }, {
                create("UIListLayout", {
                    SortOrder = Enum.SortOrder.LayoutOrder, Padding = ud(0, 4),
                    HorizontalAlignment = Enum.HorizontalAlignment.Center
                })
            })

            local function renderRecordBadge(recTitle, recData)
                if not recData then return end
                local itemCard = create("Frame", {
                    Size = ud2(1, 0, 0, 36),
                    BackgroundColor3 = MonoTheme.CardBg,
                    Parent = fourCardsCont, ZIndex = 8
                }, { cCorner(8), cStroke(MonoTheme.CardBorder, 1) })

                local tScore = string.format("%d", recData.Score or 0)
                local tAcc = string.format("%.2f%%", recData.Accuracy or 0)
                local tMiss = string.format("%d misses", recData.Misses or 0)
                local tDate = tostring(recData.Date or "-")

                create("TextLabel", {
                    Size = ud2(0.38, 0, 0, 16), Position = ud2(0, 8, 0, 3),
                    BackgroundTransparency = 1, Text = recTitle,
                    TextColor3 = MonoTheme.Active, Font = Enum.Font.GothamBold, TextSize = 10,
                    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 9
                })

                create("TextLabel", {
                    Size = ud2(0.38, 0, 0, 12), Position = ud2(0, 8, 0, 20),
                    BackgroundTransparency = 1, Text = tDate,
                    TextColor3 = MonoTheme.TextMuted, Font = Enum.Font.Gotham, TextSize = 8,
                    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 9
                })

                create("TextLabel", {
                    Size = ud2(0.60, -12, 1, 0), Position = ud2(0.40, 0, 0, 0),
                    BackgroundTransparency = 1,
                    Text = string.format("Score: %s | %s | %s", tScore, tAcc, tMiss),
                    TextColor3 = MonoTheme.Text, Font = Enum.Font.GothamMedium, TextSize = 9,
                    TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 9
                })
            end

            renderRecordBadge("🕒 " .. getText("records_recent_title"), mapData.Recent)
            renderRecordBadge("🏆 " .. getText("records_target_score"), mapData.BestScore)
            renderRecordBadge("⏳ " .. getText("records_target_prev_best"), mapData.PreviousBestScore)
            renderRecordBadge("🎯 " .. getText("records_target_acc"), mapData.BestAccuracy)
            renderRecordBadge("⚡ " .. getText("records_target_misses"), mapData.LeastMisses)
        end
    end

    searchBox.FocusLost:Connect(function()
        Config.Records.FilterText = searchBox.Text
        renderRecordsUI()
    end)

    State.RecordsTabRefresh = renderRecordsUI
    renderRecordsUI()
end

-- ====================================================================
-- [20] CREATOR DETECTOR
-- ====================================================================
local CreatorDetector = {}
local CREATOR_NAMES = {
    ["ilovechesse00"] = true,
    ["notbeomelin0"] = true
}

function CreatorDetector.CheckAndNotify(targetPlayer)
    if not targetPlayer or targetPlayer == player then return end
    local nameLower = string.lower(targetPlayer.Name)

    if CREATOR_NAMES[nameLower] then
        task.delay(1.5, function()
            local title = getText("creator_found_title")
            local msg = getText("creator_found_msg")
            showNotification(msg, "Info", title, 9.0)
        end)
    end
end

function CreatorDetector.Init()
    for _, p in ipairs(Services.Players:GetPlayers()) do
        CreatorDetector.CheckAndNotify(p)
    end
    table.insert(State.Connections, Services.Players.PlayerAdded:Connect(function(newPlr)
        CreatorDetector.CheckAndNotify(newPlr)
    end))
end

-- ====================================================================
-- [21] MAIN LOADER
-- ====================================================================
local function LoadMainScript()
    RecordsManager.Init()
    LobbyCore.RestoreFreeplayMenuState()
    InstallMetatableHook()
    SongDataManager.Init()
    LobbyCore.StartAutomationLoop()
    CreatorDetector.Init()

    local ScreenGui = create("ScreenGui", {
        Name = "HubHubHub_Monochrome_FNF",
        Parent = getGuiParent(),
        ResetOnSpawn = false,
        IgnoreGuiInset = true
    })

    local wmFrame = create("Frame", {
        Name = "Watermark", Size = ud2(0, 0, 0, 26), AutomaticSize = Enum.AutomaticSize.XY,
        Position = ud2(0.5, 0, 0, 8), AnchorPoint = Vector2.new(0.5, 0),
        BackgroundColor3 = MonoTheme.Background,
        Visible = true, Parent = ScreenGui
    }, {
        cCorner(6), cStroke(MonoTheme.CardBorderLight, 1),
        create("UIPadding", {PaddingLeft = ud(0, 8), PaddingRight = ud(0, 8), PaddingTop = ud(0, 3), PaddingBottom = ud(0, 3)}),
        create("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder, Padding = ud(0, 6)}),
        create("TextLabel", {Name = "StatsTxt", LayoutOrder = 1, AutomaticSize = Enum.AutomaticSize.XY, BackgroundTransparency = 1, Text = "HUBHUBHUB | FPS: 60 | Ping: 0ms |", TextColor3 = MonoTheme.Text, Font = Enum.Font.GothamBold, TextSize = 11}),
        create("Frame", {
            Name = "AvatarCircle", LayoutOrder = 2, Size = ud2(0, 18, 0, 18), BackgroundColor3 = MonoTheme.Active, ClipsDescendants = true
        }, {
            create("UICorner", {CornerRadius = ud(1, 0)}),
            create("ImageLabel", {
                Size = ud2(1, 0, 1, 0), BackgroundTransparency = 1, 
                Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(player.UserId) .. "&w=100&h=100", ScaleType = Enum.ScaleType.Fit
            })
        }),
        create("TextLabel", {Name = "NameTxt", LayoutOrder = 3, AutomaticSize = Enum.AutomaticSize.XY, BackgroundTransparency = 1, Text = player.DisplayName or player.Name, TextColor3 = MonoTheme.Text, Font = Enum.Font.GothamBold, TextSize = 11})
    })
    makeDraggable(wmFrame)

    local camera = Services.Workspace.CurrentCamera
    local vpSize = camera and camera.ViewportSize or Vector2.new(800, 600)
    local initialWidth = isMobile and math.clamp(math.floor(vpSize.X * 0.90), 380, 500) or 560
    local initialHeight = isMobile and math.clamp(math.floor(vpSize.Y * 0.85), 260, 360) or 380
    local minConstraint = isMobile and Vector2.new(340, 240) or Vector2.new(440, 290)

    local MainFrame = create("Frame", {
        Name = "MainFrame", Size = ud2(0, initialWidth, 0, initialHeight), 
        Position = ud2(0.5, 0, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = MonoTheme.Background, Active = true, Parent = ScreenGui, ClipsDescendants = true
    }, {
        cCorner(12), cStroke(MonoTheme.CardBorderLight, 1.5),
        create("UISizeConstraint", {MinSize = minConstraint, MaxSize = Vector2.new(850, 600)})
    })

    local TopBar = create("Frame", {Name = "TopBar", Size = ud2(1, 0, 0, 38), BackgroundTransparency = 1, Parent = MainFrame}, {
        create("TextLabel", {Size = ud2(0, 260, 1, 0), Position = ud2(0, 14, 0, 0), BackgroundTransparency = 1, Text = "HUBHUBHUB — FNF [MMMHHH]", TextColor3 = MonoTheme.Text, Font = Enum.Font.GothamBlack, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left}),
        create("TextButton", {Name = "CloseBtn", Size = ud2(0, 24, 0, 24), Position = ud2(1, -30, 0, 7), BackgroundColor3 = MonoTheme.CardBg, Text = "X", TextColor3 = MonoTheme.Text, Font = Enum.Font.GothamBold, TextSize = 12}, {cCorner(6)}),
        create("TextButton", {Name = "MinBtn", Size = ud2(0, 24, 0, 24), Position = ud2(1, -60, 0, 7), BackgroundColor3 = MonoTheme.CardBg, Text = "-", TextColor3 = MonoTheme.Text, Font = Enum.Font.GothamBold, TextSize = 13}, {cCorner(6)})
    })
    makeDraggable(TopBar, MainFrame)

    local Sidebar = create("Frame", {Name = "Sidebar", Size = ud2(0, 120, 1, -38), Position = ud2(0, 0, 0, 38), BackgroundColor3 = MonoTheme.Sidebar, BorderSizePixel = 0, Parent = MainFrame, ZIndex = 5}, {
        cCorner(12),
        create("Frame", {Size = ud2(1, 0, 0, 15), BackgroundColor3 = MonoTheme.Sidebar, BorderSizePixel = 0}),
        create("Frame", {Size = ud2(0, 15, 1, 0), Position = ud2(1, -15, 0, 0), BackgroundColor3 = MonoTheme.Sidebar, BorderSizePixel = 0})
    })

    local SidebarContent = create("ScrollingFrame", {
        Size = ud2(1, 0, 1, 0), BackgroundTransparency = 1,
        ScrollBarThickness = 0, AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = ud2(0, 0, 0, 0), Parent = Sidebar, ZIndex = 6
    }, {
        create("UIPadding", {PaddingTop = ud(0, 6), PaddingBottom = ud(0, 6)}),
        create("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = ud(0, 3), HorizontalAlignment = Enum.HorizontalAlignment.Center})
    })

    local Content = create("Frame", {Size = ud2(1, -120, 1, -38), Position = ud2(0, 120, 0, 38), BackgroundTransparency = 1, Parent = MainFrame, ZIndex = 5})

    local MiniButton = create("TextButton", {
        Size = ud2(0, 46, 0, 46), Position = ud2(0, 20, 0.5, -23),
        BackgroundColor3 = MonoTheme.Background, Text = "", Visible = isMobile, Parent = ScreenGui
    }, {
        cCorner(10), cStroke(MonoTheme.CardBorderLight, 1.5),
        create("TextLabel", {Size = ud2(1, 0, 1, 0), BackgroundTransparency = 1, Text = "H", TextColor3 = MonoTheme.Text, Font = Enum.Font.GothamBlack, TextSize = 20})
    })
    makeDraggable(MiniButton)

    local Pages = {}
    local TabBtns = {}

    local function createPage(internalName, tabKey)
        local page = create("ScrollingFrame", {
            Name = internalName, Size = ud2(1, -16, 1, -16), Position = ud2(0, 8, 0, 8), BackgroundTransparency = 1,
            ScrollBarThickness = 2, ScrollBarImageColor3 = MonoTheme.TextDark, Visible = false, Parent = Content, ZIndex = 6,
            AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = ud2(0, 0, 0, 0)
        }, {
            create("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = ud(0, 5), HorizontalAlignment = Enum.HorizontalAlignment.Center}),
            create("UIPadding", {PaddingTop = ud(0, 2), PaddingBottom = ud(0, 10)})
        })
        Pages[internalName] = page

        local btn = create("TextButton", {
            Size = ud2(0.92, 0, 0, 28), BackgroundTransparency = 1,
            TextColor3 = MonoTheme.TextDark, Font = Enum.Font.GothamBold, TextSize = 11,
            Parent = SidebarContent, ZIndex = 7
        })
        registerI18N(btn, "Text", tabKey)
        table.insert(TabBtns, {instance = btn, key = tabKey})

        btn.MouseButton1Click:Connect(function()
            for _, p in pairs(Pages) do p.Visible = false end
            for _, b in pairs(TabBtns) do
                if b.instance ~= btn then b.instance.TextColor3 = MonoTheme.TextDark end
            end
            page.Visible = true
            btn.TextColor3 = MonoTheme.Active
            if internalName == "Records" and State.RecordsTabRefresh then
                pcall(State.RecordsTabRefresh)
            end
        end)
        return page
    end

    local P_Main = createPage("Main", "Tab_Main")
    local P_Mech = createPage("Mechanics", "Tab_Mechanics")
    local P_Spoofer = createPage("Spoofer", "Tab_Spoofer")
    local P_Lobby = createPage("Lobby", "Tab_Lobby")
    local P_Records = createPage("Records", "Tab_Records")
    local P_Set = createPage("Settings", "Tab_Settings")

    BuildAutoplayerTab(P_Main)
    BuildMechanicsTab(P_Mech)
    BuildSpooferTab(P_Spoofer)
    BuildLobbyTab(P_Lobby)
    BuildRecordsTab(P_Records)

    createDivider(P_Set, "div_language")
    local langBtn = create("TextButton", {
        Size = ud2(0.98, 0, 0, 34), BackgroundColor3 = MonoTheme.CardBg,
        TextColor3 = MonoTheme.Text, Font = Enum.Font.GothamBold, TextSize = 12, Parent = P_Set, ZIndex = 7
    }, {cCorner(8), cStroke(MonoTheme.CardBorder, 1)})
    registerI18N(langBtn, "Text", "langBtn")

    createDivider(P_Set, "div_profiles")
    local cfgBox = create("TextBox", {
        Size = ud2(0.98, 0, 0, 34), BackgroundColor3 = MonoTheme.CardBg, Text = "Default", PlaceholderText = "Config Name...",
        TextColor3 = MonoTheme.Text, Font = Enum.Font.GothamBold, TextSize = 12, Parent = P_Set, ZIndex = 7
    }, {cCorner(8), cStroke(MonoTheme.CardBorder, 1)})

    local cfgLayout = create("Frame", {Size = ud2(0.98, 0, 0, 34), BackgroundTransparency = 1, Parent = P_Set})
    create("UIListLayout", {Parent = cfgLayout, FillDirection = Enum.FillDirection.Horizontal, Padding = ud(0.03, 0), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center})

    local function makeCfgBtn(txtKey, cb)
        local b = create("TextButton", {
            Size = ud2(0.31, 0, 1, 0), BackgroundColor3 = MonoTheme.CardBg,
            TextColor3 = MonoTheme.Text, Font = Enum.Font.GothamBold, TextSize = 11, Parent = cfgLayout
        }, {cCorner(8), cStroke(MonoTheme.CardBorder, 1)})
        registerI18N(b, "Text", txtKey)
        b.MouseButton1Click:Connect(cb)
    end

    local cfgFolder = KEY_CONFIG.FOLDER .. "/Profiles"
    if makefolder and isfolder and not isfolder(cfgFolder) then pcall(makefolder, cfgFolder) end

    makeCfgBtn("btnSave", function()
        if not writefile then return showNotification("No file support", "Error") end
        local data = { Config = Config, States = states }
        writefile(cfgFolder .. "/" .. cfgBox.Text .. ".json", Services.HttpService:JSONEncode(data))
        showNotification(getText("msgSaved") .. cfgBox.Text, "Info")
    end)

    makeCfgBtn("btnLoad", function()
        if not readfile then return end
        local path = cfgFolder .. "/" .. cfgBox.Text .. ".json"
        if isfile and isfile(path) then
            local s, d = pcall(function() return Services.HttpService:JSONDecode(readfile(path)) end)
            if s and d and d.Config then
                for k, v in pairs(d.Config.Spoofer or {}) do Config.Spoofer[k] = v end
                for k, v in pairs(d.Config.Autoplayer or {}) do Config.Autoplayer[k] = v end
                for k, v in pairs(d.Config.Lobby or {}) do Config.Lobby[k] = v end
                for k, v in pairs(d.Config.Mechanics or {}) do Config.Mechanics[k] = v end
                for k, v in pairs(d.Config.Records or {}) do Config.Records[k] = v end
                SpooferCore.ApplyInstant(true)
                if State.RecordsTabRefresh then pcall(State.RecordsTabRefresh) end
                showNotification(getText("msgLoaded") .. cfgBox.Text, "Info")
            end
        end
    end)

    makeCfgBtn("btnDel", function()
        if not delfile then return end
        local path = cfgFolder .. "/" .. cfgBox.Text .. ".json"
        if isfile and isfile(path) then
            delfile(path)
            showNotification(getText("msgDeleted") .. cfgBox.Text, "Info")
        end
    end)

    langBtn.MouseButton1Click:Connect(function()
        states.language = (states.language == "English") and "Russian" or "English"
        updateAllTranslations()
        if State.RecordsTabRefresh then pcall(State.RecordsTabRefresh) end
    end)

    P_Main.Visible = true
    TabBtns[1].instance.TextColor3 = MonoTheme.Active

    local guiOpen = true
    local function anim(open)
        guiOpen = open
        if open then
            MiniButton.Visible = false
            MainFrame.Visible = true
            Services.TweenService:Create(MainFrame, tw(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Size = ud2(0, initialWidth, 0, initialHeight),
                Position = ud2(0.5, 0, 0.5, 0)
            }):Play()
        else
            local t = Services.TweenService:Create(MainFrame, tw(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                Size = ud2(0, 0, 0, 0),
                Position = ud2(0.5, 0, 0.5, 0)
            })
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

    TopBar.CloseBtn.MouseButton1Click:Connect(function()
        Config.Autoplayer.Enabled = false
        Config.Spoofer.Enabled = false
        Config.Lobby.AutoCreate = false
        Config.Mechanics.Enabled = false

        InputCore.ReleaseAll()

        if State.MemoryStatsTable and State.OriginalStatsBackup then
            local orig = State.OriginalStatsBackup
            local tbl = State.MemoryStatsTable
            tbl.Score = orig.Score
            tbl.Accuracy = orig.Accuracy
            tbl.Misses = orig.Misses
            tbl.Combo = orig.Combo
            tbl.BestCombo = orig.BestCombo
            if type(tbl.Judgements) == "table" and type(orig.Judgements) == "table" then
                tbl.Judgements.Sick = orig.Judgements.Sick
                tbl.Judgements.Good = orig.Judgements.Good
                tbl.Judgements.Bad = orig.Judgements.Bad
                tbl.Judgements.Ok = orig.Judgements.Ok
            end
            State.OriginalStatsBackup = nil
        end

        for _, conn in ipairs(State.Connections) do
            if conn and conn.Connected then conn:Disconnect() end
        end
        table.clear(State.Connections)

        table.clear(State.TrackedNoteIds)
        table.clear(State.NotePrevScales)

        if ScreenGui then ScreenGui:Destroy() end
        if NotificationGui then NotificationGui:Destroy() end
    end)
    TopBar.MinBtn.MouseButton1Click:Connect(function() anim(false) end)

    table.insert(State.Connections, Services.UserInputService.InputBegan:Connect(function(input, gp)
        if not gp and (input.KeyCode == Enum.KeyCode.F1 or input.KeyCode == Enum.KeyCode.RightControl) then
            anim(not guiOpen)
        end
    end))

    local fpsCount, lastWmUpdate, currentFPS = 0, 0, 60
    table.insert(State.Connections, Services.RunService.RenderStepped:Connect(function()
        fpsCount = fpsCount + 1
    end))

    table.insert(State.Connections, Services.RunService.Heartbeat:Connect(function()
        local now = os.clock()
        if now - lastWmUpdate >= 1 then
            currentFPS = fpsCount
            fpsCount = 0
            lastWmUpdate = now
            local pingMs = getRealPing()
            if wmFrame and wmFrame:FindFirstChild("StatsTxt") then
                wmFrame.StatsTxt.Text = string.format("HUBHUBHUB | FPS: %d | Ping: %dms |", currentFPS, pingMs)
            end
        end
    end))

    local function ProcessExecutionTick()
        InputCore.ProcessReleaseQueue()

        local arrowGui = State.ActiveArrowGui
        local side = State.PlayerSide

        if arrowGui and arrowGui.Parent then
            local playerSideFrame = arrowGui:FindFirstChild(side)
            if playerSideFrame then
                local receptorContainer = playerSideFrame:FindFirstChild("MainArrowContainer") or playerSideFrame:FindFirstChild("FakeContainer")
                local keyCount = 4
                if receptorContainer then
                    local count = #receptorContainer:GetChildren()
                    if count >= 4 and count <= 9 then
                        keyCount = count
                    end
                end
                State.MaxArrows = keyCount

                if Config.Autoplayer.Enabled then
                    local ap = AutoplayerCore or State.AutoplayerCore
                    if ap and ap.ProcessPlayerSide then
                        ap.ProcessPlayerSide(playerSideFrame, keyCount)
                    end
                end
            end

            MechanicsCore.ProcessTick()
        else
            InputCore.ReleaseAll()
            if next(State.TrackedNoteIds) ~= nil then
                table.clear(State.TrackedNoteIds)
                table.clear(State.NotePrevScales)
                table.clear(State.HandledUnown)
                State.HasDodgedThisSaw = false
                State.CachedSawLeft = nil
                State.CachedThermo = nil
            end
        end
    end

    task.spawn(function()
        while task.wait(0.5) do
            local match, role, side = MatchScanner.ScanMatch()
            State.CurrentMatch = match
            State.PlayerRole = role
            State.PlayerSide = side

            local arrowGui = MatchScanner.ScanArrowGui()
            State.ActiveArrowGui = arrowGui

            if match then
                SongDataManager.CalculateSideScore(match, side)
            else
                State.LastProcessedMatch = nil
                State.LastProcessedSide = nil
                State.LastProcessedSongInfo = nil
                State.CurrentSongCategory = nil
                State.CurrentSongName = nil
                State.CurrentSongDifficulty = nil
            end
        end
    end)

    table.insert(State.Connections, Services.RunService.RenderStepped:Connect(ProcessExecutionTick))
    
    updateAllTranslations()
    showNotification(getText("tipToggle"), "Info")
end

-- Запуск основного скрипта после успешного прохождения VerifyAuth
LoadMainScript()