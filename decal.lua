local Players = game:GetService("Players")
local player = Players.LocalPlayer
local CoreGui = game:GetService("CoreGui")

local gui = Instance.new("ScreenGui")
gui.Name = "SprayHelper"
gui.ResetOnSpawn = false
gui.Parent = CoreGui

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(260, 180)
frame.Position = UDim2.new(0.5, -130, 0.5, -90)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
frame.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 35)
title.Text = "MM2 Spray Helper"
title.TextColor3 = Color3.new(1, 1, 1)
title.BackgroundTransparency = 1
title.Parent = frame

local input = Instance.new("TextBox")
input.Size = UDim2.new(1, -20, 0, 35)
input.Position = UDim2.fromOffset(10, 45)
input.PlaceholderText = "Decal ID"
input.Text = "80373024"
input.Parent = frame

local start = Instance.new("TextButton")
start.Size = UDim2.new(0.45, 0, 0, 35)
start.Position = UDim2.fromOffset(10, 95)
start.Text = "Start"
start.Parent = frame

local stop = Instance.new("TextButton")
stop.Size = UDim2.new(0.45, 0, 0, 35)
stop.Position = UDim2.new(0.55, -5, 0, 95)
stop.Text = "Stop"
stop.Parent = frame

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 25)
status.Position = UDim2.fromOffset(10, 140)
status.Text = "Status: Stopped"
status.TextColor3 = Color3.new(1, 1, 1)
status.BackgroundTransparency = 1
status.Parent = frame

start.MouseButton1Click:Connect(function()
    status.Text = "Status: Ready to spray"
    print("Selected decal ID:", input.Text)
end)

stop.MouseButton1Click:Connect(function()
    status.Text = "Status: Stopped"
end)
