export type Milestone = {
	Id: number,
	RequiredCitizens: number,
	Name: string,
	UnlocksBuildingIds: { string },
}

local Milestones: { Milestone } = {
	{ Id = 1, RequiredCitizens = 20, Name = "1st Milestone!", UnlocksBuildingIds = { "MediumHouse", "MediumShop" } },
	{ Id = 2, RequiredCitizens = 50, Name = "2nd Milestone!", UnlocksBuildingIds = { "LargeHouse", "MediumFactory" } },
}

return table.freeze(Milestones)
