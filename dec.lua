-- MM2 SPRAY + WELD (updated: aim offset, cooldown guard, verify + retry, no FireServer)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local VIM = game:GetService("VirtualInputManager")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local selectedTarget
local decalId = "99383394237713"
local sprayRunning = false
local attaching = false
local noclip = true
local underY = -3.0

local SPRAY_CD = 5.0
local AIM_OFFSET = 0.8
local lastSprayAt = -999
local sprayHits = 0

local attachConn, noclipConn, sprayThread, floorCamConn
local cachedItem, cachedFor
local statusLabel
local attachButton
local stopAttach, stopSpray, startFloorCam, stopFloorCam

local function setStatus(t)
    if statusLabel and statusLabel.Parent then
        statusLabel.Text = "Status: " .. tostring(t)
    end
end

workspace.DescendantAdded:Connect(function(inst)
    if inst:IsA("BasePart") and inst.Name == "Spray" then
        local char = player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not root or (inst.Position - root.Position).Magnitude < 25 then
            sprayHits = sprayHits + 1
        end
    end
end)

local function attach(part, targetPart)
    pcall(function()
        if type(sethiddenproperty) ~= "function" then return end
        if type(InstanceHandle) == "table" and type(InstanceHandle.new) == "function" then
            sethiddenproperty(part, "PhysicsRepRootRef", InstanceHandle.new(targetPart or part))
        end
    end)
end

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "MM2CompactGui"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(230, 410)
frame.Position = UDim2.new(0, 10, 0.5, -205)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 9)
corner.Parent = frame

local function makeLabel(text, y, height)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -16, 0, height or 22)
    label.Position = UDim2.fromOffset(8, y)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.new(1, 1, 1)
    label.TextSize = 13
    label.Font = Enum.Font.GothamSemibold
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame
    return label
end

local function makeButton(text, y, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -16, 0, 27)
    button.Position = UDim2.fromOffset(8, y)
    button.BackgroundColor3 = Color3.fromRGB(55, 65, 90)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Text = text
    button.TextSize = 12
    button.Font = Enum.Font.GothamSemibold
    button.Parent = frame
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = button
    button.MouseButton1Click:Connect(function()
        local ok, err = pcall(callback)
        if not ok then setStatus("Error: " .. tostring(err)); warn(err) end
    end)
    return button
end

local function makeMiniButton(text, x, y, w, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(w, 27)
    b.Position = UDim2.fromOffset(x, y)
    b.BackgroundColor3 = Color3.fromRGB(55, 65, 90)
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Text = text
    b.TextSize = 16
    b.Font = Enum.Font.GothamBold
    b.Parent = frame
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = b
    b.MouseButton1Click:Connect(function()
        local ok, err = pcall(callback)
        if not ok then setStatus("Error: " .. tostring(err)) end
    end)
    return b
end

local function guiActivate(obj)
    if not obj or not obj.Parent then return false end
    if type(firesignal) == "function" and obj:IsA("GuiButton") then
        local ok = pcall(firesignal, obj.Activated)
        if ok then return true end
    end
    local p = obj.AbsolutePosition + obj.AbsoluteSize * 0.5
    local ok = pcall(function()
        VIM:SendMouseButtonEvent(p.X, p.Y, 0, true, game, 0)
        task.wait(0.05)
        VIM:SendMouseButtonEvent(p.X, p.Y, 0, false, game, 0)
    end)
    return ok
end

makeLabel("MM2 Spray + Weld", 5, 22)
statusLabel = makeLabel("Status: Ready", 378, 24)
statusLabel.TextColor3 = Color3.fromRGB(170, 220, 170)

-- Player list
local dropdownOpen = false
local playerList = Instance.new("ScrollingFrame")
playerList.Size = UDim2.new(1, -16, 0, 96)
playerList.Position = UDim2.fromOffset(8, 60)
playerList.BackgroundColor3 = Color3.fromRGB(38, 38, 48)
playerList.BorderSizePixel = 0
playerList.ScrollBarThickness = 4
playerList.CanvasSize = UDim2.new()
playerList.Visible = false
playerList.ZIndex = 5
playerList.Parent = frame

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 3)
listLayout.Parent = playerList

local targetButton

local function refreshPlayers()
    for _, child in ipairs(playerList:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player then
            local button = Instance.new("TextButton")
            button.Size = UDim2.new(1, -6, 0, 25)
            button.BackgroundColor3 = Color3.fromRGB(58, 65, 85)
            button.TextColor3 = Color3.new(1, 1, 1)
            button.TextSize = 12
            button.Font = Enum.Font.Gotham
            button.Text = p.DisplayName .. " (@" .. p.Name .. ")"
            button.ZIndex = 6
            button.Parent = playerList
            button.MouseButton1Click:Connect(function()
                selectedTarget = p
                targetButton.Text = "Target: " .. p.Name
                dropdownOpen = false
                playerList.Visible = false
            end)
        end
    end
    task.wait()
    playerList.CanvasSize = UDim2.fromOffset(0, listLayout.AbsoluteContentSize.Y + 5)
end

targetButton = makeButton("Select Player  ▼", 30, function()
    dropdownOpen = not dropdownOpen
    playerList.Visible = dropdownOpen
    targetButton.Text = dropdownOpen
        and "Select Player  ▲"
        or (selectedTarget and "Target: " .. selectedTarget.Name or "Select Player  ▼")
end)

refreshPlayers()
Players.PlayerAdded:Connect(refreshPlayers)
Players.PlayerRemoving:Connect(function(p)
    if p == selectedTarget then
        selectedTarget = nil
        targetButton.Text = "Select Player  ▼"
        if stopAttach then stopAttach() end
    end
    task.defer(refreshPlayers)
end)

-- Decal input
local decalBox = Instance.new("TextBox")
decalBox.Size = UDim2.new(1, -16, 0, 27)
decalBox.Position = UDim2.fromOffset(8, 160)
decalBox.BackgroundColor3 = Color3.fromRGB(42, 42, 52)
decalBox.TextColor3 = Color3.new(1, 1, 1)
decalBox.PlaceholderText = "Decal ID"
decalBox.Text = decalId
decalBox.TextSize = 12
decalBox.Font = Enum.Font.Gotham
decalBox.ClearTextOnFocus = false
decalBox.Parent = frame

local boxCorner = Instance.new("UICorner")
boxCorner.CornerRadius = UDim.new(0, 6)
boxCorner.Parent = decalBox

-- Offset
local offsetTitle = Instance.new("TextLabel")
offsetTitle.Size = UDim2.fromOffset(52, 27)
offsetTitle.Position = UDim2.fromOffset(8, 190)
offsetTitle.BackgroundTransparency = 1
offsetTitle.Text = "Offset:"
offsetTitle.TextColor3 = Color3.new(1, 1, 1)
offsetTitle.TextSize = 12
offsetTitle.Font = Enum.Font.GothamSemibold
offsetTitle.TextXAlignment = Enum.TextXAlignment.Left
offsetTitle.Parent = frame

local offsetValue = Instance.new("TextBox")
offsetValue.Size = UDim2.fromOffset(56, 27)
offsetValue.Position = UDim2.fromOffset(112, 190)
offsetValue.BackgroundColor3 = Color3.fromRGB(42, 42, 52)
offsetValue.TextColor3 = Color3.new(1, 1, 1)
offsetValue.Text = string.format("%.2f", underY)
offsetValue.TextSize = 12
offsetValue.Font = Enum.Font.Gotham
offsetValue.ClearTextOnFocus = false
offsetValue.Parent = frame

local ovCorner = Instance.new("UICorner")
ovCorner.CornerRadius = UDim.new(0, 6)
ovCorner.Parent = offsetValue

local function updateOffsetLabel()
    offsetValue.Text = string.format("%.2f", underY)
end

local function changeOffset(delta)
    underY = math.clamp(underY + delta, -12, 6)
    updateOffsetLabel()
    setStatus("Offset: " .. string.format("%.2f", underY))
end

makeMiniButton("-", 62, 190, 44, function() changeOffset(-0.25) end)
makeMiniButton("+", 172, 190, 50, function() changeOffset(0.25) end)

offsetValue.FocusLost:Connect(function()
    local n = tonumber(offsetValue.Text)
    if n then
        underY = math.clamp(n, -12, 6)
    else
        setStatus("Bad offset number")
    end
    updateOffsetLabel()
end)

-- Weld
stopAttach = function()
    attaching = false
    if attachConn then attachConn:Disconnect(); attachConn = nil end
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if hum then pcall(function() hum.PlatformStand = false end) end
    if root then
        pcall(function() attach(root, root) end)
        pcall(function()
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end)
    end
    if attachButton then attachButton.Text = "Weld Under Target: OFF" end
end

local function startAttach()
    if not selectedTarget then setStatus("Select a player first"); return false end
    attaching = true
    if attachConn then attachConn:Disconnect() end
    attachConn = RunService.Heartbeat:Connect(function()
        if not attaching then return end
        local tChar = selectedTarget and selectedTarget.Character
        local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
        local mChar = player.Character
        local mRoot = mChar and mChar:FindFirstChild("HumanoidRootPart")
        local hum = mChar and mChar:FindFirstChildOfClass("Humanoid")
        if tRoot and mRoot and hum and hum.Health > 0 then
            hum.PlatformStand = true
            mRoot.CFrame = CFrame.new(tRoot.Position + Vector3.new(0, underY, 0))
            mRoot.AssemblyLinearVelocity = Vector3.zero
            mRoot.AssemblyAngularVelocity = Vector3.zero
            mRoot.Velocity = Vector3.zero
            mRoot.RotVelocity = Vector3.zero
            attach(mRoot, tRoot)
        end
    end)
    if attachButton then attachButton.Text = "Weld Under Target: ON" end
    setStatus("Welded under " .. selectedTarget.Name)
    return true
end

attachButton = makeButton("Weld Under Target: OFF", 220, function()
    if attaching then
        stopAttach()
        setStatus("Detached")
    else
        startAttach()
    end
end)

-- Noclip
local function startNoclip()
    if noclipConn then return end
    noclipConn = RunService.Stepped:Connect(function()
        local char = player.Character
        if not char then return end
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                part.CanCollide = false
            end
        end
    end)
end

local function stopNoclip()
    if noclipConn then noclipConn:Disconnect(); noclipConn = nil end
end

local noclipButton = makeButton("Noclip: ON", 252, function()
    if noclip then
        noclip = false
        stopNoclip()
        noclipButton.Text = "Noclip: OFF"
    else
        noclip = true
        startNoclip()
        noclipButton.Text = "Noclip: ON"
    end
end)

-- Spray tool
local function getSprayTool()
    local character = player.Character
    local backpack = player:FindFirstChildOfClass("Backpack")
    local tool = character and character:FindFirstChild("SprayPaint")
    if not tool and backpack then tool = backpack:FindFirstChild("SprayPaint") end
    if not tool then
        pcall(function()
            ReplicatedStorage.Remotes.Extras.ReplicateToy:InvokeServer("SprayPaint")
        end)
        task.wait(0.4)
        backpack = player:FindFirstChildOfClass("Backpack")
        tool = backpack and backpack:FindFirstChild("SprayPaint")
    end
    if not tool then
        local function find(c)
            if not c then return nil end
            for _, o in ipairs(c:GetChildren()) do
                if o:IsA("Tool") and tostring(o.Name):lower():find("spray") then
                    return o
                end
            end
        end
        tool = find(character) or find(backpack)
    end
    return tool
end

local function equipSpray()
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return false end
    local tool = character and character:FindFirstChild("SprayPaint")
    if tool then return true end
    tool = getSprayTool()
    if tool then
        pcall(function() humanoid:EquipTool(tool) end)
        task.wait(0.15)
        return true
    end
    return false
end

-- Spray GUI
local function getSprayGui()
    local pg = player:FindFirstChildOfClass("PlayerGui")
    if not pg then return nil end
    local sg = pg:FindFirstChild("SprayGui")
    if sg then return sg end
    for _, c in ipairs(pg:GetChildren()) do
        if c:IsA("ScreenGui") and tostring(c.Name):lower():find("spray") then
            return c
        end
    end
    return nil
end

local function findAddParts()
    local sg = getSprayGui()
    if not sg then return nil end
    local main = sg:FindFirstChild("Main") or sg
    local container = main:FindFirstChild("Container") or main
    local add = container:FindFirstChild("Add")
    if not add then
        for _, d in ipairs(container:GetDescendants()) do
            if d.Name == "Add" then add = d; break end
        end
    end
    if not add then return nil end
    local textBox = add:FindFirstChild("Frame")
    textBox = textBox and textBox:FindFirstChild("Container")
    textBox = textBox and textBox:FindFirstChild("TextBox")
    if not textBox then
        for _, d in ipairs(add:GetDescendants()) do
            if d:IsA("TextBox") then textBox = d; break end
        end
    end
    local addButton = add:FindFirstChild("TextButton")
    if not addButton then
        for _, d in ipairs(add:GetDescendants()) do
            if d:IsA("TextButton") then addButton = d; break end
        end
    end
    local scrolling
    for _, d in ipairs(container:GetDescendants()) do
        if d:IsA("ScrollingFrame") then scrolling = d; break end
    end
    return textBox, addButton, scrolling
end

local function ensureDecalSelected(force)
    local id = tostring(decalId)
    if id == "" then return false end
    if not force and cachedItem and cachedItem.Parent and cachedFor == id then
        return true
    end
    cachedItem, cachedFor = nil, nil
    local textBox, addButton, scrolling = findAddParts()
    if not scrolling then
        setStatus("SprayGui not open (equip the spray first)")
        return false
    end
    local existing = {}
    for _, d in ipairs(scrolling:GetDescendants()) do
        if d:IsA("ImageButton") then existing[d] = true end
    end
    if textBox and addButton then
        textBox.Text = id
        guiActivate(addButton)
    end
    local found
    local deadline = os.clock() + 3
    while os.clock() < deadline and not found do
        for _, d in ipairs(scrolling:GetDescendants()) do
            if d:IsA("ImageButton") and not existing[d] then
                found = d
                break
            end
        end
        if not found then
            for _, d in ipairs(scrolling:GetDescendants()) do
                if d:IsA("ImageButton") and tostring(d.Image):find(id, 1, true) then
                    found = d
                    break
                end
            end
        end
        if not found then task.wait(0.1) end
    end
    if not found then
        for _, d in ipairs(scrolling:GetDescendants()) do
            if d:IsA("ImageButton") then found = d end
        end
    end
    if not found then return false end
    cachedItem, cachedFor = found, id
    guiActivate(found)
    task.wait(0.1)
    return true
end

-- Floor point directly under the target
local function floorPointUnderTarget()
    local tChar = selectedTarget and selectedTarget.Character
    local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
    local mChar = player.Character
    local mRoot = mChar and mChar:FindFirstChild("HumanoidRootPart")
    local ref = tRoot or mRoot
    if not ref then return nil end
    local ignore = {}
    if mChar then ignore[#ignore + 1] = mChar end
    if tChar then ignore[#ignore + 1] = tChar end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = ignore
    params.IgnoreWater = true
    local hit = workspace:Raycast(ref.Position + Vector3.new(0, 2, 0), Vector3.new(0, -80, 0), params)
    if not hit then
        hit = workspace:Raycast(ref.Position, Vector3.new(0, -80, 0), params)
    end
    return hit and hit.Position or nil
end

-- Aim point nudged toward the camera so a tap can't clip a leg/foot
local function sprayPoint()
    local P = floorPointUnderTarget()
    if not P then return nil end
    local cam = workspace.CurrentCamera
    if not cam then return P end
    local dir = cam.CFrame.Position - P
    dir = Vector3.new(dir.X, 0, dir.Z)
    if dir.Magnitude < 0.5 then
        dir = Vector3.new(0, 0, 1)
    else
        dir = dir.Unit
    end
    local nx = P.X + dir.X * AIM_OFFSET
    local nz = P.Z + dir.Z * AIM_OFFSET
    local mChar = player.Character
    local tChar = selectedTarget and selectedTarget.Character
    local ignore = {}
    if mChar then ignore[#ignore + 1] = mChar end
    if tChar then ignore[#ignore + 1] = tChar end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = ignore
    params.IgnoreWater = true
    local hit = workspace:Raycast(Vector3.new(nx, P.Y + 6, nz), Vector3.new(0, -20, 0), params)
    if hit then return hit.Position end
    return Vector3.new(nx, P.Y, nz)
end

-- Forced floor camera
local function updateFloorCam()
    local cam = workspace.CurrentCamera
    if not cam then return end
    local P = sprayPoint()
    if not P then return end
    local flat = cam.CFrame.Position - P
    flat = Vector3.new(flat.X, 0, flat.Z)
    if flat.Magnitude < 0.5 then
        flat = Vector3.new(0, 0, 1)
    else
        flat = flat.Unit
    end
    local C = P + flat * 3 + Vector3.new(0, 3.5, 0)
    cam.CameraType = Enum.CameraType.Scriptable
    cam.CFrame = CFrame.lookAt(C, P + Vector3.new(0, 0.5, 0))
end

startFloorCam = function()
    if floorCamConn then return end
    updateFloorCam()
    floorCamConn = RunService.RenderStepped:Connect(updateFloorCam)
end

stopFloorCam = function()
    if floorCamConn then floorCamConn:Disconnect(); floorCamConn = nil end
    local cam = workspace.CurrentCamera
    if cam then cam.CameraType = Enum.CameraType.Custom end
end

-- Real tap (touch / mouse), never FireServer
local function tapScreen(x, y)
    local usedTouch = false
    if UIS.TouchEnabled and not UIS.MouseEnabled then
        usedTouch = pcall(function()
            local vu = game:GetService("VirtualUser")
            vu:Button1Down(Vector2.new(x, y))
            task.wait(0.08)
            vu:Button1Up(Vector2.new(x, y))
        end)
    end
    if not usedTouch then
        pcall(function()
            VIM:SendMouseMoveEvent(x, y, 0)
            VIM:SendMouseButtonEvent(x, y, 0, true, game, 0)
            task.wait(0.08)
            VIM:SendMouseButtonEvent(x, y, 0, false, game, 0)
        end)
    end
end

local function insideFrame(x, y)
    local a = frame.AbsolutePosition
    local s = frame.AbsoluteSize
    return x >= a.X and x <= a.X + s.X and y >= a.Y and y <= a.Y + s.Y
end

local function tapFloor()
    local cam = workspace.CurrentCamera
    if not cam then return false end
    local P = sprayPoint()
    if not P then return false end
    updateFloorCam()
    task.wait()
    task.wait()
    P = sprayPoint() or P
    local sp = cam:WorldToScreenPoint(P)
    local vp = cam.ViewportSize
    local x, y = sp.X, sp.Y
    if sp.Z <= 0 or x < 2 or y < 2 or x > vp.X - 2 or y > vp.Y - 2 then
        x, y = vp.X * 0.5, vp.Y * 0.62
    end
    local hid = false
    if insideFrame(x, y) then
        gui.Enabled = false
        hid = true
        task.wait(0.05)
    end
    tapScreen(x, y)
    if hid then
        task.wait(0.05)
        gui.Enabled = true
    end
    return true
end

-- Spray loop
local function waitForAlive(timeout)
    local deadline = os.clock() + (timeout or 10)
    while os.clock() < deadline do
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if char and hum and hum.Health > 0 and char:FindFirstChild("HumanoidRootPart") then
            return true
        end
        if not sprayRunning then return false end
        task.wait(0.1)
    end
    return false
end

local function waitForSpray(before, timeout)
    local deadline = os.clock() + (timeout or 1.2)
    while os.clock() < deadline do
        if sprayHits > before then return true end
        task.wait(0.1)
    end
    return sprayHits > before
end

local function tryTap()
    local before = sprayHits
    if not tapFloor() then return false end
    if waitForSpray(before, 1.2) then
        lastSprayAt = os.clock()
        return true
    end
    return false
end

local function sprayOnce()
    local wait = SPRAY_CD - (os.clock() - lastSprayAt)
    if wait > 0 then task.wait(wait) end
    if not equipSpray() then return false, "spray tool unavailable" end
    task.wait(0.2)
    if not ensureDecalSelected() then return false, "decal select failed" end
    task.wait(0.15)
    if tryTap() then
        task.wait(0.5)
        return true
    end
    if not ensureDecalSelected(true) then return false, "decal reselect failed" end
    task.wait(0.2)
    if tryTap() then
        task.wait(0.5)
        return true
    end
    return false, "no spray placed"
end

stopSpray = function()
    sprayRunning = false
    if sprayThread then
        pcall(task.cancel, sprayThread)
        sprayThread = nil
    end
    stopFloorCam()
end

local function startSpray()
    stopSpray()
    local id = decalBox.Text:match("%d+")
    if not id then setStatus("Enter a decal ID"); return end
    decalId = id
    if not selectedTarget then setStatus("Select a player"); return end
    if not attaching then startAttach() end
    if not noclip then
        noclip = true
        startNoclip()
        if noclipButton then noclipButton.Text = "Noclip: ON" end
    end
    startFloorCam()
    cachedItem, cachedFor = nil, nil
    sprayRunning = true
    sprayThread = task.spawn(function()
        while sprayRunning do
            if not waitForAlive(10) then break end
            local ok, reason = sprayOnce()
            if ok and sprayRunning then
                setStatus("Resetting...")
                local char = player.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 then hum.Health = 0 end
                task.wait(1.4)
            else
                if sprayRunning then setStatus("Spray failed: " .. tostring(reason)) end
                task.wait(0.8)
            end
        end
        sprayThread = nil
    end)
    setStatus("Spray running (floor aim)")
end

makeButton("Start Spray (Auto Reset)", 284, startSpray)

makeButton("Stop Everything", 316, function()
    stopSpray()
    stopAttach()
    setStatus("Stopped")
end)

makeButton("Close GUI", 348, function()
    stopSpray()
    stopAttach()
    stopNoclip()
    gui:Destroy()
end)

player.CharacterAdded:Connect(function()
    task.wait(1)
    if sprayRunning then
        cachedItem, cachedFor = nil, nil
    end
end)

startNoclip()
