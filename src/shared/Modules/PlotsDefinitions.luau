local GridUtils = require(script.Parent.GridUtils)
type Grid2 = GridUtils.Grid2

export type PlotDefinition = {
	Id: string,
	Origin: Grid2,
	Cost: number,
}

local PlotsDefinitions = {}

local Definitions: { [string]: PlotDefinition } = {
	Starter = { Id = "Starter", Origin = { X = -11, Z = -13 }, Cost = 0 },
	Plot2 = { Id = "Plot2", Origin = { X = -33, Z = -13 }, Cost = 1000 },
	Plot3 = { Id = "Plot3", Origin = { X = 11, Z = -13 }, Cost = 1000 },
}

PlotsDefinitions.Definitions = Definitions

return table.freeze(PlotsDefinitions)
