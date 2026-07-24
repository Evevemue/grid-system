local RS = game:GetService("ReplicatedStorage")
local GridUtils = require(RS.Shared:WaitForChild("Modules"):WaitForChild("GridUtils"))
local BuildingDefinitions = require(RS.Shared:WaitForChild("Modules"):WaitForChild("BuildingDefinitions"))

type Grid2 = GridUtils.Grid2

local Building = {}
Building.__index = Building

export type GetBuildingAt = (gridPos: Grid2) -> Building?
export type BuildingStatus = "Operational" | "NoRoad"

export type Building = typeof(setmetatable(
	{} :: {
		model: Model,
		buildingId: string,
		gridPos: Grid2,
		rotation: number,

		status: BuildingStatus,
		statusLabel: TextLabel?,
		incomeLabel: TextLabel?,
		statusStroke: UIStroke,
		incomeStroke: UIStroke,
	},
	Building
))

function Building.new(model: Model, buildingId: string, gridPos: Grid2, rotation: number): Building
	local billboard = model:FindFirstChild("InfoGui")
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
		statusStroke = statusInstance.UIStroke
	end

	if incomeInstance and incomeInstance:IsA("TextLabel") then
		incomeLabel = incomeInstance
		incomeStroke = incomeInstance.UIStroke
	end

	local self = setmetatable({
		model = model,
		buildingId = buildingId,
		gridPos = gridPos,
		rotation = rotation,

		status = "Operational" :: BuildingStatus,
		statusLabel = statusLabel,
		incomeLabel = incomeLabel,
		statusStroke = statusStroke,
		incomeStroke = incomeStroke,
	}, Building)

	return self
end

function Building.setOperational(self: Building, operational: boolean, incomePerSecond: number): ()
	local newStatus: BuildingStatus

	if operational then
		newStatus = "Operational"
	else
		newStatus = "NoRoad"
	end

	if self.status ~= newStatus then
		self.status = newStatus
		self.model:SetAttribute("Status", newStatus)

		if self.statusLabel then
			if newStatus ~= "Operational" then
				self.statusLabel.Text = "😡 We need road connection!"

				self.statusLabel.Visible = true
			else
				self.statusLabel.Visible = false
			end
		end
	end

	if self.incomeLabel then
		if operational then
			self.incomeLabel.Visible = true
			self.incomeLabel.Text = `+${incomePerSecond}/s`
			self.incomeLabel.TextColor3 = Color3.fromRGB(111, 230, 37)
			self.incomeStroke.Color = Color3.fromRGB(29, 58, 9)
		else
			self.incomeLabel.Visible = true
			self.incomeLabel.Text = `+$0/s`
			self.incomeLabel.TextColor3 = Color3.fromRGB(255, 48, 48)
			self.incomeStroke.Color = Color3.fromRGB(102, 13, 13)
		end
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
	local def = BuildingDefinitions.Definitions[self.buildingId]
	return GridUtils.getOccupiedCells(self.gridPos, self:getSize())
end

function Building.hasRoadConnection(self: Building, getBuildingAt: GetBuildingAt): boolean
	for _, cell in self:getCellsAround() do
		local neighbouringBuilding = getBuildingAt(cell)

		if not neighbouringBuilding then
			continue
		end

		local neighbouringDef = BuildingDefinitions.Definitions[neighbouringBuilding.buildingId]

		if neighbouringDef and neighbouringDef.Category == "Road" then
			return true
		end
	end

	return false
end

function Building.remove(self: Building): ()
	self.model:Destroy()
end

return Building
