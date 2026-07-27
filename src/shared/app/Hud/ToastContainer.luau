local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Packages.React)
local ToastManager = require(ReplicatedStorage.Shared.Modules.ToastManager)

local useState, useEffect = React.useState, React.useEffect
local createElement = React.createElement

local function ToastContainer()
	local toasts, addToast = useState({})

	useEffect(function()
		local con = ToastManager.toastAdded:Connect(function(message)
			addToast(function(currentToasts)
				local newToasts = table.clone(currentToasts)
				table.insert(newToasts, message)
				return newToasts
			end)
			task.delay(2, function()
				addToast(function(currentToasts)
					local newToasts = table.clone(currentToasts)
					local index = table.find(newToasts, message)
					if index then
						table.remove(newToasts, index)
					end
					return newToasts
				end)
			end)
		end)

		return function()
			con:Disconnect()
		end
	end, {})

	local elements = {}
	for i, message in toasts do
		elements["Toast" .. i] = createElement("TextLabel", {
			Text = message,
			Position = UDim2.fromScale(0.5, 0.1 + (i - 1) * 0.08),
			Size = UDim2.fromScale(1, 0.075),
			BackgroundTransparency = 1,
			TextColor3 = Color3.fromRGB(255, 48, 48),
			FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold),
			TextScaled = true,
		}, {
			UIStroke = createElement("UIStroke", {
				Color = Color3.fromRGB(102, 13, 13),
				Thickness = 1,
			}),
		})
	end

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Size = UDim2.fromScale(0.2, 0.4),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = 1,
	}, {
		Layout = createElement("UIListLayout", {
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0.01, 0),
		}),
		Toasts = createElement(React.Fragment, nil, elements),
	})
end

return ToastContainer
