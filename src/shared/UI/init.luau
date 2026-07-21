local UI = {}

function UI.init(): ()
	for _, module in script:GetDescendants() do
		if module:IsA("ModuleScript") then
			local controller = require(module)

			if controller.init then
				controller.init()
			end
		end
	end
end

return UI
