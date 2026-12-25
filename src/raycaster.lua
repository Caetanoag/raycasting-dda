local Vector2 = require("src.geometry.vector2")
---@class Raycaster
---@field map table<table<boolean>>
---@field unit number
local Raycaster = {}
Raycaster.__index = Raycaster

---Constrcutor for raycaster
---@param worldMap table<table<boolean>>
---@param squareUnit number
---@return Raycaster
function Raycaster:new(worldMap, squareUnit)
	return setmetatable({ map = worldMap, unit = squareUnit }, self)
end

---Cast a ray to a certain direction and return the position where
---it will end without obstacles
---@param start Vector2
---@param angle number Radians
---@return Vector2
function Raycaster:getEndPoint(start, angle)
	local direction = Vector2:new(math.cos(angle), math.sin(angle))

	local height = #self.map * self.unit

	local width = #self.map[1] * self.unit

	local tx = math.huge
	local ty = math.huge

	if direction.x > 0 then
		tx = (width - start.x) / direction.x
	elseif direction.x < 0 then
		tx = -start.x / direction.x
	end

	if direction.y > 0 then
		ty = (height - start.y) / direction.y
	elseif direction.y < 0 then
		ty = -start.y / direction.y
	end

	return start + direction * math.min(ty, tx)
end

function Raycaster:getFirstCollisionPoint(start, angle)
	local maxEndPoint = self:getEndPoint(start, angle)

	local direction = Vector2:new(math.cos(angle), math.sin(angle))
	local rx, ry = math.floor(start.x / self.unit) + 1, math.floor(start.y / self.unit) + 1

	if not self.map[ry] or self.map[ry][rx] == nil then
		return start
	end

	if self.map[ry][rx] then
		return start
	end
	local deltaX = self.unit / math.abs(direction.x)
	local deltaY = self.unit / math.abs(direction.y)

	local stepX = direction.x < 0 and -1 or 1
	local stepY = direction.y < 0 and -1 or 1
	local sideDistX, sideDistY = math.huge, math.huge
	if direction.x > 0 then
		sideDistX = (rx * self.unit - start.x) / direction.x
	elseif direction.x < 0 then
		sideDistX = (((rx - 1) * self.unit) - start.x) / direction.x
	end
	if direction.y > 0 then
		sideDistY = (ry * self.unit - start.y) / direction.y
	elseif direction.y < 0 then
		sideDistY = (((ry - 1) * self.unit) - start.y) / direction.y
	end
	local distance
	while true do
		if sideDistX < sideDistY then
			distance = sideDistX
			sideDistX = sideDistX + deltaX
			rx = rx + stepX
		else
			distance = sideDistY
			sideDistY = sideDistY + deltaY
			ry = ry + stepY
		end
		if not self.map[ry] or self.map[ry][rx] == nil then
			return maxEndPoint
		end
		if self.map[ry][rx] then
			break
		end
	end
	if not self.map[ry] or self.map[ry][rx] == nil then
		return maxEndPoint
	end
	local endPoint = start + direction * distance
	return endPoint
end
return Raycaster
