warn("[SprayWeld] loading compact GUI...")

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPack = game:GetService("StarterPack")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
	warn("[SprayWeld] LocalPlayer missing")
	return
end

local unpackFn = table.unpack or unpack
local genv = (type(getgenv) == "function" and getgenv()) or _G
local DEFAULT_SPRAY_ASSET_ID = 80373024

local state = {
	target = nil,
	attach = false,
	spray = false,
	autoLoop = false,
	noclip = true,
	interval = 0.05,
	underY = -3.1,
	spraysPerLife = 8,
	sprayAssetId = DEFAULT_SPRAY_ASSET_ID,
}

local attachConn = nil
local sprayConn = nil
local noclipConn = nil
local autoThread = nil
local sprayAcc = 0
local savedCF = nil
local savedPlatform = nil
local fireCount = 0

local LOG_BUFFER = {}
local MAX_LOG_LINES = 400

local statusLabel = nil
local attachBtn = nil
local sprayBtn = nil
local autoBtn = nil
local noclipBtn = nil
local targetBtn = nil
local countLabel = nil
local decalBox = nil

local function pushLog(text)
	text = tostring(text)
	LOG_BUFFER[#LOG_BUFFER + 1] = text
	if #LOG_BUFFER > MAX_LOG_LINES then
		table.remove(LOG_BUFFER, 1)
	end
end

local function setStatus(text)
	text = tostring(text)
	pushLog("[status] " .. text)
	if statusLabel and statusLabel.Parent then
		statusLabel.Text = text
	end
end

local function refreshUI()
	if targetBtn and targetBtn.Parent then
		targetBtn.Text = "Target: " .. (state.target and (tostring(state.target.DisplayName or state.target.Name) .. " (@" .. state.target.Name .. ")") or "none")
	end
	if attachBtn and attachBtn.Parent then
		attachBtn.Text = "Attach Under Target: " .. (state.attach and "ON" or "OFF")
		attachBtn.BackgroundColor3 = state.attach and Color3.fromRGB(35, 120, 65) or Color3.fromRGB(45, 45, 52)
	end
	if sprayBtn and sprayBtn.Parent then
		sprayBtn.Text = "Spray Under Target: " .. (state.spray and "ON" or "OFF")
		sprayBtn.BackgroundColor3 = state.spray and Color3.fromRGB(35, 120, 65) or Color3.fromRGB(45, 45, 52)
	end
	if autoBtn and autoBtn.Parent then
		autoBtn.Text = "Auto Reset + Spam: " .. (state.autoLoop and "ON" or "OFF")
		autoBtn.BackgroundColor3 = state.autoLoop and Color3.fromRGB(120, 60, 150) or Color3.fromRGB(45, 45, 52)
	end
	if noclipBtn and noclipBtn.Parent then
		noclipBtn.Text = "Noclip: " .. (state.noclip and "ON" or "OFF")
		noclipBtn.BackgroundColor3 = state.noclip and Color3.fromRGB(35, 120, 65) or Color3.fromRGB(45, 45, 52)
	end
	if countLabel and countLabel.Parent then
		countLabel.Text = "Sprays fired: " .. tostring(fireCount)
	end
end

local function safe(label, fn, ...)
	local ok, err = pcall(fn, ...)
	if not ok then
		local msg = "[ERROR " .. tostring(label) .. "] " .. tostring(err)
		pushLog(msg)
		setStatus(msg)
	end
	return ok, err
end

local function copyLogs()
	local text = table.concat(LOG_BUFFER, "\n")
	if text == "" then text = "[SprayWeld] no logs" end
	local copied = false
	if type(setclipboard) == "function" then
		copied = pcall(setclipboard, text)
	elseif type(toclipboard) == "function" then
		copied = pcall(toclipboard, text)
	elseif type(set_clipboard) == "function" then
		copied = pcall(set_clipboard, text)
	end
	setStatus(copied and "Logs copied" or "Clipboard unavailable")
end

-- =========================
-- HELPERS
-- =========================
local function getRoot(char)
	if not char then return nil end
	return char:FindFirstChild("HumanoidRootPart")
		or char:FindFirstChild("Torso")
		or char:FindFirstChild("UpperTorso")
end

local function getHum(char)
	if not char then return nil end
	return char:FindFirstChildOfClass("Humanoid")
end

local function isAlive(char)
	local r = getRoot(char)
	local h = getHum(char)
	return r ~= nil and h ~= nil and h.Health > 0
end

local function weld(part, targetPart)
	pcall(function()
		if type(sethiddenproperty) ~= "function" then return end
		if type(InstanceHandle) == "table" and type(InstanceHandle.new) == "function" then
			sethiddenproperty(part, "PhysicsRepRootRef", InstanceHandle.new(targetPart or part))
		end
	end)
end

local function isSprayTool(obj)
	return obj and obj:IsA("Tool") and tostring(obj.Name):lower():find("spray") ~= nil
end

local function findSpray(container)
	if not container then return nil end

	for _, n in ipairs({ "SprayPaint", "Spray Paint", "Spraypaint", "Spray" }) do
		local f = container:FindFirstChild(n)
		if f and f:IsA("Tool") then return f end
	end

	for _, o in ipairs(container:GetChildren()) do
		if isSprayTool(o) then return o end
	end

	local ok, kids = pcall(function() return container:GetDescendants() end)
	if ok and kids then
		for _, o in ipairs(kids) do
			if isSprayTool(o) then return o end
		end
	end

	return nil
end

local function getBackpack()
	return LocalPlayer:FindFirstChildOfClass("Backpack") or LocalPlayer:FindFirstChild("Backpack")
end

local function getStarterGear()
	return LocalPlayer:FindFirstChildOfClass("StarterGear") or LocalPlayer:FindFirstChild("StarterGear")
end

local function ensureSpray()
	local char = LocalPlayer.Character
	local bp = getBackpack()
	local sg = getStarterGear()

	local owned = findSpray(char) or findSpray(bp) or findSpray(sg)
	if owned then
		if sg and owned.Parent ~= sg and not findSpray(sg) then
			pcall(function() owned:Clone().Parent = sg end)
		end
		return owned
	end

	for _, container in ipairs({ ReplicatedStorage, StarterPack, Workspace, game:GetService("Lighting") }) do
		local source = findSpray(container)
		if source then
			local clone = source:Clone()
			clone.Parent = bp or LocalPlayer
			if sg then
				pcall(function() source:Clone().Parent = sg end)
			end
			pushLog("Cloned SprayPaint from " .. container.Name)
			return clone
		end
	end

	return nil
end

local function getEquippedSpray()
	local tool = findSpray(LocalPlayer.Character)
	if tool then return tool end

	local hum = getHum(LocalPlayer.Character)
	if not hum then return nil end

	tool = ensureSpray()
	if not tool then return nil end

	pcall(function() hum:EquipTool(tool) end)
	return findSpray(LocalPlayer.Character) or tool
end

local function getUseSprayRemote(tool)
	if not tool then return nil end

	local sc = tool:FindFirstChild("SprayClient")
	if sc then
		local u = sc:FindFirstChild("UseSpray")
		if u and (u:IsA("RemoteEvent") or u:IsA("RemoteFunction")) then return u end
	end

	local d = tool:FindFirstChild("UseSpray", true)
	if d and (d:IsA("RemoteEvent") or d:IsA("RemoteFunction")) then return d end

	return nil
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude or Enum.RaycastFilterType.Blacklist
rayParams.IgnoreWater = true

local function getGroundUnder(targetChar)
	local tr = getRoot(targetChar)
	local lc = LocalPlayer.Character
	if not tr or not lc then return nil end

	rayParams.FilterDescendantsInstances = { lc, targetChar }

	local origin = tr.Position
	local res = Workspace:Raycast(origin, Vector3.new(0, -60, 0), rayParams)
	if not res then
		origin = tr.Position + Vector3.new(0, 3, 0)
		res = Workspace:Raycast(origin, Vector3.new(0, -70, 0), rayParams)
	end
	if not res or not res.Instance then return nil end

	local hp = res.Position
	return {
		part = res.Instance,
		hit = hp,
		cf = CFrame.lookAt(hp, hp + res.Normal),
		origin = origin,
	}
end

local function fireSpray(remote, ground)
	-- UseSpray:FireServer(assetId, sprayCFrame, originPosition)
	local args = { state.sprayAssetId, ground.cf, ground.origin }
	if remote:IsA("RemoteEvent") then
		remote:FireServer(unpackFn(args))
	else
		return remote:InvokeServer(unpackFn(args))
	end
end

local function sprayTick()
	if not state.target then return end
	if not isAlive(state.target.Character) then return end
	if not isAlive(LocalPlayer.Character) then return end

	local tool = getEquippedSpray()
	local remote = getUseSprayRemote(tool)
	if not remote then return end

	local ground = getGroundUnder(state.target.Character)
	if not ground then return end

	fireSpray(remote, ground)
	fireCount = fireCount + 1
	refreshUI()
end

-- =========================
-- NOCLIP
-- =========================
local function startNoclip()
	if noclipConn then return end
	noclipConn = RunService.Stepped:Connect(function()
		local char = LocalPlayer.Character
		if not char then return end
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") and part.CanCollide then
				part.CanCollide = false
			end
		end
	end)
end

local function stopNoclip()
	if noclipConn then
		noclipConn:Disconnect()
		noclipConn = nil
	end
end

-- =========================
-- ACTIONS
-- =========================
local function stopAttach(restore)
	if attachConn then attachConn:Disconnect(); attachConn = nil end

	pcall(function()
		local root = getRoot(LocalPlayer.Character)
		if root then
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
			root.Velocity = Vector3.zero
			root.RotVelocity = Vector3.zero
			weld(root, root)
			if restore and savedCF then root.CFrame = savedCF end
		end
		local hum = getHum(LocalPlayer.Character)
		if hum and savedPlatform ~= nil then hum.PlatformStand = savedPlatform end
	end)

	savedCF = nil
	savedPlatform = nil
	state.attach = false
	refreshUI()
end

local function startAttach()
	if attachConn then attachConn:Disconnect(); attachConn = nil end

	if not state.target then
		setStatus("Select a target first")
		return
	end

	local root = getRoot(LocalPlayer.Character)
	local hum = getHum(LocalPlayer.Character)
	local tr = getRoot(state.target.Character)

	if not (root and hum and tr) then
		setStatus("Missing root/humanoid")
		return
	end

	savedCF = root.CFrame
	savedPlatform = hum.PlatformStand
	state.attach = true

	pcall(function() hum.PlatformStand = true end)

	attachConn = RunService.Heartbeat:Connect(function()
		pcall(function()
			local lc = LocalPlayer.Character
			local h = getHum(lc)
			if not h or h.Health <= 0 then
				return -- don't move the corpse while dead
			end
			h.PlatformStand = true

			local r = getRoot(lc)
			local t = getRoot(state.target and state.target.Character)
			if not (r and t) then return end

			r.CFrame = CFrame.new(t.Position + Vector3.new(0, state.underY, 0))
			r.AssemblyLinearVelocity = Vector3.zero
			r.AssemblyAngularVelocity = Vector3.zero
			r.Velocity = Vector3.zero
			r.RotVelocity = Vector3.zero
			weld(r, t)
		end)
	end)

	setStatus("Attached under " .. state.target.Name)
	refreshUI()
end

local function stopSpray()
	state.spray = false
	if sprayConn then sprayConn:Disconnect(); sprayConn = nil end
	sprayAcc = 0
	refreshUI()
end

local function startSpray()
	stopSpray()

	if not state.target then
		setStatus("Select a target first")
		return
	end

	pcall(ensureSpray)

	state.spray = true
	sprayAcc = 0

	sprayConn = RunService.Heartbeat:Connect(function(dt)
		if not state.spray then return end
		sprayAcc = sprayAcc + dt
		if sprayAcc < state.interval then return end
		sprayAcc = 0
		safe("sprayTick", sprayTick)
	end)

	setStatus("Spraying under " .. state.target.Name)
	refreshUI()
end

local function killLocal()
	local char = LocalPlayer.Character
	local hum = getHum(char)
	if not hum or hum.Health <= 0 then return end

	pcall(function() hum:ChangeState(Enum.HumanoidStateType.Dead) end)
	hum.Health = 0
	pcall(function() if char then char:BreakJoints() end end)
end

local function waitAliveFor(timeout, keepGoing)
	local deadline = os.clock() + timeout
	while os.clock() < deadline do
		if isAlive(LocalPlayer.Character) then
			return LocalPlayer.Character
		end
		if keepGoing and not keepGoing() then
			return nil
		end
		task.wait(0.05)
	end
	return nil
end

local function stopAuto()
	state.autoLoop = false
	autoThread = nil
	refreshUI()
end

local function startAuto()
	if state.autoLoop then return end

	if not state.target then
		setStatus("Select a target first")
		return
	end

	state.autoLoop = true

	if not state.noclip then
		startNoclip()
		state.noclip = true
	end

	if not state.attach then safe("autoAttach", startAttach) end
	if not state.spray then safe("autoSpray", startSpray) end

	autoThread = task.spawn(function()
		while state.autoLoop do
			if state.target and isAlive(state.target.Character) then
				if not state.attach then safe("autoAttach", startAttach) end
				if not state.spray then safe("autoSpray", startSpray) end

				local char = waitAliveFor(10, function() return state.autoLoop end)
				if char and state.autoLoop then
					local startCount = fireCount
					local perLife = state.spraysPerLife or 8
					local deadline = os.clock() + math.max(1.2, (state.interval or 0.05) * (perLife + 3))

					while state.autoLoop and isAlive(LocalPlayer.Character)
						and (fireCount - startCount) < perLife
						and os.clock() < deadline do
						task.wait(0.03)
					end

					task.wait(0.06) -- let the last spray land before dying

					if state.autoLoop and isAlive(LocalPlayer.Character) then
						killLocal()
					end
				end
			else
				task.wait(0.2)
			end

			task.wait(0.05)
		end
	end)

	setStatus("Auto reset ON - spamming under target")
	refreshUI()
end

local function setTarget(input)
	if input and type(input) == "userdata" and input:IsA("Player") then
		state.target = input
	else
		local q = tostring(input or ""):lower()
		state.target = nil
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LocalPlayer then
				local n = p.Name:lower()
				local d = tostring(p.DisplayName or p.Name):lower()
				if n == q or d == q or n:sub(1, #q) == q or d:sub(1, #q) == q then
					state.target = p
					break
				end
			end
		end
	end

	setStatus(state.target and ("Target: " .. state.target.Name) or "Target not found")
	refreshUI()
	return state.target
end

local function setAsset(input)
	local digits = tostring(input or ""):match("-?%d+")
	local id = tonumber(digits)
	if id and id ~= 0 then
		state.sprayAssetId = id
		setStatus("Decal ID set to " .. tostring(id))
	else
		setStatus("Invalid decal ID")
	end
	return state.sprayAssetId
end

-- =========================
-- CONSOLE FALLBACK API
-- =========================
genv.SprayWeld = {
	State = state,
	SetTarget = setTarget,
	SetAsset = setAsset,
	StartAttach = function() safe("startAttach", startAttach) end,
	StopAttach = function() safe("stopAttach", stopAttach, true) end,
	StartSpray = function() safe("startSpray", startSpray) end,
	StopSpray = function() safe("stopSpray", stopSpray) end,
	StartAuto = function() safe("startAuto", startAuto) end,
	StopAuto = function() safe("stopAuto", stopAuto) end,
	StopAll = function() stopAuto(); stopSpray(); stopAttach(true) end,
	CopyLogs = copyLogs,
}
_G.SprayWeld = genv.SprayWeld

-- =========================
-- GUI
-- =========================
local function getUIParent()
	if type(gethui) == "function" then
		local ok, h = pcall(gethui)
		if ok and h then return h end
	end
	local ok, cg = pcall(function() return game:GetService("CoreGui") end)
	if ok and cg then return cg end
	return LocalPlayer:WaitForChild("PlayerGui", 5)
end

local function killOld(name)
	pcall(function()
		local p = getUIParent()
		local o = p and p:FindFirstChild(name)
		if o then o:Destroy() end
	end)
	pcall(function()
		local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
		local o = pg and pg:FindFirstChild(name)
		if o then o:Destroy() end
	end)
end

killOld("SprayWeldGui")

local parent = getUIParent()
if not parent then
	warn("[SprayWeld] no UI parent available")
	return
end

local gui = Instance.new("ScreenGui")
gui.Name = "SprayWeldGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = parent

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.new(0, 270, 0, 400)
main.Position = UDim2.new(0, 16, 0, 60)
main.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
main.BorderSizePixel = 0
main.Parent = gui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 9)
mainCorner.Parent = main

local title = Instance.new("TextLabel")
title.Name = "DragTitle"
title.Size = UDim2.new(1, 0, 0, 28)
title.BackgroundColor3 = Color3.fromRGB(32, 32, 40)
title.Text = "Spray Under Target  [drag]"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 14
title.Font = Enum.Font.GothamBold
title.Parent = main

local function makeButton(name, text, pos, size, onClick)
	local btn = Instance.new("TextButton")
	btn.Name = name
	btn.Size = size
	btn.Position = pos
	btn.Text = text
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 12
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.BackgroundColor3 = Color3.fromRGB(45, 45, 52)
	btn.BorderSizePixel = 0
	btn.ZIndex = 1
	btn.Parent = main

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 6)
	c.Parent = btn

	local last = 0
	local function handle()
		local now = os.clock()
		if now - last < 0.15 then return end
		last = now
		safe(name, onClick)
	end

	btn.MouseButton1Click:Connect(handle)
	btn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch then handle() end
	end)

	return btn
end

local targetLabel = Instance.new("TextLabel")
targetLabel.Size = UDim2.new(1, -20, 0, 14)
targetLabel.Position = UDim2.new(0, 10, 0, 32)
targetLabel.BackgroundTransparency = 1
targetLabel.Text = "Target player"
targetLabel.TextColor3 = Color3.fromRGB(200, 200, 210)
targetLabel.TextSize = 11
targetLabel.Font = Enum.Font.Gotham
targetLabel.TextXAlignment = Enum.TextXAlignment.Left
targetLabel.Parent = main

local dropdown = Instance.new("ScrollingFrame")
dropdown.Name = "TargetList"
dropdown.Size = UDim2.new(1, -20, 0, 120)
dropdown.Position = UDim2.new(0, 10, 0, 80)
dropdown.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
dropdown.BorderSizePixel = 0
dropdown.ScrollBarThickness = 5
dropdown.Visible = false
dropdown.ZIndex = 20
dropdown.CanvasSize = UDim2.new(0, 0, 0, 0)
dropdown.Parent = main

local ddCorner = Instance.new("UICorner")
ddCorner.CornerRadius = UDim.new(0, 6)
ddCorner.Parent = dropdown

local function rebuildDropdown()
	for _, child in ipairs(dropdown:GetChildren()) do
		if child:IsA("TextButton") then child:Destroy() end
	end

	local players = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer then players[#players + 1] = p end
	end

	if #players == 0 then
		local none = Instance.new("TextButton")
		none.Size = UDim2.new(1, -6, 0, 30)
		none.Position = UDim2.new(0, 3, 0, 3)
		none.Text = "No players"
		none.TextColor3 = Color3.fromRGB(255, 255, 255)
		none.BackgroundColor3 = Color3.fromRGB(45, 45, 52)
		none.Font = Enum.Font.Gotham
		none.TextSize = 12
		none.ZIndex = 21
		none.Parent = dropdown
		dropdown.CanvasSize = UDim2.new(0, 0, 0, 36)
		return
	end

	for i, p in ipairs(players) do
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(1, -6, 0, 30)
		b.Position = UDim2.new(0, 3, 0, 3 + (i - 1) * 34)
		b.Text = tostring(p.DisplayName or p.Name) .. " (@" .. p.Name .. ")"
		b.TextColor3 = Color3.fromRGB(255, 255, 255)
		b.BackgroundColor3 = Color3.fromRGB(45, 45, 52)
		b.Font = Enum.Font.Gotham
		b.TextSize = 12
		b.ZIndex = 21
		b.Parent = dropdown

		local fired = 0
		local function choose()
			local now = os.clock()
			if now - fired < 0.15 then return end
			fired = now
			safe("setTarget", setTarget, p)
			dropdown.Visible = false
		end
		b.MouseButton1Click:Connect(choose)
		b.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch then choose() end
		end)
	end

	dropdown.CanvasSize = UDim2.new(0, 0, 0, #players * 34 + 8)
end

targetBtn = makeButton("TargetDropdown", "Target: none", UDim2.new(0, 10, 0, 48), UDim2.new(1, -20, 0, 30), function()
	rebuildDropdown()
	dropdown.Visible = not dropdown.Visible
end)

-- Decal / asset ID input
local decalLabel = Instance.new("TextLabel")
decalLabel.Size = UDim2.new(1, -20, 0, 12)
decalLabel.Position = UDim2.new(0, 10, 0, 84)
decalLabel.BackgroundTransparency = 1
decalLabel.Text = "Decal / Asset ID (press Enter to apply)"
decalLabel.TextColor3 = Color3.fromRGB(200, 200, 210)
decalLabel.TextSize = 11
decalLabel.Font = Enum.Font.Gotham
decalLabel.TextXAlignment = Enum.TextXAlignment.Left
decalLabel.Parent = main

decalBox = Instance.new("TextBox")
decalBox.Size = UDim2.new(1, -20, 0, 26)
decalBox.Position = UDim2.new(0, 10, 0, 98)
decalBox.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
decalBox.TextColor3 = Color3.fromRGB(255, 255, 255)
decalBox.PlaceholderText = "e.g. 80373024 or rbxassetid://80373024"
decalBox.Text = tostring(state.sprayAssetId)
decalBox.TextSize = 12
decalBox.Font = Enum.Font.Gotham
decalBox.ClearTextOnFocus = false
decalBox.Parent = main

local decalCorner = Instance.new("UICorner")
decalCorner.CornerRadius = UDim.new(0, 5)
decalCorner.Parent = decalBox

decalBox.FocusLost:Connect(function()
	safe("setAsset", setAsset, decalBox.Text)
	decalBox.Text = tostring(state.sprayAssetId)
end)

attachBtn = makeButton("AttachToggle", "Attach Under Target: OFF", UDim2.new(0, 10, 0, 130), UDim2.new(1, -20, 0, 30), function()
	if state.attach then
		stopAttach(true)
		setStatus("Detached")
	else
		startAttach()
	end
	refreshUI()
end)

sprayBtn = makeButton("SprayToggle", "Spray Under Target: OFF", UDim2.new(0, 10, 0, 164), UDim2.new(1, -20, 0, 30), function()
	if state.spray then
		stopSpray()
		setStatus("Spray stopped")
	else
		startSpray()
	end
	refreshUI()
end)

autoBtn = makeButton("AutoToggle", "Auto Reset + Spam: OFF", UDim2.new(0, 10, 0, 198), UDim2.new(1, -20, 0, 30), function()
	if state.autoLoop then
		stopAuto()
		setStatus("Auto reset OFF")
	else
		startAuto()
	end
	refreshUI()
end)

noclipBtn = makeButton("NoclipToggle", "Noclip: ON", UDim2.new(0, 10, 0, 232), UDim2.new(1, -20, 0, 30), function()
	if state.noclip then
		stopNoclip()
		state.noclip = false
		setStatus("Noclip OFF")
	else
		startNoclip()
		state.noclip = true
		setStatus("Noclip ON")
	end
	refreshUI()
end)

local intervalLabel = Instance.new("TextLabel")
intervalLabel.Size = UDim2.new(0, 120, 0, 12)
intervalLabel.Position = UDim2.new(0, 10, 0, 268)
intervalLabel.BackgroundTransparency = 1
intervalLabel.Text = "Interval (s)"
intervalLabel.TextColor3 = Color3.fromRGB(200, 200, 210)
intervalLabel.TextSize = 11
intervalLabel.Font = Enum.Font.Gotham
intervalLabel.TextXAlignment = Enum.TextXAlignment.Left
intervalLabel.Parent = main

local intervalBox = Instance.new("TextBox")
intervalBox.Size = UDim2.new(0, 120, 0, 24)
intervalBox.Position = UDim2.new(0, 10, 0, 281)
intervalBox.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
intervalBox.TextColor3 = Color3.fromRGB(255, 255, 255)
intervalBox.Text = tostring(state.interval)
intervalBox.TextSize = 12
intervalBox.Font = Enum.Font.Gotham
intervalBox.Parent = main

local intervalCorner = Instance.new("UICorner")
intervalCorner.CornerRadius = UDim.new(0, 5)
intervalCorner.Parent = intervalBox

intervalBox.FocusLost:Connect(function()
	local n = tonumber(intervalBox.Text)
	if n then
		state.interval = math.clamp(n, 0.01, 1)
	else
		setStatus("Bad interval number")
	end
	intervalBox.Text = tostring(state.interval)
end)

local offsetLabel = Instance.new("TextLabel")
offsetLabel.Size = UDim2.new(0, 120, 0, 12)
offsetLabel.Position = UDim2.new(0, 140, 0, 268)
offsetLabel.BackgroundTransparency = 1
offsetLabel.Text = "Under Y offset"
offsetLabel.TextColor3 = Color3.fromRGB(200, 200, 210)
offsetLabel.TextSize = 11
offsetLabel.Font = Enum.Font.Gotham
offsetLabel.TextXAlignment = Enum.TextXAlignment.Left
offsetLabel.Parent = main

local offsetBox = Instance.new("TextBox")
offsetBox.Size = UDim2.new(0, 120, 0, 24)
offsetBox.Position = UDim2.new(0, 140, 0, 281)
offsetBox.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
offsetBox.TextColor3 = Color3.fromRGB(255, 255, 255)
offsetBox.Text = tostring(state.underY)
offsetBox.TextSize = 12
offsetBox.Font = Enum.Font.Gotham
offsetBox.Parent = main

local offsetCorner = Instance.new("UICorner")
offsetCorner.CornerRadius = UDim.new(0, 5)
offsetCorner.Parent = offsetBox

offsetBox.FocusLost:Connect(function()
	local n = tonumber(offsetBox.Text)
	if n then
		state.underY = math.clamp(n, -8, -1)
	else
		setStatus("Bad offset number")
	end
	offsetBox.Text = tostring(state.underY)
end)

countLabel = Instance.new("TextLabel")
countLabel.Size = UDim2.new(1, -20, 0, 16)
countLabel.Position = UDim2.new(0, 10, 0, 311)
countLabel.BackgroundTransparency = 1
countLabel.Text = "Sprays fired: 0"
countLabel.TextColor3 = Color3.fromRGB(150, 220, 255)
countLabel.TextSize = 11
countLabel.Font = Enum.Font.Gotham
countLabel.TextXAlignment = Enum.TextXAlignment.Left
countLabel.Parent = main

local stopAllBtn = makeButton("StopAll", "Stop All", UDim2.new(0, 10, 0, 331), UDim2.new(0, 120, 0, 30), function()
	stopAuto()
	stopSpray()
	stopAttach(true)
	setStatus("Stopped all")
	refreshUI()
end)

local copyBtn = makeButton("CopyLogs", "Copy Logs", UDim2.new(0, 140, 0, 331), UDim2.new(0, 120, 0, 30), copyLogs)

statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -20, 0, 28)
statusLabel.Position = UDim2.new(0, 10, 0, 367)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "Ready"
statusLabel.TextColor3 = Color3.fromRGB(255, 200, 120)
statusLabel.TextSize = 11
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.TextWrapped = true
statusLabel.Parent = main

-- drag
local dragging = false
local dragStart = nil
local startPos = nil

title.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = main.Position
	end
end)

title.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) and dragStart then
		local delta = input.Position - dragStart
		main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end)

title.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)

-- enable noclip by default
startNoclip()
state.noclip = true

refreshUI()
setStatus("Ready - set decal ID, pick target, tap Auto Reset + Spam")
warn("[SprayWeld] loaded")
