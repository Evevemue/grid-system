local RS = game:GetService("ReplicatedStorage")
local DataService = require(RS.Packages.DataService).client

local plr = game.Players.LocalPlayer

local UpdateCash = {}

function UpdateCash.init(): ()
	print(DataService:get("cash"))
	print("initialized")
	local cashLabel = plr.PlayerGui:WaitForChild("Currencies"):WaitForChild("MainFrame"):WaitForChild("CashLabel")

	local function updateCash(cash: number)
		cashLabel.Text = "$" .. cash
	end

	updateCash(DataService:get("cash"))

	DataService:getChangedSignal("cash"):Connect(function(c)
		updateCash(c)
	end)
end

return UpdateCash
