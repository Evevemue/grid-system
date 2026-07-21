local TS = game:GetService("TweenService")
local RS = game:GetService("ReplicatedStorage")

local buildings = RS:WaitForChild("Assets"):WaitForChild("Buildings")

local BuildServiceUtils = {}

local activeTweens = {}

local TWEEN_DURATION = 0.18
local OUTLINE_THICKNESS = 0.12

function BuildServiceUtils.addOutline(model: Model): SelectionBox
	local box = Instance.new("SelectionBox")
	box.Adornee = model
	box.Color3 = Color3.fromRGB(0, 255, 0)
	box.LineThickness = OUTLINE_THICKNESS
	box.Transparency = 0.3
	box.Parent = model
	return box
end

function BuildServiceUtils.createGhostModel(buildingType: string): Model
	local ghostModel = buildings:FindFirstChild(buildingType):Clone()
	for _, part in ghostModel:GetDescendants() do
		if not part:IsA("Part") then
			continue
		end
		if part.Name == "Bounds" then
			continue
		end
		part.Transparency = 0.5
		part.Color = Color3.fromRGB(0, 255, 0)
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
	end

	BuildServiceUtils.addOutline(ghostModel)

	ghostModel.Parent = workspace
	return ghostModel
end

function BuildServiceUtils.tweenModel(model: Model, targetCFrame: CFrame): ()
	local oldTween = activeTweens[model]
	if oldTween then
		oldTween:Cancel()
	end

	local value = Instance.new("CFrameValue")
	value.Value = model:GetPivot()

	local connection = value:GetPropertyChangedSignal("Value"):Connect(function()
		model:PivotTo(value.Value)
	end)

	local tween = TS:Create(
		value,
		TweenInfo.new(TWEEN_DURATION, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Value = targetCFrame }
	)

	activeTweens[model] = tween
	tween:Play()

	tween.Completed:Once(function()
		connection:Disconnect()
		value:Destroy()

		if activeTweens[model] == tween then
			activeTweens[model] = nil
		end
	end)
end

return table.freeze(BuildServiceUtils)
