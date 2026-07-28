local RS = game:GetService("ReplicatedStorage")
local GridUtils = require(RS.Shared:WaitForChild("Modules"):WaitForChild("GridUtils"))
local BuildingDefinitions = require(RS.Shared:WaitForChild("Modules"):WaitForChild("BuildingDefinitions"))

type Grid2 = GridUtils.Grid2

local Building = {}
Building.__index = Building

export type GetBuildingAt = (gridPos: Grid2) -> Building?

local ISSUE_INFO: {
	[BuildingIssue]: {
		Text: string,
		TextColor: Color3,
		StrokeColor: Color3,
	},
} = {
	NoRoad = {
		Text = "🛣️ Need road!",
		TextColor = Color3.fromRGB(255, 170, 0),
		StrokeColor = Color3.fromRGB(110, 70, 0),
	},

	NoHighway = {
		Text = "🛣️ Need highway!",
		TextColor = Color3.fromRGB(255, 170, 0),
		StrokeColor = Color3.fromRGB(110, 70, 0),
	},

	NoWorkers = {
		Text = "👷 Need workers!",
		TextColor = Color3.fromRGB(255, 255, 80),
		StrokeColor = Color3.fromRGB(90, 90, 0),
	},

	NoGoods = {
		Text = "📦 Need goods!",
		TextColor = Color3.fromRGB(90, 190, 255),
		StrokeColor = Color3.fromRGB(20, 70, 120),
	},
	Pollution = {
		Text = "🏭 Pollution!",
		TextColor = Color3.fromRGB(180, 255, 120),
		StrokeColor = Color3.fromRGB(50, 90, 20),
	},
}

local ISSUE_PRIORITY: { BuildingIssue } = {
	"NoRoad",
	"NoHighway",
	"Pollution",
	"NoWorkers",
	"NoGoods",
}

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

export type ResidentialState = {
	currentResidents: number,

	pollutionNerf: number,
}

export type CommercialState = {
	currentWorkers: number,
	workerEfficiency: number,

	currentGoods: number,
	goodsEfficiency: number,
}

export type IndustrialState = {
	currentWorkers: number,
	workerEfficiency: number,

	goodsProduction: number,
}

export type BuildingIssue = "NoRoad" | "NoHighway" | "NoWorkers" | "NoGoods" | "Pollution"

export type Building = typeof(setmetatable(
	{} :: {
		model: Model,
		buildingId: string,
		gridPos: Grid2,
		rotation: number,
		definition: BuildingDefinitions.BuildingDefinition,

		-- billboard
		statusLabel: TextLabel?,
		incomeLabel: TextLabel?,
		statusStroke: UIStroke,
		incomeStroke: UIStroke,

		-- simulation
		residential: ResidentialState?,
		commercial: CommercialState?,
		industrial: IndustrialState?,

		-- misc
		issues: { [BuildingIssue]: boolean },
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

	local def = BuildingDefinitions.Definitions[buildingId]

	local residential
	local commercial
	local industrial

	if def.Residential then
		residential = {
			currentResidents = 0,
			pollutionNerf = 0,
		}
	end
	if def.Commercial then
		commercial = {
			currentWorkers = 0,
			workerEfficiency = 0,
			currentGoods = 0,
			goodsEfficiency = 0,
		}
	end
	if def.Industrial then
		industrial = {
			currentWorkers = 0,
			workerEfficiency = 0,

			goodsProduction = 0,
		}
	end

	local self = setmetatable({
		model = model,
		buildingId = buildingId,
		gridPos = gridPos,
		rotation = rotation,
		definition = def,

		statusLabel = statusLabel,
		incomeLabel = incomeLabel,
		statusStroke = statusStroke,
		incomeStroke = incomeStroke,

		residential = residential,
		commercial = commercial,
		industrial = industrial,

		issues = {},
	}, Building)

	return self
end

function Building.getWorkerState(self)
	if self.commercial then
		return self.commercial
	end

	if self.industrial then
		return self.industrial
	end

	return nil
end

function Building.simulateResidential(self: Building)
	if not self.residential then
		return
	end

	if not self:isOperational() then
		self.residential.currentResidents = 0
		return
	end

	if self.definition.Residential then
		self.residential.currentResidents = self.definition.Residential.Residents
	end
end

function Building.updateStatus(self: Building, getBuildingAt: GetBuildingAt, connectedRoads: { [Building]: boolean })
	self:clearIssues()
	local def = self.definition

	if def.Road then
		return
	end

	local requiresRoad = def.Residential or def.Commercial or def.Industrial

	if not requiresRoad then
		return
	end

	if not self:hasAdjacentRoad(getBuildingAt) then
		self:addIssue("NoRoad")
		return
	end

	if not self:hasHighwayConnection(getBuildingAt, connectedRoads) then
		self:addIssue("NoHighway")
		return
	end
end

function Building.getResidents(self: Building): number
	if self.residential then
		return self.residential.currentResidents
	else
		return 0
	end
end

function Building.setWorkers(self: Building, count: number)
	local state = self:getWorkerState()

	if not state then
		return
	end
	state.currentWorkers = count
	state.workerEfficiency = math.clamp(count / self:getRequiredWorkers(), 0, 1)

	if state.workerEfficiency < 1 then
		self:addIssue("NoWorkers")
	end
end

function Building.getWorkers(self: Building): number
	local state = self:getWorkerState()

	if not state then
		return 0
	end

	return state.currentWorkers
end

function Building.getWorkerEfficiency(self: Building): number
	local state = self:getWorkerState()

	if not state then
		return 1
	end

	return state.workerEfficiency
end

function Building.getRequiredWorkers(self: Building): number
	local def = self.definition
	if not def then
		return 0
	end

	if def.Commercial then
		return def.Commercial.RequiredWorkers
	end

	if def.Industrial then
		return def.Industrial.RequiredWorkers
	end

	return 0
end

function Building.setGoodsProduction(self: Building, amount: number)
	if not self.industrial then
		return
	end

	self.industrial.goodsProduction = amount
end

function Building.getGoodsProduction(self: Building): number
	if not self.industrial then
		return 0
	end

	return self.industrial.goodsProduction
end

function Building.getMaxGoodsProduction(self: Building): number
	if not self.definition.Industrial then
		return 0
	end

	return self.definition.Industrial.GoodsProduction
end

function Building.updateGoodsProduction(self: Building)
	if not self.industrial then
		return
	end

	self.industrial.goodsProduction = self:getMaxGoodsProduction() * self.industrial.workerEfficiency
end

function Building.setGoods(self: Building, count: number)
	if not self.commercial then
		return
	end

	self.commercial.currentGoods = count

	local required = self:getRequiredGoods()

	if required == 0 then
		self.commercial.goodsEfficiency = 1
	else
		self.commercial.goodsEfficiency = math.clamp(count / required, 0, 1)
	end

	if self.commercial.goodsEfficiency < 1 then
		self:addIssue("NoGoods")
	end
end

function Building.getGoods(self: Building): number
	if not self.commercial then
		return 0
	end

	return self.commercial.currentGoods
end

function Building.getGoodsEfficiency(self: Building): number
	if not self.commercial then
		return 1
	end

	return self.commercial.goodsEfficiency
end

function Building.getRequiredGoods(self: Building): number
	if not self.definition.Commercial then
		return 0
	end

	return self.definition.Commercial.RequiredGoods
end

function Building.getIncomeMultiplier(self: Building): number
	if not self:isOperational() then
		return 0
	end

	local multiplier = 1

	if self.commercial then
		multiplier *= self.commercial.workerEfficiency
		multiplier *= self.commercial.goodsEfficiency
	elseif self.industrial then
		local maxProduction = self:getMaxGoodsProduction()

		if maxProduction > 0 then
			multiplier *= self:getGoodsProduction() / maxProduction
		else
			multiplier = 0
		end
	elseif self.residential then
		multiplier -= multiplier * self.residential.pollutionNerf
	end

	return multiplier
end

function Building.getIncome(self: Building): number
	if not self.definition.Economy then
		return 0
	end

	local income = self.definition.Economy.BaseIncome
	if not income then
		return 0
	end

	return income * self:getIncomeMultiplier()
end

function Building.getUpkeep(self: Building): number
	if not self.definition.Economy then
		return 0
	end

	return self.definition.Economy.Upkeep or 0
end

function Building.getNettoIncome(self: Building): number
	return self:getIncome() - self:getUpkeep()
end

function Building.updateBillboard(self: Building)
	if self.statusLabel then
		local issue = self:getHighestPriorityIssue()
		local info = ISSUE_INFO[issue]

		if not issue then
			applyLabelVisual(self.statusLabel, nil, Color3.new(), self.statusStroke, Color3.new(), false)
		else
			applyLabelVisual(self.statusLabel, info.Text, info.TextColor, self.statusStroke, info.StrokeColor, true)
		end
	end
	if self.incomeLabel then
		local income = self:getNettoIncome()

		local incomeColor
		local strokeColor

		if income > 0 then
			incomeColor = Color3.fromRGB(111, 230, 37)
			strokeColor = Color3.fromRGB(29, 58, 9)
		else
			incomeColor = Color3.fromRGB(255, 48, 48)
			strokeColor = Color3.fromRGB(102, 13, 13)
		end

		local incomeText = string.format("%s$%.1f/s", income >= 0 and "+" or "-", math.abs(income))

		applyLabelVisual(self.incomeLabel, incomeText, incomeColor, self.incomeStroke, strokeColor, true)
	end

	local smokePart = self.model:FindFirstChild("SmokePart")
	if smokePart then
		local smoke = smokePart:FindFirstChild("Smoke")
		if smoke then
			smoke.Enabled = self:isOperational()
		end
	end
end

function Building.isOperational(self: Building): boolean
	local issues = self.issues

	return not issues["NoRoad"] and not issues["NoHighway"]
end

function Building.getCellsAround(self: Building): { Grid2 }
	return GridUtils.getCellsAround(self.gridPos, self:getSize())
end

function Building.getSize(self: Building): Grid2
	local def = self.definition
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

function Building.getBuildingsInPollutionRadius(self: Building, getBuildingAt: GetBuildingAt)
	if not self.definition.Industrial then
		return {}
	end

	if not self:isOperational() then
		return {}
	end

	local radius = self.definition.Industrial.PollutionRadius
	local cellsInRadius = GridUtils.getCellsInRadius(self.gridPos, self:getSize(), radius)

	local buildings: { Building } = {}
	local seen: { [Building]: boolean } = {}
	for _, cell in cellsInRadius do
		local buildingInCell = getBuildingAt(cell)
		if buildingInCell and not seen[buildingInCell] then
			seen[buildingInCell] = true
			table.insert(buildings, buildingInCell)
		end
	end

	return buildings
end

function Building.getIssues(self: Building): { [BuildingIssue]: boolean }
	return self.issues
end

function Building.getHighestPriorityIssue(self: Building): BuildingIssue?
	for _, issue in ISSUE_PRIORITY do
		if self.issues[issue] then
			return issue
		end
	end

	return nil
end

function Building.clearIssues(self: Building)
	table.clear(self.issues)
end

function Building.addIssue(self: Building, issue: BuildingIssue)
	self.issues[issue] = true
end

function Building.remove(self: Building): ()
	self.model:Destroy()
end

return Building
