local Vector2 = require("src.geometry.vector2")
---@class Robot
---@field position Vector2
---@field hitbox Rectangle
---@field speed number
---@field velocity Vector2
---@field fov number
---@field rays Vector2[]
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
	self.hitbox.position = self.position
	return self.position
end

---Returns the direction the robot is facing
---@return number
function Robot:getDirection()
	return math.atan2(self.velocity.y, self.velocity.x)
end
---Draws the robot
---@param color table<number>
function Robot:draw(color)
	love.graphics.push()
	love.graphics.setColor({ 1, 1, 1, 1 })
	for _, ray in pairs(self.rays) do
		love.graphics.setColor({ 1, 1, 1, 1 })
		love.graphics.line(self.hitbox:center().x, self.hitbox:center().y, ray.x, ray.y)
		love.graphics.setColor({ 1, 0, 0, 1 })
		love.graphics.circle("fill", ray.x, ray.y, self.hitbox.width * 0.3)
	end
	love.graphics.setColor(color)
	love.graphics.setLineWidth(self.hitbox.width * 0.2)
	love.graphics.rectangle("fill", self.position.x, self.position.y, self.hitbox.width, self.hitbox.width)

	love.graphics.pop()
end
return Robot
