-- MM2 WELD-UNDER + FORCED FLOOR CAM + REAL TAP (no FireServer)
-- Spray goes through the game's own SprayGui + a real screen tap on the floor,
-- so custom decal IDs work for everyone. No UseSpray:FireServer anywhere.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local VIM = game:GetService("VirtualInputManager")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local selectedTarget
local decalId = "99383394237713"

-- stop a previous execution of this script, otherwise two loops spray at once
if type(_G.MM2SprayStop) == "function" then
    pcall(_G.MM2SprayStop)
    _G.MM2SprayStop = nil
end

local sprayRunning = false
local attaching = false
local noclip = true

-- height relative to the target: negative = below, positive = above
local underY = -3.0

-- speed tuning
local SPRAY_CD = 1.0      -- minimum gap between taps (seconds)
local TAP_GAP = 0.3       -- gap between quick taps in one spray attempt
local TAP_TRIES = 4       -- quick taps before a spray counts as missed
local AIM_OFFSET = 0.8    -- move the spray point this far off the feet, toward the camera
local lastSprayAt = -999
local sprayHits = 0
local lastToyRequest = -999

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

-- count sprays that appear right under the target, so we know a tap actually placed one
workspace.DescendantAdded:Connect(function(inst)
    if inst:IsA("BasePart") and inst.Name == "Spray" then
        local tChar = selectedTarget and selectedTarget.Character
        local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
        local char = player.Character
        local root = tRoot or (char and char:FindFirstChild("HumanoidRootPart"))
        if not root or (inst.Position - root.Position).Magnitude < 6 then
            sprayHits = sprayHits + 1
        end
    end
end)

-- ===== hub weld: makes physics treat your root as a child of the target =====
local function attach(part, targetPart)
    pcall(function()
        if type(sethiddenproperty) ~= "function" then return end
        if type(InstanceHandle) == "table" and type(InstanceHandle.new) == "function" then
            sethiddenproperty(part, "PhysicsRepRootRef", InstanceHandle.new(targetPart or part))
        end
    end)
end

-- ================= GUI =================
local playerGui = player:WaitForChild("PlayerGui")

-- kill any GUI left over from a previous execution (prevents stacked copies)
local oldGui = playerGui:FindFirstChild("MM2CompactGui")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "MM2CompactGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 1000
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(200, 312)
-- parked on the left so it never covers the centre of the screen (the tap point)
frame.Position = UDim2.new(0, 8, 0.5, -156)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 9)
corner.Parent = frame

local function makeLabel(text, y, height)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -12, 0, height or 20)
    label.Position = UDim2.fromOffset(6, y)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.new(1, 1, 1)
    label.TextSize = 11
    label.Font = Enum.Font.GothamSemibold
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame
    return label
end

local function makeButton(text, y, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -12, 0, 24)
    button.Position = UDim2.fromOffset(6, y)
    button.BackgroundColor3 = Color3.fromRGB(55, 65, 90)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Text = text
    button.TextSize = 11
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

local function makeMiniButton(text, x, y, w, callback, textSize)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(w, 24)
    b.Position = UDim2.fromOffset(x, y)
    b.BackgroundColor3 = Color3.fromRGB(55, 65, 90)
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Text = text
    b.TextSize = textSize or 14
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

    -- if the game's own SprayGui button is underneath our panel, our frame would
    -- swallow the click, so get out of the way for the duration of the click
    local p = obj.AbsolutePosition + obj.AbsoluteSize * 0.5
    local fa, fs = frame.AbsolutePosition, frame.AbsoluteSize
    local covers = p.X >= fa.X and p.X <= fa.X + fs.X and p.Y >= fa.Y and p.Y <= fa.Y + fs.Y
    local wasVisible = frame.Visible
    if covers then
        frame.Visible = false
        task.wait(0.03)
    end

    local ok = false
    if type(firesignal) == "function" and obj:IsA("GuiButton") then
        ok = pcall(firesignal, obj.Activated)
    end
    if not ok then
        ok = pcall(function()
            VIM:SendMouseMoveEvent(p.X, p.Y, 0)
            VIM:SendMouseButtonEvent(p.X, p.Y, 0, true, game, 0)
            task.wait(0.03)
            VIM:SendMouseButtonEvent(p.X, p.Y, 0, false, game, 0)
        end)
    end

    if covers then frame.Visible = wasVisible end
    return ok
end

local titleLabel = makeLabel("MM2 Spray + Weld", 4, 18)
titleLabel.ZIndex = 10

-- forward-declared so the hide/minimize handlers can reach them
local playerList
local dropdownOpen = false
local showTab

statusLabel = makeLabel("Status: Ready", 290, 18)
statusLabel.TextSize = 10
statusLabel.TextColor3 = Color3.fromRGB(170, 220, 170)

-- minimize / expand (keeps the panel out of the way without losing state)
local minimized = false
local minimizeBtn
local hideBtn

local function applyMinimized(value)
    minimized = value
    for _, child in ipairs(frame:GetChildren()) do
        if child ~= titleLabel and child ~= minimizeBtn and child ~= hideBtn
            and child:IsA("GuiObject") then
            child.Visible = not value
        end
    end
    playerList.Visible = (not value) and dropdownOpen
    frame.Size = value and UDim2.fromOffset(200, 28) or UDim2.fromOffset(200, 312)
    frame.BackgroundTransparency = value and 0.15 or 0
    minimizeBtn.Text = value and "+" or "—"
end

minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.fromOffset(20, 18)
minimizeBtn.Position = UDim2.new(1, -24, 0, 3)
minimizeBtn.BackgroundColor3 = Color3.fromRGB(70, 80, 105)
minimizeBtn.TextColor3 = Color3.new(1, 1, 1)
minimizeBtn.Text = "—"
minimizeBtn.TextSize = 12
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.ZIndex = 11
minimizeBtn.Parent = frame

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 5)
minCorner.Parent = minimizeBtn

minimizeBtn.MouseButton1Click:Connect(function()
    applyMinimized(not minimized)
end)

-- Hide the whole panel; a small "MM2" tab stays on screen to bring it back
hideBtn = Instance.new("TextButton")
hideBtn.Size = UDim2.fromOffset(40, 18)
hideBtn.Position = UDim2.new(1, -68, 0, 3)
hideBtn.BackgroundColor3 = Color3.fromRGB(70, 80, 105)
hideBtn.TextColor3 = Color3.new(1, 1, 1)
hideBtn.Text = "Hide"
hideBtn.TextSize = 10
hideBtn.Font = Enum.Font.GothamBold
hideBtn.ZIndex = 11
hideBtn.Parent = frame

local hideCorner = Instance.new("UICorner")
hideCorner.CornerRadius = UDim.new(0, 5)
hideCorner.Parent = hideBtn

showTab = Instance.new("TextButton")
showTab.Size = UDim2.fromOffset(54, 26)
showTab.Position = UDim2.fromOffset(8, 8)
showTab.BackgroundColor3 = Color3.fromRGB(55, 65, 90)
showTab.TextColor3 = Color3.new(1, 1, 1)
showTab.Text = "MM2"
showTab.TextSize = 12
showTab.Font = Enum.Font.GothamBold
showTab.Visible = false
showTab.ZIndex = 1000
showTab.Parent = gui

local tabCorner = Instance.new("UICorner")
tabCorner.CornerRadius = UDim.new(0, 6)
tabCorner.Parent = showTab

local function setPanelVisible(value)
    frame.Visible = value
    showTab.Visible = not value
end

hideBtn.MouseButton1Click:Connect(function()
    setPanelVisible(false)
end)

showTab.MouseButton1Click:Connect(function()
    setPanelVisible(true)
end)

-- RightShift also toggles the panel (handy with a keyboard)
UIS.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        setPanelVisible(not frame.Visible)
    end
end)

-- drag by the title strip: works with touch (Frame.Draggable is mouse-only)
do
    local dragging, dragStart, startAbs
    frame.InputBegan:Connect(function(input)
        local t = input.UserInputType
        if (t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch)
            and input.Position.Y - frame.AbsolutePosition.Y <= 24 then
            dragging = true
            dragStart = input.Position
            startAbs = frame.AbsolutePosition
        end
    end)
    frame.InputChanged:Connect(function(input)
        if not dragging or not startAbs then return end
        local t = input.UserInputType
        if t == Enum.UserInputType.MouseMovement or t == Enum.UserInputType.Touch then
            local delta = input.Position - dragStart
            local vp = gui.AbsoluteSize
            local x = math.clamp(startAbs.X + delta.X, -200, vp.X - 40)
            local y = math.clamp(startAbs.Y + delta.Y, 0, vp.Y - 32)
            frame.Position = UDim2.fromOffset(x, y)
        end
    end)
    local function endDrag(input)
        local t = input.UserInputType
        if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
            dragging = false
        end
    end
    frame.InputEnded:Connect(endDrag)
    UIS.InputEnded:Connect(endDrag)
end

-- ================= PLAYER DROPDOWN =================
playerList = Instance.new("ScrollingFrame")
playerList.Size = UDim2.new(1, -12, 0, 84)
playerList.Position = UDim2.fromOffset(6, 56)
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

targetButton = makeButton("Select Player  ▼", 28, function()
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

-- ================= DECAL INPUT =================
local decalBox = Instance.new("TextBox")
decalBox.Size = UDim2.new(1, -12, 0, 24)
decalBox.Position = UDim2.fromOffset(6, 144)
decalBox.BackgroundColor3 = Color3.fromRGB(42, 42, 52)
decalBox.TextColor3 = Color3.new(1, 1, 1)
decalBox.PlaceholderText = "Decal ID"
decalBox.Text = decalId
decalBox.TextSize = 11
decalBox.Font = Enum.Font.Gotham
decalBox.ClearTextOnFocus = false
decalBox.Parent = frame

local boxCorner = Instance.new("UICorner")
boxCorner.CornerRadius = UDim.new(0, 6)
boxCorner.Parent = decalBox

-- ================= OFFSET ADJUSTER =================
local offsetTitle = Instance.new("TextLabel")
offsetTitle.Size = UDim2.fromOffset(40, 24)
offsetTitle.Position = UDim2.fromOffset(6, 172)
offsetTitle.BackgroundTransparency = 1
offsetTitle.Text = "Offset:"
offsetTitle.TextColor3 = Color3.new(1, 1, 1)
offsetTitle.TextSize = 11
offsetTitle.Font = Enum.Font.GothamSemibold
offsetTitle.TextXAlignment = Enum.TextXAlignment.Left
offsetTitle.Parent = frame

local offsetValue = Instance.new("TextBox")
offsetValue.Size = UDim2.fromOffset(80, 24)
offsetValue.Position = UDim2.fromOffset(80, 172)
offsetValue.BackgroundColor3 = Color3.fromRGB(42, 42, 52)
offsetValue.TextColor3 = Color3.new(1, 1, 1)
offsetValue.Text = string.format("%.2f", underY)
offsetValue.TextSize = 11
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

makeMiniButton("-", 48, 172, 30, function() changeOffset(-0.25) end)
makeMiniButton("+", 162, 172, 32, function() changeOffset(0.25) end)

offsetValue.FocusLost:Connect(function()
    local n = tonumber(offsetValue.Text)
    if n then
        underY = math.clamp(n, -12, 6)
    else
        setStatus("Bad offset number")
    end
    updateOffsetLabel()
end)

-- ================= WELD UNDER TARGET =================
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
    if attachButton then attachButton.Text = "Weld Under: OFF" end
end

local function startAttach()
    if not selectedTarget then setStatus("Select a player first"); return false end
    attaching = true
    if attachConn then attachConn:Disconnect() end

    attachConn = RunService.Heartbeat:Connect(function()
        if not attaching then return end
        pcall(function()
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
    end)

    if attachButton then attachButton.Text = "Weld Under: ON" end
    setStatus("Welded under " .. selectedTarget.Name)
    return true
end

attachButton = makeMiniButton("Weld Under: OFF", 6, 200, 91, function()
    if attaching then
        stopAttach()
        setStatus("Detached")
    else
        startAttach()
    end
end, 10)

-- ================= NOCLIP =================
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

local noclipButton = makeMiniButton("Noclip: ON", 103, 200, 91, function()
    if noclip then
        noclip = false
        stopNoclip()
        noclipButton.Text = "Noclip: OFF"
    else
        noclip = true
        startNoclip()
        noclipButton.Text = "Noclip: ON"
    end
end, 10)

-- ================= SPRAY TOOL =================
local function getSprayTool()
    local character = player.Character
    local backpack = player:FindFirstChildOfClass("Backpack")

    local tool = character and character:FindFirstChild("SprayPaint")
    if not tool and backpack then tool = backpack:FindFirstChild("SprayPaint") end

    if not tool and (os.clock() - lastToyRequest) > 2 then
        lastToyRequest = os.clock()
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

-- ================= SPRAY GUI =================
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
        -- re-click the saved item each time: this is what actually selects the
        -- decal in the game's spray menu (free, no server call)
        guiActivate(cachedItem)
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
    return true
end

-- ================= FLOOR POINT UNDER TARGET =================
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

-- Aim a bit off the feet (toward the camera) so the tap can't clip a leg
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

-- ================= FORCED FLOOR CAMERA =================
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

-- ================= REAL TAP (touch / mouse, no FireServer) =================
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
    RunService.RenderStepped:Wait()

    P = sprayPoint() or P
    local sp = cam:WorldToScreenPoint(P)
    local vp = cam.ViewportSize
    local x, y = sp.X, sp.Y
    if sp.Z <= 0 or x < 2 or y < 2 or x > vp.X - 2 or y > vp.Y - 2 then
        x, y = vp.X * 0.5, vp.Y * 0.62
    end

    -- only our panel is hidden, and only for the instant of the tap
    local hid = false
    if frame.Visible and insideFrame(x, y) then
        frame.Visible = false
        hid = true
        RunService.RenderStepped:Wait()
    end

    tapScreen(x, y)

    if hid then frame.Visible = true end
    return true
end

-- ================= SPRAY LOOP =================
local function characterAlive()
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    return char ~= nil
        and hum ~= nil
        and hum.Health > 0
        and char:FindFirstChild("HumanoidRootPart") ~= nil
end

-- waits for the next life; never gives up on its own, so a round end cannot
-- kill the loop (this was why you had to press Start again)
local function waitForRespawn(timeout)
    local deadline = os.clock() + (timeout or 10)
    while os.clock() < deadline do
        if not sprayRunning then return false end
        if characterAlive() then return true end
        task.wait(0.05)
    end
    return characterAlive()
end

local function waitForSpray(before, timeout)
    local deadline = os.clock() + (timeout or 0.9)
    while os.clock() < deadline do
        if sprayHits > before then return true end
        task.wait(0.05)
    end
    return sprayHits > before
end

local function tryTap()
    local before = sprayHits
    if not tapFloor() then return false end
    if waitForSpray(before, 0.9) then
        lastSprayAt = os.clock()
        return true
    end
    return false
end

-- taps a few times in quick succession until the decal actually lands
local function placeSpray()
    for attempt = 1, TAP_TRIES do
        if not sprayRunning or not characterAlive() then return false end

        if attempt > 1 then
            task.wait(TAP_GAP)
            -- keep the decal selected without re-adding it (no duplicate items)
            if cachedItem and cachedItem.Parent and cachedFor == tostring(decalId) then
                guiActivate(cachedItem)
            else
                ensureDecalSelected()
            end
            task.wait(0.05)
        end

        if tryTap() then return true end
    end
    return false
end

local function sprayOnce()
    if not characterAlive() then return false, "dead" end

    local wait = SPRAY_CD - (os.clock() - lastSprayAt)
    if wait > 0 then task.wait(wait) end

    if not equipSpray() then return false, "no spray tool" end
    if not ensureDecalSelected() then return false, "decal select failed" end

    if placeSpray() then return true end
    return false, "tap missed"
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
    lastSprayAt = -999
    lastToyRequest = -999
    sprayRunning = true

    sprayThread = task.spawn(function()
        while sprayRunning do
            if not characterAlive() then
                -- round ended / respawning: hold here and pick straight back up
                setStatus("Waiting for round / respawn...")
                task.wait(0.2)
            else
                -- pcall so a single game-GUI hiccup can never kill the loop
                local success, ok, reason = pcall(sprayOnce)
                if not success then
                    ok, reason = false, "error: " .. tostring(ok)
                end
                if not sprayRunning then break end

                if ok then
                    setStatus("Sprayed - resetting")
                    local char = player.Character
                    local hum = char and char:FindFirstChildOfClass("Humanoid")
                    if hum and hum.Health > 0 then hum.Health = 0 end
                    if waitForRespawn(10) then
                        cachedItem, cachedFor = nil, nil
                    end
                else
                    setStatus("Retrying: " .. tostring(reason))
                    task.wait(0.25)
                end
            end
        end
        sprayThread = nil
    end)

    setStatus("Spray running (floor aim)")
end

-- ================= ACTION BUTTONS =================
local startButton = makeButton("Start Spray (Auto Reset)", 228, startSpray)
startButton.Size = UDim2.new(1, -12, 0, 28)
startButton.BackgroundColor3 = Color3.fromRGB(45, 120, 70)

local stopButton = makeMiniButton("Stop", 6, 262, 91, function()
    stopSpray()
    stopAttach()
    setStatus("Stopped")
end, 10)
stopButton.BackgroundColor3 = Color3.fromRGB(120, 62, 62)

local closeButton = makeMiniButton("Close", 103, 262, 91, function()
    stopSpray()
    stopAttach()
    stopNoclip()
    gui:Destroy()
end, 10)
closeButton.BackgroundColor3 = Color3.fromRGB(85, 60, 60)

-- ================= RESPAWN / ROUND CHANGE =================
player.CharacterAdded:Connect(function()
    cachedItem, cachedFor = nil, nil
    lastSprayAt = -999
    lastToyRequest = -999
    if noclip then
        stopNoclip()
        startNoclip()
    end
end)

player.CharacterRemoving:Connect(function()
    cachedItem, cachedFor = nil, nil
    lastSprayAt = -999
end)

-- keep the dropdown in sync (players join/leave during rounds)
task.spawn(function()
    while gui.Parent do
        task.wait(2)
        if dropdownOpen then
            pcall(refreshPlayers)
        end
    end
end)

_G.MM2SprayStop = function()
    stopSpray()
    stopAttach()
    stopNoclip()
    if gui and gui.Parent then gui:Destroy() end
end

startNoclip()
