local Vector2 = require("src.geometry.vector2")
local Rectangle = require("src.geometry.rectangle")
local Robot = require("src.Robot")

local halfScreen = Vector2:new(love.graphics.getWidth() / 2, love.graphics.getHeight() / 2)
local pixelSize = love.graphics.getWidth() * 0.005
local robotVelocity = Vector2:new(0, 0)
local mainRobot = Robot:new(
	halfScreen:clone(),
	Rectangle:new(halfScreen:clone(), pixelSize * 10, pixelSize * 10),
	pixelSize * 20,
	math.rad(45)
)

function love.update(dt)
	if love.keyboard.isDown("a") then
		robotVelocity.x = -1
	end
	if love.keyboard.isDown("d") then
		robotVelocity.x = 1
	end
	if love.keyboard.isDown("s") then
		robotVelocity.y = 1
	end
	if love.keyboard.isDown("w") then
		robotVelocity.y = -1
	end
	if not (robotVelocity.x == 0 and robotVelocity.y == 0) then
		mainRobot:move(robotVelocity, dt)
	end
	robotVelocity = Vector2:new(0, 0)
end

function love.draw()
	love.graphics.setBackgroundColor({ 0.5, 0.5, 0.5, 1 })
	mainRobot:draw({ 0, 0, 1, 1 })
end
