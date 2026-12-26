---@class Viewport
---@field width number
---@field height number
local Viewport = {}
Viewport.__index = Viewport

function Viewport:new(width, height)
	return setmetatable({
		width = width,
		height = height,
	}, self)
end

function Viewport:begin()
	local width, height = love.graphics.getDimensions()

	local scale = math.min(width / self.width, height / self.height)

	local offsetX = (width - self.width * scale) / 2
	local offsetY = (height - self.height * scale) / 2

	love.graphics.push("all")
	love.graphics.translate(offsetX, offsetY)
	love.graphics.scale(scale, scale)
end

function Viewport:finish()
	love.graphics.pop()
end

return Viewport
