local RS = game:GetService("ReplicatedStorage")
local remotes = {}

for _, v in ipairs(RS:GetDescendants()) do
    if v:IsA("RemoteEvent") or v:IsA("RemoteFunction") then
        table.insert(remotes, v:GetFullName() .. " [" .. v.ClassName .. "]")
    end
end

local output = table.concat(remotes, "\n")

if setclipboard then
    setclipboard(output)
    print("Copied " .. #remotes .. " remotes to clipboard!")
else
    warn("Clipboard function not supported by executor.")
end
