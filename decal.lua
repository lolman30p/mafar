print("MM2 diagnostic starting...")

local success, err = pcall(function()
    local Players = game:GetService("Players")
    local player = Players.LocalPlayer

    assert(player, "LocalPlayer unavailable")

    local output = {}

    local function scan(container, label)
        if not container then
            table.insert(output, label .. ": missing")
            return
        end

        table.insert(output, label .. ":")

        for _, item in ipairs(container:GetChildren()) do
            table.insert(output,
                item.Name .. " | " .. item.ClassName
            )
        end
    end

    scan(player.Character, "CHARACTER")
    scan(player:FindFirstChild("Backpack"), "BACKPACK")

    local result = table.concat(output, "\n")

    print(result)

    if typeof(setclipboard) == "function" then
        setclipboard(result)
        print("COPIED TO CLIPBOARD")
    end
end)

if not success then
    warn("DIAGNOSTIC ERROR: " .. tostring(err))
end
