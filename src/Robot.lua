local Vector2 = require("src.geometry.vector2")
---@class Robot
---@field position Vector2
---@field hitbox Rectangle
---@field speed number
---@field velocity Vector2
---@field fov number
---Robot character. Has fov, speed and size.
local Robot = {}
Robot.__index = Robot

---Robot constructor
---@param position Vector2
---@param hitbox Rectangle
---@param speed number
---@param fov number
---@return Robot
function Robot:new(position, hitbox, speed, fov)
	return setmetatable(
		{ position = position, hitbox = hitbox, speed = speed, fov = fov, velocity = Vector2:new(0, 0) },
		self
	)
end

---Moves the robot
---@param vect Vector2
---@param dt number
---@return Vector2 newPosition
function Robot:move(vect, dt)
	self.velocity = vect:clone():normalize()
	self.position = self.position + self.velocity * dt * self.speed
	return self.position
end

---Draws the robot
---@param color table<number>
function Robot:draw(color)
	love.graphics.push()
	love.graphics.setColor(color)
	love.graphics.rectangle("fill", self.position.x, self.position.y, self.hitbox.width, self.hitbox.width)

	love.graphics.setColor({ 0, 1, 0, 0.7 })
	local direction = math.atan2(self.velocity.y, self.velocity.x)
	love.graphics.arc(
		"fill",
		self.position.x + self.hitbox.width / 2,
		self.position.y + self.hitbox.width / 2,
		self.hitbox.width * 100,
		direction - self.fov / 2,
		direction + self.fov / 2
	)
	love.graphics.pop()
end

return Robot
