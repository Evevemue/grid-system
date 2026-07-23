local RS = game:GetService("ReplicatedStorage")
local DataService = require(RS.Packages.DataService).server

local DataTemplate = require(RS.Shared.Modules.DataTemplate)

local services = script.Parent:WaitForChild("Services")
local BuildServiceServer = require(services:WaitForChild("BuildServiceServer"))
local CitySimulationServiceServer = require(services:WaitForChild("CitySimulationServiceServer"))

DataService:init({
	template = DataTemplate,
	resetData = false,
})
BuildServiceServer:init()
CitySimulationServiceServer:init()

