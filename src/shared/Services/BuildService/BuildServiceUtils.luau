local TS = game:GetService("TweenService")
local RS = game:GetService("ReplicatedStorage")

local buildings = RS:WaitForChild("Assets"):WaitForChild("Buildings")

local BuildServiceUtils = {}

local activeTweens = {}

local TWEEN_DURATION = 0.08

local codeTranslations: { [string]: string } = {
	NOT_ENOUGH_CASH = "Not enough cash!",
	INVALID_BUILDING = "(THIS IS A BUG) Invalid building!",
	CELL_OCCUPIED = "Cell occupied",
	CELL_LOCKED = "You haven't unlocked this plot yet",
}

function BuildServiceUtils.translateCode(code: string): string?
	if not code then
		return nil
	end
	if code == "SUCCESS" then
		return nil
	else
		return codeTranslations[code]
	end
end

function BuildServiceUtils.createHighlight(): Highlight
	local highlight = Instance.new("Highlight")
	highlight.OutlineColor = Color3.fromRGB(255, 0, 0)

	return highlight
end

function BuildServiceUtils.createGhostModel(buildingId: string): Model
	local ghostModel = buildings:FindFirstChild(buildingId):Clone()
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

	ghostModel.Parent = workspace
	return ghostModel
end

function BuildServiceUtils.tweenModel(model: Model, targetCFrame: CFrame, onComplete: (() -> ())?): ()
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

		if onComplete then
			onComplete()
		end

		if activeTweens[model] == tween then
			activeTweens[model] = nil
		end
	end)
end

return table.freeze(BuildServiceUtils)
