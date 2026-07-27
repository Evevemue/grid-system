local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local React = require(ReplicatedStorage.Packages.React)

local useState = React.useState
local useEffect = React.useEffect
local createElement = React.createElement

local Camera = Workspace.CurrentCamera

local primitives = script.Parent.Parent:WaitForChild("Primitives")
local AnimatedButton = require(primitives:WaitForChild("AnimatedButton"))

local Menus = script.Parent.Parent:WaitForChild("Menus")
local BuildMenu = require(Menus:WaitForChild("BuildMenu"))

export type MenuId = "Build" | "Settings" | "Shop"

local NAV_ITEMS: { { Id: MenuId, Icon: string } } = {
	{ Id = "Build", Icon = "🔨" },
	{ Id = "Shop", Icon = "🛒" },
	{ Id = "Settings", Icon = "⚙️" },
}

return function()
	-- TUTAJ JEST KLUCZ: Domyślnie menu jest ukryte (nil)
	local activeMenu, setActiveMenu = useState(nil :: MenuId?)
	local scale, setScale = useState(1)

	-- Skalowanie interfejsu (UIScale)
	useEffect(function()
		local function updateScale()
			local viewportSize = Camera.ViewportSize
			setScale(math.clamp(viewportSize.X / 1280, 0.65, 1))
		end

		updateScale()
		local connection = Camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)

		return function()
			connection:Disconnect()
		end
	end, {})

	local navChildren = {
		Layout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			Padding = UDim.new(0, 10),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	}

	for i, item in NAV_ITEMS do
		local isActive = activeMenu == item.Id

		navChildren[item.Id] = createElement(AnimatedButton, {
			buttonType = "TextButton",
			hoverScale = 1.08,
			pressedScale = 0.92,
			wrapperProps = {
				Size = UDim2.new(1, 0, 0, 50),
				LayoutOrder = i,
			},
			buttonProps = {
				BackgroundColor3 = if isActive then Color3.fromHex("#2B73E8") else Color3.fromHex("#121922"),
				Text = "",
			},
			onActivated = function()
				setActiveMenu(function(prev)
					-- Kliknięcie w otwarte menu zamyka je (ustawia nil), kliknięcie w inne zmienia menu
					return if prev == item.Id then nil else item.Id
				end)
			end,
		}, {
			Corner = createElement("UICorner", { CornerRadius = UDim.new(0.25, 0) }),
			Stroke = createElement("UIStroke", {
				Color = if isActive then Color3.fromHex("#4C8EFF") else Color3.fromHex("#222E3C"),
				Thickness = 2,
			}),
			Icon = createElement("TextLabel", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Text = item.Icon,
				TextSize = 22,
			}),
		})
	end

	return createElement("ScreenGui", {
		ResetOnSpawn = false,
	}, {
		Scale = createElement("UIScale", { Scale = scale }),

		-- Pasek z przyciskami po lewej stronie
		LeftNavBar = createElement("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromScale(0.02, 0.5),
			Size = UDim2.fromOffset(50, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
		}, navChildren),

		-- BuildMenu wyrenderuje się TYLKO gdy activeMenu == "Build"
		BuildMenuPanel = activeMenu == "Build" and createElement(BuildMenu) or nil,
	})
end
