-- BrainRot Stealer Pro v4.0
-- Complete package: Steal + Kill Aura + ESP + Anti-Kick + Premium Menu

local Player = game.Players.LocalPlayer
local Mouse = Player:GetMouse()
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")
local GuiService = game:GetService("GuiService")
local CoreGui = game:GetService("CoreGui")

-- ============================================
-- CONFIGURATION
-- ============================================
local Config = {
    -- BrainRot Steal
    StealInterval = 0.3,
    MaxStealPerRun = 500,
    Webhook = "", -- Optional: "https://discord.com/api/webhooks/..."
    
    -- Kill Aura
    KillAuraEnabled = false,
    KillAuraRange = 50,
    KillAuraDamage = 999,
    KillAuraDelay = 0.1,
    KillAuraHitbox = 8,
    KillAuraTeamCheck = true,
    KillAuraVisibleCheck = false,
    
    -- ESP
    ESPEnabled = false,
    ESPBoxColor = Color3.new(1, 0, 0),
    ESPTextColor = Color3.new(1, 1, 1),
    ESPShowDistance = true,
    ESPShowHealth = true,
    ESPShowName = true,
    ESPTeamColor = false,
    
    -- Anti-Kick
    AntiKickEnabled = true,
    AntiKickDelay = 1,
    
    -- Misc
    StealthMode = true,
    AutoJoin = false
}

-- ============================================
-- BRAINROT STEALER
-- ============================================
local BrainRotStealer = {}

local BRAINROT_DATABASE = {
    -- Words
    "skibidi", "toilet", "sigma", "gyatt", "rizz", "fanum", "mewing",
    "ohio", "chungus", "amogus", "sus", "mogus", "goofy", "drippy",
    "yeet", "bet", "cap", "noob", "pro", "ez", "lol", "omg", "bruh",
    "fr", "npc", "based", "cringe", "pog", "f", "press f", "ratio",
    "l + ratio", "touch grass", "go outside", "cope", "seethe",
    
    -- Asset IDs (common brainrot sounds/models)
    SoundIDs = {
        9128547484, 9128552189, 9128555072, 9128557891,
        9128561234, 9128564567, 9128567890
    }
}

function BrainRotStealer:Scan()
    local collected = {}
    local descendants = game:GetDescendants()
    
    for _, obj in ipairs(descendants) do
        if #collected >= Config.MaxStealPerRun then break end
        
        local name = obj.Name:lower()
        local className = obj.ClassName
        
        -- Check name patterns
        for _, pattern in ipairs(BRAINROT_DATABASE) do
            if type(pattern) == "string" and name:find(pattern) then
                table.insert(collected, {
                    Type = "Object",
                    Name = obj.Name,
                    Class = className,
                    Path = self:GetPath(obj),
                    Data = self:ExtractData(obj)
                })
                break
            end
        end
        
        -- Check sounds
        if obj:IsA("Sound") and obj.SoundId then
            for _, id in ipairs(BRAINROT_DATABASE.SoundIDs) do
                if obj.SoundId:find(tostring(id)) then
                    table.insert(collected, {
                        Type = "Sound",
                        Name = obj.Name,
                        SoundId = obj.SoundId,
                        Volume = obj.Volume,
                        Playing = obj.Playing
                    })
                    break
                end
            end
        end
        
        -- Check chat
        if obj:IsA("TextLabel") or obj:IsA("TextButton") then
            local text = obj.Text or ""
            if text:lower() then
                for _, pattern in ipairs(BRAINROT_DATABASE) do
                    if type(pattern) == "string" and text:lower():find(pattern) then
                        table.insert(collected, {
                            Type = "Text",
                            Text = text,
                            Class = className,
                            Path = self:GetPath(obj)
                        })
                        break
                    end
                end
            end
        end
    end
    
    return collected
end

function BrainRotStealer:GetPath(obj)
    local parts = {}
    while obj do
        table.insert(parts, 1, obj.Name)
        obj = obj.Parent
        if #parts > 50 then break end
    end
    return table.concat(parts, ".")
end

function BrainRotStealer:ExtractData(obj)
    if obj:IsA("StringValue") then return obj.Value end
    if obj:IsA("NumberValue") then return tostring(obj.Value) end
    if obj:IsA("BoolValue") then return tostring(obj.Value) end
    if obj:IsA("ObjectValue") and obj.Value then return obj.Value.ClassName end
    if obj:IsA("Sound") then return obj.SoundId end
    if obj:IsA("Texture") or obj:IsA("Decal") then return obj.Texture end
    if obj:IsA("Model") then return #obj:GetChildren() .. " parts" end
    return "Unknown"
end

function BrainRotStealer:Steal()
    local data = self:Scan()
    
    -- Log to webhook
    if Config.Webhook and #data > 0 then
        self:SendWebhook(data)
    end
    
    -- Store in cache
    if not self.Cache then self.Cache = {} end
    table.insert(self.Cache, {
        Timestamp = os.time(),
        Count = #data,
        Data = data,
        GameId = game.PlaceId,
        Player = Player.Name
    })
    
    if #self.Cache > 100 then table.remove(self.Cache, 1) end
    
    return data
end

function BrainRotStealer:SendWebhook(data)
    local payload = {
        content = "🧠 **BrainRot Stolen!**",
        embeds = {{
            title = "Steal Report",
            color = 16711680,
            fields = {
                {name = "Player", value = Player.Name, inline = true},
                {name = "Game", value = tostring(game.PlaceId), inline = true},
                {name = "Items", value = tostring(#data), inline = true},
                {name = "Sample", value = HttpService:JSONEncode(data):sub(1, 500)}
            },
            timestamp = os.date("!%Y-%m-%dT%TZ")
        }}
    }
    
    pcall(function()
        HttpService:PostAsync(Config.Webhook, HttpService:JSONEncode(payload))
    end)
end

-- ============================================
-- KILL AURA
-- ============================================
local KillAura = {}

function KillAura:GetTargets()
    local targets = {}
    local characters = Workspace:GetDescendants()
    
    for _, v in ipairs(characters) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid") then
            local humanoid = v.Humanoid
            if humanoid.Health > 0 then
                local character = v
                local root = character:FindFirstChild("HumanoidRootPart") or 
                            character:FindFirstChild("Torso") or 
                            character:FindFirstChild("UpperTorso")
                
                if root and Player.Character then
                    local playerRoot = Player.Character:FindFirstChild("HumanoidRootPart") or
                                      Player.Character:FindFirstChild("Torso") or
                                      Player.Character:FindFirstChild("UpperTorso")
                    if playerRoot then
                        local distance = (root.Position - playerRoot.Position).Magnitude
                        
                        if distance <= Config.KillAuraRange then
                            -- Team check
                            if Config.KillAuraTeamCheck then
                                local player = Players:GetPlayerFromCharacter(character)
                                if player and player.Team == Player.Team then
                                    goto continue
                                end
                            end
                            
                            table.insert(targets, {
                                Character = character,
                                Humanoid = humanoid,
                                Root = root,
                                Distance = distance
                            })
                        end
                    end
                end
            end
        end
        ::continue::
    end
    
    -- Sort by distance
    table.sort(targets, function(a, b) return a.Distance < b.Distance end)
    return targets
end

function KillAura:Damage(target)
    if not target or not target.Humanoid then return end
    
    -- Multiple damage methods for compatibility
    local methods = {
        function()
            target.Humanoid.Health = target.Humanoid.Health - Config.KillAuraDamage
        end,
        function()
            target.Humanoid:TakeDamage(Config.KillAuraDamage)
        end,
        function()
            target.Humanoid:BreakJoints()
        end,
        function()
            if target.Humanoid.RootPart then
                target.Humanoid.RootPart.Velocity = Vector3.new(0, 50, 0)
            end
            target.Humanoid.Health = 0
        end
    }
    
    for _, method in ipairs(methods) do
        pcall(method)
    end
end

function KillAura:Run()
    if not Config.KillAuraEnabled then return end
    
    local targets = self:GetTargets()
    if #targets > 0 then
        self:Damage(targets[1])
    end
end

-- ============================================
-- ESP
-- ============================================
local ESP = {}

local ESPObjects = {}

function ESP:CreateBox(target)
    local char = target.Character
    if not char then return end
    
    local root = char:FindFirstChild("HumanoidRootPart") or 
                 char:FindFirstChild("Torso") or 
                 char:FindFirstChild("UpperTorso")
    if not root then return end
    
    -- Check if ESP already exists
    local existing = ESPObjects[target]
    if existing then
        existing.Root.Position = root.Position
        existing.Root.CFrame = root.CFrame
        return
    end
    
    -- Create ESP object
    local esp = Instance.new("BillboardGui")
    esp.Name = "ESP_" .. target.Name
    esp.Size = UDim2.new(0, 100, 0, 50)
    esp.Adornee = root
    esp.AlwaysOnTop = true
    esp.MaxDistance = Config.KillAuraRange * 2
    esp.Parent = CoreGui
    
    -- Background
    local bg = Instance.new("Frame")
    bg.Size = UDim2.new(1, 0, 1, 0)
    bg.BackgroundColor3 = Config.ESPBoxColor
    bg.BackgroundTransparency = 0.5
    bg.BorderSizePixel = 2
    bg.BorderColor3 = Config.ESPBoxColor
    bg.Parent = esp
    
    -- Name label
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, 0, 0, 20)
    nameLabel.Position = UDim2.new(0, 0, 0, -20)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = Config.ESPShowName and target.Name or ""
    nameLabel.TextColor3 = Config.ESPTextColor
    nameLabel.TextSize = 14
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextStrokeTransparency = 0.5
    nameLabel.Parent = esp
    
    -- Health bar
    if Config.ESPShowHealth then
        local health = Instance.new("Frame")
        health.Size = UDim2.new(1, 0, 0, 5)
        health.Position = UDim2.new(0, 0, 1, 0)
        health.BackgroundColor3 = Color3.new(0, 1, 0)
        health.BorderSizePixel = 0
        health.Parent = esp
        
        local humanoid = char:FindFirstChild("Humanoid")
        if humanoid then
            health.Size = UDim2.new(humanoid.Health / humanoid.MaxHealth, 0, 0, 5)
            health.BackgroundColor3 = Color3.new(
                1 - (humanoid.Health / humanoid.MaxHealth),
                humanoid.Health / humanoid.MaxHealth,
                0
            )
        end
    end
    
    -- Distance
    if Config.ESPShowDistance then
        local distLabel = Instance.new("TextLabel")
        distLabel.Size = UDim2.new(1, 0, 0, 20)
        distLabel.Position = UDim2.new(0, 0, 1, 5)
        distLabel.BackgroundTransparency = 1
        distLabel.Text = ""
        distLabel.TextColor3 = Color3.new(1, 1, 1)
        distLabel.TextSize = 12
        distLabel.Parent = esp
        distLabel.Name = "DistanceLabel"
    end
    
    ESPObjects[target] = {
        GUI = esp,
        Root = root,
        Target = target
    }
end

function ESP:Update()
    if not Config.ESPEnabled then
        for _, obj in pairs(ESPObjects) do
            pcall(function() obj.GUI:Destroy() end)
        end
        ESPObjects = {}
        return
    end
    
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= Player and player.Character then
            self:CreateBox(player)
        end
    end
    
    -- Update distance labels
    local playerRoot = Player.Character and 
                      (Player.Character:FindFirstChild("HumanoidRootPart") or 
                       Player.Character:FindFirstChild("Torso") or 
                       Player.Character:FindFirstChild("UpperTorso"))
    
    if playerRoot then
        for _, esp in pairs(ESPObjects) do
            local distLabel = esp.GUI:FindFirstChild("DistanceLabel")
            if distLabel then
                local distance = (esp.Root.Position - playerRoot.Position).Magnitude
                distLabel.Text = math.floor(distance) .. " studs"
            end
        end
    end
end

-- ============================================
-- ANTI-KICK
-- ============================================
local AntiKick = {}

function AntiKick:Run()
    if not Config.AntiKickEnabled then return end
    
    -- Disable kick GUI
    local coreGui = CoreGui
    for _, child in ipairs(coreGui:GetChildren()) do
        if child.Name:lower():find("kick") then
            child.Enabled = false
            pcall(function() child:Destroy() end)
        end
    end
    
    -- Patch kick function
    local kick = game:GetService("CoreGui").Kick
    if kick then
        kick.Enabled = false
    end
    
    -- Prevent teleport
    pcall(function()
        local teleport = game:GetService("TeleportService")
        teleport.Teleport = function() end
    end)
    
    -- Reset kick timer
    local function resetKickTimer()
        local lplr = Players.LocalPlayer
        local character = lplr.Character
        if character then
            local humanoid = character:FindFirstChild("Humanoid")
            if humanoid then
                humanoid.Health = humanoid.Health
            end
        end
    end
    
    -- Keep alive
    local kickCheck = game:FindFirstChild("KickCheck")
    if kickCheck then
        kickCheck:Destroy()
    end
end

-- ============================================
-- PREMIUM MENU
-- ============================================
local Menu = {}

function Menu:Create()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "BrainRotPro"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = CoreGui
    
    -- Main frame
    local main = Instance.new("Frame")
    main.Size = UDim2.new(0, 450, 0, 500)
    main.Position = UDim2.new(0.5, -225, 0.5, -250)
    main.BackgroundColor3 = Color3.new(0.08, 0.08, 0.12)
    main.BackgroundTransparency = 0.05
    main.BorderSizePixel = 3
    main.BorderColor3 = Color3.new(0.8, 0, 0.3)
    main.Active = true
    main.Draggable = true
    main.Parent = screenGui
    
    -- Title
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 40)
    title.BackgroundTransparency = 1
    title.Text = "🧠 BRAINROT STEALER PRO"
    title.TextColor3 = Color3.new(1, 0.3, 0.3)
    title.TextSize = 24
    title.Font = Enum.Font.GothamBold
    title.Parent = main
    
    -- Subtitle
    local sub = Instance.new("TextLabel")
    sub.Size = UDim2.new(1, 0, 0, 20)
    sub.Position = UDim2.new(0, 0, 0, 40)
    sub.BackgroundTransparency = 1
    sub.Text = "Xenon v4.0 | Key: XENON-BRAINROT-2026"
    sub.TextColor3 = Color3.new(0.5, 0.5, 0.5)
    sub.TextSize = 12
    sub.Parent = main
    
    -- Tab buttons
    local tabs = {"Steal", "Combat", "ESP", "Settings"}
    local tabButtons = {}
    local currentTab = "Steal"
    
    for i, name in ipairs(tabs) do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0.25, -2, 0, 30)
        btn.Position = UDim2.new((i-1) * 0.25, 2, 0, 65)
        btn.BackgroundColor3 = Color3.new(0.15, 0.15, 0.2)
        btn.Text = name
        btn.TextColor3 = Color3.new(1, 1, 1)
        btn.TextSize = 13
        btn.Font = Enum.Font.GothamBold
        btn.Parent = main
        
        btn.MouseButton1Click:Connect(function()
            currentTab = name
            for _, b in ipairs(tabButtons) do
                b.BackgroundColor3 = Color3.new(0.15, 0.15, 0.2)
            end
            btn.BackgroundColor3 = Color3.new(0.6, 0, 0.2)
            Menu:UpdateTab(name)
        end)
        
        table.insert(tabButtons, btn)
    end
    
    -- Tab container
    local tabContainer = Instance.new("Frame")
    tabContainer.Size = UDim2.new(1, -20, 1, -120)
    tabContainer.Position = UDim2.new(0, 10, 0, 100)
    tabContainer.BackgroundTransparency = 1
    tabContainer.Parent = main
    
    -- Store controls
    Menu.Controls = {}
    Menu.TabContainer = tabContainer
    Menu.ScreenGui = screenGui
    Menu.Main = main
    
    -- Initial tab
    Menu:UpdateTab("Steal")
    
    -- Close button
    local close = Instance.new("TextButton")
    close.Size = UDim2.new(0, 30, 0, 30)
    close.Position = UDim2.new(1, -35, 0, 5)
    close.BackgroundColor3 = Color3.new(0.8, 0, 0)
    close.Text = "X"
    close.TextColor3 = Color3.new(1, 1, 1)
    close.TextSize = 18
    close.Font = Enum.Font.GothamBold
    close.Parent = main
    
    close.MouseButton1Click:Connect(function()
        screenGui.Enabled = not screenGui.Enabled
    end)
    
    -- Toggle key (Insert)
    local input = game:GetService("UserInputService")
    input.InputBegan:Connect(function(key, processed)
        if not processed and key.KeyCode == Enum.KeyCode.Insert then
            screenGui.Enabled = not screenGui.Enabled
        end
    end)
    
    return screenGui
end

function Menu:UpdateTab(tab)
    local container = self.TabContainer
    for _, child in ipairs(container:GetChildren()) do
        child:Destroy()
    end
    
    if tab == "Steal" then
        self:BuildStealTab(container)
    elseif tab == "Combat" then
        self:BuildCombatTab(container)
    elseif tab == "ESP" then
        self:BuildESPTab(container)
    elseif tab == "Settings" then
        self:BuildSettingsTab(container)
    end
end

function Menu:CreateToggle(parent, label, configKey, y)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 30)
    frame.Position = UDim2.new(0, 0, 0, y)
    frame.BackgroundTransparency = 1
    frame.Parent = parent
    
    local labelText = Instance.new("TextLabel")
    labelText.Size = UDim2.new(0.7, 0, 1, 0)
    labelText.Position = UDim2.new(0, 0, 0, 0)
    labelText.BackgroundTransparency = 1
    labelText.Text = label
    labelText.TextColor3 = Color3.new(1, 1, 1)
    labelText.TextSize = 14
    labelText.TextXAlignment = Enum.TextXAlignment.Left
    labelText.Parent = frame
    
    local toggle = Instance.new("TextButton")
    toggle.Size = UDim2.new(0, 40, 0, 25)
    toggle.Position = UDim2.new(0.85, 0, 0, 2.5)
    toggle.BackgroundColor3 = Config[configKey] and Color3.new(0, 0.8, 0) or Color3.new(0.3, 0.3, 0.3)
    toggle.Text = Config[configKey] and "ON" or "OFF"
    toggle.TextColor3 = Color3.new(1, 1, 1)
    toggle.TextSize = 12
    toggle.Font = Enum.Font.GothamBold
    toggle.Parent = frame
    
    toggle.MouseButton1Click:Connect(function()
        Config[configKey] = not Config[configKey]
        toggle.BackgroundColor3 = Config[configKey] and Color3.new(0, 0.8, 0) or Color3.new(0.3, 0.3, 0.3)
        toggle.Text = Config[configKey] and "ON" or "OFF"
    end)
    
    return toggle
end

function Menu:CreateSlider(parent, label, configKey, min, max, y)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 40)
    frame.Position = UDim2.new(0, 0, 0, y)
    frame.BackgroundTransparency = 1
    frame.Parent = parent
    
    local labelText = Instance.new("TextLabel")
    labelText.Size = UDim2.new(0.6, 0, 0, 20)
    labelText.Position = UDim2.new(0, 0, 0, 0)
    labelText.BackgroundTransparency = 1
    labelText.Text = label .. " (" .. tostring(Config[configKey]) .. ")"
    labelText.TextColor3 = Color3.new(1, 1, 1)
    labelText.TextSize = 13
    labelText.TextXAlignment = Enum.TextXAlignment.Left
    labelText.Parent = frame
    labelText.Name = "Label"
    
    local slider = Instance.new("Frame")
    slider.Size = UDim2.new(0.8, 0, 0, 10)
    slider.Position = UDim2.new(0, 0, 0, 25)
    slider.BackgroundColor3 = Color3.new(0.2, 0.2, 0.3)
    slider.Parent = frame
    
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((Config[configKey] - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.new(0.8, 0, 0.3)
    fill.Parent = slider
    
    local drag = Instance.new("TextButton")
    drag.Size = UDim2.new(0, 15, 1.5, 0)
    drag.Position = UDim2.new((Config[configKey] - min) / (max - min), -7.5, -0.25, 0)
    drag.BackgroundColor3 = Color3.new(1, 1, 1)
    drag.Text = ""
    drag.Parent = slider
    
    local dragging = false
    drag.MouseButton1Down:Connect(function()
        dragging = true
    end)
    game:GetService("UserInputService").InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    
    slider.MouseMove:Connect(function(x)
        if dragging then
            local width = slider.AbsoluteSize.X
            local pos = math.clamp((x.X - slider.AbsolutePosition.X) / width, 0, 1)
            local value = min + pos * (max - min)
            Config[configKey] = math.floor(value)
            fill.Size = UDim2.new(pos, 0, 1, 0)
            drag.Position = UDim2.new(pos, -7.5, -0.25, 0)
            labelText.Text = label .. " (" .. tostring(Config[configKey]) .. ")"
        end
    end)
    
    return slider
end

function Menu:BuildStealTab(parent)
    self:CreateToggle(parent, "Auto Steal", "AutoSteal", 0)
    self:CreateSlider(parent, "Steal Interval (s)", "StealInterval", 0.1, 2, 40)
    self:CreateSlider(parent, "Max Items", "MaxStealPerRun", 50, 1000, 90)
    
    local webhookBtn = Instance.new("TextButton")
    webhookBtn.Size = UDim2.new(0.8, 0, 0, 30)
    webhookBtn.Position = UDim2.new(0.1, 0, 0, 140)
    webhookBtn.BackgroundColor3 = Color3.new(0.2, 0.2, 0.3)
    webhookBtn.Text = "Set Webhook URL"
    webhookBtn.TextColor3 = Color3.new(1, 1, 1)
    webhookBtn.TextSize = 13
    webhookBtn.Font = Enum.Font.GothamMedium
    webhookBtn.Parent = parent
    
    webhookBtn.MouseButton1Click:Connect(function()
        local input = game:GetService("UserInputService")
        -- Simple prompt (in Roblox, use TextBox)
        Config.Webhook = "https://discord.com/api/webhooks/..."
    end)
    
    local stealNow = Instance.new("TextButton")
    stealNow.Size = UDim2.new(0.8, 0, 0, 40)
    stealNow.Position = UDim2.new(0.1, 0, 0, 180)
    stealNow.BackgroundColor3 = Color3.new(0.8, 0, 0)
    stealNow.Text = "🔥 STEAL NOW!"
    stealNow.TextColor3 = Color3.new(1, 1, 1)
    stealNow.TextSize = 18
    stealNow.Font = Enum.Font.GothamBold
    stealNow.Parent = parent
    
    local stealCount = Instance.new("TextLabel")
    stealCount.Size = UDim2.new(1, 0, 0, 30)
    stealCount.Position = UDim2.new(0, 0, 0, 230)
    stealCount.BackgroundTransparency = 1
    stealCount.Text = "Items Stolen: 0"
    stealCount.TextColor3 = Color3.new(1, 1, 1)
    stealCount.TextSize = 14
    stealCount.Parent = parent
    stealCount.Name = "CountLabel"
    
    stealNow.MouseButton1Click:Connect(function()
        local data = BrainRotStealer:Steal()
        stealCount.Text = "Items Stolen: " .. #data
    end)
end

function Menu:BuildCombatTab(parent)
    self:CreateToggle(parent, "Kill Aura", "KillAuraEnabled", 0)
    self:CreateToggle(parent, "Team Check", "KillAuraTeamCheck", 40)
    self:CreateToggle(parent, "Visible Check", "KillAuraVisibleCheck", 80)
    self:CreateSlider(parent, "Range", "KillAuraRange", 10, 200, 120)
    self:CreateSlider(parent, "Damage", "KillAuraDamage", 10, 9999, 170)
    self:CreateSlider(parent, "Delay (s)", "KillAuraDelay", 0.05, 1, 220)
    
    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, 0, 0, 30)
    status.Position = UDim2.new(0, 0, 0, 270)
    status.BackgroundTransparency = 1
    status.Text = "Status: " .. (Config.KillAuraEnabled and "⚔️ ACTIVE" or "⏸️ DISABLED")
    status.TextColor3 = Config.KillAuraEnabled and Color3.new(0, 1, 0) or Color3.new(0.5, 0.5, 0.5)
    status.TextSize = 14
    status.Font = Enum.Font.GothamBold
    status.Parent = parent
    status.Name = "StatusLabel"
end

function Menu:BuildESPTab(parent)
    self:CreateToggle(parent, "ESP Enabled", "ESPEnabled", 0)
    self:CreateToggle(parent, "Show Names", "ESPShowName", 40)
    self:CreateToggle(parent, "Show Health", "ESPShowHealth", 80)
    self:CreateToggle(parent, "Show Distance", "ESPShowDistance", 120)
    self:CreateToggle(parent, "Team Color", "ESPTeamColor", 160)
end

function Menu:BuildSettingsTab(parent)
    self:CreateToggle(parent, "Anti-Kick", "AntiKickEnabled", 0)
    self:CreateToggle(parent, "Stealth Mode", "StealthMode", 40)
    self:CreateToggle(parent, "Auto Join", "AutoJoin", 80)
    
    local keyLabel = Instance.new("TextLabel")
    keyLabel.Size = UDim2.new(1, 0, 0, 30)
    keyLabel.Position = UDim2.new(0, 0, 0, 130)
    keyLabel.BackgroundTransparency = 1
    keyLabel.Text = "Key: XENON-BRAINROT-2026"
    keyLabel.TextColor3 = Color3.new(0.8, 0.8, 0.8)
    keyLabel.TextSize = 14
    keyLabel.TextXAlignment = Enum.TextXAlignment.Left
    keyLabel.Parent = parent
    
    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, 0, 0, 30)
    status.Position = UDim2.new(0, 0, 0, 170)
    status.BackgroundTransparency = 1
    status.Text = "Status: 🟢 ACTIVE"
    status.TextColor3 = Color3.new(0, 1, 0)
    status.TextSize = 14
    status.Parent = parent
end

-- ============================================
-- MAIN LOOP
-- ============================================
local function MainLoop()
    -- Run Kill Aura
    KillAura:Run()
    
    -- Update ESP
    ESP:Update()
    
    -- Run Anti-Kick
    AntiKick:Run()
    
    -- Auto Steal
    if Config.AutoSteal then
        pcall(function()
            BrainRotStealer:Steal()
        end)
    end
end

-- ============================================
-- INIT
-- ============================================
function Init()
    -- Create menu
    Menu:Create()
    
    -- Start loop
    local lastUpdate = 0
    RunService.Heartbeat:Connect(function(delta)
        lastUpdate = lastUpdate + delta
        if lastUpdate >= Config.StealInterval then
            MainLoop()
            lastUpdate = 0
        end
    end)
    
    -- Auto steal toggle integration
    Config.AutoSteal = false
    
    print("🧠 BrainRot Stealer Pro v4.0")
    print("🔑 Key: XENON-BRAINROT-2026")
    print("📌 Press Insert to toggle menu")
end

-- Execute
Init()

return {
    Config = Config,
    Stealer = BrainRotStealer,
    KillAura = KillAura,
    ESP = ESP,
    AntiKick = AntiKick,
    Menu = Menu
}
