-- === Custom Chat для Чита ===
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Главная панель
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CheatCustomChat"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = PlayerGui

-- Кнопка открытия чата (как в читах)
local ToggleButton = Instance.new("TextButton")
ToggleButton.Size = UDim2.new(0, 180, 0, 40)
ToggleButton.Position = UDim2.new(0, 20, 0, 100)
ToggleButton.BackgroundColor3 = Color3.fromRGB(0, 120, 215)
ToggleButton.Text = "Открыть Чат"
ToggleButton.TextColor3 = Color3.new(1,1,1)
ToggleButton.Font = Enum.Font.GothamBold
ToggleButton.TextSize = 16
ToggleButton.Parent = ScreenGui

Instance.new("UICorner", ToggleButton).CornerRadius = UDim.new(0, 8)

-- Основное окно чата
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 420, 0, 520)
MainFrame.Position = UDim2.new(0.5, -210, 0.5, -260)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
MainFrame.Visible = false
MainFrame.Parent = ScreenGui

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 40)
TitleBar.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
TitleBar.Parent = MainFrame

Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0, 10)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -100, 1, 0)
Title.BackgroundTransparency = 1
Title.Text = "   Custom Chat"
Title.TextColor3 = Color3.new(1,1,1)
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TitleBar

-- Кнопка закрытия
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 80, 1, 0)
CloseBtn.Position = UDim2.new(1, -80, 0, 0)
CloseBtn.BackgroundTransparency = 1
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(255, 80, 80)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Parent = TitleBar

-- Лог чата
local ChatLog = Instance.new("ScrollingFrame")
ChatLog.Size = UDim2.new(1, -20, 1, -110)
ChatLog.Position = UDim2.new(0, 10, 0, 45)
ChatLog.BackgroundTransparency = 1
ChatLog.ScrollBarThickness = 6
ChatLog.Parent = MainFrame

local UIList = Instance.new("UIListLayout", ChatLog)
UIList.Padding = UDim.new(0, 5)
UIList.SortOrder = Enum.SortOrder.LayoutOrder

-- Поле ввода
local InputFrame = Instance.new("Frame")
InputFrame.Size = UDim2.new(1, -20, 0, 45)
InputFrame.Position = UDim2.new(0, 10, 1, -55)
InputFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
InputFrame.Parent = MainFrame
Instance.new("UICorner", InputFrame).CornerRadius = UDim.new(0, 8)

local InputBox = Instance.new("TextBox")
InputBox.Size = UDim2.new(1, -160, 1, -10)
InputBox.Position = UDim2.new(0, 10, 0, 5)
InputBox.PlaceholderText = "Напиши сообщение..."
InputBox.BackgroundTransparency = 1
InputBox.TextColor3 = Color3.new(1,1,1)
InputBox.Font = Enum.Font.Gotham
InputBox.TextSize = 16
InputBox.Parent = InputFrame

local ModeBtn = Instance.new("TextButton")
ModeBtn.Size = UDim2.new(0, 130, 1, -10)
ModeBtn.Position = UDim2.new(1, -140, 0, 5)
ModeBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
ModeBtn.Text = "Глобальный"
ModeBtn.TextColor3 = Color3.new(1,1,1)
ModeBtn.Font = Enum.Font.GothamBold
ModeBtn.Parent = InputFrame
Instance.new("UICorner", ModeBtn).CornerRadius = UDim.new(0, 6)

local isGlobal = true
local selectedPlayer = nil

local function AddMessage(sender, msg, private)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -10, 0, 0)
    frame.AutomaticSize = Enum.AutomaticSize.Y
    frame.BackgroundTransparency = 1
    frame.Parent = ChatLog

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1,0,0,0)
    label.AutomaticSize = Enum.AutomaticSize.Y
    label.BackgroundTransparency = 1
    label.RichText = true
    label.TextWrapped = true
    label.Font = Enum.Font.Gotham
    label.TextSize = 16
    label.TextXAlignment = Enum.TextXAlignment.Left

    if private then
        label.Text = `<font color="#ff6666">[ЛС] {sender}</font>: {msg}`
    else
        label.Text = `<font color="#00ccff">[{sender}]</font>: {msg}`
    end
    label.Parent = frame

    ChatLog.CanvasSize = UDim2.new(0,0,0,UIList.AbsoluteContentSize.Y)
    ChatLog.CanvasPosition = Vector2.new(0, ChatLog.CanvasSize.Y.Offset)
end

-- Отправка сообщения
local function Send()
    local text = InputBox.Text
    if text == "" then return end

    if isGlobal then
        game.ReplicatedStorage.DefaultChatSystemChatEvents.SayMessageRequest:FireServer(text, "All")
        AddMessage(LocalPlayer.Name, text, false)
    elseif selectedPlayer then
        game.ReplicatedStorage.DefaultChatSystemChatEvents.SayMessageRequest:FireServer("/w "..selectedPlayer.." "..text, "All")
        AddMessage(LocalPlayer.Name .. " → " .. selectedPlayer, text, true)
    else
        AddMessage("Система", "Выбери игрока (/pm Ник)", true)
    end

    InputBox.Text = ""
end

InputBox.FocusLost:Connect(function(enter) if enter then Send() end end)

-- Переключение режима
ModeBtn.MouseButton1Click:Connect(function()
    isGlobal = not isGlobal
    ModeBtn.Text = isGlobal and "Глобальный" or "Личный"
    ModeBtn.BackgroundColor3 = isGlobal and Color3.fromRGB(0,170,255) or Color3.fromRGB(220,50,50)
end)

-- Команда /pm
InputBox:GetPropertyChangedSignal("Text"):Connect(function()
    local txt = InputBox.Text:lower()
    if txt:find("^/pm ") then
        local name = InputBox.Text:sub(5)
        if #name > 1 then
            selectedPlayer = name
            AddMessage("Система", "ЛС → " .. name, false)
            InputBox.Text = ""
        end
    end
end)

-- Управление панелью
ToggleButton.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
    ToggleButton.Text = MainFrame.Visible and "Закрыть Чат" or "Открыть Чат"
end)

CloseBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    ToggleButton.Text = "Открыть Чат"
end)

-- Горячая клавиша (Insert)
UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.Insert then
        MainFrame.Visible = not MainFrame.Visible
        ToggleButton.Text = MainFrame.Visible and "Закрыть Чат" or "Открыть Чат"
    end
end)

AddMessage("Система", "Чат загружен! Insert — открыть/закрыть", false)
AddMessage("Система", "Для ЛС: кнопка «Личный» + /pm Ник", false)

print("Custom Chat Panel для чита загружена!")
