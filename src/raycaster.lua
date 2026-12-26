local Vector2 = require("src.geometry.vector2")
local World = require("src.World")
---@class Raycaster
---@field world World
local Raycaster = {}
Raycaster.__index = Raycaster

---Constrcutor for raycaster
---@param world World
---@return Raycaster
function Raycaster:new(world)
	return setmetatable({ world = world }, self)
end

---Cast a ray to a certain direction and return the position where
---it will end without obstacles
---@param start Vector2
---@param angle number Radians
---@return Vector2
function Raycaster:getEndPoint(start, angle)
	local direction = Vector2:new(math.cos(angle), math.sin(angle))

	local height = #self.world.map * self.world.cellHeight

	local width = #self.world.map[1] * self.world.cellWidth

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
	local rx, ry = math.floor(start.x / self.world.cellWidth) + 1, math.floor(start.y / self.world.cellHeight) + 1

	if not self.world.map[ry] or self.world.map[ry][rx] == nil then
		return start
	end

	if self.world.map[ry][rx] == World.Cell.OCCUPIED then
		return start
	end
	local deltaX = self.world.cellWidth / math.abs(direction.x)
	local deltaY = self.world.cellHeight / math.abs(direction.y)

	local stepX = direction.x < 0 and -1 or 1
	local stepY = direction.y < 0 and -1 or 1
	local sideDistX, sideDistY = math.huge, math.huge
	if direction.x > 0 then
		sideDistX = (rx * self.world.cellWidth - start.x) / direction.x
	elseif direction.x < 0 then
		sideDistX = (((rx - 1) * self.world.cellWidth) - start.x) / direction.x
	end
	if direction.y > 0 then
		sideDistY = (ry * self.world.cellHeight - start.y) / direction.y
	elseif direction.y < 0 then
		sideDistY = (((ry - 1) * self.world.cellHeight) - start.y) / direction.y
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
		if not self.world.map[ry] or self.world.map[ry][rx] == nil then
			return maxEndPoint
		end
		if self.world.map[ry][rx] == World.Cell.OCCUPIED then
			break
		end
	end
	if not self.world.map[ry] or self.world.map[ry][rx] == nil then
		return maxEndPoint
	end
	local endPoint = start + direction * distance
	return endPoint
end
---@param origin Vector2
---@param direction number Radians
---@param fov number Radians
---@param rayCount integer
---@return Vector2[]
function Raycaster:castFan(origin, direction, fov, rayCount)
	assert(rayCount >= 1)

	if rayCount == 1 then
		return {
			self:getFirstCollisionPoint(origin, direction),
		}
	end

	local rays = {}
	local fullCircle = math.abs(fov - math.pi * 2) < 1e-9
	local step = fov / (fullCircle and rayCount or rayCount - 1)
	local start = direction - fov / 2

	for i = 0, rayCount - 1 do
		rays[#rays + 1] = self:getFirstCollisionPoint(origin, start + i * step)
	end

	return rays
end
return Raycaster
