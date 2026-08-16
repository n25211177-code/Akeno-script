--[[
	AKENO CLIENT - RAGDOLL ENGINE
	
	Визуальное оформление: из MM2 GitHub
	Функционал: наш AUTO TROLL v7.0
	Переделано под AKENO CLIENTO дизайн
]]

repeat task.wait() until game:IsLoaded()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local playerGui = LocalPlayer:WaitForChild("PlayerGui")

-- НАСТРОЙКИ
local SelectedCharacter = nil
local IsFlying = false
local FlySpeed = 0.5
local MinDistance = 1
local MaxDistance = 8
local CurrentDistance = MaxDistance
local Direction = -1
local SearchQuery = ""

print("✓ AKENO CLIENT - RAGDOLL ENGINE LOADING")

-- =====================================================================
-- GUI - AKENO STYLE
-- =====================================================================

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AkenoClient"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = playerGui

-- ГЛАВНОЕ ОКНО
local Main = Instance.new("Frame")
Main.Name = "MainWindow"
Main.Size = UDim2.new(0, 380, 0, 600)
Main.Position = UDim2.new(0, 20, 0, 20)
Main.BackgroundColor3 = Color3.fromRGB(15, 15, 22)
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.Parent = ScreenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 14)
mainCorner.Parent = Main

-- WATERMARK (как в AKENO)
local Watermark = Instance.new("TextLabel")
Watermark.Name = "Watermark"
Watermark.Size = UDim2.new(0, 250, 0, 28)
Watermark.Position = UDim2.new(0, 15, 0, 12)
Watermark.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
Watermark.BackgroundTransparency = 0.2
Watermark.Text = "⚡ AKENO CLIENT v1.0"
Watermark.TextColor3 = Color3.fromRGB(120, 150, 255)
Watermark.Font = Enum.Font.GothamBold
Watermark.TextSize = 14
Watermark.BorderSizePixel = 0
Watermark.Parent = ScreenGui

local watermarkCorner = Instance.new("UICorner")
watermarkCorner.CornerRadius = UDim.new(0, 8)
watermarkCorner.Parent = Watermark

-- ЗАГОЛОВОК МЕНЮ
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 50)
Header.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
Header.BorderSizePixel = 0
Header.Parent = Main

local headerCorner = Instance.new("UICorner")
headerCorner.CornerRadius = UDim.new(0, 14)
headerCorner.Parent = Header

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 1, 0)
Title.BackgroundTransparency = 1
Title.Text = "AUTO TROLL MENU"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 16
Title.Parent = Header

-- СТАТУС ПАНЕЛЬ
local StatusPanel = Instance.new("Frame")
StatusPanel.Size = UDim2.new(1, -30, 0, 50)
StatusPanel.Position = UDim2.new(0, 15, 0, 65)
StatusPanel.BackgroundColor3 = Color3.fromRGB(30, 30, 42)
StatusPanel.BorderSizePixel = 0
StatusPanel.Parent = Main

local statusCorner = Instance.new("UICorner")
statusCorner.CornerRadius = UDim.new(0, 10)
statusCorner.Parent = StatusPanel

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(0.5, 0, 1, 0)
StatusLabel.Position = UDim2.new(0, 10, 0, 0)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Status: IDLE"
StatusLabel.TextColor3 = Color3.fromRGB(255, 200, 100)
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.TextSize = 11
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.Parent = StatusPanel

local SelectedLabel = Instance.new("TextLabel")
SelectedLabel.Size = UDim2.new(0.5, 0, 1, 0)
SelectedLabel.Position = UDim2.new(0.5, 0, 0, 0)
SelectedLabel.BackgroundTransparency = 1
SelectedLabel.Text = "Selected: NONE"
SelectedLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
SelectedLabel.Font = Enum.Font.Gotham
SelectedLabel.TextSize = 11
SelectedLabel.TextXAlignment = Enum.TextXAlignment.Right
SelectedLabel.Parent = StatusPanel

-- ПОИСК И REFRESH
local SearchContainer = Instance.new("Frame")
SearchContainer.Size = UDim2.new(1, -30, 0, 40)
SearchContainer.Position = UDim2.new(0, 15, 0, 125)
SearchContainer.BackgroundTransparency = 1
SearchContainer.Parent = Main

local RefreshBtn = Instance.new("TextButton")
RefreshBtn.Size = UDim2.new(0, 100, 1, 0)
RefreshBtn.BackgroundColor3 = Color3.fromRGB(100, 150, 200)
RefreshBtn.Text = "🔄 REFRESH"
RefreshBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
RefreshBtn.Font = Enum.Font.GothamBold
RefreshBtn.TextSize = 10
RefreshBtn.BorderSizePixel = 0
RefreshBtn.Parent = SearchContainer

local refreshCorner = Instance.new("UICorner")
refreshCorner.CornerRadius = UDim.new(0, 6)
refreshCorner.Parent = RefreshBtn

local SearchBox = Instance.new("TextBox")
SearchBox.Size = UDim2.new(1, -110, 1, 0)
SearchBox.Position = UDim2.new(0, 105, 0, 0)
SearchBox.BackgroundColor3 = Color3.fromRGB(35, 35, 48)
SearchBox.TextColor3 = Color3.fromRGB(255, 255, 255)
SearchBox.PlaceholderText = "🔍 Search..."
SearchBox.PlaceholderColor3 = Color3.fromRGB(150, 150, 150)
SearchBox.Font = Enum.Font.Gotham
SearchBox.TextSize = 11
SearchBox.BorderSizePixel = 0
SearchBox.Parent = SearchContainer

local searchCorner = Instance.new("UICorner")
searchCorner.CornerRadius = UDim.new(0, 6)
searchCorner.Parent = SearchBox

-- СПИСОК ИГРОКОВ
local ScrollFrame = Instance.new("ScrollingFrame")
ScrollFrame.Size = UDim2.new(1, -30, 0, 250)
ScrollFrame.Position = UDim2.new(0, 15, 0, 175)
ScrollFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
ScrollFrame.BorderSizePixel = 0
ScrollFrame.ScrollBarThickness = 4
ScrollFrame.ScrollBarImageColor3 = Color3.fromRGB(100, 150, 255)
ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
ScrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
ScrollFrame.Parent = Main

local scrollCorner = Instance.new("UICorner")
scrollCorner.CornerRadius = UDim.new(0, 10)
scrollCorner.Parent = ScrollFrame

local ListLayout = Instance.new("UIListLayout")
ListLayout.Padding = UDim.new(0, 4)
ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
ListLayout.Parent = ScrollFrame

-- КНОПКИ ДЕЙСТВИЙ
local ButtonContainer = Instance.new("Frame")
ButtonContainer.Size = UDim2.new(1, -30, 0, 110)
ButtonContainer.Position = UDim2.new(0, 15, 0, 435)
ButtonContainer.BackgroundTransparency = 1
ButtonContainer.Parent = Main

local SelectBtn = Instance.new("TextButton")
SelectBtn.Size = UDim2.new(1, 0, 0, 32)
SelectBtn.Position = UDim2.new(0, 0, 0, 0)
SelectBtn.BackgroundColor3 = Color3.fromRGB(150, 200, 100)
SelectBtn.Text = "✅ SELECT PLAYER"
SelectBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
SelectBtn.Font = Enum.Font.GothamBold
SelectBtn.TextSize = 12
SelectBtn.BorderSizePixel = 0
SelectBtn.Parent = ButtonContainer

local selectCorner = Instance.new("UICorner")
selectCorner.CornerRadius = UDim.new(0, 8)
selectCorner.Parent = SelectBtn

local StartBtn = Instance.new("TextButton")
StartBtn.Size = UDim2.new(1, 0, 0, 35)
StartBtn.Position = UDim2.new(0, 0, 0, 37)
StartBtn.BackgroundColor3 = Color3.fromRGB(100, 200, 100)
StartBtn.Text = "▶️ START AUTO TROLL"
StartBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
StartBtn.Font = Enum.Font.GothamBold
StartBtn.TextSize = 12
StartBtn.BorderSizePixel = 0
StartBtn.Parent = ButtonContainer

local startCorner = Instance.new("UICorner")
startCorner.CornerRadius = UDim.new(0, 8)
startCorner.Parent = StartBtn

local StopBtn = Instance.new("TextButton")
StopBtn.Size = UDim2.new(1, 0, 0, 35)
StopBtn.Position = UDim2.new(0, 0, 0, 75)
StopBtn.BackgroundColor3 = Color3.fromRGB(255, 100, 100)
StopBtn.Text = "⏹️ STOP"
StopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
StopBtn.Font = Enum.Font.GothamBold
StopBtn.TextSize = 12
StopBtn.BorderSizePixel = 0
StopBtn.Parent = ButtonContainer

local stopCorner = Instance.new("UICorner")
stopCorner.CornerRadius = UDim.new(0, 8)
stopCorner.Parent = StopBtn

-- =====================================================================
-- ФУНКЦИИ
-- =====================================================================

local LastSelectedBtn = nil

local function UpdatePlayerList()
	for _, child in ipairs(ScrollFrame:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end

	local playerCount = 0
	local search = SearchQuery:lower()
	local characterList = {}

	-- ИЩЕМ ВСЕХ В WORKSPACE
	for _, model in ipairs(Workspace:GetChildren()) do
		if model:IsA("Model") then
			local humanoid = model:FindFirstChildOfClass("Humanoid")
			local humanoidRoot = model:FindFirstChild("HumanoidRootPart")
			
			if humanoid and humanoidRoot then
				local owner = Players:FindFirstChild(model.Name)
				if owner and owner ~= LocalPlayer then
					table.insert(characterList, {
						Name = model.Name,
						Character = model,
						Player = owner
					})
				end
			end
		end
	end

	table.sort(characterList, function(a, b)
		return a.Name < b.Name
	end)

	for _, charData in ipairs(characterList) do
		local charName = charData.Name:lower()
		
		if search == "" or charName:find(search, 1, true) then
			playerCount = playerCount + 1

			local btn = Instance.new("TextButton")
			btn.Size = UDim2.new(1, -8, 0, 32)
			btn.Position = UDim2.fromOffset(4, 0)
			btn.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
			btn.Text = charData.Name
			btn.TextColor3 = Color3.fromRGB(255, 255, 255)
			btn.Font = Enum.Font.Gotham
			btn.TextSize = 11
			btn.BorderSizePixel = 0
			btn.Parent = ScrollFrame
			btn.AutoButtonColor = false

			local btnCorner = Instance.new("UICorner")
			btnCorner.CornerRadius = UDim.new(0, 6)
			btnCorner.Parent = btn

			btn.MouseButton1Click:Connect(function()
				if LastSelectedBtn then
					LastSelectedBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
				end

				btn.BackgroundColor3 = Color3.fromRGB(100, 150, 255)
				LastSelectedBtn = btn
				SelectedCharacter = charData.Character
				SelectedLabel.Text = "Selected: " .. charData.Name

				print("✓ Selected: " .. charData.Name)
			end)

			if SelectedCharacter and SelectedCharacter == charData.Character then
				btn.BackgroundColor3 = Color3.fromRGB(100, 150, 255)
				LastSelectedBtn = btn
			end
		end
	end
end

-- ПОИСК
SearchBox.Changed:Connect(function(property)
	if property == "Text" then
		SearchQuery = SearchBox.Text
		UpdatePlayerList()
	end
end)

-- REFRESH
RefreshBtn.MouseButton1Click:Connect(function()
	UpdatePlayerList()
	print("✓ Player list refreshed!")
end)

-- SELECT
SelectBtn.MouseButton1Click:Connect(function()
	if not SelectedCharacter then
		print("❌ Select a player first!")
		return
	end
	print("✓ Player confirmed: " .. SelectedCharacter.Name)
end)

-- АВТОЛЕТ
local function DoAutoTroll()
	if not SelectedCharacter or not SelectedCharacter.Parent then
		IsFlying = false
		return
	end

	local myChar = LocalPlayer.Character
	if not myChar then return end

	local myRoot = myChar:FindFirstChild("HumanoidRootPart")
	local humanoid = myChar:FindFirstChildOfClass("Humanoid")

	if not myRoot or not humanoid then return end

	humanoid.PlatformStand = true

	local targetRoot = SelectedCharacter:FindFirstChild("HumanoidRootPart")
	if not targetRoot then return end

	CurrentDistance = CurrentDistance + (Direction * FlySpeed)

	if CurrentDistance <= MinDistance then
		Direction = 1
		CurrentDistance = MinDistance
	end

	if CurrentDistance >= MaxDistance then
		Direction = -1
		CurrentDistance = MaxDistance
	end

	local behindOffset = -targetRoot.CFrame.LookVector * CurrentDistance
	local finalPos = targetRoot.Position + behindOffset

	myRoot.CFrame = CFrame.new(finalPos, targetRoot.Position)
	myRoot.Velocity = Vector3.new(0, 0, 0)

	for _, part in ipairs(myChar:GetDescendants()) do
		if part:IsA("BasePart") then
			part.Velocity = Vector3.new(0, 0, 0)
			part.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
		end
	end
end

-- СОБЫТИЯ КНОПОК
StartBtn.MouseButton1Click:Connect(function()
	if not SelectedCharacter then
		print("❌ Select a player first!")
		return
	end

	IsFlying = true
	CurrentDistance = MaxDistance
	Direction = -1

	StatusLabel.Text = "Status: RUNNING ✓"
	StatusLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
	StartBtn.Text = "▶️ RUNNING..."
	StartBtn.BackgroundColor3 = Color3.fromRGB(50, 200, 50)

	print("✓✓✓ AUTO TROLL STARTED ✓✓✓")
end)

StopBtn.MouseButton1Click:Connect(function()
	IsFlying = false

	StatusLabel.Text = "Status: STOPPED"
	StatusLabel.TextColor3 = Color3.fromRGB(255, 150, 100)
	StartBtn.Text = "▶️ START AUTO TROLL"
	StartBtn.BackgroundColor3 = Color3.fromRGB(100, 200, 100)

	local humanoid = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.PlatformStand = false
	end

	print("✗ STOPPED")
end)

-- MAIN LOOP
RunService.RenderStepped:Connect(function()
	if IsFlying then
		DoAutoTroll()
	end
end)

-- ОБНОВЛЯЕМ СПИСОК
UpdatePlayerList()

spawn(function()
	while true do
		task.wait(0.3)
		UpdatePlayerList()
	end
end)

print("✓✓✓ AKENO CLIENT - RAGDOLL ENGINE READY ✓✓✓")
