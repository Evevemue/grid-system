local UITheme = {}

UITheme.Colors = {
	Background = Color3.fromHex("#121922"),
	PanelBorder = Color3.fromHex("#222E3C"),
	Primary = Color3.fromHex("#2B73E8"),
	Secondary = Color3.fromHex("#17202A"),
	TextSecondary = Color3.fromHex("#8A9BAE"),
	Danger = Color3.fromHex("#E74C3C"),
	DangerActive = Color3.fromHex("#C0392B"),
	Green = Color3.fromHex("#4CAF50"),
	White = Color3.new(1, 1, 1),
}

UITheme.Fonts = {
	Medium = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Medium),
	Bold = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold),
}

UITheme.Corners = {
	Small = UDim.new(0.2, 0),
	Large = UDim.new(0.04, 0),
}

UITheme.Sizes = {
	ButtonHeight = 0.13,
}

return table.freeze(UITheme)
