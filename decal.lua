local player = game:GetService("Players").LocalPlayer
local output = {}

for _, gui in ipairs(player.PlayerGui:GetChildren()) do
    table.insert(output, "\n[" .. gui.Name .. "]")

    for _, obj in ipairs(gui:GetDescendants()) do
        if obj:IsA("GuiButton") or obj:IsA("TextLabel") then
            table.insert(output,
                obj:GetFullName() .. " | " .. obj.ClassName ..
                " | " .. (obj:IsA("TextButton") and obj.Text or "")
            )
        end
    end
end

local result = table.concat(output, "\n")

if setclipboard then
    setclipboard(result)
    print("Inventory GUI copied!")
else
    print(result)
end
