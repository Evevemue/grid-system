local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Packages.React)

local CashDisplay = require(ReplicatedStorage.Shared.app.Hud.CashDisplay)
local BuildingInstructions = require(ReplicatedStorage.Shared.app.Hud.BuildingInstructions)
local CitizensCounter = require(ReplicatedStorage.Shared.app.Hud.CitizensCounter)
local DemandInfo = require(ReplicatedStorage.Shared.app.Hud.DemandInfo)
local LeftNavBar = require(ReplicatedStorage.Shared.app.Hud.LeftNavBar)
local ToastContainer = require(ReplicatedStorage.Shared.app.Hud.ToastContainer)
local PlotConfirmModal = require(ReplicatedStorage.Shared.app.Menus.PlotConfirmModal)

local e = React.createElement

local function RootUI()
	return {
		CashDisplay = e(CashDisplay),
		BuildingInstructions = e(BuildingInstructions),
		CitizensCounter = e(CitizensCounter),
		ToastContainer = e(ToastContainer),
		LeftNavBar = e(LeftNavBar),
		PlotConfirmModal = e(PlotConfirmModal),
		DemandInfo = e(DemandInfo),
	}
end

return RootUI
