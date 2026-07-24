local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataService = require(ReplicatedStorage.Packages.DataService).client
local FormatNumber = require(ReplicatedStorage.Packages.FormatNumber).Simple
local React = require(ReplicatedStorage.Packages.React)
local useState, useEffect = React.useState, React.useEffect

local createElement = React.createElement

local function CashDisplay()
	local cash, setCash = useState(0)

	useEffect(function()
		local initialCash = DataService:get("cash")
		setCash(tonumber(initialCash) or 0)

		local con = DataService:getChangedSignal("cash"):Connect(function(newCash)
			setCash(tonumber(newCash) or 0)
		end)

		return function()
			con:Disconnect()
		end
	end, {})

	return createElement("Frame", {
		Size = UDim2.fromScale(0.2, 0.07),
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0),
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
		TextLabel = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.9, 0.7),
			TextScaled = true,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			TextStrokeTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold),
			Text = "$" .. FormatNumber.FormatCompact(cash, ".##"),
		}, {
			Gradient = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromHex("#ffff00")),
					ColorSequenceKeypoint.new(1, Color3.fromHex("#15ff00")),
				}),
				Rotation = 90,
			}),
			UIStroke = createElement("UIStroke", {
				Color = Color3.fromHex("#000000"),
				StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
				Thickness = 0.08,
			}),
		}),
	})
end

return CashDisplay
