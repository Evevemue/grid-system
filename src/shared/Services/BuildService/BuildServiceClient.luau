local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local CAS = game:GetService("ContextActionService")
local CollectionService = game:GetService("CollectionService")

local Janitor = require(RS.Packages.Janitor)
local Networker = require(RS.Packages.Networker)

local BuildServiceUtils = require(RS.Shared.Services.BuildService.BuildServiceUtils)
local GridUtils = require(RS.Shared.Modules.GridUtils)
local BuildingDefinitions = require(ReplicatedStorage.Shared.Modules.BuildingDefinitions)
local plr = game.Players.LocalPlayer
local mouse: Mouse = plr:GetMouse()

local BuildServiceClient = {}

type Grid2 = GridUtils.Grid2

export type BuildMode = "None" | "Placing" | "Destroying"

local currentGridPos: Grid2? = nil

local selectedbuildingId: string? = nil

local oldGhostPos: string

local localOccupiedCells: { [string]: boolean } = {}

local ghost: Model? = nil

local oldRotation: number = 0
local currentRotation: number = 0

local destroyHighlight: Highlight? = nil
local highlightedBuilding: Model? = nil

local isDestroying: boolean = false

local modeChangedEvent = Instance.new("BindableEvent")

local currentMode: BuildMode = "None"

BuildServiceClient.modeChanged = modeChangedEvent.Event

function BuildServiceClient.init(self: BuildServiceClient): ()
	self.janitor = Janitor.new()
	self.networker = Networker.client.new("buildService", self)

	destroyHighlight = BuildServiceUtils.createHighlight()
	if not destroyHighlight then
		return
	end
	destroyHighlight.Enabled = false
	destroyHighlight.Adornee = nil
	destroyHighlight.Parent = workspace

	self.janitor:Add(destroyHighlight)

	self:toggleDestroying()

	CAS:BindAction(
		"RotateBuilding",
		function(actionName: string, inputState: Enum.UserInputState, inputObject: InputObject)
			self:handleRotate(actionName, inputState, inputObject)
		end,
		false,
		Enum.KeyCode.R
	)
	CAS:BindAction(
		"StopBuilding",
		function(actionName: string, inputState: Enum.UserInputState, inputObject: InputObject)
			self:stopBuilding(actionName, inputState, inputObject)
		end,
		false,
		Enum.KeyCode.Q
	)

	self.janitor:Add(RunService.RenderStepped:Connect(function()
		if isDestroying then
			self:updateDestroyHighlight()
		elseif ghost then
			self.updateGhostPosition(ghost)
		end
	end))

	self.janitor:Add(UIS.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			if isDestroying and highlightedBuilding then
				local gridX = highlightedBuilding:GetAttribute("GridX")
				local gridZ = highlightedBuilding:GetAttribute("GridZ")
				self.networker:fire("removeBuilding", { X = gridX, Z = gridZ })
			end

			if not selectedbuildingId then
				return
			end
			self.networker:fire("placeBuilding", selectedbuildingId, currentGridPos, currentRotation)
		end
	end))
end

function BuildServiceClient:getMode(): BuildMode
	return currentMode
end

local function setMode(newMode: BuildMode)
	if currentMode == newMode then
		return
	end

	currentMode = newMode
	modeChangedEvent:Fire(newMode)
end

function BuildServiceClient:stopBuilding(...)
	isDestroying = false
	selectedbuildingId = nil
	highlightedBuilding = nil

	if ghost then
		ghost:Destroy()
		ghost = nil
	end

	if destroyHighlight then
		destroyHighlight.Adornee = nil
		destroyHighlight.Enabled = false
	end

	setMode("None")
end

local function getTargetBuilding(): Model?
	local current: Instance? = mouse.Target

	while current and current ~= workspace do
		if current:IsA("Model") and CollectionService:HasTag(current, "Building") then
			return current
		end

		current = current.Parent
	end

	return nil
end

function BuildServiceClient.toggleDestroying(self: BuildServiceClient): ()
	if isDestroying then
		isDestroying = false
		if destroyHighlight then
			destroyHighlight.Adornee = nil
			destroyHighlight.Enabled = false
		end
		setMode("None")
		return
	end

	isDestroying = true
	selectedbuildingId = nil

	if ghost then
		ghost:Destroy()
		ghost = nil
	end

	setMode("Destroying")

	self:updateDestroyHighlight()
end

function BuildServiceClient.updateDestroyHighlight(_self: BuildServiceClient): ()
	if not destroyHighlight then
		return
	end

	local building = getTargetBuilding()

	if building == highlightedBuilding then
		return
	end

	highlightedBuilding = building
	destroyHighlight.Adornee = building
	destroyHighlight.Enabled = building ~= nil
end

local function setGhostColor(ghostModel: Model, blocked: boolean): ()
	local color = if blocked then Color3.fromRGB(255, 0, 0) else Color3.fromRGB(0, 255, 0)

	for _, part in ghostModel:GetDescendants() do
		if part:IsA("BasePart") and part.Name ~= "Bounds" then
			part.Color = color
		end
	end
end

function BuildServiceClient.handleRotate(_self: BuildServiceClient, _actionName, inputState, _inputObject): ()
	if inputState ~= Enum.UserInputState.Begin then
		return
	end
	currentRotation = (currentRotation + 90) % 360
end

function BuildServiceClient.updateGhostPosition(ghostModel: Model): ()
	if not selectedbuildingId then
		return
	end
	local mousePos = mouse.Hit.Position

	local size = BuildingDefinitions.Definitions[selectedbuildingId].Size
	currentGridPos = GridUtils.getBuildingOrigin(mousePos, size)
	if not currentGridPos then
		return
	end

	local newGhostPos = GridUtils.gridKey(currentGridPos)
	if oldGhostPos == newGhostPos and oldRotation == currentRotation then
		return
	end

	oldGhostPos = newGhostPos
	oldRotation = currentRotation

	local worldPos = GridUtils.originToCenterWorld(currentGridPos, size)
	local rotationRad = math.rad(currentRotation)
	BuildServiceUtils.tweenModel(ghostModel, CFrame.new(worldPos) * CFrame.Angles(0, rotationRad, 0))

	local cellsNeeded =
		GridUtils.getOccupiedCells(currentGridPos, BuildingDefinitions.Definitions[selectedbuildingId].Size)

	local blocked = false
	for _, cell in cellsNeeded do
		if localOccupiedCells[GridUtils.gridKey(cell)] == true then
			blocked = true
			break
		end
	end

	setGhostColor(ghostModel, blocked)
end

function BuildServiceClient.switchBuilding(self: BuildServiceClient, buildingId: string): ()
	if isDestroying then
		isDestroying = false
	end
	if buildingId == selectedbuildingId then
		return
	end

	selectedbuildingId = buildingId

	setMode("Placing")

	if ghost then
		ghost:Destroy()
	end

	ghost = BuildServiceUtils.createGhostModel(buildingId)
	self.janitor:Add(ghost)
end

function BuildServiceClient.cellsOccupied(_self, cells: { Grid2 }): ()
	for _, cell in cells do
		localOccupiedCells[GridUtils.gridKey(cell)] = true
	end
end

function BuildServiceClient.cellsFreed(_self, cells: { Grid2 }): ()
	for _, cell in cells do
		localOccupiedCells[GridUtils.gridKey(cell)] = false
	end
end

function BuildServiceClient.destroy(self: BuildServiceClient): ()
	CAS:UnbindAction("RotateBuilding")
	self.janitor:Cleanup()
end

type BuildServiceClient = typeof(BuildServiceClient) & {
	networker: Networker.Client,
	janitor: Janitor.Janitor,
}

return BuildServiceClient :: BuildServiceClient
