local remote = game:GetService("ReplicatedStorage")
    .Remotes.Inventory.Equip

local old
old = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
    local method = getnamecallmethod()

    if self == remote and method == "FireServer" then
        print("EQUIP ARGUMENTS:", ...)
    end

    return old(self, ...)
end))

print("Monitoring Equip remote. Now press Equip on Spray Paint.")
