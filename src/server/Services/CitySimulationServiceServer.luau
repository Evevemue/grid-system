local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataService = require(ReplicatedStorage.Packages.DataService).server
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
	local buildingList = {}

	for building in buildings do
		table.insert(buildingList, building)
	end

	table.sort(buildingList, function(a, b)
		local aDemand = a:getRequiredWorkers() + a:getRequiredGoods()
		local bDemand = b:getRequiredWorkers() + b:getRequiredGoods()

		if aDemand == bDemand then
			return a.buildingId < b.buildingId
		end

		return aDemand > bDemand
	end)

	local connectedRoads = RoadNetworkUtils.getConnectedRoads(HIGHWAY_ENTRY_CELLS, BuildServiceServer.getBuildingAt)

	for _, building in ipairs(buildingList) do
		building:updateStatus(BuildServiceServer.getBuildingAt, connectedRoads)
	end

	-- Residents

	local totalCitizens = 0

	for _, building in ipairs(buildingList) do
		building:simulateResidential()
		totalCitizens += building:getResidents()
	end

	-- Workers
	local availableWorkers = totalCitizens

	for _, building in ipairs(buildingList) do
		if not building:isOperational() then
			continue
		end
		local required = building:getRequiredWorkers()

		if required == 0 then
			continue
		end

		local assigned = math.min(required, availableWorkers)
		building:setWorkers(assigned)
		availableWorkers -= assigned
	end

	-- Goods production
	for _, building in ipairs(buildingList) do
		if not building:isOperational() then
			continue
		end
		building:updateGoodsProduction()
	end

	-- Goods distribution
	local availableGoods = 0

	for _, building in ipairs(buildingList) do
		availableGoods += building:getGoodsProduction()
	end

	local remainingGoods = availableGoods

	for _, building in ipairs(buildingList) do
		local required = building:getRequiredGoods()

		if required == 0 then
			continue
		end

		local assigned = math.min(required, remainingGoods)
		building:setGoods(assigned)
		remainingGoods -= assigned
	end

	-- Check polution
	for _, building in ipairs(buildingList) do
		if building.residential then
			building.residential.pollutionNerf = 0
			building.issues.Pollution = nil
		end
	end

	for _, building in ipairs(buildingList) do
		local pollutedBuildings = building:getBuildingsInPollutionRadius(BuildServiceServer.getBuildingAt)
		for _, pollutedBuilding in pollutedBuildings do
			if pollutedBuilding.residential then
				pollutedBuilding.residential.pollutionNerf += 0.3
				pollutedBuilding.residential.pollutionNerf = math.min(pollutedBuilding.residential.pollutionNerf, 0.9)
				pollutedBuilding:addIssue("Pollution")
			end
		end
	end

	-- Income
	local nettoIncome = 0

	for _, building in ipairs(buildingList) do
		nettoIncome += building:getNettoIncome()
	end

	-- Billboard
	for _, building in ipairs(buildingList) do
		building:updateBillboard()
	end

	-- Demands

	local residentialScore = 0
	local commercialScore = 0
	local industrialScore = 0

	local function addScore(score, amount)
		return score + amount
	end

	local function scoreToDemand(score)
		return math.clamp(1 - math.exp(-score / 6), 0, 1)
	end

	for _, building in ipairs(buildingList) do
		if not building:isOperational() then
			continue
		end

		local missingWorkers = building:getRequiredWorkers() - building:getWorkers()
		if missingWorkers > 0 then
			residentialScore = addScore(residentialScore, missingWorkers)
		end

		local missingGoods = building:getRequiredGoods() - building:getGoods()
		if missingGoods > 0 then
			industrialScore = addScore(industrialScore, missingGoods)
		end
	end

	commercialScore = addScore(commercialScore, remainingGoods)

	if availableWorkers > 0 then
		commercialScore = addScore(commercialScore, availableWorkers * 2)
		industrialScore = addScore(industrialScore, availableWorkers)
	end

	if residentialScore == 0 and commercialScore == 0 and industrialScore == 0 then
		residentialScore = 3
	end

	plr:SetAttribute("ResidentialDemand", scoreToDemand(residentialScore))
	plr:SetAttribute("CommercialDemand", scoreToDemand(commercialScore))
	plr:SetAttribute("IndustrialDemand", scoreToDemand(industrialScore))
	plr:SetAttribute("IncomePerSecond", nettoIncome)
	plr:SetAttribute("Citizens", totalCitizens)

	DataService:update(plr, "cash", function(c)
		return c + nettoIncome
	end)
end

type CitySimulationServiceServer = typeof(CitySimulationServiceServer)
return CitySimulationServiceServer :: CitySimulationServiceServer
