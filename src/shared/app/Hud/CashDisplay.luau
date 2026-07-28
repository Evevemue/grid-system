local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataService = require(ReplicatedStorage.Packages.DataService).client
local FormatNumber = require(ReplicatedStorage.Packages.FormatNumber).Simple
local React = require(ReplicatedStorage.Packages.React)
local UITheme = require(ReplicatedStorage.Shared.Modules.UITheme)

local useState, useEffect = React.useState, React.useEffect
local createElement = React.createElement

local MontserratBold = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)

local plr = game.Players.LocalPlayer

local function CashDisplay()
	local cash, setCash = useState(0)
	local income, setIncome = useState(0)

	useEffect(function()
		local initialCash = DataService:get("cash")
		setCash(tonumber(initialCash) or 0)

		local con = DataService:getChangedSignal("cash"):Connect(function(newCash)
			setCash(tonumber(newCash) or 0)
		end)

		return function()
			con:Disconnect()
		end
	end, {})

	useEffect(function()
		setIncome(plr:GetAttribute("IncomePerSecond") or 0)
		local con = plr:GetAttributeChangedSignal("IncomePerSecond"):Connect(function()
			setIncome(plr:GetAttribute("IncomePerSecond") or 0)
		end)

		return function()
			con:Disconnect()
		end
	end, {})

	local roundedIncome = math.round(income * 10) / 10
	local incomeText = string.format("%s$%.1f/s", roundedIncome >= 0 and "+" or "-", math.abs(roundedIncome))

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 12),
		Size = UDim2.new(0, 180, 0, 42),
		BackgroundColor3 = UITheme.Colors.Background,
	}, {
		Corner = createElement("UICorner", {
			CornerRadius = UDim.new(0, 10),
		}),
		Stroke = createElement("UIStroke", {
			Color = UITheme.Colors.PanelBorder,
			Thickness = 2,
		}),
		Padding = createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
		}),
		Container = createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
		}, {
			List = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 8),
			}),
			Icon = createElement("TextLabel", {
				Size = UDim2.fromOffset(20, 20),
				BackgroundTransparency = 1,
				Text = "$",
				TextColor3 = UITheme.Colors.Green,
				FontFace = MontserratBold,
				TextSize = 20,
			}),
			TextLabel = createElement("TextLabel", {
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.new(0, 0, 1, 0),
				BackgroundTransparency = 1,
				Text = `{FormatNumber.FormatCompact(math.round(cash), ".#")} ({incomeText})`,
				TextColor3 = Color3.fromHex("#FFFFFF"),
				FontFace = MontserratBold,
				TextSize = 18,
				TextXAlignment = Enum.TextXAlignment.Left,
			}),
		}),
	})
end

return CashDisplay
