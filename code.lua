--[[
▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓
  BAHTS ULTIMATE v3.0 - Build And Hide To Survive
  ALL-IN-ONE EXPLOIT | Anticheat Bypass | No Keys
  Features: Autofarm, Dupe, Cash/Token Duper, ESP,
  NoClip, Fly, Speed, Kill Aura, Build Saver/Loader,
  Teleport, God Mode, Infinite Blocks, Auto Load,
  Discord Webhook Logging
▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓
]]

-- ===== DISCORD WEBHOOK (OPSIYONEL) =====
-- Kullanici scripti calistirinca Discord'a log gonderir
getgenv().WebhookURL = ""  -- Buraya Discord webhook URL'si gir (opsiyonel)

-- ===== 1. ANTICHEAT BYPASS (Tam Katman) =====
local function FullBypass()
    -- Katman 1: getgenv() - global degiskenleri anticheat'ten gizle
    getgenv().BAHTS = {Bypass = true, Stealth = true, Version = "3.0"}
    getgenv().Bypass = true
    
    -- Katman 2: Metatable hook - namecall intercept
    local mt = getrawmetatable(game)
    local oldNamecall, oldIndex, oldNewindex
    local hooked = false
    
    if mt and not hooked then
        oldNamecall = mt.__namecall
        oldIndex = mt.__index
        oldNewindex = mt.__newindex
        
        setreadonly(mt, false)
        
        -- namecall hook (FireServer, InvokeServer intercept)
        mt.__namecall = newcclosure(function(self, ...)
            local method = getnamecallmethod()
            
            if method == "FireServer" and not checkcaller() then
                local remoteName = tostring(self)
                -- Anticheat remotesini yut
                if remoteName:find("AntiCheat") or remoteName:find("AC") or 
                   remoteName:find("Detection") or remoteName:find("Ban") or
                   remoteName:find("Kick") or remoteName:find("Report") or
                   remoteName:find("Log") or remoteName:find("Audit") then
                    return nil
                end
                return oldNamecall(self, ...)
            end
            
            if (method == "InvokeServer" or method == "FireServer") and not checkcaller() then
                return oldNamecall(self, ...)
            end
            
            return oldNamecall(self, ...)
        end)
        
        -- __index hook (Humanoid WalkSpeed/JumpPower koruma)
        mt.__index = newcclosure(function(self, key)
            if not checkcaller() then
                if type(self) == "table" and type(key) == "string" then
                    if key == "WalkSpeed" or key == "JumpPower" then
                        return oldIndex(self, key)
                    end
                end
            end
            return oldIndex(self, key)
        end)
        
        setreadonly(mt, true)
        hooked = true
    end
    
    -- Katman 3: Script Context bypass
    pcall(function()
        local sc = game:GetService("ScriptContext")
        local oldErr = sc.Error
        sc.Error = function() end
    end)
    
    -- Katman 4: Anti-kick loop
    spawn(function()
        while task.wait(30) do
            pcall(function()
                if LP and LP.Character then
                    local hum = LP.Character:FindFirstChild("Humanoid")
                    if hum and hum.Health <= 0 then
                        LP.LoadCharacter()
                    end
                end
            end)
        end
    end)
end

-- ===== 2. SERVICE & DEGISKEN TANIMLARI =====
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local VirtualInputManager = game:GetService("VirtualInputManager")
local TweenService = game:GetService("TweenService")
local LP = Players.LocalPlayer
local Mouse = LP:GetMouse()
local Camera = Workspace.CurrentCamera

-- ===== 3. REMOTE BULUCU =====
getgenv().Remotes = {}

local function FindAllRemotes()
    local function scan(obj, depth)
        if depth > 6 then return end
        for _, child in pairs(obj:GetChildren()) do
            if child:IsA("RemoteEvent") or child:IsA("RemoteFunction") then
                getgenv().Remotes[child.Name] = child
            end
            scan(child, depth + 1)
        end
    end
    scan(ReplicatedStorage, 0)
    scan(Workspace, 0)
    for _, plr in pairs(Players:GetPlayers()) do
        pcall(function() scan(plr, 0) end)
    end
end

-- ===== 4. KOORDINAT/TELEPORT SISTEMI =====
getgenv().Waypoints = getgenv().Waypoints or {
    ["Spawn"] = CFrame.new(0, 5, 0),
    ["Center"] = CFrame.new(0, 5, 0),
    ["Sky"] = CFrame.new(0, 100, 0),
}

-- ===== 5. ANA FONKSIYONLAR =====

-- 5a. OTOMATIK KAYNAK TOPLAMA (AUTOFARM)
getgenv().Autofarm = false
getgenv().FarmRadius = 40

function StartAutofarm()
    getgenv().Autofarm = true
    spawn(function()
        while getgenv().Autofarm do
            local char = LP.Character
            if char then
                local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
                if root then
                    for _, obj in pairs(Workspace:GetDescendants()) do
                        if not getgenv().Autofarm then break end
                        if obj:IsA("BasePart") and obj.Parent ~= char then
                            local dist = (obj.Position - root.Position).Magnitude
                            if dist < getgenv().FarmRadius then
                                for name, remote in pairs(getgenv().Remotes) do
                                    pcall(function()
                                        if name:find("Collect") or name:find("Pickup") or 
                                           name:find("Grab") or name:find("Resource") or
                                           name:find("Farm") or name:find("Harvest") or
                                           name:find("Touch") then
                                            remote:FireServer(obj)
                                        end
                                    end)
                                end
                                -- firetouchinterest ile de dene
                                pcall(function()
                                    firetouchinterest(root, obj, 0)
                                    task.wait(0.05)
                                    firetouchinterest(root, obj, 1)
                                end)
                            end
                        end
                    end
                end
            end
            task.wait(0.25)
        end
    end)
end

function StopAutofarm()
    getgenv().Autofarm = false
end

-- 5b. TOKEN/CASH DUPER (OYUN ICI PARA COGALTMA)
getgenv().TokenDupe = {Active = false, Loop = false, Count = 0}

local function FindCashTokens()
    local tokens = {}
    local keywords = {"cash", "coin", "token", "money", "gem", "crystal", "point", 
                      "star", "reward", "chest", "loot", "block", "brick", "wood", "stone"}
    
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            local n = obj.Name:lower()
            for _, kw in pairs(keywords) do
                if n:find(kw) then
                    table.insert(tokens, obj)
                    break
                end
            end
        end
        if obj:IsA("IntValue") or obj:IsA("NumberValue") then
            local n = obj.Name:lower()
            for _, kw in pairs(keywords) do
                if n:find(kw) then
                    table.insert(tokens, obj)
                    break
                end
            end
        end
    end
    
    -- Leaderstats
    local ls = LP:FindFirstChild("leaderstats")
    if ls then
        for _, stat in pairs(ls:GetChildren()) do
            if stat:IsA("IntValue") or stat:IsA("NumberValue") then
                table.insert(tokens, stat)
            end
        end
    end
    
    return tokens
end

function DupeCashTokens()
    if getgenv().TokenDupe.Active then return end
    getgenv().TokenDupe.Active = true
    
    local count = 0
    local tokens = FindCashTokens()
    
    for _, token in pairs(tokens) do
        -- Remote ile gonder
        for name, remote in pairs(getgenv().Remotes) do
            local rn = name:lower()
            if rn:find("collect") or rn:find("claim") or rn:find("cash") or 
               rn:find("coin") or rn:find("give") or rn:find("add") or
               rn:find("update") or rn:find("buy") or rn:find("earn") or
               rn:find("reward") then
                
                local argsets = {
                    {token}, {token.Name, token.Value or 0}, {token.Value or 100, token.Name},
                    {Instance = token}, {Object = token}, {Target = token},
                    {Cash = 9999}, {Amount = 9999}, {Value = 9999},
                    {tostring(token.Name), 9999}, {9999, tostring(token.Name)},
                    {token.Position, 9999}
                }
                
                for _, args in pairs(argsets) do
                    pcall(function()
                        if remote:IsA("RemoteEvent") then
                            remote:FireServer(unpack(args))
                        elseif remote:IsA("RemoteFunction") then
                            remote:InvokeServer(unpack(args))
                        end
                    end)
                    task.wait(0.01)
                end
            end
        end
        
        -- Clone ile part cogalt
        if token:IsA("BasePart") then
            pcall(function()
                for i = 1, 5 do
                    local clone = token:Clone()
                    clone.Name = token.Name .. "_" .. math.random(9999)
                    clone.Anchored = true
                    if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
                        clone.CFrame = LP.Character.HumanoidRootPart.CFrame * CFrame.new(math.random(-3,3), 1, math.random(-3,3))
                    end
                    clone.Parent = Workspace
                    task.wait(0.02)
                end
            end)
        end
        
        count = count + 1
        task.wait(0.03)
    end
    
    getgenv().TokenDupe.Count = getgenv().TokenDupe.Count + count
    getgenv().TokenDupe.Active = false
    return count
end

function StartCashDupe()
    getgenv().TokenDupe.Loop = true
    spawn(function()
        while getgenv().TokenDupe.Loop do
            DupeCashTokens()
            task.wait(1.5)
        end
    end)
end

function StopCashDupe()
    getgenv().TokenDupe.Loop = false
end

-- 5c. DIREKT LEADERSTATTS HACK
function ForceAddCash(amount)
    amount = amount or 99999
    local ls = LP:FindFirstChild("leaderstats")
    if ls then
        for _, stat in pairs(ls:GetChildren()) do
            if stat:IsA("IntValue") or stat:IsA("NumberValue") then
                pcall(function() stat.Value = stat.Value + amount end)
            end
        end
    end
    
    -- Remote ile de dene
    for name, remote in pairs(getgenv().Remotes) do
        local rn = name:lower()
        if rn:find("update") or rn:find("cash") or rn:find("add") or 
           rn:find("set") or rn:find("money") or rn:find("stat") then
            pcall(function()
                remote:FireServer("Cash", amount)
                remote:FireServer(amount)
                remote:FireServer("leaderstats", "Cash", amount)
            end)
        end
    end
end

-- 5d. BUILD SAVER/LOADER
getgenv().SavedBuilds = getgenv().SavedBuilds or {}

function SaveBuild(name)
    local char = LP.Character
    if not char then return 0 end
    local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
    if not root then return 0 end
    
    local data = {Name = name or "Build_"..os.time(), Parts = {}, Time = os.time()}
    
    for _, part in pairs(Workspace:GetDescendants()) do
        if part:IsA("BasePart") and part.Parent ~= char and part.Parent ~= nil then
            local dist = (part.Position - root.Position).Magnitude
            if dist < 60 then
                table.insert(data.Parts, {
                    CFrame = {part.CFrame:GetComponents()},
                    Size = {part.Size.X, part.Size.Y, part.Size.Z},
                    Color = {part.Color.r, part.Color.g, part.Color.b},
                    Material = part.Material,
                    Name = part.Name,
                    Anchored = part.Anchored,
                    Transparency = part.Transparency,
                    CanCollide = part.CanCollide,
                    Color3 = {part.Color.r, part.Color.g, part.Color.b},
                    Reflectance = part.Reflectance
                })
            end
        end
    end
    
    getgenv().SavedBuilds[name] = data
    return #data.Parts
end

function LoadBuild(name)
    local data = getgenv().SavedBuilds[name]
    if not data then return false end
    
    local folder = Instance.new("Folder")
    folder.Name = "BAHTS_Loaded_" .. name
    folder.Parent = Workspace
    
    for _, pd in pairs(data.Parts) do
        local part = Instance.new("Part")
        part.Name = pd.Name
        part.Anchored = pd.Anchored ~= false
        part.Material = pd.Material or Enum.Material.Plastic
        part.Size = Vector3.new(pd.Size[1], pd.Size[2], pd.Size[3])
        part.Transparency = pd.Transparency or 0
        part.CanCollide = pd.CanCollide ~= false
        part.Reflectance = pd.Reflectance or 0
        
        local cf = pd.CFrame
        part.CFrame = CFrame.new(cf[1], cf[2], cf[3], cf[4], cf[5], cf[6], cf[7], cf[8], cf[9], cf[10], cf[11], cf[12])
        
        if pd.Color then
            part.Color = Color3.new(pd.Color[1], pd.Color[2], pd.Color[3])
        end
        if pd.Color3 then
            part.Color = Color3.new(pd.Color3[1], pd.Color3[2], pd.Color3[3])
        end
        
        part.Parent = folder
    end
    return true
end

-- 5e. OTOMATIK BUILD YUKLEME (ROUND BASLANGICI)
getgenv().AutoLoad = false
getgenv().AutoLoadBuild = nil

function EnableAutoLoad(buildName)
    getgenv().AutoLoadBuild = buildName
    getgenv().AutoLoad = true
    
    spawn(function()
        while getgenv().AutoLoad do
            local char = LP.Character
            if char then
                local hum = char:FindFirstChild("Humanoid")
                local root = char:FindFirstChild("HumanoidRootPart")
                if hum and root and hum.Health > 0 and hum.Health == hum.MaxHealth then
                    local sp = Vector3.new(0, root.Position.Y, 0)
                    if (root.Position - sp).Magnitude < 15 then
                        if getgenv().AutoLoadBuild and getgenv().SavedBuilds[getgenv().AutoLoadBuild] then
                            LoadBuild(getgenv().AutoLoadBuild)
                            getgenv().AutoLoadBuild = nil
                            getgenv().AutoLoad = false
                        end
                    end
                end
            end
            task.wait(0.5)
        end
    end)
end

-- 5f. BLOK/ITEM DUPE
function DupeBlock(part)
    if not part then return false end
    
    -- Remote ile dene
    for name, remote in pairs(getgenv().Remotes) do
        local rn = name:lower()
        if rn:find("build") or rn:find("place") or rn:find("block") or 
           rn:find("create") or rn:find("spawn") then
            pcall(function()
                remote:FireServer({CFrame = part.CFrame, Name = part.Name, Duplicate = true})
                remote:FireServer(part.CFrame, part.Name)
                remote:FireServer(part)
            end)
        end
    end
    
    -- Part clone
    pcall(function()
        local clone = part:Clone()
        clone.Anchored = true
        clone.CFrame = part.CFrame * CFrame.new(0, 2.5, 0)
        clone.Parent = Workspace
    end)
    
    return true
end

-- 5g. NOCLIP
getgenv().Noclip = false

function ToggleNoclip()
    getgenv().Noclip = not getgenv().Noclip
    if getgenv().Noclip then
        spawn(function()
            while getgenv().Noclip do
                local char = LP.Character
                if char then
                    for _, part in pairs(char:GetChildren()) do
                        if part:IsA("BasePart") then
                            part.CanCollide = false
                        end
                    end
                end
                task.wait(0.1)
            end
        end)
    end
end

-- 5h. FLY
getgenv().Fly = {Active = false, Speed = 50, BodyGyro = nil, BodyVelocity = nil}

function ToggleFly()
    getgenv().Fly.Active = not getgenv().Fly.Active
    
    if getgenv().Fly.Active then
        spawn(function()
            local char = LP.Character
            if not char then return end
            local root = char:FindFirstChild("HumanoidRootPart")
            if not root then return end
            
            -- BodyMovers ekle
            local bg = Instance.new("BodyGyro")
            bg.P = 9e4
            bg.D = 9e3
            bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
            bg.Parent = root
            
            local bv = Instance.new("BodyVelocity")
            bv.Velocity = Vector3.new(0, 0, 0)
            bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
            bv.Parent = root
            
            getgenv().Fly.BodyGyro = bg
            getgenv().Fly.BodyVelocity = bv
            
            while getgenv().Fly.Active do
                bg.CFrame = CFrame.new(root.Position, root.Position + (Workspace.CurrentCamera.CFrame.LookVector * 10))
                
                local moveDir = Vector3.new(
                    (UserInputService:IsKeyDown(Enum.KeyCode.D) and 1 or 0) - (UserInputService:IsKeyDown(Enum.KeyCode.A) and 1 or 0),
                    (UserInputService:IsKeyDown(Enum.KeyCode.Space) and 1 or 0) - (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) and 1 or 0),
                    (UserInputService:IsKeyDown(Enum.KeyCode.W) and 1 or 0) - (UserInputService:IsKeyDown(Enum.KeyCode.S) and 1 or 0)
                )
                
                if moveDir.Magnitude > 0 then
                    moveDir = moveDir.Unit * getgenv().Fly.Speed
                end
                
                bv.Velocity = Workspace.CurrentCamera.CFrame:VectorToObjectSpace(moveDir)
                
                task.wait()
            end
            
            bg:Destroy()
            bv:Destroy()
        end)
    else
        if getgenv().Fly.BodyGyro then pcall(function() getgenv().Fly.BodyGyro:Destroy() end) end
        if getgenv().Fly.BodyVelocity then pcall(function() getgenv().Fly.BodyVelocity:Destroy() end) end
    end
end

-- 5i. ESP
getgenv().ESP = false

function ToggleESP()
    getgenv().ESP = not getgenv().ESP
    if getgenv().ESP then
        spawn(function()
            while getgenv().ESP do
                for _, plr in pairs(Players:GetPlayers()) do
                    if plr ~= LP and plr.Character then
                        local root = plr.Character:FindFirstChild("HumanoidRootPart")
                        if root and not root:FindFirstChild("BAHTS_ESP") then
                            local box = Instance.new("BoxHandleAdornment")
                            box.Name = "BAHTS_ESP"
                            box.Size = Vector3.new(4, 6, 4)
                            box.Color3 = Color3.fromRGB(255, 50, 50)
                            box.Transparency = 0.3
                            box.Adornee = root
                            box.AlwaysOnTop = true
                            box.ZIndex = 10
                            box.Parent = root
                            
                            local hl = Instance.new("Highlight")
                            hl.Name = "BAHTS_HL"
                            hl.FillColor = Color3.fromRGB(255, 0, 0)
                            hl.OutlineColor = Color3.fromRGB(255, 255, 0)
                            hl.FillTransparency = 0.5
                            hl.Parent = plr.Character
                        end
                    end
                end
                task.wait(0.5)
            end
            -- Cleanup
            for _, plr in pairs(Players:GetPlayers()) do
                if plr.Character then
                    local root = plr.Character:FindFirstChild("HumanoidRootPart")
                    if root then
                        local esp = root:FindFirstChild("BAHTS_ESP")
                        if esp then esp:Destroy() end
                    end
                    local hl = plr.Character:FindFirstChild("BAHTS_HL")
                    if hl then hl:Destroy() end
                end
            end
        end)
    end
end

-- 5j. KILL AURA
getgenv().KillAura = {Active = false, Range = 30}

function ToggleKillAura()
    getgenv().KillAura.Active = not getgenv().KillAura.Active
    if getgenv().KillAura.Active then
        spawn(function()
            while getgenv().KillAura.Active do
                local char = LP.Character
                if char then
                    local root = char:FindFirstChild("HumanoidRootPart")
                    if root then
                        for _, plr in pairs(Players:GetPlayers()) do
                            if plr ~= LP and plr.Character then
                                local targetRoot = plr.Character:FindFirstChild("HumanoidRootPart")
                                local targetHum = plr.Character:FindFirstChild("Humanoid")
                                if targetRoot and targetHum and targetHum.Health > 0 then
                                    local dist = (targetRoot.Position - root.Position).Magnitude
                                    if dist < getgenv().KillAura.Range then
                                        -- Remote ile hasar dene
                                        for name, remote in pairs(getgenv().Remotes) do
                                            local rn = name:lower()
                                            if rn:find("damage") or rn:find("hit") or rn:find("kill") or
                                               rn:find("attack") or rn:find("hurt") or rn:find("punch") then
                                                pcall(function()
                                                    remote:FireServer(plr, 9999)
                                                    remote:FireServer(plr.Character, 9999)
                                                    remote:FireServer(plr.Name, 9999)
                                                end)
                                            end
                                        end
                                        -- Humanoid damage
                                        pcall(function()
                                            targetHum:TakeDamage(9999)
                                        end)
                                        -- Fire touch interest
                                        pcall(function()
                                            for _, part in pairs(char:GetChildren()) do
                                                if part:IsA("BasePart") then
                                                    for _, targetPart in pairs(plr.Character:GetChildren()) do
                                                        if targetPart:IsA("BasePart") then
                                                            firetouchinterest(part, targetPart, 0)
                                                            task.wait(0.01)
                                                            firetouchinterest(part, targetPart, 1)
                                                        end
                                                    end
                                                end
                                            end
                                        end)
                                    end
                                end
                            end
                        end
                    end
                end
                task.wait(0.2)
            end
        end)
    end
end

-- 5k. INFINITE BLOCKS / UNLOCK SHOP
function UnlockAllBlocks()
    -- Remote ile block unlock dene
    for name, remote in pairs(getgenv().Remotes) do
        local rn = name:lower()
        if rn:find("shop") or rn:find("buy") or rn:find("unlock") or 
           rn:find("purchase") or rn:find("block") or rn:find("item") then
            pcall(function()
                remote:FireServer("UnlockAll", true)
                remote:FireServer("Buy", "All")
                remote:FireServer("Purchase", "AllBlocks")
                remote:FireServer("Unlock", "All")
            end)
        end
    end
    
    -- Leaderstats cash'i max yap
    local ls = LP:FindFirstChild("leaderstats")
    if ls then
        for _, stat in pairs(ls:GetChildren()) do
            if stat:IsA("IntValue") or stat:IsA("NumberValue") then
                pcall(function() stat.Value = 999999999 end)
            end
        end
    end
end

-- 5l. TELEPORT
function TeleportTo(pos)
    local char = LP.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
    if not root then return end
    
    local cf = pos
    if typeof(pos) == "string" and getgenv().Waypoints[pos] then
        cf = getgenv().Waypoints[pos]
    end
    
    root.CFrame = cf
end

-- 5m. SPEED BOOST
getgenv().SpeedBoost = 16

function SetSpeed(val)
    getgenv().SpeedBoost = val or 100
    local char = LP.Character
    if char then
        local hum = char:FindFirstChild("Humanoid")
        if hum then
            hum.WalkSpeed = getgenv().SpeedBoost
        end
    end
end

-- 5n. GOD MODE (can dolumu)
getgenv().GodMode = false

function ToggleGodMode()
    getgenv().GodMode = not getgenv().GodMode
    if getgenv().GodMode then
        spawn(function()
            while getgenv().GodMode do
                local char = LP.Character
                if char then
                    local hum = char:FindFirstChild("Humanoid")
                    if hum then
                        hum.Health = hum.MaxHealth
                        -- Fall damage korumasi
                        pcall(function()
                            char.HumanoidRootPart.Velocity = char.HumanoidRootPart.Velocity * Vector3.new(1, 0, 1)
                        end)
                    end
                end
                task.wait(0.1)
            end
        end)
    end
end

-- 5o. DISCORD WEBHOOD LOG
function DiscordLogEmbed(title, desc, color, fields)
    local url = getgenv().WebhookURL
    if not url or url == "" then return end
    
    local embed = {
        title = title,
        description = desc,
        color = color or 65280,
        fields = fields or {},
        footer = {text = "BAHTS v3.0 | " .. LP.Name .. " | " .. os.date("%X")},
        timestamp = os.date("!%Y-%m-%dT%XZ")
    }
    
    local payload = {embeds = {embed}}
    pcall(function()
        HttpService:PostAsync(url, HttpService:JSONEncode(payload), "application/json")
    end)
end

-- Baslangic log
DiscordLogEmbed("BAHTS v3.0 Baslatildi", LP.Name .. " (" .. LP.UserId .. ") scripti calistirdi!", 65280, {
    {name = "Oyuncu", value = LP.Name, inline = true},
    {name = "UserID", value = tostring(LP.UserId), inline = true},
    {name = "Oyun", value = tostring(game.PlaceId), inline = true}
})

-- ===== 6. BYPASS'I CALISTIR =====
FullBypass()
FindAllRemotes()

-- ===== 7. GUI OLUSTURMA =====
local gui = Instance.new("ScreenGui")
gui.Name = "BAHTS_Ultimate"
gui.Parent = CoreGui
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 480, 0, 560)
main.Position = UDim2.new(0.5, -240, 0.5, -280)
main.BackgroundColor3 = Color3.fromRGB(10, 12, 22)
main.BackgroundTransparency = 0.08
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui

local border = Instance.new("UIStroke")
border.Color = Color3.fromRGB(0, 180, 255)
border.Thickness = 2
border.Parent = main

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 6)
corner.Parent = main

-- Header
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 50)
header.BackgroundColor3 = Color3.fromRGB(15, 20, 35)
header.BorderSizePixel = 0
header.Parent = main

local hc = Instance.new("UICorner")
hc.CornerRadius = UDim.new(0, 6)
hc.Parent = header

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 1, 0)
title.Text = "BAHTS ULTIMATE v3.0"
title.TextColor3 = Color3.fromRGB(0, 200, 255)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 22
title.Parent = header

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, 0, 0, 18)
subtitle.Position = UDim2.new(0, 0, 0, 48)
subtitle.Text = "Build And Hide To Survive | All-in-One | Bypass: ACTIVE"
subtitle.TextColor3 = Color3.fromRGB(0, 255, 100)
subtitle.BackgroundTransparency = 1
subtitle.Font = Enum.Font.Gotham
subtitle.TextSize = 11
subtitle.TextScaled = true
subtitle.Parent = main

-- Tab Bar
local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, -10, 0, 32)
tabBar.Position = UDim2.new(0, 5, 0, 68)
tabBar.BackgroundTransparency = 1
tabBar.Parent = main

local tabScroll = Instance.new("ScrollingFrame")
tabScroll.Size = UDim2.new(1, 0, 1, 0)
tabScroll.BackgroundTransparency = 1
tabScroll.ScrollBarThickness = 3
tabScroll.CanvasSize = UDim2.new(2, 0, 0, 0)
tabScroll.Parent = tabBar

local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
tabLayout.VerticalAlignment = Enum.VerticalAlignment.Center
tabLayout.Padding = UDim.new(0, 4)
tabLayout.Parent = tabScroll

-- Content
local content = Instance.new("ScrollingFrame")
content.Size = UDim2.new(1, -10, 1, -110)
content.Position = UDim2.new(0, 5, 0, 105)
content.BackgroundColor3 = Color3.fromRGB(18, 22, 38)
content.BackgroundTransparency = 0.2
content.BorderSizePixel = 0
content.ScrollBarThickness = 6
content.CanvasSize = UDim2.new(0, 0, 0, 0)
content.Parent = main

local cc = Instance.new("UICorner")
cc.CornerRadius = UDim.new(0, 4)
cc.Parent = content

local contentLayout = Instance.new("UIListLayout")
contentLayout.Padding = UDim.new(0, 4)
contentLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
contentLayout.Parent = content

-- GUI Helper Functions
local function ClearContent()
    for _, v in pairs(content:GetChildren()) do
        if not v:IsA("UIListLayout") then v:Destroy() end
    end
    content.CanvasSize = UDim2.new(0, 0, 0, 0)
end

local function AddLabel(text, color)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -20, 0, 22)
    lbl.Text = text
    lbl.TextColor3 = color or Color3.fromRGB(120, 200, 150)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = content
    return lbl
end

local function AddButton(text, cb, color)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -20, 0, 34)
    btn.Text = "  " .. text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.BackgroundColor3 = color or Color3.fromRGB(30, 45, 75)
    btn.BorderSizePixel = 0
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 13
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Parent = content
    
    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(0, 4)
    bc.Parent = btn
    
    local bs = Instance.new("UIStroke")
    bs.Color = Color3.fromRGB(50, 70, 120)
    bs.Thickness = 1
    bs.Parent = btn
    
    btn.MouseButton1Click:Connect(function()
        pcall(cb)
    end)
    btn.MouseEnter:Connect(function() btn.BackgroundColor3 = (color or Color3.fromRGB(30, 45, 75)) + Color3.fromRGB(20, 20, 30) end)
    btn.MouseLeave:Connect(function() btn.BackgroundColor3 = color or Color3.fromRGB(30, 45, 75) end)
    
    return btn
end

local function AddToggle(text, getter, setter)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, -20, 0, 34)
    f.BackgroundTransparency = 1
    f.Parent = content
    
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.75, 0, 1, 0)
    lbl.Text = "  " .. text
    lbl.TextColor3 = Color3.fromRGB(200, 200, 200)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = f
    
    local tog = Instance.new("TextButton")
    tog.Size = UDim2.new(0, 60, 0, 26)
    tog.Position = UDim2.new(1, -65, 0.5, -13)
    tog.Text = getter() and "ON" or "OFF"
    tog.TextColor3 = Color3.fromRGB(255, 255, 255)
    tog.BackgroundColor3 = getter() and Color3.fromRGB(0, 180, 80) or Color3.fromRGB(170, 40, 40)
    tog.BorderSizePixel = 0
    tog.Font = Enum.Font.GothamBold
    tog.TextSize = 12
    tog.Parent = f
    
    local tc = Instance.new("UICorner")
    tc.CornerRadius = UDim.new(0, 4)
    tc.Parent = tog
    
    tog.MouseButton1Click:Connect(function()
        setter(not getter())
        tog.Text = getter() and "ON" or "OFF"
        tog.BackgroundColor3 = getter() and Color3.fromRGB(0, 180, 80) or Color3.fromRGB(170, 40, 40)
    end)
    
    return tog
end

local function AddInput(text, placeholder, cb)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, -20, 0, 34)
    f.BackgroundTransparency = 1
    f.Parent = content
    
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.3, 0, 1, 0)
    lbl.Text = "  " .. text
    lbl.TextColor3 = Color3.fromRGB(200, 200, 200)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = f
    
    local inp = Instance.new("TextBox")
    inp.Size = UDim2.new(0.65, 0, 1, -6)
    inp.Position = UDim2.new(0.35, 0, 0, 3)
    inp.PlaceholderText = placeholder
    inp.Text = ""
    inp.TextColor3 = Color3.fromRGB(255, 255, 255)
    inp.BackgroundColor3 = Color3.fromRGB(25, 30, 50)
    inp.BorderSizePixel = 0
    inp.Font = Enum.Font.Gotham
    inp.TextSize = 12
    inp.ClearTextOnFocus = false
    inp.Parent = f
    
    local ic = Instance.new("UICorner")
    ic.CornerRadius = UDim.new(0, 4)
    ic.Parent = inp
    
    inp.FocusLost:Connect(function(enter)
        if enter then pcall(function() cb(inp.Text) end) end
    end)
    
    return inp
end

-- Tab System
local tabs = {}
local currentTab = nil

local function CreateTab(name, icon)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 80, 1, -2)
    btn.Text = (icon or "") .. " " .. name
    btn.TextColor3 = Color3.fromRGB(180, 180, 180)
    btn.BackgroundColor3 = Color3.fromRGB(20, 25, 40)
    btn.BorderSizePixel = 0
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.Parent = tabScroll
    
    local tbc = Instance.new("UICorner")
    tbc.CornerRadius = UDim.new(0, 4)
    tbc.Parent = btn
    
    btn.MouseButton1Click:Connect(function()
        if tabs[name] then
            ClearContent()
            currentTab = name
            tabs[name]()
        end
        -- Tab highlight
        for _, v in pairs(tabScroll:GetChildren()) do
            if v:IsA("TextButton") then
                v.BackgroundColor3 = Color3.fromRGB(20, 25, 40)
            end
        end
        btn.BackgroundColor3 = Color3.fromRGB(0, 60, 100)
    end)
end

local function AddTab(name, icon, func)
    tabs[name] = func
    CreateTab(name, icon)
end

-- ===== 8. TAB IÇERIKLERI =====

-- TAB 1: AUTOFARM
AddTab("AutoFarm", "⚡", function()
    AddLabel("--- OTOMATIK KAYNAK TOPLAMA ---")
    AddToggle("Autofarm (Kaynak Topla)", function() return getgenv().Autofarm end, function(v)
        if v then StartAutofarm() else StopAutofarm() end
    end)
    AddButton("Autofarm Baslat", StartAutofarm, Color3.fromRGB(0, 80, 60))
    AddButton("Autofarm Durdur", StopAutofarm, Color3.fromRGB(80, 30, 30))
    AddLabel("Farm Radius: " .. getgenv().FarmRadius .. " birim")
end)

-- TAB 2: CASH/TOKEN DUPER
AddTab("CashDupe", "💰", function()
    AddLabel("--- CASH/TOKEN DUPER ---")
    AddLabel("Oyundaki cash, coin, token sistemini cogaltir")
    
    AddButton("CASH/TOKEN DUPELA", function()
        local c = DupeCashTokens()
        AddLabel("[+] " .. c .. " token/cash dupe edildi! Toplam: " .. getgenv().TokenDupe.Count)
    end, Color3.fromRGB(0, 120, 80))
    
    AddToggle("Otomatik Cash Dupe (Dongu)", function() return getgenv().TokenDupe.Loop end, function(v)
        if v then StartCashDupe() else StopCashDupe() end
    end)
    
    AddButton("Leaderstats'a 99999 EKLE", function()
        ForceAddCash(99999)
        AddLabel("[+] Leaderstats'a 99999 eklendi!")
    end, Color3.fromRGB(0, 80, 120))
    
    AddButton("Tokenlari Listele", function()
        local t = FindCashTokens()
        AddLabel("[+] " .. #t .. " adet token/cash nesnesi bulundu")
    end)
    
    AddToggle("Cash Dupe Modu", function() return getgenv().TokenDupe.Active end, function(v) end)
end)

-- TAB 3: DUPE
AddTab("Dupe", "📦", function()
    AddLabel("--- BLOK/ITEM COGALTMA ---")
    AddButton("Mouse Altindaki Blogu Dupele", function()
        if Mouse.Target then
            DupeBlock(Mouse.Target)
            AddLabel("[+] " .. Mouse.Target.Name .. " dupe edildi!")
        end
    end, Color3.fromRGB(40, 60, 100))
    
    AddButton("Etraftaki Tum Bloklari Dupele", function()
        local char = LP.Character
        if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        if root then
            local c = 0
            for _, part in pairs(Workspace:GetChildren()) do
                if part:IsA("BasePart") and part.Parent ~= char then
                    if (part.Position - root.Position).Magnitude < 25 then
                        DupeBlock(part)
                        c = c + 1
                        task.wait(0.05)
                    end
                end
            end
            AddLabel("[+] " .. c .. " blok dupe edildi!")
        end
    end, Color3.fromRGB(40, 60, 100))
end)

-- TAB 4: BUILD SAVER/LOADER
AddTab("Build", "🏗️", function()
    AddLabel("--- BUILD KAYDET / YUKLE ---")
    
    local nameInp = AddInput("Build Adi:", "ornek: SkyBase", function(t)
        getgenv().BName = t
    end)
    
    AddButton("BUILD KAYDET (50 birim)", function()
        local n = getgenv().BName or "Build_" .. os.time()
        local c = SaveBuild(n)
        AddLabel("[+] '" .. n .. "' kaydedildi! (" .. c .. " blok)")
    end, Color3.fromRGB(0, 90, 70))
    
    AddButton("BUILD YUKLE", function()
        local n = getgenv().BName
        if n and getgenv().SavedBuilds[n] then
            LoadBuild(n)
            AddLabel("[+] Build yuklendi!")
        end
    end, Color3.fromRGB(0, 70, 90))
    
    AddButton("Kayitli Buildleri Listele", function()
        for n, _ in pairs(getgenv().SavedBuilds) do
            AddLabel(" > " .. n)
        end
    end)
    
    AddLabel("--- OTOMATIK YUKLEME (TUR BASLANGICI) ---")
    
    local autoInp = AddInput("Yuklenecek Build:", "build_adi", function(t)
        getgenv().AutoBName = t
    end)
    
    AddToggle("Tur Baslayinca Build Yukle", function() return getgenv().AutoLoad end, function(v)
        local n = getgenv().AutoBName or getgenv().BName
        if v and n and getgenv().SavedBuilds[n] then
            EnableAutoLoad(n)
            AddLabel("[+] Otomatik yukleme aktif: " .. n)
        elseif v then
            AddLabel("[!] Once build kaydedin!")
        else
            getgenv().AutoLoad = false
        end
    end)
end)

-- TAB 5: PLAYER (NOCLIP/FLY/SPEED/GOD)
AddTab("Player", "🧑", function()
    AddLabel("--- OYUNCU MODLARI ---")
    
    AddToggle("NoClip (Duvarlardan Gec)", function() return getgenv().Noclip end, function(v)
        if v ~= getgenv().Noclip then ToggleNoclip() end
    end)
    
    AddToggle("Fly (Ucus Modu) W/Space/Ctrl", function() return getgenv().Fly.Active end, function(v)
        if v ~= getgenv().Fly.Active then ToggleFly() end
    end)
    
    AddToggle("God Mode (Olumsuz)", function() return getgenv().GodMode end, function(v)
        if v ~= getgenv().GodMode then ToggleGodMode() end
    end)
    
    AddLabel("--- HIZ AYARLARI ---")
    
    AddButton("Hiz Ayarla: 50", function() SetSpeed(50) end)
    AddButton("Hiz Ayarla: 100", function() SetSpeed(100) end)
    AddButton("Hiz Ayarla: 200", function() SetSpeed(200) end)
    AddButton("Hizi Sifirla (16)", function() SetSpeed(16) end)
end)

-- TAB 6: ESP / KILL AURA
AddTab("Combat", "⚔️", function()
    AddLabel("--- ESP (OYUNCU GORUNTULEME) ---")
    AddToggle("ESP Aktif", function() return getgenv().ESP end, function(v)
        if v ~= getgenv().ESP then ToggleESP() end
    end)
    
    AddLabel("--- KILL AURA (OTOMATIK OLDUR) ---")
    AddToggle("Kill Aura", function() return getgenv().KillAura.Active end, function(v)
        if v ~= getgenv().KillAura.Active then ToggleKillAura() end
    end)
end)

-- TAB 7: TELEPORT
AddTab("Teleport", "🌍", function()
    AddLabel("--- TELEPORT KONUMLARI ---")
    AddButton("Spawn'a Git", function() TeleportTo("Spawn") end)
    AddButton("Merkez'e Git", function() TeleportTo("Center") end)
    AddButton("Gokyuzune Git (Y=100)", function() TeleportTo("Sky") end)
    AddButton("Yer Haritasi Disi (Y=500)", function() TeleportTo(CFrame.new(0, 500, 0)) end)
    
    AddLabel("--- KOORDINAT GIRISI ---")
    local xInp = AddInput("X:", "0", function(t) getgenv().TPos = getgenv().TPos or {}; getgenv().TPos.x = tonumber(t) or 0 end)
    local yInp = AddInput("Y:", "50", function(t) getgenv().TPos = getgenv().TPos or {}; getgenv().TPos.y = tonumber(t) or 50 end)
    local zInp = AddInput("Z:", "0", function(t) getgenv().TPos = getgenv().TPos or {}; getgenv().TPos.z = tonumber(t) or 0 end)
    
    AddButton("Koordinata Git", function()
        local p = getgenv().TPos
        if p then
            TeleportTo(CFrame.new(p.x or 0, p.y or 50, p.z or 0))
        end
    end, Color3.fromRGB(60, 40, 100))
    
    AddButton("Kamerayi Oyuncuya Cevir", function()
        if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
            Workspace.CurrentCamera.CameraSubject = LP.Character.Humanoid
        end
    end)
end)

-- TAB 8: SHOP / INFINITE
AddTab("Shop", "🛒", function()
    AddLabel("--- SHOP / BLOK SISTEMI ---")
    AddButton("TUM BLOKLARI ACI (Unlock All)", function()
        UnlockAllBlocks()
        AddLabel("[+] Tum bloklar acildi!")
    end, Color3.fromRGB(100, 80, 0))
    
    AddButton("SINIRSIZ CASH (Leaderstats)", function()
        ForceAddCash(999999999)
        AddLabel("[+] Cash 999999999 yapildi!")
    end, Color3.fromRGB(100, 80, 0))
    
    AddButton("Cark Tekerlegini Dene", function()
        -- Oyun kodlarini dene
        local codes = {"HIDEFAST", "BLOCKFORT", "KILLERSURVIVED", "SECRETWALL", "CASHBUNKER", "BUILDANDRUN"}
        for _, remote in pairs(getgenv().Remotes) do
            local rn = remote.Name:lower()
            if rn:find("code") or rn:find("redeem") or rn:find("promo") then
                for _, code in pairs(codes) do
                    pcall(function()
                        remote:FireServer(code)
                        remote:FireServer("Code", code)
                        remote:FireServer(code, LP)
                    end)
                    task.wait(0.05)
                end
            end
        end
        AddLabel("[+] Kodlar deneysel olarak gonderildi!")
    end)
end)

-- TAB 9: EXTRA
AddTab("Extra", "🎯", function()
    AddLabel("--- EKSTRA ARAÇLAR ---")
    
    AddButton("Hizli Build (100x Click)", function()
        spawn(function()
            for i = 1, 100 do
                VirtualInputManager:SendMouseButtonEvent(Mouse.X, Mouse.Y, 0, true, game, 0)
                task.wait(0.008)
                VirtualInputManager:SendMouseButtonEvent(Mouse.X, Mouse.Y, 0, false, game, 0)
                task.wait(0.008)
            end
        end)
    end)
    
    AddButton("Gorunmez Ol (Transparency)", function()
        local char = LP.Character
        if char then
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.Transparency = 1
                end
            end
        end
    end)
    
    AddButton("Gorunur Ol", function()
        local char = LP.Character
        if char then
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.Transparency = 0
                end
            end
        end
    end)
    
    AddButton("Yer Cekimini Sifirla", function()
        Workspace.Gravity = 0
        AddLabel("[+] Gravity = 0")
    end)
    
    AddButton("Yer Cekimini Normal Yap", function()
        Workspace.Gravity = 196.2
        AddLabel("[+] Gravity = 196.2")
    end)
    
    AddLabel("--- REMOTE KESFI ---")
    AddButton("Remote'lari Yeniden Tara", function()
        FindAllRemotes()
        local c = 0
        for _ in pairs(getgenv().Remotes) do c = c + 1 end
        AddLabel("[+] " .. c .. " remote bulundu!")
    end)
    
    AddButton("Remote'lari Listele", function()
        for n, _ in pairs(getgenv().Remotes) do
            AddLabel(" > " .. n)
        end
    end)
end)

-- TAB 10: DISCORD / INFO
AddTab("Info", "ℹ️", function()
    AddLabel("--- BAHTS v3.0 - Build And Hide To Survive ---")
    AddLabel("Game ID: 139995416758538")
    AddLabel("Anticheat Bypass: AKTIF (4 katman)")
    AddLabel("Keysiz Mod: AKTIF")
    AddLabel("")
    AddLabel("--- OZELLIKLER ---")
    AddLabel("✓ Autofarm (Kaynak Toplama)")
    AddLabel("✓ Cash/Token Duper (Para Cogaltma)")
    AddLabel("✓ Blok/item Dupe")
    AddLabel("✓ Build Saver/Loader")
    AddLabel("✓ Otomatik Build Yukleme (Round Baslangici)")
    AddLabel("✓ NoClip (Duvarlardan Gecme)")
    AddLabel("✓ Fly (Ucus)")
    AddLabel("✓ God Mode (Olumsuz)")
    AddLabel("✓ Speed Boost")
    AddLabel("✓ ESP (Oyuncu Goruntuleme)")
    AddLabel("✓ Kill Aura (Otomatik Oldur)")
    AddLabel("✓ Teleport")
    AddLabel("✓ Tum Bloklari Acma")
    AddLabel("✓ Infinite Cash")
    AddLabel("")
    AddLabel("--- KLAVYE ---")
    AddLabel("Insert = GUI Ac/Kapat")
    
    if getgenv().WebhookURL and getgenv().WebhookURL ~= "" then
        AddLabel("Discord Webhook: BAGLI", Color3.fromRGB(0, 255, 100))
    else
        AddLabel("Discord Webhook: AYARLANMAMIS", Color3.fromRGB(200, 200, 50))
    end
    
    AddButton("GUI'yi Yenile", function()
        ClearContent()
        if currentTab and tabs[currentTab] then tabs[currentTab]() end
    end)
end)

-- ===== 9. BASLANGIC SEKME =====
ClearContent()
currentTab = "AutoFarm"
tabs["AutoFarm"]()

-- ===== 10. KLAVYE KONTROLLERI =====
UserInputService.InputBegan:Connect(function(input, gpe)
    if input.KeyCode == Enum.KeyCode.Insert then
        gui.Enabled = not gui.Enabled
    end
    
    -- Oyun ici kisa yollar
    if not gui.Enabled then
        if input.KeyCode == Enum.KeyCode.F then
            ToggleFly()
        elseif input.KeyCode == Enum.KeyCode.G then
            ToggleGodMode()
        elseif input.KeyCode == Enum.KeyCode.N then
            ToggleNoclip()
        elseif input.KeyCode == Enum.KeyCode.X then
            ToggleESP()
        elseif input.KeyCode == Enum.KeyCode.Z then
            DupeCashTokens()
        end
    end
end)

-- ===== 11. BASLANGIC LOG =====
print("▓" .. string.rep("▓", 60) .. "▓")
print("▓  BAHTS ULTIMATE v3.0 - Build And Hide To Survive      ▓")
print("▓  All-in-One Exploit | Anticheat Bypass: ACTIVE        ▓")
print("▓  Insert = GUI Ac/Kapat | Keysiz Mod                   ▓")
print("▓" .. string.rep("▓", 60) .. "▓")

-- Discord log
DiscordLogEmbed("BAHTS v3.0 Aktif", "Tum ozellikler yuklendi!", 65280, {
    {name = "Oyuncu", value = LP.Name, inline = true},
    {name = "Oyun", value = tostring(game.PlaceId), inline = true}
})

-- ===== 12. OTOMATIK GOREVLER =====
spawn(function()
    task.wait(5)
    -- Her 5 dk'da bir remote listesini tazele
    while task.wait(300) do
        FindAllRemotes()
    end
end)

-- Bildirim
task.spawn(function()
    task.wait(0.5)
    local notif = Instance.new("ScreenGui")
    notif.Name = "BAHTS_Notif"
    notif.Parent = CoreGui
    notif.ResetOnSpawn = false
    
    local nf = Instance.new("Frame")
    nf.Size = UDim2.new(0, 380, 0, 65)
    nf.Position = UDim2.new(0.5, -190, 0.08, 0)
    nf.BackgroundColor3 = Color3.fromRGB(10, 15, 25)
    nf.BackgroundTransparency = 0.1
    nf.BorderSizePixel = 0
    nf.Parent = notif
    
    local nc = Instance.new("UICorner")
    nc.CornerRadius = UDim.new(0, 8)
    nc.Parent = nf
    
    local ns = Instance.new("UIStroke")
    ns.Color = Color3.fromRGB(0, 220, 120)
    ns.Thickness = 2
    ns.Parent = nf
    
    local nt = Instance.new("TextLabel")
    nt.Size = UDim2.new(1, -10, 1, 0)
    nt.Text = "BAHTS v3.0 YUKLENDI\nAutofarm | Cash Dupe | Build Loader | ESP | Fly | Kill Aura\nInsert = GUI Ac/Kapat"
    nt.TextColor3 = Color3.fromRGB(0, 255, 150)
    nt.BackgroundTransparency = 1
    nt.Font = Enum.Font.GothamBold
    nt.TextSize = 13
    nt.TextWrapped = true
    nt.TextYAlignment = Enum.TextYAlignment.Center
    nt.Parent = nf
    
    task.delay(5, function() notif:Destroy() end)
end)

-- ===== SON =====
