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
local DataService = require(ReplicatedStorage.Packages.DataService).client
local BuildingDefinitions = require(ReplicatedStorage.Shared.Modules.BuildingDefinitions)
local ToastManager = require(ReplicatedStorage.Shared.Modules.ToastManager)
local AudioServiceClient = require(ReplicatedStorage.Shared.Services.AudioService.AudioServiceClient)
local PlotServiceUtils = require(ReplicatedStorage.Shared.Services.PlotService.PlotServiceUtils)
local plr = game.Players.LocalPlayer
local mouse: Mouse = plr:GetMouse()

local BuildServiceClient = {}

type Grid2 = GridUtils.Grid2

export type BuildMode = "None" | "Placing" | "Destroying"

local currentGridPos: Grid2? = nil

local selectedBuildingId: string? = nil

local lastGhostKey: string

local localOccupiedCells: { [string]: boolean } = {}

local ghost: Model? = nil

local oldRotation: number = 0
local currentRotation: number = 0

local destroyHighlight: Highlight? = nil
local highlightedBuilding: Model? = nil

local PLACE_DEBOUNCE = 0.1
local lastPlaceTime: number = 0

local buildState = {
	isDestroying = false,
	isPlacing = false,
}

local isMouseDown: boolean = false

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
		if buildState.isDestroying then
			self:updateDestroyHighlight()
		elseif ghost then
			self:updateGhostPosition(ghost)
		end
	end))

	self.janitor:Add(UIS.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			isMouseDown = true

			if buildState.isDestroying and highlightedBuilding then
				local gridX = highlightedBuilding:GetAttribute("GridX")
				local gridZ = highlightedBuilding:GetAttribute("GridZ")
				self.networker:fire("removeBuilding", { X = gridX, Z = gridZ })
				AudioServiceClient.play("RemoveBuilding")
			end

			self:attemptPlace()
		end
	end))

	self.janitor:Add(UIS.InputEnded:Connect(function(input, processed)
		if processed then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			isMouseDown = false
		end
	end))
end

function BuildServiceClient.attemptPlace(self: BuildServiceClient): ()
	if not selectedBuildingId or buildState.isPlacing then
		return
	end

	if os.clock() - lastPlaceTime < PLACE_DEBOUNCE then
		return
	end
	lastPlaceTime = os.clock()

	buildState.isPlacing = true
	local result = self.networker:fetch("placeBuilding", selectedBuildingId, currentGridPos, currentRotation)
	buildState.isPlacing = false

	if not result.Success then
		AudioServiceClient.play("CannotPlace")
	else
		AudioServiceClient.play("PlaceBuilding")
	end

	if not result.Success and result.Code then
		local translatedCode = BuildServiceUtils.translateCode(result.Code)
		ToastManager.show(translatedCode)
	end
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

function BuildServiceClient.stopBuilding(
	_self: BuildServiceClient,
	_actionName: string?,
	_inputState: Enum.UserInputState?,
	_inputObject: InputObject?
)
	buildState.isDestroying = false
	selectedBuildingId = nil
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
	if buildState.isDestroying then
		buildState.isDestroying = false
		if destroyHighlight then
			destroyHighlight.Adornee = nil
			destroyHighlight.Enabled = false
		end
		setMode("None")
		return
	end

	buildState.isDestroying = true
	selectedBuildingId = nil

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
		if part:IsA("BasePart") and part.Name ~= "Bounds" and part.Name ~= "POLLUTION_GHOST" then
			part.Color = color
		end
	end
end

local function updateHelper(ghostModel: Model, def: BuildingDefinitions.BuildingDefinition)
	local pollutionGhost = ghostModel:FindFirstChild("POLLUTION_GHOST")
	if def.Industrial then
		local pollutionRadius = def.Industrial.PollutionRadius
		if not pollutionGhost then
			pollutionGhost = Instance.new("Part")
			pollutionGhost.Name = "POLLUTION_GHOST"
			pollutionGhost.Anchored = true
			pollutionGhost.CanCollide = false
			pollutionGhost.CanTouch = false
			pollutionGhost.CanQuery = false
			pollutionGhost.Color = Color3.fromRGB(160, 14, 128)
			pollutionGhost.Transparency = 0.5
			pollutionGhost.Material = Enum.Material.SmoothPlastic
			pollutionGhost.Parent = ghostModel
		end
		local sizeX = def.Size.X * GridUtils.CELL_SIZE + pollutionRadius * GridUtils.CELL_SIZE * 4
		local sizeZ = def.Size.Z * GridUtils.CELL_SIZE + pollutionRadius * GridUtils.CELL_SIZE * 4
		pollutionGhost.Size = Vector3.new(sizeX, 0.5, sizeZ)
		local cf = ghostModel:GetPivot()
		pollutionGhost.CFrame = CFrame.new(Vector3.new(cf.Position.X, 0.25, cf.Position.Z)) * cf.Rotation
	else
		if pollutionGhost then
			pollutionGhost:Destroy()
		end
	end
end

function BuildServiceClient.handleRotate(_self: BuildServiceClient, _actionName, inputState, _inputObject): ()
	if inputState ~= Enum.UserInputState.Begin then
		return
	end
	currentRotation = (currentRotation + 90) % 360
end

function BuildServiceClient.updateGhostPosition(self: BuildServiceClient, ghostModel: Model): ()
	if not selectedBuildingId then
		return
	end
	local mousePos = mouse.Hit.Position

	local size = BuildingDefinitions.Definitions[selectedBuildingId].Size
	currentGridPos = GridUtils.getBuildingOrigin(mousePos, size)
	if not currentGridPos then
		return
	end

	local newGhostPos = GridUtils.gridKey(currentGridPos)
	if lastGhostKey == newGhostPos and oldRotation == currentRotation then
		return
	end

	lastGhostKey = newGhostPos
	oldRotation = currentRotation

	local worldPos = GridUtils.originToCenterWorld(currentGridPos, size)
	local rotationRad = math.rad(currentRotation)
	BuildServiceUtils.tweenModel(ghostModel, CFrame.new(worldPos) * CFrame.Angles(0, rotationRad, 0))

	local cellsNeeded =
		GridUtils.getOccupiedCells(currentGridPos, BuildingDefinitions.Definitions[selectedBuildingId].Size)

	local unlockedPlots = DataService:get("unlockedPlots")

	local blocked = false
	for _, cell in cellsNeeded do
		if localOccupiedCells[GridUtils.gridKey(cell)] == true then
			blocked = true
			break
		end
		if not PlotServiceUtils.isCellUnlocked(cell, unlockedPlots) then
			blocked = true
			break
		end
	end

	setGhostColor(ghostModel, blocked)

	local def = BuildingDefinitions.Definitions[selectedBuildingId]
	updateHelper(ghostModel, def)

	if isMouseDown and currentMode == "Placing" then
		self:attemptPlace()
	end
end

function BuildServiceClient.switchBuilding(self: BuildServiceClient, buildingId: string): ()
	if buildState.isDestroying then
		buildState.isDestroying = false
	end
	if buildingId == selectedBuildingId then
		return
	end

	selectedBuildingId = buildingId
	lastGhostKey = ""
	oldRotation = -1
	isMouseDown = false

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
		localOccupiedCells[GridUtils.gridKey(cell)] = nil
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
