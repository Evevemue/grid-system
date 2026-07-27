local PlotConfirmManager = {}
local event = Instance.new("BindableEvent")

PlotConfirmManager.requestChanged = event.Event

export type ConfirmRequest = {
	plotId: string,
	cost: number,
} | nil

function PlotConfirmManager.request(plotId: string, cost: number): ()
	event:Fire({ plotId = plotId, cost = cost })
end

function PlotConfirmManager.clear(): ()
	event:Fire(nil)
end

return PlotConfirmManager
