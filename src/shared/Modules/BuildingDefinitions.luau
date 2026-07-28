local GridUtils = require(script.Parent.GridUtils)
type Grid2 = GridUtils.Grid2

local BuildingDefinitions = {}

export type BuildingDefinition = {
	Id: string,
	Name: string,
	Cost: number,
	Size: Grid2,

	Economy: {
		BaseIncome: number?,
		Upkeep: number?,
	}?,

	Residential: {
		Residents: number,
	}?,

	Commercial: {
		RequiredWorkers: number,
		RequiredGoods: number,
	}?,

	Industrial: {
		RequiredWorkers: number,
		GoodsProduction: number,

		PollutionRadius: number,
	}?,

	Road: {}?,
}

local Definitions: { [string]: BuildingDefinition } = {
	SmallHouse = {
		Id = "SmallHouse",
		Name = "Small House",
		Cost = 60,
		Size = { X = 1, Z = 1 },

		Economy = {
			BaseIncome = 2,
			Upkeep = 0,
		},

		Residential = {
			Residents = 1,
		},
	},

	MediumHouse = {
		Id = "MediumHouse",
		Name = "Medium House",
		Cost = 250,
		Size = { X = 2, Z = 2 },

		Economy = {
			BaseIncome = 2,
			Upkeep = 0,
		},

		Residential = {
			Residents = 4,
		},
	},

	SmallShop = {
		Id = "SmallShop",
		Name = "Small Shop",
		Cost = 100,
		Size = { X = 1, Z = 1 },

		Economy = {
			BaseIncome = 5,
			Upkeep = 1,
		},

		Commercial = {
			RequiredWorkers = 2,
			RequiredGoods = 1,
		},
	},

	SmallFactory = {
		Id = "SmallFactory",
		Name = "Small Factory",
		Cost = 200,
		Size = { X = 2, Z = 2 },

		Economy = {
			BaseIncome = 8,
			Upkeep = 3,
		},

		Industrial = {
			RequiredWorkers = 4,
			GoodsProduction = 2,

			PollutionRadius = 3,
		},
	},

	Road = {
		Id = "Road",
		Name = "Road",
		Cost = 15,
		Size = { X = 2, Z = 2 },
		Road = {},
	},
}

BuildingDefinitions.Definitions = Definitions

return table.freeze(BuildingDefinitions)
