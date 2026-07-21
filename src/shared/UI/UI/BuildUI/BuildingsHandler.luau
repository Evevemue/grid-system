local RS = game:GetService("ReplicatedStorage")

local buildingsAssets = RS:WaitForChild("Assets"):WaitForChild("Buildings")

local buildingTemplate = RS:WaitForChild("Assets"):WaitForChild("UITemplates"):WaitForChild("BuildingTemplate")

local BuildServiceClient = require(
	RS:WaitForChild("Shared"):WaitForChild("Services"):WaitForChild("BuildService"):WaitForChild("BuildServiceClient")
)
local BuildingDefinitions =
	require(RS:WaitForChild("Shared"):WaitForChild("Modules"):WaitForChild("BuildingDefinitions"))

local Definitions = BuildingDefinitions.Definitions

local plrGui = game.Players.LocalPlayer:WaitForChild("PlayerGui")
local buildingsFrame = plrGui:WaitForChild("SelectBuilding"):WaitForChild("MainFrame"):WaitForChild("Buildings")

local BuildingsHandler = {}

function BuildingsHandler.init(): ()
	for _, buildingDef in Definitions do
		local buildingModel = buildingsAssets:FindFirstChild(buildingDef.Id):Clone()
		if not buildingModel then
			continue
		end
		buildingModel:PivotTo(CFrame.new(0, 0, 0))
		local template = buildingTemplate:Clone()
		local viewport = template:FindFirstChild("ViewportFrame")
		local frame = template:FindFirstChild("RightFrame")
		local nameLabel = frame:FindFirstChild("1NameLabel")
		local costLabel = frame:FindFirstChild("2CostLabel")
		local buildBtn: TextButton = frame:FindFirstChild("3BuildButton")

		nameLabel.Text = buildingDef.Name
		costLabel.Text = "$" .. buildingDef.Cost
		buildingModel.Parent = viewport

		template.Parent = buildingsFrame

		buildBtn.Activated:Connect(function()
			BuildServiceClient.switchBuilding(buildingDef.Id)
		end)
	end
end

return BuildingsHandler
