
-- MM2 COMPACT SPRAY + FOLLOW GUI
-- Delta / Roblox Lua

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local DEFAULT_DECAL = "109974231287825"
local sprayRunning = false
local following = false
local cameraDown = false
local selectedPlayer = nil

local oldCameraType = camera.CameraType
local oldCameraSubject = camera.CameraSubject
local oldFOV = camera.FieldOfView

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "MM2SprayGUI"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 230, 0, 390)
frame.Position = UDim2.new(0.05, 0, 0.25, 0)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 32)
title.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
title.Text = "MM2 SPRAY CONTROL"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.Parent = frame

local function makeButton(text, y)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -20, 0, 30)
    button.Position = UDim2.new(0, 10, 0, y)
    button.BackgroundColor3 = Color3.fromRGB(55, 55, 68)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = Enum.Font.Gotham
    button.TextSize = 12
    button.Text = text
    button.Parent = frame

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = button

    return button
end

local function makeLabel(text, y)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -20, 0, 20)
    label.Position = UDim2.new(0, 10, 0, y)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(220, 220, 220)
    label.Font = Enum.Font.Gotham
    label.TextSize = 11
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame
    return label
end

local playerButton = makeButton("Select Player: None", 42)

local playerList = Instance.new("ScrollingFrame")
playerList.Size = UDim2.new(1, -20, 0, 100)
playerList.Position = UDim2.new(0, 10, 0, 76)
playerList.BackgroundColor3 = Color3.fromRGB(35, 35, 43)
playerList.BorderSizePixel = 0
playerList.ScrollBarThickness = 4
playerList.Visible = false
playerList.CanvasSize = UDim2.new(0, 0, 0, 0)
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

    for _, target in ipairs(Players:GetPlayers()) do
        if target ~= player then
            local item = Instance.new("TextButton")
            item.Size = UDim2.new(1, -5, 0, 25)
            item.BackgroundColor3 = Color3.fromRGB(60, 60, 72)
            item.TextColor3 = Color3.new(1, 1, 1)
            item.Font = Enum.Font.Gotham
            item.TextSize = 11
            item.Text = target.Name
            item.Parent = playerList

            item.MouseButton1Click:Connect(function()
                selectedPlayer = target
                playerButton.Text = "Selected: " .. target.Name
                playerList.Visible = false
            end)
        end
    end

    task.wait()
    playerList.CanvasSize = UDim2.new(
        0, 0, 0, listLayout.AbsoluteContentSize.Y + 5
    )
end

playerButton.MouseButton1Click:Connect(function()
    refreshPlayers()
    playerList.Visible = not playerList.Visible
end)

Players.PlayerAdded:Connect(refreshPlayers)

Players.PlayerRemoving:Connect(function(leaving)
    if selectedPlayer == leaving then
        selectedPlayer = nil
        playerButton.Text = "Select Player: None"
    end
    refreshPlayers()
end)

local followButton = makeButton("Follow: OFF", 185)
local cameraButton = makeButton("Camera Down: OFF", 220)

makeLabel("Decal ID", 257)

local decalBox = Instance.new("TextBox")
decalBox.Size = UDim2.new(1, -20, 0, 28)
decalBox.Position = UDim2.new(0, 10, 0, 278)
decalBox.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
decalBox.TextColor3 = Color3.new(1, 1, 1)
decalBox.Font = Enum.Font.Gotham
decalBox.TextSize = 12
decalBox.Text = DEFAULT_DECAL
decalBox.ClearTextOnFocus = false
decalBox.Parent = frame

local sprayButton = makeButton("Auto Spray: OFF", 314)
local status = makeLabel("Status: Ready", 350)

local function getCharacter()
    return player.Character
end

local function getRoot(character)
    return character and character:FindFirstChild("HumanoidRootPart")
end

local function getSprayTool()
    local character = getCharacter()
    local backpack = player:FindFirstChildOfClass("Backpack")

    return (character and character:FindFirstChild("SprayPaint"))
        or (backpack and backpack:FindFirstChild("SprayPaint"))
end

local function equipSpray()
    local character = getCharacter()
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")

    if not humanoid then
        return false
    end

    local tool = getSprayTool()

    if not tool then
        pcall(function()
            ReplicatedStorage.Remotes.Extras.ReplicateToy:InvokeServer(
                "SprayPaint"
            )
        end)
        task.wait(0.5)
        tool = getSprayTool()
    end

    if not tool then
        return false
    end

    if tool.Parent ~= character then
        pcall(function()
            humanoid:EquipTool(tool)
        end)
    end

    task.wait(0.25)
    return tool.Parent == character
end

local function selectDecal()
    local pg = player:FindFirstChild("PlayerGui")
    local sprayGui = pg and pg:FindFirstChild("SprayGui")
    local main = sprayGui and sprayGui:FindFirstChild("Main")
    local add = main and main:FindFirstChild("Container")
    local addFrame = add and add:FindFirstChild("Add")

    local textBox = addFrame
        and addFrame:FindFirstChild("Frame")
        and addFrame.Frame:FindFirstChild("Container")
        and addFrame.Frame.Container:FindFirstChild("TextBox")

    local addButton = addFrame and addFrame:FindFirstChild("TextButton")

    if not textBox or not addButton then
        return false
    end

    textBox.Text = decalBox.Text
    firesignal(addButton.Activated)
    task.wait(0.5)

    local scrolling = add:FindFirstChild("Container")
        and add.Container:FindFirstChild("ScrollingFrame")

    if not scrolling then
        return false
    end

    for _, item in ipairs(scrolling:GetDescendants()) do
        if item:IsA("ImageButton")
            and string.find(item.Image, decalBox.Text, 1, true) then

            firesignal(item.Activated)
            task.wait(0.3)
            return true
        end
    end

    return false
end

local function tapGround()
    local character = getCharacter()
    local root = getRoot(character)

    if not root then
        return false
    end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {character}

    local hit = workspace:Raycast(
        root.Position,
        Vector3.new(0, -30, 0),
        params
    )

    if not hit then
        return false
    end

    local screenPosition = camera:WorldToScreenPoint(hit.Position)

    VirtualInputManager:SendMouseButtonEvent(
        screenPosition.X,
        screenPosition.Y,
        0,
        true,
        game,
        0
    )

    task.wait(0.1)

    VirtualInputManager:SendMouseButtonEvent(
        screenPosition.X,
        screenPosition.Y,
        0,
        false,
        game,
        0
    )

    return true
end

local function sprayOnce()
    status.Text = "Status: Equipping spray..."

    if not equipSpray() then
        status.Text = "Status: Spray tool unavailable"
        return false
    end

    status.Text = "Status: Selecting decal..."

    if not selectDecal() then
        status.Text = "Status: Could not select decal"
        return false
    end

    status.Text = "Status: Spraying..."

    if not tapGround() then
        status.Text = "Status: No ground detected"
        return false
    end

    task.wait(0.8)

    local tool = getSprayTool()
    local character = getCharacter()

    -- This only checks whether the tool remains equipped.
    -- It does not confirm server acceptance of the spray.
    if tool and character and tool.Parent == character then
        status.Text = "Status: Spray attempt complete"
        return true
    end

    status.Text = "Status: Spray check failed"
    return false
end

followButton.MouseButton1Click:Connect(function()
    following = not following
    followButton.Text = following and "Follow: ON" or "Follow: OFF"
end)

cameraButton.MouseButton1Click:Connect(function()
    cameraDown = not cameraDown
    cameraButton.Text = cameraDown
        and "Camera Down: ON"
        or "Camera Down: OFF"

    if cameraDown then
        camera.CameraType = Enum.CameraType.Scriptable
        camera.FieldOfView = 55
    else
        camera.CameraType = oldCameraType
        camera.CameraSubject = oldCameraSubject
        camera.FieldOfView = oldFOV
    end
end)

RunService.Heartbeat:Connect(function()
    if following and selectedPlayer then
        local myRoot = getRoot(getCharacter())
        local targetRoot = getRoot(selectedPlayer.Character)

        if myRoot and targetRoot then
            myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 3, 0)
        end
    end

    if cameraDown then
        local root = getRoot(getCharacter())

        if root then
            local cameraPosition = root.Position + Vector3.new(0, 7, 0)

            camera.CFrame = CFrame.lookAt(
                cameraPosition,
                root.Position,
                Vector3.new(0, 0, -1)
            )
        end
    end
end)

sprayButton.MouseButton1Click:Connect(function()
    sprayRunning = not sprayRunning

    sprayButton.Text = sprayRunning
        and "Auto Spray: ON"
        or "Auto Spray: OFF"

    if sprayRunning then
        task.spawn(function()
            while sprayRunning do
                local success = sprayOnce()

                if success then
                    status.Text = "Status: Resetting..."
                    task.wait(0.3)

                    local character = getCharacter()
                    local humanoid = character
                        and character:FindFirstChildOfClass("Humanoid")

                    if humanoid then
                        humanoid.Health = 0
                    end

                    task.wait(2)
                else
                    task.wait(1)
                end
            end

            status.Text = "Status: Stopped"
        end)
    else
        status.Text = "Status: Stopping..."
    end
end)

-- DRAG GUI
local dragging = false
local dragStart
local startPosition

title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = true
        dragStart = input.Position
        startPosition = frame.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then

        local delta = input.Position - dragStart

        frame.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = false
    end
end)

refreshPlayers()
