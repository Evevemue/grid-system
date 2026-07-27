local RS = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local DataService = require(RS.Packages.DataService).server

local PlotServiceServer = require(ServerScriptService.Services.PlotServiceServer)
local DataTemplate = require(RS.Shared.Modules.DataTemplate)

local services = script.Parent:WaitForChild("Services")
local BuildServiceServer = require(services:WaitForChild("BuildServiceServer"))
local CitySimulationServiceServer = require(services:WaitForChild("CitySimulationServiceServer"))

DataService:init({
	template = DataTemplate,
	resetData = true,
})
PlotServiceServer:init()
BuildServiceServer:init()
CitySimulationServiceServer:init()
