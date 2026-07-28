local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Packages.React)
local UITheme = require(ReplicatedStorage.Shared.Modules.UITheme)
local BuildServiceClient = require(ReplicatedStorage.Shared.Services.BuildService.BuildServiceClient)

local useState, useEffect = React.useState, React.useEffect
local createElement = React.createElement

return function()
	local visible, setVisible = useState(BuildServiceClient:getMode() == "Placing")

	useEffect(function()
		local con = BuildServiceClient.modeChanged:Connect(function(mode)
			setVisible(mode == "Placing")
		end)

		return function()
			con:Disconnect()
		end
	end, {})

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.35),
		Size = UDim2.fromScale(0.13, 0.1),
		BackgroundTransparency = 0.3,
		BackgroundColor3 = UITheme.Colors.Background,
		Visible = visible,
	}, {
		UICorner = createElement("UICorner", {
			BottomLeftRadius = UDim.new(0, 0),
			BottomRightRadius = UDim.new(0.1, 0),
			TopLeftRadius = UDim.new(0, 0),
			TopRightRadius = UDim.new(0.1, 0),
		}),
		TextLabel = createElement("TextLabel", {
			Size = UDim2.fromScale(0.97, 0.9),
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			BackgroundTransparency = 1,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			Text = "R - Rotate, Q - Stop Building",
			TextXAlignment = Enum.TextXAlignment.Center,
			TextScaled = false,
			TextSize = 12,
			TextWrapped = true,
			FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold),
		}, {
			Stroke = createElement("UIStroke", {
				Thickness = 2,
			}),
			TextConstraint = createElement("UITextSizeConstraint", {
				MinTextSize = 8,
				MaxTextSize = 15,
			}),
		}),
		Stroke = createElement("UIStroke", {
			Thickness = 2,
			Color = UITheme.Colors.PanelBorder,
		}),
	})
end
