local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Packages.React)

local buildingsAssets = ReplicatedStorage.Assets.Buildings

local createElement = React.createElement
local useRef, useEffect = React.useRef, React.useEffect

type TileProps = {
	buildingId: string,
	name: string,
	cost: number,
	onPlace: (buildingId: string) -> any,
}

local function BuildingTile(props: TileProps)
	local viewportRef = useRef(nil)

	useEffect(function()
		local viewport = viewportRef.current
		if not viewport then
			return
		end

		local asset = buildingsAssets:FindFirstChild(props.buildingId)
		if not asset then
			warn(`Missing building asset: {props.buildingId}`)
			return
		end

		local model = asset:Clone()
		model:PivotTo(CFrame.new())
		model.Parent = viewport

		local boundsCFrame, size = model:GetBoundingBox()
		local center = boundsCFrame.Position
		local largestSize = math.max(size.X, size.Y, size.Z)

		local camera = Instance.new("Camera")
		camera.FieldOfView = 45

		local direction = Vector3.new(1, 0.7, 1).Unit
		local distance = largestSize * 2

		camera.CFrame = CFrame.lookAt(center + direction * distance, center)

		camera.Parent = viewport
		viewport.CurrentCamera = camera

		return function()
			model:Destroy()
			camera:Destroy()
		end
	end, { props.buildingId })

	return createElement("Frame", {
		Size = UDim2.fromScale(0.15, 0.9),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
	}, {
		Corner = createElement("UICorner", {
			BottomLeftRadius = UDim.new(0, 0),
			BottomRightRadius = UDim.new(0, 0),
			TopLeftRadius = UDim.new(0.2, 0),
			TopRightRadius = UDim.new(0.2, 0),
		}),
		Gradient = createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHex("#15ff00")),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#064b00")),
			}),
			Rotation = 60,
		}),
		Stroke = createElement("UIStroke", {
			Color = Color3.fromHex("#064200"),
			StrokeSizingMode = Enum.StrokeSizingMode.FixedSize,
			Thickness = 3.1,
		}),
		Viewport = createElement("ViewportFrame", {
			ref = viewportRef,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(0.48, 1),
			Ambient = Color3.fromRGB(180, 180, 180),
			LightColor = Color3.fromRGB(255, 255, 255),
		}),
		RightFrame = createElement("Frame", {
			AnchorPoint = Vector2.new(1, 0),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.97, 0),
			Size = UDim2.fromScale(0.5, 1),
		}, {
			ListLayout = createElement("UIListLayout", {
				Padding = UDim.new(0, 8),
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				SortOrder = Enum.SortOrder.Name,
			}),
			aNameLabel = createElement("TextLabel", {
				BackgroundTransparency = 1,
				FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold),
				Text = props.name,
				TextScaled = false,
				TextSize = 18,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				Size = UDim2.fromScale(1, 0.3),
				TextColor3 = Color3.fromRGB(255, 255, 255),
			}, {
				Stroke = createElement("UIStroke", {
					Color = Color3.fromRGB(0, 0, 0),
					StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
					Thickness = 0.17,
				}),
				TextConstraint = createElement("UITextSizeConstraint", {
					MinTextSize = 12,
					MaxTextSize = 20,
				}),
			}),
			bCostLabel = createElement("TextLabel", {
				BackgroundTransparency = 1,
				FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold),
				Text = "$" .. props.cost,
				TextScaled = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				Size = UDim2.fromScale(1, 0.22),
				TextColor3 = Color3.fromRGB(255, 255, 255),
			}, {
				Stroke = createElement("UIStroke", {
					Color = Color3.fromRGB(0, 0, 0),
					StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
					Thickness = 0.12,
				}),
				Gradient = createElement("UIGradient", {
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromHex("#ffff00")),
						ColorSequenceKeypoint.new(1, Color3.fromHex("#15ff00")),
					}),
					Rotation = 90,
				}),
			}),
			cBuildBtn = createElement("TextButton", {
				BackgroundColor3 = Color3.fromRGB(63, 218, 36),
				Size = UDim2.fromScale(1, 0.3),
				FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold),
				Text = "Place",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				[React.Event.Activated] = function()
					props.onPlace(props.buildingId)
				end,
			}, {
				Corner = createElement("UICorner", {
					BottomLeftRadius = UDim.new(0, 0),
					BottomRightRadius = UDim.new(0, 0),
					TopLeftRadius = UDim.new(0.3, 0),
					TopRightRadius = UDim.new(0.3, 0),
				}),
				Stroke = createElement("UIStroke", {
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					Color = Color3.fromRGB(0, 0, 0),
					StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
					Thickness = 0.07,
				}),
				Stroke2 = createElement("UIStroke", {
					ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
					Color = Color3.fromRGB(0, 0, 0),
					StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
					Thickness = 0.1,
				}),
			}),
		}),
	})
end

return BuildingTile

