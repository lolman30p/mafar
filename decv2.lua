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
fc=nil
dp=function(x)
if set.dbgm==true then print('cool menu debug output:: '..x)end
local l=Instance.new('Hint',game.Workspace)
l.Text='dbg:'..x
game.Debris:AddItem(l,3)
end
dp'basic init variables set; continuing'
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
Frame.Size = UDim2.new(0.2, 0, 0.302, 0);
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
p_label.BorderSizePixel=0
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
s_label.BorderSizePixel=0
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
r_label.BorderSizePixel=0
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
    dp'set aup to true; set ui properties';
end);
poff.MouseButton1Click:connect(function()
    set.aup=false;
    poff.BorderSizePixel=1;
    pon.BorderSizePixel=0;
    fc(true,nil);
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
    if not(typeof(q)=='string'and q~='')then return fallback'';end;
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
    local s=os.clock'';
    repeat task.wait()until lp.Character~=nil;
    hrp=lp.Character:waitForChild('HumanoidRootPart',5)
    if not hrp then return nil end
    dp'isf codeblock end';
    return lp.Character;
end;
eg=function(c) --equip gear  
    game:service'ReplicatedStorage'.Remotes.Extras.ReplicateToy:InvokeServer'SprayPaint';
    if c~=lp.Character then return 1; end
    c:waitForChild('Humanoid',1):EquipTool(lp.Backpack:waitForChild('SprayPaint',1));
    dp'equipped gear';
    gear=c:waitForChild('SprayPaint',5)
    return 0;
end;
fc=function(b,c)
    if(c==nil)then c=isf'';end;
    for _,bp in pairs(c:GetDescendants'')do
        if(bp:IsA'BasePart')then
            bp.CanCollide=b
        end;
    end;
    --dp'set proper collision';
end;
sp=function(c)
    if(c~=lp.Character)then return 1;end;
    if not(c:FindFirstChildWhichIsA'Tool')then return 1; end;
    --cf,v3
    local root=c:FindFirstChild'HumanoidRootPart';
    if not root then dp'didnt find root; abort';return 1;end;
    local pr=RaycastParams.new'';
    pr.FilterDescendantsInstances={c};
    pr.FilterType=Enum.RaycastFilterType.Exclude;
    pr.IgnoreWater=true;
    local op=1;
    local res=1;
    if(set.aup==true)then
        if(game:service'Players'[set.usr].Character and game:service'Players'[set.usr].Character:findFirstChild'HumanoidRootPart')then
           op=game:service'Players'[set.usr].Character.HumanoidRootPart.Position;
        else
           repeat task.wait()until game:service'Players'[set.usr].Character~=nil;
        end;
        pr.FilterDescendantsInstances={c,game:service'Players'[set.usr].Character};
        res=workspace:Raycast(op,Vector3.new(0,-500,0),pr);
        if not res then dp'no raycast render with aup on';return 1;end;
    else
        op=root.Position;
        res=workspace:Raycast(op,Vector3.new(0,-500,0),pr);
        if not res then
           dp'no raycast render; using method 2';
           res=workspace:Raycast(op+Vector3.new(0,4,0),Vector3.new(0,-70,0),pr);
           if not res then dp'still no raycast render';return 1;end;
        end;
    end;
    if not res.Instance then dp'no ground?';return 0;end;
    local hp=res.Position;
    local nr=res.Normal;
    local cf=CFrame.lookAt(hp,hp+nr);
    coroutine.resume(coroutine.create(function()c.SprayPaint.SprayClient.GetAssetApproved:InvokeServer(set.id);end))
    wait(.2);
    c.SprayPaint.SprayClient.UseSpray:FireServer(set.id,cf,op);
    dp('sent event with CFrame::'..tostring(cf)..',v3::'..tostring(op)..',id::'..tostring(set.id));
    return 0;
end;
dp'finished initializing functions';
conn=game:service'RunService'.RenderStepped:connect(function(t)
    if(set.aup==true and set.usr~='placeholder')then
        if not(game:service'Players':findFirstChild(set.usr))then
            set.aup=false;
            set.usr='placeholder'
            poff.BorderSizePixel=1;
            pon.BorderSizePixel=0;
            coroutine.resume(coroutine.create(function()
                box0.Text='not found/left';
                task.wait(1)
                box0.Text='';
            end))
            return;
        else
            if(lp.Character~=nil and lp.Character:waitForChild'HumanoidRootPart')then
                tc=game:service'Players'[set.usr].Character;
                if tc==nil then return end;
                if tc.Parent~=game.Workspace then return;end;
                if not(lp.Character:findFirstChild'Humanoid')then return;end;
                hum=lp.Character.Humanoid;
                hum.PlatformStand=true;
                hrp=lp.Character.HumanoidRootPart;
                hrp.CFrame=CFrame.new(tc.HumanoidRootPart.Position+Vector3.new(0,-4.5,0));
                fc(false,lp.Character);
            end;
        end;
    end;
    if(set.run==false)then conn:disconnect'';end;
end);
dp'finished connection linking init';
while task.wait()do
    if(set.run==false)then break;end 
    if(set.aus==true)then
        local ran=0;
        local initclock=os.clock()
        coroutine.resume(coroutine.create(function()
        dp'beginning c init';
        c=isf'';
        dp'found character';
        if c~=lp.Character then ran=1;return;end
        if not(c:FindFirstChildWhichIsA('Tool'))then
            z=eg(c);
            dp'eg exec end';
            if(z==1)then ran=1;return;end;
            dp'equipped gear i think';
        end
        q=sp(c);
        dp'sprayed?';
        if(q==1)then dp'couldn\'t spray for some reason stated before in output logs...';end;
        if(set.aur==true)then
            if c:findFirstChild'Humanoid'then c.Humanoid.Health=0;end;
        else
            task.wait(.2)
        end;
        ran=1;
        end))
        repeat task.wait()until (os.clock()-initclock>=5)or(ran==1);
    end;
end;
