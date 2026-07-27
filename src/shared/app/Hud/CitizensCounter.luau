local ReplicatedStorage = game:GetService("ReplicatedStorage")
local FormatNumber = require(ReplicatedStorage.Packages.FormatNumber).Simple
local React = require(ReplicatedStorage.Packages.React)
local ImageIds = require(ReplicatedStorage.Shared.app.Assets.ImageIds)

local plr = game.Players.LocalPlayer

local useState, useEffect = React.useState, React.useEffect
local createElement = React.createElement

local MontserratBold = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)

local function CitizensCounter()
	local citizens, setCitizens = useState(plr:GetAttribute("Citizens") or 0)

	useEffect(function()
		local function updateCitizens()
			local newCitizens = plr:GetAttribute("Citizens") or 0
			setCitizens(newCitizens)
		end

		updateCitizens()

		local connection = plr:GetAttributeChangedSignal("Citizens"):Connect(updateCitizens)

		return function()
			connection:Disconnect()
		end
	end, {})

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.63, 0, 0, 12),
		Size = UDim2.new(0, 120, 0, 42),
		BackgroundColor3 = Color3.fromHex("#121922"),
	}, {
		Corner = createElement("UICorner", {
			CornerRadius = UDim.new(0, 10),
		}),
		Stroke = createElement("UIStroke", {
			Color = Color3.fromHex("#222E3C"),
			Thickness = 2,
		}),
		Padding = createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
		}),
		Container = createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
		}, {
			List = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 8),
			}),
			ImageLabel = createElement("ImageLabel", {
				Image = ImageIds.citizens,
				Size = UDim2.fromOffset(20, 20),
				BackgroundTransparency = 1,
				ImageColor3 = Color3.fromHex("#8A9BAE"),
				ScaleType = Enum.ScaleType.Fit,
			}),
			TextLabel = createElement("TextLabel", {
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.new(0, 0, 1, 0),
				BackgroundTransparency = 1,
				Text = FormatNumber.FormatCompact(citizens, ".##"),
				TextColor3 = Color3.fromHex("#FFFFFF"),
				FontFace = MontserratBold,
				TextSize = 18,
				TextXAlignment = Enum.TextXAlignment.Left,
			}),
		}),
	})
end

return CitizensCounter
