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
		ty = (width - start.y) / direction.y
	elseif direction.y < 0 then
		ty = -start.y / direction.y
	end

	return start + direction * math.min(ty, tx)
end

return Raycaster
