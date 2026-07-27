local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Packages.React)
local UITheme = require(ReplicatedStorage.Shared.Modules.UITheme)

local createElement = React.createElement

local function Card(props)
	return createElement("Frame", {
		Size = props.Size or UDim2.fromScale(1, 1),
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		BackgroundColor3 = props.BackgroundColor3 or UITheme.Colors.Background,
	}, {
		Corner = createElement("UICorner", { CornerRadius = props.CornerRadius or UITheme.Corners.Medium }),
		Stroke = createElement("UIStroke", {
			Color = props.StrokeColor or UITheme.Colors.PanelBorder,
			Thickness = props.StrokeThickness or 2,
		}),
		Padding = if props.Padding then createElement("UIPadding", props.Padding) else nil,
		Content = createElement(React.Fragment, nil, props.children),
	})
end

return Card
