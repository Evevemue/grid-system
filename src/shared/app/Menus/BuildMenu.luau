local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Packages.React)
local Components = script.Parent.Parent.Components
local BuildingDefinitions = require(ReplicatedStorage.Shared.Modules.BuildingDefinitions)
local BuildServiceClient = require(ReplicatedStorage.Shared.Services.BuildService.BuildServiceClient)
local UITheme = require(ReplicatedStorage.Shared.Modules.UITheme)
local Card = require(ReplicatedStorage.Shared.app.Components.Card)

local useState = React.useState
local createElement = React.createElement

local BuildingTile = require(Components:WaitForChild("BuildingTile"))
local Colors = UITheme.Colors
local Fonts = UITheme.Fonts

export type CategoryId = "All" | "Roads" | "Residential" | "Commercial" | "Industrial"

local CATEGORIES: { { Id: CategoryId, Name: string, Icon: string } } = {
	{ Id = "All", Name = "All", Icon = "rbxassetid://106826905050755" },
	{ Id = "Roads", Name = "Roads", Icon = "rbxassetid://91514847611920" },
	{ Id = "Residential", Name = "Residential", Icon = "rbxassetid://91962917516617" },
	{ Id = "Commercial", Name = "Commercial", Icon = "rbxassetid://112469943715010" },
	{ Id = "Industrial", Name = "Industrial", Icon = "rbxassetid://97218777524323" },
}

local function matchesCategory(def, categoryId: CategoryId): boolean
	if categoryId == "All" then
		return true
	end
	if categoryId == "Roads" then
		return def.Road ~= nil
	end
	if categoryId == "Residential" then
		return def.Residential ~= nil
	end
	if categoryId == "Commercial" then
		return def.Commercial ~= nil
	end
	if categoryId == "Industrial" then
		return def.Industrial ~= nil
	end
	return false
end

local function SidebarButton(props)
	local isActive = props.selected or props.isActive or false
	local backgroundColor = if isActive
		then props.activeColor or Colors.Primary
		else props.inactiveColor or Colors.Secondary
	local labelColor = if isActive
		then props.activeLabelColor or Colors.White
		else props.inactiveLabelColor or Colors.TextSecondary

	return createElement("TextButton", {
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundColor3 = backgroundColor,
		AutoButtonColor = false,
		Text = "",
		LayoutOrder = props.LayoutOrder,
		[React.Event.MouseButton1Click] = props.onClick,
	}, {
		Corner = createElement("UICorner", { CornerRadius = UITheme.Corners.Small }),
		Stroke = if props.stroke then createElement("UIStroke", props.stroke) else nil,
		Padding = createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 8),
		}),
		Layout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8),
		}),
		Icon = props.iconElement,
		Label = createElement("TextLabel", {
			Size = UDim2.new(1, -26, 0, 18),
			BackgroundTransparency = 1,
			Text = props.labelText or props.name or "",
			TextColor3 = labelColor,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextScaled = true,
			FontFace = Fonts.Medium,
		}, {
			TextSizeConstraint = createElement("UITextSizeConstraint", {
				MaxTextSize = 13,
				MinTextSize = 8,
			}),
		}),
	})
end

return function()
	local selectedCategory, setSelectedCategory = useState("All" :: CategoryId)
	local isDestroying, setIsDestroying = useState(false)

	local sidebarChildren = {
		Layout = createElement("UIListLayout", {
			Padding = UDim.new(0, 5),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	}

	for i, category in CATEGORIES do
		sidebarChildren[category.Id] = createElement(SidebarButton, {
			name = category.Name,
			labelText = category.Name,
			iconElement = createElement("ImageLabel", {
				Size = UDim2.fromOffset(18, 18),
				BackgroundTransparency = 1,
				Image = category.Icon,
				ImageColor3 = if selectedCategory == category.Id and not isDestroying
					then Colors.White
					else Colors.TextSecondary,
				ScaleType = Enum.ScaleType.Fit,
			}),
			selected = selectedCategory == category.Id and not isDestroying,
			onClick = function()
				if isDestroying then
					setIsDestroying(false)
				end
				setSelectedCategory(category.Id)
			end,
			LayoutOrder = i,
		})
	end

	sidebarChildren["Demolish"] = createElement(SidebarButton, {
		isActive = isDestroying,
		activeColor = Colors.DangerActive,
		inactiveColor = Colors.Danger,
		labelText = if isDestroying then "Stop" else "Demolish",
		iconElement = createElement("TextLabel", {
			Size = UDim2.fromOffset(18, 18),
			BackgroundTransparency = 1,
			Text = if isDestroying then "✖" else "🗑️",
			TextSize = 14,
			TextColor3 = Colors.White,
		}),
		stroke = if isDestroying then { Color = Colors.White, Thickness = 2 } else nil,
		LayoutOrder = 99,
		onClick = function()
			BuildServiceClient:toggleDestroying()
			setIsDestroying(function(prev)
				return not prev
			end)
		end,
	})

	local tileChildren = {
		Layout = createElement("UIListLayout", {
			Padding = UDim.new(0, 10),
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		Padding = createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 5),
			PaddingBottom = UDim.new(0, 5),
			PaddingTop = UDim.new(0, 5),
		}),
	}

	for _, def in BuildingDefinitions.Definitions do
		if not matchesCategory(def, selectedCategory) then
			continue
		end

		local income = if def.Economy then def.Economy.IncomePerSecond or 0 else 0
		local upkeep = if def.Economy then def.Economy.UpkeepPerSecond or 0 else 0

		tileChildren[`Building_{def.Id}`] = createElement(BuildingTile, {
			buildingId = def.Id,
			name = def.Name,
			description = def.Description or "",
			cost = def.Cost,
			income = income,
			upkeep = upkeep,
			icon = "",
			onPlace = function(selectedBuildingId: string)
				if isDestroying then
					setIsDestroying(false)
				end
				BuildServiceClient:switchBuilding(selectedBuildingId)
			end,
		})
	end

	return createElement(Card, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -12),
		Size = UDim2.fromOffset(840, 280),
		children = {
			Layout = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, 5),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),

			UIPadding = createElement("UIPadding", {
				PaddingBottom = UDim.new(0, 5),
				PaddingTop = UDim.new(0, 5),
				PaddingLeft = UDim.new(0, 5),
				PaddingRight = UDim.new(0, 1),
			}),

			Sidebar = createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(0, 150, 1, 0),
				LayoutOrder = 1,
			}, sidebarChildren),

			TilesContainer = createElement("ScrollingFrame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, -162, 1, 0),
				CanvasSize = UDim2.new(0, 0, 0, 0),
				AutomaticCanvasSize = Enum.AutomaticSize.X,
				ScrollBarThickness = 4,
				ScrollBarImageColor3 = Color3.fromHex("#2B73E8"),
				ScrollingDirection = Enum.ScrollingDirection.X,
				ClipsDescendants = true,
				LayoutOrder = 2,
			}, tileChildren),
		},
	})
end
