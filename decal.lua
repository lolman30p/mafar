local p = game:GetService("Players").LocalPlayer
local c = p.Character
local b = p:FindFirstChild("Backpack")

local output = {}

local function scan(container, location)
    if not container then return end

    for _, v in ipairs(container:GetChildren()) do
        if v.Name:lower():find("spray") then
            table.insert(output,
                location .. " | " ..
                v.Name .. " | " ..
                v.ClassName
            )
        end
    end
end

scan(c, "Character")
scan(b, "Backpack")

local result = table.concat(output, "\n")

if setclipboard then
    setclipboard(result)
end

print(result)
print("Copied to clipboard!")
