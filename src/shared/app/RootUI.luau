local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Packages.React)

local CashDisplay = require(ReplicatedStorage.Shared.app.Hud.CashDisplay)
local BuildMenu = require(ReplicatedStorage.Shared.app.Menus.BuildMenu)
local BuildingInstructions = require(ReplicatedStorage.Shared.app.Hud.BuildingInstructions)
local CitizensCounter = require(ReplicatedStorage.Shared.app.Hud.CitizensCounter)

local function RootUI()
	return {
		CashDisplay = React.createElement(CashDisplay),
		BuildMenu = React.createElement(BuildMenu),
		BuildingInstructions = React.createElement(BuildingInstructions),
		CitizensCounter = React.createElement(CitizensCounter),
	}
end

return RootUI
