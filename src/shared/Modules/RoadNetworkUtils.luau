--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GridUtils = require(ReplicatedStorage.Shared.Modules.GridUtils)
local BuildingDefinitions = require(ReplicatedStorage.Shared.Modules.BuildingDefinitions)
local Building = require(ReplicatedStorage.Shared.Classes.Building)

type Grid2 = GridUtils.Grid2
type Building = Building.Building
type GetBuildingAt = (gridPos: Grid2) -> Building?

local RoadNetworkUtils = {}

local function isRoad(building: Building): boolean
	local def = BuildingDefinitions.Definitions[building.buildingId]

	return def ~= nil and def.Road
end

function RoadNetworkUtils.getConnectedRoads(
	highwayEntryCells: { Grid2 },
	getBuildingAt: GetBuildingAt
): { [Building]: boolean }
	local connectedRoads: { [Building]: boolean } = {}
	local queue: { Building } = {}
	local queueIndex = 1

	local function addRoadAtCell(cell: Grid2)
		local building = getBuildingAt(cell)

		if not building then
			return
		end

		if connectedRoads[building] then
			return
		end

		if not isRoad(building) then
			return
		end

		connectedRoads[building] = true
		table.insert(queue, building)
	end
	for _, cell in highwayEntryCells do
		addRoadAtCell(cell)
	end

	-- BFS
	while queueIndex <= #queue do
		local road = queue[queueIndex]
		queueIndex += 1

		for _, cellAround in road:getCellsAround() do
			addRoadAtCell(cellAround)
		end
	end

	return connectedRoads
end

return RoadNetworkUtils
