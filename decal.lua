local p = game:GetService("Players").LocalPlayer
local g = p.PlayerGui:FindFirstChild("SprayGui")

if not g then
    warn("SprayGui missing")
    return
end

print("SprayGui children:")

for _, v in ipairs(g:GetChildren()) do
    print(v.Name, v.ClassName)
end
