-- ===================================
-- ESP ДЛЯ MM2 (Убийца, Шериф, Монеты, Пистолет, Мирные)
-- ===================================

-- Состояния ESP
local espStates = {
    murderer = false,
    sheriff = false,
    coins = false,
    gun = false,
    innocent = false
}

local espHighlights = {}

-- Функция для безопасного добавления подсветки
local function addESP(target, color)
    if not target or target:FindFirstChild("MM2_ESP") then return end
    local hl = Instance.new("Highlight")
    hl.Name = "MM2_ESP"
    hl.FillColor = color
    hl.OutlineColor = color
    hl.FillTransparency = 0.35
    hl.OutlineTransparency = 0.2
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Adornee = target
    hl.Parent = target
    table.insert(espHighlights, hl)
end

-- Очистка ESP
local function clearESP(category)
    local toRemove = {}
    for _, hl in ipairs(espHighlights) do
        if hl and hl.Parent then
            if category == "all" or hl:GetAttribute("Category") == category then
                hl:Destroy()
                table.insert(toRemove, hl)
            end
        else
            table.insert(toRemove, hl)
        end
    end
    for _, hl in ipairs(toRemove) do
        local idx = table.find(espHighlights, hl)
        if idx then table.remove(espHighlights, idx) end
    end
end

-- Сканирование игроков (убийца, шериф, мирные)
local function scanPlayers()
    local murdererColor = Color3.fromRGB(255, 0, 0)    -- Красный
    local sheriffColor = Color3.fromRGB(0, 100, 255)   -- Синий
    local innocentColor = Color3.fromRGB(0, 255, 100)  -- Зелёный
    
    for _, plr in ipairs(game.Players:GetPlayers()) do
        if plr == Player then continue end
        local char = plr.Character
        if not char then continue end
        
        -- Ищем атрибуты роли (обычно в MM2 роль хранится в StringValue или Attribute)
        local role = nil
        local roleValue = char:FindFirstChild("Role") or char:FindFirstChild("Murderer") or char:FindFirstChild("Sheriff")
        if roleValue and roleValue:IsA("StringValue") then
            role = roleValue.Value
        elseif roleValue and roleValue:IsA("BoolValue") then
            role = roleValue.Name
        end
        
        -- Фоллбэк: проверяем атрибуты
        if not role then
            role = char:GetAttribute("Role") or char:GetAttribute("Team")
        end
        
        -- Подсветка по роли
        if role == "Murderer" or role == "murderer" then
            if espStates.murderer then addESP(char, murdererColor) end
        elseif role == "Sheriff" or role == "sheriff" then
            if espStates.sheriff then addESP(char, sheriffColor) end
        else
            if espStates.innocent then addESP(char, innocentColor) end
        end
    end
end

-- Сканирование монет
local function scanCoins()
    local coinColor = Color3.fromRGB(255, 215, 0) -- Золотой
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") or obj:IsA("Model") then
            local name = obj.Name:lower()
            if name:find("coin") or name:find("монета") or name:find("loot") then
                addESP(obj, coinColor)
            end
        end
    end
end

-- Сканирование пистолета
local function scanGun()
    local gunColor = Color3.fromRGB(255, 128, 0) -- Оранжевый
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") or obj:IsA("Model") then
            local name = obj.Name:lower()
            if name:find("gun") or name:find("pistol") or name:find("пистолет") or name:find("revolver") or name:find("drop") then
                addESP(obj, gunColor)
            end
        end
    end
end

-- Создание кнопок ESP в меню
local function createESPButton(text, yPos, category, color)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 36)
    btn.Position = UDim2.new(0, 0, 0, yPos)
    btn.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
    btn.BorderSizePixel = 0
    btn.Text = text .. ": ВЫКЛ"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 14
    btn.AutoButtonColor = false
    btn.Parent = ContentFrame
    
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 5)
    btnCorner.Parent = btn
    
    btn.MouseButton1Click:Connect(function()
        espStates[category] = not espStates[category]
        btn.Text = text .. ": " .. (espStates[category] and "ВКЛ" or "ВЫКЛ")
        btn.BackgroundColor3 = espStates[category] and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(45, 45, 50)
        
        if not espStates[category] then
            clearESP(category)
        end
    end)
    
    return btn
end

-- Добавляем кнопки ESP (ниже примера)
createESPButton("🔪 Убийца", 60, "murderer", Color3.fromRGB(255, 0, 0))
createESPButton("🛡️ Шериф", 100, "sheriff", Color3.fromRGB(0, 100, 255))
createESPButton("🪙 Монеты", 140, "coins", Color3.fromRGB(255, 215, 0))
createESPButton("🔫 Пистолет", 180, "gun", Color3.fromRGB(255, 128, 0))
createESPButton("👤 Мирные", 220, "innocent", Color3.fromRGB(0, 255, 100))

-- Цикл обновления ESP
task.spawn(function()
    while true do
        -- Очищаем все текущие подсветки
        clearESP("all")
        
        -- Сканируем по активным категориям
        if espStates.murderer or espStates.sheriff or espStates.innocent then
            scanPlayers()
        end
        if espStates.coins then
            scanCoins()
        end
        if espStates.gun then
            scanGun()
        end
        
        task.wait(0.5)
    end
end)
