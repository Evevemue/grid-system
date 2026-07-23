local CollectionService = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local DataService = require(RS.Packages.DataService).server
local Networker = require(RS.Packages.Networker)

local GridUtils = require(RS.Shared.Modules.GridUtils)
local BuildingDefinitions = require(RS.Shared.Modules.BuildingDefinitions)
local BuildServiceUtils = require(RS.Shared.Services.BuildService.BuildServiceUtils)

local Building = require(RS.Shared.Classes.Building)

local buildings = RS:WaitForChild("Assets"):WaitForChild("Buildings")

type Grid2 = GridUtils.Grid2
type Building = Building.Building

local BuildServiceServer = {}

local placedBuildings: { [string]: Building } = {}

local function gridKey(gridPos: Grid2): string
	return gridPos.X .. "," .. gridPos.Z
end

local function spawnBuildingModel(buildingType: string, gridPos: Grid2, rotation: number, animate: boolean): Building
	local buildingModel = buildings:FindFirstChild(buildingType):Clone()
	local worldPos = GridUtils.originToCenterWorld(gridPos, BuildingDefinitions.Definitions[buildingType].Size)
	local rotationRad = math.rad(rotation)

	buildingModel:SetAttribute("GridX", gridPos.X)
	buildingModel:SetAttribute("GridZ", gridPos.Z)
	buildingModel:SetAttribute("BuildingType", buildingType)
	buildingModel:SetAttribute("Rotation", rotation)

	if animate then
		buildingModel:PivotTo(CFrame.new(worldPos.X, worldPos.Y - 2, worldPos.Z) * CFrame.Angles(0, rotationRad, 0))
		BuildServiceUtils.tweenModel(buildingModel, CFrame.new(worldPos) * CFrame.Angles(0, rotationRad, 0))
	else
		buildingModel:PivotTo(CFrame.new(worldPos) * CFrame.Angles(0, rotationRad, 0))
	end

	buildingModel.Parent = workspace
	CollectionService:AddTag(buildingModel, "Building")

	return Building.new(buildingModel, buildingType, gridPos, rotation)
end

local function loadPlayerBuildings(plr: Player, networker): ()
	DataService:waitForData(plr)

	local savedBuildings = DataService:get(plr, "buildings")
	if not savedBuildings then
		return
	end

	for _, saved in savedBuildings do
		local gridPos: Grid2 = { X = saved.gridX, Z = saved.gridZ }
		local definition = BuildingDefinitions.Definitions[saved.buildingType]
		if not definition then
			continue
		end

		local newBuilding = spawnBuildingModel(saved.buildingType, gridPos, saved.rotation, false)

		local cells = newBuilding:getOccupiedCells()
		for _, cell in cells do
			placedBuildings[gridKey(cell)] = newBuilding
		end

		networker:fireAll("cellsOccupied", cells)
	end
end

function BuildServiceServer.placeBuilding(
	self: BuildServiceServer,
	plr: Player,
	buildingType: string,
	gridPos: Grid2,
	rotation: number
): ()
	if not buildingType or not gridPos or not BuildingDefinitions.Definitions[buildingType] then
		warn("Invalid building type or grid position")
		return
	end

	-- check if enough money
	local plrCash = DataService:get(plr, "cash")
	local cost = BuildingDefinitions.Definitions[buildingType].Cost
	if plrCash < cost then
		return
	end

	-- check if can place

	local cellsNeeded = GridUtils.getOccupiedCells(gridPos, BuildingDefinitions.Definitions[buildingType].Size)

	for _, cell in cellsNeeded do
		if placedBuildings[gridKey(cell)] ~= nil then
			return
		end
	end

	self.networker:fireAll("cellsOccupied", cellsNeeded)

	-- take away money
	DataService:update(plr, "cash", function(c)
		return c - cost
	end)

	--spawn
	local newBuilding = spawnBuildingModel(buildingType, gridPos, rotation, true)

	for _, cell in newBuilding:getOccupiedCells() do
		placedBuildings[gridKey(cell)] = newBuilding
	end

	--save to datastores
	DataService:arrayInsert(plr, "buildings", {
		buildingType = buildingType,
		gridX = gridPos.X,
		gridZ = gridPos.Z,
		rotation = rotation,
	})
end

function BuildServiceServer.removeBuilding(self: BuildServiceServer, plr: Player, gridPos: Grid2): boolean
	local key = gridKey(gridPos)
	local building = placedBuildings[key]
	if not building then
		return false
	end

	local cells = building:getOccupiedCells()
	for _, cell in cells do
		placedBuildings[gridKey(cell)] = nil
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

	local def = BuildingDefinitions.Definitions[building.buildingType]

	building:remove()
	DataService:update(plr, "cash", function(c)
		return c + def.Cost
	end)

	self.networker:fireAll("cellsFreed", cells)

	return true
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
