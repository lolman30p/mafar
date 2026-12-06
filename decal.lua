local p = game:GetService("Players").LocalPlayer
local output = {}

for _, gui in ipairs(p.PlayerGui:GetChildren()) do
    local name = gui.Name:lower()

    if name:find("emote")
    or name:find("inventory")
    or name:find("shop") then

        table.insert(output, "\nGUI: " .. gui.Name)

        for _, obj in ipairs(gui:GetDescendants()) do
            if obj:IsA("GuiButton") then
                table.insert(output,
                    obj:GetFullName()
                )
            end
        end
    end
end

local result = table.concat(output, "\n")

if setclipboard then
    setclipboard(result)
    print("Copied filtered GUI results!")
else
    print(result)
end
