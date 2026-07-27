local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataService = require(ReplicatedStorage.Packages.DataService).server
local Networker = require(ReplicatedStorage.Packages.Networker)
local GridUtils = require(ReplicatedStorage.Shared.Modules.GridUtils)
local PlotsDefinitions = require(ReplicatedStorage.Shared.Modules.PlotsDefinitions)
local PlotServiceServer = {}

type Grid2 = GridUtils.Grid2

local plotsModels = workspace:WaitForChild("Plots")

local unlockedCells: { [string]: boolean } = {}

function PlotServiceServer.init(self: PlotServiceServer)
	self.networker = Networker.server.new("PlotService", self, {
		self.tryUnlockPlot,
	})

	Players.PlayerAdded:Connect(function(plr: Player)
		self:loadPlayerPlots(plr)
	end)
end

function PlotServiceServer.tryUnlockPlot(self: PlotServiceServer, plr: Player, plotId: string): boolean
	local plrCash = DataService:get(plr, "cash")
	local plrPlots = DataService:get(plr, "unlockedPlots")
	local def = PlotsDefinitions.Definitions[plotId]
	if not def or not plrCash or not plrPlots or plrPlots[plotId] then
		return false
	end
	if plrCash >= def.Cost then
		DataService:update(plr, "cash", function(c)
			return c - def.Cost
		end)
		self:unlockPlot(plr, plotId, true)
		return true
	else
		return false
	end
end

function PlotServiceServer.unlockPlot(_self: PlotServiceServer, plr: Player, plotId: string, save: boolean?)
	local def = PlotsDefinitions.Definitions[plotId]
	if not def then
		warn("no plot definition")
		return
	end
	for x = 0, 21 do
		for z = 0, 21 do
			unlockedCells[GridUtils.gridKey({ X = def.Origin.X + x, Z = def.Origin.Z + z })] = true
		end
	end

	if save then
		DataService:arrayInsert(plr, "unlockedPlots", plotId)
	end

	local model = plotsModels:FindFirstChild(plotId)
	if model then
		model:Destroy()
	end
end

function PlotServiceServer.loadPlayerPlots(self: PlotServiceServer, plr: Player): ()
	DataService:waitForData(plr)

	local savedPlots = DataService:get(plr, "unlockedPlots")

	if #savedPlots == 0 then
		self:unlockPlot(plr, "Starter", true)
	else
		for _, plotId in savedPlots do
			self:unlockPlot(plr, plotId, false)
		end
	end
end

function PlotServiceServer.isCellUnlocked(gridPos: Grid2): boolean
	return unlockedCells[GridUtils.gridKey(gridPos)] == true
end

type PlotServiceServer = typeof(PlotServiceServer) & {
	networker: Networker.Server,
}

return PlotServiceServer :: PlotServiceServer
