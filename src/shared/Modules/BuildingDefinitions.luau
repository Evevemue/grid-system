local GridUtils = require(script.Parent.GridUtils)
type Grid2 = GridUtils.Grid2

local BuildingDefinitions = {}

export type BuildingDefinition = {
	Id: string,
	Name: string,
	Cost: number,
	Size: Grid2,

	Economy: {
		IncomePerSecond: number?,
		UpkeepPerSecond: number?,
	}?,

	Residential: {
		Residents: number,
	}?,

	Commercial: {
		Jobs: number,
		GoodsConsumption: number,
	}?,

	Industrial: {
		Jobs: number,
		GoodsProduction: number,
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
			IncomePerSecond = 2,
			UpkeepPerSecond = 0,
		},

		Residential = {
			Residents = 2,
		},
	},

	MediumHouse = {
		Id = "MediumHouse",
		Name = "Medium House",
		Cost = 250,
		Size = { X = 2, Z = 2 },

		Economy = {
			IncomePerSecond = 2,
			UpkeepPerSecond = 0,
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
			IncomePerSecond = 5,
			UpkeepPerSecond = 1,
		},

		Commercial = {
			Jobs = 2,
			GoodsConsumption = 1,
		},
	},

	SmallFactory = {
		Id = "SmallFactory",
		Name = "Small Factory",
		Cost = 200,
		Size = { X = 2, Z = 2 },

		Economy = {
			IncomePerSecond = 8,
			UpkeepPerSecond = 3,
		},

		Industrial = {
			Jobs = 4,
			GoodsProduction = 2,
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
