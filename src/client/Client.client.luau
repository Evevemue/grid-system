local RS = game:GetService("ReplicatedStorage")
local services = RS:WaitForChild("Shared"):WaitForChild("Services")
local DataService = require(RS:WaitForChild("Packages"):WaitForChild("DataService")).client

local BuildServiceClient = require(services:WaitForChild("BuildService"):WaitForChild("BuildServiceClient"))
local UI = require(RS:WaitForChild("Shared"):WaitForChild("UI"))

DataService:init()
BuildServiceClient.init()
UI.init()
