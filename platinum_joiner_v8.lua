-- PLATINUM JOINER | v8 ($500 EDITION) | Steal a Brainrot

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local Camera = Workspace.CurrentCamera

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
	RunService.Heartbeat:Wait()
	LocalPlayer = Players.LocalPlayer
end

pcall(function()
	LocalPlayer:SetAttribute("PlatinumJoiner", true)
end)

local function resolveUiParent()
	if typeof(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and hui then return hui end
	end
	local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if pg then return pg end
	return CoreGui
end

local UiParent = resolveUiParent()

pcall(function()
	for _, c in ipairs({ UiParent, LocalPlayer:FindFirstChildOfClass("PlayerGui"), CoreGui }) do
		if c then
			local old = c:FindFirstChild("PlatinumJoinerGui")
			if old then old:Destroy() end
		end
	end
end)

local SAVE_FILE = "platinum_joiner_v8_cfg.json"
local memoryCfg = nil

local Theme = {
	Bg = Color3.fromRGB(11, 14, 22),
	Panel = Color3.fromRGB(17, 22, 34),
	Row = Color3.fromRGB(23, 30, 46),
	RowActive = Color3.fromRGB(28, 56, 96),
	Stroke = Color3.fromRGB(45, 58, 84),
	StrokeActive = Color3.fromRGB(88, 178, 255),
	Text = Color3.fromRGB(238, 244, 252),
	SubText = Color3.fromRGB(145, 162, 188),
	Accent = Color3.fromRGB(96, 186, 255),
	Success = Color3.fromRGB(72, 214, 152),
	Danger = Color3.fromRGB(224, 78, 102),
}

local State = {
	Open = true,
	ActiveTab = "Protect",
	-- Protections
	AntiRagdoll = false,
	AntiDie = true,
	AntiFling = false,
	AntiKick = false,
	AntiLag = false,
	AntiBee = false,
	AntiBan = false,
	InfiniteJump = false,
	SpeedBoost23 = false,
	FpsBoost = false,
	-- ESP, Best Brainrot Carpet/Clone, Steal, Server Lag & Underground Brainrot
	EspPlayers = false,
	EspBestBrainrot = false,
	AutoTpBestOnJoin = false,
	CarpetCloneToBest = false,
	AutoGrappleBest = false,
	AutoSteal = false,
	ServerLag = false,
	BrainrotUnderground = false,
	BunnyUserTag = true,
	-- Unlock Base GUI
	UnlockBaseGuiOpen = false,
	-- Admin & Aimbot
	AutoTouchAdmin = false,
	AdminSpammerGuiOpen = false,
	AdminAutoSpamLoop = false,
	AimbotLaser = false,
	-- Brainrot Joiner
	JoinerActive = false,
	MinValueThreshold = 23000000,
	MinValueLabel = "23M+",
	-- Side Buttons & Save
	LockSideButtons = false,
	SideButtons = {
		BrainrotUnderground = false,
		SpeedBoost23 = false,
		AutoTpBestOnJoin = false,
		CarpetCloneToBest = false,
		AutoGrappleBest = false,
		AutoSteal = false,
		ServerLag = false,
		UnlockBaseGuiOpen = false,
		AutoTouchAdmin = false,
		AimbotLaser = false,
		JoinerActive = false,
	},
	SideOffsets = {
		BrainrotUnderground = { x = -76, y = -194 },
		SpeedBoost23 = { x = -76, y = -160 },
		AutoTpBestOnJoin = { x = -76, y = -126 },
		CarpetCloneToBest = { x = -76, y = -92 },
		AutoGrappleBest = { x = -76, y = -58 },
		AutoSteal = { x = -76, y = -24 },
		ServerLag = { x = -76, y = 10 },
		UnlockBaseGuiOpen = { x = -76, y = 44 },
		AutoTouchAdmin = { x = -76, y = 78 },
		AimbotLaser = { x = -76, y = 112 },
		JoinerActive = { x = -76, y = 146 },
	},
	Status = "READY",
}

local serverLogs = {}
local scriptUsersList = { (LocalPlayer.DisplayName or LocalPlayer.Name) .. " (YOU)" }
local statusLbl = nil
local bestPillLbl = nil
local refreshCallbacks = {}
local autoTpDoneThisServer = false
local notifiedKey = nil
local stealProgress = 0
local stealTargetName = ""
local ownBaseAnchor = nil

local function setStatus(msg)
	State.Status = msg
	if statusLbl and statusLbl.Parent then
		statusLbl.Text = msg
	end
end

local function refreshAll()
	for _, fn in ipairs(refreshCallbacks) do
		pcall(fn)
	end
end

local function pushServerLog(entry)
	local stamp = os.date("%H:%M:%S")
	table.insert(serverLogs, 1, string.format("[%s] %s", stamp, tostring(entry)))
	if #serverLogs > 35 then
		table.remove(serverLogs, #serverLogs)
	end
	refreshAll()
end

local function saveSettings()
	local raw = HttpService:JSONEncode(State)
	memoryCfg = raw
	local ok = false
	if typeof(writefile) == "function" then
		ok = pcall(writefile, SAVE_FILE, raw)
	end
	setStatus(ok and "SAVED TO DISK" or "SAVED IN MEMORY")
end

local function loadSettings()
	local raw = nil
	if typeof(isfile) == "function" and typeof(readfile) == "function" then
		pcall(function()
			if isfile(SAVE_FILE) then raw = readfile(SAVE_FILE) end
		end)
	end
	raw = raw or memoryCfg
	if raw then
		local ok, data = pcall(HttpService.JSONDecode, HttpService, raw)
		if ok and type(data) == "table" then
			for k, v in pairs(data) do
				if State[k] ~= nil and type(v) == type(State[k]) then
					State[k] = v
				end
			end
			refreshAll()
			setStatus("CONFIG LOADED")
		end
	end
end

pcall(loadSettings)

--// HELPERS
local function getChar() return LocalPlayer.Character end
local function getHum()
	local c = getChar()
	return c and c:FindFirstChildOfClass("Humanoid") or nil
end
local function getRoot()
	local c = getChar()
	return c and (c:FindFirstChild("HumanoidRootPart") or c:FindFirstChildWhichIsA("BasePart")) or nil
end

local function getPos(inst)
	if not inst then return nil end
	if inst:IsA("BasePart") then return inst.Position end
	if inst:IsA("Attachment") then return inst.WorldPosition end
	if inst:IsA("Model") then
		local p = inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart")
		return p and p.Position
	end
	return nil
end

local function isOwnBrainrotOrBase(inst, pos)
	if not inst then return false end
	local cur = inst
	while cur and cur ~= Workspace do
		local n = cur.Name:lower()
		local ownerAttr = cur:GetAttribute("Owner") or cur:GetAttribute("OwnerName") or cur:GetAttribute("Player") or cur:GetAttribute("UserId")
		if ownerAttr == LocalPlayer.Name or ownerAttr == tostring(LocalPlayer.Name) or ownerAttr == LocalPlayer.UserId then
			return true
		end
		if n:find("yourbase", 1, true) or n:find("mybase", 1, true) or n:find("ownbase", 1, true) or n:find(LocalPlayer.Name:lower(), 1, true) then
			return true
		end
		cur = cur.Parent
	end
	if ownBaseAnchor and pos and (pos - ownBaseAnchor).Magnitude < 22 then
		return true
	end
	return false
end

local function hasBrainrotValueTag(inst)
	if not inst then return false, nil end
	local cur = inst
	for _ = 1, 5 do
		if not cur or cur == Workspace then break end
		for _, d in ipairs(cur:GetDescendants()) do
			if d:IsA("TextLabel") and d.Visible and d.Text ~= "" then
				local txt = d.Text
				if txt:find("/s", 1, true) or txt:find("%$") then
					return true, txt:gsub("<[^>]+>", ""):match("^%s*(.-)%s*$")
				end
			end
		end
		cur = cur.Parent
	end
	return false, nil
end

local function parseRateValue(str)
	if not str or str == "" then return 0, false end
	local clean = tostring(str):gsub(",", ""):gsub("%$", "")
	local hasPerSec = clean:lower():find("/s", 1, true) ~= nil
	local numStr, suffix = clean:match("([%d%.]+)%s*([KkMmBbTt]?)")
	local num = tonumber(numStr)
	if not num then return 0, hasPerSec end
	local mult = 1
	local s = (suffix or ""):upper()
	if s == "K" then mult = 1e3
	elseif s == "M" then mult = 1e6
	elseif s == "B" then mult = 1e9
	elseif s == "T" then mult = 1e12
	end
	return num * mult, hasPerSec
end

local function formatShortRate(val)
	if val >= 1e12 then return string.format("$%.2fT/s", val / 1e12):gsub("%.00T", "T") end
	if val >= 1e9 then return string.format("$%.2fB/s", val / 1e9):gsub("%.00B", "B") end
	if val >= 1e6 then return string.format("$%.1fM/s", val / 1e6):gsub("%.0M", "M") end
	if val >= 1e3 then return string.format("$%.1fK/s", val / 1e3):gsub("%.0K", "K") end
	return string.format("$%d/s", math.floor(val))
end

--// REAL BEST BRAINROT SCANNER (PRIORITIZES TRUE /s RATE & FILTERS DECOYS/UI)
local cachedBestBrainrot = nil
local lastBrainrotScan = 0

local function isDecoyOrNonBrainrotText(low)
	if low:find("timer", 1, true) or low:find("lock", 1, true) or low:find("unlock", 1, true)
		or low:find("buy", 1, true) or low:find("shop", 1, true) or low:find("rebirth", 1, true)
		or low:find("join", 1, true) or low:find("base", 1, true) or low:find("floor", 1, true)
		or low:find("collect", 1, true) or low:find("grab", 1, true) or low:find("place", 1, true)
		or low:find("secret", 1, true) or low:find("mythic", 1, true) or low:find("legendary", 1, true)
		or low:find("rare", 1, true) or low:find("common", 1, true) or low:find("god", 1, true)
		or low:find("bloodrot", 1, true) or low:find("gold", 1, true) or low:find("diamond", 1, true)
		or low:find("mutation", 1, true) or low:find("stock", 1, true) or low:find("server", 1, true)
	then
		return true
	end
	return false
end

local function scanBestBrainrot(force)
	local now = os.clock()
	if not force and cachedBestBrainrot and (now - lastBrainrotScan) < 0.45 then
		return cachedBestBrainrot
	end
	lastBrainrotScan = now

	local bestRate = nil
	local bestFallback = nil

	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc:IsA("BillboardGui") or desc:IsA("SurfaceGui") then
			if desc:IsDescendantOf(UiParent) or desc.Name:find("Platinum", 1, true) then
				continue
			end

			local texts = {}
			local topRateVal = 0
			local topRateStr = ""
			local foundPerSec = false

			local topAnyVal = 0
			local topAnyStr = ""

			for _, lbl in ipairs(desc:GetDescendants()) do
				if lbl:IsA("TextLabel") and lbl.Visible and lbl.Text ~= "" then
					local t = lbl.Text:gsub("<[^>]+>", ""):match("^%s*(.-)%s*$")
					if t ~= "" then
						table.insert(texts, t)
						if t:find("%$") or t:lower():find("/s", 1, true) then
							local val, isPerSec = parseRateValue(t)
							if val > 0 then
								if isPerSec then
									foundPerSec = true
									if val > topRateVal then
										topRateVal = val
										topRateStr = t
									end
								elseif val > topAnyVal then
									topAnyVal = val
									topAnyStr = t
								end
							end
						end
					end
				end
			end

			local effectiveVal = foundPerSec and topRateVal or topAnyVal
			local effectiveStr = foundPerSec and topRateStr or topAnyStr

			if effectiveVal > 0 then
				local targetInst = desc.Adornee
				if not targetInst or not targetInst:IsDescendantOf(Workspace) then
					targetInst = desc.Parent
				end
				local pos = getPos(targetInst)
				if targetInst and targetInst:IsDescendantOf(Workspace) and pos and not isOwnBrainrotOrBase(targetInst, pos) then
					local realName = nil
					for _, t in ipairs(texts) do
						local low = t:lower()
						if not t:find("%$") and not low:find("/s", 1, true) and not isDecoyOrNonBrainrotText(low) then
							realName = t
							break
						end
					end
					if not realName or realName == "" then
						local pName = targetInst.Parent and targetInst.Parent.Name or targetInst.Name
						realName = (not isDecoyOrNonBrainrotText(pName:lower())) and pName or targetInst.Name
					end

					local candidate = {
						name = realName,
						value = effectiveVal,
						rateText = effectiveStr ~= "" and effectiveStr or formatShortRate(effectiveVal),
						instance = targetInst,
						isPerSec = foundPerSec,
					}

					if foundPerSec then
						if not bestRate or candidate.value > bestRate.value then
							bestRate = candidate
						end
					elseif not bestFallback or candidate.value > bestFallback.value then
						bestFallback = candidate
					end
				end
			end
		end
	end

	local chosen = bestRate or bestFallback
	cachedBestBrainrot = chosen
	if bestPillLbl and bestPillLbl.Parent then
		bestPillLbl.Text = chosen and ("TOP: " .. chosen.name .. " • " .. chosen.rateText) or "TOP: SCANNING..."
	end
	return chosen
end

--// SCAN WHO ELSE IS USING THIS SCRIPT IN THE SERVER
local lastUserScan = 0
local function scanScriptUsers()
	local now = os.clock()
	if (now - lastUserScan) < 3.0 then return scriptUsersList end
	lastUserScan = now

	local found = { (LocalPlayer.DisplayName or LocalPlayer.Name) .. " (YOU)" }
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local detected = false
			if plr:GetAttribute("PlatinumJoiner") or plr:GetAttribute("UsingPlatinum") then
				detected = true
			end
			if not detected and plr.Character then
				for _, d in ipairs(plr.Character:GetDescendants()) do
					if d:IsA("BillboardGui") or d:IsA("TextLabel") then
						local txt = d:IsA("TextLabel") and d.Text:lower() or d.Name:lower()
						if txt:find("bunny user", 1, true) or txt:find("platinum", 1, true) then
							detected = true
							break
						end
					end
				end
			end
			if detected then
				table.insert(found, plr.DisplayName or plr.Name)
			end
		end
	end

	scriptUsersList = found
	return scriptUsersList
end

--// BUNNY USER OVERHEAD TAG ON PLAYER HEAD
local bunnyTagGui = nil
local function stepBunnyUserTag(char)
	if not State.BunnyUserTag or not char then
		if bunnyTagGui then pcall(function() bunnyTagGui:Destroy() end) bunnyTagGui = nil end
		return
	end
	local head = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
	if not head then return end

	if not bunnyTagGui or not bunnyTagGui.Parent or bunnyTagGui.Adornee ~= head then
		if bunnyTagGui then pcall(function() bunnyTagGui:Destroy() end) end
		local bb = Instance.new("BillboardGui")
		bb.Name = "PlatinumBunnyUserTag"
		bb.Size = UDim2.new(0, 112, 0, 20)
		bb.StudsOffset = Vector3.new(0, 2.7, 0)
		bb.AlwaysOnTop = true
		bb.Adornee = head
		bb.Parent = head

		local lbl = Instance.new("TextLabel", bb)
		lbl.Size = UDim2.new(1, 0, 1, 0)
		lbl.BackgroundColor3 = Theme.Bg
		lbl.BackgroundTransparency = 0.2
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 8
		lbl.TextColor3 = Theme.Accent
		lbl.Text = "BUNNY USER"
		Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 4)

		local st = Instance.new("UIStroke", lbl)
		st.Thickness = 1
		st.Color = Theme.StrokeActive

		bunnyTagGui = bb
	end
end

--// SCREEN GUI + STEAL BAR + NOTIFIER
local RootGui = Instance.new("ScreenGui")
RootGui.Name = "PlatinumJoinerGui"
RootGui.ResetOnSpawn = false
RootGui.DisplayOrder = 999999
RootGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
RootGui.IgnoreGuiInset = true
RootGui.Parent = UiParent

local StealBarHolder = Instance.new("Frame", RootGui)
StealBarHolder.Name = "PlatinumStealBar"
StealBarHolder.Size = UDim2.new(0, 256, 0, 24)
StealBarHolder.Position = UDim2.new(0.5, -128, 0, 10)
StealBarHolder.BackgroundColor3 = Theme.Bg
StealBarHolder.Visible = false
StealBarHolder.ZIndex = 55
Instance.new("UICorner", StealBarHolder).CornerRadius = UDim.new(0, 6)
local sbStroke = Instance.new("UIStroke", StealBarHolder)
sbStroke.Thickness = 1.4
sbStroke.Color = Theme.StrokeActive

local StealFill = Instance.new("Frame", StealBarHolder)
StealFill.Size = UDim2.new(0, 0, 1, -4)
StealFill.Position = UDim2.new(0, 2, 0, 2)
StealFill.BackgroundColor3 = Theme.RowActive
StealFill.BorderSizePixel = 0
StealFill.ZIndex = 56
Instance.new("UICorner", StealFill).CornerRadius = UDim.new(0, 4)

local StealLabel = Instance.new("TextLabel", StealBarHolder)
StealLabel.Size = UDim2.new(1, -8, 1, 0)
StealLabel.Position = UDim2.new(0, 4, 0, 0)
StealLabel.BackgroundTransparency = 1
StealLabel.Font = Enum.Font.GothamBold
StealLabel.TextSize = 8
StealLabel.TextColor3 = Theme.Text
StealLabel.Text = "AUTO STEAL: 0%"
StealLabel.ZIndex = 57

local NotifierFrame = Instance.new("Frame", RootGui)
NotifierFrame.Name = "PlatinumNotifier"
NotifierFrame.Size = UDim2.new(0, 286, 0, 38)
NotifierFrame.Position = UDim2.new(0.5, -143, 0, -54)
NotifierFrame.BackgroundColor3 = Theme.Bg
NotifierFrame.Visible = false
NotifierFrame.ZIndex = 60
Instance.new("UICorner", NotifierFrame).CornerRadius = UDim.new(0, 7)
local notifStroke = Instance.new("UIStroke", NotifierFrame)
notifStroke.Thickness = 1.5
notifStroke.Color = Theme.StrokeActive

local NotifTop = Instance.new("TextLabel", NotifierFrame)
NotifTop.Size = UDim2.new(1, -10, 0, 14)
NotifTop.Position = UDim2.new(0, 5, 0, 2)
NotifTop.BackgroundTransparency = 1
NotifTop.Font = Enum.Font.GothamBold
NotifTop.TextSize = 8
NotifTop.TextColor3 = Theme.Success
NotifTop.TextXAlignment = Enum.TextXAlignment.Left
NotifTop.Text = "REAL BEST BRAINROT FOUND"
NotifTop.ZIndex = 61

local NotifMsg = Instance.new("TextLabel", NotifierFrame)
NotifMsg.Size = UDim2.new(1, -10, 0, 18)
NotifMsg.Position = UDim2.new(0, 5, 0, 17)
NotifMsg.BackgroundTransparency = 1
NotifMsg.Font = Enum.Font.GothamBold
NotifMsg.TextSize = 9
NotifMsg.TextColor3 = Theme.Text
NotifMsg.TextXAlignment = Enum.TextXAlignment.Left
NotifMsg.Text = ""
NotifMsg.ZIndex = 61

local function showNotifier(realName, rateText)
	NotifierFrame.Visible = true
	NotifMsg.Text = string.format("%s  •  %s", tostring(realName), tostring(rateText))
	pcall(function()
		TweenService:Create(NotifierFrame, TweenInfo.new(0.22), {
			Position = UDim2.new(0.5, -143, 0, 40),
		}):Play()
	end)
	task.delay(5.5, function()
		if NotifierFrame and NotifierFrame.Parent then
			pcall(function()
				TweenService:Create(NotifierFrame, TweenInfo.new(0.22), {
					Position = UDim2.new(0.5, -143, 0, -54),
				}):Play()
			end)
		end
	end)
end

--// ANTI KICK / ANTI BAN HOOKS
pcall(function()
	local mt = getrawmetatable and getrawmetatable(game)
	if mt and typeof(newcclosure) == "function" then
		local oldNamecall = mt.__namecall
		setreadonly(mt, false)
		mt.__namecall = newcclosure(function(self, ...)
			local method = getnamecallmethod and getnamecallmethod() or ""
			if (State.AntiKick or State.AntiBan) and self == LocalPlayer and (method == "Kick" or method == "kick") then
				return nil
			end
			return oldNamecall(self, ...)
		end)
		setreadonly(mt, true)
	end
end)

pcall(function()
	local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if pg then
		pg.DescendantAdded:Connect(function(d)
			if not (State.AntiKick or State.AntiBan) then return end
			if d:IsA("ScreenGui") or d:IsA("Frame") then
				local low = d.Name:lower()
				if low:find("kick") or low:find("ban") then
					pcall(function() d.Visible = false end)
				end
			end
		end)
	end
end)

--// ANTI-DIE + PROTECTIONS + INFINITE JUMP + SPEED 23 + FPS BOOST
local hookedHums = setmetatable({}, { __mode = "k" })
local lastAntiLag = 0

local function stabilizeHumanoid(hum)
	if not hum or not hum.Parent then return end
	pcall(function()
		hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
		hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
		hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
		hum.BreakJointsOnDeath = false
		if hum.MaxHealth <= 0 or hum.MaxHealth ~= hum.MaxHealth then hum.MaxHealth = 100 end
		if hum.Health <= 0 or hum.Health ~= hum.Health or hum.Health < hum.MaxHealth then
			hum.Health = hum.MaxHealth
		end
		local st = hum:GetState()
		if st == Enum.HumanoidStateType.Dead or st == Enum.HumanoidStateType.FallingDown then
			hum:ChangeState(Enum.HumanoidStateType.Running)
		end
	end)
end

local function hookNoDie(hum)
	if not hum or hookedHums[hum] then return end
	hookedHums[hum] = true
	stabilizeHumanoid(hum)
	pcall(function()
		hum.HealthChanged:Connect(function()
			if State.AntiDie and hum.Parent then
				stabilizeHumanoid(hum)
			end
		end)
		hum.Died:Connect(function()
			if State.AntiDie and hum.Parent then
				stabilizeHumanoid(hum)
			end
		end)
		hum.StateChanged:Connect(function(_, newState)
			if State.AntiDie and hum.Parent and (newState == Enum.HumanoidStateType.Dead or newState == Enum.HumanoidStateType.FallingDown) then
				stabilizeHumanoid(hum)
			end
		end)
	end)
end

local function stepProtections(char, hum, root)
	if not char or not hum or not root then return end

	if State.AntiDie then
		hookNoDie(hum)
		stabilizeHumanoid(hum)
		if root.Position.Y < -45 then
			local safeSpot = ownBaseAnchor and (ownBaseAnchor + Vector3.new(0, 4, 0)) or (root.Position + Vector3.new(0, 55, 0))
			pcall(function()
				root.AssemblyLinearVelocity = Vector3.zero
				root.AssemblyAngularVelocity = Vector3.zero
				root.CFrame = CFrame.new(safeSpot)
			end)
		end
	end

	if State.AntiRagdoll or State.AntiBee then
		pcall(function()
			if hum.PlatformStand then hum.PlatformStand = false end
			if State.AntiRagdoll and hum.Sit then hum.Sit = false end
		end)
		if State.AntiBee then
			for _, d in ipairs(char:GetDescendants()) do
				if d:IsA("BodyVelocity") or d:IsA("BodyGyro") or d:IsA("LinearVelocity") or d:IsA("AngularVelocity") or d:IsA("VectorForce") then
					local low = d.Name:lower()
					if low:find("bee") or low:find("sting") or low:find("stun") or low:find("knock") then
						pcall(function() d:Destroy() end)
					end
				end
			end
		end
	end

	if State.AntiFling then
		pcall(function()
			if root.AssemblyAngularVelocity.Magnitude > 12 then
				root.AssemblyAngularVelocity = Vector3.zero
			end
			if root.AssemblyLinearVelocity.Magnitude > 130 then
				root.AssemblyLinearVelocity = root.AssemblyLinearVelocity.Unit * 45
			end
		end)
	end

	if State.SpeedBoost23 then
		pcall(function() hum.WalkSpeed = 23 end)
	end

	if State.FpsBoost and typeof(setfpscap) == "function" then
		pcall(setfpscap, 240)
	end

	if State.AntiLag then
		local now = os.clock()
		if (now - lastAntiLag) > 2.5 then
			lastAntiLag = now
			pcall(function()
				for _, d in ipairs(Workspace:GetDescendants()) do
					if d:IsA("ParticleEmitter") and not d:IsDescendantOf(char) and d.Rate > 120 then
						d.Rate = 35
					end
				end
			end)
		end
	end
end

local lastJump = 0
UserInputService.JumpRequest:Connect(function()
	if not State.InfiniteJump then return end
	local now = os.clock()
	if (now - lastJump) < 0.22 then return end
	lastJump = now

	local hum = getHum()
	local root = getRoot()
	if hum and root then
		pcall(function()
			local v = root.AssemblyLinearVelocity
			root.AssemblyLinearVelocity = Vector3.new(v.X, math.max(v.Y, 46), v.Z)
			if hum:GetState() == Enum.HumanoidStateType.Freefall then
				hum:ChangeState(Enum.HumanoidStateType.Jumping)
			end
		end)
	end
end)

--// UNDERGROUND + INVISIBLE BRAINROT (KEEPS PLAYER VISIBLE; LOWERS & HIDES BRAINROT)
local savedUndergroundOffsets = {}
local hiddenBrainrotParts = {}
local lastUndergroundScan = 0

local function isBrainrotTag(nameLow)
	return nameLow:find("brainrot", 1, true)
		or nameLow:find("stolen", 1, true)
		or nameLow:find("carry", 1, true)
		or nameLow:find("rot", 1, true)
end

local function restoreUndergroundAndHidden()
	for m, c0 in pairs(savedUndergroundOffsets) do
		if m and m.Parent then
			pcall(function() m.C0 = c0 end)
		end
	end
	table.clear(savedUndergroundOffsets)

	for part, prevTrans in pairs(hiddenBrainrotParts) do
		if part and part.Parent then
			pcall(function() part.LocalTransparencyModifier = prevTrans end)
		end
	end
	table.clear(hiddenBrainrotParts)
end

local function hideAndLowerPart(part)
	if not part or not part:IsA("BasePart") or part.Name == "HumanoidRootPart" then return end
	if hiddenBrainrotParts[part] == nil then
		hiddenBrainrotParts[part] = part.LocalTransparencyModifier
	end
	pcall(function()
		part.LocalTransparencyModifier = 1
	end)
end

local function stepBrainrotUnderground()
	local char = getChar()
	local root = getRoot()
	if not State.BrainrotUnderground or not char or not root then
		restoreUndergroundAndHidden()
		return
	end

	local now = os.clock()
	if (now - lastUndergroundScan) < 0.06 then return end
	lastUndergroundScan = now

	-- Keep player character body visible
	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
			if not isBrainrotTag(part.Name:lower()) and hiddenBrainrotParts[part] == nil then
				pcall(function()
					part.LocalTransparencyModifier = 0
				end)
			end
		end
	end

	-- Shift carried/attached Brainrot joints downward & hide Brainrot parts
	for _, m in ipairs(char:GetDescendants()) do
		if m:IsA("Motor6D") or m:IsA("Weld") or m:IsA("WeldConstraint") then
			local p1 = m.Part1
			local tag = ((p1 and p1.Name:lower()) or "") .. " " .. m.Name:lower()
			if isBrainrotTag(tag) or tag:find("handle", 1, true) or tag:find("item", 1, true) then
				if (m:IsA("Motor6D") or m:IsA("Weld")) and not savedUndergroundOffsets[m] then
					savedUndergroundOffsets[m] = m.C0
					pcall(function()
						m.C0 = m.C0 * CFrame.new(0, -4.2, 0)
					end)
				end
				hideAndLowerPart(p1)
			end
		end
	end

	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" and isBrainrotTag(part.Name:lower()) then
			hideAndLowerPart(part)
		end
	end
end

--// FAST CARPET TP + CLONE WALL BYPASS TO REAL BEST BRAINROT
local function equipMatchingTool(keyword)
	local char = getChar()
	if not char then return nil end
	local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
	local found = nil
	if bp then
		for _, t in ipairs(bp:GetChildren()) do
			if t:IsA("Tool") and t.Name:lower():find(keyword, 1, true) then
				found = t
				break
			end
		end
	end
	if not found then
		for _, t in ipairs(char:GetChildren()) do
			if t:IsA("Tool") and t.Name:lower():find(keyword, 1, true) then
				found = t
				break
			end
		end
	end
	if found and found.Parent == bp then
		pcall(function() found.Parent = char end)
	end
	return found
end

local function fireCloneAction(targetPos)
	local cloneTool = equipMatchingTool("clone")
	if cloneTool then
		pcall(function() cloneTool:Activate() end)
	end
	for _, rem in ipairs(ReplicatedStorage:GetDescendants()) do
		if rem:IsA("RemoteEvent") and rem.Name:lower():find("clone", 1, true) then
			pcall(function() rem:FireServer(targetPos) end)
		end
	end
end

local function fireSingleGrappleOnce(targetPos)
	local char = getChar()
	local root = getRoot()
	if not char or not root or not targetPos then return end

	local grappleTool = equipMatchingTool("grapple")
	local fired = false
	for _, rem in ipairs(ReplicatedStorage:GetDescendants()) do
		if rem:IsA("RemoteEvent") then
			local rn = rem.Name:lower()
			if rn:find("grapple", 1, true) or rn:find("hook", 1, true) then
				pcall(function() rem:FireServer(targetPos) end)
				fired = true
			end
		end
	end
	if grappleTool then
		pcall(function() grappleTool:Activate() end)
		fired = true
	end
	if not fired then
		local dir = (targetPos - root.Position)
		if dir.Magnitude > 1 then
			pcall(function()
				root.AssemblyLinearVelocity = dir.Unit * math.min(dir.Magnitude * 5.0, 140) + Vector3.new(0, 16, 0)
			end)
		end
	end
end

local activeCarpetTask = false

local function tpToBestBrainrotFastCarpet()
	local best = scanBestBrainrot(true)
	if not best or not best.instance then
		setStatus("NO BRAINROT FOUND")
		return
	end

	local root = getRoot()
	local char = getChar()
	local targetPos = getPos(best.instance)
	if not root or not targetPos then return end

	if State.AutoGrappleBest then
		fireSingleGrappleOnce(targetPos)
	end

	local carpetTool = equipMatchingTool("carpet")
	if carpetTool then
		pcall(function() carpetTool:Activate() end)
	end

	if activeCarpetTask then return end
	activeCarpetTask = true

	task.spawn(function()
		local deadline = os.clock() + 0.42
		while os.clock() < deadline do
			local r = getRoot()
			local c = getChar()
			local curPos = getPos(best.instance) or targetPos
			if not r or not c then break end

			local toTarget = curPos - r.Position
			local dist = toTarget.Magnitude
			if dist <= 5.0 then
				break
			end

			local stepDir = toTarget.Unit
			local rayParams = RaycastParams.new()
			rayParams.FilterType = Enum.RaycastFilterType.Exclude
			rayParams.FilterDescendantsInstances = { c }
			local wallHit = Workspace:Raycast(r.Position + Vector3.new(0, 1, 0), stepDir * 8.5, rayParams)

			if wallHit then
				fireCloneAction(curPos)
				local safePos = curPos + Vector3.new(0, 2.4, 3.0)
				pcall(function()
					r.AssemblyLinearVelocity = Vector3.zero
					r.CFrame = CFrame.new(safePos, curPos)
				end)
				break
			else
				local nextPos = r.Position + stepDir * math.min(dist, 56) + Vector3.new(0, 1.4, 0)
				pcall(function()
					r.AssemblyLinearVelocity = stepDir * 155 + Vector3.new(0, 14, 0)
					r.CFrame = CFrame.lookAt(nextPos, curPos)
				end)
			end
			task.wait(0.015)
		end

		local finalRoot = getRoot()
		local finalPos = getPos(best.instance) or targetPos
		if finalRoot and finalPos then
			pcall(function()
				finalRoot.AssemblyLinearVelocity = Vector3.zero
				finalRoot.AssemblyAngularVelocity = Vector3.zero
				finalRoot.CFrame = CFrame.new(finalPos + Vector3.new(0, 2.4, 3.0), finalPos)
			end)
		end

		activeCarpetTask = false
		setStatus("BEST: " .. best.name .. " (" .. best.rateText .. ")")
	end)
end

--// UNLOCK BASE 1 / 2 / 3 FOR CURRENT BASE
local function findCurrentBaseContext(rootPos)
	if not rootPos then return nil, nil end
	local bestObj, bestDist = nil, 75
	for _, d in ipairs(Workspace:GetDescendants()) do
		if d:IsA("BasePart") or d:IsA("Model") then
			local low = d.Name:lower()
			if low:find("base", 1, true) or low:find("plot", 1, true) or low:find("floor", 1, true) then
				local p = getPos(d)
				if p then
					local dist = (p - rootPos).Magnitude
					if dist < bestDist then
						bestDist = dist
						bestObj = d
					end
				end
			end
		end
	end
	return bestObj, (bestObj and getPos(bestObj) or rootPos)
end

local function triggerUnlockForFloor(floorNum)
	local root = getRoot()
	if not root then return end
	local baseObj, basePos = findCurrentBaseContext(root.Position)
	local floorTag = tostring(floorNum)
	local triggered = 0

	local searchRoots = {}
	if baseObj then table.insert(searchRoots, baseObj) end
	table.insert(searchRoots, Workspace)

	for _, sr in ipairs(searchRoots) do
		for _, desc in ipairs(sr:GetDescendants()) do
			local p = getPos(desc.Parent) or getPos(desc)
			local nearBase = (not basePos) or (p and (p - basePos).Magnitude < 65)
			if nearBase then
				local fullName = (desc.Name .. " " .. (desc.Parent and desc.Parent.Name or "")):lower()
				local promptText = ""
				if desc:IsA("ProximityPrompt") then
					promptText = (desc.ActionText .. " " .. desc.ObjectText):lower()
				end
				if (fullName:find("unlock", 1, true) or promptText:find("unlock", 1, true) or fullName:find("buy", 1, true) or promptText:find("buy", 1, true))
					and (fullName:find(floorTag, 1, true) or promptText:find(floorTag, 1, true) or not baseObj)
				then
					if desc:IsA("ProximityPrompt") and desc.Enabled then
						pcall(function()
							if typeof(fireproximityprompt) == "function" then
								fireproximityprompt(desc)
							else
								desc:InputHoldBegin()
								task.delay(0.05, function() pcall(function() desc:InputHoldEnd() end) end)
							end
						end)
						triggered += 1
					elseif desc:IsA("ClickDetector") and typeof(fireclickdetector) == "function" then
						pcall(function() fireclickdetector(desc) end)
						triggered += 1
					end
				end
			end
		end
		if baseObj and triggered > 0 then break end
	end

	for _, rem in ipairs(ReplicatedStorage:GetDescendants()) do
		if rem:IsA("RemoteEvent") then
			local rn = rem.Name:lower()
			if rn:find("unlock", 1, true) or (rn:find("base", 1, true) and rn:find("buy", 1, true)) then
				pcall(function() rem:FireServer(floorNum, baseObj) end)
				triggered += 1
			end
		end
	end

	setStatus(string.format("UNLOCK BASE %d (%d)", floorNum, triggered))
end

--// LAG-FREE AUTO STEAL
local lastStealTick = 0
local cachedInteractables = {}
local lastInteractCache = 0

local function refreshNearbyInteractables(rootPos)
	local now = os.clock()
	if (now - lastInteractCache) < 1.2 then return end
	lastInteractCache = now
	table.clear(cachedInteractables)
	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc:IsA("ProximityPrompt") or desc:IsA("ClickDetector") then
			local pPos = getPos(desc.Parent)
			if pPos and (pPos - rootPos).Magnitude < 45 and not isOwnBrainrotOrBase(desc.Parent, pPos) then
				local isBr, brTag = hasBrainrotValueTag(desc.Parent)
				if isBr then
					table.insert(cachedInteractables, {
						inst = desc,
						pos = pPos,
						tag = brTag or ((desc.Parent and desc.Parent.Name) or "BRAINROT"),
						isPrompt = desc:IsA("ProximityPrompt"),
					})
				end
			end
		end
	end
end

local function stepAutoSteal(root)
	if not State.AutoSteal or not root then
		StealBarHolder.Visible = false
		stealProgress = 0
		return
	end

	StealBarHolder.Visible = true
	local now = os.clock()
	if (now - lastStealTick) < 0.25 then return end
	lastStealTick = now

	refreshNearbyInteractables(root.Position)

	local nearest = nil
	local bestDist = 26
	for _, entry in ipairs(cachedInteractables) do
		if entry.inst and entry.inst.Parent then
			if (not entry.isPrompt) or entry.inst.Enabled then
				local d = (entry.pos - root.Position).Magnitude
				if d < bestDist then
					bestDist = d
					nearest = entry
				end
			end
		end
	end

	if nearest then
		stealTargetName = nearest.tag
		stealProgress = math.min(100, stealProgress + 16)
		pcall(function()
			if nearest.isPrompt then
				if typeof(fireproximityprompt) == "function" then
					fireproximityprompt(nearest.inst)
				else
					nearest.inst:InputHoldBegin()
					task.delay(0.04, function() pcall(function() nearest.inst:InputHoldEnd() end) end)
				end
			elseif typeof(fireclickdetector) == "function" then
				fireclickdetector(nearest.inst)
			end
		end)
		if stealProgress >= 100 then
			stealProgress = 25
		end
	else
		stealProgress = math.max(0, stealProgress - 10)
	end

	StealFill.Size = UDim2.new(math.clamp(stealProgress / 100, 0, 1), -4, 1, -4)
	if stealTargetName ~= "" and stealProgress > 0 then
		StealLabel.Text = string.format("GRABBING %s  •  %d%%", stealTargetName, math.floor(stealProgress))
	else
		StealLabel.Text = "AUTO STEAL: SCANNING"
	end
end

--// SERVER LAG
local lastServerLagBurst = 0
local cachedRemotes = nil
local lastRemoteCache = 0

local function getRemotesCached()
	local now = os.clock()
	if cachedRemotes and (now - lastRemoteCache) < 6 then return cachedRemotes end
	lastRemoteCache = now
	local list = {}
	for _, r in ipairs(ReplicatedStorage:GetDescendants()) do
		if r:IsA("RemoteEvent") or r:IsA("UnreliableRemoteEvent") then
			table.insert(list, r)
		end
	end
	cachedRemotes = list
	return cachedRemotes
end

local function stepServerLag()
	if not State.ServerLag then return end
	local now = os.clock()
	if (now - lastServerLagBurst) < 0.08 then return end
	lastServerLagBurst = now

	local remotes = getRemotesCached()
	local payload = string.rep("P", 2400)
	for i = 1, math.min(#remotes, 14) do
		local rem = remotes[i]
		if rem and rem.Parent then
			pcall(function()
				if rem:IsA("UnreliableRemoteEvent") then
					rem:FireServer(payload, payload, tick())
				else
					rem:FireServer(payload, tick())
				end
			end)
		end
	end
end

--// ESP PLAYERS & BEST BRAINROT
local playerEspMap = {}
local brainrotEspHl, brainrotEspBb = nil, nil
local lastEspUpdate = 0

local function clearPlayerEsp()
	for plr, e in pairs(playerEspMap) do
		if e.hl then pcall(function() e.hl:Destroy() end) end
		if e.bb then pcall(function() e.bb:Destroy() end) end
		playerEspMap[plr] = nil
	end
end

local function clearBrainrotEsp()
	if brainrotEspHl then pcall(function() brainrotEspHl:Destroy() end) brainrotEspHl = nil end
	if brainrotEspBb then pcall(function() brainrotEspBb:Destroy() end) brainrotEspBb = nil end
end

local function stepEsps(myRoot)
	local now = os.clock()
	if (now - lastEspUpdate) < 0.35 then return end
	lastEspUpdate = now

	if State.EspPlayers then
		local seen = {}
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and plr.Character then
				local pRoot = plr.Character:FindFirstChild("HumanoidRootPart")
				local head = plr.Character:FindFirstChild("Head") or pRoot
				if pRoot and head then
					seen[plr] = true
					local e = playerEspMap[plr]
					if not e then
						e = {}
						local hl = Instance.new("Highlight")
						hl.FillColor = Theme.RowActive
						hl.OutlineColor = Theme.StrokeActive
						hl.FillTransparency = 0.68
						hl.Parent = plr.Character

						local bb = Instance.new("BillboardGui")
						bb.Size = UDim2.new(0, 136, 0, 18)
						bb.StudsOffset = Vector3.new(0, 3.2, 0)
						bb.AlwaysOnTop = true
						bb.Adornee = head
						bb.Parent = head

						local lbl = Instance.new("TextLabel", bb)
						lbl.Name = "NameTag"
						lbl.Size = UDim2.new(1, 0, 1, 0)
						lbl.BackgroundTransparency = 1
						lbl.Font = Enum.Font.GothamBold
						lbl.TextSize = 8
						lbl.TextColor3 = Theme.Text

						e.hl, e.bb = hl, bb
						playerEspMap[plr] = e
					end
					local lbl = e.bb and e.bb:FindFirstChild("NameTag")
					if lbl then
						local dist = myRoot and math.floor((pRoot.Position - myRoot.Position).Magnitude) or 0
						lbl.Text = string.format("%s [%dm]", plr.DisplayName or plr.Name, dist)
					end
				end
			end
		end
		for plr, e in pairs(playerEspMap) do
			if not seen[plr] then
				if e.hl then pcall(function() e.hl:Destroy() end) end
				if e.bb then pcall(function() e.bb:Destroy() end) end
				playerEspMap[plr] = nil
			end
		end
	else
		clearPlayerEsp()
	end

	if State.EspBestBrainrot then
		local best = scanBestBrainrot(false)
		if best and best.instance and best.instance.Parent then
			if not brainrotEspHl or brainrotEspHl.Parent ~= best.instance then
				clearBrainrotEsp()
				local hl = Instance.new("Highlight")
				hl.FillColor = Theme.RowActive
				hl.OutlineColor = Theme.Success
				hl.FillTransparency = 0.42
				hl.Parent = best.instance
				brainrotEspHl = hl

				local bb = Instance.new("BillboardGui")
				bb.Size = UDim2.new(0, 190, 0, 20)
				bb.StudsOffset = Vector3.new(0, 4.4, 0)
				bb.AlwaysOnTop = true
				bb.Adornee = best.instance
				bb.Parent = best.instance

				local lbl = Instance.new("TextLabel", bb)
				lbl.Name = "BestTag"
				lbl.Size = UDim2.new(1, 0, 1, 0)
				lbl.BackgroundColor3 = Theme.Bg
				lbl.BackgroundTransparency = 0.2
				lbl.Font = Enum.Font.GothamBold
				lbl.TextSize = 8
				lbl.TextColor3 = Theme.Success
				Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 4)
				brainrotEspBb = bb
			end
			local lbl = brainrotEspBb and brainrotEspBb:FindFirstChild("BestTag")
			if lbl then
				lbl.Text = string.format("TOP: %s (%s)", best.name, best.rateText)
			end
		else
			clearBrainrotEsp()
		end
	else
		clearBrainrotEsp()
	end
end

--// ADMIN SPAMMER + TOUCH TRIGGER
local adminCmds = { ";jail", ";freeze", ";ragdoll", ";fling", ";blind", ";spin", ";tiny", ";inverse" }

local function sendChatCmd(msg)
	pcall(function()
		local tcs = game:GetService("TextChatService")
		if tcs.ChatVersion == Enum.ChatVersion.TextChatService then
			local ch = tcs:FindFirstChild("TextChannels")
			local gen = ch and (ch:FindFirstChild("RBXGeneral") or ch:FindFirstChildWhichIsA("TextChannel"))
			if gen and typeof(gen.SendAsync) == "function" then
				gen:SendAsync(msg)
			end
		end
	end)
end

local function fireThreeRandomAdmin(targetPlr)
	if not targetPlr then return end
	local pool = table.clone(adminCmds)
	for _ = 1, 3 do
		if #pool == 0 then break end
		local cmd = table.remove(pool, math.random(1, #pool))
		sendChatCmd(cmd .. " " .. targetPlr.Name)
	end
	setStatus("ADMIN x3 -> " .. targetPlr.Name)
end

UserInputService.InputBegan:Connect(function(inp, processed)
	if processed or not State.AutoTouchAdmin then return end
	if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType.MouseButton1 then
		if not Camera then return end
		local ray = Camera:ScreenPointToRay(inp.Position.X, inp.Position.Y)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		if getChar() then params.FilterDescendantsInstances = { getChar() } end
		local res = Workspace:Raycast(ray.Origin, ray.Direction * 120, params)
		if res and res.Instance then
			local model = res.Instance:FindFirstAncestorOfClass("Model")
			local plr = model and Players:GetPlayerFromCharacter(model)
			if plr and plr ~= LocalPlayer then
				fireThreeRandomAdmin(plr)
			end
		end
	end
end)

--// AIMBOT LASER
local laserPart = nil
local function clearLaser()
	if laserPart then pcall(function() laserPart:Destroy() end) laserPart = nil end
end

local function findClosestPlayer(myRoot)
	if not myRoot then return nil, nil end
	local bestPlr, bestRoot, bestDist = nil, nil, math.huge
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			local r = plr.Character:FindFirstChild("HumanoidRootPart")
			local h = plr.Character:FindFirstChildOfClass("Humanoid")
			if r and (not h or h.Health > 0) then
				local d = (r.Position - myRoot.Position).Magnitude
				if d < bestDist then
					bestDist = d
					bestPlr = plr
					bestRoot = r
				end
			end
		end
	end
	return bestPlr, bestRoot
end

local function stepAimbotLaser(myRoot)
	if not State.AimbotLaser or not myRoot then
		clearLaser()
		return
	end
	local targetPlr, targetRoot = findClosestPlayer(myRoot)
	if not targetPlr or not targetRoot then
		clearLaser()
		return
	end

	local aimHead = targetPlr.Character and (targetPlr.Character:FindFirstChild("Head") or targetRoot)
	if aimHead and Camera then
		pcall(function()
			Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, aimHead.Position)
		end)
	end

	if not laserPart or not laserPart.Parent then
		local p = Instance.new("Part")
		p.Name = "PlatinumAimbotLaser"
		p.Anchored = true
		p.CanCollide = false
		p.Material = Enum.Material.Neon
		p.Color = Theme.StrokeActive
		p.Parent = Workspace
		laserPart = p
	end

	local p0 = myRoot.Position
	local p1 = aimHead.Position
	local dist = (p1 - p0).Magnitude
	laserPart.Size = Vector3.new(0.14, 0.14, dist)
	laserPart.CFrame = CFrame.lookAt(p0, p1) * CFrame.new(0, 0, -dist / 2)
end

--// BRAINROT JOINER + LOGS
local lastHopAttempt = 0
local lastLogScan = 0

local function serverHopToNext()
	local now = os.clock()
	if (now - lastHopAttempt) < 5.0 then return end
	lastHopAttempt = now
	pushServerLog("No match >= " .. State.MinValueLabel .. " -> hopping")
	setStatus("HOPPING SERVER...")

	task.spawn(function()
		local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Desc&limit=50", game.PlaceId)
		local ok, raw = pcall(function() return game:HttpGet(url) end)
		if ok and raw then
			local okJ, parsed = pcall(HttpService.JSONDecode, HttpService, raw)
			if okJ and parsed and type(parsed.data) == "table" then
				local candidates = {}
				for _, srv in ipairs(parsed.data) do
					if srv.id and srv.id ~= game.JobId and (srv.playing or 0) < (srv.maxPlayers or 99) then
						table.insert(candidates, srv.id)
					end
				end
				if #candidates > 0 then
					local pick = candidates[math.random(1, #candidates)]
					pcall(function()
						TeleportService:TeleportToPlaceInstance(game.PlaceId, pick, LocalPlayer)
					end)
					return
				end
			end
		end
		pcall(function()
			TeleportService:Teleport(game.PlaceId, LocalPlayer)
		end)
	end)
end

local function stepJoinerAndLogs()
	scanScriptUsers()
	local now = os.clock()
	if (now - lastLogScan) > 2.2 then
		lastLogScan = now
		local best = scanBestBrainrot(true)
		if best then
			pushServerLog(string.format("%s (%s)", best.name, best.rateText))
		elseif State.JoinerActive then
			pushServerLog("Scanned server: 0 Brainrots")
		end
	end

	local best = scanBestBrainrot(false)
	if best and best.value >= State.MinValueThreshold then
		local key = best.name .. "_" .. tostring(best.value)
		if notifiedKey ~= key then
			notifiedKey = key
			showNotifier(best.name, best.rateText)
			pushServerLog("FOUND: " .. best.name .. " " .. best.rateText)
			setStatus("FOUND: " .. best.name .. " (" .. best.rateText .. ")")
		end
		if State.JoinerActive then
			State.JoinerActive = false
			refreshAll()
			tpToBestBrainrotFastCarpet()
		end
	elseif State.JoinerActive then
		serverHopToNext()
	end
end

--// DRAG HELPER
local function makeDraggable(handle, target, lockGetter, onMoved)
	local activeInp, p0, t0, moved = nil, nil, nil, false
	handle.InputBegan:Connect(function(inp)
		if lockGetter and lockGetter() then return end
		if not activeInp and (inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType.MouseButton1) then
			activeInp = inp
			p0 = inp.Position
			t0 = target.Position
			moved = false
		end
	end)
	UserInputService.InputChanged:Connect(function(inp)
		if activeInp and inp == activeInp and (inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType.MouseMovement) then
			if lockGetter and lockGetter() then activeInp = nil return end
			local d = inp.Position - p0
			if d.Magnitude > 4 then moved = true end
			target.Position = UDim2.new(t0.X.Scale, t0.X.Offset + d.X, t0.Y.Scale, t0.Y.Offset + d.Y)
		end
	end)
	UserInputService.InputEnded:Connect(function(inp)
		if activeInp and inp == activeInp then
			activeInp = nil
			if moved and onMoved then onMoved(target.Position) end
		end
	end)
	return function() return moved end
end

--// TOP-LEFT AIMBOT LASER BUTTON
local TopLeftLaserBtn = Instance.new("TextButton", RootGui)
TopLeftLaserBtn.Name = "TopLeftAimbotLaserBtn"
TopLeftLaserBtn.Size = UDim2.new(0, 118, 0, 22)
TopLeftLaserBtn.Position = UDim2.new(0, 10, 0, 48)
TopLeftLaserBtn.Font = Enum.Font.GothamBold
TopLeftLaserBtn.TextSize = 7
TopLeftLaserBtn.ZIndex = 35
Instance.new("UICorner", TopLeftLaserBtn).CornerRadius = UDim.new(0, 6)
local tlStroke = Instance.new("UIStroke", TopLeftLaserBtn)
tlStroke.Thickness = 1.2
TopLeftLaserBtn.MouseButton1Click:Connect(function()
	State.AimbotLaser = not State.AimbotLaser
	if not State.AimbotLaser then clearLaser() end
	refreshAll()
end)

--// MAIN PLATINUM JOINER v8 WINDOW
local ReopenBtn = Instance.new("TextButton", RootGui)
ReopenBtn.Size = UDim2.new(0, 120, 0, 24)
ReopenBtn.Position = UDim2.new(0, 10, 0.5, -12)
ReopenBtn.BackgroundColor3 = Theme.Panel
ReopenBtn.TextColor3 = Theme.Accent
ReopenBtn.Font = Enum.Font.GothamBold
ReopenBtn.TextSize = 8
ReopenBtn.Text = "PLATINUM  v8"
ReopenBtn.Visible = false
ReopenBtn.ZIndex = 30
Instance.new("UICorner", ReopenBtn).CornerRadius = UDim.new(0, 7)
local rcStroke = Instance.new("UIStroke", ReopenBtn)
rcStroke.Thickness = 1.3
rcStroke.Color = Theme.StrokeActive
makeDraggable(ReopenBtn, ReopenBtn)

local Main = Instance.new("Frame", RootGui)
Main.Name = "PlatinumJoinerMain"
Main.Size = UDim2.new(0, 226, 0, 276)
Main.Position = UDim2.new(0, 10, 0.5, -138)
Main.BackgroundColor3 = Theme.Bg
Main.Active = true
Main.ZIndex = 20
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 10)
local mainStroke = Instance.new("UIStroke", Main)
mainStroke.Thickness = 1.3
mainStroke.Color = Theme.Stroke

local mainGrad = Instance.new("UIGradient", Main)
mainGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(22, 28, 44)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(11, 14, 22)),
})
mainGrad.Rotation = 90

local Header = Instance.new("Frame", Main)
Header.Size = UDim2.new(1, -10, 0, 24)
Header.Position = UDim2.new(0, 5, 0, 5)
Header.BackgroundColor3 = Theme.Panel
Header.ZIndex = 21
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 7)
local hStroke = Instance.new("UIStroke", Header)
hStroke.Thickness = 1
hStroke.Color = Theme.Stroke
makeDraggable(Header, Main)

local TitleLbl = Instance.new("TextLabel", Header)
TitleLbl.Size = UDim2.new(1, -28, 1, 0)
TitleLbl.Position = UDim2.new(0, 8, 0, 0)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Font = Enum.Font.GothamBold
TitleLbl.TextSize = 8
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.TextColor3 = Theme.Text
TitleLbl.Text = "PLATINUM JOINER  •  v8"
TitleLbl.ZIndex = 22

local MinBtn = Instance.new("TextButton", Header)
MinBtn.Size = UDim2.new(0, 16, 0, 16)
MinBtn.Position = UDim2.new(1, -20, 0.5, -8)
MinBtn.BackgroundColor3 = Theme.Danger
MinBtn.TextColor3 = Theme.Text
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 8
MinBtn.Text = "X"
MinBtn.ZIndex = 22
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 5)

MinBtn.MouseButton1Click:Connect(function()
	State.Open = false
	Main.Visible = false
	ReopenBtn.Visible = true
end)
ReopenBtn.MouseButton1Click:Connect(function()
	State.Open = true
	Main.Visible = true
	ReopenBtn.Visible = false
end)

bestPillLbl = Instance.new("TextLabel", Main)
bestPillLbl.Size = UDim2.new(1, -10, 0, 16)
bestPillLbl.Position = UDim2.new(0, 5, 0, 32)
bestPillLbl.BackgroundColor3 = Theme.Row
bestPillLbl.TextColor3 = Theme.Success
bestPillLbl.Font = Enum.Font.GothamBold
bestPillLbl.TextSize = 7
bestPillLbl.Text = "TOP: SCANNING..."
bestPillLbl.ZIndex = 22
Instance.new("UICorner", bestPillLbl).CornerRadius = UDim.new(0, 5)
local bpStroke = Instance.new("UIStroke", bestPillLbl)
bpStroke.Thickness = 1
bpStroke.Color = Theme.Stroke

local TabBar = Instance.new("Frame", Main)
TabBar.Size = UDim2.new(1, -10, 0, 19)
TabBar.Position = UDim2.new(0, 5, 0, 51)
TabBar.BackgroundTransparency = 1
TabBar.ZIndex = 21
local tabLay = Instance.new("UIListLayout", TabBar)
tabLay.FillDirection = Enum.FillDirection.Horizontal
tabLay.Padding = UDim.new(0, 3)

local pages, tabBtns = {}, {}
local tabList = { "Protect", "ESP/TP", "Admin", "Joiner", "Save" }

for _, tName in ipairs(tabList) do
	local tb = Instance.new("TextButton", TabBar)
	tb.Size = UDim2.new(0.2, -2.4, 1, 0)
	tb.Font = Enum.Font.GothamBold
	tb.TextSize = 6
	tb.Text = tName:upper()
	tb.ZIndex = 22
	Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 5)
	tabBtns[tName] = tb

	local sf = Instance.new("ScrollingFrame", Main)
	sf.Size = UDim2.new(1, -10, 1, -96)
	sf.Position = UDim2.new(0, 5, 0, 74)
	sf.BackgroundTransparency = 1
	sf.ScrollBarThickness = 2
	sf.ScrollBarImageColor3 = Theme.Accent
	sf.CanvasSize = UDim2.new(0, 0, 0, 0)
	sf.Visible = (State.ActiveTab == tName)
	sf.ZIndex = 21
	local l = Instance.new("UIListLayout", sf)
	l.Padding = UDim.new(0, 4)
	l:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		sf.CanvasSize = UDim2.new(0, 0, 0, l.AbsoluteContentSize.Y + 4)
	end)
	pages[tName] = sf

	tb.MouseButton1Click:Connect(function()
		State.ActiveTab = tName
		for k, pg in pairs(pages) do pg.Visible = (k == tName) end
		refreshAll()
	end)
end

local function makeBtn(parent, label, getter, setter, onChange)
	local b = Instance.new("TextButton", parent)
	b.Size = UDim2.new(1, 0, 0, 21)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 7
	b.ZIndex = 22
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
	local st = Instance.new("UIStroke", b)
	st.Thickness = 1

	table.insert(refreshCallbacks, function()
		local on = getter()
		b.BackgroundColor3 = on and Theme.RowActive or Theme.Row
		b.TextColor3 = on and Theme.Text or Theme.SubText
		st.Color = on and Theme.StrokeActive or Theme.Stroke
		b.Text = label .. "   " .. (on and "ON" or "OFF")
	end)

	b.MouseButton1Click:Connect(function()
		local nv = not getter()
		setter(nv)
		if onChange then onChange(nv) end
		refreshAll()
	end)
end

-- Tab 1: Protect
makeBtn(pages.Protect, "ANTI RAGDOLL", function() return State.AntiRagdoll end, function(v) State.AntiRagdoll = v end)
makeBtn(pages.Protect, "ANTI DIE (NO RANDOM DIE)", function() return State.AntiDie end, function(v) State.AntiDie = v end)
makeBtn(pages.Protect, "ANTI FLING", function() return State.AntiFling end, function(v) State.AntiFling = v end)
makeBtn(pages.Protect, "ANTI KICK", function() return State.AntiKick end, function(v) State.AntiKick = v end)
makeBtn(pages.Protect, "ANTI LAG", function() return State.AntiLag end, function(v) State.AntiLag = v end)
makeBtn(pages.Protect, "ANTI BEE", function() return State.AntiBee end, function(v) State.AntiBee = v end)
makeBtn(pages.Protect, "ANTI BAN", function() return State.AntiBan end, function(v) State.AntiBan = v end)
makeBtn(pages.Protect, "INFINITE JUMP", function() return State.InfiniteJump end, function(v) State.InfiniteJump = v end)
makeBtn(pages.Protect, "SPEED 23", function() return State.SpeedBoost23 end, function(v)
	State.SpeedBoost23 = v
	if not v and getHum() then pcall(function() getHum().WalkSpeed = 16 end) end
end)
makeBtn(pages.Protect, "FPS BOOST", function() return State.FpsBoost end, function(v) State.FpsBoost = v end)

-- Tab 2: ESP/TP
makeBtn(pages["ESP/TP"], "BUNNY USER TAG", function() return State.BunnyUserTag end, function(v) State.BunnyUserTag = v end)
makeBtn(pages["ESP/TP"], "BRAINROT UNDER/INVIS", function() return State.BrainrotUnderground end, function(v)
	State.BrainrotUnderground = v
	if not v then restoreUndergroundAndHidden() end
end)
makeBtn(pages["ESP/TP"], "AUTO STEAL (LOW LAG)", function() return State.AutoSteal end, function(v)
	State.AutoSteal = v
	if not v then StealBarHolder.Visible = false end
end)
makeBtn(pages["ESP/TP"], "SERVER LAG (OTHERS)", function() return State.ServerLag end, function(v) State.ServerLag = v end)
makeBtn(pages["ESP/TP"], "CARPET TP -> BEST", function() return State.CarpetCloneToBest end, function(v)
	State.CarpetCloneToBest = v
	if v then tpToBestBrainrotFastCarpet() end
end)
makeBtn(pages["ESP/TP"], "AUTO GRAPPLE (1x)", function() return State.AutoGrappleBest end, function(v) State.AutoGrappleBest = v end)
makeBtn(pages["ESP/TP"], "UNLOCK BASE GUI", function() return State.UnlockBaseGuiOpen end, function(v) State.UnlockBaseGuiOpen = v end)
makeBtn(pages["ESP/TP"], "ESP PLAYERS", function() return State.EspPlayers end, function(v)
	State.EspPlayers = v
	if not v then clearPlayerEsp() end
end)
makeBtn(pages["ESP/TP"], "ESP BEST BRAINROT", function() return State.EspBestBrainrot end, function(v)
	State.EspBestBrainrot = v
	if not v then clearBrainrotEsp() end
end)
makeBtn(pages["ESP/TP"], "AUTO TP BEST ON JOIN", function() return State.AutoTpBestOnJoin end, function(v) State.AutoTpBestOnJoin = v end)

local tpBestBtn = Instance.new("TextButton", pages["ESP/TP"])
tpBestBtn.Size = UDim2.new(1, 0, 0, 21)
tpBestBtn.BackgroundColor3 = Theme.RowActive
tpBestBtn.TextColor3 = Theme.Text
tpBestBtn.Font = Enum.Font.GothamBold
tpBestBtn.TextSize = 7
tpBestBtn.Text = "CARPET TP -> REAL BEST"
tpBestBtn.ZIndex = 22
Instance.new("UICorner", tpBestBtn).CornerRadius = UDim.new(0, 6)
local tpStroke = Instance.new("UIStroke", tpBestBtn)
tpStroke.Thickness = 1
tpStroke.Color = Theme.StrokeActive
tpBestBtn.MouseButton1Click:Connect(tpToBestBrainrotFastCarpet)

-- Tab 3: Admin
makeBtn(pages.Admin, "SERVER LAG (OTHERS)", function() return State.ServerLag end, function(v) State.ServerLag = v end)
makeBtn(pages.Admin, "TOUCH ADMIN (x3)", function() return State.AutoTouchAdmin end, function(v) State.AutoTouchAdmin = v end)
makeBtn(pages.Admin, "ADMIN SPAMMER GUI", function() return State.AdminSpammerGuiOpen end, function(v) State.AdminSpammerGuiOpen = v end)
makeBtn(pages.Admin, "AIMBOT LASER", function() return State.AimbotLaser end, function(v)
	State.AimbotLaser = v
	if not v then clearLaser() end
end)

-- Tab 4: Joiner
makeBtn(pages.Joiner, "AUTO JOINER", function() return State.JoinerActive end, function(v)
	State.JoinerActive = v
	setStatus(v and ("JOINER " .. State.MinValueLabel) or "JOINER OFF")
end)

local thresholds = {
	{ label = "23M+", val = 23e6 },
	{ label = "35M+", val = 35e6 },
	{ label = "50M+", val = 50e6 },
	{ label = "90M+", val = 90e6 },
	{ label = "95M+", val = 95e6 },
	{ label = "250M+", val = 250e6 },
	{ label = "500M+", val = 500e6 },
	{ label = "1B+", val = 1e9 },
}

for _, th in ipairs(thresholds) do
	local tb = Instance.new("TextButton", pages.Joiner)
	tb.Size = UDim2.new(1, 0, 0, 18)
	tb.Font = Enum.Font.GothamBold
	tb.TextSize = 7
	tb.Text = "MIN: " .. th.label
	tb.ZIndex = 22
	Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 5)
	tb.MouseButton1Click:Connect(function()
		State.MinValueThreshold = th.val
		State.MinValueLabel = th.label
		notifiedKey = nil
		refreshAll()
	end)
	table.insert(refreshCallbacks, function()
		local sel = (State.MinValueThreshold == th.val)
		tb.BackgroundColor3 = sel and Theme.RowActive or Theme.Row
		tb.TextColor3 = sel and Theme.Text or Theme.SubText
	end)
end

local ScriptUsersBox = Instance.new("TextLabel", pages.Joiner)
ScriptUsersBox.Size = UDim2.new(1, 0, 0, 46)
ScriptUsersBox.BackgroundColor3 = Theme.Row
ScriptUsersBox.TextColor3 = Theme.Accent
ScriptUsersBox.Font = Enum.Font.Code
ScriptUsersBox.TextSize = 6
ScriptUsersBox.TextXAlignment = Enum.TextXAlignment.Left
ScriptUsersBox.TextYAlignment = Enum.TextYAlignment.Top
ScriptUsersBox.TextWrapped = true
ScriptUsersBox.Text = "SCRIPT USERS:\nScanning..."
ScriptUsersBox.ZIndex = 22
Instance.new("UICorner", ScriptUsersBox).CornerRadius = UDim.new(0, 5)
local suStroke = Instance.new("UIStroke", ScriptUsersBox)
suStroke.Thickness = 1
suStroke.Color = Theme.Stroke

local LogBox = Instance.new("TextLabel", pages.Joiner)
LogBox.Size = UDim2.new(1, 0, 0, 64)
LogBox.BackgroundColor3 = Theme.Row
LogBox.TextColor3 = Theme.Text
LogBox.Font = Enum.Font.Code
LogBox.TextSize = 6
LogBox.TextXAlignment = Enum.TextXAlignment.Left
LogBox.TextYAlignment = Enum.TextYAlignment.Top
LogBox.TextWrapped = true
LogBox.Text = "SERVER LOGS:\nWaiting for scan..."
LogBox.ZIndex = 22
Instance.new("UICorner", LogBox).CornerRadius = UDim.new(0, 5)
local logStroke = Instance.new("UIStroke", LogBox)
logStroke.Thickness = 1
logStroke.Color = Theme.Stroke

-- Tab 5: Save
makeBtn(pages.Save, "LOCK SIDE BTNS", function() return State.LockSideButtons end, function(v) State.LockSideButtons = v end)
makeBtn(pages.Save, "SIDE: BRAINROT UNDER", function() return State.SideButtons.BrainrotUnderground end, function(v) State.SideButtons.BrainrotUnderground = v end)
makeBtn(pages.Save, "SIDE: SPEED 23", function() return State.SideButtons.SpeedBoost23 end, function(v) State.SideButtons.SpeedBoost23 = v end)
makeBtn(pages.Save, "SIDE: TP BEST", function() return State.SideButtons.AutoTpBestOnJoin end, function(v) State.SideButtons.AutoTpBestOnJoin = v end)
makeBtn(pages.Save, "SIDE: CARPET TP", function() return State.SideButtons.CarpetCloneToBest end, function(v) State.SideButtons.CarpetCloneToBest = v end)
makeBtn(pages.Save, "SIDE: GRAPPLE 1x", function() return State.SideButtons.AutoGrappleBest end, function(v) State.SideButtons.AutoGrappleBest = v end)
makeBtn(pages.Save, "SIDE: AUTO STEAL", function() return State.SideButtons.AutoSteal end, function(v) State.SideButtons.AutoSteal = v end)
makeBtn(pages.Save, "SIDE: SERVER LAG", function() return State.SideButtons.ServerLag end, function(v) State.SideButtons.ServerLag = v end)
makeBtn(pages.Save, "SIDE: UNLOCK BASE", function() return State.SideButtons.UnlockBaseGuiOpen end, function(v) State.SideButtons.UnlockBaseGuiOpen = v end)
makeBtn(pages.Save, "SIDE: TOUCH ADMIN", function() return State.SideButtons.AutoTouchAdmin end, function(v) State.SideButtons.AutoTouchAdmin = v end)
makeBtn(pages.Save, "SIDE: AIM LASER", function() return State.SideButtons.AimbotLaser end, function(v) State.SideButtons.AimbotLaser = v end)
makeBtn(pages.Save, "SIDE: JOINER", function() return State.SideButtons.JoinerActive end, function(v) State.SideButtons.JoinerActive = v end)

local saveBtn = Instance.new("TextButton", pages.Save)
saveBtn.Size = UDim2.new(1, 0, 0, 21)
saveBtn.BackgroundColor3 = Theme.RowActive
saveBtn.TextColor3 = Theme.Text
saveBtn.Font = Enum.Font.GothamBold
saveBtn.TextSize = 7
saveBtn.Text = "SAVE SETTINGS"
saveBtn.ZIndex = 22
Instance.new("UICorner", saveBtn).CornerRadius = UDim.new(0, 6)
saveBtn.MouseButton1Click:Connect(saveSettings)

statusLbl = Instance.new("TextLabel", Main)
statusLbl.Size = UDim2.new(1, -10, 0, 16)
statusLbl.Position = UDim2.new(0, 5, 1, -21)
statusLbl.BackgroundColor3 = Theme.Panel
statusLbl.TextColor3 = Theme.Accent
statusLbl.Font = Enum.Font.GothamBold
statusLbl.TextSize = 7
statusLbl.Text = State.Status
statusLbl.ZIndex = 22
Instance.new("UICorner", statusLbl).CornerRadius = UDim.new(0, 5)
local stBarStroke = Instance.new("UIStroke", statusLbl)
stBarStroke.Thickness = 1
stBarStroke.Color = Theme.Stroke

--// UNLOCK BASE 1 / 2 / 3 GUI
local UnlockGui = Instance.new("Frame", RootGui)
UnlockGui.Name = "PlatinumUnlockBaseGui"
UnlockGui.Size = UDim2.new(0, 182, 0, 120)
UnlockGui.Position = UDim2.new(0.5, -91, 0.5, -60)
UnlockGui.BackgroundColor3 = Theme.Bg
UnlockGui.Visible = false
UnlockGui.Active = true
UnlockGui.ZIndex = 28
Instance.new("UICorner", UnlockGui).CornerRadius = UDim.new(0, 8)
local ugStroke = Instance.new("UIStroke", UnlockGui)
ugStroke.Thickness = 1.2
ugStroke.Color = Theme.Stroke

local ugHead = Instance.new("Frame", UnlockGui)
ugHead.Size = UDim2.new(1, -6, 0, 18)
ugHead.Position = UDim2.new(0, 3, 0, 3)
ugHead.BackgroundColor3 = Theme.Panel
ugHead.ZIndex = 29
Instance.new("UICorner", ugHead).CornerRadius = UDim.new(0, 5)
makeDraggable(ugHead, UnlockGui)

local ugTitle = Instance.new("TextLabel", ugHead)
ugTitle.Size = UDim2.new(1, -20, 1, 0)
ugTitle.Position = UDim2.new(0, 6, 0, 0)
ugTitle.BackgroundTransparency = 1
ugTitle.Font = Enum.Font.GothamBold
ugTitle.TextSize = 7
ugTitle.TextXAlignment = Enum.TextXAlignment.Left
ugTitle.TextColor3 = Theme.Accent
ugTitle.Text = "UNLOCK BASE (CURRENT)"
ugTitle.ZIndex = 30

local ugClose = Instance.new("TextButton", ugHead)
ugClose.Size = UDim2.new(0, 14, 0, 14)
ugClose.Position = UDim2.new(1, -16, 0.5, -7)
ugClose.BackgroundColor3 = Theme.Danger
ugClose.TextColor3 = Theme.Text
ugClose.Font = Enum.Font.GothamBold
ugClose.TextSize = 7
ugClose.Text = "X"
ugClose.ZIndex = 30
Instance.new("UICorner", ugClose).CornerRadius = UDim.new(0, 3)
ugClose.MouseButton1Click:Connect(function()
	State.UnlockBaseGuiOpen = false
	refreshAll()
end)

local ugBody = Instance.new("Frame", UnlockGui)
ugBody.Size = UDim2.new(1, -6, 1, -25)
ugBody.Position = UDim2.new(0, 3, 0, 24)
ugBody.BackgroundTransparency = 1
ugBody.ZIndex = 29
local ugLay = Instance.new("UIListLayout", ugBody)
ugLay.Padding = UDim.new(0, 3)

for floorNum = 1, 3 do
	local ub = Instance.new("TextButton", ugBody)
	ub.Size = UDim2.new(1, 0, 0, 27)
	ub.BackgroundColor3 = Theme.Row
	ub.TextColor3 = Theme.Text
	ub.Font = Enum.Font.GothamBold
	ub.TextSize = 8
	ub.Text = string.format("UNLOCK BASE %d", floorNum)
	ub.ZIndex = 30
	Instance.new("UICorner", ub).CornerRadius = UDim.new(0, 5)
	local ust = Instance.new("UIStroke", ub)
	ust.Thickness = 1
	ust.Color = Theme.Stroke
	ub.MouseButton1Click:Connect(function()
		triggerUnlockForFloor(floorNum)
	end)
end

--// ADMIN SPAMMER GUI
local AdminGui = Instance.new("Frame", RootGui)
AdminGui.Name = "PlatinumAdminSpammerGui"
AdminGui.Size = UDim2.new(0, 178, 0, 112)
AdminGui.Position = UDim2.new(0, 244, 0.5, -56)
AdminGui.BackgroundColor3 = Theme.Bg
AdminGui.Visible = false
AdminGui.Active = true
AdminGui.ZIndex = 25
Instance.new("UICorner", AdminGui).CornerRadius = UDim.new(0, 8)
local agStroke = Instance.new("UIStroke", AdminGui)
agStroke.Thickness = 1.2
agStroke.Color = Theme.Stroke

local agHead = Instance.new("Frame", AdminGui)
agHead.Size = UDim2.new(1, -6, 0, 18)
agHead.Position = UDim2.new(0, 3, 0, 3)
agHead.BackgroundColor3 = Theme.Panel
agHead.ZIndex = 26
Instance.new("UICorner", agHead).CornerRadius = UDim.new(0, 5)
makeDraggable(agHead, AdminGui)

local agTitle = Instance.new("TextLabel", agHead)
agTitle.Size = UDim2.new(1, -20, 1, 0)
agTitle.Position = UDim2.new(0, 6, 0, 0)
agTitle.BackgroundTransparency = 1
agTitle.Font = Enum.Font.GothamBold
agTitle.TextSize = 7
agTitle.TextXAlignment = Enum.TextXAlignment.Left
agTitle.TextColor3 = Theme.Accent
agTitle.Text = "ADMIN SPAMMER"
agTitle.ZIndex = 27

local agClose = Instance.new("TextButton", agHead)
agClose.Size = UDim2.new(0, 14, 0, 14)
agClose.Position = UDim2.new(1, -16, 0.5, -7)
agClose.BackgroundColor3 = Theme.Danger
agClose.TextColor3 = Theme.Text
agClose.Font = Enum.Font.GothamBold
agClose.TextSize = 7
agClose.Text = "X"
agClose.ZIndex = 27
Instance.new("UICorner", agClose).CornerRadius = UDim.new(0, 3)
agClose.MouseButton1Click:Connect(function()
	State.AdminSpammerGuiOpen = false
	refreshAll()
end)

local agBody = Instance.new("Frame", AdminGui)
agBody.Size = UDim2.new(1, -6, 1, -25)
agBody.Position = UDim2.new(0, 3, 0, 24)
agBody.BackgroundTransparency = 1
agBody.ZIndex = 26
local agLay = Instance.new("UIListLayout", agBody)
agLay.Padding = UDim.new(0, 3)

makeBtn(agBody, "AUTO ADMIN LOOP", function() return State.AdminAutoSpamLoop end, function(v) State.AdminAutoSpamLoop = v end)

local spamBtn = Instance.new("TextButton", agBody)
spamBtn.Size = UDim2.new(1, 0, 0, 21)
spamBtn.BackgroundColor3 = Theme.RowActive
spamBtn.TextColor3 = Theme.Text
spamBtn.Font = Enum.Font.GothamBold
spamBtn.TextSize = 7
spamBtn.Text = "SPAM x3 CLOSEST"
spamBtn.ZIndex = 27
Instance.new("UICorner", spamBtn).CornerRadius = UDim.new(0, 5)
spamBtn.MouseButton1Click:Connect(function()
	local plr = findClosestPlayer(getRoot())
	if plr then fireThreeRandomAdmin(plr) end
end)

--// PICKABLE SIDE BUTTONS
local SideLayer = Instance.new("Frame", RootGui)
SideLayer.Size = UDim2.new(1, 0, 1, 0)
SideLayer.BackgroundTransparency = 1
SideLayer.ZIndex = 24

local function rebuildSideButtons()
	for _, ch in ipairs(SideLayer:GetChildren()) do
		ch:Destroy()
	end

	local defs = {
		{
			key = "BrainrotUnderground",
			label = "BR UNDER",
			get = function() return State.BrainrotUnderground end,
			toggle = function()
				State.BrainrotUnderground = not State.BrainrotUnderground
				if not State.BrainrotUnderground then restoreUndergroundAndHidden() end
			end,
		},
		{
			key = "SpeedBoost23",
			label = "SPD 23",
			get = function() return State.SpeedBoost23 end,
			toggle = function() State.SpeedBoost23 = not State.SpeedBoost23 end,
		},
		{
			key = "AutoTpBestOnJoin",
			label = "TP BEST",
			get = function() return State.AutoTpBestOnJoin end,
			toggle = function()
				State.AutoTpBestOnJoin = not State.AutoTpBestOnJoin
				if State.AutoTpBestOnJoin then tpToBestBrainrotFastCarpet() end
			end,
		},
		{
			key = "CarpetCloneToBest",
			label = "CARPET TP",
			get = function() return State.CarpetCloneToBest end,
			toggle = function()
				State.CarpetCloneToBest = not State.CarpetCloneToBest
				if State.CarpetCloneToBest then tpToBestBrainrotFastCarpet() end
			end,
		},
		{
			key = "AutoGrappleBest",
			label = "GRAPPLE",
			get = function() return State.AutoGrappleBest end,
			toggle = function() State.AutoGrappleBest = not State.AutoGrappleBest end,
		},
		{
			key = "AutoSteal",
			label = "STEAL",
			get = function() return State.AutoSteal end,
			toggle = function()
				State.AutoSteal = not State.AutoSteal
				if not State.AutoSteal then StealBarHolder.Visible = false end
			end,
		},
		{
			key = "ServerLag",
			label = "SRV LAG",
			get = function() return State.ServerLag end,
			toggle = function() State.ServerLag = not State.ServerLag end,
		},
		{
			key = "UnlockBaseGuiOpen",
			label = "BASE 1-3",
			get = function() return State.UnlockBaseGuiOpen end,
			toggle = function() State.UnlockBaseGuiOpen = not State.UnlockBaseGuiOpen end,
		},
		{
			key = "AutoTouchAdmin",
			label = "ADMIN",
			get = function() return State.AutoTouchAdmin end,
			toggle = function() State.AutoTouchAdmin = not State.AutoTouchAdmin end,
		},
		{
			key = "AimbotLaser",
			label = "LASER",
			get = function() return State.AimbotLaser end,
			toggle = function()
				State.AimbotLaser = not State.AimbotLaser
				if not State.AimbotLaser then clearLaser() end
			end,
		},
		{
			key = "JoinerActive",
			label = "JOINER",
			get = function() return State.JoinerActive end,
			toggle = function() State.JoinerActive = not State.JoinerActive end,
		},
	}

	for _, item in ipairs(defs) do
		if State.SideButtons[item.key] then
			local off = State.SideOffsets[item.key] or { x = -76, y = -60 }
			local btn = Instance.new("TextButton", SideLayer)
			btn.Size = UDim2.new(0, 60, 0, 22)
			btn.Position = UDim2.new(1, off.x, 0.5, off.y)
			btn.BackgroundColor3 = Theme.Panel
			btn.Font = Enum.Font.GothamBold
			btn.TextSize = 7
			btn.ZIndex = 25
			Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

			local st = Instance.new("UIStroke", btn)
			st.Thickness = 1.2
			local on = item.get()
			st.Color = on and Theme.StrokeActive or Theme.Stroke
			btn.TextColor3 = on and Theme.Text or Theme.SubText
			btn.Text = item.label .. (on and ": ON" or ": OFF")

			local wasDragged = makeDraggable(btn, btn, function()
				return State.LockSideButtons
			end, function(pos)
				State.SideOffsets[item.key] = {
					x = math.floor(pos.X.Offset + 0.5),
					y = math.floor(pos.Y.Offset + 0.5),
				}
			end)

			btn.MouseButton1Click:Connect(function()
				if not wasDragged() then
					item.toggle()
					refreshAll()
				end
			end)
		end
	end
end

table.insert(refreshCallbacks, function()
	AdminGui.Visible = State.AdminSpammerGuiOpen
	UnlockGui.Visible = State.UnlockBaseGuiOpen

	if #scriptUsersList > 0 then
		ScriptUsersBox.Text = "SCRIPT USERS (" .. tostring(#scriptUsersList) .. "):\n" .. table.concat(scriptUsersList, ", ")
	else
		ScriptUsersBox.Text = "SCRIPT USERS:\nNone detected"
	end

	if #serverLogs > 0 then
		local slice = {}
		for i = 1, math.min(5, #serverLogs) do
			table.insert(slice, serverLogs[i])
		end
		LogBox.Text = table.concat(slice, "\n")
	else
		LogBox.Text = "SERVER LOGS:\nNo server entries yet"
	end

	TopLeftLaserBtn.BackgroundColor3 = State.AimbotLaser and Theme.RowActive or Theme.Panel
	TopLeftLaserBtn.TextColor3 = State.AimbotLaser and Theme.Text or Theme.SubText
	tlStroke.Color = State.AimbotLaser and Theme.StrokeActive or Theme.Stroke
	TopLeftLaserBtn.Text = "AIMBOT LASER: " .. (State.AimbotLaser and "ON" or "OFF")

	for k, tb in pairs(tabBtns) do
		local act = (State.ActiveTab == k)
		tb.BackgroundColor3 = act and Theme.StrokeActive or Theme.Row
		tb.TextColor3 = act and Theme.Bg or Theme.Text
	end

	rebuildSideButtons()
end)

refreshAll()

task.spawn(function()
	task.wait(1.5)
	if State.AutoTpBestOnJoin and not autoTpDoneThisServer then
		autoTpDoneThisServer = true
		tpToBestBrainrotFastCarpet()
	end
end)

RunService.Stepped:Connect(function()
	if State.AntiDie then
		stabilizeHumanoid(getHum())
	end
end)

local lastAdminLoopTick = 0
RunService.Heartbeat:Connect(function()
	local char = getChar()
	local hum = getHum()
	local root = getRoot()
	if root and not ownBaseAnchor then
		ownBaseAnchor = root.Position
	end

	stepProtections(char, hum, root)
	stepBunnyUserTag(char)
	stepBrainrotUnderground()
	stepAutoSteal(root)
	stepServerLag()
	stepEsps(root)
	stepAimbotLaser(root)
	stepJoinerAndLogs()

	if State.AdminAutoSpamLoop and root then
		local now = os.clock()
		if (now - lastAdminLoopTick) > 2.2 then
			lastAdminLoopTick = now
			local plr = findClosestPlayer(root)
			if plr then fireThreeRandomAdmin(plr) end
		end
	end
end)
