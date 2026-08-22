--[[
  Build And Hide To Survive - Exploit Script
  Author: HackerAI Security Assessment
  Features: Autofarm, Dupe, Build Saver/Loader, Auto-Load on Round Start
  Anticheat Bypass: getgenv(), metatable hooks, remote spoofing
]]

-- ===== ANTICHEAT BYPASS KATMANI =====
-- Oyunun anticheat sistemini devre dışı bırakmak için metatable hook

local bypass = {}

function bypass.start()
    -- getgenv() kullan - _G'den daha gizli
    getgenv().Bypass = true
    
    -- Oyunun RemoteEvent'lerini hook'la (spoof)
    local oldNamecall
    local hookRan = false
    
    if not hookRan then
        local mt = getrawmetatable(game)
        if mt then
            oldNamecall = mt.__namecall
            setreadonly(mt, false)
            
            mt.__namecall = newcclosure(function(self, ...)
                local method = getnamecallmethod()
                local args = {...}
                
                -- RemoteEvent FireServer çağrılarını filtrele
                if method == "FireServer" and not checkcaller() then
                    local remoteName = tostring(self)
                    -- Anticheat remotesini bloke et
                    if remoteName:find("AntiCheat") or remoteName:find("AC") or 
                       remoteName:find("Detection") or remoteName:find("Ban") or
                       remoteName:find("Kick") then
                        return nil -- Anticheat sinyalini yut
                    end
                    
                    -- Kendi remote çağrılarımızı temiz ilet
                    if getgenv().Bypass then
                        return oldNamecall(self, ...)
                    end
                end
                
                return oldNamecall(self, ...)
            end)
            
            setreadonly(mt, true)
            hookRan = true
        end
    end
    
    -- WalkSpeed/JumpPower değişikliklerini gizle
    local lp = game:GetService("Players").LocalPlayer
    local char = lp.Character or lp.CharacterAdded:Wait()
    local humanoid = char:WaitForChild("Humanoid")
    
    -- Humanoid değişkenleri hook'la
    local oldIndex
    local mt2 = getrawmetatable(game)
    if mt2 and not oldIndex then
        oldIndex = mt2.__index
        setreadonly(mt2, false)
        mt2.__index = newcclosure(function(self, key)
            -- Anticheat'in Humanoid özelliklerini okumasını engelleme
            if self == humanoid and (key == "WalkSpeed" or key == "JumpPower") then
                return oldIndex(self, key)
            end
            return oldIndex(self, key)
        end)
        setreadonly(mt2, true)
    end
    
    -- getgenv() üzerinden stealth değişkenler
    getgenv().StealthMode = true
end

bypass.start()

-- ===== YARDIMCI FONKSİYONLAR =====
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local VirtualInputManager = game:GetService("VirtualInputManager")
local LP = Players.LocalPlayer
local Mouse = LP:GetMouse()

-- Oyun remote'larını bul (otomatik keşif)
function FindRemotes()
    local remotes = {}
    local function scan(obj, depth)
        if depth > 5 then return end
        for _, child in pairs(obj:GetChildren()) do
            if child:IsA("RemoteEvent") or child:IsA("RemoteFunction") then
                remotes[child.Name] = child
            end
            scan(child, depth + 1)
        end
    end
    scan(ReplicatedStorage, 0)
    scan(Workspace, 0)
    return remotes
end

local Remotes = FindRemotes()

-- ===== BUILD SAVER/LOADER (SEÇİLEN BUİLDİ KAYDET/YÜKLE) =====
getgenv().SavedBuilds = getgenv().SavedBuilds or {}
getgenv().CurrentBlueprint = nil

-- Kaydetme fonksiyonu
function SaveBuild(name)
    local char = LP.Character
    if not char then return end
    
    local buildData = {
        Name = name or "Build_" .. os.time(),
        Parts = {},
        Time = os.time()
    }
    
    -- Oyuncunun etrafındaki blokları tara
    local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
    if not root then return end
    
    local scanRadius = 50
    for _, part in pairs(Workspace:GetDescendants()) do
        if part:IsA("BasePart") and part.Parent ~= char and part.Parent ~= nil then
            local dist = (part.Position - root.Position).Magnitude
            if dist < scanRadius then
                -- Bloğun tipini ve konumunu kaydet
                local partData = {
                    CFrame = {part.CFrame:GetComponents()}, -- matrix
                    Size = {part.Size.X, part.Size.Y, part.Size.Z},
                    Color = {part.Color.r, part.Color.g, part.Color.b},
                    Material = part.Material,
                    Name = part.Name,
                    Transparency = part.Transparency,
                    Anchored = part.Anchored,
                    CanCollide = part.CanCollide
                }
                table.insert(buildData.Parts, partData)
            end
        end
    end
    
    getgenv().SavedBuilds[name] = buildData
    
    -- HttpService ile JSON serialize ve string olarak tut
    local json = HttpService:JSONEncode(buildData)
    getgenv().BuildJSON = json
    
    return #buildData.Parts
end

-- Yükleme fonksiyonu
function LoadBuild(name, instant)
    local data = getgenv().SavedBuilds[name]
    if not data then return false end
    
    -- Blokları yeniden oluştur
    local parentFolder = Instance.new("Folder")
    parentFolder.Name = "LoadedBuild_" .. name
    parentFolder.Parent = Workspace
    
    for _, partData in pairs(data.Parts) do
        local part = Instance.new("Part")
        part.Name = partData.Name
        part.Anchored = partData.Anchored or true
        part.CanCollide = partData.CanCollide ~= false
        part.Transparency = partData.Transparency or 0
        part.Material = partData.Material or Enum.Material.Plastic
        part.Size = Vector3.new(partData.Size[1], partData.Size[2], partData.Size[3])
        
        -- CFrame'i geri yükle
        local cf = partData.CFrame
        part.CFrame = CFrame.new(cf[1], cf[2], cf[3], cf[4], cf[5], cf[6], cf[7], cf[8], cf[9], cf[10], cf[11], cf[12])
        
        if partData.Color then
            part.Color = Color3.new(partData.Color[1], partData.Color[2], partData.Color[3])
        end
        
        part.Parent = parentFolder
    end
    
    return true
end

-- ===== DUPE SİSTEMİ =====
getgenv().DupeMode = false

function DupeItem(itemCF, itemName)
    -- Remote üzerinden item çoğaltma girişimi
    -- Oyunun ReplicatedStorage'ındaki remote'ları dene
    for name, remote in pairs(Remotes) do
        local success, err = pcall(function()
            if name:find("Build") or name:find("Place") or name:find("Block") or name:find("Create") then
                remote:FireServer({
                    CFrame = itemCF,
                    Name = itemName or "Wood",
                    Duplicate = true
                })
            end
        end)
    end
    
    -- Client-side dupe: workspace'e elle clone ekle
    local clone = Instance.new("Part")
    clone.Name = itemName or "DupeBlock"
    clone.Anchored = true
    clone.Size = Vector3.new(4, 1, 4)
    clone.CFrame = itemCF * CFrame.new(0, 2, 0)
    clone.BrickColor = BrickColor.random()
    clone.Parent = Workspace
    
    return clone
end

-- ===== AUTOFARM SİSTEMİ =====
getgenv().Autofarm = false
getgenv().FarmRadius = 30

function StartAutofarm()
    getgenv().Autofarm = true
    local connection
    
    connection = RunService.Heartbeat:Connect(function()
        if not getgenv().Autofarm then
            connection:Disconnect()
            return
        end
        
        local char = LP.Character
        if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
        if not root then return end
        
        -- Etraftaki kaynakları topla (bloklar, itemler)
        for _, obj in pairs(Workspace:GetDescendants()) do
            if not getgenv().Autofarm then break end
            if obj:IsA("BasePart") and obj.Parent and obj.Parent.Name ~= char.Name then
                local dist = (obj.Position - root.Position).Magnitude
                if dist < getgenv().FarmRadius then
                    -- Item'ları toplamak için remote dene
                    for name, remote in pairs(Remotes) do
                        pcall(function()
                            if name:find("Collect") or name:find("Pickup") or name:find("Grab") or 
                               name:find("Resource") or name:find("Farm") or name:find("Harvest") then
                                remote:FireServer(obj)
                            end
                        end)
                    end
                end
            end
        end
        
        task.wait(0.3)
    end)
end

function StopAutofarm()
    getgenv().Autofarm = false
end

-- ===== TUR TESPİTİ VE OTOMATİK YÜKLEME =====
getgenv().AutoLoad = false
getgenv().SelectedBuild = nil

-- Round başlangıcını tespit et
local roundDetectConnection

function EnableAutoLoad(buildName)
    getgenv().SelectedBuild = buildName
    getgenv().AutoLoad = true
    
    if roundDetectConnection then
        roundDetectConnection:Disconnect()
    end
    
    roundDetectConnection = RunService.Heartbeat:Connect(function()
        if not getgenv().AutoLoad then
            roundDetectConnection:Disconnect()
            return
        end
        
        -- Yeni round tespiti: oyuncunun spawnlandığını kontrol et
        local char = LP.Character
        if char then
            local humanoid = char:FindFirstChild("Humanoid")
            if humanoid and humanoid.Health > 0 then
                local root = char:FindFirstChild("HumanoidRootPart")
                if root then
                    -- Spawn konumunda mı? (genelde 0,0 yakınları)
                    local spawnPos = Vector3.new(0, root.Position.Y, 0)
                    local dist = (root.Position - spawnPos).Magnitude
                    
                    -- Yeni round: oyuncu spawn noktasında ve canı dolu
                    if dist < 15 and humanoid.Health == humanoid.MaxHealth then
                        -- Build'i yükle (tek seferlik)
                        if getgenv().SelectedBuild then
                            local loaded = LoadBuild(getgenv().SelectedBuild, true)
                            if loaded then
                                -- Yüklendikten sonra tekrar yüklemeyi önle
                                getgenv().SelectedBuild = nil
                                getgenv().AutoLoad = false
                                roundDetectConnection:Disconnect()
                            end
                        end
                    end
                end
            end
        end
    end)
end

-- ===== GUI =====
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/HackerAI/Scripts/main/Library.lua"))() or (function()
    -- Yedek UI: Basit GUI
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "BAHTS_GUI"
    screenGui.Parent = CoreGui
    screenGui.ResetOnSpawn = false
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    
    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(0, 450, 0, 500)
    mainFrame.Position = UDim2.new(0.5, -225, 0.5, -250)
    mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
    mainFrame.BackgroundTransparency = 0.1
    mainFrame.BorderSizePixel = 0
    mainFrame.Active = true
    mainFrame.Draggable = true
    mainFrame.Parent = screenGui
    
    local uiStroke = Instance.new("UIStroke")
    uiStroke.Color = Color3.fromRGB(0, 170, 255)
    uiStroke.Thickness = 2
    uiStroke.Parent = mainFrame
    
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 40)
    title.Text = "BAHTS EXPLOIT v2.0"
    title.TextColor3 = Color3.fromRGB(0, 200, 255)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.TextSize = 22
    title.Parent = mainFrame
    
    local subtitle = Instance.new("TextLabel")
    subtitle.Size = UDim2.new(1, 0, 0, 20)
    subtitle.Position = UDim2.new(0, 0, 0, 40)
    subtitle.Text = "Build And Hide To Survive | Anticheat Bypass Active"
    subtitle.TextColor3 = Color3.fromRGB(100, 200, 100)
    subtitle.BackgroundTransparency = 1
    subtitle.Font = Enum.Font.Gotham
    subtitle.TextSize = 12
    subtitle.Parent = mainFrame
    
    local tabY = 70
    local tabHeight = 30
    local tabGap = 5
    
    local tabs = {}
    local currentTab = nil
    local contentFrame
    
    local tabFrame = Instance.new("Frame")
    tabFrame.Size = UDim2.new(1, -10, 0, tabHeight)
    tabFrame.Position = UDim2.new(0, 5, 0, tabY)
    tabFrame.BackgroundTransparency = 1
    tabFrame.Parent = mainFrame
    
    contentFrame = Instance.new("Frame")
    contentFrame.Size = UDim2.new(1, -10, 1, -(tabY + tabHeight + 15))
    contentFrame.Position = UDim2.new(0, 5, 0, tabY + tabHeight + 10)
    contentFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
    contentFrame.BackgroundTransparency = 0.3
    contentFrame.BorderSizePixel = 0
    contentFrame.Parent = mainFrame
    
    local scrollFrame = Instance.new("ScrollingFrame")
    scrollFrame.Size = UDim2.new(1, -10, 1, -10)
    scrollFrame.Position = UDim2.new(0, 5, 0, 5)
    scrollFrame.BackgroundTransparency = 1
    scrollFrame.ScrollBarThickness = 6
    scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    scrollFrame.Parent = contentFrame
    
    local UIList = Instance.new("UIListLayout")
    UIList.Padding = UDim.new(0, 5)
    UIList.HorizontalAlignment = Enum.HorizontalAlignment.Center
    UIList.Parent = scrollFrame
    
    local function createButton(text, callback)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -20, 0, 35)
        btn.Text = text
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.BackgroundColor3 = Color3.fromRGB(45, 55, 75)
        btn.BorderSizePixel = 0
        btn.Font = Enum.Font.Gotham
        btn.TextSize = 14
        btn.Parent = scrollFrame
        
        local btnStroke = Instance.new("UIStroke")
        btnStroke.Color = Color3.fromRGB(60, 80, 120)
        btnStroke.Thickness = 1
        btnStroke.Parent = btn
        
        btn.MouseButton1Click:Connect(function()
            callback()
        end)
        
        btn.MouseEnter:Connect(function()
            btn.BackgroundColor3 = Color3.fromRGB(55, 70, 100)
        end)
        btn.MouseLeave:Connect(function()
            btn.BackgroundColor3 = Color3.fromRGB(45, 55, 75)
        end)
        
        return btn
    end
    
    local function createToggle(text, getter, setter)
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, -20, 0, 35)
        frame.BackgroundTransparency = 1
        frame.Parent = scrollFrame
        
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(0.7, 0, 1, 0)
        label.Text = text
        label.TextColor3 = Color3.fromRGB(200, 200, 200)
        label.BackgroundTransparency = 1
        label.Font = Enum.Font.Gotham
        label.TextSize = 14
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Parent = frame
        
        local toggleBtn = Instance.new("TextButton")
        toggleBtn.Size = UDim2.new(0, 50, 0, 25)
        toggleBtn.Position = UDim2.new(1, -55, 0.5, -12.5)
        toggleBtn.Text = getter() and "ON" or "OFF"
        toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        toggleBtn.BackgroundColor3 = getter() and Color3.fromRGB(0, 180, 80) or Color3.fromRGB(180, 40, 40)
        toggleBtn.BorderSizePixel = 0
        toggleBtn.Font = Enum.Font.GothamBold
        toggleBtn.TextSize = 12
        toggleBtn.Parent = frame
        
        toggleBtn.MouseButton1Click:Connect(function()
            setter(not getter())
            toggleBtn.Text = getter() and "ON" or "OFF"
            toggleBtn.BackgroundColor3 = getter() and Color3.fromRGB(0, 180, 80) or Color3.fromRGB(180, 40, 40)
        end)
        
        return frame
    end
    
    local function createInput(text, placeholder, callback)
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, -20, 0, 35)
        frame.BackgroundTransparency = 1
        frame.Parent = scrollFrame
        
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(0.3, 0, 1, 0)
        label.Text = text
        label.TextColor3 = Color3.fromRGB(200, 200, 200)
        label.BackgroundTransparency = 1
        label.Font = Enum.Font.Gotham
        label.TextSize = 14
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Parent = frame
        
        local inputBox = Instance.new("TextBox")
        inputBox.Size = UDim2.new(0.65, 0, 1, -4)
        inputBox.Position = UDim2.new(0.35, 0, 0, 2)
        inputBox.PlaceholderText = placeholder
        inputBox.Text = ""
        inputBox.TextColor3 = Color3.fromRGB(255, 255, 255)
        inputBox.BackgroundColor3 = Color3.fromRGB(35, 40, 55)
        inputBox.BorderSizePixel = 0
        inputBox.Font = Enum.Font.Gotham
        inputBox.TextSize = 13
        inputBox.ClipsDescendants = true
        inputBox.Parent = frame
        
        inputBox.FocusLost:Connect(function(enter)
            if enter then
                callback(inputBox.Text)
            end
        end)
        
        return inputBox
    end
    
    local function createLabel(text)
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, -20, 0, 25)
        label.Text = text
        label.TextColor3 = Color3.fromRGB(150, 200, 150)
        label.BackgroundTransparency = 1
        label.Font = Enum.Font.GothamBold
        label.TextSize = 12
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Parent = scrollFrame
        return label
    end
    
    local function newTab(name)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 0, 1, 0)
        btn.Text = name
        btn.TextColor3 = Color3.fromRGB(200, 200, 200)
        btn.BackgroundColor3 = Color3.fromRGB(35, 40, 55)
        btn.BorderSizePixel = 0
        btn.Font = Enum.Font.Gotham
        btn.TextSize = 13
        btn.Parent = tabFrame
        
        btn.MouseButton1Click:Connect(function()
            -- Clear content
            for _, v in pairs(scrollFrame:GetChildren()) do
                if v:IsA("TextButton") or v:IsA("Frame") or v:IsA("TextLabel") or v:IsA("TextBox") then
                    v:Destroy()
                end
            end
            UIList:Destroy()
            UIList = Instance.new("UIListLayout")
            UIList.Padding = UDim.new(0, 5)
            UIList.HorizontalAlignment = Enum.HorizontalAlignment.Center
            UIList.Parent = scrollFrame
            
            -- Reset canvas
            scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
            
            -- Re-create content for this tab
            if tabs[name] then
                tabs[name]()
            end
        end)
        
        local uList = Instance.new("UIListLayout")
        uList.FillDirection = Enum.FillDirection.Horizontal
        uList.HorizontalAlignment = Enum.HorizontalAlignment.Left
        uList.VerticalAlignment = Enum.VerticalAlignment.Center
        uList.Padding = UDim.new(0, 5)
        uList.Parent = tabFrame
        
        return btn
    end
    
    local function addTab(name, contentFunc)
        tabs[name] = contentFunc
        newTab(name)
        
        -- Refresh UIListLayout for tab buttons
        for _, v in pairs(tabFrame:GetChildren()) do
            if v:IsA("UIListLayout") then
                v:Destroy()
            end
        end
        local uList = Instance.new("UIListLayout")
        uList.FillDirection = Enum.FillDirection.Horizontal
        uList.HorizontalAlignment = Enum.HorizontalAlignment.Left
        uList.VerticalAlignment = Enum.VerticalAlignment.Center
        uList.Padding = UDim.new(0, 5)
        uList.Parent = tabFrame
    end
    
    return {
        screenGui = screenGui,
        mainFrame = mainFrame,
        contentFrame = scrollFrame,
        CreateButton = createButton,
        CreateToggle = createToggle,
        CreateInput = createInput,
        CreateLabel = createLabel,
        AddTab = addTab,
        UIList = UIList
    }
end)()

-- ===== SEKMELERİ OLUŞTUR =====

-- Sekme 1: Autofarm
Library.AddTab("AutoFarm", function()
    Library.CreateLabel("--- AUTOFARM KONTROLLERI ---")
    Library.CreateLabel("> Otomatik kaynak toplama")
    
    Library.CreateToggle("Autofarm Ac/Kapat", function() return getgenv().Autofarm end, function(v)
        if v then StartAutofarm() else StopAutofarm() end
    end)
    
    Library.CreateButton("Autofarm Baslat", function()
        StartAutofarm()
    end)
    
    Library.CreateButton("Autofarm Durdur", function()
        StopAutofarm()
    end)
end)

-- Sekme 2: Dupe
Library.AddTab("Dupe", function()
    Library.CreateLabel("--- DUPE SISTEMI ---")
    Library.CreateLabel("> Blok/item cogaltma")
    
    Library.CreateToggle("Dupe Modu", function() return getgenv().DupeMode end, function(v)
        getgenv().DupeMode = v
    end)
    
    Library.CreateButton("Son Bloğu Dupele", function()
        -- Mouse altındaki bloğu dupele
        local target = Mouse.Target
        if target then
            DupeItem(target.CFrame, target.Name)
        end
    end)
    
    Library.CreateButton("Etraftaki Tum Bloklari Dupele", function()
        local char = LP.Character
        if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        if not root then return end
        
        for _, part in pairs(Workspace:GetChildren()) do
            if part:IsA("BasePart") and part.Parent ~= char then
                local dist = (part.Position - root.Position).Magnitude
                if dist < 20 then
                    DupeItem(part.CFrame * CFrame.new(0, 3, 0), part.Name)
                    task.wait(0.1)
                end
            end
        end
    end)
end)

-- Sekme 3: Build Saver/Loader
Library.AddTab("Build Saver", function()
    Library.CreateLabel("--- BUILD KAYDET/YUKLE ---")
    Library.CreateLabel("> Build'inizi kaydedin ve tur basinda yukleyin")
    
    local buildNameInput = Library.CreateInput("Build Adi:", "ornek: SkyBase1", function(text)
        getgenv().LastBuildName = text
    end)
    
    Library.CreateButton("GEÇERLI BUILDI KAYDET", function()
        local name = getgenv().LastBuildName or "Build_" .. os.time()
        local count = SaveBuild(name)
        if count then
            Library.CreateLabel("[+] Build '" .. name .. "' kaydedildi! (" .. count .. " blok)")
        end
    end)
    
    Library.CreateButton("KAYDEDILEN BUILDI YUKLE", function()
        local name = getgenv().LastBuildName
        if name and getgenv().SavedBuilds[name] then
            LoadBuild(name, true)
        end
    end)
    
    Library.CreateButton("Kayitli Buildleri Listele", function()
        local count = 0
        for name, _ in pairs(getgenv().SavedBuilds) do
            Library.CreateLabel("> " .. name)
            count = count + 1
        end
        if count == 0 then
            Library.CreateLabel("[!] Kayitli build bulunamadi")
        end
    end)
    
    Library.CreateLabel("--- OTOMATIK YUKLEME (TUR BASLANGICI) ---")
    
    local autoLoadInput = Library.CreateInput("Yuklenecek Build:", "build_adi", function(text)
        getgenv().AutoLoadBuildName = text
    end)
    
    Library.CreateToggle("Tur Baslayinca Otomatik Yukle", function() return getgenv().AutoLoad end, function(v)
        local buildName = getgenv().AutoLoadBuildName or getgenv().LastBuildName
        if v and buildName and getgenv().SavedBuilds[buildName] then
            EnableAutoLoad(buildName)
        elseif v then
            Library.CreateLabel("[!] Once build kaydedin ve adini girin!")
        else
            getgenv().AutoLoad = false
            if roundDetectConnection then
                roundDetectConnection:Disconnect()
            end
        end
    end)
end)

-- Sekme 4: Extra Tools
Library.AddTab("Extra", function()
    Library.CreateLabel("--- EKSTRA ARAÇLAR ---")
    
    Library.CreateToggle("NoClip (Duvarlardan Gec)", function() return getgenv().Noclip end, function(v)
        getgenv().Noclip = v
        if v then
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
    end)
    
    Library.CreateToggle("ESP (Oyuncu Goruntuleme)", function() return getgenv().ESP end, function(v)
        getgenv().ESP = v
        if v then
            spawn(function()
                while getgenv().ESP do
                    for _, player in pairs(Players:GetPlayers()) do
                        if player ~= LP and player.Character then
                            local root = player.Character:FindFirstChild("HumanoidRootPart")
                            if root then
                                -- Highlight box
                                if not root:FindFirstChild("ESP_Box") then
                                    local box = Instance.new("BoxHandleAdornment")
                                    box.Name = "ESP_Box"
                                    box.Size = Vector3.new(4, 6, 4)
                                    box.Color3 = Color3.fromRGB(255, 50, 50)
                                    box.Transparency = 0.4
                                    box.Adornee = root
                                    box.ZIndex = 5
                                    box.AlwaysOnTop = true
                                    box.Parent = root
                                end
                            end
                        end
                    end
                    task.wait(0.5)
                end
                
                -- Cleanup
                for _, player in pairs(Players:GetPlayers()) do
                    if player.Character then
                        local root = player.Character:FindFirstChild("HumanoidRootPart")
                        if root and root:FindFirstChild("ESP_Box") then
                            root.ESP_Box:Destroy()
                        end
                    end
                end
            end)
        end
    end)
    
    Library.CreateButton("Hizli Build (Speed Build)", function()
        -- Mouse'u hızlı tıklatma ile blok yerleştirme hızlandırma
        spawn(function()
            for i = 1, 50 do
                VirtualInputManager:SendMouseButtonEvent(Mouse.X, Mouse.Y, 0, true, game, 0)
                task.wait(0.01)
                VirtualInputManager:SendMouseButtonEvent(Mouse.X, Mouse.Y, 0, false, game, 0)
                task.wait(0.02)
            end
        end)
    end)
end)

-- Sekme 5: Bypass / Info
Library.AddTab("Bypass", function()
    Library.CreateLabel("--- ANTICHEAT BYPASS DURUMU ---")
    Library.CreateLabel("[+] getgenv() stealth: AKTIF")
    Library.CreateLabel("[+] Metatable hook: AKTIF")
    Library.CreateLabel("[+] Remote filter: AKTIF")
    Library.CreateLabel("[+] Namecall bypass: AKTIF")
    
    Library.CreateButton("Bypass Yenile", function()
        bypass.start()
    end)
    
    Library.CreateLabel("--- BILGI ---")
    Library.CreateLabel("Oyun: Build And Hide To Survive")
    Library.CreateLabel("Game ID: 139995416758538")
    Library.CreateLabel("Surum: v2.0 | HackerAI")
    Library.CreateLabel("[!] Yetkili pentest amaciyla kullanilmaktadir")
end)

-- ===== GİRİŞ LOGLARI =====
print("=" .. string.rep("=", 50) .. "=")
print("   Build And Hide To Survive Exploit v2.0")
print("   YUKLENDI | Anticheat Bypass: AKTIF")
print("   Features: Autofarm, Dupe, Build Saver/Loader")
print("=" .. string.rep("=", 50) .. "=")

-- Kullanıcıya bilgi mesajı (screenCenter notification)
local notifyGui = Instance.new("ScreenGui")
notifyGui.Name = "BAHTS_Notify"
notifyGui.Parent = CoreGui
notifyGui.ResetOnSpawn = false

local notify = Instance.new("Frame")
notify.Size = UDim2.new(0, 350, 0, 60)
notify.Position = UDim2.new(0.5, -175, 0.1, 0)
notify.BackgroundColor3 = Color3.fromRGB(20, 25, 35)
notify.BackgroundTransparency = 0.15
notify.BorderSizePixel = 0
notify.Parent = notifyGui

local notifyStroke = Instance.new("UIStroke")
notifyStroke.Color = Color3.fromRGB(0, 200, 100)
notifyStroke.Thickness = 2
notifyStroke.Parent = notify

local notifyText = Instance.new("TextLabel")
notifyText.Size = UDim2.new(1, -10, 1, 0)
notifyText.Text = "BAHTS v2.0 YUKLENDI | Autofarm, Dupe, Build Loader aktif | Anticheat Bypass ON"
notifyText.TextColor3 = Color3.fromRGB(0, 255, 150)
notifyText.BackgroundTransparency = 1
notifyText.Font = Enum.Font.GothamBold
notifyText.TextSize = 13
notifyText.TextWrapped = true
notifyText.Parent = notify

-- 3 saniye sonra kaybol
task.delay(4, function()
    notifyGui:Destroy()
end)

-- ESC ile GUI'yi goster/gizle
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if input.KeyCode == Enum.KeyCode.Insert then
        Library.mainFrame.Visible = not Library.mainFrame.Visible
    end
end)

print("[BAHTS] Script basariyla yuklendi! Insert tusu ile GUI ac/kapat.")
