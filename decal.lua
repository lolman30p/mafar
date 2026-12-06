local player = game:GetService("Players").LocalPlayer
local gui = player.PlayerGui:FindFirstChild("SprayGui")

local output = {}

if gui then
    table.insert(output, "SprayGui FOUND")

    for _, obj in ipairs(gui:GetDescendants()) do
        if obj:IsA("GuiButton") or obj:IsA("TextBox") then
            table.insert(output,
                obj:GetFullName() .. " | " .. obj.ClassName
            )
        end
    end
else
    table.insert(output, "SprayGui not found")
end

local result = table.concat(output, "\n")
setclipboard(result)
print("SprayGui inspection copied!")
