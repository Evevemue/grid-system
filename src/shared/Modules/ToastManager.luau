local ToastManager = {}
local event = Instance.new("BindableEvent")

ToastManager.toastAdded = event.Event

function ToastManager.show(message: string)
	event:Fire(message)
end

return ToastManager
