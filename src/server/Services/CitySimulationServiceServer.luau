local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataService = require(ReplicatedStorage.Packages.DataService).server
local BuildingDefinitions = require(ReplicatedStorage.Shared.Modules.BuildingDefinitions)
local BuildServiceServer = require(script.Parent.BuildServiceServer)
local RoadNetworkUtils = require(ReplicatedStorage.Shared.Modules.RoadNetworkUtils)
local GridUtils = require(ReplicatedStorage.Shared.Modules.GridUtils)
local CitySimulationServiceServer = {}

type Grid2 = GridUtils.Grid2

local HIGHWAY_ENTRY_CELLS: { Grid2 } = {
	{ X = -1, Z = -13 },
}

local TICK_RATE = 1

function CitySimulationServiceServer.init(self: CitySimulationServiceServer)
	local function startSimulation(plr: Player)
		task.spawn(function()
			DataService:waitForData(plr)

			while plr.Parent do
				task.wait(TICK_RATE)
				if DataService:hasProfile(plr) then
					self:tick(plr)
				end
			end
		end)
	end

	Players.PlayerAdded:Connect(startSimulation)

	for _, plr in Players:GetPlayers() do
		startSimulation(plr)
	end
end

function CitySimulationServiceServer.tick(_self: CitySimulationServiceServer, plr: Player)
	if not plr then
		return
	end

	local buildings = BuildServiceServer.getBuildings()

	local totalIncome = 0
	local totalUpkeep = 0

	local tempCitizens = 0

	local connectedRoads = RoadNetworkUtils.getConnectedRoads(HIGHWAY_ENTRY_CELLS, BuildServiceServer.getBuildingAt)

	for building in buildings do
		local def = BuildingDefinitions.Definitions[building.buildingId]
		if not def then
			continue
		end
		local operational = true

		local requiresRoad = def.Commercial or def.Industrial or def.Residential

		if requiresRoad then
			local hasRoad = building:hasAdjacentRoad(BuildServiceServer.getBuildingAt)
			local hasHighway = building:hasHighwayConnection(BuildServiceServer.getBuildingAt, connectedRoads)

			if not hasRoad then
				building:setStatus("NoRoad")
				operational = false
			elseif not hasHighway then
				building:setStatus("NoHighway")
				operational = false
			else
				building:setStatus("Operational")
				operational = true
			end
		end

		if operational and def.Economy and def.Economy.IncomePerSecond then
			totalIncome += def.Economy.IncomePerSecond
		end

		if def.Economy and def.Economy.UpkeepPerSecond then
			totalUpkeep += def.Economy.UpkeepPerSecond
		end

		if def.Residential and def.Residential.Residents then
			tempCitizens += def.Residential.Residents
		end
	end

	if plr:GetAttribute("Citizens") ~= tempCitizens then
		plr:SetAttribute("Citizens", tempCitizens)
	end

	local nettoIncome = totalIncome - totalUpkeep
	plr:SetAttribute("IncomePerSecond", nettoIncome)

	DataService:update(plr, "cash", function(c)
		return c + nettoIncome
	end)
end

type CitySimulationServiceServer = typeof(CitySimulationServiceServer)
return CitySimulationServiceServer :: CitySimulationServiceServer
