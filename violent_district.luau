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
        local seedStr = tostring(payload.Key) .. "::" .. tostring(payload.UserId) .. "::" .. tostring(window) .. "::DBD_SECURE_AUTH"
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

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualInputManager = game:GetService("VirtualInputManager")

local player = Players.LocalPlayer
local PlayerGui = player:WaitForChild("PlayerGui")
local Camera = Workspace.CurrentCamera

-- ==== KEY CONFIGURATION ====
local KEY_CONFIG = {
    SOURCES = {
        {
            Type = "Raw",
            Url = "https://gist.githubusercontent.com/NTheDrone-come/a5bf7406604d4346dc1e2d1800bd80e9/raw/key"
        }
    },
    COPY_LINK = "https://t.me/hubhubhubhubhubhubhub_bot", 
    FOLDER = "HubHubHub_Configs",
    FILE = "KeyAuth_Session_Tg.json",
    HOURS = 6
}

local DRAG_TRANSPARENCY = 0.3
local FADE_TIME = 0.2

local states = {
	language = "English",
	watermark = true,
	-- ESP
	espGenerators = false,
	espSurvivors = false,
	espKiller = false,
	espHooks = false,
	espPallets = false,
	espLevers = false,
	-- Movement
	speedEnabled = false,
	speedValue = 16,
	flyEnabled = false,
	flySpeed = 50,
	noclip = false,
	infJump = false,
	-- Misc
	fullbright = false,
	antiAFK = true,
	autoSkillCheck = true,
	fovValue = 70,
}

local LOCALIZATION = {
	English = {
		Tab_Visuals = "Visuals", Tab_Movement = "Movement", Tab_Misc = "Misc", Tab_TP = "Teleport", Tab_Settings = "Settings",
		espGenerators = "Generator ESP", espSurvivors = "Survivor ESP", espKiller = "Killer ESP",
		espHooks = "Hook ESP", espPallets = "Pallet ESP", espLevers = "Exit Lever ESP",
		speedEnabled = "Speed Hack", speedValue = "Walk Speed", flyEnabled = "Fly", flySpeed = "Fly Speed",
		noclip = "Noclip", infJump = "Infinite Jump",
		fullbright = "Fullbright", antiAFK = "Anti-AFK", autoSkillCheck = "Auto SkillCheck", fovValue = "FOV",
		watermark = "Watermark", langBtn = "Language: English",
		tpGen = "TP to Generator", tpExit = "TP to Exit Lever", tpHook = "TP to Hook", tpKiller = "TP to Killer",
		tipToggle = "Tip: Press F2 to Toggle Menu",
	},
	Russian = {
		Tab_Visuals = "Визуал", Tab_Movement = "Движение", Tab_Misc = "Разное", Tab_TP = "Телепорт", Tab_Settings = "Настройки",
		espGenerators = "ESP Генераторов", espSurvivors = "ESP Выживших", espKiller = "ESP Киллера",
		espHooks = "ESP Крюков", espPallets = "ESP Паллет", espLevers = "ESP Рычагов",
		speedEnabled = "Спидхак", speedValue = "Скорость", flyEnabled = "Полёт", flySpeed = "Скорость полёта",
		noclip = "Ноклип", infJump = "Беск. прыжки",
		fullbright = "Фулбрайт", antiAFK = "Анти-АФК", autoSkillCheck = "Авто Скиллчек", fovValue = "Поле зрения",
		watermark = "Водяной знак", langBtn = "Язык: Русский",
		tpGen = "ТП к генератору", tpExit = "ТП к рычагу", tpHook = "ТП к крюку", tpKiller = "ТП к киллеру",
		tipToggle = "Подсказка: F2 — открыть меню",
	}
}

local UI_STORAGE = {}
local notificationQueue, isNotifying = {}, false
local TabBtns = {}
local activeConnections = {}
local isScriptRunning = true

local function create(className, properties, children)
	local obj = Instance.new(className)
	for k, v in pairs(properties or {}) do obj[k] = v end
	if children then for _, child in ipairs(children) do child.Parent = obj end end
	return obj
end

local function getGuiParent()
	local ok, coreGui = pcall(function() return game:GetService("CoreGui") end)
	if ok and coreGui then
		local s = pcall(function() local t = Instance.new("ScreenGui", coreGui) t:Destroy() end)
		if s then return coreGui end
	end
	return PlayerGui
end

local function setSmartFade(root, isFading)
	local targetTrans = isFading and DRAG_TRANSPARENCY or 0
	local tweenInfo = TweenInfo.new(FADE_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	if root:IsA("GuiObject") then
		TweenService:Create(root, tweenInfo, {BackgroundTransparency = targetTrans}):Play()
	end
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
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if dragging then dragging = false setSmartFade(target, false) end
		end
	end)
	gui.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and input == dragInput then
			local delta = input.Position - dragStart
			target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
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
				Size = UDim2.new(0, 300, 0, 50), Position = UDim2.new(0.5, -150, 0.1, -100),
				BackgroundColor3 = Color3.fromRGB(25, 25, 30), Parent = notifyGui
			}, {
				create("UICorner", {CornerRadius = UDim.new(0, 8)}), 
				create("UIStroke", {Color = Color3.fromRGB(200, 200, 200)}), 
				create("TextLabel", {Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1, Text = msg, TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 16})
			})
			TweenService:Create(frame, TweenInfo.new(0.5, Enum.EasingStyle.Back), {Position = UDim2.new(0.5, -150, 0.1, 20)}):Play()
			task.wait(2.5)
			local out = TweenService:Create(frame, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Position = UDim2.new(0.5, -150, 0.1, -100)})
			out:Play(); out.Completed:Wait(); notifyGui:Destroy()
		end
		isNotifying = false
	end)
end

-- ================================================ --
-- ==== KEY AUTH STORAGE & LOGIC ====
-- ================================================ --

local function getSessionFilePath()
	return KEY_CONFIG.FOLDER .. "/" .. KEY_CONFIG.FILE
end

local function saveSession(validKey)
	if not writefile then return end
	pcall(function()
		if makefolder and isfolder and not isfolder(KEY_CONFIG.FOLDER) then
			makefolder(KEY_CONFIG.FOLDER)
		end
		local data = {
			key = validKey,
			expires = os.time() + (KEY_CONFIG.HOURS * 3600)
		}
		writefile(getSessionFilePath(), HttpService:JSONEncode(data))
	end)
end

local function loadSession()
	if not (readfile and isfile and isfile(getSessionFilePath())) then return nil end
	local success, content = pcall(readfile, getSessionFilePath())
	if success and content and content ~= "" then
		local ok, data = pcall(function() return HttpService:JSONDecode(content) end)
		if ok and type(data) == "table" and data.key and data.expires then
			return data
		end
	end
	return nil
end

local function fetchOnlineKeys()
	local keys = {}
	for _, src in ipairs(KEY_CONFIG.SOURCES) do
		if src.Type == "Raw" and src.Url then
			local ok, res = pcall(function() return game:HttpGet(src.Url) end)
			if ok and res then
				for line in string.gmatch(res, "[^\r\n]+") do
					local clean = string.gsub(line, "%s+", "")
					if clean ~= "" then
						table.insert(keys, clean)
					end
				end
			end
		end
	end
	return keys
end

-- ================================================ --
-- ==== MAIN HUB ====
-- ================================================ --

local function LoadMainScript()
	local function getText(key)
		local lang = LOCALIZATION[states.language] or LOCALIZATION.English
		return lang[key] or LOCALIZATION.English[key] or key
	end

	local function updateToggleVisuals(key, isOn)
		if not UI_STORAGE[key] then return end
		for _, ui in ipairs(UI_STORAGE[key]) do
			if ui.type == "button" then
				TweenService:Create(ui.instance, TweenInfo.new(0.2), {BackgroundColor3 = isOn and Color3.fromRGB(230, 230, 230) or Color3.fromRGB(40, 40, 45)}):Play()
				TweenService:Create(ui.label, TweenInfo.new(0.2), {TextColor3 = isOn and Color3.fromRGB(20, 20, 20) or Color3.fromRGB(180, 180, 180)}):Play()
			end
		end
	end

	local function setToggleState(key, isOn)
		states[key] = isOn
		updateToggleVisuals(key, isOn)
	end

	local function getCharacter() return player.Character end
	local function getHRP() local c = getCharacter() return c and c:FindFirstChild("HumanoidRootPart") end
	local function getHumanoid() local c = getCharacter() return c and c:FindFirstChildOfClass("Humanoid") end
	local function getTeamName(p) return p.Team and p.Team.Name or "" end
	local function isKiller(p) return getTeamName(p) == "Killer" end
	local function isSurvivor(p) return getTeamName(p) == "Survivors" end

	-- ==== CACHING SYSTEM (ZERO-LAG SCANNER) ====
	local cachedMapObjects = {
		gens = {},
		hooks = {},
		pallets = {},
		levers = {}
	}

	local function scanMap()
		local gens, hooks, pallets, levers = {}, {}, {}, {}
		local searchFolder = Workspace:FindFirstChild("Map") or Workspace
		
		for _, inst in ipairs(searchFolder:GetDescendants()) do
			if inst:IsA("Model") then
				local name = inst.Name
				if name == "Generator" or inst:GetAttribute("RepairProgress") ~= nil then
					table.insert(gens, inst)
				elseif name == "Hook" then
					table.insert(hooks, inst)
				elseif name == "Pallet" or name == "Palletwrong" then
					table.insert(pallets, inst)
				elseif name == "ExitLever" then
					table.insert(levers, inst)
				end
			end
		end
		
		cachedMapObjects.gens = gens
		cachedMapObjects.hooks = hooks
		cachedMapObjects.pallets = pallets
		cachedMapObjects.levers = levers
	end

	scanMap()
	-- Сканируем окружение редко (раз в 15 секунд), чтобы не грузить CPU
	task.spawn(function()
		while isScriptRunning do
			task.wait(15)
			scanMap()
		end
	end)

	-- ==== ESP SYSTEM (OBJECT POOLING) ====
	local espFolder = create("Folder", {Name = "HubESP", Parent = getGuiParent()})
	local espObjects = {}

	local function getOrCreateESP(inst, kind, color, getTextFunc)
		if not inst or not inst.Parent then return end
		local existing = espObjects[inst]
		if existing then
			existing.hl.Enabled = true
			if existing.bb then existing.bb.Enabled = true end
			return existing
		end

		local hl = create("Highlight", {
			FillColor = color, OutlineColor = color,
			FillTransparency = 0.6, OutlineTransparency = 0,
			DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
			Parent = espFolder,
		})
		pcall(function() hl.Adornee = inst end)

		local primary = inst:IsA("Model") and (inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart", true)) or (inst:IsA("BasePart") and inst)
		local bb, label
		if primary then
			label = create("TextLabel", {
				Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
				TextColor3 = color, TextStrokeTransparency = 0.5,
				Font = Enum.Font.GothamBold, TextSize = 13, Text = "",
			})
			bb = create("BillboardGui", {
				Adornee = primary, Size = UDim2.new(0, 200, 0, 30),
				StudsOffset = Vector3.new(0, 3, 0), AlwaysOnTop = true,
				Parent = espFolder,
			}, {label})
		end

		local data = {hl = hl, bb = bb, label = label, kind = kind, getText = getTextFunc, primary = primary}
		espObjects[inst] = data
		return data
	end

	local function updateESPState()
		-- Update static map elements
		for _, gen in ipairs(cachedMapObjects.gens) do
			if states.espGenerators then
				local data = getOrCreateESP(gen, "gen", Color3.fromRGB(255, 200, 40), function(inst)
					local prog = inst:GetAttribute("RepairProgress")
					return prog and string.format("GEN %d%%", math.floor(tonumber(prog) or 0)) or "GEN"
				end)
				if data then data.hl.Enabled = true; if data.bb then data.bb.Enabled = true end end
			elseif espObjects[gen] then
				espObjects[gen].hl.Enabled = false
				if espObjects[gen].bb then espObjects[gen].bb.Enabled = false end
			end
		end

		for _, h in ipairs(cachedMapObjects.hooks) do
			if states.espHooks then
				local data = getOrCreateESP(h, "hook", Color3.fromRGB(180, 60, 255), function() return "HOOK" end)
				if data then data.hl.Enabled = true; if data.bb then data.bb.Enabled = true end end
			elseif espObjects[h] then
				espObjects[h].hl.Enabled = false
				if espObjects[h].bb then espObjects[h].bb.Enabled = false end
			end
		end

		for _, p in ipairs(cachedMapObjects.pallets) do
			if states.espPallets then
				local data = getOrCreateESP(p, "pallet", Color3.fromRGB(120, 200, 255), function() return "PALLET" end)
				if data then data.hl.Enabled = true; if data.bb then data.bb.Enabled = true end end
			elseif espObjects[p] then
				espObjects[p].hl.Enabled = false
				if espObjects[p].bb then espObjects[p].bb.Enabled = false end
			end
		end

		for _, l in ipairs(cachedMapObjects.levers) do
			if states.espLevers then
				local data = getOrCreateESP(l, "lever", Color3.fromRGB(80, 255, 120), function() return "EXIT" end)
				if data then data.hl.Enabled = true; if data.bb then data.bb.Enabled = true end end
			elseif espObjects[l] then
				espObjects[l].hl.Enabled = false
				if espObjects[l].bb then espObjects[l].bb.Enabled = false end
			end
		end

		-- Update Players
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player and p.Character then
				local char = p.Character
				local wantKiller = states.espKiller and isKiller(p)
				local wantSurv = states.espSurvivors and isSurvivor(p)

				if wantKiller or wantSurv then
					local color = wantKiller and Color3.fromRGB(255, 50, 50) or Color3.fromRGB(60, 160, 255)
					local data = getOrCreateESP(char, "player", color, function()
						local hum = char:FindFirstChildOfClass("Humanoid")
						local hp = hum and math.floor(hum.Health) or 0
						return p.Name .. " [" .. hp .. "]"
					end)
					if data then
						data.hl.Enabled = true
						data.hl.FillColor = color
						data.hl.OutlineColor = color
						if data.label then data.label.TextColor3 = color end
						if data.bb then data.bb.Enabled = true end
					end
				elseif espObjects[char] then
					espObjects[char].hl.Enabled = false
					if espObjects[char].bb then espObjects[char].bb.Enabled = false end
				end
			end
		end
	end

	-- Text updater and dead cleanup loop
	task.spawn(function()
		while isScriptRunning do
			for inst, data in pairs(espObjects) do
				if not inst or not inst.Parent then
					if data.hl then pcall(function() data.hl:Destroy() end) end
					if data.bb then pcall(function() data.bb:Destroy() end) end
					espObjects[inst] = nil
				elseif data.label and data.getText and (data.bb and data.bb.Enabled) then
					pcall(function() data.label.Text = data.getText(inst) end)
				end
			end
			task.wait(0.5)
		end
	end)

	task.spawn(function()
		while isScriptRunning do
			updateESPState()
			task.wait(1.5)
		end
	end)

	-- ==== OPTIMIZED NOCLIP (CACHE PARTS) ====
	local charParts = {}
	local function updateCharacterParts(c)
		table.clear(charParts)
		if not c then return end
		for _, part in ipairs(c:GetDescendants()) do
			if part:IsA("BasePart") then
				table.insert(charParts, part)
			end
		end
	end

	updateCharacterParts(player.Character)
	table.insert(activeConnections, player.CharacterAdded:Connect(function(c)
		task.wait(0.5)
		updateCharacterParts(c)
	end))

	table.insert(activeConnections, RunService.Stepped:Connect(function()
		if not isScriptRunning or not states.noclip then return end
		for i = 1, #charParts do
			local p = charParts[i]
			if p and p.Parent then
				p.CanCollide = false
			end
		end
	end))

	-- ==== MOVEMENT ====
	table.insert(activeConnections, RunService.Heartbeat:Connect(function()
		if not isScriptRunning then return end
		local hum = getHumanoid()
		if hum and states.speedEnabled then
			hum.WalkSpeed = states.speedValue
		end
	end))

	table.insert(activeConnections, UserInputService.JumpRequest:Connect(function()
		if not isScriptRunning then return end
		if states.infJump then
			local hum = getHumanoid()
			if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
		end
	end))

	local flyBV, flyBG
	local function stopFly()
		if flyBV then pcall(function() flyBV:Destroy() end) flyBV = nil end
		if flyBG then pcall(function() flyBG:Destroy() end) flyBG = nil end
	end

	table.insert(activeConnections, RunService.Heartbeat:Connect(function()
		if not isScriptRunning then return end
		local hrp = getHRP()
		if states.flyEnabled and hrp then
			if not flyBV then
				flyBV = create("BodyVelocity", {MaxForce = Vector3.new(1e9, 1e9, 1e9), Velocity = Vector3.zero, Parent = hrp})
				flyBG = create("BodyGyro", {MaxTorque = Vector3.new(1e9, 1e9, 1e9), P = 9e4, CFrame = hrp.CFrame, Parent = hrp})
			end
			local dir = Vector3.zero
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += Camera.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= Camera.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= Camera.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += Camera.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0, 1, 0) end
			flyBV.Velocity = dir.Magnitude > 0 and dir.Unit * states.flySpeed or Vector3.zero
			flyBG.CFrame = CFrame.new(hrp.Position, hrp.Position + Camera.CFrame.LookVector)
		else
			stopFly()
		end
	end))

	-- ==== MISC ====
	local Lighting = game:GetService("Lighting")
	local savedLighting = {}
	local function applyFullbright()
		if states.fullbright then
			if not savedLighting.saved then
				savedLighting.saved = true
				savedLighting.Brightness = Lighting.Brightness
				savedLighting.ClockTime = Lighting.ClockTime
				savedLighting.FogEnd = Lighting.FogEnd
				savedLighting.GlobalShadows = Lighting.GlobalShadows
				savedLighting.Ambient = Lighting.Ambient
			end
			Lighting.Brightness = 2
			Lighting.ClockTime = 14
			Lighting.FogEnd = 100000
			Lighting.GlobalShadows = false
			Lighting.Ambient = Color3.new(1, 1, 1)
		else
			if savedLighting.saved then
				Lighting.Brightness = savedLighting.Brightness
				Lighting.ClockTime = savedLighting.ClockTime
				Lighting.FogEnd = savedLighting.FogEnd
				Lighting.GlobalShadows = savedLighting.GlobalShadows
				Lighting.Ambient = savedLighting.Ambient
				savedLighting.saved = false
			end
		end
	end

	task.spawn(function()
		local vu = game:GetService("VirtualUser")
		player.Idled:Connect(function()
			if states.antiAFK then
				vu:CaptureController()
				vu:ClickButton2(Vector2.new())
			end
		end)
	end)

	table.insert(activeConnections, RunService.RenderStepped:Connect(function()
		if not isScriptRunning then return end
		if states.fovValue and states.fovValue ~= 70 then
			Camera.FieldOfView = states.fovValue
		end
	end))

	-- ==== AUTO SKILLCHECK (LIGHTWEIGHT) ====
	local function pressSpace()
		local ok = pcall(function()
			VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
			task.wait(0.01)
			VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
		end)
		if ok then return true end

		if keypress and keyrelease then
			pcall(function()
				keypress(0x20)
				task.wait(0.01)
				keyrelease(0x20)
			end)
			return true
		end
		return false
	end

	local function isLineInGoal(line, goal)
		local lr = line.Rotation % 360
		if lr < 0 then lr = lr + 360 end

		local gr = goal.Rotation % 360
		if gr < 0 then gr = gr + 360 end

		local gs = (gr + 104) % 360
		local ge = (gr + 114) % 360

		if gs > ge then
			return lr >= gs or lr <= ge
		else
			return lr >= gs and lr <= ge
		end
	end

	local skillCheckHit = false
	local skillGuisList = {"SkillCheckPromptGui", "SkillCheckPromptGui-con", "SkillCheckGui", "SkillcheckGui"}

	table.insert(activeConnections, RunService.RenderStepped:Connect(function()
		if not isScriptRunning or not states.autoSkillCheck then return end

		local activePrompt = nil
		for i = 1, #skillGuisList do
			local gui = PlayerGui:FindFirstChild(skillGuisList[i])
			if gui and gui.Enabled ~= false then
				local check = gui:FindFirstChild("Check")
				if check and check.Visible then
					local line = check:FindFirstChild("Line")
					local goal = check:FindFirstChild("Goal")

					if line and goal and line.Visible and goal.Visible then
						activePrompt = check
						if not skillCheckHit and isLineInGoal(line, goal) then
							skillCheckHit = true
							pressSpace()
						end
						break
					end
				end
			end
		end

		if not activePrompt then
			skillCheckHit = false
		end
	end))

	-- ==== TELEPORTS (SILENT) ====
	local function teleportTo(target)
		local hrp = getHRP()
		if not hrp or not target then return false end
		local pos
		if target:IsA("Model") then
			local p = target.PrimaryPart or target:FindFirstChildWhichIsA("BasePart", true)
			if not p then return false end
			pos = p.Position
		elseif target:IsA("BasePart") then
			pos = target.Position
		end
		if pos then
			hrp.CFrame = CFrame.new(pos + Vector3.new(0, 4, 0))
			return true
		end
		return false
	end

	local function tpToGenerator()
		local gens = cachedMapObjects.gens
		if #gens == 0 then return end
		table.sort(gens, function(a, b)
			local pa = tonumber(a:GetAttribute("RepairProgress")) or 0
			local pb = tonumber(b:GetAttribute("RepairProgress")) or 0
			return pa > pb
		end)
		for _, g in ipairs(gens) do
			local prog = tonumber(g:GetAttribute("RepairProgress")) or 0
			if prog < 100 then
				if teleportTo(g) then return end
			end
		end
		teleportTo(gens[1])
	end

	local function tpToExit()
		local levers = cachedMapObjects.levers
		if #levers == 0 then return end
		teleportTo(levers[1])
	end

	local function tpToHook()
		local hooks = cachedMapObjects.hooks
		if #hooks == 0 then return end
		teleportTo(hooks[1])
	end

	local function tpToKiller()
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player and isKiller(p) and p.Character then
				if teleportTo(p.Character) then return end
			end
		end
	end

	-- ==== UI CREATION ====
	local ScreenGui = create("ScreenGui", {Name = "HubHubHubUI_Opt", Parent = getGuiParent(), ResetOnSpawn = false, IgnoreGuiInset = true})

	-- WATERMARK
	local wmFrame = create("Frame", {Size = UDim2.new(0, 220, 0, 30), Position = UDim2.new(0.5, -110, 0, 10), BackgroundColor3 = Color3.fromRGB(15, 15, 20), BackgroundTransparency = 0.2, Visible = states.watermark, Parent = ScreenGui}, {
		create("UICorner", {CornerRadius = UDim.new(0, 8)}), create("UIStroke", {Color = Color3.fromRGB(100, 100, 150), Thickness = 1}),
		create("TextLabel", {Name = "Txt", Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1, Text = "HUBHUBHUB | FPS: 60", TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 12})
	})
	makeDraggable(wmFrame)

	-- MAIN FRAME
	local MainFrame = create("Frame", {
		Name = "MainFrame", Size = UDim2.new(0, 560, 0, 400), Position = UDim2.new(0.5, -280, 0.5, -200), BackgroundColor3 = Color3.fromRGB(18, 18, 22),
		BackgroundTransparency = 0, Active = true, Parent = ScreenGui, ClipsDescendants = false
	}, {create("UICorner", {CornerRadius = UDim.new(0, 16)}), create("UIStroke", {Color = Color3.fromRGB(60, 60, 70), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})})

	local TopBar = create("Frame", {Name = "TopBar", Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Parent = MainFrame}, {
		create("TextLabel", {Size = UDim2.new(0, 220, 1, 0), Position = UDim2.new(0, 15, 0, 0), BackgroundTransparency = 1, Text = "HUBHUBHUB ❄️ DBD", TextColor3 = Color3.fromRGB(240, 240, 240), Font = Enum.Font.GothamBlack, TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left}),
		create("TextButton", {Size = UDim2.new(0, 26, 0, 26), Position = UDim2.new(1, -36, 0, 7), BackgroundColor3 = Color3.fromRGB(60, 60, 60), Text = "X", TextColor3 = Color3.new(1,1,1), Name = "CloseBtn"}, {create("UICorner", {CornerRadius = UDim.new(0, 6)})}),
		create("TextButton", {Size = UDim2.new(0, 26, 0, 26), Position = UDim2.new(1, -70, 0, 7), BackgroundColor3 = Color3.fromRGB(60, 60, 60), Text = "-", TextColor3 = Color3.new(1,1,1), Name = "MinBtn"}, {create("UICorner", {CornerRadius = UDim.new(0, 6)})})
	})
	makeDraggable(TopBar, MainFrame)

	local Sidebar = create("Frame", {Name = "Sidebar", Size = UDim2.new(0, 130, 1, -40), Position = UDim2.new(0, 0, 0, 40), BackgroundColor3 = Color3.fromRGB(25, 25, 30), BorderSizePixel = 0, Parent = MainFrame, ZIndex = 5}, {create("UICorner", {CornerRadius = UDim.new(0, 16)}), create("Frame", {Name = "TopPatch", Size = UDim2.new(1, 0, 0, 20), BackgroundColor3 = Color3.fromRGB(25, 25, 30), BorderSizePixel = 0}), create("Frame", {Name = "RightPatch", Size = UDim2.new(0, 20, 1, 0), Position = UDim2.new(1, -20, 0, 0), BackgroundColor3 = Color3.fromRGB(25, 25, 30), BorderSizePixel = 0})})
	local SidebarContent = create("Frame", {Name = "ButtonContainer", Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Parent = Sidebar, ZIndex = 6}, {create("UIPadding", {PaddingTop = UDim.new(0, 10)}), create("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 5), HorizontalAlignment = Enum.HorizontalAlignment.Center})})
	local Content = create("Frame", {Name = "Content", Size = UDim2.new(1, -130, 1, -40), Position = UDim2.new(0, 130, 0, 40), BackgroundTransparency = 1, Parent = MainFrame, ZIndex = 5})

	local MiniButton = create("TextButton", {Size = UDim2.new(0, 50, 0, 50), Position = UDim2.new(0, 20, 0.5, -25), BackgroundColor3 = Color3.fromRGB(20, 20, 25), Text = "", Visible = false, Parent = ScreenGui}, {create("UICorner", {CornerRadius = UDim.new(0, 12)}), create("UIStroke", {Color = Color3.fromRGB(100, 100, 110), Thickness = 2}), create("TextLabel", {Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1, Text = "⚙️", TextSize = 24})})
	makeDraggable(MiniButton)

	local Pages = {}
	local function createPage(internalName, tabKey)
		local page = create("ScrollingFrame", {Name = internalName, Size = UDim2.new(1, -20, 1, -20), Position = UDim2.new(0, 10, 0, 10), BackgroundTransparency = 1, ScrollBarThickness = 2, Visible = false, Parent = Content, ZIndex = 6, CanvasSize = UDim2.new(0,0,0,0), AutomaticCanvasSize = Enum.AutomaticSize.Y})
		create("UIGridLayout", {CellSize = UDim2.new(0.48, 0, 0, 36), CellPadding = UDim2.new(0.02, 0, 0, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = page})
		Pages[internalName] = page
		local btn = create("TextButton", {Size = UDim2.new(0.9, 0, 0, 32), BackgroundTransparency = 1, Text = getText(tabKey), TextColor3 = Color3.fromRGB(100, 100, 110), Font = Enum.Font.GothamBold, TextSize = 14, Parent = SidebarContent, ZIndex = 7})
		table.insert(TabBtns, {instance = btn, key = tabKey})
		btn.MouseButton1Click:Connect(function()
			for _, p in pairs(Pages) do p.Visible = false end
			for _, b in pairs(TabBtns) do TweenService:Create(b.instance, TweenInfo.new(0.2), {TextColor3 = Color3.fromRGB(100, 100, 110)}):Play() end
			page.Visible = true
			TweenService:Create(btn, TweenInfo.new(0.2), {TextColor3 = Color3.new(1,1,1)}):Play()
		end)
		return page
	end

	local P_Visuals = createPage("Visuals", "Tab_Visuals")
	local P_Movement = createPage("Movement", "Tab_Movement")
	local P_TP = createPage("Teleport", "Tab_TP")
	local P_Misc = createPage("Misc", "Tab_Misc")
	local P_Set = createPage("Settings", "Tab_Settings")

	local function createToggle(parent, key, cb)
		local txt = getText(key)
		local btn = create("TextButton", {Text = "", BackgroundColor3 = states[key] and Color3.fromRGB(230, 230, 230) or Color3.fromRGB(40, 40, 45), AutoButtonColor = false, Parent = parent, ZIndex = 7}, {create("UICorner", {CornerRadius = UDim.new(0, 8)}), create("UIStroke", {Color = Color3.fromRGB(70, 70, 80)}), create("TextLabel", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = txt, TextColor3 = states[key] and Color3.fromRGB(20, 20, 20) or Color3.fromRGB(180, 180, 180), Font = Enum.Font.GothamBold, TextSize = 12, ZIndex = 8})})
		UI_STORAGE[key] = UI_STORAGE[key] or {}
		table.insert(UI_STORAGE[key], {type = "button", instance = btn, label = btn.TextLabel, translationKey = key})
		btn.MouseButton1Click:Connect(function()
			setToggleState(key, not states[key])
			if cb then cb(states[key]) end
		end)
	end

	local function createAction(parent, key, cb)
		local txt = getText(key)
		local btn = create("TextButton", {Text = "", BackgroundColor3 = Color3.fromRGB(45, 70, 110), AutoButtonColor = false, Parent = parent, ZIndex = 7}, {create("UICorner", {CornerRadius = UDim.new(0, 8)}), create("UIStroke", {Color = Color3.fromRGB(80, 110, 160)}), create("TextLabel", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = txt, TextColor3 = Color3.fromRGB(220, 230, 255), Font = Enum.Font.GothamBold, TextSize = 12, ZIndex = 8})})
		UI_STORAGE[key] = UI_STORAGE[key] or {}
		table.insert(UI_STORAGE[key], {type = "action", instance = btn, label = btn.TextLabel, translationKey = key})
		btn.MouseButton1Click:Connect(function() if cb then cb() end end)
	end

	local function createSlider(parent, min, max, default, key, cb)
		states[key] = default
		local txtBase = getText(key)
		local cont = create("Frame", {Size = UDim2.new(0.98, 0, 0, 40), BackgroundColor3 = Color3.fromRGB(40, 40, 45), Parent = parent, ZIndex = 7}, {create("UICorner", {CornerRadius = UDim.new(0, 8)}), create("UIStroke", {Color = Color3.fromRGB(70, 70, 80)})})
		local lbl = create("TextLabel", {Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Text = txtBase .. ": " .. default, TextColor3 = Color3.fromRGB(200, 200, 200), Font = Enum.Font.GothamBold, TextSize = 12, Parent = cont, ZIndex = 8})
		local slide = create("TextButton", {Size = UDim2.new(0.9, 0, 0, 6), Position = UDim2.new(0.05, 0, 0.7, 0), BackgroundColor3 = Color3.fromRGB(20, 20, 20), AutoButtonColor = false, Text = "", Parent = cont, ZIndex = 8}, {create("UICorner", {CornerRadius = UDim.new(1, 0)})})
		local fill = create("Frame", {Size = UDim2.new((default-min)/(max-min), 0, 1, 0), BackgroundColor3 = Color3.fromRGB(200, 200, 200), Parent = slide, ZIndex = 9}, {create("UICorner", {CornerRadius = UDim.new(1, 0)})})
		UI_STORAGE[key] = UI_STORAGE[key] or {}
		table.insert(UI_STORAGE[key], {type = "slider", instance = fill, label = lbl, translationKey = key, min = min, max = max})
		local dragging = false
		slide.MouseButton1Down:Connect(function() dragging = true end)
		UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end)
		UserInputService.InputChanged:Connect(function(i)
			if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
				local percent = math.clamp((i.Position.X - slide.AbsolutePosition.X) / slide.AbsoluteSize.X, 0, 1)
				states[key] = math.floor(min + (max-min)*percent)
				lbl.Text = getText(key) .. ": " .. states[key]
				TweenService:Create(fill, TweenInfo.new(0.1), {Size = UDim2.new(percent, 0, 1, 0)}):Play()
				if cb then cb(states[key]) end
			end
		end)
	end

	-- Visuals
	createToggle(P_Visuals, "espGenerators", function() updateESPState() end)
	createToggle(P_Visuals, "espSurvivors", function() updateESPState() end)
	createToggle(P_Visuals, "espKiller", function() updateESPState() end)
	createToggle(P_Visuals, "espHooks", function() updateESPState() end)
	createToggle(P_Visuals, "espPallets", function() updateESPState() end)
	createToggle(P_Visuals, "espLevers", function() updateESPState() end)

	-- Movement
	createToggle(P_Movement, "speedEnabled")
	createSlider(P_Movement, 16, 100, 16, "speedValue")
	createToggle(P_Movement, "flyEnabled")
	createSlider(P_Movement, 16, 200, 50, "flySpeed")
	createToggle(P_Movement, "noclip")
	createToggle(P_Movement, "infJump")

	-- Teleport
	createAction(P_TP, "tpGen", tpToGenerator)
	createAction(P_TP, "tpExit", tpToExit)
	createAction(P_TP, "tpHook", tpToHook)
	createAction(P_TP, "tpKiller", tpToKiller)

	-- Misc
	createToggle(P_Misc, "fullbright", function() applyFullbright() end)
	createToggle(P_Misc, "antiAFK")
	createToggle(P_Misc, "autoSkillCheck")
	createSlider(P_Misc, 70, 120, 70, "fovValue")
	createToggle(P_Misc, "watermark", function(on) wmFrame.Visible = on end)

	-- Workers
	local fpsCount = 0
	local lastTick = tick()
	table.insert(activeConnections, RunService.RenderStepped:Connect(function()
		if not isScriptRunning then return end
		fpsCount = fpsCount + 1
		if states.watermark and tick() - lastTick >= 1 then
			wmFrame.Txt.Text = "HUBHUBHUB | FPS: " .. fpsCount .. " | Ping: " .. math.floor(player:GetNetworkPing()*1000) .. "ms"
			fpsCount = 0; lastTick = tick()
		end
	end))

	-- Settings
	local langBtn = create("TextButton", {Size = UDim2.new(0.98, 0, 0, 40), BackgroundColor3 = Color3.fromRGB(0, 100, 200), Text = getText("langBtn"), TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 14, Parent = P_Set, ZIndex = 7}, {create("UICorner", {CornerRadius = UDim.new(0, 8)})})
	langBtn.MouseButton1Click:Connect(function()
		states.language = states.language == "English" and "Russian" or "English"
		langBtn.Text = getText("langBtn")
		for _, tab in ipairs(TabBtns) do tab.instance.Text = getText(tab.key) end
		for k, arr in pairs(UI_STORAGE) do
			local txt = getText(k)
			for _, ui in ipairs(arr) do
				if ui.type == "button" or ui.type == "action" then ui.label.Text = txt
				elseif ui.type == "slider" then ui.label.Text = txt .. ": " .. states[k] end
			end
		end
	end)

	P_Visuals.Visible = true
	TweenService:Create(TabBtns[1].instance, TweenInfo.new(0.2), {TextColor3 = Color3.new(1,1,1)}):Play()
	local guiOpen = true
	local function anim(open)
		guiOpen = open
		if open then
			MiniButton.Visible = false; MainFrame.Visible = true; setSmartFade(MainFrame, false)
			TweenService:Create(MainFrame, TweenInfo.new(0.4, Enum.EasingStyle.Back), {Size = UDim2.new(0, 560, 0, 400), Position = UDim2.new(0.5, -280, 0.5, -200)}):Play()
		else
			local t = TweenService:Create(MainFrame, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Size = UDim2.new(0,0,0,0), Position = UDim2.new(0.5,0,0.5,0)})
			t:Play(); t.Completed:Connect(function() if not guiOpen then MainFrame.Visible = false; MiniButton.Visible = true end end)
		end
	end
	MiniButton.MouseButton1Click:Connect(function() anim(true) end)
	anim(true)

	TopBar.CloseBtn.MouseButton1Click:Connect(function()
		anim(false); task.wait(0.4)
		isScriptRunning = false
		stopFly()
		pcall(function() espFolder:Destroy() end)
		ScreenGui:Destroy()
		for _, conn in ipairs(activeConnections) do if conn.Connected then conn:Disconnect() end end
		table.clear(activeConnections)
	end)
	TopBar.MinBtn.MouseButton1Click:Connect(function() anim(false) end)

	table.insert(activeConnections, UserInputService.InputBegan:Connect(function(i, gp)
		if gp then return end
		if i.KeyCode == Enum.KeyCode.F2 then anim(not guiOpen) end
	end))

	print("HubHubHub DBD Loaded Successfully (Lag-free)")
	showNotification(getText("tipToggle"))
end

-- Запуск основного скрипта (авторизация уже подтверждена через VerifyAuth)
LoadMainScript()