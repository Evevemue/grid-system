local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Packages.React)

local buildingsAssets = ReplicatedStorage.Assets.Buildings

local createElement = React.createElement
local useEffect = React.useEffect
local useRef = React.useRef

-- Definicje wariantów czcionki Montserrat
local MontserratRegular = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Regular)
local MontserratMedium = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Medium)
local MontserratBold = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)

type TileProps = {
	buildingId: string,
	name: string,
	description: string,
	cost: number,
	income: number,
	upkeep: number,
	icon: string,
	onPlace: (buildingId: string) -> (),
}

local function StatRow(props: { icon: string, label: string, value: string, color: Color3, layoutOrder: number })
	return createElement("Frame", {
		Size = UDim2.fromScale(1, 0.28),
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
	}, {
		LeftGroup = createElement("Frame", {
			Size = UDim2.fromScale(0.6, 1),
			BackgroundTransparency = 1,
		}, {
			List = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0.08, 0),
			}),
			Icon = createElement("TextLabel", {
				Size = UDim2.fromScale(0.2, 1),
				BackgroundTransparency = 1,
				Text = props.icon,
				TextSize = 13,
				TextColor3 = props.color,
				FontFace = MontserratBold,
			}),
			Label = createElement("TextLabel", {
				Size = UDim2.fromScale(0.75, 1),
				BackgroundTransparency = 1,
				Text = props.label,
				TextColor3 = Color3.fromHex("#A0B0C0"),
				FontFace = MontserratMedium,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
			}),
		}),

		Value = createElement("TextLabel", {
			Size = UDim2.fromScale(0.4, 1),
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			BackgroundTransparency = 1,
			Text = props.value,
			TextColor3 = props.color,
			FontFace = MontserratBold,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Right,
		}),
	})
end

local function BuildingTile(props: TileProps)
	local viewportRef = useRef(nil)

	useEffect(function()
		local viewport = viewportRef.current
		if not viewport then
			return
		end

		local asset = buildingsAssets:FindFirstChild(props.buildingId)
		if not asset then
			return
		end

		local model = asset:Clone()
		model:PivotTo(CFrame.new())
		model.Parent = viewport

		local bounds, size = model:GetBoundingBox()
		local camera = Instance.new("Camera")
		camera.FieldOfView = 38

		local radius = math.max(size.X, size.Y, size.Z) * 1.8

		camera.CFrame = CFrame.lookAt(bounds.Position + Vector3.new(radius, radius * 0.9, radius), bounds.Position)

		camera.Parent = viewport
		viewport.CurrentCamera = camera

		return function()
			model:Destroy()
			camera:Destroy()
		end
	end, { props.buildingId })

	return createElement("Frame", {
		Size = UDim2.fromScale(0.23, 1),
		BackgroundColor3 = Color3.fromHex("#1D2733"),
	}, {
		Corner = createElement("UICorner", { CornerRadius = UDim.new(0.05, 0) }),
		Stroke = createElement("UIStroke", {
			Color = Color3.fromHex("#2C3A4B"),
			Thickness = 1,
		}),
		Padding = createElement("UIPadding", {
			PaddingTop = UDim.new(0.04, 0),
			PaddingBottom = UDim.new(0.04, 0),
			PaddingLeft = UDim.new(0.05, 0),
			PaddingRight = UDim.new(0.05, 0),
		}),
		List = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			Padding = UDim.new(0.02, 0),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),

		-- Viewport podglądu budynku
		Viewport = createElement("ViewportFrame", {
			ref = viewportRef,
			Size = UDim2.fromScale(1, 0.36),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Ambient = Color3.fromRGB(200, 200, 200),
			LightColor = Color3.new(1, 1, 1),
			LayoutOrder = 1,
		}),

		-- Nazwa
		Title = createElement("TextLabel", {
			Size = UDim2.fromScale(1, 0.08),
			BackgroundTransparency = 1,
			Text = props.name,
			TextColor3 = Color3.new(1, 1, 1),
			FontFace = MontserratBold,
			TextSize = 15,
			TextXAlignment = Enum.TextXAlignment.Center,
			LayoutOrder = 2,
		}),

		-- Opis
		Description = createElement("TextLabel", {
			Size = UDim2.fromScale(1, 0.12),
			BackgroundTransparency = 1,
			Text = props.description,
			TextColor3 = Color3.fromHex("#8A9BAE"),
			FontFace = MontserratRegular,
			TextSize = 11,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			LayoutOrder = 3,
		}),

		-- Kontener Statystyk
		StatsContainer = createElement("Frame", {
			Size = UDim2.fromScale(1, 0.22),
			BackgroundTransparency = 1,
			LayoutOrder = 4,
		}, {
			List = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				Padding = UDim.new(0.02, 0),
			}),

			CostStat = createElement(StatRow, {
				icon = "$",
				label = "Cost",
				value = string.format("$%d", props.cost),
				color = Color3.fromHex("#4CAF50"),
				layoutOrder = 1,
			}),

			IncomeStat = createElement(StatRow, {
				icon = "📈",
				label = "Income",
				value = string.format("$%d /s", props.income),
				color = Color3.fromHex("#4CAF50"),
				layoutOrder = 2,
			}),

			UpkeepStat = createElement(StatRow, {
				icon = "⚒",
				label = "Upkeep",
				value = string.format("$%d /s", props.upkeep),
				color = Color3.fromHex("#FF9800"),
				layoutOrder = 3,
			}),
		}),

		-- Przycisk Stawiania (Place)
		PlaceButton = createElement("TextButton", {
			Size = UDim2.fromScale(1, 0.12),
			BackgroundColor3 = Color3.fromHex("#2B73E8"),
			AutoButtonColor = true,
			Text = "",
			LayoutOrder = 5,
			[React.Event.MouseButton1Click] = function()
				props.onPlace(props.buildingId)
			end,
		}, {
			Corner = createElement("UICorner", { CornerRadius = UDim.new(0.2, 0) }),
			Layout = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0.05, 0),
			}),
			Icon = createElement("TextLabel", {
				Size = UDim2.fromScale(0.15, 1),
				BackgroundTransparency = 1,
				Text = "⚒",
				TextColor3 = Color3.new(1, 1, 1),
				TextSize = 14,
				FontFace = MontserratBold,
			}),
			Text = createElement("TextLabel", {
				Size = UDim2.fromScale(0.4, 1),
				BackgroundTransparency = 1,
				Text = "Place",
				TextColor3 = Color3.new(1, 1, 1),
				FontFace = MontserratBold,
				TextSize = 14,
			}),
		}),
	})
end

return BuildingTile
