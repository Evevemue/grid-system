local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local React = require(ReplicatedStorage.Packages.React)
local ReactRoblox = require(ReplicatedStorage.Packages.ReactRoblox)
local RootUI = require(ReplicatedStorage.Shared.app.RootUI)

local MountUI = {}

function MountUI.init(): ()
	local plr = Players.LocalPlayer
	local playerGui = plr:WaitForChild("PlayerGui")

	local screenGui = Instance.new("ScreenGui")
	screenGui.IgnoreGuiInset = true
	screenGui.Name = "ReactUI"
	screenGui.Parent = playerGui

	local root = ReactRoblox.createRoot(screenGui)
	local app = React.createElement(RootUI)
	root:render(app)
end

return MountUI

