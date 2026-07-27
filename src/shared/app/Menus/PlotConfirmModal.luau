local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Packages.React)
local PlotConfirmManager = require(ReplicatedStorage.Shared.Modules.PlotConfirmManager)
local UITheme = require(ReplicatedStorage.Shared.Modules.UITheme)
local PlotServiceClient = require(ReplicatedStorage.Shared.Services.PlotService.PlotServiceClient)
local Fonts = require(ReplicatedStorage.Shared.app.Assets.Fonts)

local useState, useEffect = React.useState, React.useEffect
local e = React.createElement

local function color3ToRichText(color: Color3): string
	return string.format("rgb(%d,%d,%d)", color.R * 255, color.G * 255, color.B * 255)
end

return function()
	local request, setRequest = useState(nil)

	useEffect(function()
		local con = PlotConfirmManager.requestChanged:Connect(function(newRequest)
			setRequest(newRequest)
		end)
		return function()
			con:Disconnect()
		end
	end, {})

	if not request then
		return nil
	end

	return e("Frame", {
		Size = UDim2.fromOffset(320, 160),
		Position = UDim2.fromScale(0.5, 0.35),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = UITheme.Colors.Background,
	}, {
		Corner = e("UICorner", { CornerRadius = UDim.new(0, 12) }),

		Stroke = e("UIStroke", {
			Color = UITheme.Colors.PanelBorder,
			Thickness = 2,
		}),

		Message = e("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.new(1, -50, 0, 80),
			Position = UDim2.fromScale(0.5, 0.33),
			BackgroundTransparency = 1,
			TextWrapped = true,
			RichText = true,
			TextColor3 = Color3.new(1, 1, 1),
			TextScaled = true,
			Text = `Do you want to buy the plot for <font color="{color3ToRichText(UITheme.Colors.Green)}">$ </font>{request.cost}?`,
			FontFace = Fonts.MontserratBold,
		}),

		ButtonsRow = e("Frame", {
			Size = UDim2.new(1, -20, 0, 44),
			Position = UDim2.new(0, 10, 1, -54),
			BackgroundTransparency = 1,
		}, {
			Layout = e("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, 10),
			}),

			CloseBtn = e("TextButton", {
				Size = UDim2.new(0.5, -5, 1, 0),
				BackgroundColor3 = UITheme.Colors.Danger,
				Text = "Close",
				TextColor3 = Color3.new(1, 1, 1),
				TextSize = 18,
				FontFace = Fonts.MontserratBold,
				[React.Event.Activated] = function()
					PlotConfirmManager.clear()
				end,
			}, {
				Corner = e("UICorner", { CornerRadius = UDim.new(0, 8) }),
			}),

			BuyBtn = e("TextButton", {
				Size = UDim2.new(0.5, -5, 1, 0),
				BackgroundColor3 = UITheme.Colors.Green,
				Text = "Buy",
				TextColor3 = Color3.new(1, 1, 1),
				TextSize = 18,
				FontFace = Fonts.MontserratBold,
				[React.Event.Activated] = function()
					local success = PlotServiceClient.networker:fetch("tryUnlockPlot", request.plotId)
					if success then
						PlotConfirmManager.clear()
					end
				end,
			}, {
				Corner = e("UICorner", { CornerRadius = UDim.new(0, 8) }),
			}),
		}),
	})
end
