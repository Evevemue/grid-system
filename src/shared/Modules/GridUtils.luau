--!strict
local CELL_SIZE = 2

export type Grid2 = {
	X: number,
	Z: number,
}

local GridUtils = {}

GridUtils.CELL_SIZE = CELL_SIZE

local function normalizeCoordinate(value: number): number
	value = math.round(value)

	-- Zamienia również -0 na zwykłe 0.
	if value == 0 then
		return 0
	end

	return value
end

function GridUtils.normalizeGridPos(gridPos: Grid2): Grid2
	return {
		X = normalizeCoordinate(gridPos.X),
		Z = normalizeCoordinate(gridPos.Z),
	}
end

function GridUtils.gridKey(gridPos: Grid2): string
	local normalized = GridUtils.normalizeGridPos(gridPos)

	return `{normalized.X},{normalized.Z}`
end

function GridUtils.getOccupiedCells(gridPos: Grid2, size: Grid2): { Grid2 }
	local cells = {}

	for x = 0, size.X - 1 do
		for z = 0, size.Z - 1 do
			table.insert(cells, {
				X = gridPos.X + x,
				Z = gridPos.Z + z,
			})
		end
	end

	return cells
end

function GridUtils.getCellsAround(gridPos: Grid2, size: Grid2): { Grid2 }
	local cells = {}
	local seen = {}

	for x = gridPos.X, gridPos.X + size.X - 1 do
		for _, z in ipairs({ gridPos.Z - 1, gridPos.Z + size.Z }) do
			local key = x .. "," .. z
			if not seen[key] then
				seen[key] = true
				table.insert(cells, { X = x, Z = z })
			end
		end
	end

	for z = gridPos.Z, gridPos.Z + size.Z - 1 do
		for _, x in ipairs({ gridPos.X - 1, gridPos.X + size.X }) do
			local key = x .. "," .. z
			if not seen[key] then
				seen[key] = true
				table.insert(cells, { X = x, Z = z })
			end
		end
	end

	return cells
end

function GridUtils.getBuildingOrigin(worldPos: Vector3, size: Grid2): Grid2
	return {
		X = normalizeCoordinate(worldPos.X / CELL_SIZE - size.X / 2),

		Z = normalizeCoordinate(worldPos.Z / CELL_SIZE - size.Z / 2),
	}
end

function GridUtils.gridToWorldCorner(gridPos: Grid2): Vector3
	return Vector3.new(gridPos.X * CELL_SIZE, 0, gridPos.Z * CELL_SIZE)
end

function GridUtils.originToCenterWorld(originGridPos: Grid2, size: Grid2): Vector3
	local centerX = (originGridPos.X + size.X / 2) * CELL_SIZE
	local centerZ = (originGridPos.Z + size.Z / 2) * CELL_SIZE
	return Vector3.new(centerX, 0, centerZ)
end

function GridUtils.isCellInsideRectangle(cell: Grid2, origin: Grid2, size: Grid2): boolean
	return cell.X >= origin.X and cell.X < origin.X + size.X and cell.Z >= origin.Z and cell.Z < origin.Z + size.Z
end

function GridUtils.getCellsInRadius(centerGridPos: Grid2, size: Grid2, radius: number): { Grid2 }
	local cells = {}
	local seen = {}

	radius *= CELL_SIZE

	local occupiedCells = GridUtils.getOccupiedCells(centerGridPos, size)

	for _, cell in occupiedCells do
		for x = -radius, radius do
			for z = -radius, radius do
				if x ~= 0 or z ~= 0 then
					local worldX = cell.X + x
					local worldZ = cell.Z + z
					local key = worldX .. "," .. worldZ
					if not seen[key] then
						seen[key] = true
						table.insert(cells, {
							X = cell.X + x,
							Z = cell.Z + z,
						})
					end
				end
			end
		end
	end

	return cells
end

return table.freeze(GridUtils)
