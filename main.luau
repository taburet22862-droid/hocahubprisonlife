local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local camera = workspace.CurrentCamera
local localPlayer = Players.LocalPlayer
local neverlose = loadstring(game:HttpGet("https://raw.githubusercontent.com/4lpaca-pin/NeverLose/refs/heads/main/source.luau"))()
neverlose.UnloadEnabled = true
local humanoidRP = localPlayer.Character.HumanoidRootPart

local espEnabled = false
local AimbotEnabled = false
local WallCheck = false
local TeamCheck = false
local FieldOfView = 90
local ToggleKey = Enum.KeyCode.L
local AimSmoothness = 0.5
local AimJitterAmount = 0.02
local fovRGB = false
local selectedColor = Color3.fromRGB(255, 0, 0)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == ToggleKey then
        AimbotEnabled = not AimbotEnabled
        print("Aimbot Toggled:", AimbotEnabled)
    end
end)

--> fuctions <--

local function getPlayers()
    return Players:GetPlayers()
end

local function hasLineOfSight(target)
    if not WallCheck then return true end
    local head = target:FindFirstChild("Head")
    if not head then return false end

    local params = RaycastParams.new()
    params.FilterDescendantsInstances = {localPlayer.Character}
    params.FilterType = Enum.RaycastFilterType.Blacklist

    local result = workspace:Raycast(camera.CFrame.Position, (head.Position - camera.CFrame.Position), params)
    return (result and result.Instance:IsDescendantOf(target)) or (not result)
end

local function isValidTarget(target)
    local humanoid = target:FindFirstChild("Humanoid")
    local head = target:FindFirstChild("Head")
    if not humanoid or not head then return false end
    if humanoid.Health <= 0 then return false end 

    if TeamCheck and Players:GetPlayerFromCharacter(target) then
        local player = Players:GetPlayerFromCharacter(target)
        if player and player.Team == localPlayer.Team then
            return false
        end
    end
    return true
end

local function getBestTarget()
    local bestTarget = nil
    local lowestScore = math.huge

    for _, obj in ipairs(workspace:GetChildren()) do
        if obj:IsA("Model") and obj:FindFirstChild("Humanoid") and obj:FindFirstChild("Head") then
            if obj ~= localPlayer.Character and isValidTarget(obj) and hasLineOfSight(obj) then
                local pos = obj.Head.Position
                local dir = (pos - camera.CFrame.Position).Unit
                local angle = math.deg(math.acos(camera.CFrame.LookVector:Dot(dir)))

                if angle <= FieldOfView then
                    local screenPos = camera:WorldToViewportPoint(pos)
                    local dist = (Vector2.new(screenPos.X, screenPos.Y) - Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)).Magnitude
                    if dist < lowestScore then
                        lowestScore = dist
                        bestTarget = obj
                    end
                end
            end
        end
    end

    return bestTarget
end

local circle = Drawing.new("Circle")
circle.Radius = FieldOfView
circle.Color = Color3.fromRGB(255, 255, 255)
circle.Filled = false
circle.NumSides = 32
circle.Position = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)
circle.Transparency = 0.5
circle.Visible = false

RunService.RenderStepped:Connect(function()
    if fovRGB then
        circle.Color = Color3.fromHSV((tick() / 3) % 1, 1, 1)
    end
    circle.Position = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)
    circle.Radius = FieldOfView
end)

local espHighlights = {}

local function updateEsp()
    for _, hl in pairs(espHighlights) do
        if hl and hl.Parent then
            hl:Destroy()
        end
    end
    espHighlights = {}
    
    if not espEnabled then
        return
    end
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= localPlayer and player.Character then
            local hl = Instance.new("Highlight")
            hl.Parent = player.Character
            hl.FillColor = selectedColor
            hl.OutlineColor = selectedColor
            hl.FillTransparency = 0.3
            hl.OutlineTransparency = 0.3
            table.insert(espHighlights, hl)
        end
    end
end

Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function()
        if espEnabled then
            updateEsp()
        end
    end)
end)



RunService.RenderStepped:Connect(function()
    local target = getBestTarget()
    if target and AimbotEnabled then
        local currentCFrame = camera.CFrame
        local targetCFrame = CFrame.new(camera.CFrame.Position, target.Head.Position)
        
        local jitter = Vector3.new(
            (math.random() - 0.5) * AimJitterAmount,
            (math.random() - 0.5) * AimJitterAmount,
            0
        )
        
        camera.CFrame = currentCFrame:Lerp(targetCFrame * CFrame.new(jitter), AimSmoothness)
    end
end)

local function getGun()
    local char = LocalPlayer.Character
    if not char then return nil end
    for _, tool in ipairs(char:GetChildren()) do
        if tool:IsA("Tool") and tool:GetAttribute("ToolType") == "Gun" then
            return tool
        end
    end
    return nil
end

local Notification = neverlose:CreateNotification()
local Logging = neverlose:CreateLogger()
local Indicator = neverlose:CreateIndicator()

local window = neverlose:CreateWindow({
    Logo = nil,
    Name = "Hoca hub",
    Content = "Prison life",
    Size = neverlose.Scales.Default,
    ConfigFolder = "HocaConfigs",
    Enable3DRenderer = false,
    Keybind = "Home"
})

local Legit = window:AddTab({
    Icon = 'crosshairs',
    Name = "Legit"
})

local Main = Legit:AddSection({
    Name = "Main"
})

local Selection = Legit:AddSection({ 
    Name = "SELECTION",
    Position = 'left'
})

local ESP = window:AddTab({ 
    Icon = 'eye', 
    Name = "ESP"
})

local ESPMain = ESP:AddSection({ 
    Name = "Main" 
})

 --> aimbot <--

Main:AddLabel("Aimbot"):AddToggle({
    Default = false,
    Flag = "Aimbot",
    Callback = function(v)
        AimbotEnabled = v
        circle.Visible = v
    end
})

Main:AddLabel("FOV"):AddSlider({
    Min = 10,
    Max = 300,
    Default = 90,
    Flag = "fovradius",
    Rounding = 1,
    Callback = function(v)
        FieldOfView = v
        circle.Radius = v
    end
})

Main:AddLabel("Smoothness"):AddSlider({
    Min = 0.1,
    Max = 1,
    Default = 0.5,
    Flag = "smoothness",
    Rounding = 2,
    Callback = function(v)
        AimSmoothness = v
    end
})

Main:AddLabel("RGB Circle"):AddToggle({
    Default = false,
    Flag = "rgbcircle",
    Callback = function(v)
        fovRGB = v
        if not v then
            circle.Color = Color3.fromRGB(255, 255, 255)
        end
    end
})

Selection:AddLabel("Wall Check"):AddToggle({
    Default = false,
    Flag = "wallcheck",
    Callback = function(v)
        WallCheck = v
    end
})

Selection:AddLabel("Team Check"):AddToggle({
    Default = false,
    Flag = "teamcheck",
    Callback = function(v)
        TeamCheck = v
    end
})

Selection:AddLabel("Aimbot Keybind"):AddKeybind({
    Default = 'L',
    Callback = function(v)
        ToggleKey = Enum.KeyCode[v]
    end
})

-- esp --

ESPMain:AddLabel("WallHack"):AddToggle({
    Default = false,
    Flag = "wallhack",
    Callback = function(v)
        espEnabled = v
        updateEsp()
    end
})

-- teper ne esp --

Notification.new({
    Title = "Hoca Hub",
    Content = "Loaded! Press HOME",
    Duration = 5,
})

Logging.new("crosshairs", 'Aimbot ready', 5)

--> settings <--

local SettingsTab = window:AddTab({Icon = 'gear', Name = "Settings"})
local SettingsSection = SettingsTab:AddSection({Name = "Main", Position = "Left"})

SettingsSection:AddButton({
    Icon = 'minus',
    Name = "Unload",
    Callback = function()
        AimbotEnabled = false
        espEnabled = false
        neverlose:Unload()
    end
})

--> misc <--

local MiscTab = window:AddTab({Icon = 'pig', Name = "Miscellaneous"})
local MiscSection = MiscTab:AddSection({Name = "Main", Position = "Left"})

local giverFolder = game.Workspace:FindFirstChild("Prison_ITEMS").giver

MiscSection:AddLabel("Find & Teleport"):AddTextInput({
    Default = "",
    Placeholder = "Item name",
    Flag = "finditem",
    Size = 150,
    Callback = function(v)
        if v == "" then return end
        
        local player = game.Players.LocalPlayer
        local character = player.Character
        if not character then 
            return 
        end
        
        local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
        if not humanoidRootPart then 
            print("Нет HumanoidRootPart!")
            return 
        end
        
        local searchPlaces = {
            workspace,
            game:GetService("ReplicatedStorage"),
            game:GetService("Lighting")
        }
        
        local foundItem = nil
        local foundPart = nil
        
        for _, place in pairs(searchPlaces) do
            for _, obj in pairs(place:GetChildren()) do
                if obj:IsA("Model") and obj.Name:lower():find(v:lower()) then
                    foundItem = obj
                    -- Ищем часть для телепорта
                    foundPart = obj:FindFirstChild("Handle") or 
                                obj:FindFirstChildOfClass("Part")
                    if foundPart then
                        break
                    end
                end
            end
            if foundPart then break end
        end
        
        if foundPart then
            -- Телепортируемся
            local pos = foundPart.Position
            humanoidRootPart.CFrame = CFrame.new(pos + Vector3.new(0, 2, 0))
            
            Notification.new({
                Title = "Teleport",
                Content = "Телепорт к: " .. foundItem.Name,
                Duration = 2,
            })
        else
            Notification.new({
                Title = "Teleport",
                Content = "Не найден: " .. v,
                Duration = 2,
            })
        end
    end
})

MiscSection:AddButton({
    Name = "Dex explorer",
    Icon = 'robux',
    Callback = function()
        loadstring(game:HttpGet("https://github.com/AZYsGithub/DexPlusPlus/releases/latest/download/out.lua"))() 
    end
})

MiscSection:AddButton({
    Name = "Hydroxide",
    Icon = 'robux',
    Callback = function()
        local owner = "Upbolt"
        local branch = "revision"

        local function webImport(file)
            return loadstring(game:HttpGetAsync(("https://raw.githubusercontent.com/%s/Hydroxide/%s/%s.lua"):format(owner, branch, file)), file .. '.lua')()
        end

        webImport("init")
        webImport("ui/main") 
    end
})

--> rage <--

local RageTab = window:AddTab({Icon = nil, Name = "Rage"})
local RageSection = RageTab:AddSection({Name = "Penis", Position = "Left"})

local customAmmoEnabled = false
local customAmmoValue = 999
local customMaxAmmoValue = 999

local function buffGun(gun)
    if not gun then return end
    if not customAmmoEnabled then return end
    
    gun:SetAttribute("CurrentAmmo", customAmmoValue)
    gun:SetAttribute("MaxAmmo", customMaxAmmoValue)
    
    for _, child in pairs(gun:GetChildren()) do
        if child:IsA("NumberValue") or child:IsA("IntValue") then
            if child.Name:lower():find("ammo") then
                child.Value = customAmmoValue
            end
        end
    end
end

local player = game.Players.LocalPlayer

for _, gun in pairs(player.Backpack:GetChildren()) do
    if gun:IsA("Tool") then
        buffGun(gun)
    end
end

player.Backpack.ChildAdded:Connect(function(child)
    if child:IsA("Tool") then
        task.wait(0.05)
        buffGun(child)
    end
end)

player.CharacterAdded:Connect(function(char)
    task.wait(0.1)
    local held = char:FindFirstChildOfClass("Tool")
    if held then
        buffGun(held)
    end
end)

local customAmmo = RageSection:AddLabel("Custom ammo")
customAmmo:AddToggle({
    Default = false,
    Flag = "customammo",
    Callback = function(v)
        customAmmoEnabled = v
        if v then
            for _, gun in pairs(player.Backpack:GetChildren()) do
                if gun:IsA("Tool") then
                    buffGun(gun)
                end
            end
            local held = player.Character and player.Character:FindFirstChildOfClass("Tool")
            if held then
                buffGun(held)
            end
        end
    end
})

local cAmmoopt = customAmmo:AddOption()

cAmmoopt:AddLabel("Custom ammo value"):AddSlider({
    Min = 0,
    Max = 1488,
    Default = 30,
    Rounding = 1,
    Flag = "cammvalue",
    Callback = function(v)
        customAmmoValue = v
    end
})

cAmmoopt:AddLabel("Custom maxammo value"):AddSlider({
    Min = 0,
    Max = 1488,
    Default = 30,
    Rounding = 1,
    Flag = "cammmvalue",
    Callback = function(v)
        customMaxAmmoValue = v
    end
})

local firerateEnabled = false
local firerateValue = 0.01

local firerate = RageSection:AddLabel("Fire Rate")
firerate:AddToggle({
    Default = false,
    Flag = "firerate",
    Callback = function(v)
        firerateEnabled = v

        local guns = getGun()
        if #guns == 0 then return end
        
        for _, gun in pairs(guns) do
            if firerateEnabled then
                gun:SetAttribute("Firerate", firerateValue)
                gun:SetAttribute("Rate", firerateValue)
                gun:SetAttribute("FireRate", firerateValue)

                for _, child in pairs(gun:GetChildren()) do
                    if child:IsA("NumberValue") or child:IsA("IntValue") then
                        local name = child.Name:lower()
                        if name:find("rate") or name:find("fire") or name:find("speed") then
                            child.Value = firerateValue
                        end
                    end
                end
            else
                gun:SetAttribute("Firerate", 1)
                gun:SetAttribute("Rate", 1)
                gun:SetAttribute("FireRate", 1)
                
                for _, child in pairs(gun:GetChildren()) do
                    if child:IsA("NumberValue") or child:IsA("IntValue") then
                        local name = child.Name:lower()
                        if name:find("rate") or name:find("fire") or name:find("speed") then
                            child.Value = 1
                        end
                    end
                end
            end
        end
    end
})

local firerateOpt = firerate:AddOption()

firerateOpt:AddLabel("Fire Rate Value"):AddSlider({
    Min = 0.001,
    Max = 1,
    Default = 0.01,
    Rounding = 3,
    Flag = "fireratevalue",
    Callback = function(v)
        firerateValue = v
    end
})

--> silent wip <--

-- Silent Aim Minimal

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local cfg = {
    enabled = false,
    fov = 150,
    hitchance = 100,
    missspread = 5,
    wallcheck = true,
    teamcheck = true,
    aimpart = "Head",
    togglekey = Enum.KeyCode.RightShift,
}

local wallParams = RaycastParams.new()
wallParams.FilterType = Enum.RaycastFilterType.Exclude
wallParams.IgnoreWater = true

local currentGun = nil
local rng = Random.new()
local fovCircle = Drawing.new("Circle")
fovCircle.Color = Color3.fromRGB(255, 0, 0)
fovCircle.Radius = cfg.fov
fovCircle.Transparency = 0.8
fovCircle.Filled = false
fovCircle.NumSides = 64
fovCircle.Thickness = 1
fovCircle.Visible = true

local function getGun()
    local char = LocalPlayer.Character
    if not char then return nil end
    for _, tool in ipairs(char:GetChildren()) do
        if tool:IsA("Tool") and tool:GetAttribute("ToolType") == "Gun" then
            return tool
        end
    end
    return nil
end

local function getTargetPart(char)
    if not char then return nil end
    return char:FindFirstChild(cfg.aimpart) or char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head")
end

local function isDead(player)
    local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    return not humanoid or humanoid.Health <= 0
end

local function wallBetween(startPos, endPos, targetChar)
    wallParams.FilterDescendantsInstances = {LocalPlayer.Character, targetChar}
    local result = workspace:Raycast(startPos, (endPos - startPos), wallParams)
    return result ~= nil
end

local function getClosest()
    local camera = workspace.CurrentCamera
    if not camera then return nil, nil end
    
    local mousePos = UserInputService:GetMouseLocation()
    local bestDist = cfg.fov
    local bestPlayer = nil
    local bestPart = nil
    
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            if cfg.teamcheck and player.Team == LocalPlayer.Team then continue end
            if isDead(player) then continue end
            
            local part = getTargetPart(player.Character)
            if not part then continue end
            
            local screenPos, onScreen = camera:WorldToViewportPoint(part.Position)
            if not onScreen then continue end
            
            local dist = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
            if dist < bestDist then
                if cfg.wallcheck then
                    local head = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Head")
                    if head and wallBetween(head.Position, part.Position, player.Character) then
                        continue
                    end
                end
                bestDist = dist
                bestPlayer = player
                bestPart = part
            end
        end
    end
    
    return bestPlayer, bestPart
end

local function getMissPos(startPos, targetPos)
    local dir = (targetPos - startPos).Unit
    local right = dir:Cross(Vector3.new(0, 1, 0))
    if right.Magnitude < 0.001 then right = Vector3.new(1, 0, 0) end
    right = right.Unit
    local up = right:Cross(dir).Unit
    
    local angle = rng:NextNumber(0, math.pi * 2)
    local offset = right * math.cos(angle) * cfg.missspread + up * math.sin(angle) * cfg.missspread
    return targetPos + offset
end

local origCastRay
local hooked = false

local function setupHook()
    local castRayFunc = filtergc("function", {Name = "castRay"}, true)
    if not castRayFunc then return false end
    
    origCastRay = hookfunction(castRayFunc, function(startPos, targetPos, ...)
        if not cfg.enabled then return origCastRay(startPos, targetPos, ...) end
        
        local target, part = getClosest()
        if target and part then
            local hit = rng:NextNumber(1, 100) <= cfg.hitchance
            if hit then
                return part, part.Position
            else
                local missPos = getMissPos(startPos, part.Position)
                return origCastRay(startPos, missPos, ...)
            end
        end
        
        return origCastRay(startPos, targetPos, ...)
    end)
    return true
end

RunService.Heartbeat:Connect(function()
    currentGun = getGun()
end)

RunService.PreRender:Connect(function()
    local camera = workspace.CurrentCamera
    if camera then
        local viewport = camera.ViewportSize
        fovCircle.Position = Vector2.new(viewport.X / 2, viewport.Y / 2)
        fovCircle.Radius = cfg.fov
        fovCircle.Visible = cfg.enabled
    end
end)

UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == cfg.togglekey then
        cfg.enabled = not cfg.enabled
        pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "Silent Aim",
                Text = "Enabled: " .. tostring(cfg.enabled),
                Duration = 2
            })
        end)
    end
end)

if not setupHook() then
    task.spawn(function()
        while not hooked do
            task.wait(0.5)
            if setupHook() then hooked = true end
        end
    end)
else
    hooked = true
end

local SilentSection = RageTab:AddSection({Name = "Silent", Position = "Right"})

local SilentGui = SilentSection:AddLabel("Silent aim")

SilentGui:AddToggle({
    Default = false,
    Flag = "silentaimenabled",
    Callback = function(v)
        cfg.enabled = v
    end
})
