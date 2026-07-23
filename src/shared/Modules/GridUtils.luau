--!strict
local CELL_SIZE = 2

export type Grid2 = {
	X: number,
	Z: number,
}

local GridUtils = {}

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
	local originX = math.round(worldPos.X / CELL_SIZE - size.X / 2)
	local originZ = math.round(worldPos.Z / CELL_SIZE - size.Z / 2)
	return { X = originX, Z = originZ }
end

function GridUtils.gridToWorldCorner(gridPos: Grid2): Vector3
	return Vector3.new(gridPos.X * CELL_SIZE, 0, gridPos.Z * CELL_SIZE)
end

function GridUtils.originToCenterWorld(originGridPos: Grid2, size: Grid2): Vector3
	local centerX = (originGridPos.X + size.X / 2) * CELL_SIZE
	local centerZ = (originGridPos.Z + size.Z / 2) * CELL_SIZE
	return Vector3.new(centerX, 0, centerZ)
end

return table.freeze(GridUtils)

