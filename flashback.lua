-- ===================================================
-- FLASHBACK SCRIPT v3.0 (ROBLOX LUA)
-- Работает через любой Luau-экзекьютор (Synapse/Krnl/Delta)
-- Принцип: сохраняем CFrame, при клике восстанавливаем.
-- ===================================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser") -- для имитации ввода (опционально)

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")

-- Переменная для хранения "точки возврата"
local savedPosition = nil
local flashbackActive = true

-- Создаём GUI-кнопку (ScreenGui)
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "FlashbackGUI"
screenGui.Parent = player.PlayerGui

local button = Instance.new("TextButton")
button.Size = UDim2.new(0, 160, 0, 50)
button.Position = UDim2.new(0.85, -80, 0.85, -25)
button.Text = "⚡ FLASHBACK ⚡"
button.TextScaled = true
button.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
button.BorderColor3 = Color3.fromRGB(255, 200, 0)
button.BorderSizePixel = 3
button.TextColor3 = Color3.fromRGB(255, 255, 255)
button.Parent = screenGui

-- Индикатор статуса (маленькая точка)
local statusDot = Instance.new("Frame")
statusDot.Size = UDim2.new(0, 15, 0, 15)
statusDot.Position = UDim2.new(0, 5, 0, 5)
statusDot.BackgroundColor3 = Color3.fromRGB(0, 255, 0) -- зелёный = готов
statusDot.BorderSizePixel = 0
statusDot.Parent = button

-- Функция обновления позиции (сохраняем текущий CFrame)
local function saveCurrentPosition()
    if character and character.PrimaryPart then
        savedPosition = character.PrimaryPart.CFrame
        statusDot.BackgroundColor3 = Color3.fromRGB(0, 255, 0) -- зелёный
        print("[Flashback] Позиция сохранена: " .. tostring(savedPosition))
    else
        warn("[Flashback] Персонаж или PrimaryPart отсутствует")
    end
end

-- Функция телепорта к сохранённой точке
local function teleportToSaved()
    if not savedPosition then
        print("[Flashback] Нет сохранённой позиции. Нажмите 'Сохранить' или подождите авто-сохранения")
        return
    end
    
    if character and character.PrimaryPart then
        -- Отключаем коллизии на мгновение (чтобы не застревать)
        local primaryPart = character.PrimaryPart
        primaryPart.CFrame = savedPosition
        
        -- Дополнительно: обнуляем скорость (чтобы не улететь по инерции)
        if humanoid then
            humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
            humanoid:SetStateEnabled(Enum.HumanoidStateType.Running, false)
            humanoid.Sit = true
            wait(0.05)
            humanoid.Sit = false
            humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
            humanoid:SetStateEnabled(Enum.HumanoidStateType.Running, true)
        end
        
        print("[Flashback] Телепорт выполнен к: " .. tostring(savedPosition))
        
        -- Визуальный фидбек (мигание)
        statusDot.BackgroundColor3 = Color3.fromRGB(255, 255, 0)
        wait(0.2)
        statusDot.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
    else
        warn("[Flashback] Нет PrimaryPart для телепорта")
    end
end

-- Обработчик кнопки (клик)
button.MouseButton1Click:Connect(function()
    teleportToSaved()
end)

-- Обработчик горячих клавиш (для удобства)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    if input.KeyCode == Enum.KeyCode.F1 then
        saveCurrentPosition()
    elseif input.KeyCode == Enum.KeyCode.F2 then
        teleportToSaved()
    elseif input.KeyCode == Enum.KeyCode.F3 then
        -- экстренный сброс (очистка сохранённой точки)
        savedPosition = nil
        statusDot.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
        print("[Flashback] Точка сброшена")
    end
end)

-- Авто-сохранение каждые 3 секунды (чтобы всегда была свежая точка)
spawn(function()
    while flashbackActive do
        wait(3)
        saveCurrentPosition()
    end
end)

-- Обновление при перерождении персонажа
player.CharacterAdded:Connect(function(newChar)
    character = newChar
    humanoid = character:WaitForChild("Humanoid")
    wait(0.5)
    saveCurrentPosition()
    print("[Flashback] Персонаж обновлён, позиция сохранена")
end)

-- Дополнительно: если ты упал, но забыл нажать F2 — 
-- скрипт может сам отслеживать падение (по вертикальной скорости)
-- и делать авто-флешбек при падении более чем на 20 студий.
-- Раскомментируй, если нужно:
--[[
RunService.Heartbeat:Connect(function()
    if character and character.PrimaryPart and humanoid then
        local velocity = character.PrimaryPart.Velocity
        if velocity.Y < -50 then -- падает со скоростью > 50 студий/сек
            -- если высота изменилась более чем на 30 студий за последние 0.5с
            -- то делаем телепорт
            teleportToSaved()
        end
    end
end)
--]]

print("[+] Flashback Script загружен. Используй F1 (сохранить), F2 (телепорт), F3 (сброс) или жми кнопку на экране.")
