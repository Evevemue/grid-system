local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataService = require(ReplicatedStorage.Packages.DataService).client
local FormatNumber = require(ReplicatedStorage.Packages.FormatNumber).Simple
local React = require(ReplicatedStorage.Packages.React)
local ImageIds = require(ReplicatedStorage.Shared.app.Assets.ImageIds)

local plr = game.Players.LocalPlayer

local useState, useEffect = React.useState, React.useEffect
local createElement = React.createElement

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
		Size = UDim2.fromScale(0.07, 0.05),
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.67, 0),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
	}, {
		Corner = createElement("UICorner", {
			BottomLeftRadius = UDim.new(0.2, 0),
			BottomRightRadius = UDim.new(0.2, 0),
			TopRightRadius = UDim.new(0, 0),
			TopLeftRadius = UDim.new(0, 0),
		}),
		Stroke = createElement("UIStroke", {
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
			Thickness = 0.06,
			Color = Color3.fromHex("#002c5e"),
		}),
		Gradient = createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#00eeff")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#0077ff")),
			}),
			Rotation = 60,
		}),
		Frame = createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
		}, {
			List = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0.05, 0),
			}),
			ImageLabel = createElement("ImageLabel", {
				Image = ImageIds.citizens,

				Size = UDim2.fromScale(0.2, 0.7),
				BackgroundTransparency = 1,

				ImageTransparency = 0,
				ImageColor3 = Color3.fromRGB(255, 255, 255),
				Visible = true,

				ScaleType = Enum.ScaleType.Fit,
				LayoutOrder = 1,
				ZIndex = 2,
			}),
			TextLabel = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromScale(0.3, 0.7),
				TextScaled = true,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				TextStrokeTransparency = 1,
				FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold),
				Text = FormatNumber.FormatCompact(citizens, ".##"),
				TextXAlignment = Enum.TextXAlignment.Left,
			}, {
				UIStroke = createElement("UIStroke", {
					Color = Color3.fromHex("#000000"),
					StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
					Thickness = 0.08,
				}),
			}),
		}),
	})
end

return CitizensCounter
