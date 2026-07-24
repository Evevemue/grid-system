local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataService = require(ReplicatedStorage.Packages.DataService).server
local BuildingDefinitions = require(ReplicatedStorage.Shared.Modules.BuildingDefinitions)
local BuildServiceServer = require(script.Parent.BuildServiceServer)
local CitySimulationServiceServer = {}

local TICK_RATE = 1

function CitySimulationServiceServer.init(self: CitySimulationServiceServer)
	task.spawn(function()
		while true do
			task.wait(TICK_RATE)
			self:tick()
		end
	end)
end

function CitySimulationServiceServer.tick(_self: CitySimulationServiceServer)
	local plr = Players:GetPlayers()[1]

	if not plr then
		return
	end

	local buildings = BuildServiceServer.getBuildings()

	local totalIncome = 0

	local tempCitizens = 0
	for building in buildings do
		local def = BuildingDefinitions.Definitions[building.buildingId]
		if not def then
			continue
		end
		local operational = true

		local requiresRoad = def.Category == "Commercial"
			or def.Category == "Industrial"
			or def.Category == "Residential"

		if requiresRoad then
			operational = building:hasRoadConnection(BuildServiceServer.getBuildingAt)
		end

		building:setOperational(operational, def.IncomePerSecond)

		if operational and def.IncomePerSecond then
			totalIncome += def.IncomePerSecond
		end

		if def.ResidentsAmount then
			tempCitizens += def.ResidentsAmount
		end
	end

	if plr:GetAttribute("Citizens") ~= tempCitizens then
		plr:SetAttribute("Citizens", tempCitizens)
	end

	if totalIncome > 0 then
		if plr then
			DataService:update(plr, "cash", function(c)
				return c + totalIncome
			end)
		end
	end
end

type CitySimulationServiceServer = typeof(CitySimulationServiceServer)
return CitySimulationServiceServer :: CitySimulationServiceServer
