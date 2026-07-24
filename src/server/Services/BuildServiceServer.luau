local CollectionService = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local DataService = require(RS.Packages.DataService).server
local Networker = require(RS.Packages.Networker)

local GridUtils = require(RS.Shared.Modules.GridUtils)
local BuildingDefinitions = require(RS.Shared.Modules.BuildingDefinitions)
local BuildServiceUtils = require(RS.Shared.Services.BuildService.BuildServiceUtils)

local Building = require(RS.Shared.Classes.Building)

local buildingsAssets = RS:WaitForChild("Assets"):WaitForChild("Buildings")

type Grid2 = GridUtils.Grid2
type Building = Building.Building

local BuildServiceServer = {}

local placedBuildings: { [string]: Building } = {}
local buildings: { [Building]: boolean } = {}

local function registerBuildingCells(building: Building): ()
	for _, cell in building:getOccupiedCells() do
		local key = GridUtils.gridKey(cell)
		local existingBuilding = placedBuildings[key]

		if existingBuilding and existingBuilding ~= building then
			warn(`BUILDING OVERLAP AT {key}: ` .. `{existingBuilding.buildingId} overlaps {building.buildingId}`)
		end

		placedBuildings[key] = building
	end
end

local function spawnBuildingModel(buildingId: string, gridPos: Grid2, rotation: number, animate: boolean): Building
	gridPos = GridUtils.normalizeGridPos(gridPos)

	local buildingModel = buildingsAssets:FindFirstChild(buildingId):Clone()
	local worldPos = GridUtils.originToCenterWorld(gridPos, BuildingDefinitions.Definitions[buildingId].Size)
	local rotationRad = math.rad(rotation)

	buildingModel:SetAttribute("GridX", gridPos.X)
	buildingModel:SetAttribute("GridZ", gridPos.Z)
	buildingModel:SetAttribute("BuildingId", buildingId)
	buildingModel:SetAttribute("Rotation", rotation)

	if animate then
		buildingModel:PivotTo(CFrame.new(worldPos.X, worldPos.Y - 2, worldPos.Z) * CFrame.Angles(0, rotationRad, 0))
		BuildServiceUtils.tweenModel(buildingModel, CFrame.new(worldPos) * CFrame.Angles(0, rotationRad, 0))
	else
		buildingModel:PivotTo(CFrame.new(worldPos) * CFrame.Angles(0, rotationRad, 0))
	end

	buildingModel.Parent = workspace
	CollectionService:AddTag(buildingModel, "Building")

	local newBuilding = Building.new(buildingModel, buildingId, gridPos, rotation)

	buildings[newBuilding] = true

	return newBuilding
end

local function loadPlayerBuildings(plr: Player, networker): ()
	DataService:waitForData(plr)

	local savedBuildings = DataService:get(plr, "buildings")
	if not savedBuildings then
		return
	end

	for _, saved in savedBuildings do
		local gridPos: Grid2 = { X = saved.gridX, Z = saved.gridZ }
		local definition = BuildingDefinitions.Definitions[saved.buildingId]
		if not definition then
			continue
		end

		local newBuilding = spawnBuildingModel(saved.buildingId, gridPos, saved.rotation, false)

		local cells = newBuilding:getOccupiedCells()

		registerBuildingCells(newBuilding)

		networker:fireAll("cellsOccupied", cells)
	end
end

function BuildServiceServer.placeBuilding(
	self: BuildServiceServer,
	plr: Player,
	buildingId: string,
	gridPos: Grid2,
	rotation: number
): ()
	if not buildingId or not gridPos or not BuildingDefinitions.Definitions[buildingId] then
		warn("Invalid building type or grid position")
		return
	end

	gridPos = GridUtils.normalizeGridPos(gridPos)

	-- check if enough money
	local plrCash = DataService:get(plr, "cash")
	local cost = BuildingDefinitions.Definitions[buildingId].Cost
	if plrCash < cost then
		return
	end

	-- check if can place

	local cellsNeeded = GridUtils.getOccupiedCells(gridPos, BuildingDefinitions.Definitions[buildingId].Size)

	for _, cell in cellsNeeded do
		if placedBuildings[GridUtils.gridKey(cell)] ~= nil then
			return
		end
	end

	--spawn
	local newBuilding = spawnBuildingModel(buildingId, gridPos, rotation, true)

	local occupiedCells = newBuilding:getOccupiedCells()

	registerBuildingCells(newBuilding)

	self.networker:fireAll("cellsOccupied", occupiedCells)

	-- take away money
	DataService:update(plr, "cash", function(c)
		return c - cost
	end)

	--save to datastores
	DataService:arrayInsert(plr, "buildings", {
		buildingId = buildingId,
		gridX = gridPos.X,
		gridZ = gridPos.Z,
		rotation = rotation,
	})
end

function BuildServiceServer.removeBuilding(self: BuildServiceServer, plr: Player, gridPos: Grid2): boolean
	gridPos = GridUtils.normalizeGridPos(gridPos)
	local key = GridUtils.gridKey(gridPos)
	local building = placedBuildings[key]
	if not building then
		return false
	end

	local cells = building:getOccupiedCells()
	for _, cell in cells do
		placedBuildings[GridUtils.gridKey(cell)] = nil
	end

	local savedBuildings = DataService:get(plr, "buildings")
	local indexToRemove = nil
	for i, saved in savedBuildings do
		if saved.gridX == building.gridPos.X and saved.gridZ == building.gridPos.Z then
			indexToRemove = i
			break
		end
	end

	if indexToRemove then
		DataService:arrayRemove(plr, "buildings", indexToRemove)
	end

	local def = BuildingDefinitions.Definitions[building.buildingId]

	buildings[building] = nil

	building:remove()
	DataService:update(plr, "cash", function(c)
		return c + def.Cost
	end)

	self.networker:fireAll("cellsFreed", cells)

	return true
end

function BuildServiceServer.getBuildings(): { [Building]: boolean }
	return buildings
end

function BuildServiceServer.getBuildingAt(gridPos: Grid2): Building?
	return placedBuildings[GridUtils.gridKey(gridPos)]
end

function BuildServiceServer.init(self: BuildServiceServer): ()
	self.networker = Networker.server.new("buildService", self, {
		self.placeBuilding,
		self.removeBuilding,
	})

	Players.PlayerAdded:Connect(function(plr: Player)
		loadPlayerBuildings(plr, self.networker)
	end)
end

type BuildServiceServer = typeof(BuildServiceServer) & {
	networker: Networker.Server,
}

return BuildServiceServer :: BuildServiceServer
