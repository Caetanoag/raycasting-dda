local Vector2 = require("src.geometry.vector2")
local Rectangle = require("src.geometry.rectangle")
local Robot = require("src.Robot")
local Fonts = require("src.gui.fonts")
local Raycaster = require("src.raycaster")
love.graphics.setBackgroundColor({ 0.5, 0.5, 0.5, 1 })

local cells = 10
local worldMap = {}

for y = 1, cells do
	worldMap[y] = {}

	for x = 1, cells do
		local isBorder = x == 1 or x == cells or y == 1 or y == cells

		worldMap[y][x] = isBorder
	end
end
worldMap[4][3] = true
worldMap[4][8] = true
worldMap[7][3] = true
worldMap[8][4] = true
worldMap[8][5] = true
worldMap[8][6] = true
worldMap[8][7] = true
worldMap[7][8] = true
local twoDimensionScreenWidth = love.graphics.getWidth()
local halfScreen = Vector2:new(twoDimensionScreenWidth / 2, twoDimensionScreenWidth / 2)
local cellSize = twoDimensionScreenWidth / cells
local robotVelocity = Vector2:new(0, 0)
local fov = 45
local rayCount = 10
local mainRobot = Robot:new(
	halfScreen:clone(),
	Rectangle:new(halfScreen:clone(), cellSize * 0.2, cellSize * 0.2),
	cellSize,
	math.rad(fov)
)

local caster = Raycaster:new(worldMap, cellSize)

function love.update(dt)
	if love.keyboard.isDown("q") then
		fov = math.max(15, fov - 5)
	end
	if love.keyboard.isDown("e") then
		fov = math.min(360, fov + 5)
	end
	mainRobot.fov = math.rad(fov)
	if love.keyboard.isDown("f") then
		rayCount = math.min(200, rayCount + 3)
	end
	if love.keyboard.isDown("g") then
		rayCount = math.max(10, rayCount - 3)
	end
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
	local rayAngleStep = mainRobot.fov / (rayCount - 1)
	local rays = {}
	local dir = mainRobot:getDirection()
	local startingAngle = dir - mainRobot.fov / 2
	for i = 0, rayCount - 1 do
		local angle = startingAngle + i * rayAngleStep

		rays[#rays + 1] = caster:getFirstCollisionPoint(mainRobot.hitbox:center(), angle)
	end
	mainRobot.rays = rays
	robotVelocity = Vector2:new(0, 0)
end

function love.draw()
	for y, row in ipairs(worldMap) do
		for x, cell in ipairs(row) do
			if cell == true then
				love.graphics.setColor(0, 0, 0, 1)
			else
				love.graphics.setColor(0.7, 0.7, 0.7, 1)
			end

			love.graphics.rectangle("fill", (x - 1) * cellSize, (y - 1) * cellSize, cellSize, cellSize)
		end
	end
	mainRobot:draw({ 0, 0, 1, 1 })
	love.graphics.setColor({ 1, 1, 1, 1 })
	local headerText = love.graphics.newText(
		Fonts.michroma.medium,
		string.format("Total Rays: %d | fov: %dº", rayCount, math.deg(mainRobot.fov))
	)
	love.graphics.draw(headerText, halfScreen.x - headerText:getWidth() / 2, 10)
	local footerText = love.graphics.newText(Fonts.michroma.medium, "DDA Raycasting")
	love.graphics.draw(footerText, halfScreen.x - footerText:getWidth() / 2, 550)
end
