local Vector2 = require("src.geometry.vector2")
local Rectangle = require("src.geometry.rectangle")
local Robot = require("src.Robot")

love.graphics.setBackgroundColor({ 0.5, 0.5, 0.5, 1 })

local twoDimensionScreenWidth = love.graphics.getWidth() / 2
local halfScreen = Vector2:new(twoDimensionScreenWidth / 2, twoDimensionScreenWidth / 2)
local cellSize = twoDimensionScreenWidth / 10
local robotVelocity = Vector2:new(0, 0)
local mainRobot = Robot:new(
	halfScreen:clone(),
	Rectangle:new(halfScreen:clone(), cellSize * 0.2, cellSize * 0.2),
	cellSize,
	math.rad(15)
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
	love.graphics.setColor({ 0, 0, 0, 1 })
	for i = 0, twoDimensionScreenWidth - cellSize, cellSize do
		for j = 0, twoDimensionScreenWidth - cellSize, cellSize do
			love.graphics.rectangle("line", j, i, cellSize, cellSize)
		end
	end
	mainRobot:draw({ 0, 0, 1, 1 })
end
