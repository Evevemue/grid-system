local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local React = require(ReplicatedStorage.Packages.React)

local createElement = React.createElement
local useEffect = React.useEffect
local useRef = React.useRef
local useState = React.useState

local DEFAULT_TWEEN_INFO = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

export type Props = {
	buttonType: "ImageButton" | "TextButton"?,

	size: UDim2?,
	hoverScale: number?,
	pressedScale: number?,
	tweenInfo: TweenInfo?,
	children: {},

	onActivated: ((...any) -> ())?,

	wrapperProps: { [any]: any }?,
	buttonProps: { [any]: any }?,
}

local function copyProps(source: { [any]: any }?): { [any]: any }
	local result = {}

	if source then
		for key, value in source do
			result[key] = value
		end
	end

	return result
end

local function AnimatedButton(props: Props)
	local scaleRef = useRef(nil)

	local hovered, setHovered = useState(false)
	local pressed, setPressed = useState(false)

	local hoverScale = props.hoverScale or 1.08
	local pressedScale = props.pressedScale or 0.9
	local tweenInfo = props.tweenInfo or DEFAULT_TWEEN_INFO

	useEffect(function()
		local uiScale = scaleRef.current
		if not uiScale then
			return
		end

		local targetScale = 1

		if pressed then
			targetScale = pressedScale
		elseif hovered then
			targetScale = hoverScale
		end

		local tween = TweenService:Create(uiScale, tweenInfo, {
			Scale = targetScale,
		})

		tween:Play()

		return function()
			tween:Cancel()
		end
	end, {
		hovered,
		pressed,
		hoverScale,
		pressedScale,
		tweenInfo,
	})

	local wrapperProps = copyProps(props.wrapperProps)
	local buttonProps = copyProps(props.buttonProps)

	wrapperProps.BackgroundTransparency = wrapperProps.BackgroundTransparency or 1
	wrapperProps.Size = props.size or wrapperProps.Size or UDim2.fromOffset(100, 40)

	buttonProps.AnchorPoint = buttonProps.AnchorPoint or Vector2.new(0.5, 0.5)
	buttonProps.Position = buttonProps.Position or UDim2.fromScale(0.5, 0.5)
	buttonProps.Size = buttonProps.Size or UDim2.fromScale(1, 1)

	if buttonProps.AutoButtonColor == nil then
		buttonProps.AutoButtonColor = false
	end

	local oldMouseEnter = buttonProps[React.Event.MouseEnter]
	local oldMouseLeave = buttonProps[React.Event.MouseLeave]
	local oldMouseDown = buttonProps[React.Event.MouseButton1Down]
	local oldMouseUp = buttonProps[React.Event.MouseButton1Up]
	local oldActivated = buttonProps[React.Event.Activated]

	buttonProps[React.Event.MouseEnter] = function(...)
		setHovered(true)

		if oldMouseEnter then
			oldMouseEnter(...)
		end
	end

	buttonProps[React.Event.MouseLeave] = function(...)
		setHovered(false)
		setPressed(false)

		if oldMouseLeave then
			oldMouseLeave(...)
		end
	end

	buttonProps[React.Event.MouseButton1Down] = function(...)
		setPressed(true)

		if oldMouseDown then
			oldMouseDown(...)
		end
	end

	buttonProps[React.Event.MouseButton1Up] = function(...)
		setPressed(false)

		if oldMouseUp then
			oldMouseUp(...)
		end
	end

	buttonProps[React.Event.Activated] = function(...)
		setPressed(false)

		if oldActivated then
			oldActivated(...)
		end

		if props.onActivated then
			props.onActivated(...)
		end
	end

	local buttonChildren = copyProps(props.children) or {}
	buttonChildren.Scale = createElement("UIScale", {
		ref = scaleRef,
		Scale = 1,
	})

	return createElement("Frame", wrapperProps, {
		Button = createElement(props.buttonType or "TextButton", buttonProps, buttonChildren),
	})
end

return AnimatedButton
