--!strict

local RS = game:GetService("ReplicatedStorage")
local GridUtils = require(RS.Shared:WaitForChild("Modules"):WaitForChild("GridUtils"))
local BuildingDefinitions = require(RS.Shared:WaitForChild("Modules"):WaitForChild("BuildingDefinitions"))

type Grid2 = GridUtils.Grid2

local Building = {}
Building.__index = Building

export type GetBuildingAt = (gridPos: Grid2) -> Building?
export type BuildingStatus = "Operational" | "NoRoad" | "NoHighway"

local NO_ROAD_CONNECTION = "😡 We need road connection!"
local NO_HIGHWAY_CONNECTION = "😡 We need highway connection!"

local function applyLabelVisual(
	label: TextLabel?,
	text: string?,
	textColor: Color3,
	stroke: UIStroke?,
	strokeColor: Color3,
	visible: boolean
)
	if not label then
		return
	end

	label.Text = text or ""
	label.TextColor3 = textColor
	label.Visible = visible

	if stroke then
		stroke.Color = strokeColor
	end
end

export type Building = typeof(setmetatable(
	{} :: {
		model: Model,
		buildingId: string,
		gridPos: Grid2,
		rotation: number,

		status: BuildingStatus?,
		statusLabel: TextLabel?,
		incomeLabel: TextLabel?,
		statusStroke: UIStroke,
		incomeStroke: UIStroke,
	},
	Building
))

function Building.new(model: Model, buildingId: string, gridPos: Grid2, rotation: number): Building
	local billboard = model:FindFirstChild("InfoGui") :: BillboardGui
	local statusInstance
	local incomeInstance
	if billboard then
		billboard.Adornee = model
		statusInstance = billboard:FindFirstChild("CommentLabel", true)
		incomeInstance = billboard:FindFirstChild("IncomeLabel", true)
	end

	local statusLabel: TextLabel? = nil
	local incomeLabel: TextLabel? = nil
	local statusStroke
	local incomeStroke

	if statusInstance and statusInstance:IsA("TextLabel") then
		statusLabel = statusInstance
		statusStroke = statusInstance:FindFirstChild("UIStroke") :: UIStroke
	end

	if incomeInstance and incomeInstance:IsA("TextLabel") then
		incomeLabel = incomeInstance
		incomeStroke = incomeInstance:FindFirstChild("UIStroke") :: UIStroke
	end

	local self = setmetatable({
		model = model,
		buildingId = buildingId,
		gridPos = gridPos,
		rotation = rotation,

		status = nil,
		statusLabel = statusLabel,
		incomeLabel = incomeLabel,
		statusStroke = statusStroke,
		incomeStroke = incomeStroke,
	}, Building)

	return self
end

function Building.setStatus(self: Building, status: BuildingStatus): ()
	if self.status == status then
		return
	end

	local def = BuildingDefinitions.Definitions[self.buildingId]

	if not def then
		return
	end

	self.status = status
	self.model:SetAttribute("Status", status)

	if self.incomeLabel then
		local incomeText = if status == "Operational" then `+${def.Economy.IncomePerSecond}/s` else `+$0/s`
		local incomeColor = if status == "Operational"
			then Color3.fromRGB(111, 230, 37)
			else Color3.fromRGB(255, 48, 48)
		local incomeStrokeColor = if status == "Operational"
			then Color3.fromRGB(29, 58, 9)
			else Color3.fromRGB(102, 13, 13)
		applyLabelVisual(self.incomeLabel, incomeText, incomeColor, self.incomeStroke, incomeStrokeColor, true)
	end
	if self.statusLabel then
		local statusText = if status == "NoRoad"
			then NO_ROAD_CONNECTION
			elseif status == "NoHighway" then NO_HIGHWAY_CONNECTION
			else nil
		local statusVisible = status == "NoRoad" or status == "NoHighway"
		applyLabelVisual(
			self.statusLabel,
			statusText,
			Color3.fromRGB(255, 48, 48),
			self.statusStroke,
			Color3.fromRGB(102, 13, 13),
			statusVisible
		)
	end
end

function Building.getCellsAround(self: Building): { Grid2 }
	return GridUtils.getCellsAround(self.gridPos, self:getSize())
end

function Building.getSize(self: Building): Grid2
	local def = BuildingDefinitions.Definitions[self.buildingId]
	assert(def, `Missing definition for {self.buildingId}`)

	local size = def.Size

	-- for uneven sizes
	if self.rotation % 180 ~= 0 then
		return {
			X = size.Z,
			Z = size.X,
		}
	end

	return size
end

function Building.getOccupiedCells(self: Building): { Grid2 }
	return GridUtils.getOccupiedCells(self.gridPos, self:getSize())
end

function Building.hasAdjacentRoad(self: Building, getBuildingAt: GetBuildingAt): boolean
	for _, cellAround in self:getCellsAround() do
		local building = getBuildingAt(cellAround)

		if not building then
			continue
		end

		local def = BuildingDefinitions.Definitions[building.buildingId]

		if def and def.Road then
			return true
		end
	end

	return false
end

function Building.hasHighwayConnection(
	self: Building,
	getBuildingAt: GetBuildingAt,
	connectedRoads: { [Building]: boolean }
): boolean
	for _, cellAround in self:getCellsAround() do
		local road = getBuildingAt(cellAround)

		if road and connectedRoads[road] then
			return true
		end
	end
	return false
end

function Building.remove(self: Building): ()
	self.model:Destroy()
end

return Building
