local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local CAS = game:GetService("ContextActionService")

local Janitor = require(RS.Packages.Janitor)
local Networker = require(RS.Packages.Networker)

local BuildServiceUtils = require(RS.Shared.Services.BuildService.BuildServiceUtils)
local GridUtils = require(RS.Shared.Modules.GridUtils)
local BuildingDefinitions = require(ReplicatedStorage.Shared.Modules.BuildingDefinitions)
local plr = game.Players.LocalPlayer

local janitor = Janitor.new()

local BuildServiceClient = {}

local networker = Networker.client.new("buildService", BuildServiceClient)

type Grid2 = GridUtils.Grid2

local currentGridPos: Grid2? = nil

local selectedBuildingType: string? = nil

local oldGhostPos: string

local localOccupiedCells: { [string]: boolean } = {}

local ghost: Model? = nil

local oldRotation: number = 0
local currentRotation: number = 0

local function gridKey(gridPos: Grid2): string
	return gridPos.X .. "," .. gridPos.Z
end

local function setGhostColor(ghostModel: Model, blocked: boolean): ()
	local color = if blocked then Color3.fromRGB(255, 0, 0) else Color3.fromRGB(0, 255, 0)

	for _, part in ghostModel:GetDescendants() do
		if part:IsA("BasePart") and part.Name ~= "Bounds" then
			part.Color = color
		end
	end

	local box = ghostModel:FindFirstChild("SelectionBox")
	if box then
		box.Color3 = color
	end
end

local function handleRotate(_actionName, inputState, _inputObject): ()
	if inputState ~= Enum.UserInputState.Begin then
		return
	end
	currentRotation = (currentRotation + 90) % 360
end

local function updateGhostPosition(ghostModel: Model): ()
	if not selectedBuildingType then
		return
	end
	local mouse = plr:GetMouse()
	local mousePos = mouse.Hit.Position

	local size = BuildingDefinitions.Definitions[selectedBuildingType].Size
	currentGridPos = GridUtils.getBuildingOrigin(mousePos, size)
	if not currentGridPos then
		return
	end

	local newGhostPos = gridKey(currentGridPos)
	if oldGhostPos == newGhostPos and oldRotation == currentRotation then
		return
	end

	oldGhostPos = newGhostPos
	oldRotation = currentRotation

	local worldPos = GridUtils.originToCenterWorld(currentGridPos, size)
	local rotationRad = math.rad(currentRotation)
	BuildServiceUtils.tweenModel(ghostModel, CFrame.new(worldPos) * CFrame.Angles(0, rotationRad, 0))

	local cellsNeeded =
		GridUtils.getOccupiedCells(currentGridPos, BuildingDefinitions.Definitions[selectedBuildingType].Size)

	local blocked = false
	for _, cell in cellsNeeded do
		if localOccupiedCells[gridKey(cell)] == true then
			blocked = true
			break
		end
	end

	setGhostColor(ghostModel, blocked)
end

function BuildServiceClient.switchBuilding(buildingType: string): ()
	if buildingType == selectedBuildingType then
		return
	end

	selectedBuildingType = buildingType

	if ghost then
		ghost:Destroy()
	end

	ghost = BuildServiceUtils.createGhostModel(buildingType)
	janitor:Add(ghost)
end

function BuildServiceClient.cellsOccupied(_self, cells: { Grid2 }): ()
	print(cells)
	for _, cell in cells do
		localOccupiedCells[gridKey(cell)] = true
	end
end

function BuildServiceClient.init(): ()
	CAS:BindAction("RotateBuilding", handleRotate, false, Enum.KeyCode.R)

	janitor:Add(RunService.RenderStepped:Connect(function()
		if ghost then
			updateGhostPosition(ghost)
		end
	end))
	janitor:Add(UIS.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			if not selectedBuildingType then
				return
			end
			networker:fire("placeBuilding", selectedBuildingType, currentGridPos, currentRotation)
		end
	end))
end

function BuildServiceClient.destroy(): ()
	CAS:UnbindAction("RotateBuilding")
	janitor:Cleanup()
end

return table.freeze(BuildServiceClient)
