local Players = game:GetService("Players")
local player = Players.LocalPlayer

local function AutoEquipSpray()
    local character = player.Character or player.CharacterAdded:Wait()
    local backpack = player:WaitForChild("Backpack")

    local spray = character:FindFirstChild("SprayPaint")
        or backpack:FindFirstChild("SprayPaint")

    if spray and spray.Parent == backpack then
        character:WaitForChild("Humanoid"):EquipTool(spray)
    end
end

AutoEquipSpray()

player.CharacterAdded:Connect(function()
    task.wait(1)
    AutoEquipSpray()
end)
