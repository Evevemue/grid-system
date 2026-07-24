local GridUtils = require(script.Parent.GridUtils)
type Grid2 = GridUtils.Grid2

local BuildingDefinitions = {}

export type BuildingCategory = "Residential" | "Commercial" | "Industrial" | "Road"

export type BuildingDefinition = {
	Id: string,
	Name: string,
	Cost: number,
	Size: Grid2,
	Category: BuildingCategory,
	IncomePerSecond: number,
	ResidentsAmount: number?,
}

local Definitions: { [string]: BuildingDefinition } = {
	SmallHouse = {
		Id = "SmallHouse",
		Name = "Small House",
		Cost = 100,
		Size = { X = 1, Z = 1 },
		Category = "Residential",
		IncomePerSecond = 1,
		ResidentsAmount = 2,
	},
	MediumHouse = {
		Id = "MediumHouse",
		Name = "Medium House",
		Cost = 100,
		Size = { X = 2, Z = 2 },
		Category = "Residential",
		IncomePerSecond = 2,
		ResidentsAmount = 4,
	},
	SmallShop = {
		Id = "SmallShop",
		Name = "Small Shop",
		Cost = 100,
		Size = { X = 1, Z = 1 },
		Category = "Commercial",
		IncomePerSecond = 2,
		ResidentsAmount = nil,
	},
	Road = {
		Id = "Road",
		Name = "Road",
		Cost = 20,
		Size = { X = 2, Z = 2 },
		Category = "Road",
		IncomePerSecond = nil,
		ResidentsAmount = nil,
	},
}

BuildingDefinitions.Definitions = Definitions

return table.freeze(BuildingDefinitions)
