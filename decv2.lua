set={
    run=true,
	aup=false,
	aus=false,
	aur=false,
	id=80373024,
	usr='placeholder',
    dbgm=true,
};
lp=game.Players.LocalPlayer
fp=nil
conn=nil
local wasAup=false
local underY=-12 -- negative = underneath the target (lower = further down)

dp=function(x)
if set.dbgm==true then print('cool menu debug output:: '..x)end
local l=Instance.new('Hint',game.Workspace)
l.Text='dbg:'..x
game.Debris:AddItem(l,3)
end
dp'basic init variables set; continuing'

-- weld: makes physics treat your root as attached to the target root
local function attachPart(part, targetPart)
    pcall(function()
        if type(sethiddenproperty) ~= "function" then return end
        if type(InstanceHandle) == "table" and type(InstanceHandle.new) == "function" then
            sethiddenproperty(part, "PhysicsRepRootRef", InstanceHandle.new(targetPart or part))
        end
    end)
end

local function detachPart()
    local c = lp.Character
    local hum = c and c:FindFirstChildOfClass('Humanoid')
    local r = c and c:FindFirstChild('HumanoidRootPart')
    if hum then pcall(function() hum.PlatformStand = false end) end
    if r then
        attachPart(r, r) -- reset weld to self
        pcall(function()
            r.AssemblyLinearVelocity = Vector3.zero
            r.AssemblyAngularVelocity = Vector3.zero
            r.Velocity = Vector3.zero
            r.RotVelocity = Vector3.zero
        end)
    end
end

local noclipConn=nil
local function setNoclip(on)
    if noclipConn then noclipConn:Disconnect(); noclipConn=nil end
    if not on then return end
    noclipConn = game:service'RunService'.Stepped:Connect(function()
        local c = lp.Character
        if not c then return end
        for _,p in ipairs(c:GetDescendants()) do
            if p:IsA('BasePart') then
                p.CanCollide = false
            end
        end
    end)
end

local ui: ScreenGui = Instance.new('ScreenGui',lp.PlayerGui);
ui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets;
ui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling;
ui.ResetOnSpawn = false;
ui.IgnoreGuiInset=true;
ui.Name = 'ui';
local Frame: Frame = Instance.new('Frame', ui);
Frame.Active = true;
Frame.Draggable=true;-- roblox i dont care that its deprecated
Frame.BorderColor3 = Color3.fromRGB(0, 0, 0);
Frame.Size = UDim2.new(0.155959308, 0, 0.302, 0);
Frame.Position = UDim2.new(0.4, 0, 0.1,0);
Frame.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
local pon: TextButton = Instance.new('TextButton', Frame);
pon.FontFace = Font.new('rbxasset://fonts/families/SourceSansPro.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal);
pon.TextColor3 = Color3.fromRGB(0, 0, 0);
pon.BorderColor3 = Color3.fromRGB(0, 0, 0);
pon.Text = 'on';
pon.BorderSizePixel=0
pon.Name = 'pon';
pon.Position = UDim2.new(0.577819169, 0, 0.208, 0);
pon.Size = UDim2.new(0.137278602, 0, 0.1, 0);
pon.TextSize = 14;
pon.BackgroundColor3 = Color3.fromRGB(0, 255, 51);
local box0: TextBox = Instance.new('TextBox', Frame);
box0.CursorPosition = -1;
box0.TextColor3 = Color3.fromRGB(0, 0, 0);
box0.BorderColor3 = Color3.fromRGB(0, 0, 0);
box0.Text = '';
box0.Size = UDim2.new(0.882851779, 0, 0.14, 0);
box0.Name = 'box0';
box0.Position = UDim2.new(0.055917986, 0, 0.628, 0);
box0.FontFace = Font.new('rbxasset://fonts/families/SourceSansPro.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal);
box0.PlaceholderText = 'usr';
box0.TextSize = 14;
box0.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
local p_label: TextLabel = Instance.new('TextLabel', Frame);
p_label.FontFace = Font.new('rbxasset://fonts/families/SourceSansPro.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal);
p_label.TextColor3 = Color3.fromRGB(0, 0, 0);
p_label.BorderColor3 = Color3.fromRGB(0, 0, 0);
p_label.Text = 'attach under';
p_label.Name = 'p_label';
p_label.Position = UDim2.new(0.111836113, 0, 0.208, 0);
p_label.Size = UDim2.new(0.426188141, 0, 0.1, 0);
p_label.TextSize = 14;
p_label.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
local poff: TextButton = Instance.new('TextButton', Frame);
poff.FontFace = Font.new('rbxasset://fonts/families/SourceSansPro.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal);
poff.TextColor3 = Color3.fromRGB(255, 255, 255);
poff.BorderColor3 = Color3.fromRGB(0, 0, 0);
poff.Text = 'off';
poff.Name = 'poff';
poff.BorderSizePixel=1
poff.Position = UDim2.new(0.745573163, 0, 0.208, 0);
poff.Size = UDim2.new(0.137278602, 0, 0.1, 0);
poff.TextSize = 14;
poff.BackgroundColor3 = Color3.fromRGB(255, 0, 0);
local soff: TextButton = Instance.new('TextButton', Frame);
soff.FontFace = Font.new('rbxasset://fonts/families/SourceSansPro.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal);
soff.TextColor3 = Color3.fromRGB(255, 255, 255);
soff.BorderColor3 = Color3.fromRGB(0, 0, 0);
soff.BorderSizePixel=1
soff.Text = 'off';
soff.Name = 'soff';
soff.Position = UDim2.new(0.745573163, 0, 0.352, 0);
soff.Size = UDim2.new(0.137278602, 0, 0.1, 0);
soff.TextSize = 14;
soff.BackgroundColor3 = Color3.fromRGB(255, 0, 0);
local son: TextButton = Instance.new('TextButton', Frame);
son.FontFace = Font.new('rbxasset://fonts/families/SourceSansPro.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal);
son.TextColor3 = Color3.fromRGB(0, 0, 0);
son.BorderColor3 = Color3.fromRGB(0, 0, 0);
son.Text = 'on';
son.BorderSizePixel=0
son.Name = 'son';
son.Position = UDim2.new(0.577819169, 0, 0.352, 0);
son.Size = UDim2.new(0.137278602, 0, 0.1, 0);
son.TextSize = 14;
son.BackgroundColor3 = Color3.fromRGB(0, 255, 51);
local s_label: TextLabel = Instance.new('TextLabel', Frame);
s_label.FontFace = Font.new('rbxasset://fonts/families/SourceSansPro.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal);
s_label.TextColor3 = Color3.fromRGB(0, 0, 0);
s_label.BorderColor3 = Color3.fromRGB(0, 0, 0);
s_label.Text = 'auto spray';
s_label.Name = 's_label';
s_label.Position = UDim2.new(0.111836113, 0, 0.352, 0);
s_label.Size = UDim2.new(0.426188141, 0, 0.1, 0);
s_label.TextSize = 14;
s_label.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
local r_label: TextLabel = Instance.new('TextLabel', Frame);
r_label.FontFace = Font.new('rbxasset://fonts/families/SourceSansPro.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal);
r_label.TextColor3 = Color3.fromRGB(0, 0, 0);
r_label.BorderColor3 = Color3.fromRGB(0, 0, 0);
r_label.Text = 'auto respawn';
r_label.Name = 'r_label';
r_label.Position = UDim2.new(0.111836113, 0, 0.488, 0);
r_label.Size = UDim2.new(0.426188141, 0, 0.1, 0);
r_label.TextSize = 14;
r_label.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
local ron: TextButton = Instance.new('TextButton', Frame);
ron.FontFace = Font.new('rbxasset://fonts/families/SourceSansPro.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal);
ron.TextColor3 = Color3.fromRGB(0, 0, 0);
ron.BorderColor3 = Color3.fromRGB(0, 0, 0);
ron.Text = 'on';
ron.BorderSizePixel=0
ron.Name = 'ron';
ron.Position = UDim2.new(0.577819169, 0, 0.488, 0);
ron.Size = UDim2.new(0.137278602, 0, 0.1, 0);
ron.TextSize = 14;
ron.BackgroundColor3 = Color3.fromRGB(0, 255, 51);
local roff: TextButton = Instance.new('TextButton', Frame);
roff.FontFace = Font.new('rbxasset://fonts/families/SourceSansPro.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal);
roff.TextColor3 = Color3.fromRGB(255, 255, 255);
roff.BorderColor3 = Color3.fromRGB(0, 0, 0);
roff.Text = 'off';
roff.Name = 'roff';
roff.BorderSizePixel=1
roff.Position = UDim2.new(0.745573163, 0, 0.488, 0);
roff.Size = UDim2.new(0.137278602, 0, 0.1, 0);
roff.TextSize = 14;
roff.BackgroundColor3 = Color3.fromRGB(255, 0, 0);
local box1: TextBox = Instance.new('TextBox', Frame);
box1.CursorPosition = -1;
box1.TextColor3 = Color3.fromRGB(0, 0, 0);
box1.BorderColor3 = Color3.fromRGB(0, 0, 0);
box1.Text = tostring(set.id);
box1.Size = UDim2.new(0.882851779, 0, 0.148, 0);
box1.Name = 'box1';
box1.Position = UDim2.new(0.055917986, 0, 0.811, 0);
box1.FontFace = Font.new('rbxasset://fonts/families/SourceSansPro.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal);
box1.PlaceholderText = 'id';
box1.TextSize = 14;
box1.BackgroundColor3 = Color3.fromRGB(255, 255, 255);
local menu_label: TextLabel = Instance.new('TextLabel', Frame);
menu_label.FontFace = Font.new('rbxasset://fonts/families/SourceSansPro.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal);
menu_label.TextColor3 = Color3.fromRGB(0, 0, 0);
menu_label.BorderColor3 = Color3.fromRGB(0, 0, 0);
menu_label.Text = 'menu';
menu_label.Size = UDim2.new(1.004659653, 0, 0.079, 0);
menu_label.Name = 'menu_label';
menu_label.Position = UDim2.new(2.84e-07, 0, -0.005, 0);
menu_label.Selectable = true;
menu_label.Active = true;
menu_label.TextSize = 14;
menu_label.BackgroundColor3 = Color3.fromRGB(226, 226, 226);
local close_ui: TextButton = Instance.new('TextButton', Frame);
close_ui.FontFace = Font.new('rbxasset://fonts/families/SourceSansPro.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal);
close_ui.TextColor3 = Color3.fromRGB(255, 255, 255);
close_ui.BorderColor3 = Color3.fromRGB(0, 0, 0);
close_ui.Text = 'x';
close_ui.Name = 'close_ui';
close_ui.Position = UDim2.new(0.938769758, 0, -0.001, 0);
close_ui.Size = UDim2.new(0.060577817, 0, 0.075, 0);
close_ui.TextSize = 14;
close_ui.BackgroundColor3 = Color3.fromRGB(255, 0, 0);
dp'basic ui created';
pon.MouseButton1Click:connect(function()
    set.aup=true;
    poff.BorderSizePixel=0;
    pon.BorderSizePixel=1;
    setNoclip(true);
    dp'set aup to true; set ui properties';
end);
poff.MouseButton1Click:connect(function()
    set.aup=false;
    poff.BorderSizePixel=1;
    pon.BorderSizePixel=0;
    detachPart();
    setNoclip(false);
    dp'set aup to false; set ui properties';
end);
son.MouseButton1Click:connect(function()
    set.aus=true;
    soff.BorderSizePixel=0;
    son.BorderSizePixel=1;
    dp'set aus to true; set ui properties';
end);
soff.MouseButton1Click:connect(function()
    set.aus=false;
    son.BorderSizePixel=0;
    soff.BorderSizePixel=1;
    dp'set aus to false; set ui properties';
end);
ron.MouseButton1Click:connect(function()
    set.aur=true;
    roff.BorderSizePixel=0;
    ron.BorderSizePixel=1;
    dp'set aur to true; set ui properties';
end);
roff.MouseButton1Click:connect(function()
    set.aur=false;
    roff.BorderSizePixel=1;
    ron.BorderSizePixel=0;
    dp'set aur to false; set ui properties';
end);
close_ui.MouseButton1Click:connect(function()
    set.run=false;
    detachPart();
    setNoclip(false);
    ui:remove'';
    dp'selfkilled process';
end);
box1.FocusLost:connect(function(e)
    if not e then return end;
    tni=tonumber(box1.Text);
    if not tni then return end;
    set.id=tni;
    dp('set id to '..tni);
end);
box0.FocusLost:connect(function(e)
    if not e then return end;
    fp(box0.Text);
end);
dp'assigned uievents to functions'
fp=function(q)
    local function fallback()dp('plr not found with query::'..q);return;end;
    if not(typeof(q)=='string'and q~='')then fallback''end;
    for _,p in pairs(game.Players:children'')do
        if string.sub(string.lower(p.Name),1,#q)==string.lower(q)or string.sub(string.lower(p.DisplayName),1,#q)==string.lower(q)then
            set.usr=p.Name;
            dp('query '..q..' resulted in username of '..p.Name..' (this may conflict as both display name search and username search is on)');
            return 
        end
    end
    coroutine.resume(coroutine.create(function()--minuses of those is that it's yielded by ypcall nodes
        box0.Text='not found'
        dp('usr not found with query '..q);
        task.wait(1)
        box0.Text=''
    end))
    return
end
isf=function()
    --waits till char is alive and is finished loading; also init character
    repeat task.wait() if set.run==false then return nil end until lp.Character~=nil and lp.Character.Parent~=nil;
    local char = lp.Character
    local hrp = char:WaitForChild('HumanoidRootPart',5)
    local hum = char:WaitForChild('Humanoid',5)
    if not hrp or not hum then return nil end
    dp'isf codeblock end';
    return char;
end;
eg=function(c) --equip gear  
    if c~=lp.Character then return 1; end
    pcall(function()
        game:service'ReplicatedStorage'.Remotes.Extras.ReplicateToy:InvokeServer('SprayPaint')
    end)
    local hum = c:FindFirstChildOfClass('Humanoid')
    local backpack = lp:FindFirstChildOfClass('Backpack')
    if not hum or not backpack then return 1 end
    local tool = backpack:FindFirstChild('SprayPaint') or backpack:WaitForChild('SprayPaint',2)
    if not tool then return 1 end
    pcall(function() hum:EquipTool(tool) end)
    dp'equipped gear';
    local gear=c:WaitForChild('SprayPaint',5)
    if not gear then return 1 end
    return 0;
end;
sp=function(c)
    if c~=lp.Character then return 1; end;dp'1'
    local tool = c:FindFirstChildWhichIsA('Tool')
    if not tool then return 1; end;dp'2'
    --cf,v3
    local root=c:FindFirstChild'HumanoidRootPart';dp'3'
    if not root then dp'didnt find root; abort';return 1;end;dp'4'

    -- spray under the target when attached, otherwise under ourselves
    local refPos = root.Position
    local tchar = nil
    if set.aup == true and set.usr ~= 'placeholder' then
        local tp = game:service'Players':findFirstChild(set.usr)
        tchar = tp and tp.Character
        local tr = tchar and tchar:FindFirstChild('HumanoidRootPart')
        if tr then refPos = tr.Position end
    end

    local ignore = {c}
    if tchar then table.insert(ignore, tchar) end

    local pr=RaycastParams.new();dp'5'
    pr.FilterDescendantsInstances=ignore;dp'6'
    pr.FilterType=Enum.RaycastFilterType.Exclude;dp'7'
    pr.IgnoreWater=true;dp'8'
    local op=refPos;dp'9'
    local res=workspace:Raycast(refPos + Vector3.new(0,2,0),Vector3.new(0,-500,0),pr);dp'10'
    if not res then
        dp'no raycast render; using method 2';dp'12'
        res=workspace:Raycast(refPos+Vector3.new(0,4,0),Vector3.new(0,-70,0),pr);dp'13'
        if not res then dp'still no raycast render';return 1;end;dp'14'
    end;dp'999'
    if not res.Instance then dp'no ground?';return 0;end;dp'15'
    local hp=res.Position;dp'16'
    local nr=res.Normal;dp'17'
    local cf=CFrame.lookAt(hp,hp+nr);dp'18'
    local sprayClient = tool:FindFirstChild('SprayClient')
    if not sprayClient then return 1 end
    local getApproved = sprayClient:FindFirstChild('GetAssetApproved')
    local useSpray = sprayClient:FindFirstChild('UseSpray')
    if not useSpray then return 1 end
    if getApproved then
        pcall(function() getApproved:InvokeServer(set.id) end)
    end
    dp'19'
    task.wait(.2);dp'26'
    local okFire = pcall(function() useSpray:FireServer(set.id,cf,op) end);dp'20'
    if not okFire then return 1 end
    dp('sent event with CFrame::'..tostring(cf)..',v3::'..tostring(op)..',id::'..tostring(set.id));dp'21'
    return 0;
end;
dp'finished initializing functions';
conn=game:service'RunService'.RenderStepped:connect(function(t)
    local ok, err = pcall(function()
        if(set.aup==true and set.usr~='placeholder')then
            local tp = game:service'Players':findFirstChild(set.usr)
            if not tp then
                set.aup=false;
                set.usr='placeholder'
                poff.BorderSizePixel=1;
                pon.BorderSizePixel=0;
                detachPart();
                setNoclip(false);
                coroutine.resume(coroutine.create(function()
                    box0.Text='not found/left';
                    task.wait(1)
                    box0.Text='';
                end))
                return;
            else
                local tc = tp.Character
                local tr = tc and tc:FindFirstChild('HumanoidRootPart')
                local mc = lp.Character
                local mr = mc and mc:FindFirstChild('HumanoidRootPart')
                local hum = mc and mc:FindFirstChildOfClass('Humanoid')
                if tr and mr and hum then
                    wasAup = true
                    hum.PlatformStand = true
                    -- noclip + massless so we never shove the target
                    for _,part in ipairs(mc:GetDescendants()) do
                        if part:IsA('BasePart') then
                            part.CanCollide = false
                            part.Massless = true
                        end
                    end
                    -- place underneath the target + weld physics to them
                    mr.CFrame = CFrame.new(tr.Position + Vector3.new(0, underY, 0))
                    mr.AssemblyLinearVelocity = Vector3.zero
                    mr.AssemblyAngularVelocity = Vector3.zero
                    mr.Velocity = Vector3.zero
                    mr.RotVelocity = Vector3.zero
                    attachPart(mr, tr)
                end
            end;
        else
            if wasAup then
                wasAup = false
                detachPart()
                dp'detached (aup off)'
            end
        end;
    end)
    if not ok and set.dbgm then warn('render err: '..tostring(err)) end
    if(set.run==false)then conn:Disconnect(); end;
end);
dp'finished connection linking init';
while task.wait()do
    if(set.run==false)then break;end 
    local okLoop, errLoop = pcall(function()
        if(set.aus==true)then
            dp'beginning c init';
            local c=isf();
            if not c then return end
            dp'found character';
            if c~=lp.Character then return end
            local hum = c:FindFirstChildOfClass('Humanoid')
            if not hum or hum.Health <= 0 then return end
            dp'8';
            if not(c:FindFirstChildWhichIsA('Tool'))then
                dp'NOT FOUND TOOL';
                local z=eg(c);
                dp'eg exec end';
                if(z==1)then return end;
                dp'equipped gear i think';
            end
            dp'9';
            
            local q=sp(c);
            dp'sprayed?';
            if(q==1)then dp'couldn\'t spray for some reason stated before in output logs...';end;
            if(set.aur==true)then
                local hum2 = c:FindFirstChildOfClass('Humanoid')
                if hum2 and hum2.Health > 0 then hum2.Health=0 end
            else
                task.wait(0.2)
            end;
        end;
    end)
    if not okLoop and set.dbgm then warn('loop err: '..tostring(errLoop)) end
end;
