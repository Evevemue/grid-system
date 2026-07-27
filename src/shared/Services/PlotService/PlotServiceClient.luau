local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Networker = require(ReplicatedStorage.Packages.Networker)
local PlotConfirmManager = require(ReplicatedStorage.Shared.Modules.PlotConfirmManager)
local PlotsDefinitions = require(ReplicatedStorage.Shared.Modules.PlotsDefinitions)
local PlotServiceClient = {}

local plotsModels = workspace:WaitForChild("Plots")

function PlotServiceClient.init(self: PlotServiceClient): ()
	self.networker = Networker.client.new("PlotService", PlotServiceClient)

	for _, plot in plotsModels:GetChildren() do
		local terrain = plot:FindFirstChild("Terrain")
		local sign = plot:FindFirstChild("Sign")
		if not terrain or not sign then
			continue
		end
		local costLabel = sign.Text.SurfaceGui.CostLabel
		local clickDetector = sign.ClickDetector :: ClickDetector

		local def = PlotsDefinitions.Definitions[plot.Name]
		if not def then
			continue
		end
		costLabel.Text = "$" .. def.Cost

		clickDetector.MouseHoverEnter:Connect(function()
			self:onSignHoverStart(terrain)
		end)

		clickDetector.MouseHoverLeave:Connect(function()
			self:onSignHoverEnd(terrain)
		end)
		clickDetector.MouseClick:Connect(function()
			PlotConfirmManager.request(plot.Name, def.Cost)
		end)
	end
end

function PlotServiceClient.onSignHoverStart(_self: PlotServiceClient, terrain: BasePart): ()
	if terrain:FindFirstChildWhichIsA("Highlight") then
		return
	end
	local highlight = Instance.new("Highlight")
	highlight.Parent = terrain
	highlight.Adornee = terrain
	highlight.FillColor = Color3.fromRGB(22, 136, 31)
	highlight.FillTransparency = 0.8
	highlight.OutlineColor = Color3.fromRGB(75, 255, 105)
end

function PlotServiceClient.onSignHoverEnd(_self: PlotServiceClient, terrain: BasePart): ()
	local highlight = terrain:FindFirstChildWhichIsA("Highlight")
	if highlight then
		highlight:Destroy()
	end
end

type PlotServiceClient = typeof(PlotServiceClient) & {
	networker: Networker.Client,
}

return PlotServiceClient :: PlotServiceClient
