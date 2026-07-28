local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Packages.React)
local UITheme = require(ReplicatedStorage.Shared.Modules.UITheme)
local ReactSpring = require(ReplicatedStorage.Packages.ReactSpring)

local plr = game.Players.LocalPlayer

local useState, useEffect = React.useState, React.useEffect
local createElement = React.createElement

local function Container(props)
	local styles, api = ReactSpring.useSpring(function()
		return {
			fill = props.demand,
		}
	end)

	useEffect(function()
		api.start({
			fill = props.demand,
		})
	end, { props.demand })

	return createElement("Frame", {
		Size = UDim2.fromScale(0.27, 1),
		BackgroundColor3 = UITheme.Colors.PanelBorder,
	}, {
		Corner = createElement("UICorner", {
			CornerRadius = UDim.new(0, 4),
		}),
		Fill = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(0.5, 1),
			Size = styles.fill:map(function(v)
				return UDim2.fromScale(1, v)
			end),
			BackgroundColor3 = props.color,
		}, {
			Corner = createElement("UICorner", {
				CornerRadius = UDim.new(0, 4),
			}),
		}),
	})
end

local function DemandInfo()
	local residential, setResidential = useState(plr:GetAttribute("ResidentialDemand") or 0)
	local commercial, setCommercial = useState(plr:GetAttribute("CommercialDemand") or 0)
	local industrial, setIndustrial = useState(plr:GetAttribute("IndustrialDemand") or 0)

	useEffect(function()
		local function updateResidential()
			local newDemand = plr:GetAttribute("ResidentialDemand") or 0
			setResidential(newDemand)
		end

		updateResidential()

		local con = plr:GetAttributeChangedSignal("ResidentialDemand"):Connect(updateResidential)

		return function()
			con:Disconnect()
		end
	end, {})
	useEffect(function()
		local function updateCommercial()
			local newDemand = plr:GetAttribute("CommercialDemand") or 0
			setCommercial(newDemand)
		end

		updateCommercial()

		local con = plr:GetAttributeChangedSignal("CommercialDemand"):Connect(updateCommercial)

		return function()
			con:Disconnect()
		end
	end, {})
	useEffect(function()
		local function updateIndustrial()
			local newDemand = plr:GetAttribute("IndustrialDemand") or 0
			setIndustrial(newDemand)
		end

		updateIndustrial()

		local con = plr:GetAttributeChangedSignal("IndustrialDemand"):Connect(updateIndustrial)

		return function()
			con:Disconnect()
		end
	end, {})

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.33, 0, 0, 12),
		Size = UDim2.new(0, 75, 0, 42),
		BackgroundColor3 = Color3.fromHex("#121922"),
	}, {
		Corner = createElement("UICorner", {
			CornerRadius = UDim.new(0, 10),
		}),
		Stroke = createElement("UIStroke", {
			Color = Color3.fromHex("#222E3C"),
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
			Padding = createElement("UIPadding", {
				PaddingTop = UDim.new(0, 4),
				PaddingBottom = UDim.new(0, 4),
			}),
			List = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 8),
			}),
			Residential = createElement(Container, {
				color = Color3.fromRGB(52, 199, 89),
				demand = residential,
				Layout = 1,
			}),

			Commercial = createElement(Container, {
				color = Color3.fromRGB(52, 152, 255),
				demand = commercial,
				Layout = 2,
			}),

			Industrial = createElement(Container, {
				color = Color3.fromRGB(255, 204, 0),
				demand = industrial,
				Layout = 3,
			}),
		}),
	})
end

return DemandInfo
