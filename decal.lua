local p = game:GetService("Players").LocalPlayer
local output = {}

for _, gui in ipairs(p.PlayerGui:GetChildren()) do
    table.insert(output, gui.Name)
end

local result = table.concat(output, "\n")
setclipboard(result)

print("Copied only top-level GUI names.")
