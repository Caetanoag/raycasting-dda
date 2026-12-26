---Representation of a 2D grid.
---@class World
---@field map number[][]
---@field colorsPerNumber number[][]
---@field cellWidth number
---@field cellHeight number
---@field width number
---@field height number
local World = {}
World.__index = World
---@enum Cell
local Cell = {
	FREE = 1,
	UNKNOWN = 2,
	OCCUPIED = 3,
}

World.Cell = Cell
---@param width number
---@param height number
---@param screenWidth number
---@param screenHeight number
---@param colors? number[][]
---@return World
function World:new(width, height, screenWidth, screenHeight, colors)
	local world = setmetatable({}, self)

	world.width = width
	world.height = height

	world.cellWidth = screenWidth / width
	world.cellHeight = screenHeight / height

	world.colorsPerNumber = colors or {
		{ 1, 1, 1, 1 },
		{ 0, 0, 1, 0.6 },
		{ 0, 0, 0, 1 },
	}

	world:setMap()

	return world
end

---@param width number
---@param screenWidth number
---@param colors? number[][]
---@return World
function World:newSquare(width, screenWidth, colors)
	return self:new(width, width, screenWidth, screenWidth, colors)
end

---Sets the World.map matrix
---@param map? number[][]
---@return number[][]
function World:setMap(map)
	if map ~= nil then
		self.map = map
		return self.map
	end
	self.map = {}
	for y = 1, self.height do
		self.map[y] = {}
		for x = 1, self.width do
			local isBorder = (x == 1 or x == self.width or y == 1 or y == self.height)
			self.map[y][x] = isBorder and self.Cell.OCCUPIED or self.Cell.FREE
		end
	end
	return self.map
end
---Draws the world map based on the World.map and World.colorsPerNumber
function World:draw()
	love.graphics.push()
	for y = 1, self.height do
		for x = 1, self.width do
			local code = self.map[y][x]
			love.graphics.setColor(self.colorsPerNumber[code])
			love.graphics.rectangle(
				"fill",
				(x - 1) * self.cellWidth,
				(y - 1) * self.cellHeight,
				self.cellWidth,
				self.cellHeight
			)
		end
	end
	love.graphics.pop()
end
---@param x1 number
---@param y1 number
---@param x2 number
---@param y2 number
---@param state Cell
function World:fill(x1, y1, x2, y2, state)
	for y = y1, y2 do
		for x = x1, x2 do
			self.map[y][x] = state
		end
	end
end
function World:room(x1, y1, x2, y2)
	self:fill(x1, y1, x2, y1, Cell.OCCUPIED)
	self:fill(x1, y2, x2, y2, Cell.OCCUPIED)
	self:fill(x1, y1, x1, y2, Cell.OCCUPIED)
	self:fill(x2, y1, x2, y2, Cell.OCCUPIED)
end

return World
