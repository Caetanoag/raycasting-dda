local Vector2 = require("src.geometry.vector2")
local Rectangle = require("src.geometry.rectangle")
local Robot = require("src.Robot")

love.graphics.setBackgroundColor({ 0.5, 0.5, 0.5, 1 })

local cells = 10
local worldMap = {}

for y = 1, cells do
	worldMap[y] = {}

	for x = 1, cells do
		local isBorder = x == 1 or x == cells or y == 1 or y == cells

		worldMap[y][x] = isBorder and 1 or 0
	end
end
worldMap[4][3] = 1
worldMap[4][8] = 1
worldMap[7][3] = 1
worldMap[8][4] = 1
worldMap[8][5] = 1
worldMap[8][6] = 1
worldMap[8][7] = 1
worldMap[7][8] = 1
local twoDimensionScreenWidth = love.graphics.getWidth() / 2
local halfScreen = Vector2:new(twoDimensionScreenWidth / 2, twoDimensionScreenWidth / 2)
local cellSize = twoDimensionScreenWidth / cells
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
	for y, row in ipairs(worldMap) do
		for x, cell in ipairs(row) do
			if cell == 1 then
				love.graphics.setColor(0, 0, 0, 1)
			else
				love.graphics.setColor(0.7, 0.7, 0.7, 1)
			end

			love.graphics.rectangle("fill", (x - 1) * cellSize, (y - 1) * cellSize, cellSize, cellSize)
		end
	end
	mainRobot:draw({ 0, 0, 1, 1 })
end
