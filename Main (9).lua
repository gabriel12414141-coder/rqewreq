local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Remove interface anterior
local oldGui = playerGui:FindFirstChild("FruitFinder")
if oldGui then
	oldGui:Destroy()
end

-- =====================================================
-- GUI
-- =====================================================

local gui = Instance.new("ScreenGui")
gui.Name = "FruitFinder"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(350, 400)
frame.Position = UDim2.fromOffset(25, 100)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
frame.BorderSizePixel = 0
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = frame

-- =====================================================
-- TÍTULO
-- =====================================================

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 50)
title.BackgroundTransparency = 1
title.Text = "🍎 FRUTAS SPAWNADAS"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextSize = 21
title.Font = Enum.Font.GothamBold
title.Parent = frame

-- =====================================================
-- LISTA
-- =====================================================

local list = Instance.new("ScrollingFrame")
list.Position = UDim2.fromOffset(10, 60)
list.Size = UDim2.new(1, -20, 1, -70)
list.BackgroundTransparency = 1
list.BorderSizePixel = 0
list.ScrollBarThickness = 6
list.Parent = frame

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.Parent = list

-- =====================================================
-- DETECTAR "FRUIT"
-- =====================================================

local function isFruit(obj)

	-- Procura exatamente "Fruit" dentro do nome.
	-- Exemplo:
	-- Dragon Fruit
	-- Dough Fruit
	-- Kitsune Fruit

	return string.find(
		obj.Name:lower(),
		"fruit",
		1,
		true
	) ~= nil
end

-- =====================================================
-- PEGAR PARTE DA FRUTA
-- =====================================================

local function getAdornee(obj)

	if obj:IsA("BasePart") then
		return obj
	end

	if obj:IsA("Model") then

		if obj.PrimaryPart then
			return obj.PrimaryPart
		end

		return obj:FindFirstChildWhichIsA(
			"BasePart",
			true
		)
	end

	return nil
end

-- =====================================================
-- NOME ACIMA DA FRUTA
-- =====================================================

local function createNameTag(fruit)

	local adornee = getAdornee(fruit)

	if not adornee then
		return
	end

	if adornee:FindFirstChild("FruitNameTag") then
		return
	end

	local billboard = Instance.new("BillboardGui")

	billboard.Name = "FruitNameTag"
	billboard.Adornee = adornee
	billboard.Size = UDim2.fromOffset(220, 50)
	billboard.StudsOffset = Vector3.new(0, 4, 0)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 1000
	billboard.Parent = adornee

	local text = Instance.new("TextLabel")

	text.Size = UDim2.fromScale(1, 1)
	text.BackgroundTransparency = 1

	-- MOSTRA O NOME REAL
	text.Text = fruit.Name

	text.TextColor3 = Color3.new(1, 1, 1)
	text.TextStrokeTransparency = 0
	text.TextStrokeColor3 = Color3.new(0, 0, 0)
	text.TextScaled = true
	text.Font = Enum.Font.GothamBold
	text.Parent = billboard

end

-- =====================================================
-- ATUALIZAR
-- =====================================================

local function update()

	for _, child in ipairs(list:GetChildren()) do
		if child:IsA("TextLabel") then
			child:Destroy()
		end
	end

	local fruits = {}

	-- Procura TODO o Workspace
	for _, obj in ipairs(workspace:GetDescendants()) do

		if (obj:IsA("Model") or obj:IsA("BasePart"))
			and isFruit(obj) then

			table.insert(fruits, obj)

		end

	end

	if #fruits == 0 then

		local empty = Instance.new("TextLabel")

		empty.Size = UDim2.new(1, -5, 0, 45)
		empty.BackgroundTransparency = 1
		empty.Text = "Nenhuma fruta spawnada."
		empty.TextColor3 = Color3.fromRGB(180, 180, 180)
		empty.TextSize = 16
		empty.Font = Enum.Font.Gotham
		empty.Parent = list

	else

		for _, fruit in ipairs(fruits) do

			-- Nome acima da fruta
			createNameTag(fruit)

			-- Nome no painel
			local item = Instance.new("TextLabel")

			item.Size = UDim2.new(1, -5, 0, 45)
			item.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
			item.BorderSizePixel = 0

			item.Text = "🍎  " .. fruit.Name

			item.TextColor3 = Color3.new(1, 1, 1)
			item.TextSize = 17
			item.Font = Enum.Font.GothamBold
			item.TextXAlignment = Enum.TextXAlignment.Left
			item.Parent = list

			local itemCorner = Instance.new("UICorner")
			itemCorner.CornerRadius = UDim.new(0, 8)
			itemCorner.Parent = item

		end

	end

	list.CanvasSize = UDim2.new(
		0,
		0,
		0,
		layout.AbsoluteContentSize.Y + 10
	)

end

-- =====================================================
-- DETECTAR FRUTA NOVA
-- =====================================================

workspace.DescendantAdded:Connect(function(obj)

	task.wait(0.1)

	if (obj:IsA("Model") or obj:IsA("BasePart"))
		and isFruit(obj) then

		createNameTag(obj)
		update()

	end

end)

-- =====================================================
-- DETECTAR FRUTA REMOVIDA
-- =====================================================

workspace.DescendantRemoving:Connect(function(obj)

	if (obj:IsA("Model") or obj:IsA("BasePart"))
		and isFruit(obj) then

		task.defer(update)

	end

end)

-- =====================================================
-- ARRASTAR PAINEL
-- =====================================================

local dragging = false
local dragStart
local startPosition

title.InputBegan:Connect(function(input)

	if input.UserInputType == Enum.UserInputType.MouseButton1 then

		dragging = true
		dragStart = input.Position
		startPosition = frame.Position

	end

end)

UserInputService.InputChanged:Connect(function(input)

	if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then

		local delta = input.Position - dragStart

		frame.Position = UDim2.new(
			startPosition.X.Scale,
			startPosition.X.Offset + delta.X,

			startPosition.Y.Scale,
			startPosition.Y.Offset + delta.Y
		)

	end

end)

UserInputService.InputEnded:Connect(function(input)

	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = false
	end

end)

-- =====================================================
-- INICIALIZAÇÃO
-- =====================================================

update()

task.spawn(function()

	while gui.Parent do

		task.wait(2)
		update()

	end

end)