local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local React = require(ReplicatedStorage.Packages.React)
local Components = script.Parent.Parent.Components
local BuildingDefinitions = require(ReplicatedStorage.Shared.Modules.BuildingDefinitions)
local BuildServiceClient = require(ReplicatedStorage.Shared.Services.BuildService.BuildServiceClient)
local ImageIds = require(script.Parent.Parent.Assets.ImageIds)
local AnimatedButton = require(script.Parent.Parent.Primitives.AnimatedButton)

local useRef = React.useRef
local useState = React.useState
local useEffect = React.useEffect

local BuildingTile = require(Components:WaitForChild("BuildingTile"))

local createElement = React.createElement

return function()
	local scrollingChildren = {
		ListLayout = createElement("UIListLayout", {
			Padding = UDim.new(0.02, 0),
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	}

	for _, def in pairs(BuildingDefinitions.Definitions) do
		scrollingChildren[`Building_{def.Id}`] = createElement(BuildingTile, {
			buildingId = def.Id,
			name = def.Name,
			cost = def.Cost,

			onPlace = function(selectedBuildingId: string)
				BuildServiceClient:switchBuilding(selectedBuildingId)
			end,
		})
	end

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundTransparency = 0.2,
		Position = UDim2.fromScale(0.5, 1),
		Size = UDim2.fromScale(0.5, 0.25),
		BackgroundColor3 = Color3.fromRGB(80, 80, 88),
	}, {
		Corner = createElement("UICorner", {
			BottomLeftRadius = UDim.new(0, 0),
			BottomRightRadius = UDim.new(0, 0),
			TopLeftRadius = UDim.new(0.1, 0),
			TopRightRadius = UDim.new(0.1, 0),
		}),
		Stroke = createElement("UIStroke", {
			Color = Color3.fromRGB(0, 0, 0),
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
			Thickness = 0.019,
		}),
		ScrollingFrame = createElement("ScrollingFrame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 0.35),
			CanvasSize = UDim2.fromScale(1, 0),
		}, {
			ListLayout = createElement("UIListLayout", {
				Padding = UDim.new(0.02, 0),
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			DestroyBtn = createElement(AnimatedButton, {
				buttonType = "ImageButton",

				size = UDim2.fromScale(0.1, 0.95),
				hoverScale = 1.1,
				pressedScale = 0.88,

				buttonProps = {
					Image = ImageIds.destroyBtn,
					BackgroundTransparency = 1,
					ScaleType = Enum.ScaleType.Fit,
				},
				onActivated = function()
					BuildServiceClient:startDestroying()
				end,
			}),
		}),
		TilesContainer = createElement("ScrollingFrame", {
			AnchorPoint = Vector2.new(0, 1),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.fromScale(1, 0.65),

			CanvasSize = UDim2.fromScale(2, 0),

			ScrollBarThickness = 4,
			ScrollingDirection = Enum.ScrollingDirection.X,
			ClipsDescendants = true,
		}, scrollingChildren),
	})
end

