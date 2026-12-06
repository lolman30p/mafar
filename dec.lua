
-- MM2 COMPACT SPRAY + FOLLOW GUI
-- Client-side script

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local VIM = game:GetService("VirtualInputManager")

local player = Players.LocalPlayer
local selectedTarget
local decalId = "109974231287825"

local sprayRunning = false
local following = false
local cameraDown = false

local followConnection
local cameraConnection
local sprayThread

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "MM2CompactGui"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(230, 390)
frame.Position = UDim2.new(0.5, -115, 0.5, -195)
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

    button.MouseButton1Click:Connect(callback)
    return button
end

makeLabel("MM2 Spray + Follow", 5, 22)

local status = makeLabel("Status: Ready", 355, 20)
status.TextColor3 = Color3.fromRGB(170, 220, 170)

-- PLAYER DROPDOWN
local dropdownOpen = false
local playerList
local targetButton

-- FIX: Declare targetButton before assigning its callback
targetButton = makeButton("Select Player  ▼", 32, function()
    dropdownOpen = not dropdownOpen

    if playerList then
        playerList.Visible = dropdownOpen
    end

    targetButton.Text = dropdownOpen
        and "Select Player  ▲"
        or (selectedTarget and "Target: " .. selectedTarget.Name
            or "Select Player  ▼")
end)

playerList = Instance.new("ScrollingFrame")
playerList.Size = UDim2.new(1, -16, 0, 100)
playerList.Position = UDim2.fromOffset(8, 62)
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

local function refreshPlayers()
    for _, child in ipairs(playerList:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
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

    playerList.CanvasSize = UDim2.fromOffset(
        0, listLayout.AbsoluteContentSize.Y + 5
    )
end

refreshPlayers()
Players.PlayerAdded:Connect(refreshPlayers)
Players.PlayerRemoving:Connect(refreshPlayers)

-- DECAL INPUT
local decalBox = Instance.new("TextBox")
decalBox.Size = UDim2.new(1, -16, 0, 27)
decalBox.Position = UDim2.fromOffset(8, 170)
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

-- FOLLOW
local function stopFollow()
    following = false

    if followConnection then
        followConnection:Disconnect()
        followConnection = nil
    end
end

local function startFollow()
    stopFollow()

    if not selectedTarget then
        status.Text = "Status: Select a player"
        return
    end

    following = true

    followConnection = RunService.Heartbeat:Connect(function()
        if not following then return end

        local targetCharacter = selectedTarget
            and selectedTarget.Character

        local targetRoot = targetCharacter
            and targetCharacter:FindFirstChild("HumanoidRootPart")

        local myCharacter = player.Character
        local myRoot = myCharacter
            and myCharacter:FindFirstChild("HumanoidRootPart")

        local humanoid = myCharacter
            and myCharacter:FindFirstChildOfClass("Humanoid")

        if targetRoot and myRoot and humanoid
            and humanoid.Health > 0 then

            myRoot.CFrame = targetRoot.CFrame
                * CFrame.new(0, 3, 0)
        end
    end)

    status.Text = "Status: Following target"
end

-- CAMERA STRAIGHT DOWN: 6 STUDS
local cameraButton

local function stopCamera()
    cameraDown = false

    if cameraConnection then
        cameraConnection:Disconnect()
        cameraConnection = nil
    end

    local camera = workspace.CurrentCamera

    if camera then
        camera.CameraType = Enum.CameraType.Custom
    end
end

cameraButton = makeButton("Camera Down: OFF", 204, function()
    if cameraDown then
        stopCamera()
        cameraButton.Text = "Camera Down: OFF"
        return
    end

    cameraDown = true
    cameraButton.Text = "Camera Down: ON"

    cameraConnection = RunService.RenderStepped:Connect(function()
        local camera = workspace.CurrentCamera
        local character = player.Character
        local root = character
            and character:FindFirstChild("HumanoidRootPart")

        if camera and root then
            camera.CameraType = Enum.CameraType.Scriptable

            local cameraPosition =
                root.Position + Vector3.new(0, 6, 0)

            camera.CFrame = CFrame.lookAt(
                cameraPosition,
                root.Position,
                Vector3.new(0, 0, -1)
            )
        end
    end)
end)

-- SPRAY TOOL
local function getSprayTool()
    local character = player.Character
    local backpack = player:FindFirstChildOfClass("Backpack")

    local tool = character
        and character:FindFirstChild("SprayPaint")

    if not tool and backpack then
        tool = backpack:FindFirstChild("SprayPaint")
    end

    if not tool then
        pcall(function()
            ReplicatedStorage.Remotes.Extras.ReplicateToy:InvokeServer(
                "SprayPaint"
            )
        end)

        task.wait(0.5)

        backpack = player:FindFirstChildOfClass("Backpack")
        tool = backpack and backpack:FindFirstChild("SprayPaint")
    end

    return tool
end

local function equipSpray()
    local character = player.Character
    local humanoid = character
        and character:FindFirstChildOfClass("Humanoid")

    local tool = getSprayTool()

    if humanoid and tool then
        pcall(function()
            humanoid:EquipTool(tool)
        end)

        return true
    end

    return false
end

local function selectDecal()
    local pg = player:FindFirstChildOfClass("PlayerGui")
    local sprayGui = pg and pg:FindFirstChild("SprayGui")

    if not sprayGui then return false end

    local main = sprayGui:FindFirstChild("Main")
    local container = main and main:FindFirstChild("Container")
    local add = container and container:FindFirstChild("Add")

    local textBox = add and add:FindFirstChild("Frame")
    textBox = textBox and textBox:FindFirstChild("Container")
    textBox = textBox and textBox:FindFirstChild("TextBox")

    local addButton = add and add:FindFirstChild("TextButton")

    if not textBox or not addButton then
        return false
    end

    textBox.Text = decalId

    pcall(function()
        firesignal(addButton.Activated)
    end)

    task.wait(0.3)

    local scrolling = container:FindFirstChild("Container")
    scrolling = scrolling
        and scrolling:FindFirstChild("ScrollingFrame")

    if not scrolling then return false end

    for _, item in ipairs(scrolling:GetDescendants()) do
        if item:IsA("ImageButton")
            and item.Image:find(decalId, 1, true) then

            pcall(function()
                firesignal(item.Activated)
            end)

            return true
        end
    end

    return false
end

local function tapGround()
    local character = player.Character
    local root = character
        and character:FindFirstChild("HumanoidRootPart")

    if not root then return false end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {character}

    local hit = workspace:Raycast(
        root.Position,
        Vector3.new(0, -30, 0),
        params
    )

    if not hit then return false end

    local camera = workspace.CurrentCamera
    local screen = camera:WorldToScreenPoint(hit.Position)

    VIM:SendMouseButtonEvent(
        screen.X, screen.Y, 0, true, game, 0
    )

    task.wait(0.1)

    VIM:SendMouseButtonEvent(
        screen.X, screen.Y, 0, false, game, 0
    )

    return true
end

-- SPRAY CHECK
local function sprayOnce()
    if not equipSpray() then
        status.Text = "Status: Spray tool unavailable"
        return false
    end

    task.wait(0.3)

    if not selectDecal() then
        status.Text = "Status: Decal selection failed"
        return false
    end

    task.wait(0.2)

    local sprayGui = player.PlayerGui:FindFirstChild("SprayGui")

    if not sprayGui then
        status.Text = "Status: Spray GUI unavailable"
        return false
    end

    if not tapGround() then
        status.Text = "Status: No ground detected"
        return false
    end

    status.Text = "Status: Spray action sent"

    task.wait(0.8)

    local character = player.Character
    local tool = character
        and character:FindFirstChild("SprayPaint")

    if tool then
        status.Text = "Status: Spray attempted"
        return true
    end

    status.Text = "Status: Spray tool disappeared"
    return false
end

local function stopSpray()
    sprayRunning = false

    if sprayThread then
        task.cancel(sprayThread)
        sprayThread = nil
    end
end

local function startSpray()
    stopSpray()

    decalId = decalBox.Text

    if decalId == "" then
        status.Text = "Status: Enter a decal ID"
        return
    end

    sprayRunning = true

    sprayThread = task.spawn(function()
        while sprayRunning do
            local success = sprayOnce()

            if success and sprayRunning then
                status.Text = "Status: Resetting..."

                local character = player.Character
                local humanoid = character
                    and character:FindFirstChildOfClass("Humanoid")

                if humanoid and humanoid.Health > 0 then
                    humanoid.Health = 0
                end

                task.wait(1.5)
            else
                task.wait(1)
            end
        end

        sprayThread = nil
    end)

    status.Text = "Status: Spray check running"
end

-- BUTTONS
makeButton("Start Spray", 238, startSpray)
makeButton("Start Follow", 270, startFollow)

makeButton("Stop Everything", 302, function()
    stopSpray()
    stopFollow()
    stopCamera()

    cameraButton.Text = "Camera Down: OFF"
    status.Text = "Status: Stopped"
end)

makeButton("Close GUI", 334, function()
    stopSpray()
    stopFollow()
    stopCamera()
    gui:Destroy()
end)

-- PLAYER LEAVING
Players.PlayerRemoving:Connect(function(p)
    if p == selectedTarget then
        selectedTarget = nil
        stopFollow()
        targetButton.Text = "Select Player  ▼"
    end

    task.defer(refreshPlayers)
end)

-- RESPAWN
player.CharacterAdded:Connect(function()
    task.wait(1)

    if following then
        startFollow()
    end
end)
