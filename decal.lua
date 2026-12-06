
-- MM2 SPRAY + FOLLOW GUI
-- Target positioning, noclip, camera and spray retries

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualInputManager = game:GetService("VirtualInputManager")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local DECAL_ID = "109974231287825"
local CAMERA_HEIGHT = 9
local FOLLOW_HEIGHT = 4
local MAX_RETRIES = 3

local SelectedTarget = nil
local Following = false
local CameraDown = false
local NoclipEnabled = true
local SprayRunning = false

local OldCameraType = Camera.CameraType
local OldCameraSubject = Camera.CameraSubject
local OldFOV = Camera.FieldOfView

local Connections = {}

local function Root(character)
    return character and character:FindFirstChild("HumanoidRootPart")
end

local function Hum(character)
    return character and character:FindFirstChildOfClass("Humanoid")
end

local function SetStatus(message)
    if Status then
        Status.Text = "Status: " .. message
    end
end

local function GetTargetRoot()
    if not SelectedTarget then return nil end
    return Root(SelectedTarget.Character)
end

-- GUI
local GUI = Instance.new("ScreenGui")
GUI.Name = "MM2SprayGUI"
GUI.ResetOnSpawn = false
GUI.Parent = LocalPlayer:WaitForChild("PlayerGui")

local Frame = Instance.new("Frame")
Frame.Size = UDim2.fromOffset(235, 420)
Frame.Position = UDim2.new(0.05, 0, 0.2, 0)
Frame.BackgroundColor3 = Color3.fromRGB(25, 25, 31)
Frame.BorderSizePixel = 0
Frame.Active = true
Frame.Parent = GUI

Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 9)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 34)
Title.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
Title.Text = "MM2 SPRAY CONTROL"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.Parent = Frame

local function Button(text, y)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -20, 0, 30)
    b.Position = UDim2.fromOffset(10, y)
    b.BackgroundColor3 = Color3.fromRGB(55, 55, 68)
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.Gotham
    b.TextSize = 12
    b.Text = text
    b.Parent = Frame
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    return b
end

local function Label(text, y)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -20, 0, 20)
    l.Position = UDim2.fromOffset(10, y)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = Color3.fromRGB(220, 220, 220)
    l.Font = Enum.Font.Gotham
    l.TextSize = 11
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = Frame
    return l
end

local PlayerButton = Button("Select Player: None", 43)

local PlayerList = Instance.new("ScrollingFrame")
PlayerList.Size = UDim2.new(1, -20, 0, 95)
PlayerList.Position = UDim2.fromOffset(10, 77)
PlayerList.BackgroundColor3 = Color3.fromRGB(35, 35, 43)
PlayerList.BorderSizePixel = 0
PlayerList.ScrollBarThickness = 4
PlayerList.Visible = false
PlayerList.Parent = Frame

local ListLayout = Instance.new("UIListLayout")
ListLayout.Padding = UDim.new(0, 3)
ListLayout.Parent = PlayerList

local function RefreshPlayers()
    for _, child in ipairs(PlayerList:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end

    for _, target in ipairs(Players:GetPlayers()) do
        if target ~= LocalPlayer then
            local item = Instance.new("TextButton")
            item.Size = UDim2.new(1, -5, 0, 25)
            item.BackgroundColor3 = Color3.fromRGB(60, 60, 72)
            item.TextColor3 = Color3.new(1, 1, 1)
            item.Font = Enum.Font.Gotham
            item.TextSize = 11
            item.Text = target.DisplayName .. " (@" .. target.Name .. ")"
            item.Parent = PlayerList

            item.MouseButton1Click:Connect(function()
                SelectedTarget = target
                PlayerButton.Text = "Target: " .. target.Name
                PlayerList.Visible = false
            end)
        end
    end

    task.wait()
    PlayerList.CanvasSize = UDim2.new(
        0, 0, 0, ListLayout.AbsoluteContentSize.Y + 5
    )
end

PlayerButton.MouseButton1Click:Connect(function()
    RefreshPlayers()
    PlayerList.Visible = not PlayerList.Visible
end)

Players.PlayerAdded:Connect(RefreshPlayers)

Players.PlayerRemoving:Connect(function(target)
    if target == SelectedTarget then
        SelectedTarget = nil
        PlayerButton.Text = "Select Player: None"
    end
    RefreshPlayers()
end)

local FollowButton = Button("Follow: OFF", 183)
local CameraButton = Button("Camera Down: OFF", 218)
local NoclipButton = Button("Noclip: ON", 253)

Label("Decal ID", 290)

local DecalBox = Instance.new("TextBox")
DecalBox.Size = UDim2.new(1, -20, 0, 28)
DecalBox.Position = UDim2.fromOffset(10, 312)
DecalBox.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
DecalBox.TextColor3 = Color3.new(1, 1, 1)
DecalBox.Font = Enum.Font.Gotham
DecalBox.TextSize = 12
DecalBox.Text = DECAL_ID
DecalBox.ClearTextOnFocus = false
DecalBox.Parent = Frame

local SprayButton = Button("Auto Spray: OFF", 348)
local Status = Label("Status: Ready", 385)

-- Noclip
local function ApplyNoclip(character)
    if not NoclipEnabled or not character then return end

    for _, part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = false
        end
    end
end

LocalPlayer.CharacterAdded:Connect(function(character)
    task.wait(0.5)
    ApplyNoclip(character)
end)

Connections.Noclip = RunService.Stepped:Connect(function()
    if NoclipEnabled then
        ApplyNoclip(LocalPlayer.Character)
    end
end)

NoclipButton.MouseButton1Click:Connect(function()
    NoclipEnabled = not NoclipEnabled
    NoclipButton.Text = NoclipEnabled and "Noclip: ON" or "Noclip: OFF"

    if NoclipEnabled then
        ApplyNoclip(LocalPlayer.Character)
    end
end)

-- Target follow
FollowButton.MouseButton1Click:Connect(function()
    Following = not Following
    FollowButton.Text = Following and "Follow: ON" or "Follow: OFF"
end)

-- Camera
CameraButton.MouseButton1Click:Connect(function()
    CameraDown = not CameraDown
    CameraButton.Text = CameraDown
        and "Camera Down: ON"
        or "Camera Down: OFF"

    if CameraDown then
        Camera.CameraType = Enum.CameraType.Scriptable
        Camera.FieldOfView = 55
    else
        Camera.CameraType = OldCameraType
        Camera.CameraSubject = OldCameraSubject
        Camera.FieldOfView = OldFOV
    end
end)

-- Target ground detection
local function FindTargetGround()
    local targetCharacter = SelectedTarget and SelectedTarget.Character
    local targetRoot = Root(targetCharacter)

    if not targetRoot then return nil end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {
        LocalPlayer.Character,
        targetCharacter
    }

    local origin = targetRoot.Position + Vector3.new(0, 3, 0)
    local direction = Vector3.new(0, -60, 0)

    return workspace:Raycast(origin, direction, params)
end

-- Tool retrieval and equip
local function GetSprayTool()
    local character = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")

    return (character and character:FindFirstChild("SprayPaint"))
        or (backpack and backpack:FindFirstChild("SprayPaint"))
end

local function EquipSpray()
    local character = LocalPlayer.Character
    local humanoid = Hum(character)

    if not humanoid then return false end

    local tool = GetSprayTool()

    if not tool then
        pcall(function()
            ReplicatedStorage.Remotes.Extras.ReplicateToy:InvokeServer(
                "SprayPaint"
            )
        end)

        for i = 1, 20 do
            task.wait(0.25)
            tool = GetSprayTool()
            if tool then break end
        end
    end

    if not tool then return false end

    if tool.Parent ~= character then
        pcall(function()
            humanoid:EquipTool(tool)
        end)
    end

    task.wait(0.5)
    return tool.Parent == character
end

-- Decal selection
local function SelectDecal()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    local sprayGui = pg and pg:FindFirstChild("SprayGui")

    if not sprayGui then return false end

    local main = sprayGui:FindFirstChild("Main")
    local container = main and main:FindFirstChild("Container")
    local addFrame = container and container:FindFirstChild("Add")

    local textBox = addFrame
        and addFrame:FindFirstChild("Frame")
        and addFrame.Frame:FindFirstChild("Container")
        and addFrame.Frame.Container:FindFirstChild("TextBox")

    local addButton = addFrame and addFrame:FindFirstChild("TextButton")

    if not textBox or not addButton then return false end

    textBox.Text = DecalBox.Text
    task.wait(0.3)

    firesignal(addButton.Activated)
    task.wait(1)

    local scrolling = container:FindFirstChild("Container")
        and container.Container:FindFirstChild("ScrollingFrame")

    if not scrolling then return false end

    for _, item in ipairs(scrolling:GetDescendants()) do
        if item:IsA("ImageButton")
            and string.find(item.Image, DecalBox.Text, 1, true) then

            firesignal(item.Activated)
            task.wait(0.7)
            return true
        end
    end

    return false
end

-- Spray attempt
local function TapTargetGround()
    local hit = FindTargetGround()
    if not hit then return false end

    local screenPosition, onScreen =
        Camera:WorldToScreenPoint(hit.Position)

    if not onScreen then return false end

    VirtualInputManager:SendMouseButtonEvent(
        screenPosition.X,
        screenPosition.Y,
        0,
        true,
        game,
        0
    )

    task.wait(0.2)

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

local function SprayOnce()
    for attempt = 1, MAX_RETRIES do
        if not SprayRunning then return false end

        SetStatus("Equipping spray (" .. attempt .. ")")

        if EquipSpray() then
            SetStatus("Selecting decal...")

            if SelectDecal() then
                SetStatus("Finding ground below target...")

                if TapTargetGround() then
                    task.wait(1.5)

                    local tool = GetSprayTool()
                    local character = LocalPlayer.Character

                    if tool and character and tool.Parent == character then
                        SetStatus("Spray attempt complete")
                        return true
                    end
                end
            end
        end

        SetStatus("Retrying (" .. attempt .. ")")
        task.wait(1)
    end

    SetStatus("Spray attempt failed")
    return false
end

-- Main follow and camera loop
Connections.Main = RunService.Heartbeat:Connect(function()
    local myRoot = Root(LocalPlayer.Character)
    local targetRoot = GetTargetRoot()

    if Following and myRoot and targetRoot then
        myRoot.CFrame = CFrame.new(
            targetRoot.Position + Vector3.new(0, FOLLOW_HEIGHT, 0)
        )
        myRoot.AssemblyLinearVelocity = Vector3.zero
        myRoot.AssemblyAngularVelocity = Vector3.zero
    end

    if CameraDown and myRoot then
        local cameraPosition =
            myRoot.Position + Vector3.new(0, CAMERA_HEIGHT, 0)

        Camera.CFrame = CFrame.lookAt(
            cameraPosition,
            myRoot.Position,
            Vector3.new(0, 0, -1)
        )
    end
end)

-- Auto spray
SprayButton.MouseButton1Click:Connect(function()
    SprayRunning = not SprayRunning

    SprayButton.Text = SprayRunning
        and "Auto Spray: ON"
        or "Auto Spray: OFF"

    if SprayRunning then
        task.spawn(function()
            while SprayRunning do
                local success = SprayOnce()

                if success and SprayRunning then
                    SetStatus("Waiting before reset...")
                    task.wait(2)

                    if not SprayRunning then break end

                    local humanoid = Hum(LocalPlayer.Character)
                    if humanoid then
                        humanoid.Health = 0
                    end

                    task.wait(3)
                else
                    task.wait(1)
                end
            end

            SetStatus("Stopped")
        end)
    else
        SetStatus("Stopping...")
    end
end)

-- Drag GUI
local dragging = false
local dragStart
local startPosition

Title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = true
        dragStart = input.Position
        startPosition = Frame.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then

        local delta = input.Position - dragStart

        Frame.Position = UDim2.new(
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

RefreshPlayers()
