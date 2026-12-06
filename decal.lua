local RS = game:GetService("ReplicatedStorage")
local remotes = {}

for _, v in ipairs(RS:GetDescendants()) do
    if v:IsA("RemoteEvent") or v:IsA("RemoteFunction") then
        remotes[#remotes + 1] = v:GetFullName() .. " [" .. v.ClassName .. "]"
    end
end

local output = table.concat(remotes, "\n")

print("Found remotes:", #remotes)

if #remotes == 0 then
    warn("No remotes found in ReplicatedStorage!")
else
    print(output)

    if typeof(setclipboard) == "function" then
        setclipboard(output)
        print("Copied to clipboard!")
    else
        warn("setclipboard is not supported by your executor.")
    end
end
