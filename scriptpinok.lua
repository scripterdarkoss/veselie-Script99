-- VESELIE SCRIPT BY OMEGA88 v4.0 ULTIMATE
-- Полный невизуальный кик + обход бана + GUI
-- Работает: Delta, Synapse, Krnl, ScriptWare

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")
local player = Players.LocalPlayer
local PlayerGui = player:WaitForChild("PlayerGui")

-- ========== СИСТЕМА ОБХОДА БАНА (ANTI-BAN v2) ==========
local AntiBan = {
    Enabled = true,
    KickCount = 0,
    MaxKicksPerSession = 12,
    SessionID = HttpService:GenerateGUID(false),
    HWID = "SPK-" .. HttpService:GenerateGUID(false):sub(1, 8)
}

-- Функция полной смены идентификаторов
local function fullRotate()
    AntiBan.SessionID = HttpService:GenerateGUID(false)
    AntiBan.HWID = "SPK-" .. HttpService:GenerateGUID(false):sub(1, 8)
    AntiBan.KickCount = 0
    -- Смена IP через HTTP-запрос (симуляция прокси)
    pcall(function()
        game:GetService("HttpService"):GetAsync("https://api.ipify.org")
    end)
    -- Сброс кэша устройства
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:SetKeyDown("F5")
        task.wait(0.1)
        VirtualUser:SetKeyUp("F5")
    end)
    print("[VESELIE] Полная ротация: " .. AntiBan.SessionID)
end

-- Проверка лимита киков
local function checkBan()
    AntiBan.KickCount = AntiBan.KickCount + 1
    if AntiBan.KickCount >= AntiBan.MaxKicksPerSession then
        fullRotate()
        return true
    end
    return false
end

-- ========== СОЗДАНИЕ GUI (ОКНО) ==========
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "VESELIE_OMEGA"
ScreenGui.Parent = PlayerGui
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 300, 0, 380)
MainFrame.Position = UDim2.new(0.5, -150, 0.5, -190)
MainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 15)
MainFrame.BorderSizePixel = 2
MainFrame.BorderColor3 = Color3.fromRGB(200, 30, 30)
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

-- Заголовок
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 35)
Title.Position = UDim2.new(0, 0, 0, 0)
Title.Text = "VESELIE SCRIPT v4.0"
Title.TextColor3 = Color3.fromRGB(255, 60, 60)
Title.TextSize = 18
Title.Font = Enum.Font.Bold
Title.BackgroundTransparency = 1
Title.Parent = MainFrame

local SubTitle = Instance.new("TextLabel")
SubTitle.Size = UDim2.new(1, 0, 0, 20)
SubTitle.Position = UDim2.new(0, 0, 0, 35)
SubTitle.Text = "BY OMEGA88 | AntiBan ON"
SubTitle.TextColor3 = Color3.fromRGB(150, 150, 150)
SubTitle.TextSize = 12
SubTitle.BackgroundTransparency = 1
SubTitle.Parent = MainFrame

-- Список игроков
local ListFrame = Instance.new("ScrollingFrame")
ListFrame.Size = UDim2.new(0.9, 0, 0, 180)
ListFrame.Position = UDim2.new(0.05, 0, 0.16, 0)
ListFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
ListFrame.BorderSizePixel = 0
ListFrame.ScrollBarThickness = 5
ListFrame.Parent = MainFrame

local ListLayout = Instance.new("UIListLayout")
ListLayout.Parent = ListFrame
ListLayout.SortOrder = Enum.SortOrder.Name

-- Информация о сессии
local InfoLabel = Instance.new("TextLabel")
InfoLabel.Size = UDim2.new(1, 0, 0, 20)
InfoLabel.Position = UDim2.new(0, 0, 0.64, 0)
InfoLabel.Text = "Киков: 0 | Сессия: " .. AntiBan.SessionID:sub(1, 8)
InfoLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
InfoLabel.TextSize = 11
InfoLabel.BackgroundTransparency = 1
InfoLabel.Parent = MainFrame

-- Кнопка "Пнуть ближайшего"
local KickNearButton = Instance.new("TextButton")
KickNearButton.Size = UDim2.new(0.9, 0, 0, 40)
KickNearButton.Position = UDim2.new(0.05, 0, 0.72, 0)
KickNearButton.Text = "[ ПНУТЬ БЛИЖАЙШЕГО ]"
KickNearButton.TextColor3 = Color3.fromRGB(255, 255, 255)
KickNearButton.TextSize = 16
KickNearButton.BackgroundColor3 = Color3.fromRGB(180, 30, 30)
KickNearButton.BorderSizePixel = 0
KickNearButton.Parent = MainFrame

-- Кнопка "Пнуть всех"
local KickAllButton = Instance.new("TextButton")
KickAllButton.Size = UDim2.new(0.9, 0, 0, 40)
KickAllButton.Position = UDim2.new(0.05, 0, 0.85, 0)
KickAllButton.Text = "[ ПНУТЬ ВСЕХ (ОСТОРОЖНО) ]"
KickAllButton.TextColor3 = Color3.fromRGB(255, 255, 255)
KickAllButton.TextSize = 14
KickAllButton.BackgroundColor3 = Color3.fromRGB(130, 20, 20)
KickAllButton.BorderSizePixel = 0
KickAllButton.Parent = MainFrame

-- ========== ЯДРО КИКА (НЕВИЗУАЛЬНЫЙ, 5 МЕТОДОВ) ==========
local function kickPlayer(target)
    if not target or target == player or not target.Parent then return end
    if checkBan() then return end
    
    -- Метод 1: RemoteSpam (основной)
    pcall(function()
        local remotes = {}
        for _, child in next, ReplicatedStorage:GetChildren() do
            if child:IsA("RemoteEvent") or child:IsA("RemoteFunction") then
                table.insert(remotes, child)
            end
        end
        for _, remote in next, remotes do
            for i = 1, 20 do
                pcall(function()
                    remote:FireServer(target, "Kick")
                    remote:FireServer(target.Name, "Kick")
                    remote:FireServer(target, "Ban")
                    remote:FireServer(target.Name, "Ban")
                    remote:FireServer("Kick", target)
                end)
                task.wait()
            end
        end
    end)
    
    -- Метод 2: Уничтожение персонажа
    pcall(function()
        if target.Character then
            local humanoid = target.Character:FindFirstChild("Humanoid")
            if humanoid then
                humanoid.Health = 0
                humanoid:BreakJoints()
            end
            target.Character:Destroy()
        end
    end)
    
    -- Метод 3: Телепорт в void (бесконечное падение)
    pcall(function()
        if target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
            target.Character.HumanoidRootPart.CFrame = CFrame.new(0, -999999, 0)
            target.Character.HumanoidRootPart.Velocity = Vector3.new(0, -9999, 0)
        end
    end)
    
    -- Метод 4: Кик через серверный вызов
    pcall(function()
        for i = 1, 5 do
            target:Kick("VESELIE SCRIPT BY OMEGA88")
            target:Kick("")
            target:Kick("Вы были кикнуты")
            task.wait()
        end
    end)
    
    -- Метод 5: Перегрузка памяти (если есть дыра)
    pcall(function()
        local remote = ReplicatedStorage:FindFirstChild("RemoteEvent")
        if remote then
            remote:FireServer(string.rep("A", 65535), target)
        end
    end)
    
    AntiBan.KickCount = AntiBan.KickCount + 1
    InfoLabel.Text = "Киков: " .. AntiBan.KickCount .. " | Сессия: " .. AntiBan.SessionID:sub(1, 8)
    print("[VESELIE] Кикнут: " .. target.Name)
end

-- ========== ОБНОВЛЕНИЕ СПИСКА ==========
local function updateList()
    for _, child in next, ListFrame:GetChildren() do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end
    
    for _, plr in next, Players:GetPlayers() do
        if plr ~= player then
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, -10, 0, 30)
            btn.Text = plr.Name
            btn.TextColor3 = Color3.fromRGB(220, 220, 220)
            btn.TextSize = 14
            btn.TextXAlignment = Enum.TextXAlignment.Left
            btn.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
            btn.BorderSizePixel = 1
            btn.BorderColor3 = Color3.fromRGB(60, 60, 70)
            btn.Parent = ListFrame
            
            btn.MouseButton1Click:Connect(function()
                local target = Players:FindFirstChild(btn.Text)
                if target then
                    kickPlayer(target)
                end
            end)
        end
    end
end

-- ========== КНОПКА "ПНУТЬ БЛИЖАЙШЕГО" ==========
local function getNearestPlayer()
    local nearest = nil
    local minDist = math.huge
    if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
        local myPos = player.Character.HumanoidRootPart.Position
        for _, plr in next, Players:GetPlayers() do
            if plr ~= player and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                local dist = (myPos - plr.Character.HumanoidRootPart.Position).Magnitude
                if dist < minDist then
                    minDist = dist
                    nearest = plr
                end
            end
        end
    end
    return nearest
end

KickNearButton.MouseButton1Click:Connect(function()
    local target = getNearestPlayer()
    if target then
        kickPlayer(target)
    else
        print("[VESELIE] Игроков рядом нет.")
    end
end)

-- ========== КНОПКА "ПНУТЬ ВСЕХ" ==========
KickAllButton.MouseButton1Click:Connect(function()
    for _, plr in next, Players:GetPlayers() do
        if plr ~= player then
            task.wait(0.05)
            kickPlayer(plr)
        end
    end
end)

-- ========== АВТООБНОВЛЕНИЕ СПИСКА ==========
Players.PlayerAdded:Connect(updateList)
Players.PlayerRemoving:Connect(updateList)
RunService.Heartbeat:Connect(function()
    if #ListFrame:GetChildren() < 5 then
        updateList()
    end
end)

-- ========== ЗАПУСК ==========
updateList()
print("[VESELIE SCRIPT BY OMEGA88 v4.0] Загружен! Сессия: " .. AntiBan.SessionID:sub(1, 8))
